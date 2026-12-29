defmodule Sexy.TDLTest do
  # fake_tdlib.sh stands in for tdlib_json_cli: a real OS process behind a real
  # Port. The real one is in real_binary_test.exs.
  use ExUnit.Case, async: false

  import ExUnit.CaptureIO
  import ExUnit.CaptureLog

  alias Sexy.TDL
  alias Sexy.TDL.Registry

  @closed ~s({"@type":"updateAuthorizationState","authorization_state":) <>
            ~s({"@type":"authorizationStateClosed"}})

  @stand_in File.read!(Path.join(__DIR__, "fake_tdlib.sh"))

  setup do
    Application.put_env(:sexy, :tdlib_binary, Path.join(__DIR__, "fake_tdlib.sh"))
    start_supervised!(Sexy.TDL)

    on_exit(fn ->
      Application.delete_env(:sexy, :tdlib_binary)
    end)

    :ok
  end

  defp wait_until(fun, tries \\ 100) do
    cond do
      fun.() ->
        :ok

      tries == 0 ->
        flunk("condition not met in time")

      true ->
        Process.sleep(20)
        wait_until(fun, tries - 1)
    end
  end

  test "close/1 actually terminates the session (no resurrection)" do
    assert {:ok, pid} = TDL.open("t1", %{}, app_pid: self(), login: :manual)
    wait_until(fn -> is_pid(Registry.get("t1", :backend_pid)) end)

    assert :ok = TDL.close("t1")
    refute Process.alive?(pid)
    # give a would-be resurrection a moment to happen, then check it didn't
    Process.sleep(100)
    assert Registry.get("t1") == nil
    assert %{active: 0} = DynamicSupervisor.count_children(Sexy.TDL.AccountVisor)
    assert {:error, :not_found} = TDL.close("t1")
  end

  describe "closing" do
    @describetag :tmp_dir

    # Takes 0.4 s to leave, the real program takes 1.
    setup %{tmp_dir: tmp} do
      program(tmp, String.replace(@stand_in, "exit) exit 0", "exit) sleep 0.4; exit 0"))
    end

    test "close/1 returns once the program is gone, and the name is free" do
      for _ <- 1..3 do
        assert {:ok, pid} = TDL.open("c1", %{}, app_pid: self(), login: :manual)
        ref = Process.monitor(pid)
        os_pid = Registry.get("c1", :tdlib_pid)
        assert running?(os_pid)

        assert :ok = TDL.close("c1")
        refute running?(os_pid)
        assert Registry.get("c1") == nil
        # Whoever watches the session can tell this from a session that died.
        assert_receive {:DOWN, ^ref, :process, ^pid, {:shutdown, :closed}}
      end
    end

    # An app takes "closed" for a session that Telegram ended.
    test "the app gets no event of the closing it asked for" do
      assert {:ok, _pid} = TDL.open("c2", %{}, app_pid: self(), login: :manual)
      assert_receive {:recv, %TDL.Object.TestString{}}, 2_000
      assert :ok = TDL.close("c2")
      refute_receive _, 50
    end

    test "transmit during the closing answers :no_backend" do
      assert {:ok, _pid} = TDL.open("c3", %{}, app_pid: self(), login: :manual)
      closing = Task.async(fn -> TDL.close("c3") end)
      wait_until(fn -> Registry.get("c3", :backend_pid) == nil end)
      assert {:error, :no_backend} = TDL.transmit("c3", ~s({"@type":"getMe"}))
      assert :ok = Task.await(closing)
    end

    test "a session that is being closed takes no new receiver" do
      assert {:ok, _pid} = TDL.open("c8", %{}, app_pid: self(), login: :manual)
      closing = Task.async(fn -> TDL.close("c8") end)
      wait_until(fn -> Registry.get("c8", :backend_pid) == nil end)

      assert {:error, {:already_started, _}} =
               TDL.open("c8", %{}, app_pid: self(), login: :manual)

      assert TDL.attach("c8") == {:error, :not_found}
      assert :ok = Task.await(closing)
    end

    # Its supervisor was killed, and the name taken again at once.
    test "what is left of a killed session doesn't touch the next one" do
      assert {:ok, old} = TDL.open("c9", %{}, app_pid: self(), login: :manual)
      backend = Registry.get("c9", :backend_pid)
      ref = Process.monitor(backend)
      # It works these off before it notices.
      for _ <- 1..20_000, do: send(backend, {:port, {:data, {:eol, ~s({"@type":"ok"})}}})
      Process.exit(old, :kill)
      wait_until(fn -> match?({:ok, _}, TDL.open("c9", %{}, app_pid: self(), login: :manual)) end)
      assert_receive {:DOWN, ^ref, _, _, _}, 5_000
      assert :ok = TDL.transmit("c9", ~s({"@type":"getMe"}))
      assert :ok = TDL.close("c9")
    end

    test "close/1 of a session that is being closed waits for it too" do
      assert {:ok, _pid} = TDL.open("c4", %{}, app_pid: self(), login: :manual)
      os_pid = Registry.get("c4", :tdlib_pid)

      closings =
        for _ <- 1..2, do: Task.async(fn -> {TDL.close("c4"), running?(os_pid)} end)

      assert Task.await_many(closings) == [{:ok, false}, {:ok, false}]
    end

    test "close_all/1 closes them side by side" do
      for i <- 1..10,
          do: assert({:ok, _} = TDL.open("all#{i}", %{}, app_pid: self(), login: :manual))

      os_pids = for {_name, entry} <- Registry.list(), do: entry.tdlib_pid

      {time, result} = :timer.tc(fn -> TDL.close_all(5_000) end)
      assert result == %{closed: 10, left: []}
      # One after another they would need 4 s.
      assert time < 2_000_000
      refute Enum.any?(os_pids, &running?/1)
      assert TDL.close_all(5_000) == %{closed: 0, left: []}
    end

    test "close_all/1 names the sessions that did not make it in time" do
      for name <- ["late1", "late2"],
          do: {:ok, _} = TDL.open(name, %{}, app_pid: self(), login: :manual)

      assert %{closed: 0, left: left} = TDL.close_all(50)
      assert Enum.sort(left) == ["late1", "late2"]
      # They go on closing.
      wait_until(fn -> Registry.list() == [] end)
    end

    test "a crash of the handler restarts TDLib only when the old one is gone" do
      assert {:ok, _pid} = TDL.open("c5", %{}, app_pid: self(), login: :manual)
      %{tdlib_pid: old, handler_pid: handler} = Registry.get("c5")
      Process.exit(handler, :kill)
      wait_until(fn -> Registry.get("c5", :tdlib_pid) != old end)
      refute running?(old)
      assert :ok = TDL.close("c5")
    end
  end

  @tag :tmp_dir
  test "a program that does not leave is killed, aloud", %{tmp_dir: tmp} do
    # Closing its input is not enough: it is busy elsewhere, as behind a silent proxy.
    program(tmp, "while :; do sleep 0.05; done")
    assert {:ok, _pid} = TDL.open("c6", %{}, app_pid: self(), login: :manual)
    backend = Registry.get("c6", :backend_pid)
    os_pid = Registry.get("c6", :tdlib_pid)
    :sys.replace_state(backend, &%{&1 | leave_within: 100})

    log = capture_log(fn -> assert :ok = TDL.close("c6") end)
    refute running?(os_pid)
    assert log =~ "c6: TDLib (OS pid #{os_pid}) did not close within 100 ms"
  end

  test "the death of the program itself restarts it" do
    assert {:ok, _pid} = TDL.open("c7", %{}, app_pid: self(), login: :manual)
    os_pid = Registry.get("c7", :tdlib_pid)
    assert {_, 0} = System.cmd("kill", ["-9", "#{os_pid}"])

    assert_receive {:system_event, :port_exited, 137}, 1_000
    wait_until(fn -> Registry.get("c7", :tdlib_pid) not in [nil, os_pid] end)
    assert :ok = TDL.close("c7")
  end

  # TDLib says each thing once: what is lost here never comes again.
  describe "what TDLib has said" do
    @describetag :tmp_dir

    # The stand-in, with a lot to say: when it is told to talk, before it dies, and before
    # it closes. A request that is still open then is answered like this.
    @aborted ~s({"@type":"error","code":500,"message":"Request aborted","@extra":"open"})
    @numbers Enum.to_list(1..1000)

    setup %{tmp_dir: tmp} do
      talk = ~S"""
      talk() {
        i=0
        while [ $i -lt 1000 ]; do i=$((i+1)); echo "{\"@type\":\"testInt\",\"value\":$i}"; done
      }
      """

      more = """
      exit) exit 0 ;;
      talk) talk ;;
      die) talk ; exit 3 ;;
      deaf) exec 0<&- ; talk ; sleep 1 ;;
      """

      stand_in =
        @stand_in
        |> String.replace("state Closing ;;", "talk ; state Closing ; echo '#{@aborted}' ;;")
        |> String.replace("exit) exit 0 ;;", more)

      program(tmp, talk <> stand_in)
    end

    test "before it died reaches the app, then the news of the death and of the restart" do
      {:ok, _pid} = TDL.open("e1", %{}, app_pid: self(), login: :manual)
      assert until_started() == []
      :ok = TDL.transmit("e1", "die")

      assert until_started() ==
               @numbers ++ [{:system_event, :port_exited, 3}, {:system_event, :restarted, nil}]

      TDL.close("e1")
    end

    test "until it has closed reaches the app when another process of the session crashes" do
      child = %{id: :child, start: {Agent, :start_link, [fn -> nil end]}}
      {:ok, pid} = TDL.open("e2", %{}, app_pid: self(), login: :manual, children: [child])
      assert until_started() == []

      :ok = TDL.transmit("e2", "talk")
      assert_receive {:recv, %TDL.Object.TestInt{value: 1}}, 2_000
      Process.exit(child(pid), :kill)

      assert until_started() ==
               tl(@numbers) ++ @numbers ++ [:aborted, {:system_event, :restarted, nil}]

      TDL.close("e2")
    end

    test "until it has closed is with the app when close/1 returns" do
      {:ok, _pid} = TDL.open("e3", %{}, app_pid: self(), login: :manual)
      assert until_started() == []
      :ok = TDL.transmit("e3", "talk")
      assert_receive {:recv, %TDL.Object.TestInt{value: 1}}, 2_000
      :ok = TDL.close("e3")
      send(self(), {:recv, %TDL.Object.TestString{}})
      assert until_started() == tl(@numbers) ++ @numbers ++ [:aborted]
    end

    # The request is first in the queue of the Backend, and the last words of the program
    # behind it.
    test "reaches the app when a request finds the program dead" do
      {:ok, _pid} = TDL.open("e4", %{}, app_pid: self(), login: :manual)
      assert until_started() == []
      backend = Registry.get("e4", :backend_pid)
      %{port: port} = :sys.get_state(backend)

      :sys.suspend(backend)
      request = Task.async(fn -> TDL.transmit("e4", ~s({"@type":"getMe"})) end)

      wait_until(fn ->
        {:messages, waiting} = Process.info(backend, :messages)
        List.keymember?(waiting, :"$gen_call", 0)
      end)

      Port.command(port, "die\n")
      wait_until(fn -> Port.info(port) == nil end)
      :sys.resume(backend)

      assert Task.await(request) == {:error, :no_port}

      assert until_started() ==
               @numbers ++ [{:system_event, :port_exited, 3}, {:system_event, :restarted, nil}]

      TDL.close("e4")
    end

    # Erlang closes the port when a write fails, and no exit status comes any more.
    test "is followed by the news of the death when the pipe broke first" do
      {:ok, _pid} = TDL.open("e5", %{}, app_pid: self(), login: :manual)
      assert until_started() == []
      :ok = TDL.transmit("e5", "deaf")
      assert_receive {:recv, %TDL.Object.TestInt{value: 1000}}, 2_000
      TDL.transmit("e5", ~s({"@type":"getMe"}))

      assert until_started() ==
               Enum.drop(@numbers, -1) ++
                 [{:system_event, :port_exited, :epipe}, {:system_event, :restarted, nil}]

      TDL.close("e5")
    end

    # An app that stops, stops its receiver first if that was started last. close/1 does so
    # with one that is among the children.
    test "after its receiver has stopped is no alarm in the log" do
      child = %{id: :child, start: {Agent, :start_link, [fn -> nil end]}}
      {:ok, _pid} = TDL.open("e6", %{}, app_pid: self(), login: :manual)
      {:ok, pid} = TDL.open("e7", %{}, app_pid: self(), login: :manual, children: [child])
      assert until_started() ++ until_started() == []

      {receiver, ref} = spawn_monitor(fn -> :ok end)
      assert_receive {:DOWN, ^ref, _, _, _}
      :ok = TDL.attach("e6", receiver)
      :ok = TDL.attach("e7", child(pid))

      log =
        capture_log([level: :warning], fn ->
          :ok = TDL.close("e7")
          stop_supervised!(Sexy.TDL)
        end)

      assert log == ""
    end

    defp child(session) do
      {:child, pid, _, _} = session |> Supervisor.which_children() |> List.keyfind(:child, 0)
      pid
    end

    # All that comes before the program's first line.
    defp until_started do
      receive do
        {:recv, %TDL.Object.TestString{}} -> []
        {:recv, %TDL.Object.TestInt{value: n}} -> [n | until_started()]
        {:recv, %TDL.Object.Error{message: "Request aborted"}} -> [:aborted | until_started()]
        other -> [other | until_started()]
      after
        5_000 -> [:nothing_more]
      end
    end
  end

  describe "the receiver of the events" do
    test "is gone: said once, and attach/2 names another" do
      # It dies only after the stand-in's first line, which it says by itself: coming
      # later, that line would be the one reported, before the test looks at the log.
      receiver = spawn(fn -> receive do: ({:recv, _} -> :ok) end)
      ref = Process.monitor(receiver)
      assert {:ok, _pid} = TDL.open("r2", %{}, app_pid: receiver, login: :manual)
      assert_receive {:DOWN, ^ref, _, _, _}, 5_000

      echo = ~s({"@type":"testString","value":"x"})
      handler = Registry.get("r2", :handler_pid)
      backend = Registry.get("r2", :backend_pid)

      log =
        capture_log(fn ->
          for _ <- 1..3, do: send(handler, {:backend, echo})
          :sys.get_state(handler)
        end)

      assert length(String.split(log, "r2: nobody receives")) == 2
      assert log =~ inspect(receiver)

      # Lines of proxychains go past the Handler.
      line = {:fake_port, {:data, {:eol, "[proxychains] DLL init"}}}

      log =
        capture_log(fn ->
          for _ <- 1..3, do: send(backend, line)
          :sys.get_state(backend)
        end)

      assert length(String.split(log, "r2: nobody receives")) == 2

      assert :ok = TDL.attach("r2")
      send(handler, {:backend, echo})
      send(backend, line)
      assert_receive {:recv, %TDL.Object.TestString{value: "x"}}
      assert_receive {:proxy_event, "DLL init"}

      {dead, ref} = spawn_monitor(fn -> :ok end)
      assert_receive {:DOWN, ^ref, _, _, _}
      assert :ok = TDL.attach("r2", dead)

      assert capture_log(fn ->
               send(handler, {:backend, echo})
               :sys.get_state(handler)
             end) =~ "r2: nobody receives"
    end

    test "attach/2 to no session" do
      assert {:error, :not_found} = TDL.attach("nobody")
    end
  end

  # How to learn that a session is gone for good, from outside its tree.
  test "a session that gives up brings down the pid of open/3, not with :closed" do
    assert {:ok, pid} = TDL.open("g1", %{}, app_pid: self(), login: :manual)
    ref = Process.monitor(pid)
    Application.put_env(:sexy, :tdlib_binary, "/nonexistent/tdlib_json_cli")
    Process.exit(Registry.get("g1", :handler_pid), :kill)

    assert_receive {:DOWN, ^ref, :process, ^pid, reason}, 5_000
    refute reason == {:shutdown, :closed}
    wait_until(fn -> Registry.get("g1") == nil end)
  end

  test "without Sexy.TDL running there are no sessions, and asking is no crash" do
    stop_supervised!(Sexy.TDL)
    assert Registry.get("s") == nil
    assert Registry.get("s", :tdlib_pid) == nil
    assert Registry.list() == []
    assert Registry.get_worker("s", :sorter) == nil
    assert Registry.list_workers("s") == []
    assert TDL.transmit("s", ~s({"@type":"getMe"})) == {:error, :no_backend}
    assert TDL.close("s") == {:error, :not_found}
    assert TDL.close_all(100) == %{closed: 0, left: []}
  end

  defp program(dir, source) do
    path = Path.join(dir, "program.sh")
    File.write!(path, "#!/bin/sh\n" <> source)
    File.chmod!(path, 0o755)
    Application.put_env(:sexy, :tdlib_binary, path)
  end

  defp running?(os_pid),
    do: match?({_, 0}, System.cmd("kill", ["-0", "#{os_pid}"], stderr_to_stdout: true))

  test "duplicate open returns {:error, {:already_started, pid}}" do
    assert {:ok, pid} = TDL.open("t2", %{}, app_pid: self(), login: :manual)

    assert {:error, {:already_started, ^pid}} =
             TDL.open("t2", %{}, app_pid: self(), login: :manual)

    assert :ok = TDL.close("t2")
  end

  test "of several opens at once one wins, the others leave its session alone" do
    for i <- 1..20 do
      name = "race#{i}"

      opened =
        1..4
        |> Enum.map(fn n ->
          receiver = spawn_link(fn -> Process.sleep(:infinity) end)

          {receiver,
           Task.async(fn -> TDL.open(name, %{n: n}, app_pid: receiver, login: :manual) end)}
        end)
        |> Enum.map(fn {receiver, task} -> {receiver, Task.await(task)} end)

      assert [{receiver, {:ok, pid}}] = Enum.filter(opened, &match?({_, {:ok, _}}, &1))
      assert Enum.count(opened, &match?({_, {:error, {:already_started, ^pid}}}, &1)) == 3
      assert %{app_pid: ^receiver, supervisor_pid: ^pid} = Registry.get(name)
      assert Registry.list_workers(name) == []
    end

    assert %{active: 20} = DynamicSupervisor.count_children(Sexy.TDL.AccountVisor)
  end

  # The loser of a race used to drop the winner's entry when it failed.
  test "a failed open leaves the running session's entry alone" do
    assert {:ok, pid} = TDL.open("t16", %{}, app_pid: self(), login: :manual)
    Application.put_env(:sexy, :tdlib_binary, "/nonexistent/tdlib_json_cli")

    assert {:error, {:already_started, ^pid}} =
             TDL.open("t16", %{}, app_pid: self(), login: :manual)

    assert %{supervisor_pid: ^pid} = Registry.get("t16")
  end

  test "open with a broken binary fails synchronously and cleans up" do
    Application.put_env(:sexy, :tdlib_binary, "/nonexistent/tdlib_json_cli")
    assert {:error, _reason} = TDL.open("t3", %{}, app_pid: self(), login: :manual)
    assert Registry.get("t3") == nil
  end

  # Same wrapper shape as every other port failure (e.g. the broken binary
  # above): the caller must not need a special case for a missing proxy.conf.
  test "open with a missing proxy.conf fails synchronously like any other port error" do
    assert {:error,
            {:shutdown,
             {:failed_to_start_child, Sexy.TDL.Backend, {:port_failed, :proxy_conf_missing}}}} =
             TDL.open("t7", %{},
               app_pid: self(),
               login: :manual,
               proxy: "/nonexistent/proxy.conf"
             )

    assert Registry.get("t7") == nil
  end

  test "open with proxy: true is rejected — the option is a path now" do
    assert {:error,
            {:shutdown,
             {:failed_to_start_child, Sexy.TDL.Backend, {:port_failed, {:bad_proxy_option, true}}}}} =
             TDL.open("t8", %{}, app_pid: self(), login: :manual, proxy: true)

    assert Registry.get("t8") == nil
  end

  describe "login" do
    @describetag :tmp_dir

    # Asks for the parameters like TDLib, keeps what it is sent, dies on "die". Refuses
    # an api_id of 0.
    setup %{tmp_dir: tmp} do
      state = &~s({"@type":"updateAuthorizationState","authorization_state":{"@type":"#{&1}"}})
      sent = Path.join(tmp, "sent")

      program(tmp, """
      echo '#{state.("authorizationStateWaitTdlibParameters")}'
      while IFS= read -r line; do
        printf '%s\\n' "$line" >> '#{sent}'
        case "$line" in
          exit) exit 0 ;;
          die) exit 3 ;;
          *'"@type":"close"'*) echo '#{@closed}' ;;
          *'"api_id":"0"'*) echo '{"@type":"error","code":400,"message":"Valid api_id must be provided","@extra":"sexy_login"}' ;;
          *'"@type":"setTdlibParameters"'*)
            echo '{"@type":"ok","@extra":"sexy_login"}'
            echo '#{state.("authorizationStateWaitPhoneNumber")}' ;;
        esac
      done
      """)

      times = fn -> sent |> File.read!() |> String.split("setTdlibParameters") |> length() end

      %{
        config: %{TDL.default_config() | api_id: "1", api_hash: "abc"},
        sent: fn -> times.() - 1 end
      }
    end

    defp assert_state(name) do
      expected = Module.concat(TDL.Object, "AuthorizationState" <> name)

      assert_receive {:recv, %TDL.Object.UpdateAuthorizationState{authorization_state: state}},
                     2_000

      assert state.__struct__ == expected
    end

    test "open/3 sends the parameters it was given, and the app hears of what comes next",
         %{config: config, sent: sent} do
      {:ok, _pid} = TDL.open("l1", config, app_pid: self())
      assert_state("WaitPhoneNumber")
      assert sent.() == 1
      # Neither the question nor the answer: code that sends them itself stays quiet.
      refute_receive {:recv, _}, 100
      TDL.close("l1")
    end

    test "they are sent again when TDLib was started again", %{config: config, sent: sent} do
      {:ok, _pid} = TDL.open("l2", config, app_pid: self())
      assert_state("WaitPhoneNumber")

      capture_log(fn ->
        TDL.transmit("l2", "die")
        assert_receive {:system_event, :port_exited, 3}, 2_000
        assert_state("WaitPhoneNumber")
      end)

      assert sent.() == 2
      TDL.close("l2")
    end

    # A receiver among the children would miss the first news otherwise.
    test "they are sent once the children are there", %{config: config} do
      test = self()

      receiver = fn ->
        :ok = TDL.attach("l3")
        # As long as this one starts, TDLib has nothing to say.
        refute_receive {:recv, _}, 300
        send(test, :started)

        Agent.start_link(fn ->
          :ok = TDL.attach("l3", test)
          nil
        end)
      end

      child = %{id: :login, start: {:erlang, :apply, [receiver, []]}}
      nobody = spawn(fn -> Process.sleep(:infinity) end)
      {:ok, _pid} = TDL.open("l3", config, app_pid: nobody, children: [child])
      assert_received :started
      assert_state("WaitPhoneNumber")
      TDL.close("l3")
    end

    test "a refusal is an error in the log, and the app is asked", %{config: config, sent: sent} do
      log =
        capture_log([level: :error], fn ->
          {:ok, _pid} = TDL.open("l4", %{config | api_id: "0"}, app_pid: self())
          assert_state("WaitTdlibParameters")
        end)

      assert log =~ "l4: TDLib refused the parameters: Valid api_id must be provided"
      refute log =~ "abc"

      TDL.transmit("l4", config)
      assert_state("WaitPhoneNumber")
      assert sent.() == 2
      TDL.close("l4")
    end

    test "login: :manual leaves it to the app", %{config: config} do
      {:ok, _pid} = TDL.open("l5", config, app_pid: self(), login: :manual)
      assert_state("WaitTdlibParameters")
      refute_receive {:recv, _}, 200
      TDL.transmit("l5", config)
      assert_state("WaitPhoneNumber")
      TDL.close("l5")
    end

    test "a map will do for the parameters, anything else raises", %{config: config} do
      map = config |> Map.from_struct() |> Map.new(fn {k, v} -> {to_string(k), v} end)
      {:ok, _pid} = TDL.open("l6", map, app_pid: self())
      assert_state("WaitPhoneNumber")
      TDL.close("l6")

      for config <- [%{}, nil, %TDL.Method.GetMe{}, %{api_id: "1"}] do
        assert_raise ArgumentError, ~r/login: :manual/, fn ->
          TDL.open("l7", config, app_pid: self())
        end
      end

      assert_raise ArgumentError, ~r/:login/, fn ->
        TDL.open("l7", config, app_pid: self(), login: :never)
      end

      assert Registry.get("l7") == nil
    end
  end

  # A misspelled :proxy let the account out from under the server's own address.
  test "open/3 raises on an option it does not know" do
    for {opts, error} <- [
          {[app_pid: self(), proxi: "/etc/proxy.conf"], ~r/proxi/},
          {[app_pid: self(), encryption_key: "k"], ~r/database_encryption_key/},
          {[app_pid: :my_worker], ~r/:app_pid/}
        ] do
      assert_raise ArgumentError, error, fn -> TDL.open("o1", %{}, opts) end
      assert Registry.get("o1") == nil
    end
  end

  # The guide's own code against a program that logs in like TDLib.
  @tag :tmp_dir
  test "the worker from the quick start logs in, after a crash of its own too", %{tmp_dir: tmp} do
    sent = Path.join(tmp, "sent")
    state = &~s({"@type":"updateAuthorizationState","authorization_state":{"@type":"#{&1}"}})

    program(tmp, """
    echo '#{state.("authorizationStateWaitTdlibParameters")}'
    while IFS= read -r line; do
      printf '%s\\n' "$line" >> '#{sent}'
      case "$line" in
        exit) exit 0 ;;
        *'"@type":"close"'*) echo '#{@closed}' ;;
        *'"@type":"setTdlibParameters"'*) echo '#{state.("authorizationStateWaitPhoneNumber")}' ;;
        *'"@extra":"auth"'*) echo '{"@type":"authorizationStateWaitPhoneNumber","@extra":"auth"}' ;;
      esac
    done
    """)

    guide = File.read!("guides/tdl-quickstart.md")

    [code] =
      Regex.run(~r/```elixir\n(defmodule MyApp\.TDLWorker.*?)```/s, guide,
        capture: :all_but_first
      )

    [{worker, _}] = Code.compile_string(code)

    phones = fn ->
      sent |> File.read!() |> String.split("setAuthenticationPhoneNumber") |> length()
    end

    pid = start_supervised!({worker, api_id: "12345", api_hash: "abc"})
    wait_until(fn -> File.exists?(sent) and phones.() == 2 end)
    assert File.read!(sent) =~ ~s("api_hash":"abc")

    Process.exit(pid, :kill)
    wait_until(fn -> phones.() == 3 end)
    stop_supervised!(worker)
  end

  test "the receivers in the docs take every event there is" do
    {:docs_v1, _, _, _, %{"en" => page}, _, _} = Code.fetch_docs(TDL)
    [_, events | _] = String.split(page, ["## Receiving events\n", "## Sending commands\n"])
    clauses = for "    " <> line <- String.split(events, "\n"), do: [line, "\n"]

    [worker] =
      Regex.run(~r/defmodule MyApp\.TDLWorker (.*?)```/s, File.read!("guides/tdl-quickstart.md"),
        capture: :all_but_first
      )

    for code <- [
          "defmodule MyApp.ReceiverOfThePage do\n#{clauses}end",
          "defmodule MyApp.ReceiverOfTheGuide #{worker}"
        ] do
      [{receiver, _}] = Code.compile_string(code)

      capture_io(fn ->
        for event <- [
              {:recv, %TDL.Object.UpdateNewMessage{message: %TDL.Object.Message{chat_id: 7}}},
              {:recv, %TDL.Object.Ok{}},
              {:system_event, :port_exited, 137},
              {:system_event, :port_exited, :epipe},
              {:system_event, :restarted, nil},
              {:system_event, :of_a_later_version, %{}},
              {:proxy_event, "Strict chain  ...  1.2.3.4:1080  ...  timeout"}
            ],
            do: assert({:noreply, :state} == receiver.handle_info(event, :state))
      end)
    end
  end

  test "the program is started with its log off" do
    assert {:ok, _pid} = TDL.open("t12", %{}, app_pid: self(), login: :manual)
    assert_receive {:recv, %TDL.Object.TestString{value: "0"}}, 2_000
    assert :ok = TDL.close("t12")
  end

  @tag :tmp_dir
  test "the program is started with its log off under proxychains too", %{tmp_dir: tmp} do
    conf = Path.join(tmp, "proxy.conf")
    File.write!(conf, "")
    proxychains = Path.join(tmp, "proxychains4")
    File.write!(proxychains, ~S(#!/bin/sh
      [ "$1" = -f ] && [ -f "$2" ] && shift 2 && exec "$@"))
    File.chmod!(proxychains, 0o755)

    path = System.get_env("PATH")
    System.put_env("PATH", "#{tmp}:#{path}")
    on_exit(fn -> System.put_env("PATH", path) end)

    assert {:ok, _pid} = TDL.open("t13", %{}, app_pid: self(), login: :manual, proxy: conf)
    assert_receive {:recv, %TDL.Object.TestString{value: "0"}}, 2_000
    assert :ok = TDL.close("t13")
  end

  # Nothing repeats TDLib's first update, and an app logs in on it.
  test "the program's first line reaches the app, after a restart too" do
    assert {:ok, pid} = TDL.open("t14", %{}, app_pid: self(), login: :manual)
    # Listed last started first. A slow start would hide the wrong order.
    assert [{TDL.Backend, _, _, _}, {TDL.Handler, _, _, _}] = Supervisor.which_children(pid)
    assert_receive {:recv, %TDL.Object.TestString{}}, 2_000

    send(Registry.get("t14", :backend_pid), {:fake_port, {:exit_status, 137}})
    assert_receive {:system_event, :port_exited, 137}, 1_000
    assert_receive {:recv, %TDL.Object.TestString{}}, 2_000
    assert :ok = TDL.close("t14")
  end

  @tag :tmp_dir
  test "opens where the system has no pgrep", %{tmp_dir: tmp} do
    path = System.get_env("PATH")
    System.put_env("PATH", tmp)
    on_exit(fn -> System.put_env("PATH", path) end)

    assert {:ok, _pid} = TDL.open("t15", %{}, app_pid: self(), login: :manual)
    assert is_integer(Registry.get("t15", :tdlib_pid))
    assert :ok = TDL.close("t15")
  end

  test "registry holds the live os pids of the spawned process" do
    assert {:ok, _pid} = TDL.open("t9", %{}, app_pid: self(), login: :manual)
    wait_until(fn -> is_integer(Registry.get("t9", :tdlib_pid)) end)

    %{shell_pid: shell_pid, tdlib_pid: tdlib_pid} = Registry.get("t9")
    assert is_integer(shell_pid)
    assert {_out, 0} = System.cmd("ps", ["-p", Integer.to_string(tdlib_pid), "-o", "pid="])

    assert :ok = TDL.close("t9")
  end

  test "transmit to a stale/dead backend pid returns {:error, :no_backend}" do
    assert {:ok, _pid} = TDL.open("t4", %{}, app_pid: self(), login: :manual)
    wait_until(fn -> is_pid(Registry.get("t4", :backend_pid)) end)

    # live backend: command written to the port → :ok
    assert :ok = TDL.transmit("t4", ~s({"@type":"getMe"}))

    dead = spawn(fn -> :ok end)
    wait_until(fn -> not Process.alive?(dead) end)
    Registry.update("t4", backend_pid: dead)

    assert {:error, :no_backend} = TDL.transmit("t4", ~s({"@type":"getMe"}))
    assert :ok = TDL.close("t4")
  end

  # It answers a request that it has written before it does anything else, its stop included.
  test "a request that a stopping session no longer takes is answered, no exit" do
    for {reason, answer} <- [
          {:normal, :no_backend},
          {:shutdown, :no_backend},
          {{:shutdown, :closed}, :no_backend},
          {{:port_exited, 137}, :no_port}
        ] do
      Registry.set("t17", %Registry{name: "t17", backend_pid: dying(reason)})
      assert TDL.transmit("t17", ~s({"@type":"getMe"})) == {:error, answer}
    end
  end

  test "transmit exit (timeout / a crash mid-call) keeps its shape, drops the payload" do
    secret = ~s({"@type":"checkAuthenticationPassword","password":"hunter2"})
    dying = dying(:boom)
    Registry.set("t10", %Registry{name: "t10", backend_pid: dying})

    reason = catch_exit(TDL.transmit("t10", secret))

    assert {:boom, {GenServer, :call, [^dying, {:transmit, {:redacted, size}}, 5000]}} = reason
    assert size == byte_size(secret)
    refute inspect(reason) =~ "hunter2"
  end

  defp dying(reason),
    do: spawn(fn -> receive do: ({:"$gen_call", _, _} -> exit(reason)) end)

  test "a non-encodable request raises without quoting the value" do
    # Jason's own message would print the password as <<255, 104, 117, ...>>.
    error =
      assert_raise Jason.EncodeError, fn ->
        TDL.transmit("t11", %TDL.Method.CheckAuthenticationPassword{password: <<0xFF, "hunter2">>})
      end

    assert error.message ==
             ~s("checkAuthenticationPassword" request is not JSON-encodable ) <>
               "(invalid UTF-8 or duplicate key; value redacted)"
  end

  test "session supervisor death auto-drops the registry entry" do
    assert {:ok, pid} = TDL.open("t5", %{}, app_pid: self(), login: :manual)
    wait_until(fn -> Registry.get("t5", :supervisor_pid) == pid end)

    Process.exit(pid, :kill)
    wait_until(fn -> Registry.get("t5") == nil end)
  end

  test "port death notifies the app and restarts the Backend/Handler pair" do
    assert {:ok, _pid} = TDL.open("t6", %{}, app_pid: self(), login: :manual)
    wait_until(fn -> is_pid(Registry.get("t6", :backend_pid)) end)
    b1 = Registry.get("t6", :backend_pid)

    send(b1, {:fake_port, {:exit_status, 137}})

    assert_receive {:system_event, :port_exited, 137}, 1_000

    wait_until(fn ->
      b2 = Registry.get("t6", :backend_pid)
      is_pid(b2) and b2 != b1 and Process.alive?(b2)
    end)

    assert :ok = TDL.close("t6")
  end

  test "Registry.update/2 raises on an unknown field instead of dropping it" do
    Registry.set("r1", %Registry{app_pid: self()})

    assert_raise KeyError, fn -> Registry.update("r1", tdlib_pidd: 1) end
    assert Registry.update("r1", tdlib_pid: 1)
    assert Registry.get("r1", :tdlib_pid) == 1
  end

  test "nested keyboard rows (vector<vector>) deserialize to structs" do
    # no cleanup needed: the ETS table dies with the supervised tree
    Registry.set("h1", %Registry{app_pid: self()})

    json =
      ~s({"@type":"replyMarkupInlineKeyboard","rows":[[{"@type":"inlineKeyboardButton","text":"Go"}]]})

    Sexy.TDL.Handler.handle_info({:backend, json}, "h1")

    assert_receive {:recv, %Sexy.TDL.Object.ReplyMarkupInlineKeyboard{rows: [[button]]}}
    assert %Sexy.TDL.Object.InlineKeyboardButton{text: "Go"} = button
  end

  test "a broken line of TDLib is logged without its content, which may be a message" do
    broken = ~s({"@type": "message", "text": "my passport)
    handle = fn -> Sexy.TDL.Handler.handle_info({:backend, broken}, "s") end

    log = capture_log([level: :info], handle)
    assert log =~ "s: invalid JSON from backend"
    refute log =~ "passport"
    assert capture_log(handle) =~ "my passport"
  end

  test "unknown @type from tdlib is logged and dropped, not crashed" do
    Registry.set("h2", %Registry{app_pid: self()})

    Sexy.TDL.Handler.handle_info({:backend, ~s({"@type":"noSuchTypeEver","x":1})}, "h2")

    refute_receive {:recv, _}, 100
  end
end
