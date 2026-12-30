defmodule Sexy.Bot.DeliveryTest do
  # The whole bot against a Telegram that keeps updates the way the real one does
  # (checked on api.telegram.org): an update is given out again and again until
  # getUpdates comes with a higher offset, at most 100 at a time.
  use ExUnit.Case, async: false

  import ExUnit.CaptureLog

  alias Sexy.Bot.{Config, Updates}

  @moduletag :capture_log

  defmodule Telegram do
    use Agent

    @new %{pending: [], polls: 0, asked: nil, at: 0}
    def start_link(_), do: Agent.start_link(fn -> @new end, name: __MODULE__)

    # [{id, chat, text}]
    def put(updates) do
      new =
        for {id, chat, text} <- updates,
            do: %{update_id: id, message: %{text: text, chat: %{id: chat}}}

      Agent.update(__MODULE__, &%{&1 | pending: &1.pending ++ new})
    end

    def forget, do: Agent.update(__MODULE__, &%{&1 | pending: []})

    # A press of a button after 150 seconds.
    def expire(id),
      do:
        Agent.update(__MODULE__, fn s ->
          update_in(s.pending, &Enum.reject(&1, fn u -> u.update_id == id end))
        end)

    def pending, do: Agent.get(__MODULE__, fn s -> Enum.map(s.pending, & &1.update_id) end)
    def polls, do: Agent.get(__MODULE__, & &1.polls)

    def get(offset, limit) do
      Agent.get_and_update(__MODULE__, fn s ->
        # An offset from before the ids started anew confirms nothing.
        future? = s.pending != [] and offset > List.last(s.pending).update_id + 1

        pending =
          if future?, do: s.pending, else: Enum.filter(s.pending, &(&1.update_id >= offset))

        # process_get_updates_query in Client.cpp of telegram-bot-api
        now = System.monotonic_time(:millisecond)
        limit = if offset == s.asked and now < s.at + 500, do: 1, else: limit
        given = Enum.take(pending, limit)
        # The long poll is shortened here. The real one has taken a second by then.
        asked = if given != [], do: offset

        {given, %{s | pending: pending, polls: s.polls + 1, asked: asked, at: now}}
      end)
    end
  end

  defmodule Session do
    @behaviour Sexy.Bot.Session

    @impl true
    def handle_message(%{update_id: id, message: %{text: text}}) do
      say({:started, id})
      act(text)
      say({:done, id})
    end

    defp act("sleep " <> ms), do: ms |> String.to_integer() |> Process.sleep()
    # Until the test opens it, or for so long.
    defp act("gate"), do: act("gate 60000")

    defp act("gate " <> ms) do
      until = System.monotonic_time(:millisecond) + String.to_integer(ms)

      Stream.repeatedly(fn -> Process.sleep(5) end)
      |> Enum.find(fn _ ->
        :persistent_term.get({__MODULE__, :gate}, :closed) == :open or
          System.monotonic_time(:millisecond) > until
      end)
    end

    defp act("hang") do
      say({:hangs, self()})
      Process.sleep(:infinity)
    end

    defp act("raise"), do: raise("boom")
    defp act("die"), do: Process.exit(self(), :kill)

    # Takes whatever comes.
    defp act("receive") do
      receive do
        _ -> :ok
      after
        100 -> :ok
      end
    end

    # A crash that comes through a link, a moment after the handler has returned.
    defp act("link") do
      spawn_link(fn ->
        Process.sleep(20)
        exit(:linked_crash)
      end)
    end

    defp act(_), do: :ok

    defp say(message), do: send(:persistent_term.get(__MODULE__), message)

    @impl true
    def get_message_id(_), do: nil
    @impl true
    def on_message_sent(_, _, _, _), do: :ok
    @impl true
    def handle_command(_), do: :ok
    @impl true
    def handle_query(_), do: :ok
    @impl true
    def handle_chat_member(_), do: :ok
  end

  setup do
    bypass = Bypass.open()
    start_supervised!(Telegram)
    :persistent_term.put(Session, self())

    Bypass.stub(bypass, "POST", "/botx/getUpdates", fn conn ->
      {:ok, body, conn} = Plug.Conn.read_body(conn)
      %{"offset" => offset} = asked = Jason.decode!(body)
      result = Telegram.get(offset, asked["limit"] || 100)
      # The long poll, shortened.
      if result == [], do: Process.sleep(20)

      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(
        :persistent_term.get({Session, :answer}, 200),
        Jason.encode!(%{ok: true, result: result})
      )
    end)

    on_exit(fn ->
      for key <- [:gate, :answer], do: :persistent_term.erase({Session, key})
      forget_everything()
    end)

    %{url: "http://localhost:#{bypass.port}", bypass: bypass}
  end

  # As in a new VM.
  defp forget_everything do
    for {{Sexy.Bot, _} = key, _} <- :persistent_term.get(), do: :persistent_term.erase(key)
    Registry.delete_meta(Sexy.Bot.Registry, {:offset, Config.id("x")})
  end

  defp start_bot(url) do
    {:ok, bot} = Sexy.Bot.start_link(token: "x", session: Session, api_url: url)
    Process.unlink(bot)
    on_exit(fn -> if Process.alive?(bot), do: kill(bot) end)
    bot
  end

  # kill -9 of the VM, as far as the bot can tell.
  defp kill(bot) do
    pids = [bot | tree(bot)]
    left = pids ++ supervisors()

    # Each of `supervisors/0` says that its queue was killed.
    capture_log(fn ->
      for pid <- pids, do: Process.exit(pid, :kill)
      wait_until(fn -> not Enum.any?(left, &Process.alive?/1) end)
    end)

    forget_everything()
  end

  # Those of the handlers. Each is linked to its queue and ends after it, and after its handler.
  defp supervisors do
    for {_, queue, _, _} <- PartitionSupervisor.which_children(Sexy.Bot.Dispatchers),
        {:links, links} <- [Process.info(queue, :links)],
        pid <- links -- [Process.whereis(Sexy.Bot.Dispatchers)],
        do: pid
  end

  defp tree(supervisor) do
    for {_id, pid, type, modules} <- Supervisor.which_children(supervisor), is_pid(pid) do
      if type == :supervisor and modules != [Task.Supervisor], do: [pid | tree(pid)], else: [pid]
    end
    |> List.flatten()
  end

  defp partition(chat),
    do: GenServer.whereis({:via, PartitionSupervisor, {Sexy.Bot.Dispatchers, chat}})

  # `how` ends the part of the bot with this name. Returns once another runs in its place.
  defp restart(name, how) do
    pid = Process.whereis(name)
    how.(pid)
    wait_until(fn -> Process.whereis(name) not in [nil, pid] end)
  end

  defp wait_until(fun, tries \\ 250) do
    cond do
      fun.() -> :ok
      tries == 0 -> flunk("condition not met in time")
      true -> Process.sleep(20) && wait_until(fun, tries - 1)
    end
  end

  defp done do
    ids = messages(:done)
    messages(:started)
    ids
  end

  defp messages(kind) do
    receive do
      {^kind, id} -> [id | messages(kind)]
    after
      0 -> []
    end
  end

  defp open_gate, do: :persistent_term.put({Session, :gate}, :open)

  # Another chat for the same partition, and one for another.
  defp chats do
    [first | others] = Enum.to_list(1..200)
    same = Enum.find(others, &(partition(&1) == partition(first)))
    {first, same, Enum.find(others, &(partition(&1) != partition(first)))}
  end

  # Handlers wait for the network, not for a processor: on a server with one core one slow
  # handler held up every chat.
  test "there are at least 16 queues, however few cores there are", %{url: url} do
    bot = start_bot(url)
    assert PartitionSupervisor.partitions(Sexy.Bot.Dispatchers) >= 16
    Supervisor.stop(bot)
  end

  test "a stop loses nothing and repeats nothing", %{url: url} do
    bot = start_bot(url)
    Telegram.put(for id <- 1..10, do: {id, 7, "sleep 30"})
    assert_receive {:started, 1}, 2_000
    # A poll that would confirm the batch under the old rule.
    polls = Telegram.polls()
    wait_until(fn -> Telegram.polls() > polls end)

    :ok = Supervisor.stop(bot)
    assert done() == Enum.to_list(1..10)
    assert Telegram.pending() == []

    bot = start_bot(url)
    Telegram.put([{11, 7, "hi"}])
    assert_receive {:done, 11}, 2_000
    assert_received {:started, 11}
    refute_received {:started, _}
    Supervisor.stop(bot)
  end

  test "after a crash of the VM Telegram gives the unfinished ones again", %{url: url} do
    bot = start_bot(url)
    Telegram.put(for id <- 1..10, do: {id, 7, "sleep 50"})
    assert_receive {:done, 2}, 2_000
    kill(bot)
    before = done()
    assert length(before) < 8

    bot = start_bot(url)
    assert_receive {:done, 10}, 3_000

    assert Enum.sort(Enum.uniq([2, 10] ++ before ++ done())) |> Enum.reject(&(&1 == 1)) ==
             Enum.to_list(2..10)

    Supervisor.stop(bot)
    assert Telegram.pending() == []
  end

  test "a crash of the poller repeats nothing", %{url: url} do
    bot = start_bot(url)
    Telegram.put(for id <- 1..10, do: {id, 7, "sleep 40"})
    assert_receive {:started, 2}, 2_000
    poller = Process.whereis(Sexy.Bot.Poller)
    Process.exit(poller, :kill)
    wait_until(fn -> Process.whereis(Sexy.Bot.Poller) not in [nil, poller] end)

    Telegram.put([{11, 7, "hi"}])
    assert_receive {:done, 11}, 3_000
    assert Enum.sort([11 | done()]) == Enum.to_list(1..11)
    Supervisor.stop(bot)
  end

  # Which updates are unfinished has to outlive every process of the bot by itself. Else the next
  # poll tells Telegram to forget what waits in the queues, and it is gone with them.
  test "what waits in a queue is not forgotten with another process of the bot", %{url: url} do
    bot = start_bot(url)
    {chat, same, _other} = chats()
    Telegram.put([{1, chat, "gate"}, {2, same, "hi"}])
    assert_receive {:started, 1}, 2_000
    wait_until(fn -> Updates.holder(2) == partition(chat) end)

    for part <- [Config, Sexy.Bot.TaskSupervisor, Sexy.Bot.Poller] do
      restart(part, &Process.exit(&1, :kill))
      polls = Telegram.polls()
      wait_until(fn -> Telegram.polls() > polls + 1 end)
      assert {part, Telegram.pending()} == {part, [1, 2]}
    end

    # So they come again if their queue is next. The handler ends a moment after it.
    handlers = supervisors()
    Process.exit(partition(chat), :kill)
    wait_until(fn -> not Enum.all?(handlers, &Process.alive?/1) end)
    open_gate()
    assert_receive {:done, 2}, 5_000
    assert_receive {:done, 1}
    Supervisor.stop(bot)
    assert {done(), Telegram.pending()} == {[], []}
  end

  # The first bot may leave nobody who says where the second has to begin.
  test "the next bot in this VM has all that is unfinished, whoever was killed", %{url: url} do
    for {before, victims, id} <- [
          {[], [Sexy.Bot], 1},
          {[], [Config, Sexy.Bot], 3},
          {[Config], [Sexy.Bot], 5}
        ] do
      bot = start_bot(url)
      {chat, same, _other} = chats()
      Telegram.put([{id, chat, "gate"}, {id + 1, same, "hi"}])
      assert_receive {:started, ^id}, 2_000
      for name <- before, do: restart(name, &Process.exit(&1, :kill))
      polls = Telegram.polls()
      wait_until(fn -> Telegram.polls() > polls + 1 end)

      parts = [bot | tree(bot)]
      # Else it might start Config again before it is killed itself.
      :sys.suspend(bot)

      log =
        capture_log(fn ->
          for name <- victims, do: Process.exit(Process.whereis(name), :kill)
          wait_until(fn -> not Enum.any?(parts, &Process.alive?/1) end)
        end)

      # Config says so, unless it is a victim itself.
      assert log =~ "2 updates are unfinished. Telegram brings them again" ==
               (victims == [Sexy.Bot])

      bot = start_bot(url)
      open_gate()
      assert_receive {:done, next} when next == id + 1, 5_000
      Supervisor.stop(bot)
      assert {done(), Telegram.pending()} == {[id], []}
      :persistent_term.erase({Session, :gate})
    end
  end

  # The queues go on for a moment, and their handlers find nothing of the bot any more, neither
  # its session nor its address.
  test "what a handler does after its bot was killed doesn't count", %{url: url} do
    bot = start_bot(url)
    {chat, same, _other} = chats()
    Telegram.put([{1, chat, "gate"}, {2, same, "hi"}])
    assert_receive {:started, 1}, 2_000
    wait_until(fn -> Updates.holder(2) == partition(chat) end)

    # Those who end the queues, and say what is unfinished, get to it later.
    slow = for name <- [Config, Sexy.Bot.Dispatchers], do: Process.whereis(name)
    queue = partition(chat)
    ref = Process.monitor(bot)

    log =
      capture_log(fn ->
        for pid <- slow, do: :erlang.suspend_process(pid)
        Process.exit(bot, :kill)
        assert_receive {:DOWN, ^ref, _, _, _}
        open_gate()
        assert_receive {:done, 1}, 2_000
        GenServer.call(queue, :finish)
        for pid <- slow, do: :erlang.resume_process(pid)
        wait_until(fn -> not Enum.any?(slow, &Process.alive?/1) end)
      end)

    assert log =~ "2 updates are unfinished"
    start_bot(url)
    for id <- [1, 2], do: assert_receive({:done, ^id}, 5_000)
  end

  # One that outlives its bot for a moment would find the next bot under the same name, and
  # what it does there would count as done, or as closed, for that one.
  test "poller and queues have the table of their bot, whatever its name leads to", %{url: url} do
    start_bot(url)
    {chat, same, other} = chats()
    Telegram.put([{1, chat, "gate"}])
    assert_receive {:started, 1}, 2_000

    next = Updates.new()
    :persistent_term.put({Sexy.Bot, :updates}, next)
    Telegram.put([{2, same, "hi"}, {3, other, "hi"}])
    polls = Telegram.polls()
    wait_until(fn -> Telegram.polls() > polls + 1 end)
    open_gate()
    assert_receive {:done, 1}, 2_000
    # Its bot has ended, as far as these can see.
    refute_receive {:started, _}, 100
    assert :ets.tab2list(next) == []
  end

  # OTP asks a supervisor for its children once more then.
  test "a release that is upgraded while it runs keeps its bot at work", %{url: url} do
    bot = start_bot(url)
    {chat, same, _other} = chats()
    Telegram.put([{1, chat, "gate"}])
    assert_receive {:started, 1}, 2_000

    :sys.suspend(bot)
    :ok = :sys.change_code(bot, Sexy.Bot, nil, [])
    :sys.resume(bot)
    restart(Config, &Process.exit(&1, :kill))

    Telegram.put([{2, same, "hi"}])
    open_gate()
    for id <- [1, 2], do: assert_receive({:done, ^id}, 2_000)
    wait_until(fn -> Telegram.pending() == [] end)
    refute_received {:started, 1}
  end

  test "Config that fails by itself is no stop of the bot", %{url: url} do
    bot = start_bot(url)
    Telegram.put([{1, 7, "gate"}])
    assert_receive {:started, 1}, 2_000

    # No such request: raises in Config, which runs terminate/2.
    log = capture_log(fn -> restart(Config, &catch_exit(GenServer.call(&1, :no_such_call))) end)
    assert log =~ "no_such_call"
    refute log =~ "at the stop"

    open_gate()
    assert_receive {:done, 1}, 2_000
    Supervisor.stop(bot)
    assert Telegram.pending() == []
  end

  # After the fourth failure within five seconds its supervisor gives up, and Config, which
  # clears up at a stop, is the one that isn't there.
  test "a bot that has given up sends nothing any more", %{url: url} do
    bot = start_bot(url)
    ref = Process.monitor(bot)
    fail = &catch_exit(GenServer.call(&1, :no_such_call))

    capture_log(fn ->
      for _ <- 1..3, do: restart(Config, fail)
      fail.(Config)
      assert_receive {:DOWN, ^ref, _, _, _}, 2_000
    end)

    assert_raise ArgumentError, "Sexy.Bot isn't running", fn -> Sexy.Bot.get_me() end
  end

  test "an update that a killed poller has taken and not queued isn't left behind", %{url: url} do
    start_bot(url)
    {_, ref} = spawn_monitor(fn -> Updates.take?(1, 60_000) end)
    assert_receive {:DOWN, ^ref, _, _, :normal}
    Telegram.put([{1, 1, "a"}])
    assert_receive {:done, 1}, 5_000
    # Nor does it stay with Telegram, which would give it again at the next start.
    wait_until(fn -> Telegram.pending() == [] end)
  end

  # The other way round no test would fail by itself: Telegram would only now and then forget
  # an update that nobody has.
  test "the offset moves behind a batch when all of it has rows, not before", %{url: url} do
    start_bot(url)
    calls = [{Updates, :take?, 2}, {Updates, :seen, 1}]
    for call <- calls, do: :erlang.trace_pattern(call, true, [])
    :erlang.trace(Process.whereis(Sexy.Bot.Poller), true, [:call])
    Telegram.put(for id <- 1..3, do: {id, id, "a"})

    steps =
      for _ <- 1..4 do
        assert_receive {:trace, _, :call, {_, step, [id | _]}}, 2_000
        {step, id}
      end

    assert steps == [take?: 1, take?: 2, take?: 3, seen: 3]
    for call <- calls, do: :erlang.trace_pattern(call, false, [])
  end

  test "a killed partition gets its updates again, in order", %{url: url} do
    bot = start_bot(url)
    Telegram.put(for id <- 1..6, do: {id, 7, "sleep 60"})
    assert_receive {:started, 2}, 2_000
    Process.exit(partition(7), :kill)

    assert_receive {:done, 6}, 3_000
    assert done() == [1, 2, 3, 4, 5]
    wait_until(fn -> Telegram.pending() == [] end)
    Supervisor.stop(bot)
  end

  test "an update that kills its partition each time is given up, aloud", %{url: url} do
    bot = start_bot(url)

    log =
      capture_log(fn ->
        Telegram.put([{1, 7, "die"}, {2, 7, "hi"}, {3, 7, "raise"}, {4, 7, "hi"}])
        assert_receive {:done, 4}, 4_000
        wait_until(fn -> Telegram.pending() == [] end)
      end)

    assert log =~ "update 1 "
    assert done() == [2]
    assert Process.alive?(bot)
    Supervisor.stop(bot)
  end

  # A limit of memory for example, which ends the process at once.
  test "handlers that are killed take no other along", %{url: url} do
    bot = start_bot(url)
    queues = for chat <- 1..12, do: partition(chat)
    assert queues == Enum.uniq(queues)
    Telegram.put(for id <- 1..8, do: {id, id, "sleep 600"})
    for id <- 1..8, do: assert_receive({:started, ^id}, 2_000)

    capture_log(fn ->
      Telegram.put(for id <- 9..12, do: {id, id, "die"})
      Telegram.put(for id <- 13..24, do: {id, id - 12, "hi"})
      for id <- 13..24, do: assert_receive({:done, ^id}, 4_000)
    end)

    for id <- 1..8, do: assert_received({:done, ^id})
    started = Enum.frequencies(messages(:started))
    assert started == Map.merge(Map.new(13..24, &{&1, 1}), Map.new(9..12, &{&1, 2}))
    assert for(chat <- 1..12, do: partition(chat)) == queues
    wait_until(fn -> Telegram.pending() == [] end)
    Supervisor.stop(bot)
  end

  # Telegram doesn't have it any more, so nobody would bring it again.
  test "one that the bot has gone on without comes through if the handler before it is killed",
       %{url: url} do
    bot = start_bot(url)
    {stuck, same, _other} = chats()
    Telegram.put([{1, stuck, "hang"}, {2, same, "hi"}])
    assert_receive {:hangs, first}, 2_000
    wait_until(fn -> Updates.holder(2) == partition(same) end)

    log =
      capture_log(fn ->
        wait_until(fn -> Updates.let_go(2, 0) > 0 end)
        wait_until(fn -> Telegram.pending() == [] end)
        Process.exit(first, :kill)
        assert_receive {:hangs, second}, 2_000
        Process.exit(second, :kill)
        assert_receive {:done, 2}, 2_000
      end)

    refute log =~ "lost:"
    Supervisor.stop(bot)
  end

  test "a `receive` that takes whatever comes takes nothing of another chat", %{url: url} do
    bot = start_bot(url)
    {chat, same, _other} = chats()
    Telegram.put([{1, chat, "receive"}, {2, same, "hi"}, {3, chat, "receive"}, {4, same, "hi"}])
    assert_receive {:done, 4}, 2_000
    assert done() == [1, 2, 3]
    wait_until(fn -> Telegram.pending() == [] end)
    Supervisor.stop(bot)
  end

  test "a crash linked to a handler leaves the queue alone", %{url: url} do
    bot = start_bot(url)
    holder = partition(7)
    Telegram.put([{1, 7, "link"}, {2, 7, "sleep 60"}, {3, 7, "hi"}])
    assert_receive {:done, 3}, 2_000
    assert done() == [1, 2]
    assert partition(7) == holder
    Supervisor.stop(bot)
  end

  # More than Telegram gives out at a time, and handlers slower than a poll: work, not
  # a handler that is stuck.
  test "a long queue stays with Telegram until it is worked off", %{url: url} do
    bot = start_bot(url)
    Telegram.put(for id <- 1..150, do: {id, rem(id, 60), "gate"})
    assert_receive {:started, _}, 2_000
    polls = Telegram.polls()
    wait_until(fn -> Telegram.polls() > polls + 5 end)
    kill(bot)
    assert length(Telegram.pending()) == 150

    open_gate()
    bot = start_bot(url)
    wait_until(fn -> Telegram.pending() == [] end)
    assert Enum.sort(done()) == Enum.to_list(1..150)
    Supervisor.stop(bot)
  end

  test "at the end of its time a stop starts nothing more, however many are busy", %{url: url} do
    bot = start_bot(url)
    :sys.replace_state(Sexy.Bot.Poller, &%{&1 | finish_within: 500})
    queues = PartitionSupervisor.partitions(Sexy.Bot.Dispatchers)
    Telegram.put(for id <- 1..80, do: {id, rem(id, 40), "gate 800"})
    assert_receive {:started, _}, 2_000

    {time, :ok} = :timer.tc(fn -> Supervisor.stop(bot) end)
    assert time < 1_500_000
    # One in each partition, and nothing after it.
    assert length(messages(:started)) < queues
    assert length(Telegram.pending()) == 80

    open_gate()
    bot = start_bot(url)
    wait_until(fn -> Telegram.pending() == [] end)
    assert Enum.sort(done()) == Enum.to_list(1..80)
    Supervisor.stop(bot)
  end

  test "a crash of the poller's own code is no stop", %{url: url} do
    bot = start_bot(url)
    Telegram.put([{1, 7, "sleep 600"} | for(id <- 2..10, do: {id, id, "hi"})])
    assert_receive {:started, 1}, 2_000
    wait_until(fn -> Telegram.polls() > 3 end)

    # No such request: raises in the poller, which runs terminate/2.
    {time, _} = :timer.tc(fn -> catch_exit(GenServer.call(Sexy.Bot.Poller, :no_such_call)) end)
    assert time < 300_000
    wait_until(fn -> Telegram.pending() == [] end)
    assert Enum.sort(done()) == Enum.to_list(1..10)
    Supervisor.stop(bot)
  end

  test "a poller that is stopped alone doesn't leave the bot deaf", %{url: url} do
    bot = start_bot(url)
    :sys.replace_state(Sexy.Bot.Poller, &%{&1 | finish_within: 100})
    Telegram.put(for id <- 1..5, do: {id, 7, "sleep 150"})
    assert_receive {:started, 1}, 2_000

    :ok = GenServer.stop(Sexy.Bot.Poller)
    Telegram.put([{6, 7, "hi"}])
    assert_receive {:done, 6}, 4_000
    assert done() == [1, 2, 3, 4, 5]
    wait_until(fn -> Telegram.pending() == [] end)
    Supervisor.stop(bot)
  end

  # Ten bots: the partition has to die while the poller is still handing out.
  test "a partition that dies meanwhile doesn't change the order in a chat", %{url: url} do
    for round <- 1..10 do
      bot = start_bot(url)
      first = round * 1_000
      Telegram.put([{first, 7, "die"} | for(id <- 1..90, do: {first + id, 7, "hi"})])
      assert_receive {:done, id} when id == first + 90, 4_000
      assert done() == Enum.to_list((first + 1)..(first + 89))
      Supervisor.stop(bot)
    end
  end

  test "ids that start anew behind a handler that hangs are handled once", %{url: url} do
    bot = start_bot(url)
    {stuck, _same, other} = chats()
    Telegram.put([{9_000, stuck, "hang"}])
    assert_receive {:started, 9_000}, 2_000
    Telegram.forget()
    # More than one window of them.
    Telegram.put(for id <- 100..350, do: {id, other, "hi"})
    assert_receive {:done, 350}, 4_000
    polls = Telegram.polls()
    wait_until(fn -> Telegram.polls() > polls + 3 end)
    assert done() == Enum.to_list(100..349)
    assert Telegram.pending() == []
    kill(bot)
  end

  test "a handler that hangs doesn't stop the bot", %{url: url} do
    bot = start_bot(url)
    :sys.replace_state(Sexy.Bot.Poller, &%{&1 | stuck_after: 300})
    {stuck, _same, other} = chats()

    log =
      capture_log(fn ->
        Telegram.put([{1, stuck, "hang"}, {2, stuck, "hi"}])
        Telegram.put(for id <- 3..350, do: {id, other, "hi"})
        assert_receive {:done, 350}, 10_000
      end)

    assert log =~ "update 1 "
    assert length(done()) == 347

    # Telegram has been told to forget these two, so they go with their queue.
    log =
      capture_log(fn ->
        Process.exit(partition(stuck), :kill)
        wait_until(fn -> Updates.holder(1) == nil end)
      end)

    assert log =~ "2 updates are lost, the first is update 1: the process that had them died"
    assert Sexy.Bot.health().behind_since == nil
    kill(bot)
  end

  # It waited for that one for good, and stood still once a hundred others were done.
  test "an update that Telegram has forgotten holds nobody up", %{url: url} do
    bot = start_bot(url)
    {chat, _same, other} = chats()
    Telegram.put([{1, chat, "gate"}, {2, chat, "hi"}, {3, chat, "hi"}])
    wait_until(fn -> Updates.holder(3) == partition(chat) end)
    Telegram.expire(2)
    # Its handler comes yet, as long as its queue lives.
    wait_until(fn -> Updates.holder(2) == :let_go end)
    assert Updates.holder(3) == partition(chat)

    log =
      capture_log(fn ->
        Process.exit(partition(chat), :kill)
        open_gate()
        Telegram.put(for id <- 4..250, do: {id, other, "hi"})
        assert_receive {:done, 250}, 10_000
        wait_until(fn -> Telegram.pending() == [] end)
      end)

    assert log =~ "update 2 is lost"
    assert Enum.sort(done()) == [1 | Enum.to_list(3..249)]
    Supervisor.stop(bot)
  end

  describe "a bot that is behind" do
    setup %{url: url} do
      bot = start_bot(url)
      :sys.replace_state(Sexy.Bot.Poller, &%{&1 | behind_after: 300})
      %{bot: bot}
    end

    test "says so once, with the update and the place where its handler stands", %{bot: bot} do
      {stuck, same, _other} = chats()
      assert Sexy.Bot.health().behind_since == nil

      log =
        capture_log(fn ->
          Telegram.put([{1, stuck, "hang"}, {2, same, "hi"}])
          wait_until(fn -> behind_for() > 300 end)
          polls = Telegram.polls()
          wait_until(fn -> Telegram.polls() > polls + 5 end)
        end)

      assert [_, said] = String.split(log, "update 1 came ")
      assert said =~ "ago and isn't finished, with 1 more behind it. Its handler has been at work"
      assert said =~ "in Sexy.Bot.DeliveryTest.Session.handle_message/1 and stands at"
      assert said =~ "Process.sleep/1"
      refute log =~ "all chats"
      refute log =~ "hang"
      kill(bot)
    end

    # The updates in work are never old here. Those that are wait with Telegram.
    test "is one whose Telegram always has a hundred for it", %{bot: bot} do
      log =
        capture_log(fn ->
          Telegram.put(for id <- 1..300, do: {id, 7, "sleep 5"})
          wait_until(fn -> Sexy.Bot.health().behind_since != nil end)
          since = Sexy.Bot.health().behind_since
          assert_receive {:done, 150}, 30_000
          assert DateTime.diff(Sexy.Bot.health().behind_since, since, :millisecond) in -200..200
        end)

      assert log =~ "all chats wait"
      assert_receive {:done, 300}, 30_000
      wait_until(fn -> Sexy.Bot.health().behind_since == nil end)
      Supervisor.stop(bot)
    end

    test "is well again as soon as nothing old is left, and can fall behind once more",
         %{bot: bot} do
      log =
        capture_log(fn ->
          for id <- 1..2 do
            Telegram.put([{id, 7, "sleep 500"}])
            assert_receive {:done, ^id}, 2_000
            wait_until(fn -> Telegram.pending() == [] end)
          end
        end)

      assert length(String.split(log, "isn't finished")) == 3
      Supervisor.stop(bot)
    end

    defp behind_for do
      since = Sexy.Bot.health().behind_since
      if since, do: DateTime.diff(DateTime.utc_now(), since, :millisecond), else: 0
    end
  end

  test "the log says what a stop has cut off, and nothing if it hasn't", %{url: url} do
    stop = fn bot -> capture_log(fn -> :ok = Supervisor.stop(bot) end) end

    bot = start_bot(url)
    Telegram.put([{1, 7, "sleep 50"}])
    assert_receive {:started, 1}, 2_000
    refute stop.(bot) =~ "at the stop"

    # One that is done is nothing to wait for, also before Telegram has heard of it.
    bot = start_bot(url)
    :sys.suspend(Sexy.Bot.Poller)
    Sexy.Bot.Poller.hand_out(%{update_id: 1, message: %{text: "hi", chat: %{id: 7}}})
    wait_until(fn -> Updates.done?(1) end)
    :sys.resume(Sexy.Bot.Poller)
    refute stop.(bot) =~ "unfinished"

    bot = start_bot(url)
    :sys.replace_state(Sexy.Bot.Poller, &%{&1 | finish_within: 50})
    Telegram.put([{2, 7, "sleep 1500"}, {3, 7, "hi"}])
    assert_receive {:started, 2}, 2_000
    log = stop.(bot)
    # A stop may be cut off before its end.
    assert log =~
             ~r/stopping, 2 updates are unfinished: up to 0 s for the handlers.*at the stop/s

    assert log =~
             "2 updates are unfinished. Telegram brings them again at the next start. It keeps"

    assert Telegram.pending() == [2, 3]
  end

  # Each queue has processes of its own, and they end with it.
  test "a stop is no error in the log, also if it cuts off a handler", %{url: url} do
    bot = start_bot(url)
    :sys.replace_state(Sexy.Bot.Poller, &%{&1 | finish_within: 50})
    Telegram.put([{1, 7, "hang"}])
    assert_receive {:hangs, handler}, 2_000

    theirs = supervisors()
    assert length(theirs) == PartitionSupervisor.partitions(Sexy.Bot.Dispatchers)

    log =
      capture_log([level: :error], fn ->
        refs = for pid <- [handler | theirs], do: Process.monitor(pid)
        :ok = Supervisor.stop(bot)
        for ref <- refs, do: assert_receive({:DOWN, ^ref, _, _, _}, 1_000)
      end)

    assert log == ""
  end

  test "the log says at a stop that finished updates come again too", %{url: url} do
    bot = start_bot(url)
    :sys.replace_state(Sexy.Bot.Poller, &%{&1 | finish_within: 50})
    {chat, _same, other} = chats()
    Telegram.put([{1, chat, "sleep 1500"} | for(id <- 2..31, do: {id, other, "hi"})])
    assert_receive {:done, 31}, 2_000
    wait_until(fn -> Updates.done?(31) end)
    log = capture_log(fn -> :ok = Supervisor.stop(bot) end)
    assert log =~ "stopping, 1 update is unfinished"

    assert log =~
             "1 update is unfinished. Telegram brings it again at the next start, and 30 that"

    assert Telegram.pending() == Enum.to_list(1..31)
    done()

    bot = start_bot(url)
    assert_receive {:done, 1}, 4_000
    Supervisor.stop(bot)
    assert Enum.sort([1 | done()]) == Enum.to_list(1..31)
  end

  test "what the bot has gone on without is lost at a stop, but not before Telegram knows",
       %{url: url, bypass: bypass} do
    go_on_without = fn first ->
      bot = start_bot(url)
      :sys.replace_state(Sexy.Bot.Poller, &%{&1 | finish_within: 50})
      {chat, same, _other} = chats()
      Telegram.put([{first, chat, "sleep 1500"}, {first + 1, same, "hi"}])
      assert_receive {:started, ^first}, 2_000
      wait_until(fn -> Updates.holder(first + 1) == partition(same) end)
      bot
    end

    let_go = fn last -> wait_until(fn -> Updates.let_go(last, 0) > 0 end) end

    bot = go_on_without.(1)
    let_go.(2)
    wait_until(fn -> Telegram.pending() == [] end)
    log = capture_log(fn -> :ok = Supervisor.stop(bot) end)
    assert log =~ "2 updates are lost, the first is update 1: the bot stopped, and Telegram"
    refute log =~ "brings"

    # The network has gone since, and nobody knows whether Telegram has got the last request.
    perhaps =
      "2 updates may be lost, the first is update 3: the bot has gone on without them and " <>
        "stopped. Telegram brings them again at the next start if it still has them"

    bot = go_on_without.(3)
    Bypass.down(bypass)
    let_go.(4)
    log = capture_log(fn -> :ok = Supervisor.stop(bot) end)
    assert log =~ "could not be confirmed"
    assert log =~ perhaps
    # It hasn't.
    Bypass.up(bypass)
    bot = start_bot(url)
    assert_receive {:done, 4}, 5_000

    # It has, and only its answer is lost on the way.
    wait_until(fn -> Telegram.pending() == [] end)
    Supervisor.stop(bot)
    bot = go_on_without.(5)
    :persistent_term.put({Session, :answer}, 502)
    let_go.(6)
    log = capture_log(fn -> :ok = Supervisor.stop(bot) end)
    assert log =~ "could not be confirmed"
    assert Telegram.pending() == []
    assert log =~ String.replace(perhaps, "update 3", "update 5")
    refute log =~ "at the stop"
  end

  # Written while the other is at work, not together with it: Telegram, asked for the same
  # update again and again, gives out nothing else.
  test "a quick chat doesn't wait for a slow one", %{url: url} do
    bot = start_bot(url)
    {slow, _same, other} = chats()
    Telegram.put([{1, slow, "sleep 3000"}])
    assert_receive {:started, 1}, 2_000

    for id <- 2..3 do
      Process.sleep(300)
      Telegram.put([{id, other, "hi"}])
      assert_receive {:done, ^id}, 1_500
    end

    refute_received {:done, 1}
    Supervisor.stop(bot)
    assert_received {:done, 1}
  end

  # The pause is for the same offset once more, and Telegram waits itself if it has nothing.
  test "a bot that keeps up asks without a pause", %{url: url} do
    bot = start_bot(url)
    polls = Telegram.polls()
    Process.sleep(1_500)
    # With a pause of half a second they are three at most.
    assert Telegram.polls() - polls > 3

    Telegram.put(for id <- 1..1_000, do: {id, id, "hi"})
    assert_receive {:done, 1_000}, 4_000
    Supervisor.stop(bot)
  end

  test "what doesn't finish in time at a stop comes again at the next start", %{url: url} do
    bot = start_bot(url)
    Telegram.put([{1, 7, "sleep 1500"}, {2, 7, "hi"}])
    assert_receive {:started, 1}, 2_000
    :sys.replace_state(Sexy.Bot.Poller, &%{&1 | finish_within: 50})
    [holder] = Enum.uniq([partition(7)])
    Process.exit(holder, :kill)
    {time, :ok} = :timer.tc(fn -> Supervisor.stop(bot) end)
    assert time < 3_000_000
    assert 2 in Telegram.pending()

    # The same VM: what it remembers must not confirm them.
    bot = start_bot(url)
    assert_receive {:done, 2}, 5_000
    Supervisor.stop(bot)
    assert Telegram.pending() == []
  end

  # "If there are no new updates for at least a week, then identifier of the next
  # update will be chosen randomly instead of sequentially."
  test "ids that start anew from a lower number are not taken for old ones", %{url: url} do
    bot = start_bot(url)
    Telegram.put([{9_000, 7, "hi"}])
    assert_receive {:done, 9_000}, 2_000
    wait_until(fn -> Telegram.pending() == [] end)

    Telegram.put([{100, 7, "hi"}, {101, 7, "hi"}])
    assert_receive {:done, 101}, 2_000
    assert done() == [100]
    wait_until(fn -> Telegram.pending() == [] end)
    Supervisor.stop(bot)
  end
end
