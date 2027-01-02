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

  # Up to 10 s, as for all that has to come: a script that a test has just written may take
  # seconds to start on a Mac that is busy.
  defp wait_until(fun, tries \\ 500) do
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

  # Its supervisor has told it to stop. It is suspended, so that is still in its queue.
  defp stopping?(pid) do
    {:messages, waiting} = Process.info(pid, :messages)
    Enum.any?(waiting, &match?({:EXIT, _, :shutdown}, &1))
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
      assert_receive {:recv, %TDL.Object.TestString{}}, 10_000
      assert capture_log([level: :info], fn -> assert :ok = TDL.close("c2") end) == ""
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
      wait_until(fn -> Registry.get("c8", :closing) end)

      assert {:error, {:already_started, _}} =
               TDL.open("c8", %{}, app_pid: self(), login: :manual)

      assert TDL.attach("c8") == {:error, :not_found}
      assert :ok = Task.await(closing)
    end

    # Its supervisor was killed, and the name taken again at once.
    test "what is left of a killed session doesn't touch the next one, and says what is lost" do
      {:ok, old} = TDL.open("c9", %{}, app_pid: self(), login: :manual)
      assert_receive {:recv, %TDL.Object.TestString{value: "0"}}, 10_000
      %{backend_pid: backend, handler_pid: handler} = Registry.get("c9")
      refs = for pid <- [backend, handler], do: Process.monitor(pid)

      log =
        capture_log([level: :warning], fn ->
          # Both have their hands full when it happens.
          :erlang.suspend_process(backend)
          :erlang.suspend_process(handler)

          for text <- [~s({"@type":"ok"}), "[proxychains] DLL init"],
              do: send(backend, {:port, {:data, {:eol, text}}})

          for event <- [{:backend, ~s({"@type":"ok"})}, {:event, {:proxy_event, "x"}}],
              do: send(handler, event)

          Process.exit(old, :kill)

          wait_until(fn ->
            match?({:ok, _}, TDL.open("c9", %{}, app_pid: self(), login: :manual))
          end)

          :erlang.resume_process(handler)
          :erlang.resume_process(backend)
          for ref <- refs, do: assert_receive({:DOWN, ^ref, _, _, _}, 10_000)
        end)

      assert_receive {:recv, %TDL.Object.TestString{value: "0"}}, 10_000
      refute_receive _, 50
      # One line of each: the Handler had its share, the Backend found no Handler any more.
      assert length(String.split(log, "c9: TDLib's last events are lost")) == 3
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

    # As close_all/1 does with one that takes too long. Of a session that is marked as closing
    # and runs on nobody could become the receiver.
    test "a caller of close/1 that is killed leaves no session that runs on" do
      {:ok, pid} = TDL.open("c13", %{}, app_pid: self(), login: :manual)
      ref = Process.monitor(pid)
      registry = Process.whereis(Registry)
      # So far it gets, and no further.
      :sys.suspend(registry)
      caller = spawn(fn -> TDL.close("c13") end)
      wait_until(fn -> Process.info(registry, :message_queue_len) != {:message_queue_len, 0} end)
      Process.exit(caller, :kill)
      :sys.resume(registry)
      assert_receive {:DOWN, ^ref, :process, ^pid, {:shutdown, :closed}}, 10_000
    end

    # The supervisor waits until its children have started, and until they have stopped. One
    # that waited for it would hold up every other open/3 and the stop of the app, for good.
    test "close/1 by a process of the session itself doesn't wait for the end of it" do
      test = self()
      close = fn name -> send(test, {name, TDL.close(name)}) end
      worker = fn name -> {Agent, :start_link, [fn -> close.(name) end]} end
      supervised = fn name -> [%{id: :worker, start: worker.(name)}] end

      for {name, start} <- [
            {"c15", worker.("c15")},
            {"c16", {Supervisor, :start_link, [supervised.("c16"), [strategy: :one_for_one]]}},
            # By the supervisor of the session.
            {"c17", {:erlang, :apply, [fn -> close.("c17") && :ignore end, []]}}
          ] do
        opts = [app_pid: test, login: :manual, children: [%{id: :closes, start: start}]]
        opening = Task.async(fn -> TDL.open(name, %{}, opts) end)
        assert {:ok, {:ok, pid}} = Task.yield(opening, 10_000)
        assert_received {^name, :ok}
        ref = Process.monitor(pid)
        assert_receive {:DOWN, ^ref, _, _, reason}, 10_000
        assert reason in [{:shutdown, :closed}, :noproc]
        wait_until(fn -> Registry.get(name) == nil end)
      end
    end

    # It waited for itself, until its supervisor killed it after 5 seconds.
    test "close/1 by a worker at its work lets it end in good order" do
      worker = open_with_worker("c18")
      ref = Process.monitor(worker)
      assert Agent.get(worker, fn _ -> TDL.close("c18") end) == :ok
      assert_receive {:DOWN, ^ref, _, _, :shutdown}, 4_000
    end

    # What has to come after the end: the folder moved, for example.
    test "close/1 by a task without a link that a worker has started waits for the end" do
      test = self()
      worker = open_with_worker("c19")
      os_pid = Registry.get("c19", :tdlib_pid)
      close = fn -> send(test, {TDL.close("c19"), running?(os_pid)}) end
      {:ok, _task} = Agent.get(worker, fn _ -> Task.start(close) end)
      assert_receive {:ok, false}, 10_000
    end

    defp open_with_worker(name) do
      start = {Agent, :start_link, [fn -> Process.flag(:trap_exit, true) end]}
      opts = [app_pid: self(), login: :manual, children: [%{id: :worker, start: start}]]
      {:ok, pid} = TDL.open(name, %{}, opts)
      {_, worker, _, _} = List.keyfind(Supervisor.which_children(pid), :worker, 0)
      worker
    end

    # The registry learns by itself that a session is gone, but a moment later.
    test "close/1 returns when the registry has dropped the session, not before" do
      {:ok, pid} = TDL.open("c11", %{}, app_pid: self(), login: :manual)
      closing = Task.async(fn -> TDL.close("c11") end)
      wait_until(fn -> Registry.get("c11", :backend_pid) == nil end)
      registry = Process.whereis(Registry)
      :erlang.suspend_process(registry)
      wait_until(fn -> not Process.alive?(pid) end)
      assert Task.yield(closing, 100) == nil
      :erlang.resume_process(registry)
      assert Task.await(closing) == :ok
      assert Registry.get("c11") == nil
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

    test "a crash of the handler restarts TDLib only when the old one is gone, aloud" do
      assert {:ok, _pid} = TDL.open("c5", %{}, app_pid: self(), login: :manual)
      %{tdlib_pid: old, handler_pid: handler} = Registry.get("c5")

      log =
        capture_log([level: :warning], fn ->
          Process.exit(handler, :kill)
          wait_until(fn -> Registry.get("c5", :tdlib_pid) != old end)
        end)

      refute running?(old)
      assert log =~ "c5: TDLib's last events are lost"
      assert :ok = TDL.close("c5")
    end

    # An app may close the session when it hears that TDLib has died, and open it again.
    test "close/1 in the middle of a restart starts no other program", %{tmp_dir: tmp} do
      starts = Path.join(tmp, "starts")
      program(tmp, "echo start >> '#{starts}'\n" <> @stand_in)
      {:ok, _pid} = TDL.open("c10", %{}, app_pid: self(), login: :manual)
      assert_receive {:recv, %TDL.Object.TestString{value: "0"}}, 10_000
      %{handler_pid: handler, tdlib_pid: os_pid} = Registry.get("c10")

      capture_log(fn ->
        :erlang.suspend_process(handler)
        System.cmd("kill", ["-9", "#{os_pid}"])
        # The restart begins with the end of the Handler, and waits for that.
        wait_until(fn -> stopping?(handler) end)
        closing = Task.async(fn -> TDL.close("c10") end)
        wait_until(fn -> Registry.get("c10", :closing) end)
        :erlang.resume_process(handler)
        assert Task.await(closing) == :ok
      end)

      assert_received {:system_event, :port_exited, 137}
      refute_receive _, 50
      assert File.read!(starts) == "start\n"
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

  @tag :tmp_dir
  test "a program that has closed but doesn't exit is killed too", %{tmp_dir: tmp} do
    program(tmp, String.replace(@stand_in, "exit) exit 0 ;;", "exit) ;;"))
    {:ok, _pid} = TDL.open("c12", %{}, app_pid: self(), login: :manual)
    assert_receive {:recv, %TDL.Object.TestString{value: "0"}}, 10_000
    %{backend_pid: backend, tdlib_pid: os_pid} = Registry.get("c12")
    :sys.replace_state(backend, &%{&1 | leave_within: 300})

    log = capture_log(fn -> assert :ok = TDL.close("c12") end)
    refute running?(os_pid)
    assert log =~ "c12: TDLib (OS pid #{os_pid}) did not close within 300 ms"
  end

  # The session is gone either way, so close/1 has no answer for it.
  @tag :tmp_dir
  test "a program that dies before it has closed its database is said", %{tmp_dir: tmp} do
    program(tmp, String.replace(@stand_in, "answer ok ; state Closing ;;", "exit 5 ;;"))
    {:ok, _pid} = TDL.open("c14", %{}, app_pid: self(), login: :manual)
    log = capture_log(fn -> assert :ok = TDL.close("c14") end)
    assert log =~ "[warning] c14: TDLib ended with status 5 before it had closed its database"
  end

  # Such a TDLib takes no word of the closing either.
  @tag :tmp_dir
  test "a request that TDLib doesn't take ends with an answer, never with an exit", %{
    tmp_dir: tmp
  } do
    program(tmp, "while :; do sleep 0.05; done")
    for name <- ["q1", "q2"], do: {:ok, _} = TDL.open(name, %{}, app_pid: self(), login: :manual)
    :sys.replace_state(Registry.get("q2", :backend_pid), &%{&1 | leave_within: 100})
    [first, second] = for name <- ["q1", "q2"], do: Task.async(fn -> fill_pipe(name) end)
    wait_until(fn -> Process.info(second.pid, :status) == {:status, :waiting} end)

    capture_log(fn ->
      assert TDL.close("q2") == :ok
      assert Task.await(second) == {:error, :no_backend}
      # After 5 seconds.
      assert Task.await(first, 10_000) == {:error, :timeout}
      # Nor would the login come to its end, and nothing else says why the session starts anew.
      login = fn -> assert TDL.Riser.send_parameters("q1") == {:error, :timeout} end
      assert capture_log(login) =~ "[error] q1: TDLib has not taken its parameters"
      :sys.replace_state(Registry.get("q1", :backend_pid), &%{&1 | leave_within: 100})
      assert TDL.close("q1") == :ok
    end)
  end

  # With 5 seconds for each of them the last ones would be told that it hangs.
  @tag :tmp_dir
  test "a request waits for as long as TDLib goes on reading", %{tmp_dir: tmp} do
    program(tmp, "while IFS= read -r line; do sleep 0.2; done")
    {:ok, _} = TDL.open("q4", %{}, app_pid: self(), login: :manual)
    request = ~s({"@type":"testString","value":"#{String.duplicate("x", 9_000)}"})
    calls = for _ <- 1..40, do: Task.async(fn -> TDL.transmit("q4", request) end)
    assert calls |> Task.await_many(30_000) |> Enum.uniq() == [:ok]
    :sys.replace_state(Registry.get("q4", :backend_pid), &%{&1 | leave_within: 100})
    capture_log(fn -> assert TDL.close("q4") == :ok end)
  end

  @tag :tmp_dir
  test "a TDLib that stalls for a while is asked to close once it reads again", %{tmp_dir: tmp} do
    # It says nothing by which one could tell.
    quiet = String.replace(@stand_in, ~S[*) printf '%s\n' "$line" ;;], "*) ;;")
    program(tmp, "sleep 1\n" <> quiet)
    {:ok, _pid} = TDL.open("q3", %{}, app_pid: self(), login: :manual)
    filling = Task.async(fn -> fill_pipe("q3") end)
    wait_until(fn -> Process.info(filling.pid, :status) == {:status, :waiting} end)
    assert capture_log([level: :warning], fn -> assert TDL.close("q3") == :ok end) == ""
    assert Task.await(filling) == {:error, :no_backend}
  end

  # The session may be so far behind that the time is up when it gets to read "closed".
  @tag :tmp_dir
  test "a program that has closed in time isn't killed for the session's being behind", %{
    tmp_dir: tmp
  } do
    program(tmp, String.replace(@stand_in, "state Closing ;;", "state Closing ; sleep 0.2 ;;"))
    {:ok, _pid} = TDL.open("c11", %{}, app_pid: spawn(fn -> :ok end), login: :manual)
    %{backend_pid: backend, port: port} = Registry.get("c11")
    wait_until(fn -> Port.info(port, :input) != {:input, 0} end)
    :sys.replace_state(backend, &%{&1 | leave_within: 500})
    line = ~s({"@type":"testString","value":"#{String.duplicate("x", 20_000)}"})

    log =
      capture_log(fn ->
        closing = Task.async(fn -> TDL.close("c11") end)
        wait_until(fn -> Registry.get("c11", :port) == nil end)
        # Work for a second or two, and "closed" behind it.
        for _ <- 1..10_000, do: send(backend, {port, {:data, {:eol, line}}})
        assert Task.await(closing, 60_000) == :ok
      end)

    refute log =~ "did not close"
  end

  test "nobody ends the wait for the program from outside" do
    # It ends by itself: after :leave_within the program is killed.
    assert TDL.Backend.child_spec([]).shutdown == :infinity
  end

  # Until something else than :ok is the answer.
  defp fill_pipe(name) do
    request = ~s({"@type":"testString","value":"#{String.duplicate("x", 9_000)}"})
    Enum.find(Stream.repeatedly(fn -> TDL.transmit(name, request) end), &(&1 != :ok))
  end

  test "the death of the program itself restarts it" do
    assert {:ok, _pid} = TDL.open("c7", %{}, app_pid: self(), login: :manual)
    os_pid = Registry.get("c7", :tdlib_pid)
    assert {_, 0} = System.cmd("kill", ["-9", "#{os_pid}"])

    assert_receive {:system_event, :port_exited, 137}, 10_000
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
      cut) printf '%s' '{"@type":"testString","value":"cut"}' ; exit 3 ;;
      half) printf '%s' '{"@type":"testString","val' ; exit 3 ;;
      stay) i=0 ; while :; do i=$((i+1)); echo "{\\"@type\\":\\"testInt\\",\\"value\\":$i}"; echo $i >> '#{tmp}/said'; done ;;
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
      assert_receive {:recv, %TDL.Object.TestInt{value: 1}}, 10_000
      Process.exit(child(pid), :kill)

      assert until_started() ==
               tl(@numbers) ++ @numbers ++ [:aborted, {:system_event, :restarted, nil}]

      TDL.close("e2")
    end

    test "until it has closed is with the app when close/1 returns" do
      {:ok, _pid} = TDL.open("e3", %{}, app_pid: self(), login: :manual)
      assert until_started() == []
      :ok = TDL.transmit("e3", "talk")
      assert_receive {:recv, %TDL.Object.TestInt{value: 1}}, 10_000
      :ok = TDL.close("e3")
      send(self(), {:recv, %TDL.Object.TestString{value: "0"}})
      assert until_started() == tl(@numbers) ++ @numbers ++ [:aborted]
    end

    # An app that stops has often stopped its receiver first.
    test "until it has closed is lost without a receiver, and the log says so, no alarm" do
      receiver = spawn(fn -> Process.sleep(:infinity) end)
      {:ok, _pid} = TDL.open("e13", %{}, app_pid: receiver, login: :manual)
      wait_until(fn -> match?({:messages, [_ | _]}, Process.info(receiver, :messages)) end)

      log =
        capture_log(fn ->
          Process.exit(receiver, :shutdown)
          handler = Registry.get("e13", :handler_pid)
          wait_until(fn -> :sys.get_state(handler).receiver == {receiver, :dead} end)
          assert TDL.close("e13") == :ok
        end)

      assert [_, line] = String.split(log, "[info] e13: nobody receives")
      refute line =~ "nobody"
      refute log =~ "[warning]"
    end

    # The Handler may have a lot to do. Whatever it still has when the program dies, or is
    # closed, comes first, and nobody ends the wait for it.
    test "reaches the app however far behind the session is" do
      {:ok, _pid} = TDL.open("e8", %{}, app_pid: self(), login: :manual)
      assert until_started() == []

      behind(fn -> TDL.transmit("e8", "die") end, "e8")

      assert until_started() ==
               @numbers ++ [{:system_event, :port_exited, 3}, {:system_event, :restarted, nil}]

      closing = behind(fn -> Task.async(fn -> TDL.close("e8") end) end, "e8")
      assert Task.await(closing) == :ok
      send(self(), {:recv, %TDL.Object.TestString{value: "0"}})
      assert until_started() == @numbers ++ [:aborted]
      assert Supervisor.child_spec({TDL.Handler, "e8"}, []).shutdown == :infinity
    end

    # The Handler gets no time to do anything until the order to stop is behind all the rest.
    defp behind(stop, session) do
      handler = Registry.get(session, :handler_pid)
      :erlang.suspend_process(handler)
      result = stop.()
      wait_until(fn -> stopping?(handler) end)
      :erlang.resume_process(handler)
      result
    end

    test "reaches the app when a request finds the program dead" do
      {:ok, _pid} = TDL.open("e4", %{}, app_pid: self(), login: :manual)
      assert until_started() == []
      %{backend_pid: backend, port: port} = Registry.get("e4")
      :erlang.suspend_process(backend)
      :ok = TDL.transmit("e4", "die")
      wait_until(fn -> Port.info(port) == nil end)
      assert TDL.transmit("e4", ~s({"@type":"getMe"})) == {:error, :no_port}
      :erlang.resume_process(backend)

      assert until_started() ==
               @numbers ++ [{:system_event, :port_exited, 3}, {:system_event, :restarted, nil}]

      TDL.close("e4")
    end

    test "reaches the app when the session is closed right after the program has died" do
      {:ok, _pid} = TDL.open("e9", %{}, app_pid: self(), login: :manual)
      assert until_started() == []
      %{backend_pid: backend, port: port} = Registry.get("e9")
      :erlang.suspend_process(backend)
      closing = Task.async(fn -> TDL.close("e9") end)
      # The order to stop is first in the queue, the last words behind it.
      wait_until(fn -> stopping?(backend) end)
      Port.command(port, "die\n")
      wait_until(fn -> Port.info(port) == nil end)
      :erlang.resume_process(backend)
      assert Task.await(closing) == :ok
      send(self(), {:recv, %TDL.Object.TestString{value: "0"}})
      assert until_started() == @numbers
    end

    # Its end can cut the last line, or only the newline off it.
    test "reaches the app without the newline too, and half a line is a warning" do
      {:ok, _pid} = TDL.open("e10", %{}, app_pid: self(), login: :manual)
      assert until_started() == []
      news = [{:system_event, :port_exited, 3}, {:system_event, :restarted, nil}]

      log =
        capture_log([level: :warning], fn ->
          :ok = TDL.transmit("e10", "cut")
          assert until_started() == ["cut" | news]
        end)

      refute log =~ "invalid JSON"

      assert capture_log([level: :warning], fn ->
               :ok = TDL.transmit("e10", "half")
               assert until_started() == news
             end) =~ "e10: invalid JSON from backend, 26 bytes"

      # The same if the session is about to be stopped.
      backend = Registry.get("e10", :backend_pid)
      :erlang.suspend_process(backend)
      :ok = TDL.transmit("e10", "cut")
      closing = Task.async(fn -> TDL.close("e10") end)
      wait_until(fn -> stopping?(backend) end)
      :erlang.resume_process(backend)
      assert Task.await(closing) == :ok
      assert_received {:recv, %TDL.Object.TestString{value: "cut"}}
    end

    test "until it had to be killed reaches the app", %{tmp_dir: tmp} do
      {:ok, _pid} = TDL.open("e11", %{}, app_pid: self(), login: :manual)
      assert until_started() == []
      :sys.replace_state(Registry.get("e11", :backend_pid), &%{&1 | leave_within: 200})
      :ok = TDL.transmit("e11", "stay")
      assert_receive {:recv, %TDL.Object.TestInt{value: 1}}, 10_000

      assert capture_log(fn -> assert TDL.close("e11") == :ok end) =~
               "did not close within 200 ms"

      send(self(), {:recv, %TDL.Object.TestString{value: "0"}})
      numbers = until_started()
      assert numbers == Enum.to_list(2..List.last(numbers))
      # It writes there behind each line.
      said = Path.join(tmp, "said") |> File.read!() |> String.split("\n", trim: true)
      assert List.last(numbers) >= length(said)
    end

    # An app may ask for the state at any time, and the answer is the same word. TDLib reads
    # on while it closes, and an "exit" that comes too early ends it there.
    test "until it has closed goes on behind an answer that names the closing", %{tmp_dir: tmp} do
      closes = """
      state Closing
      echo '{"@type":"authorizationStateClosed","@extra":"mine"}'
      ( sleep 0.3 ; echo '{"@type":"testString","value":"last"}' ; state Closed ) &
      ;;
      """

      stand_in =
        @stand_in
        |> String.replace("state Closing ;;", closes)
        |> String.replace("answer authorizationStateClosing ; state Closed ;;", ";;")
        |> String.replace("exit) exit 0 ;;", "exit) kill $! 2>/dev/null ; exit 0 ;;")

      program(tmp, stand_in)
      {:ok, _pid} = TDL.open("e12", %{}, app_pid: self(), login: :manual)
      assert until_started() == []
      assert TDL.close("e12") == :ok
      assert_received {:recv, %TDL.Object.AuthorizationStateClosed{"@extra": "mine"}}
      assert_received {:recv, %TDL.Object.TestString{value: "last"}}
      refute_received _
    end

    # A receiver among the children names itself in its init/1. News that is still on its way
    # then would come to it late, ahead of the answer to its first question.
    test "is with the app, and the news of the restart too, before the children start" do
      entry = %Registry{name: "s8", app_pid: self(), handler_pid: self(), tdlib_pid: 1}
      Registry.set("s8", entry)

      start =
        Task.async(fn -> with {:ok, _} <- TDL.Backend.init({"s8", false}), do: :started end)

      assert_receive {:"$gen_call", from, {:event, {:system_event, :restarted, nil}}}, 10_000
      assert Task.yield(start, 100) == nil
      GenServer.reply(from, :ok)
      assert Task.await(start) == :started
    end

    # Erlang closes the port when a write fails, and no exit status comes any more.
    test "is followed by the news of the death when the pipe broke first" do
      {:ok, _pid} = TDL.open("e5", %{}, app_pid: self(), login: :manual)
      assert until_started() == []
      :ok = TDL.transmit("e5", "deaf")
      assert_receive {:recv, %TDL.Object.TestInt{value: 1000}}, 10_000
      TDL.transmit("e5", ~s({"@type":"getMe"}))

      assert until_started() ==
               Enum.drop(@numbers, -1) ++
                 [{:system_event, :port_exited, :epipe}, {:system_event, :restarted, nil}]

      TDL.close("e5")
    end

    defp child(session) do
      {:child, pid, _, _} = session |> Supervisor.which_children() |> List.keyfind(:child, 0)
      pid
    end

    # All that comes before the program's first line.
    defp until_started do
      receive do
        {:recv, %TDL.Object.TestString{value: "0"}} -> []
        {:recv, %TDL.Object.TestString{value: text}} -> [text | until_started()]
        {:recv, %TDL.Object.TestInt{value: n}} -> [n | until_started()]
        {:recv, %TDL.Object.Error{message: "Request aborted"}} -> [:aborted | until_started()]
        other -> [other | until_started()]
      after
        5_000 -> [:nothing_more]
      end
    end
  end

  describe "the receiver of the events" do
    @echo ~s({"@type":"testString","value":"x"})

    # Whether it has crashed or its supervisor has stopped it.
    test "is dead: said once, aloud, when an event is lost, and attach/2 names another" do
      for {name, reason} <- [{"r2", :boom}, {"r4", :shutdown}] do
        receiver = spawn(fn -> receive do: (:end -> exit(reason)) end)
        {:ok, _pid} = TDL.open(name, %{}, app_pid: receiver, login: :manual)
        wait_until(fn -> match?({:messages, [_ | _]}, Process.info(receiver, :messages)) end)

        nothing_lost =
          capture_log(fn ->
            send(receiver, :end)
            wait_until(fn -> known_dead?(name, receiver) end)
          end)

        refute nothing_lost =~ "nobody receives"

        log = capture_log(fn -> echoes(name) end)
        assert [_, line] = String.split(log, "[warning] #{name}: nobody receives")
        assert line =~ inspect(receiver)
        refute line =~ "nobody"

        assert :ok = TDL.attach(name)
        proxy_line = "[proxychains] DLL init"
        send(Registry.get(name, :backend_pid), {:port, {:data, {:eol, proxy_line}}})
        assert_receive {:proxy_event, "DLL init"}
        :ok = TDL.transmit(name, @echo)
        assert_receive {:recv, %TDL.Object.TestString{value: "x"}}
      end
    end

    test "is dead before it gets anything: said too" do
      {dead, ref} = spawn_monitor(fn -> :ok end)
      assert_receive {:DOWN, ^ref, _, _, _}

      assert capture_log([level: :warning], fn ->
               {:ok, _pid} = TDL.open("r3", %{}, app_pid: dead, login: :manual)
               wait_until(fn -> known_dead?("r3", dead) end)
               echoes("r3")
             end) =~ "r3: nobody receives"

      :ok = TDL.attach("r3", dead)
      :ok = TDL.attach("r3")
      echoes("r3")
      assert_received {:recv, %TDL.Object.TestString{value: "x"}}

      assert capture_log([level: :warning], fn ->
               :ok = TDL.attach("r3", dead)
               echoes("r3", 1)
             end) =~ "r3: nobody receives"
    end

    # Its attach/2 had got as far as the registry.
    test "was killed while it took over: said too" do
      {:ok, _pid} = TDL.open("r8", %{}, app_pid: self(), login: :manual)
      assert_receive {:recv, %TDL.Object.TestString{value: "0"}}, 10_000
      {dead, ref} = spawn_monitor(fn -> :ok end)
      assert_receive {:DOWN, ^ref, _, _, _}

      log =
        capture_log([level: :warning], fn ->
          true = Registry.update("r8", app_pid: dead)
          echoes("r8")
        end)

      assert [_, _] = String.split(log, "r8: nobody receives")
    end

    test "is watched as long as it gets them, not for as long as it lives" do
      [first, second] = for _ <- 1..2, do: spawn_link(fn -> Process.sleep(:infinity) end)
      {:ok, _pid} = TDL.open("r9", %{}, app_pid: first, login: :manual)
      handler = Registry.get("r9", :handler_pid)
      watched = fn -> echoes("r9", 1) && Process.info(handler, :monitors) end
      assert watched.() == {:monitors, [process: first]}
      :ok = TDL.attach("r9", second)
      assert watched.() == {:monitors, [process: second]}
    end

    # As when a supervisor has started it again, and the session is behind.
    test "has a successor when the session hears of its death: no alarm" do
      former = spawn(fn -> Process.sleep(:infinity) end)
      {:ok, _pid} = TDL.open("r6", %{}, app_pid: former, login: :manual)
      handler = Registry.get("r6", :handler_pid)

      log =
        capture_log([level: :info], fn ->
          :erlang.suspend_process(handler)
          Process.exit(former, :kill)

          wait_until(fn ->
            {:messages, waiting} = Process.info(handler, :messages)
            Enum.any?(waiting, &match?({:DOWN, _, _, ^former, _}, &1))
          end)

          # This one is the new receiver's already.
          send(handler, {:backend, @echo})
          :ok = TDL.attach("r6")
          :erlang.resume_process(handler)
          echoes("r6")
        end)

      refute log =~ "nobody receives"
      for _ <- 1..4, do: assert_received({:recv, %TDL.Object.TestString{value: "x"}})
    end

    # As one does that has clauses for {:recv, _} alone.
    test "dies of the news that the program has died: said once TDLib runs again" do
      receiver =
        spawn(fn -> receive do: ({:system_event, :port_exited, _} -> exit(:no_clause)) end)

      {:ok, _pid} = TDL.open("r7", %{}, app_pid: receiver, login: :manual)
      os_pid = Registry.get("r7", :tdlib_pid)

      log =
        capture_log(fn ->
          System.cmd("kill", ["-9", "#{os_pid}"])

          wait_until(fn ->
            Registry.get("r7", :tdlib_pid) != os_pid and known_dead?("r7", receiver)
          end)

          echoes("r7")
        end)

      assert [_, line] = String.split(log, "[warning] r7: nobody receives")
      refute line =~ "nobody"
    end

    # A restart stops it, and close/1 does.
    test "is one of the children: no alarm" do
      test = self()

      attach = fn ->
        :ok = TDL.attach("r5")
        send(test, :attached)
        Process.sleep(:infinity)
      end

      receiver = %{id: :receiver, start: {Task, :start_link, [attach]}}
      child = %{id: :child, start: {Agent, :start_link, [fn -> nil end]}}

      log =
        capture_log([level: :warning], fn ->
          {:ok, pid} =
            TDL.open("r5", %{}, app_pid: self(), login: :manual, children: [receiver, child])

          assert_receive :attached
          {:child, crashing, _, _} = List.keyfind(Supervisor.which_children(pid), :child, 0)
          Process.exit(crashing, :kill)
          assert_receive :attached, 10_000
          echoes("r5")
          :ok = TDL.close("r5")
        end)

      assert log == ""
    end

    # Some events, and time for all of them to go through the session.
    defp known_dead?(name, pid) do
      match?(%{receiver: {^pid, how}} when how in [:dead, :said], handler_state(name))
    end

    defp handler_state(name) do
      :sys.get_state(Registry.get(name, :handler_pid))
    catch
      # Between two of them.
      :exit, _ -> nil
    end

    defp echoes(name, count \\ 3) do
      %{backend_pid: backend, handler_pid: handler} = Registry.get(name)
      for _ <- 1..count, do: send(backend, {:port, {:data, {:eol, @echo}}})
      :sys.get_state(backend)
      :sys.get_state(handler)
      :sys.get_state(handler)
    end

    test "attach/2 to no session" do
      assert {:error, :not_found} = TDL.attach("nobody")
    end
  end

  # How to learn that a session is gone for good, from outside its tree.
  test "a session that gives up brings down the pid of open/3, not with :closed" do
    assert {:ok, pid} = TDL.open("g1", %{}, app_pid: self(), login: :manual)

    log =
      capture_log(fn ->
        give_up("g1", pid)
        # Nothing was started again.
        refute_received {:system_event, :restarted, _}
        wait_until(fn -> Registry.get("g1") == nil end)
      end)

    assert log =~ "g1: the session has stopped by itself"
  end

  defp give_up(name, pid) do
    ref = Process.monitor(pid)
    Application.put_env(:sexy, :tdlib_binary, "/nonexistent/tdlib_json_cli")
    Process.exit(Registry.get(name, :handler_pid), :kill)
    assert_receive {:DOWN, ^ref, :process, ^pid, reason}, 10_000
    refute reason == {:shutdown, :closed}
    wait_until(fn -> not watched?(pid) end)
  end

  # It hears of an end when we do, or a moment later: until then the log has no line of it.
  defp watched?(pid), do: is_map_key(:sys.get_state(TDL.Watcher), pid)

  test "a session is watched on after a crash of the one who says so, and said once" do
    assert {:ok, pid} = TDL.open("g2", %{}, app_pid: self(), login: :manual)
    former = Process.whereis(TDL.Watcher)
    Process.exit(former, :kill)
    wait_until(fn -> Process.whereis(TDL.Watcher) not in [nil, former] end)
    # It has found the session itself, and is told of it again.
    TDL.Watcher.watch("g2", pid)
    assert watched?(pid)
    assert {:monitors, [process: ^pid]} = Process.info(Process.whereis(TDL.Watcher), :monitors)

    log = capture_log(fn -> give_up("g2", pid) end)
    assert log =~ "g2: the session has stopped by itself"
  end

  test "neither close/1 nor a stop of the app is a session that has given up" do
    log =
      capture_log(fn ->
        [pid, _] =
          for name <- ["g3", "g4"] do
            assert {:ok, pid} = TDL.open(name, %{}, app_pid: self(), login: :manual)
            pid
          end

        assert :ok = TDL.close("g3")
        wait_until(fn -> not watched?(pid) end)
        stop_supervised!(Sexy.TDL)
      end)

    refute log =~ "stopped by itself"
  end

  describe "a program that doesn't start" do
    @describetag :tmp_dir

    defp log_of_start(opts) do
      capture_log([level: :error], fn ->
        # So quickly that open/3 may see it already.
        with {:ok, pid} <- TDL.open("n1", %{}, [app_pid: self(), login: :manual] ++ opts) do
          ref = Process.monitor(pid)
          assert_receive {:DOWN, ^ref, :process, ^pid, _reason}, 10_000
        end
      end)
    end

    test "says why, and that is in the log", %{tmp_dir: tmp} do
      program(tmp, "echo 'libc++.so.1: cannot open shared object file' >&2; exit 127")
      assert log_of_start([]) =~ "n1: TDLib didn't start: libc++.so.1: cannot open shared"
    end

    test "because there is no proxychains4 says so too", %{tmp_dir: tmp} do
      path = System.get_env("PATH")
      System.put_env("PATH", tmp)
      on_exit(fn -> System.put_env("PATH", path) end)
      conf = Path.join(tmp, "proxy.conf")
      File.write!(conf, "")

      assert log_of_start(proxy: conf) =~ ~r/n1: TDLib didn't start: .*proxychains4.*not found/
    end

    # A program from a Mac in an image with Linux: the system doesn't run it, and says nothing.
    test "says which one it is, also if it is made for another system", %{tmp_dir: tmp} do
      program(tmp, "")
      path = Path.join(tmp, "program.sh")
      File.write!(path, [<<0x7F, "ELF">>, List.duplicate(0, 60)])

      assert log_of_start([]) =~
               "n1: TDLib didn't start: it ended without a word. The program: #{path}"
    end

    # From then on it may be a text of somebody's.
    test "is one that has said nothing in JSON yet", %{tmp_dir: tmp} do
      program(tmp, ~s(echo '{"@type":"ok"}'; echo 'my passport'; exit 3))
      refute log_of_start([]) =~ "passport"
    end
  end

  test "without Sexy.TDL running there are no sessions, and asking is no crash" do
    stop_supervised!(Sexy.TDL)
    assert Registry.get("s") == nil
    assert Registry.get("s", :tdlib_pid) == nil
    assert Registry.list() == []
    assert Registry.get_worker("s", :sorter) == nil
    assert Registry.list_workers("s") == []
    assert TDL.transmit("s", ~s({"@type":"getMe"})) == {:error, :no_backend}
    assert TDL.attach("s") == {:error, :not_found}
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

  # It goes to the log of the app, whatever form the parameters have.
  test "open without a running Sexy.TDL doesn't show the keys of the account" do
    stop_supervised!(Sexy.TDL)

    keys = %{
      api_hash: "SECRET",
      database_encryption_key: "SECRET",
      database_directory: "/var/lib/account"
    }

    for config <- [
          Map.merge(TDL.default_config(), keys),
          Map.put(keys, :"@type", "setTdlibParameters")
        ] do
      reason = catch_exit(TDL.open("t20", config, app_pid: self()))
      assert Exception.format_exit(reason) =~ "no process"
      refute Exception.format_exit(reason) =~ "SECRET"
    end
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

    # Asks for the parameters like TDLib and takes them once, keeps what it is sent, answers
    # "last", dies on "die". Refuses an api_id of 0.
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
          last) echo '{"@type":"ok","@extra":"last"}' ;;
          *'"@type":"close"'*) echo '#{@closed}' ;;
          *'"api_id":"0"'*) echo '{"@type":"error","code":400,"message":"Valid api_id must be provided","@extra":"sexy_login"}' ;;
          *'"@type":"setTdlibParameters"'*)
            if [ "$taken" ]; then
              echo '{"@type":"error","code":400,"message":"Unexpected setTdlibParameters","@extra":"sexy_login"}'
              continue
            fi
            taken=yes
            echo '{"@type":"ok","@extra":"sexy_login"}'
            echo '#{state.("authorizationStateWaitPhoneNumber")}' ;;
        esac
      done
      """)

      times = fn -> sent |> File.read!() |> String.split("setTdlibParameters") |> length() end

      %{
        config: %{
          TDL.default_config()
          | api_id: "1",
            api_hash: "abc",
            database_directory: Path.join(tmp, "db")
        },
        sent: fn -> times.() - 1 end
      }
    end

    defp assert_state(name) do
      expected = Module.concat(TDL.Object, "AuthorizationState" <> name)

      assert_receive {:recv, %TDL.Object.UpdateAuthorizationState{authorization_state: state}},
                     10_000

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
        assert_receive {:system_event, :port_exited, 3}, 10_000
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

    # A receiver among the children has asked TDLib where it stands, and has answered.
    test "parameters that the app was first with are no refusal", %{config: config, sent: sent} do
      first = fn ->
        :ok = TDL.transmit("l8", config)
        :ignore
      end

      log =
        capture_log([level: :info], fn ->
          child = %{id: :first, start: {:erlang, :apply, [first, []]}}
          {:ok, _pid} = TDL.open("l8", config, app_pid: self(), children: [child])
          TDL.transmit("l8", "last")
          assert_receive {:recv, %TDL.Object.Ok{"@extra": "last"}}, 10_000
        end)

      assert sent.() == 2
      assert_state("WaitPhoneNumber")
      # No question for what TDLib has.
      refute_received {:recv, _}
      assert log =~ "[info] l8: TDLib had its parameters already"
      refute log =~ "[error]"
      TDL.close("l8")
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

      for config <- [%{}, nil, "x", %TDL.Method.GetMe{}, %{api_id: "1"}] do
        assert_raise ArgumentError, ~r/login: :manual/, fn ->
          TDL.open("l7", config, app_pid: self())
        end
      end

      assert_raise ArgumentError, ~r/:login/, fn ->
        TDL.open("l7", config, app_pid: self(), login: :never)
      end

      assert Registry.get("l7") == nil
    end

    # TDLib would take the directory in which the app was started, and Sexy took /tmp/tdlib.
    test "parameters without a folder for the login raise", %{config: config} do
      assert TDL.default_config().database_directory == nil

      for folder <- [nil, "", " \n"],
          nameless = %{config | database_directory: folder},
          map = Sexy.Utils.strip(nameless),
          parameters <- [nameless, map, Map.delete(map, :database_directory)] do
        assert_raise ArgumentError, ~r/:database_directory.*\/tmp\/tdlib/, fn ->
          TDL.open("l8", parameters, app_pid: self())
        end
      end

      assert Registry.get("l8") == nil
    end

    test "those that the app sends itself too, and TDLib gets none of them", context do
      # What open/3 only keeps is the app's own affair, whatever it is.
      {:ok, _pid} = TDL.open("l9", %{7 => nil}, app_pid: self(), login: :manual)
      assert_state("WaitTdlibParameters")

      for folder <- [nil, "", " \n"],
          nameless = %{context.config | database_directory: folder},
          map = Sexy.Utils.strip(nameless),
          parameters <- [nameless, map, Map.delete(map, :database_directory), Jason.encode!(map)] do
        assert_raise ArgumentError, ~r/:database_directory/, fn ->
          TDL.transmit("l9", parameters)
        end
      end

      :ok = TDL.transmit("l9", %TDL.Method.TestCallString{x: "a word like setTdlibParameters"})
      :ok = TDL.transmit("l9", context.config)
      assert_state("WaitPhoneNumber")
      assert context.sent.() == 2
      TDL.close("l9")
    end

    # Where Sexy's own guides had it up to 0.13. The system cleans it up without a word.
    test "a login under /tmp is a warning in the log", %{config: config} do
      log = fn folder, login ->
        config = %{config | database_directory: folder}

        capture_log(fn ->
          {:ok, _pid} = TDL.open("l10", config, app_pid: self(), login: login)

          if login == :manual do
            assert_state("WaitTdlibParameters")
            :ok = TDL.transmit("l10", config)
          end

          assert_state("WaitPhoneNumber")
          :ok = TDL.close("l10")
        end)
      end

      for login <- [:auto, :manual] do
        warning = "l10: the login of this account is in /tmp/tdlib_data/my_account"
        assert log.("/tmp/tdlib_data/my_account", login) =~ warning
        for stays <- ["/srv/tmp/a", "/tmpfiles/a"], do: refute(log.(stays, login) =~ "the login")
      end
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
    [sent, may_close] = for name <- ~w(sent may_close), do: Path.join(tmp, name)
    state = &~s({"@type":"updateAuthorizationState","authorization_state":{"@type":"#{&1}"}})

    program(tmp, """
    echo '#{state.("authorizationStateWaitTdlibParameters")}'
    while IFS= read -r line; do
      printf '%s\\n' "$line" >> '#{sent}'
      case "$line" in
        exit) exit 0 ;;
        *'"@type":"close"'*)
          until [ -e '#{may_close}' ]; do sleep 0.05; done
          echo '#{@closed}' ;;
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

    # Back in the second in which somebody closes the session: nothing to take over, and
    # no reason to crash.
    closing = Task.async(fn -> TDL.close("my_account") end)
    wait_until(fn -> File.read!(sent) =~ ~s("@type":"close") end)
    assert worker.init(api_id: "12345", api_hash: "abc") == :ignore
    File.touch!(may_close)
    assert Task.await(closing, 10_000) == :ok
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
    assert_receive {:recv, %TDL.Object.TestString{value: "0"}}, 10_000
    assert :ok = TDL.close("t12")
  end

  @tag :tmp_dir
  test "the program is started with its log off under proxychains too", %{tmp_dir: tmp} do
    # Neither path is for a shell to read.
    folder = Path.join(tmp, ~S(it's "one" of $HOME; `false`))
    File.mkdir!(folder)
    program(folder, @stand_in)
    conf = Path.join(folder, "proxy.conf")
    File.write!(conf, "")
    proxychains = Path.join(tmp, "proxychains4")
    File.write!(proxychains, ~S(#!/bin/sh
      [ "$1" = -f ] && [ -f "$2" ] && shift 2 && exec "$@"))
    File.chmod!(proxychains, 0o755)

    path = System.get_env("PATH")
    System.put_env("PATH", "#{tmp}:#{path}")
    on_exit(fn -> System.put_env("PATH", path) end)

    assert {:ok, _pid} = TDL.open("t13", %{}, app_pid: self(), login: :manual, proxy: conf)
    assert_receive {:recv, %TDL.Object.TestString{value: "0"}}, 10_000
    assert :ok = TDL.close("t13")
  end

  # Nothing repeats TDLib's first update, and an app logs in on it.
  test "the program's first line reaches the app, after a restart too" do
    assert {:ok, pid} = TDL.open("t14", %{}, app_pid: self(), login: :manual)
    # Listed last started first. A slow start would hide the wrong order.
    assert [{TDL.Backend, _, _, _}, {TDL.Handler, _, _, _}] =
             pid |> Supervisor.which_children() |> Enum.take(-2)

    assert_receive {:recv, %TDL.Object.TestString{}}, 10_000

    System.cmd("kill", ["-9", "#{Registry.get("t14", :tdlib_pid)}"])
    assert_receive {:system_event, :port_exited, 137}, 10_000
    assert_receive {:recv, %TDL.Object.TestString{}}, 10_000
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

  test "transmit to a session that is being started again returns {:error, :no_backend}" do
    assert {:ok, _pid} = TDL.open("t4", %{}, app_pid: self(), login: :manual)
    assert :ok = TDL.transmit("t4", ~s({"@type":"getMe"}))

    # Between two programs.
    Registry.update("t4", port: nil)
    assert {:error, :no_backend} = TDL.transmit("t4", ~s({"@type":"getMe"}))
    assert :ok = TDL.close("t4")
  end

  # The caller writes them itself: no process stands in between that could be busy, or die
  # with them in its queue.
  test "requests of many callers go out whole, each caller's in order" do
    {:ok, _pid} = TDL.open("t10", %{}, app_pid: self(), login: :manual)
    assert_receive {:recv, %TDL.Object.TestString{value: "0"}}, 10_000
    backend = Registry.get("t10", :backend_pid)
    :erlang.suspend_process(backend)

    1..8
    |> Enum.map(fn caller ->
      Task.async(fn ->
        for n <- 1..20,
            do: :ok = TDL.transmit("t10", ~s({"@type":"testString","value":"#{caller} #{n}"}))
      end)
    end)
    |> Task.await_many()

    :erlang.resume_process(backend)

    echoes =
      for _ <- 1..160 do
        assert_receive {:recv, %TDL.Object.TestString{value: text}}, 10_000
        text |> String.split() |> Enum.map(&String.to_integer/1) |> List.to_tuple()
      end

    assert Enum.group_by(echoes, &elem(&1, 0), &elem(&1, 1)) ==
             Map.new(1..8, &{&1, Enum.to_list(1..20)})

    assert :ok = TDL.close("t10")
  end

  test "JSON over several lines is one request" do
    {:ok, _pid} = TDL.open("j1", %{}, app_pid: self(), login: :manual)
    request = %{"@type" => "testString", "value" => "a\nb"}
    :ok = TDL.transmit("j1", Jason.encode!(request, pretty: true))
    assert_receive {:recv, %TDL.Object.TestString{value: "a\nb"}}, 10_000
    assert TDL.close("j1") == :ok
  end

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

    System.cmd("kill", ["-9", "#{Registry.get("t6", :tdlib_pid)}"])

    assert_receive {:system_event, :port_exited, 137}, 10_000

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
    Registry.set("h1", %Registry{app_pid: self(), handler_pid: self()})

    json =
      ~s({"@type":"replyMarkupInlineKeyboard","rows":[[{"@type":"inlineKeyboardButton","text":"Go"}]]})

    TDL.Handler.handle_info({:backend, json}, %TDL.Handler{session: "h1"})

    assert_receive {:recv, %Sexy.TDL.Object.ReplyMarkupInlineKeyboard{rows: [[button]]}}
    assert %Sexy.TDL.Object.InlineKeyboardButton{text: "Go"} = button
  end

  test "a broken line of TDLib is logged without its content, which may be a message" do
    broken = ~s({"@type": "message", "text": "my passport)
    handle = fn -> TDL.Handler.handle_info({:backend, broken}, %TDL.Handler{session: "s"}) end

    log = capture_log([level: :info], handle)
    assert log =~ "s: invalid JSON from backend"
    refute log =~ "passport"
    assert capture_log(handle) =~ "my passport"
  end

  test "an object that Sexy doesn't know stays a map, the update around it arrives" do
    Registry.set("h3", %Registry{app_pid: self(), handler_pid: self()})

    json =
      ~s({"@type":"updateNewMessage","message":{"@type":"message","id":7,) <>
        ~s("content":{"@type":"messageNoSuchTypeYet","text":{"@type":"formattedText","text":"hi"}}}})

    log =
      capture_log(fn ->
        TDL.Handler.handle_info({:backend, json}, %TDL.Handler{session: "h3"})
      end)

    assert_received {:recv, %TDL.Object.UpdateNewMessage{message: message}}
    assert %TDL.Object.Message{id: 7, content: content} = message
    assert %{"@type" => "messageNoSuchTypeYet", "text" => %{"text" => "hi"}} = content
    assert log =~ "messageNoSuchTypeYet"
  end

  test "open/3 raises for a name that the log can't write" do
    for name <- [nil, {:account, 1}, ["account"], %{id: 1}, ""] do
      assert_raise ArgumentError, ~r/name of a session/, fn ->
        TDL.open(name, %{}, app_pid: self(), login: :manual)
      end
    end

    for name <- [:account, 42] do
      assert {:ok, _} = TDL.open(name, %{}, app_pid: self(), login: :manual)
      assert :ok = TDL.close(name)
    end
  end

  test "what Sexy has no struct for reaches the app as TDLib has sent it" do
    Registry.set("h2", %Registry{app_pid: self(), handler_pid: self()})

    log =
      capture_log(fn ->
        for n <- [1, 2] do
          json = ~s({"@type":"updateNoSuchTypeYet","@extra":"asked","ok":{"@type":"ok","n":#{n}}})
          TDL.Handler.handle_info({:backend, json}, %TDL.Handler{session: "h2"})
        end
      end)

    for n <- [1, 2] do
      event = %{"@type" => "updateNoSuchTypeYet", "@extra" => "asked"}
      event = Map.put(event, "ok", %{"@type" => "ok", "n" => n})
      assert_received {:recv, ^event}
    end

    # A TDLib that is newer than the structs may send thousands of them.
    assert [_] = Regex.scan(~r/h2: .*updateNoSuchTypeYet/, log)
  end
end
