defmodule Sexy.TDL.BackendTest do
  # Backend's line handling is pure logic driven by handle_info/2 — no port
  # needed. These lock the parsing edge cases (buffer reassembly, ANSI, lines
  # glued together) that would silently corrupt TDLib messages if they broke.
  use ExUnit.Case, async: false

  import ExUnit.CaptureLog

  alias Sexy.TDL.{Backend, Handler, Object, Registry}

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

  # Copied from the file TDLib writes. A line made up from memory tests nothing.
  @lost "[AuthManager.cpp:1445][#1][!AuthManager]\tLost authorization because of "
  @ban "[ 2][t 4][1798368148.426009178]#{@lost}USER_DEACTIVATED_BAN"

  describe "why Telegram ended the session" do
    @describetag :tmp_dir
    @logging_out ~s({"@type":"updateAuthorizationState","authorization_state":) <>
                   ~s({"@type":"authorizationStateLoggingOut"}})

    setup %{tmp_dir: dir} do
      Registry.update("b", config: %{database_directory: dir})
      :ok
    end

    test "arrives as a 401 right ahead of the logout", %{tmp_dir: dir} do
      for reason <- ["USER_DEACTIVATED_BAN", "Main PFS authorization key is invalid"] do
        write_log(dir, [
          # An earlier login, somebody's text with a newline and a byte that isn't UTF-8.
          "#{stamp(-3600)}#{@lost}SESSION_REVOKED",
          "#{stamp(-1)}[MessageContent.cpp:13045][#1][!Td]\tdata \"\xFF",
          "#{stamp(-1)}#{@lost}AUTH_KEY_UNREGISTERED",
          "\"",
          "#{stamp(0)}#{@lost}#{reason}",
          "#{stamp(0)}[AuthManager.cpp:1431][#1][!AuthManager]\tYour account was banned"
        ])

        log = capture_log(fn -> Handler.handle_info({:backend, @logging_out}, "b") end)

        assert_received {:recv, first}
        assert_received {:recv, %Object.UpdateAuthorizationState{}}
        refute_received _
        assert %Object.Error{code: 401, message: ^reason, "@extra": nil} = first
        assert log =~ "[warning] b: Telegram ended the session: #{reason}"
      end
    end

    test "is not made up when the app logged out by itself", %{tmp_dir: dir} do
      for log <- [
            [],
            ["#{stamp(0)}[AuthManager.cpp:948][#1][!AuthManager]\tLogging out by user request"],
            ["#{stamp(-120)}#{@lost}USER_DEACTIVATED_BAN"],
            ["#{stamp(0)}[Logging.cpp:160][#1][!Td]\t#{stamp(0)}#{@lost}USER_DEACTIVATED_BAN"],
            ["#{stamp(0)}[Logging.cpp:160][#1][!Td]\tLost authorization because of BAN"]
          ] do
        write_log(dir, log)
        Handler.handle_info({:backend, @logging_out}, "b")
        assert_received {:recv, %Object.UpdateAuthorizationState{}}
        refute_received _
      end

      File.rm!(Path.join(dir, "tdlib.log"))
      Handler.handle_info({:backend, @logging_out}, "b")
      assert_received {:recv, %Object.UpdateAuthorizationState{}}
      refute_received _
    end

    defp write_log(dir, lines),
      do: File.write!(Path.join(dir, "tdlib.log"), Enum.map(lines, &[&1, "\n"]))

    defp stamp(seconds), do: "[ 2][t 4][#{System.os_time(:second) + seconds}.426009178]"
  end

  test "answers to Backend's own requests stay out of the app" do
    Handler.handle_info({:backend, ~s({"@type":"ok","@extra":"sexy_log"})}, "b")
    error = ~s({"@type":"error","code":400,"message":"no disk","@extra":"sexy_log"})
    log = capture_log(fn -> Handler.handle_info({:backend, error}, "b") end)

    assert log =~ "TDLib's log is off, a ban will look like a logout: no disk"
    refute_received _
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

    test "a foreign line is not taken for a part of the pending proxy line", %{state: state} do
      feed(state, [@start <> ~s({"@type":"ok"}), "dyld: missing symbol", @step <> " ...  OK"])
      assert_receive {:backend, ~s({"@type":"ok"})}

      assert_receive {:proxy_event,
                      "Strict chain  ...  1.2.3.4:1080  ...  149.154.167.51:443  ...  OK"}

      refute_receive _, 50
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

  # Only if the app sends the log back there with setLogStream.
  describe "TDLib's answers and its log sharing one pipe" do
    @describetag :capture_log

    # TDLib prints a log record in four writes: color, text, color reset,
    # newline (DefaultLog, tdutils/td/utils/logging.cpp). Answers come from
    # another thread and can land between any two of them.
    @record ["\e[1;33m", @ban, "\e[0m", "\n"]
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
      assert_received {:proxy_event, "Strict chain  ...  1.2.3.4:1080  ...  OK"}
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

  test "transmit into a dead port returns :no_port and stops for restart", %{state: state} do
    # Port.command on a non-port raises ArgumentError -> handled as a dead port
    assert {:stop, {:port_exited, :closed}, {:error, :no_port}, _} =
             Backend.handle_call({:transmit, "cmd"}, self(), state)
  end

  test "the app can't switch off the log that the reason of a ban is read from", %{state: state} do
    port = Port.open({:spawn, "cat"}, [:binary, {:line, 512}])
    state = %{state | port: port}

    for command <- ["verbose 0", "verbose 1"] do
      log =
        capture_log(fn ->
          assert {:reply, :ok, _} = Backend.handle_call({:transmit, command}, self(), state)
        end)

      assert log =~ "`#{command}` ignored"
    end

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
      capture_log(fn ->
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

  # What the Handler has been given so far.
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
