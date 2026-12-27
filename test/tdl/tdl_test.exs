defmodule Sexy.TDLTest do
  # fake_tdlib.sh stands in for tdlib_json_cli: a real OS process behind a real
  # Port. The real one is in real_binary_test.exs.
  use ExUnit.Case, async: false

  alias Sexy.TDL
  alias Sexy.TDL.Registry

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
    assert {:ok, pid} = TDL.open("t1", %{}, app_pid: self())
    wait_until(fn -> is_pid(Registry.get("t1", :backend_pid)) end)

    assert :ok = TDL.close("t1")
    refute Process.alive?(pid)
    # give a would-be resurrection a moment to happen, then check it didn't
    Process.sleep(100)
    assert Registry.get("t1") == nil
    assert %{active: 0} = DynamicSupervisor.count_children(Sexy.TDL.AccountVisor)
    assert {:error, :not_found} = TDL.close("t1")
  end

  test "duplicate open returns {:error, {:already_started, pid}}" do
    assert {:ok, pid} = TDL.open("t2", %{}, app_pid: self())
    assert {:error, {:already_started, ^pid}} = TDL.open("t2", %{}, app_pid: self())
    assert :ok = TDL.close("t2")
  end

  test "of several opens at once one wins, the others leave its session alone" do
    for i <- 1..20 do
      name = "race#{i}"

      opened =
        1..4
        |> Enum.map(fn n ->
          receiver = spawn_link(fn -> Process.sleep(:infinity) end)
          {receiver, Task.async(fn -> TDL.open(name, %{n: n}, app_pid: receiver) end)}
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
    assert {:ok, pid} = TDL.open("t16", %{}, app_pid: self())
    Application.put_env(:sexy, :tdlib_binary, "/nonexistent/tdlib_json_cli")
    assert {:error, {:already_started, ^pid}} = TDL.open("t16", %{}, app_pid: self())
    assert %{supervisor_pid: ^pid} = Registry.get("t16")
  end

  test "open with a broken binary fails synchronously and cleans up" do
    Application.put_env(:sexy, :tdlib_binary, "/nonexistent/tdlib_json_cli")
    assert {:error, _reason} = TDL.open("t3", %{}, app_pid: self())
    assert Registry.get("t3") == nil
  end

  # Same wrapper shape as every other port failure (e.g. the broken binary
  # above): the caller must not need a special case for a missing proxy.conf.
  test "open with a missing proxy.conf fails synchronously like any other port error" do
    assert {:error,
            {:shutdown,
             {:failed_to_start_child, Sexy.TDL.Backend, {:port_failed, :proxy_conf_missing}}}} =
             TDL.open("t7", %{}, app_pid: self(), proxy: "/nonexistent/proxy.conf")

    assert Registry.get("t7") == nil
  end

  test "open with proxy: true is rejected — the option is a path now" do
    assert {:error,
            {:shutdown,
             {:failed_to_start_child, Sexy.TDL.Backend, {:port_failed, {:bad_proxy_option, true}}}}} =
             TDL.open("t8", %{}, app_pid: self(), proxy: true)

    assert Registry.get("t8") == nil
  end

  # A command sent later leaves TDLib logging everything until then, into the pipe
  # its first answers use.
  test "the program is started with its log off" do
    assert {:ok, _pid} = TDL.open("t12", %{}, app_pid: self())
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

    assert {:ok, _pid} = TDL.open("t13", %{}, app_pid: self(), proxy: conf)
    assert_receive {:recv, %TDL.Object.TestString{value: "0"}}, 2_000
    assert :ok = TDL.close("t13")
  end

  # Nothing repeats TDLib's first update, and an app logs in on it.
  test "the program's first line reaches the app, after a restart too" do
    assert {:ok, pid} = TDL.open("t14", %{}, app_pid: self())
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

    assert {:ok, _pid} = TDL.open("t15", %{}, app_pid: self())
    assert is_integer(Registry.get("t15", :tdlib_pid))
    assert :ok = TDL.close("t15")
  end

  test "registry holds the live os pids of the spawned process" do
    assert {:ok, _pid} = TDL.open("t9", %{}, app_pid: self())
    wait_until(fn -> is_integer(Registry.get("t9", :tdlib_pid)) end)

    %{shell_pid: shell_pid, tdlib_pid: tdlib_pid} = Registry.get("t9")
    assert is_integer(shell_pid)
    assert {_out, 0} = System.cmd("ps", ["-p", Integer.to_string(tdlib_pid), "-o", "pid="])

    assert :ok = TDL.close("t9")
  end

  test "transmit to a stale/dead backend pid returns {:error, :no_backend}" do
    assert {:ok, _pid} = TDL.open("t4", %{}, app_pid: self())
    wait_until(fn -> is_pid(Registry.get("t4", :backend_pid)) end)

    # live backend: command written to the port → :ok
    assert :ok = TDL.transmit("t4", ~s({"@type":"getMe"}))

    dead = spawn(fn -> :ok end)
    wait_until(fn -> not Process.alive?(dead) end)
    Registry.update("t4", backend_pid: dead)

    assert {:error, :no_backend} = TDL.transmit("t4", ~s({"@type":"getMe"}))
    assert :ok = TDL.close("t4")
  end

  test "transmit exit (timeout / backend death mid-call) keeps its shape, drops the payload" do
    secret = ~s({"@type":"checkAuthenticationPassword","password":"hunter2"})
    Registry.set("t10", %Registry{name: "t10"})
    dying = spawn(fn -> receive do: ({:"$gen_call", _, _} -> exit(:boom)) end)
    Registry.update("t10", backend_pid: dying)

    reason = catch_exit(TDL.transmit("t10", secret))

    assert {:boom, {GenServer, :call, [^dying, {:transmit, {:redacted, size}}, 5000]}} = reason
    assert size == byte_size(secret)
    refute inspect(reason) =~ "hunter2"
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
    assert {:ok, pid} = TDL.open("t5", %{}, app_pid: self())
    wait_until(fn -> Registry.get("t5", :supervisor_pid) == pid end)

    Process.exit(pid, :kill)
    wait_until(fn -> Registry.get("t5") == nil end)
  end

  test "port death notifies the app and restarts the Backend/Handler pair" do
    assert {:ok, _pid} = TDL.open("t6", %{}, app_pid: self())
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

  test "unknown @type from tdlib is logged and dropped, not crashed" do
    Registry.set("h2", %Registry{app_pid: self()})

    Sexy.TDL.Handler.handle_info({:backend, ~s({"@type":"noSuchTypeEver","x":1})}, "h2")

    refute_receive {:recv, _}, 100
  end
end
