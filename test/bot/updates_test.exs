defmodule Sexy.Bot.UpdatesTest do
  # The sign that a bot is behind, by rows as old as they have to be. How a bot gets there:
  # delivery_test.exs and webhook_test.exs.
  use ExUnit.Case, async: false

  import ExUnit.CaptureLog

  alias Sexy.Bot.{Config, Updates}

  @after_ms 120_000

  setup do
    start_supervised!({Config, token: "TESTTOKEN", session: nil})

    %{
      queue: start_supervised!({Sexy.Bot.Dispatcher, []}),
      now: System.monotonic_time(:millisecond)
    }
  end

  defp put(row), do: :ets.insert(Config.get(:updates), row)

  defp say(said) do
    {result, log} = with_log(fn -> Updates.say_if_behind(said, @after_ms) end)
    {result, log}
  end

  test "an update is as old as ever when somebody else takes it over", %{now: now} do
    {dead, ref} = spawn_monitor(fn -> :ok end)
    assert_receive {:DOWN, ^ref, _, _, _}
    put({1, dead, 1, :open, nil, now - 200_000})
    assert Updates.take?(1)
    assert [{1, me, 1, :open, nil, came}] = :ets.lookup(Config.get(:updates), 1)
    assert {me, came} == {self(), now - 200_000}
  end

  test "one that the bot has gone on without is unfinished too", %{queue: queue, now: now} do
    put({1, queue, 1, :let_go, now - 200_000, now - 200_000})
    assert {1, log} = say(0)
    assert log =~ "1 update is unfinished. The oldest is update 1. Its handler has been at work"
    assert Updates.health().behind_since
  end

  test "names the update whose handler the oldest waits for", %{queue: queue, now: now} do
    # The first was brought again and stands behind the second.
    put({1, queue, 0, :open, nil, now - 200_000})
    put({2, queue, 1, :open, now - 130_000, now - 190_000})
    assert {1, log} = say(0)

    assert log =~
             "The oldest is update 1. It waits for update 2. Its handler has been at work for 13"
  end

  test "all chats wait once Telegram has kept some back for that long, not before",
       %{queue: queue, now: now} do
    put({1, queue, 1, :open, now - 200_000, now - 200_000})
    put({:kept_back, now - 10_000})
    assert {1, log} = say(0)
    refute log =~ "Telegram keeps back others"
    assert say(1) == {1, ""}

    put({:kept_back, now - 130_000})
    assert {2, log} = say(1)
    assert log =~ "Telegram keeps back others, of all chats"
    assert say(2) == {2, ""}
  end

  test "says nothing while all that is here is done, though Telegram has more", %{now: now} do
    put({:kept_back, now - 130_000})
    assert say(0) == {0, ""}
    assert Updates.health().behind_since
  end
end
