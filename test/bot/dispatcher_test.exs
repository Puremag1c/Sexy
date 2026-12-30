defmodule Sexy.Bot.DispatcherTest do
  # One queue by itself. What it means for a bot: delivery_test.exs and webhook_test.exs.
  use ExUnit.Case, async: false

  import ExUnit.CaptureLog

  alias Sexy.Bot.{Config, Dispatcher, Updates}

  @asleep {:current_function, {Process, :sleep, 1}}

  setup do
    start_supervised!({Config, token: "x", session: nil})
    [queue, other] = for id <- 1..2, do: start_supervised!(queue(id), id: id)
    %{queue: queue, other: other}
  end

  # One that is killed stays dead: the tests look at what it leaves.
  defp queue(id), do: Supervisor.child_spec(Dispatcher, id: id, restart: :temporary)

  # As Sexy.Bot.Poller hands it out.
  defp hand_out(id, queue, handler) do
    assert Updates.take?(id, 60_000)
    GenServer.cast(queue, {:dispatch, id, handler})
    Updates.hand_over(id, queue)
  end

  defp finish(queue), do: GenServer.call(queue, :finish)

  # Gives it to a queue that is killed while the handler is at work.
  defp cut_off(id, queue, handler) do
    supervisor = :sys.get_state(queue)
    hand_out(id, queue, handler)
    assert_receive {:started, pid}, 1_000
    refs = for pid <- [pid, supervisor], do: Process.monitor(pid)

    # The supervisor says so in the log.
    capture_log(fn ->
      Process.exit(queue, :kill)
      for ref <- refs, do: assert_receive({:DOWN, ^ref, _, _, :killed}, 1_000)
    end)
  end

  defp hang(test) do
    send(test, {:started, self()})
    Process.sleep(:infinity)
  end

  test "what a handler leaves in its process is gone with it", %{queue: queue} do
    me = self()

    hand_out(1, queue, fn ->
      Process.put(:locale, "uk")
      :logger.set_process_metadata(%{user: 1})
      :ets.new(:made_by_a_handler, [:named_table, :public])
      send(self(), :left_behind)
    end)

    hand_out(2, queue, fn ->
      {:message_queue_len, messages} = Process.info(self(), :message_queue_len)
      table = :ets.whereis(:made_by_a_handler)
      send(me, {Process.get(:locale), Logger.metadata(), table, messages})
    end)

    assert_receive {nil, [], :undefined, 0}, 1_000
  end

  # The loop of a client that reads its answers from the mailbox, for example.
  test "a `receive` in a handler takes nothing out of the queue", %{queue: queue} do
    me = self()
    hand_out(1, queue, fn -> receive(do: (any -> send(me, any)), after: (100 -> :nothing)) end)
    hand_out(2, queue, fn -> send(me, :second) end)
    assert_receive :second, 1_000
    assert Updates.done?(1)
  end

  # A library may send to all `$callers` of a handler, the test adapter of a mailer for example.
  test "what else is sent to a queue is in the log at `debug` only", %{queue: queue} do
    send_on = fn ->
      for pid <- Process.get(:"$callers"), do: send(pid, {:email, "my passport"})
    end

    handle = fn id ->
      hand_out(id, queue, send_on)
      # The first call may stand before the mail.
      for _ <- 1..2, do: finish(queue)
    end

    assert capture_log([level: :info], fn -> handle.(1) end) == ""
    assert capture_log(fn -> handle.(2) end) =~ "my passport"
  end

  test "one whose process is killed is started once more and no third time", %{queue: queue} do
    me = self()

    log =
      capture_log(fn ->
        hand_out(1, queue, fn ->
          send(me, :started)
          Process.exit(self(), :kill)
        end)

        hand_out(2, queue, fn -> send(me, :next) end)
        finish(queue)
      end)

    for _ <- 1..2, do: assert_received(:started)
    refute_received :started
    assert_received :next
    assert Updates.done?(1)
    # Not at `debug` once more: there is nothing to hide.
    said = List.flatten(Regex.scan(~r/\[\w+\] Sexy.Bot \| update 1 .*/, log))
    lost = "has lost one of its two tries, the process of its handler died: killed"
    given_up = "killed the process of its handler twice, it is not tried again"
    assert said == for(what <- [lost, lost, given_up], do: "[error] Sexy.Bot | update 1 " <> what)
  end

  test "one that is killed while the bot closes stays unfinished", %{queue: queue} do
    capture_log(fn ->
      hand_out(1, queue, fn ->
        Updates.close()
        Process.exit(self(), :kill)
      end)

      finish(queue)
    end)

    refute Updates.done?(1)
    # Telegram brings it again.
    Updates.seen(1)
    assert Updates.offset() == 1
  end

  test "a handler ends with its queue, and what it was at has one more try", c do
    me = self()
    cut_off(1, c.queue, fn -> hang(me) end)

    # Brought again, it is killed by itself this time.
    hand_out(1, c.other, fn -> hang(me) end)
    assert_receive {:started, handler}, 1_000

    log =
      capture_log(fn ->
        Process.exit(handler, :kill)
        finish(c.other)
      end)

    assert log =~ "update 1 killed the process of its handler twice"
    refute_received {:started, _}
    assert Updates.done?(1)
  end

  test "one that both of its queues were killed with isn't tried again", c do
    me = self()
    for queue <- [c.queue, c.other], do: cut_off(1, queue, fn -> hang(me) end)
    log = capture_log(fn -> refute Updates.take?(1, 60_000) end)
    assert log =~ "update 1 killed the process of its handler twice"
    assert Updates.done?(1)
  end

  # If the VM has as many processes as it may have, for example.
  test "one waits if there is no process for its handler, and that is no try", %{queue: queue} do
    me = self()
    hand_out(1, queue, fn -> :ok end)
    finish(queue)

    # Its one process is taken until the queue has looked for it and waits.
    full = start_supervised!({Task.Supervisor, max_children: 1})
    {:ok, _} = Task.Supervisor.start_child(full, fn -> receive(do: (:end -> :ok)) end)
    :sys.replace_state(queue, fn _handlers -> full end)

    log =
      capture_log(fn ->
        hand_out(2, queue, fn ->
          send(me, :started)
          Process.exit(self(), :kill)
        end)

        wait_until(fn -> Process.info(queue, :current_function) == @asleep end)
        refute_received :started
        Updates.say_if_behind([], -1)
        for pid <- Task.Supervisor.children(full), do: send(pid, :end)
        finish(queue)
      end)

    assert log =~ "[error] Sexy.Bot | update 2 waits, there is no process for its handler: "
    assert log =~ "maximum number of tasks"
    # The sign of a bot that is behind doesn't take the last handler for the one of this update.
    assert log =~ "update 2 came 0 s ago and isn't finished. It waits in its queue"
    for _ <- 1..2, do: assert_received(:started)
    refute_received :started
    assert Updates.done?(2)
  end

  test "one that waits for a process isn't started when the bot closes", %{queue: queue} do
    me = self()
    full = start_supervised!({Task.Supervisor, max_children: 0})
    :sys.replace_state(queue, fn _handlers -> full end)

    capture_log(fn ->
      hand_out(1, queue, fn -> send(me, :started) end)
      wait_until(fn -> Process.info(queue, :current_function) == @asleep end)
      Updates.close()
      finish(queue)
    end)

    refute_received :started
    refute Updates.done?(1)
    Updates.seen(1)
    assert Updates.offset() == 1
  end

  # Nobody else would say so.
  test "a handler goes on when a process linked to it dies, and the log says so", c do
    me = self()

    log =
      capture_log([level: :info], fn ->
        hand_out(1, c.queue, fn ->
          for reason <- [:normal, :shutdown, :oops], do: spawn_link(fn -> exit(reason) end)
          hear_of(3)
          send(me, :went_on)
        end)

        finish(c.queue)
      end)

    assert_received :went_on
    # The other two have ended as they should.
    assert [_, "died: :oops" <> _] = String.split(log, "linked to an update handler, ")
    refute log =~ "crashed"
  end

  defp wait_until(fun) do
    if not fun.() do
      Process.sleep(1)
      wait_until(fun)
    end
  end

  # Until the ends of `n` processes stand in its mailbox.
  defp hear_of(n) do
    if Process.info(self(), :message_queue_len) != {:message_queue_len, n} do
      Process.sleep(1)
      hear_of(n)
    end
  end
end
