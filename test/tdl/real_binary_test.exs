defmodule Sexy.TDL.RealBinaryTest do
  # tdlib_json_cli itself with a real TDLib, without an account or the network: TDLib
  # answers testCallString with the string it was given. Needs the program, so it is
  # excluded by default. guides/tdl-quickstart.md says how to get it, and CI does as it says:
  #
  #     SEXY_TDLIB_PATH=/path/to/tdlib_json_cli mix test --only tdlib
  use ExUnit.Case, async: false

  import ExUnit.CaptureLog

  alias Sexy.TDL
  alias Sexy.TDL.{Method, Object, Registry}

  @moduletag :tdlib

  # TDLib prints a stranger's text into its log as it came. In the pipe that its
  # answers use, each of these lines would arrive as an event.
  @closed ~s({"@type":"updateAuthorizationState","authorization_state":) <>
            ~s({"@type":"authorizationStateClosed"}})
  @proxy "[proxychains] Strict chain  ...  1.2.3.4:1080  ...  5.6.7.8:443 <--denied"

  setup do
    start_supervised!(TDL)
    {:ok, _pid} = TDL.open("real", %{}, app_pid: self(), login: :manual)
    :ok
  end

  test "TDLib's log is off and stays out of the pipe, whatever level the app sets" do
    assert %Object.LogVerbosityLevel{verbosity_level: 0} = ask(%Method.GetLogVerbosityLevel{})
    # Sexy's own request leaves no trace.
    refute_received {:recv, %Object.Ok{}}

    for level <- [0, 2, 5], line <- [@closed, @proxy] do
      ask(%Method.SetLogVerbosityLevel{new_verbosity_level: level})
      assert events_after_logging(line) == []
    end
  end

  # The recipe from the TDLib Reference. The words are TDLib's own, for a login it
  # finds lost by itself; an update of TDLib may change them.
  @tag :tmp_dir
  test "the app can send the log to a file and read there why a session ended", %{tmp_dir: dir} do
    log = Path.join(dir, "tdlib.log")
    file = %Object.LogStreamFile{path: log, max_file_size: 1_000_000, redirect_stderr: false}
    assert %Object.Ok{} = ask(%Method.SetLogStream{log_stream: file})
    ask(%Method.SetLogVerbosityLevel{new_verbosity_level: 2})

    assert events_after_logging(@closed) == []
    assert File.read!(log) =~ "\n#{@closed}\n"

    # A database that says "logged in" but has no key. Key-value records of TDLib's:
    # BinlogEvent.h, BinlogKeyValue.h.
    records =
      for {id, data} <- [
            {1, <<4, "auth", 0, 0, 0, 2, "ok", 0>>},
            {2, <<5, "my_id", 0, 0, 1, "1", 0, 0>>}
          ] do
        event = <<44::little-32, id::little-64, 0x4327::little-32, 0::96, data::binary>>
        <<event::binary, :erlang.crc32(event)::little-32>>
      end

    File.write!(Path.join(dir, "td.binlog"), records)
    open_database(dir)

    assert_receive {:recv,
                    %Object.UpdateAuthorizationState{
                      authorization_state: %Object.AuthorizationStateLoggingOut{}
                    }},
                   5_000

    assert File.read!(log) =~ ~r/\tLost authorization because of Authorization check failed/
  end

  # TDLib logs this error and answers with it.
  test "an error reaches the app as the answer only, not from the log" do
    assert %Object.Error{code: 400} = open_database("/dev/null/x")
    refute_receive {:recv, %Object.Error{}}, 100
  end

  # The way an account logs in, up to the phone number.
  @tag :tmp_dir
  test "open/3 logs in with its parameters, also after a crash of TDLib", %{tmp_dir: dir} do
    # Its question would be taken for one of the session below.
    :ok = TDL.close("real")
    events()
    config = %{TDL.default_config() | database_directory: dir, api_id: "1", api_hash: "x"}
    {:ok, _pid} = TDL.open("login", config, app_pid: self())
    assert next_state() == Object.AuthorizationStateWaitPhoneNumber
    refute_received {:recv, %Object.Error{}}

    events()

    capture_log(fn ->
      System.cmd("kill", ["-9", "#{Registry.get("login", :tdlib_pid)}"])
      assert_receive {:system_event, :port_exited, 137}, 5_000
      assert_receive {:system_event, :restarted, nil}, 5_000
      assert next_state() == Object.AuthorizationStateWaitPhoneNumber
    end)

    # Code from before 1.0 may still send them.
    assert %Object.Error{code: 400} = ask(config, "login")

    assert %Object.AuthorizationStateWaitPhoneNumber{} =
             ask(%Method.GetAuthorizationState{}, "login")

    :ok = TDL.close("login")
  end

  # People and coding agents write their code by these tables. In them the ids of chats were
  # strings until 1.0.0, and TDLib sends numbers.
  @tag :tmp_dir
  test "the fields hold what the text of their struct says", %{tmp_dir: dir} do
    :ok = TDL.close("real")
    events()
    config = %{TDL.default_config() | database_directory: dir, api_id: "1", api_hash: "x"}
    {:ok, _pid} = TDL.open("types", config, app_pid: self())
    file = %Object.LogStreamFile{path: Path.join(dir, "log"), max_file_size: 1_000_000}
    TDL.transmit("types", %Method.SetLogStream{log_stream: file})
    TDL.transmit("types", %Method.GetLogStream{})
    ask(%Method.TestCallString{x: "all is in"}, "types")
    :ok = TDL.close("types")

    seen = for {:recv, struct} <- events(), checked <- fields(struct), do: checked
    assert for({_, _, said, sent} = wrong <- seen, said != sent, do: wrong) == []

    # int53 and int64 among them
    for one <- [
          {Object.LogStreamFile, "max_file_size", "number", "number"},
          {Object.OptionValueInteger, "value", "string", "string"}
        ],
        do: assert(one in seen)
  end

  # The same database again, by a TDLib that was asked to close and not killed.
  @tag :tmp_dir
  test "a crash of a child starts TDLib again, and the app hears of nothing else", %{
    tmp_dir: dir
  } do
    :ok = TDL.close("real")
    events()
    config = %{TDL.default_config() | database_directory: dir, api_id: "1", api_hash: "x"}
    child = %{id: :child, start: {Agent, :start_link, [fn -> nil end]}}
    {:ok, pid} = TDL.open("child", config, app_pid: self(), children: [child])
    assert next_state() == Object.AuthorizationStateWaitPhoneNumber
    # Its first updates are in once it has answered.
    ask(%Method.TestCallString{x: "ready"}, "child")
    events()

    log =
      capture_log([level: :warning], fn ->
        :ok = TDL.transmit("child", %Method.TestCallString{x: "the last request"})
        {:child, agent, _, _} = pid |> Supervisor.which_children() |> List.keyfind(:child, 0)
        Process.exit(agent, :kill)
        assert_receive {:system_event, :restarted, nil}, 5_000
        assert next_state() == Object.AuthorizationStateWaitPhoneNumber
      end)

    assert_received {:recv, %Object.TestString{value: "the last request"}}
    refute log =~ "child: "

    refute inspect(events(), limit: :infinity) =~
             ~r/AuthorizationStateClos|Object\.(Ok|Error)\b|system_event/

    :ok = TDL.close("child")
  end

  @tag :tmp_dir
  test "parameters that TDLib refuses are in the log, and the app is asked", %{tmp_dir: dir} do
    # Its question would be taken for one of the session below.
    :ok = TDL.close("real")
    events()
    config = %{TDL.default_config() | database_directory: dir, database_encryption_key: "a2V5"}
    good = %{config | api_id: "1", api_hash: "x"}
    {:ok, _pid} = TDL.open("key", good, app_pid: self())
    assert next_state() == Object.AuthorizationStateWaitPhoneNumber
    :ok = TDL.close("key")

    for {refused, why} <- [
          {config, "api_id"},
          {%{good | database_encryption_key: "b3RoZXI="}, "encryption key"}
        ] do
      log =
        capture_log([level: :error], fn ->
          {:ok, _pid} = TDL.open("key", refused, app_pid: self())
          assert next_state() == Object.AuthorizationStateWaitTdlibParameters
        end)

      assert log =~ "key: TDLib refused the parameters" and log =~ why
      TDL.transmit("key", good)
      assert next_state() == Object.AuthorizationStateWaitPhoneNumber
      :ok = TDL.close("key")
    end
  end

  # Backend tells an answer from a line of the proxychains log by this.
  test "TDLib escapes control characters in its answers" do
    text = "\e[1;33m\t\n#{@closed}\n#{@proxy}\n"
    # TDLib's first updates are in once it has answered something.
    ask(%Method.TestCallString{x: "ready"})
    events()
    assert %Object.TestString{value: value} = ask(%Method.TestCallString{x: text})
    # In 1.8.72 this request itself makes a space of each of them but the newline.
    spaces = &String.replace(&1, ["\e", "\t"], " ")
    assert spaces.(value) == spaces.(text)
    assert events() == []
  end

  # Level 3 logs every request. In the pipe that destroyed some of the answers.
  for {name, length, count} <- [{"short", 20, 5_000}, {"long", 10_000, 500}] do
    test "TDLib's log does no harm to #{name} answers" do
      ask(%Method.SetLogVerbosityLevel{new_verbosity_level: 3})
      padding = String.duplicate("x", unquote(length))
      texts = MapSet.new(1..unquote(count), &"#{padding}#{&1}")

      {missing, log} =
        with_log(fn ->
          for text <- texts, do: :ok = TDL.transmit("real", %Method.TestCallString{x: text})
          await(texts)
        end)

      assert MapSet.size(missing) == 0
      refute log =~ "invalid JSON from backend"
    end
  end

  @tag :tmp_dir
  test "close/1 returns once TDLib has left, wherever it stands", %{tmp_dir: dir} do
    set_up = %{
      "waits for parameters" => fn _ -> :ok end,
      "open" => &open_database(Path.join(dir, "open"), &1),
      # Closed by itself, as after a logout. It answers "close" and says no more.
      "closed already" => fn name ->
        open_database(Path.join(dir, "closed"), name)
        :ok = TDL.transmit(name, %Method.Close{})

        assert_receive {:recv,
                        %Object.UpdateAuthorizationState{
                          authorization_state: %Object.AuthorizationStateClosed{}
                        }},
                       5_000
      end
    }

    for {name, prepare} <- set_up do
      {:ok, _pid} = TDL.open(name, %{}, app_pid: self(), login: :manual)
      prepare.(name)
      events()
      os_pid = Registry.get(name, :tdlib_pid)
      :ok = TDL.transmit(name, %Method.TestCallString{x: "last", "@extra": "last"})

      {{time, :ok}, log} =
        with_log([level: :warning], fn -> :timer.tc(fn -> TDL.close(name) end) end)

      # A crash on the way out frees the caller too, before TDLib has left.
      assert log == ""
      assert {_, 1} = System.cmd("kill", ["-0", "#{os_pid}"], stderr_to_stdout: true)
      assert time < 3_000_000, "#{name}: #{time} us"
      # What TDLib has said until then is here, the closing itself not.
      assert_received {:recv, %{"@extra": "last"}}

      refute inspect(events(), limit: :infinity) =~
               ~r/AuthorizationStateClos|Object\.(Ok|Error)\b/
    end

    # The database was closed properly: another TDLib takes it at once.
    {:ok, _pid} = TDL.open("again", %{}, app_pid: self(), login: :manual)
    assert %Object.Ok{} = open_database(Path.join(dir, "open"), "again")
  end

  # SIGSTOP stands for whatever may keep it from answering. With a full pipe the Backend
  # hangs in the write and has to be killed itself, which takes its 15 s.
  for {what, full_pipe?} <- [{"is frozen", false}, {"is frozen, its pipe full", true}] do
    @tag :tmp_dir
    test "close/1 leaves no TDLib that #{what}, and its database opens again", %{tmp_dir: dir} do
      assert %Object.Ok{} = open_database(Path.join(dir, "db"))
      %{backend_pid: backend, tdlib_pid: os_pid} = Registry.get("real")
      :sys.replace_state(backend, &%{&1 | leave_within: 500})
      assert {_, 0} = System.cmd("kill", ["-STOP", "#{os_pid}"])

      if unquote(full_pipe?) do
        text = String.duplicate("x", 300_000)
        for _ <- 1..3, do: spawn(fn -> TDL.transmit("real", %Method.TestCallString{x: text}) end)
        Process.sleep(200)
      end

      log = capture_log(fn -> assert :ok = TDL.close("real") end)
      assert log =~ "TDLib (OS pid #{os_pid})"
      assert log =~ "killing it"
      Process.sleep(100)
      assert {_, 1} = System.cmd("kill", ["-0", "#{os_pid}"], stderr_to_stdout: true)

      {:ok, _pid} = TDL.open("after", %{}, app_pid: self(), login: :manual)
      events()
      assert %Object.Ok{} = open_database(Path.join(dir, "db"), "after")
    end
  end

  defp ask(request, session \\ "real") do
    :ok = TDL.transmit(session, Map.put(request, :"@extra", "asked"))
    assert_receive {:recv, %{"@extra": "asked"} = answer}, 5_000
    answer
  end

  # What the app gets once `line` stands in TDLib's log, on a line of its own.
  defp events_after_logging(line) do
    events()
    ask(%Method.AddLogMessage{verbosity_level: 1, text: "data \"[1,\n#{line}\n]\""})
    # The log isn't written by the thread that answers: it may come later.
    Process.sleep(50)
    events()
  end

  defp events do
    receive do
      event -> [event | events()]
    after
      0 -> []
    end
  end

  defp open_database(dir, session \\ "real") do
    :ok = TDL.transmit(session, %Method.SetNetworkType{type: %Object.NetworkTypeNone{}})

    # As the quick start does it, api_id as a string included.
    ask(%{TDL.default_config() | database_directory: dir, api_id: "1", api_hash: "x"}, session)
  end

  # {struct, field, the type its text says, the type that has come}, for simple values
  defp fields(%module{} = struct) do
    {:docs_v1, _, _, _, %{"en" => text}, _, _} = Code.fetch_docs(module)
    said = for [_, name, type] <- Regex.scan(~r/^\| (\w+) \| (\S+) \|/m, text), do: {name, type}

    Enum.flat_map(Map.from_struct(struct), fn {name, value} ->
      case {List.keyfind(said, "#{name}", 0), value} do
        {_, %_{}} -> fields(value)
        {{name, type}, value} when is_integer(value) -> [{module, name, type, "number"}]
        {{name, type}, value} when is_boolean(value) -> [{module, name, type, "bool"}]
        {{name, type}, value} when is_binary(value) -> [{module, name, type, "string"}]
        _ -> []
      end
    end)
  end

  defp next_state do
    assert_receive {:recv, %Object.UpdateAuthorizationState{authorization_state: state}}, 10_000
    state.__struct__
  end

  defp await(texts) do
    if MapSet.size(texts) == 0 do
      texts
    else
      receive do
        {:recv, %Object.TestString{value: value}} -> await(MapSet.delete(texts, value))
        _ -> await(texts)
      after
        5_000 -> texts
      end
    end
  end
end
