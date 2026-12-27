defmodule Sexy.TDL.BackendTest do
  # Backend's line handling is pure logic driven by handle_info/2 — no port
  # needed. These lock the parsing edge cases (buffer reassembly, ANSI, error
  # parse) that would silently corrupt TDLib messages if they broke.
  use ExUnit.Case, async: false

  alias Sexy.TDL.{Backend, Registry}

  setup do
    start_supervised!(Registry)
    # both handler_pid (JSON lines) and app_pid (proxy/system events) = test pid
    Registry.set("b", %Registry{name: "b", handler_pid: self(), app_pid: self()})
    %{state: %Backend{name: "b", port: :fake, buffer: ""}}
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

  # Log lines below are what TDLib's source prints, brackets, spaces and the tab
  # behind the header included. A line made up from memory tests nothing: such
  # ones hid an extra "]" at the end of every error for five months.

  test "parses a TDLib error line into a structured error", %{state: state} do
    # An app compares the text exactly, so nothing around it may get in.
    for line <- [
          "[ 1][t 4][ts][MessagesManager.cpp:684]\tReceive error for ReadHistoryQuery: [Error : 400 : FILE_REFERENCE_EXPIRED]",
          "[ 1][t 4][ts][FileReferenceManager.cpp:111]\tReceive file reference error [Error : 400 : FILE_REFERENCE_EXPIRED], but have no corresponding file"
        ] do
      feed(state, [line])
      assert [{:error, 400, "FILE_REFERENCE_EXPIRED"}] = arrived()
    end
  end

  test "captures a multi-word error message in full (not truncated)", %{state: state} do
    feed(state, [
      "[ 1][t 4][ts][AuthManager.cpp:1421]\tReceive error for auth.logOut: [Error : 401 : Unauthorized: bot token bad]"
    ])

    assert [{:error, 401, "Unauthorized: bot token bad"}] = arrived()
  end

  test "code 0 is a TDLib internal diagnostic — not forwarded as an error", %{state: state} do
    feed(state, [
      "[ 2][t 4][ts][Session.cpp:1473]\tFailed to open connection: [Error : 0 : Ping timeout expired]"
    ])

    assert [] = arrived()
  end

  # Telegram ended the session: a ban, a revoked session. TDLib then closes it as
  # if the user had logged out, and this line is the only one with the reason.
  test "the reason of a lost authorization arrives as a 401", %{state: state} do
    for reason <- ["USER_DEACTIVATED_BAN", "Main authorization key is invalid"] do
      feed(state, [
        "\e[1;33m[ 2][t 4][ts][AuthManager.cpp:1445][#1][!Td]\tLost authorization because of #{reason}\e[0m"
      ])

      assert [{:error, 401, ^reason}] = arrived()
    end
  end

  # What a torn answer leaves behind is a line of its own, and its text may be a
  # stranger's message. JSON has the tab escaped, a log record has it raw.
  test "a message can't pass itself off as an error", %{state: state} do
    for text <- [
          "[Error : 401 : USER_DEACTIVATED_BAN]",
          "Lost authorization because of USER_DEACTIVATED_BAN"
        ] do
      json = Jason.encode!(%{"@type": "message", text: "[ 1][t 4][ts][Td.cpp:1]\t" <> text})
      {_torn_off, rest} = String.split_at(json, 10)
      feed(state, [rest])
      assert [] = arrived()
    end
  end

  test "drops tdlib's connection-transport noise, not real errors", %{state: state} do
    # FLOOD_WAIT on Connect::TCP is tdlib retrying its own connection — it waits
    # and reconnects itself, so forwarding it just floods the app pipeline with
    # unactionable fake errors. Real API errors (parsed above) still forward;
    # the discriminator is the Connect::/DcId transport framing they never carry.
    for line <- [
          "[ 2][t 4][ts][Session.cpp:661]\tSession connection was closed: [Error : 420 : FLOOD_WAIT_30] Session:2:main::Connect::TCP::[1.2.3.4:443] to DcId{2}",
          "[ 3][t 0][ts][Client.cpp:600]\tCreate client 1"
        ],
        do: feed(state, [line])

    assert [] = arrived()
  end

  test "a freeze/ban is forwarded even if the line carries transport framing", %{state: state} do
    # Safety net: the discriminator must never swallow an actionable account
    # state error, whatever framing tdlib wraps it in.
    feed(state, [
      "[ 2][t 4][ts][Session.cpp:661]\tSession connection was closed: [Error : 420 : ACCOUNT_FROZEN] Session:2:main::Connect::TCP::[1.2.3.4:443] to DcId{2}"
    ])

    assert [{:error, 420, "ACCOUNT_FROZEN"}] = arrived()
  end

  test "forwards proxychains output as a proxy event to app_pid", %{state: state} do
    Backend.handle_info({:p, {:data, {:eol, "[proxychains] DLL init"}}}, state)
    assert_receive {:proxy_event, "DLL init"}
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

      assert_receive {:proxy_event,
                      "Strict chain  ...  1.2.3.4:1080  ...  149.154.167.51:443  ...  OK"}

      refute_receive _, 50
    end

    test "a glued line longer than one port chunk is delivered", %{state: state} do
      json = ~s({"@type":"ok","text":"#{String.duplicate("x", 1500)}"})
      feed(state, [@start <> json])

      assert_receive {:backend, ^json}
      refute_receive _, 50
    end

    test "a ban glued to a connection step is delivered as an error", %{state: state} do
      feed(state, [@start <> "\e[1;31m[ 1][t 4][ts][Td.cpp:1]\t[Error : 403 : USER_BANNED]\e[0m"])

      assert_receive {:backend, json}
      assert %{"code" => 403, "message" => "USER_BANNED"} = Jason.decode!(json)
      refute_receive _, 50
    end

    test "a ban on its own line is not taken for the pending proxy line", %{state: state} do
      feed(state, [
        @start <> ~s({"@type":"ok"}),
        "[ 1][t 4][ts][Td.cpp:1]\t[Error : 403 : FROZEN_METHOD_INVALID]",
        @step <> " ...  OK"
      ])

      assert_receive {:backend, ~s({"@type":"ok"})}
      assert_receive {:backend, json}
      assert %{"message" => "FROZEN_METHOD_INVALID"} = Jason.decode!(json)

      assert_receive {:proxy_event,
                      "Strict chain  ...  1.2.3.4:1080  ...  149.154.167.51:443  ...  OK"}
    end

    test "a proxy failure torn off its line is still a proxy event", %{state: state} do
      feed(state, [@start <> ~s({"@type":"ok"}), " ...  timeout"])
      assert_receive {:proxy_event, "Strict chain  ...  1.2.3.4:1080  ...  timeout"}

      # Two connections at once: the first ending takes both starts, the second
      # comes alone and must not vanish.
      feed(state, [@start <> @start <> " ...  OK", "<--socket error or timeout!"])
      assert_receive {:proxy_event, "Strict chain" <> _}
      assert_receive {:proxy_event, "<--socket error or timeout!"}
    end

    test "an unbroken proxychains line keeps its text", %{state: state} do
      feed(state, [
        @start <> @step <> " ...  OK",
        @start <> " ...  timeout",
        @start <> @step <> "<--denied",
        "error: no valid proxy found in config"
      ])

      assert_receive {:proxy_event,
                      "Strict chain  ...  1.2.3.4:1080  ...  149.154.167.51:443  ...  OK"}

      assert_receive {:proxy_event, "Strict chain  ...  1.2.3.4:1080  ...  timeout"}

      assert_receive {:proxy_event,
                      "Strict chain  ...  1.2.3.4:1080  ...  149.154.167.51:443 <--denied"}

      assert_receive {:proxy_event, "error: no valid proxy found in config"}
      refute_receive _, 50
    end

    test "proxychains text inside a message is left alone", %{state: state} do
      json = ~s({"@type":"ok","text":"#{@start}"})
      feed(state, [json])

      assert_receive {:backend, ^json}
      refute_receive _, 50
    end
  end

  describe "TDLib's answers and its log sharing one pipe" do
    @describetag :capture_log

    # TDLib prints a log record in four writes: color, text, color reset,
    # newline (DefaultLog, tdutils/td/utils/logging.cpp). Answers come from
    # another thread and can land between any two of them.
    @ban ["\e[1;31m", "[ 1][t 4][ts][Td.cpp:1]\t[Error : 403 : USER_BANNED]", "\e[0m", "\n"]
    @ban_error {:error, 403, "USER_BANNED"}
    @lost [
      "\e[1;33m",
      "[ 2][t 4][ts][AuthManager.cpp:1445]\tLost authorization because of USER_DEACTIVATED_BAN",
      "\e[0m",
      "\n"
    ]
    @lost_error {:error, 401, "USER_DEACTIVATED_BAN"}
    @answer ~s({"@type":"ok","@extra":"1"})

    test "wherever an answer lands in a log record, both arrive", %{state: state} do
      for {record, error} <- [{@ban, @ban_error}, {@lost, @lost_error}],
          pipe <- orders([record, [@answer <> "\n"]]) do
        feed_pipe(state, pipe)
        assert Enum.sort(arrived()) == Enum.sort([error, @answer]), inspect(pipe)
      end
    end

    test "nor does a proxychains line in the same pipe hide them", %{state: state} do
      connection = [@start, @step, " ...  OK\n"]

      for {record, error} <- [{@ban, @ban_error}, {@lost, @lost_error}],
          pipe <- orders([record, [@answer <> "\n"], connection]) do
        feed_pipe(state, pipe)
        assert Enum.sort(arrived()) == Enum.sort([error, @answer]), inspect(pipe)
      end
    end

    test "an answer to a proxy step and to a log record at once", %{state: state} do
      feed_pipe(state, [@start, "\e[1;31m", "text", @answer <> "\n", "\e[0m", "\n", " ...  OK\n"])

      assert_received {:backend, @answer}
      assert_received {:proxy_event, "Strict chain  ...  1.2.3.4:1080  ...  OK"}
      refute_received _
    end

    # An answer can take two writes, with a record in between: a long one always,
    # a short one (the answer, then its newline) if a request is read just then.
    test "a log record that tears an answer arrives, the answer isn't lost silently",
         %{state: state} do
      answer = ~s({"@type":"testString","value":"long"})

      for {head, tail} <- [String.split_at(answer, 30), {answer, ""}],
          pipe <- orders([@ban, [head, tail <> "\n"]]) do
        feed_pipe(state, pipe)
        arrived = arrived()
        assert @ban_error in arrived, inspect(pipe)
        # :invalid is what the Handler logs a warning about.
        assert Enum.any?(arrived, &(&1 in [answer, :invalid])), inspect(pipe)
      end
    end

    test "an answer whose newline comes late arrives", %{state: state} do
      for pipe <- orders([@ban, [@answer, "\n"]]),
          # Between the text and the reset it looks like a quote, see below.
          "\e[0m" != Enum.at(pipe, Enum.find_index(pipe, &(&1 == @answer)) + 1) do
        feed_pipe(state, pipe)
        assert @answer in arrived(), inspect(pipe)
      end
    end

    test "a ban arrives even if a long answer is torn twice", %{state: state} do
      warning = ["\e[1;33m", "[ 2][t 4][ts][Td.cpp:1]\ttext", "\e[0m", "\n"]
      answer = [~s({"@type":"chats","chats":[), ~s({"@type":"chat"},{"@ty), ~s(pe":"chat"}]}\n)]

      for pipe <- orders([warning ++ @ban, answer]) do
        feed_pipe(state, pipe)
        assert @ban_error in arrived(), inspect(pipe)
      end
    end

    # TDLib escapes control characters in JSON, the tab of a record's header too.
    test "a message that looks like a log record is left alone", %{state: state} do
      json =
        ~S({"@type":"ok","text":"\u001b[1;31m[ 1][t 4][ts][Td.cpp:1]\t[Error : 403 : USER_BANNED]"})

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

  test "transmit into a dead port returns :no_port and stops for restart", %{state: state} do
    # Port.command on a non-port raises ArgumentError -> handled as a dead port
    assert {:stop, {:port_exited, :closed}, {:error, :no_port}, _} =
             Backend.handle_call({:transmit, "cmd"}, self(), state)
  end

  test "the app can't switch off the log that the reason of a ban is read from", %{state: state} do
    port = Port.open({:spawn, "cat"}, [:binary, {:line, 512}])
    state = %{state | port: port}

    log =
      ExUnit.CaptureLog.capture_log(fn ->
        assert {:reply, :ok, _} = Backend.handle_call({:transmit, "verbose 0"}, self(), state)
      end)

    assert log =~ "`verbose 0` ignored"

    # Any other level goes through, and nothing came before it.
    assert {:reply, :ok, _} = Backend.handle_call({:transmit, "verbose 3"}, self(), state)
    assert_receive {^port, {:data, {:eol, first}}}, 1_000
    assert first == "verbose 3"
    Port.close(port)
  end

  test "transmit with no port returns :no_port" do
    assert {:reply, {:error, :no_port}, _} =
             Backend.handle_call({:transmit, "cmd"}, self(), %Backend{name: "b", port: nil})
  end

  test "crash report shows the transmit payload size, never its content" do
    # A request carries 2FA passwords / login codes as plain text. Drive the
    # real OTP terminate path (not a direct format_status call) so the test
    # proves what actually lands in the log.
    secret = ~s({"@type":"checkAuthenticationPassword","password":"hunter2"})
    port = Port.open({:spawn, "cat"}, [:binary])
    Port.close(port)
    state = %Backend{name: "b", port: port, buffer: ""}

    log =
      ExUnit.CaptureLog.capture_log(fn ->
        pid = :proc_lib.spawn(fn -> :gen_server.enter_loop(Backend, [], state) end)
        ref = Process.monitor(pid)
        assert {:error, :no_port} = GenServer.call(pid, {:transmit, secret})
        assert_receive {:DOWN, ^ref, :process, _, {:port_exited, :closed}}
        Logger.flush()
      end)

    assert log =~ "terminating"
    assert log =~ "{:transmit, {:redacted, #{byte_size(secret)}}}"
    refute log =~ "hunter2"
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

  # What the Handler has been given so far: answers as text, errors parsed.
  defp arrived do
    receive do
      {:backend, json} -> [parse(json) | arrived()]
      {:proxy_event, _} -> arrived()
    after
      0 -> []
    end
  end

  defp parse(json) do
    case Jason.decode(json) do
      {:ok, %{"@type" => "error", "code" => code, "message" => message}} ->
        {:error, code, message}

      {:ok, _} ->
        json

      {:error, _} ->
        :invalid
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
