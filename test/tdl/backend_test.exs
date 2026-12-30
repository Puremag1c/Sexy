defmodule Sexy.TDL.BackendTest do
  # Backend's line handling is pure logic driven by handle_info/2 — no port
  # needed. These lock the parsing edge cases (buffer reassembly, ANSI, lines
  # glued together) that would silently corrupt TDLib messages if they broke.
  use ExUnit.Case, async: false

  import ExUnit.CaptureLog

  alias Sexy.TDL.{Backend, Handler, Registry}

  setup do
    start_supervised!(Registry)
    # Both the Handler, which gets all that the Backend has, and the app are the test.
    Registry.set("b", %Registry{name: "b", app_pid: self(), handler_pid: self()})
    %{state: %Backend{name: "b", handler: self(), port: :fake, buffer: ""}}
  end

  test "reassembles a JSON line split across noeol/eol fragments", %{state: state} do
    {:noreply, buffered} = Backend.handle_info({:p, {:data, {:noeol, ~s({"a")}}}, state)
    assert buffered.buffer == ~s({"a")

    Backend.handle_info({:p, {:data, {:eol, ~s(:1})}}}, buffered)
    assert_receive {:backend, ~s({"a":1})}
  end

  test "clears the buffer after flushing a completed line", %{state: state} do
    {:noreply, buffered} = Backend.handle_info({:p, {:data, {:noeol, "{"}}}, state)
    {:noreply, flushed} = Backend.handle_info({:p, {:data, {:eol, "}"}}}, buffered)
    assert flushed.buffer == ""
  end

  test "strips ANSI escape codes before forwarding", %{state: state} do
    Backend.handle_info({:p, {:data, {:eol, "\e[32m{\"x\":1}\e[0m"}}}, state)
    assert_receive {:backend, ~s({"x":1})}
  end

  test "the answer to Backend's own request stays out of the app" do
    state = %Handler{session: "b"}
    Handler.handle_info({:backend, ~s({"@type":"ok","@extra":"sexy_log"})}, state)
    error = ~s({"@type":"error","code":400,"message":"no such method","@extra":"sexy_log"})
    log = capture_log(fn -> Handler.handle_info({:backend, error}, state) end)

    assert log =~ "TDLib's log still shares the pipe with its answers: no such method"
    refute_received _
  end

  test "forwards proxychains output as a proxy event", %{state: state} do
    Backend.handle_info({:p, {:data, {:eol, "[proxychains] DLL init"}}}, state)
    assert_receive {:event, {:proxy_event, "DLL init"}}
  end

  describe "proxychains and TDLib sharing one pipe" do
    # proxychains prints a connection in steps and waits for the network between
    # them, so whatever TDLib prints meanwhile lands on the same line. The
    # strings are proxychains-ng's own (core.c, 4.11-4.17).
    @start "[proxychains] Strict chain  ...  1.2.3.4:1080 "
    @step " ...  149.154.167.51:443 "

    test "JSON glued to a connection step is delivered, the proxy line stays whole",
         %{state: state} do
      feed(state, [
        @start <> ~s({"@type":"updateNewMessage"}),
        ~s({"@type":"ok","@extra":"1"}),
        @step <> ~s({"@type":"ok","@extra":"2"}),
        " ...  OK"
      ])

      assert_receive {:backend, ~s({"@type":"updateNewMessage"})}
      assert_receive {:backend, ~s({"@type":"ok","@extra":"1"})}
      assert_receive {:backend, ~s({"@type":"ok","@extra":"2"})}

      assert_receive {:event,
                      {:proxy_event,
                       "Strict chain  ...  1.2.3.4:1080  ...  149.154.167.51:443  ...  OK"}}

      refute_receive _, 50
    end

    test "a glued line longer than one port chunk is delivered", %{state: state} do
      json = ~s({"@type":"ok","text":"#{String.duplicate("x", 1500)}"})
      feed(state, [@start <> json])

      assert_receive {:backend, ^json}
      refute_receive _, 50
    end

    test "a foreign line is not taken for a part of the pending proxy line", %{state: state} do
      feed(state, [@start <> ~s({"@type":"ok"}), "dyld: missing symbol", @step <> " ...  OK"])
      assert_receive {:backend, ~s({"@type":"ok"})}

      assert_receive {:event,
                      {:proxy_event,
                       "Strict chain  ...  1.2.3.4:1080  ...  149.154.167.51:443  ...  OK"}}

      refute_receive _, 50
    end

    test "a proxy failure torn off its line is still a proxy event", %{state: state} do
      feed(state, [@start <> ~s({"@type":"ok"}), " ...  timeout"])
      assert_receive {:event, {:proxy_event, "Strict chain  ...  1.2.3.4:1080  ...  timeout"}}

      # Two connections at once: the first ending takes both starts, the second
      # comes alone and must not vanish.
      feed(state, [@start <> @start <> " ...  OK", "<--socket error or timeout!"])
      assert_receive {:event, {:proxy_event, "Strict chain" <> _}}
      assert_receive {:event, {:proxy_event, "<--socket error or timeout!"}}
    end

    test "an unbroken proxychains line keeps its text", %{state: state} do
      feed(state, [
        @start <> @step <> " ...  OK",
        @start <> " ...  timeout",
        @start <> @step <> "<--denied",
        "error: no valid proxy found in config"
      ])

      assert_receive {:event,
                      {:proxy_event,
                       "Strict chain  ...  1.2.3.4:1080  ...  149.154.167.51:443  ...  OK"}}

      assert_receive {:event, {:proxy_event, "Strict chain  ...  1.2.3.4:1080  ...  timeout"}}

      assert_receive {:event,
                      {:proxy_event,
                       "Strict chain  ...  1.2.3.4:1080  ...  149.154.167.51:443 <--denied"}}

      assert_receive {:event, {:proxy_event, "error: no valid proxy found in config"}}
      refute_receive _, 50
    end

    test "what stays inside at the closing takes no proxy line with it", %{state: state} do
      feed(%{state | leaving: :closing}, [@start <> news("Closing"), @step <> " ...  OK"])

      assert_receive {:event,
                      {:proxy_event,
                       "Strict chain  ...  1.2.3.4:1080  ...  149.154.167.51:443  ...  OK"}}

      refute_received _
    end

    test "proxychains text inside a message is left alone", %{state: state} do
      json = ~s({"@type":"ok","text":"#{@start}"})
      feed(state, [json])

      assert_receive {:backend, ^json}
      refute_receive _, 50
    end
  end

  # Only if the app sends the log there (logStreamDefault).
  describe "TDLib's answers and its log sharing one pipe" do
    @describetag :capture_log

    # TDLib prints a log record in four writes: color, text, color reset,
    # newline (DefaultLog, tdutils/td/utils/logging.cpp). Answers come from
    # another thread and can land between any two of them.
    @record [
      "\e[1;33m",
      "[ 2][t 4][1798368148.426009178][Td.cpp:1][#1][!Td]\tReceive [Error : 401 : USER_DEACTIVATED]",
      "\e[0m",
      "\n"
    ]
    @answer ~s({"@type":"ok","@extra":"1"})

    test "wherever an answer lands in a log record, it arrives, the record doesn't",
         %{state: state} do
      for pipe <- orders([@record, [@answer <> "\n"]]) do
        feed_pipe(state, pipe)
        assert arrived() == [@answer], inspect(pipe)
      end
    end

    test "nor does a proxychains line in the same pipe hide it", %{state: state} do
      connection = [@start, @step, " ...  OK\n"]

      for pipe <- orders([@record, [@answer <> "\n"], connection]) do
        feed_pipe(state, pipe)
        assert arrived() == [@answer], inspect(pipe)
      end
    end

    test "an answer to a proxy step and to a log record at once", %{state: state} do
      feed_pipe(state, [@start, "\e[1;31m", "text", @answer <> "\n", "\e[0m", "\n", " ...  OK\n"])

      assert_received {:backend, @answer}
      assert_received {:event, {:proxy_event, "Strict chain  ...  1.2.3.4:1080  ...  OK"}}
      refute_received _
    end

    # An answer can take two writes, with a record in between: a long one always,
    # a short one (the answer, then its newline) if a request is read just then.
    test "an answer torn by a log record isn't lost silently", %{state: state} do
      answer = ~s({"@type":"testString","value":"long"})

      for {head, tail} <- [String.split_at(answer, 30), {answer, ""}],
          pipe <- orders([@record, [head, tail <> "\n"]]) do
        feed_pipe(state, pipe)
        # :invalid is what the Handler logs a warning about.
        assert Enum.any?(arrived(), &(&1 in [answer, :invalid])), inspect(pipe)
      end
    end

    test "an answer whose newline comes late arrives", %{state: state} do
      for pipe <- orders([@record, [@answer, "\n"]]),
          # Between the text and the reset it looks like a quote, see below.
          "\e[0m" != Enum.at(pipe, Enum.find_index(pipe, &(&1 == @answer)) + 1) do
        feed_pipe(state, pipe)
        assert @answer in arrived(), inspect(pipe)
      end
    end

    # TDLib escapes control characters in JSON, the tab of a record's header too.
    test "a message that looks like a log record is left alone", %{state: state} do
      json =
        ~S({"@type":"ok","text":"\u001b[1;33m[ 2][t 4][ts][AuthManager.cpp:1445]\tLost authorization because of USER_DEACTIVATED_BAN"})

      feed_pipe(state, [json <> "\n"])

      assert_received {:backend, ^json}
      refute_received _
    end

    test "JSON quoted by a finished log record is not taken for an answer", %{state: state} do
      for quoted <- [@answer, @answer <> " from server"] do
        feed_pipe(state, [
          "\e[1;31m",
          "[ 1][t 4][ts][Td.cpp:1]\tReceive " <> quoted,
          "\e[0m",
          "\n"
        ])

        refute @answer in arrived()
      end
    end
  end

  # An app takes "closing" and "closed" for a session that Telegram has ended, and here it is
  # Sexy that ends or restarts it.
  test "what the app gets of the closing: all but the closing itself", %{state: state} do
    inside = [
      news("Closing"),
      news("Closed"),
      ~s({"@type":"ok","@extra":"sexy_close"}),
      ~s({"@type":"authorizationStateClosed","@extra":"sexy_close"}),
      # A refusal is no news any more either.
      ~s({"@type":"error","code":400,"message":"no","@extra":"sexy_login"})
    ]

    passed_on = [
      news("WaitPhoneNumber"),
      ~s({"@type":"authorizationStateClosed","@extra":"the app's own question"}),
      ~S({"@type":"testString","value":"{\"@type\":\"updateAuthorizationState\",\"@type\":\"authorizationStateClosed\"}"})
    ]

    for leaving <- [:closing, :exiting, :killed] do
      feed(%{state | leaving: leaving}, inside ++ passed_on)
      assert arrived() == passed_on
    end

    feed(state, inside ++ passed_on)
    assert arrived() == inside ++ passed_on
  end

  defp news(state) do
    ~s({"@type":"updateAuthorizationState","authorization_state":) <>
      ~s({"@type":"authorizationState#{state}"}})
  end

  test "a write into a dead port is no crash", %{state: state} do
    port = Port.open({:spawn, "sh -c 'read -r line'"}, [:binary])
    assert Backend.write(port, "x") == true
    Port.close(port)
    assert Backend.write(port, "x") == false
    assert Backend.write(state.port, "x") == false
  end

  # Both processes get what people write. Driven through the real OTP terminate path (not a
  # direct format_status call), so the test proves what actually lands in the log.
  test "crash reports show how much TDLib has said, never what" do
    said = ~s({"@type":"testString","value":"my passport"})

    size = byte_size(said)

    for {module, message, broken, shown} <- [
          {Backend, {:fake, {:data, {:eol, said}}},
           %Backend{name: "b", handler: :nobody, buffer: said, proxy_log: said},
           "buffer: #{size}, proxy_log: #{size}"},
          {Handler, {:backend, said}, %{}, "{:backend, #{size}}"}
        ] do
      log =
        capture_log(fn ->
          pid =
            :proc_lib.spawn(fn ->
              :gen_server.enter_loop(module, [], broken)
            end)

          ref = Process.monitor(pid)
          send(pid, message)
          assert_receive {:DOWN, ^ref, :process, _, reason} when reason != :normal, 1_000
          Logger.flush()
        end)

      assert log =~ "terminating"
      assert log =~ shown
      refute log =~ "passport"
    end
  end

  # Every order in which the pieces of several writers can land in one pipe.
  defp orders(writers) do
    case Enum.reject(writers, &(&1 == [])) do
      [] ->
        [[]]

      writers ->
        for {[piece | left], i} <- Enum.with_index(writers),
            order <- orders(List.replace_at(writers, i, left)),
            do: [piece | order]
    end
  end

  defp feed_pipe(state, pieces),
    do: feed(state, pieces |> Enum.join() |> String.trim_trailing("\n") |> String.split("\n"))

  # What the Handler has been given so far.
  defp arrived do
    receive do
      {:backend, json} -> [parse(json) | arrived()]
      {:event, {:proxy_event, _}} -> arrived()
    after
      0 -> []
    end
  end

  defp parse(json) do
    case Jason.decode(json) do
      {:ok, _} -> json
      {:error, _} -> :invalid
    end
  end

  # Delivers lines the way a {:line, 512} port does.
  defp feed(state, lines) do
    Enum.reduce(lines, state, fn line, state ->
      line |> port_chunks() |> Enum.reduce(state, &handle_chunk/2)
    end)
  end

  defp port_chunks(<<part::binary-size(512), rest::binary>>) when rest != "",
    do: [{:noeol, part} | port_chunks(rest)]

  defp port_chunks(tail), do: [{:eol, tail}]

  defp handle_chunk(chunk, state) do
    {:noreply, state} = Backend.handle_info({:p, {:data, chunk}}, state)
    state
  end
end
