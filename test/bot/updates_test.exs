defmodule Sexy.Bot.UpdatesTest do
  # The sign that a bot is behind, by rows as old as they have to be. How a bot gets there:
  # delivery_test.exs and webhook_test.exs.
  use ExUnit.Case, async: false

  import ExUnit.CaptureLog

  alias Sexy.Bot.{Config, Updates}

  @after_ms 120_000

  setup do
    start_supervised!({Config, token: "TESTTOKEN", session: nil})
    [queue, other] = for id <- 1..2, do: start_supervised!({Sexy.Bot.Dispatcher, []}, id: id)
    # What stands in it stays there.
    :erlang.suspend_process(queue)
    %{queue: queue, other: other, now: System.monotonic_time(:millisecond)}
  end

  defp put(row), do: :ets.insert(Config.get(:updates), row)
  defp stands_in(queue, id), do: GenServer.cast(queue, {:dispatch, id, fn -> :ok end})

  defp dead do
    {pid, ref} = spawn_monitor(fn -> :ok end)
    assert_receive {:DOWN, ^ref, _, _, _}
    pid
  end

  defp say(said \\ []), do: with_log(fn -> Updates.say_if_behind(said, @after_ms) end)

  test "an update is as old as ever when somebody else takes it over", %{now: now} do
    put({1, dead(), 1, :open, nil, now - 200_000})
    assert Updates.take?(1)
    assert [{1, me, 1, :open, nil, came}] = :ets.lookup(Config.get(:updates), 1)
    assert {me, came} == {self(), now - 200_000}
  end

  test "Telegram doesn't have what is missing before the last one it gives", c do
    holders = fn -> Enum.map([1, 2, 3, 5], &Updates.holder/1) end
    for id <- [1, 2, 3, 5], do: put({id, c.queue, 0, :open, nil, c.now})
    Updates.confirmed(1, [1, 3])
    # It may have the fifth: this was all that it has given, not all that it has.
    assert holders.() == [c.queue, :let_go, c.queue, c.queue]
    Updates.confirmed(1, [])
    assert holders.() == [:let_go, :let_go, :let_go, :let_go]
  end

  test "lost is what Telegram has forgotten and no living process has", c do
    put({1, dead(), 1, :done, c.now, c.now})
    put({2, dead(), 1, :let_go, c.now, c.now})
    put({3, dead(), 0, :open, nil, c.now})
    put({4, c.queue, 1, :open, c.now, c.now})
    # Telegram may forget the second, and brings the third again.
    assert say() == {[], ""}

    for id <- 1..4, do: Updates.forgotten(id)
    assert {[], log} = say()
    assert log =~ "2 updates are lost, the first is update 2: the process of the handler died"
    assert Enum.map(1..4, &Updates.holder/1) == [:done, nil, nil, :let_go]
    assert say() == {[], ""}
  end

  test "nobody has to tell Telegram that one is done which it has forgotten", c do
    put({1, c.queue, 1, :forgotten, c.now, c.now})
    Updates.done(1)
    refute Updates.untold?()
    put({2, c.queue, 1, :let_go, c.now, c.now})
    Updates.done(2)
    assert Updates.untold?()
    assert Updates.done?(1) and Updates.done?(2)
  end

  test "at the end the log says what comes again and what is lost, and the next bot begins there",
       c do
    ref = :atomics.new(1, [])
    ended = fn -> capture_log(fn -> Updates.ended(Config.get(:updates), ref) end) end
    assert ended.() == ""

    put({1, dead(), 1, :forgotten, c.now, c.now})
    assert ended.() =~ "update 1 is lost: the bot stopped before it was done"
    assert :atomics.get(ref, 1) == 0

    # The fifth is done, and Telegram has heard so.
    put({2, c.queue, 0, :let_go, nil, c.now})
    put({3, c.queue, 1, :done, c.now, c.now})
    put({4, c.queue, 0, :open, nil, c.now})
    put({5, :told, 1, :done, c.now, c.now})
    log = ended.()
    assert log =~ "2 updates are unfinished. Telegram brings them again at the next start, and 1 "
    assert log =~ "that are finished. It keeps the press of a button for 150 s only"
    assert log =~ "update 1 is lost"
    assert :atomics.get(ref, 1) == 2
  end

  test "one that the bot has gone on without is unfinished too", %{queue: queue, now: now} do
    put({1, queue, 1, :let_go, now - 200_000, now - 210_000})
    assert {[_ | _], log} = say()

    assert log =~
             "update 1 came 210 s ago and isn't finished. Its handler has been at work for 200 s"

    assert Updates.health().behind_since
  end

  test "names the update whose handler the oldest waits for", %{queue: queue, now: now} do
    # The first was brought again and stands behind the second.
    put({1, queue, 0, :open, nil, now - 200_000})
    stands_in(queue, 1)
    put({2, queue, 1, :open, now - 130_000, now - 190_000})
    assert {_, log} = say()

    assert log =~
             "update 1 came 200 s ago and isn't finished, with 1 more behind it. It waits for"

    assert log =~ "the handler of update 2, which has been at work for 130 s"
  end

  test "each handler that hangs is said, whatever else has been", c do
    put({1, c.queue, 1, :open, c.now - 130_000, c.now - 130_000})
    put({2, c.queue, 0, :open, nil, c.now - 125_000})
    assert {said, log} = say()
    assert log =~ "update 1 came"
    assert say(said) == {said, ""}

    put({3, c.other, 1, :open, c.now - 121_000, c.now - 121_000})
    assert {said, log} = say(said)
    assert log =~ "update 3 came"
    refute log =~ "update 1 "

    # What has waited for the first is old, but at work.
    put({1, c.queue, 1, :done, c.now, c.now - 130_000})
    put({2, c.queue, 1, :open, c.now, c.now - 125_000})
    assert {said, ""} = say(said)

    put({2, c.queue, 1, :open, c.now - 121_000, c.now - 246_000})
    assert {said, log} = say(said)
    assert log =~ "update 2 came 246 s ago"
    assert say(said) == {said, ""}
  end

  # A press that Sexy handles itself, for example.
  test "the callback is that of the handler at work, not of the one before", %{other: queue} do
    test = self()
    mine = fn -> Process.put({Sexy.Bot, :callback}, {MyBot, :handle_message, 1}) end

    hang = fn ->
      send(test, :hangs)
      receive(do: (:go -> :ok))
    end

    for {id, handler} <- [{1, mine}, {2, hang}],
        do: GenServer.cast(queue, {:dispatch, id, handler})

    assert_receive :hangs
    long_ago = System.monotonic_time(:millisecond) - 121_000
    :ets.update_element(Config.get(:updates), 2, [{5, long_ago}])
    assert {_, log} = say()
    assert log =~ "Its handler has been at work for 121 s and stands at"
    send(queue, :go)
  end

  test "a queue right at the limit is said once, until it has half caught up", c do
    waits = fn ms -> put({1, c.queue, 0, :open, nil, c.now - ms}) end
    stands_in(c.queue, 1)
    waits.(119_000)
    assert say() == {[], ""}
    waits.(121_000)
    assert {said, log} = say()
    assert log =~ "It waits in its queue"

    for ms <- [119_000, 121_000, 61_000] do
      waits.(ms)
      assert say(said) == {said, ""}
    end

    waits.(59_000)
    assert say(said) == {[], ""}
  end

  test "one that a handler has taken out of its queue comes back, unless Telegram has forgotten it",
       %{queue: queue, now: now} do
    # Not the fault of the handler that is at work now.
    put({1, queue, 0, :open, nil, now - 121_000})
    put({2, queue, 1, :open, now - 1_000, now - 1_000})
    assert {_, log} = say()
    assert log =~ "stands in no queue any more"
    assert log =~ "Telegram brings it again at the next start"
    refute log =~ "update 2"

    put({1, queue, 0, :forgotten, nil, now - 121_000})
    assert {_, log} = say()
    assert log =~ "It is lost"
    refute log =~ "brings it again"
  end

  test "all chats wait once Telegram has kept some back for that long, not before", c do
    # The oldest isn't the one that holds the others back: Telegram goes by the numbers.
    put({1, c.queue, 1, :let_go, c.now - 200_000, c.now - 200_000})
    put({2, c.other, 1, :open, c.now, c.now - 1_000})
    put({3, c.queue, 0, :open, nil, c.now - 190_000})
    put({:kept_back, c.now - 110_000})
    assert {said, log} = say()
    refute log =~ "all chats"
    assert say(said) == {said, ""}

    put({:kept_back, c.now - 130_000})
    assert {said, log} = say(said)

    assert log =~
             "all chats wait: for 130 s Telegram has had more updates than it gives at a time"

    assert log =~ "2 updates are unfinished here, the first is update 2. Its handler has been"
    refute log =~ "update 1 "
    assert say(said) == {said, ""}

    for id <- 1..3, do: put({id, c.queue, 1, :done, c.now, c.now})
    assert say(said) == {[:all], ""}
    Updates.kept_back(false)
    assert say([:all]) == {[], ""}
  end

  # With a webhook that brings nothing.
  test "all chats wait, though nothing is unfinished here", %{now: now} do
    put({:kept_back, now - 130_000})
    assert {[:all], log} = say()
    assert log =~ "all chats wait: for 130 s"
    assert log =~ "None is unfinished here"
    assert Updates.health().behind_since
  end
end
