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
    for queue <- [queue, other], do: hang(queue)
    %{queue: queue, other: other, now: System.monotonic_time(:millisecond)}
  end

  # Each has a handler at work for good. The rows of the updates are the test's.
  defp hang(queue) do
    test = self()
    handler = fn -> send(test, :hangs) && Process.sleep(:infinity) end
    GenServer.cast(queue, {:dispatch, 0, handler})
    assert_receive :hangs
    :ets.delete(Config.get(:updates), 0)
  end

  # Telegram keeps an update for good here, if nothing else is said.
  defp put({_id, _holder, _starts, _state, _at, _came} = row),
    do: row |> Tuple.insert_at(6, :infinity) |> put()

  defp put(row), do: :ets.insert(Config.get(:updates), row)

  defp dead do
    {pid, ref} = spawn_monitor(fn -> :ok end)
    assert_receive {:DOWN, ^ref, _, _, _}
    pid
  end

  defp say(said \\ []), do: with_log(fn -> Updates.say_if_behind(said, @after_ms) end)

  test "an update is as old as ever when somebody else takes it over", %{now: now} do
    put({1, dead(), 1, :let_go, now - 150_000, now - 200_000})
    assert Updates.take?(1, 60_000)
    # Telegram has just brought it, so it isn't one that Telegram may forget.

    assert :ets.lookup(Config.get(:updates), 1) ==
             [{1, self(), 1, :open, nil, now - 200_000, :infinity}]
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

  # With the rows goes what is only true as long as they are there: that all is known up to here.
  test "without its rows the bot begins where Telegram was asked last" do
    fresh = fn -> :ets.delete_all_objects(Config.get(:updates)) && Updates.offset() end

    batch = fn offset, ids ->
      Updates.confirmed(offset, ids)
      for id <- ids, do: Updates.take?(id, 60_000) && Updates.done(id)
      Updates.seen(List.last(ids))
      Updates.offset()
    end

    assert batch.(0, [5, 6]) == 7
    assert fresh.() == 0
    assert batch.(5, [5, 6]) == 7
    assert batch.(7, [9]) == 10
    assert fresh.() == 7
    # The ids have begun anew, from a lower one.
    assert batch.(10, [3, 4]) == 5
    assert fresh.() == 3
    Updates.confirmed(3, [])
    assert Updates.offset() == 3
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
    assert log =~ "2 updates are lost, the first is update 2: the process that had them died"
    assert Enum.map(1..4, &Updates.holder/1) == [:done, nil, nil, :let_go]
    assert say() == {[], ""}
  end

  # With a webhook it doesn't say so.
  test "Telegram has thrown away what it has had for too long", c do
    put({1, dead(), 1, :open, nil, c.now, c.now - 1})
    put({2, c.other, 1, :open, c.now, c.now, c.now - 1})
    put({3, dead(), 1, :open, nil, c.now, c.now + 60_000})
    Updates.seen(3)
    assert {[], log} = say()

    assert log =~
             "update 1 is lost: the process that had it died, and Telegram doesn't have it any"

    # The handler of the second is at work yet, and the third comes again.
    assert {Updates.holder(1), Updates.holder(2)} == {nil, :let_go}
    assert Updates.offset() == 3
    assert say() == {[], ""}
  end

  test "nobody has to tell Telegram that one is done which it has forgotten", c do
    put({1, c.queue, 1, :forgotten, c.now, c.now})
    Updates.done(1)
    put({2, c.queue, 1, :done, c.now, c.now, c.now - 1})
    refute Updates.untold?()
    put({3, c.queue, 1, :let_go, c.now, c.now})
    Updates.done(3)
    assert Updates.untold?()
    assert Enum.all?(1..3, &Updates.done?/1)
  end

  describe "at the end" do
    setup do
      ref = :atomics.new(1, [])
      %{ref: ref, ended: &capture_log(fn -> Updates.ended(Config.get(:updates), &1) end)}
    end

    test "the log says what comes again, and the next bot begins there", c do
      assert c.ended.(c.ref) == ""
      put({2, c.queue, 0, :let_go, nil, c.now})
      put({3, c.queue, 1, :done, c.now, c.now})
      put({4, c.queue, 0, :open, nil, c.now})
      # Telegram has heard of the fifth and has thrown away the sixth.
      put({5, :told, 1, :done, c.now, c.now})
      put({6, c.queue, 1, :done, c.now, c.now, c.now - 1})
      put({7, c.queue, 0, :let_go, nil, c.now})
      # As the poller has done it. So Telegram has been asked with 4 at most.
      Updates.seen(7)
      log = c.ended.(c.ref)

      assert log =~
               "at the stop 2 updates are unfinished. Telegram brings them again at the next " <>
                 "start, and 1 that is finished. It keeps the press of a button for 150 s only"

      assert log =~
               "[error] Sexy.Bot | update 2 may be lost: the bot has gone on without it and " <>
                 "stopped. Telegram brings it again at the next start if it still has it"

      assert :atomics.get(c.ref, 1) == 2
    end

    # The Poller of a bot that was killed may still put one into a queue of the next bot.
    test "one ahead of all that has come moves nothing: those before it are to come yet", c do
      put({50, c.queue, 1, :open, c.now, c.now})
      Updates.seen(41)
      assert Updates.offset() == 42
      assert c.ended.(c.ref) =~ "1 update is unfinished"
      assert :atomics.get(c.ref, 1) == 42
    end

    test "with a webhook Telegram still has what it hasn't come with again", c do
      put({2, c.queue, 0, :let_go, nil, c.now})
      log = c.ended.(c.ref)
      assert log =~ "at the stop 1 update is unfinished. Telegram brings it again at the next"
      refute log =~ "lost"
    end

    test "the log says what is lost", c do
      put({1, dead(), 1, :forgotten, c.now, c.now})
      log = c.ended.(c.ref)
      assert log =~ "update 1 is lost: the bot stopped, and Telegram doesn't have it any more"
      refute log =~ "again"
      put({2, c.queue, 0, :open, nil, c.now, c.now - 1})
      assert c.ended.(c.ref) =~ "2 updates are lost, the first is update 1: the bot stopped"
      assert :atomics.get(c.ref, 1) == 0
    end

    test "the next bot begins behind the last one if all is finished", c do
      put({7, c.queue, 1, :done, c.now, c.now})
      Updates.seen(7)
      assert c.ended.(c.ref) =~ "1 update is finished"
      assert :atomics.get(c.ref, 1) == 8
    end

    test "the log says that finished ones may come again", c do
      put({3, c.queue, 1, :done, c.now, c.now})
      assert c.ended.(c.ref) =~ "yet that 1 update is finished. It may bring it again"
      assert :atomics.get(c.ref, 1) == 0
    end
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

  test "a queue right at the limit is said once, until it has half caught up", c do
    waits = fn ms -> put({1, c.queue, 0, :open, nil, c.now - ms}) end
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

  # The request that has brought it was cut off once it stood in the queue, and Telegram has
  # thrown it away since.
  test "one that was taken for lost is handled, should its handler come after all", c do
    put({1, dead(), 0, :open, nil, c.now, c.now - 1})
    assert {[], log} = say()
    assert log =~ "update 1 is lost"
    assert Updates.start?(1)
    assert [{1, me, 1, :open, at, _, _}] = :ets.lookup(Config.get(:updates), 1)
    assert me == self() and is_integer(at)
  end

  defmodule JustThen do
    def log(_event, _config), do: Updates.start?(1)
  end

  test "one whose handler comes just when it is said to be lost stays here", c do
    put({1, dead(), 0, :forgotten, nil, c.now})
    # A handler of the log runs in the process that logs, between the look and its end.
    :ok = :logger.add_handler(:just_then, JustThen, %{})
    on_exit(fn -> :logger.remove_handler(:just_then) end)

    assert {[], log} = say()
    assert log =~ "update 1 is lost"
    assert [{1, me, 1, :forgotten, _, _, _}] = :ets.lookup(Config.get(:updates), 1)
    assert me == self()
  end

  # As many as wait there after hours, and the bot asks Telegram for nothing meanwhile.
  test "a look is quick, however many wait behind a handler that hangs", c do
    put({0, c.queue, 1, :forgotten, c.now - 130_000, c.now - 130_000})
    for id <- 1..5_000, do: put({id, c.queue, 0, :forgotten, nil, c.now})
    assert {ms, {[_ | _], log}} = :timer.tc(&say/0, :millisecond)
    assert log =~ "update 0 came 130 s ago and isn't finished, with 5000 more behind it"
    assert ms < 1_000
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

    assert log =~ "They wait for update 2. Its handler has been at work for"
    refute log =~ "update 1 "
    assert say(said) == {said, ""}

    for id <- 1..3, do: put({id, c.queue, 1, :done, c.now, c.now})
    assert say(said) == {[:all], ""}
    Updates.kept_back(false)
    assert say([:all]) == {[], ""}
  end

  # Between two polls, while it catches up.
  test "all chats wait, though nothing is unfinished here", %{now: now} do
    put({:kept_back, now - 130_000})
    assert {[:all], log} = say()
    assert log =~ "all chats wait: for 130 s"
    refute log =~ "They wait"
    assert Updates.health().behind_since
  end
end
