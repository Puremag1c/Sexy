defmodule Sexy.Bot.Updates do
  @moduledoc false
  # Which updates are being handled, and up to where Telegram may forget them.
  #
  # Telegram takes everything below the offset of a getUpdates call for received
  # and never gives it again. So the offset is the oldest update still unfinished,
  # and Telegram repeats what stands behind it with every poll; this table tells the
  # repeated ones from the new.
  #
  # The table belongs to Sexy.Bot.Config, each bot has one: a crash of the Poller or of a Dispatcher
  # must not make it forget an update that is being handled.

  alias Sexy.Bot.Config

  require Logger

  @presses "It keeps the press of a button for 150 s only"
  @a_day 86_400_000

  # {update_id, holder, how many times its handler was started, state, when it was started
  # last or finished, when it came, until when Telegram keeps it}, where the state is
  #   :open       not finished, holds the offset back
  #   :let_go     not finished, Telegram may forget it (let_go/2, let_go_many/2)
  #   :forgotten  not finished, and Telegram has forgotten it: lost if its holder dies
  #   :done       finished, stays until Telegram has forgotten it. With :told for a holder
  #               once a webhook has answered so
  #
  # The holder is the process that has the update right now: the one that has brought it,
  # once it stands in a queue its dispatcher, and at a stop the one that closes the bot. So
  # nobody has to look after an update whose holder has died: whoever brings it again takes
  # it over.
  #
  # A row, not "every id below the offset is an old one": after a week without
  # updates Telegram goes on from a random id, a lower one too.
  #
  # Besides, {:closing, poller} from the stop of a Poller to the start of the next,
  # {:refusing, true} while a webhook lets nothing new in, {:last_ok, at} and
  # {:last_error, at, reason}: how the last polls went, and {:kept_back, at}: since when
  # Telegram has had more than it gives at a time, whenever it was asked.
  #
  # With a webhook (Sexy.Bot.Webhook) there is no offset: Telegram forgets an update when it
  # is answered. Many requests come at once there, so taking an update is atomic.

  def new(bot) do
    named = if bot == nil, do: [:named_table], else: []
    :ets.new(__MODULE__, [:public, :ordered_set | named])
  end

  @doc "The offset to ask Telegram with."
  def offset, do: oldest_open(table()) || :atomics.get(offset_ref(), 1)

  @doc """
  All updates up to `last` have their rows: what is finished among them may be confirmed.

  Not before they have, or Telegram would forget one that nobody has. A Poller that ends
  before it gets here is no harm: Telegram brings them again, and they are known then.
  """
  def seen(last), do: :atomics.put(offset_ref(), 1, last + 1)

  defp oldest_open(table) do
    case :ets.select(table, [{{:"$1", :_, :_, :open, :_, :_, :_}, [], [:"$1"]}], 1) do
      {[oldest], _} -> oldest
      :"$end_of_table" -> nil
    end
  end

  @doc """
  Telegram has been asked with `offset` and has answered with the updates `given`: forget
  the finished ones below `offset`, and see which others it has forgotten itself.
  """
  def confirmed(offset, given) do
    # It gives them one after another, so what is missing before the last one it doesn't have
    # any more. What comes behind that one is open, however few they are: it may have more.
    # It has none at all if it gives none, and none of the old ones if it gives lower ids than
    # it was asked for: they have begun anew. It takes such an offset for no offset.
    last = if given == [] or hd(given) < offset, do: :infinity, else: List.last(given)
    # A number is less than an atom.
    here = for {id, _, _, _, _, _, _} <- unfinished(), id <= last, do: id
    Enum.each(here -- given, &forgotten/1)

    finished = [{{:"$1", :_, :_, :done, :_, :_, :_}, [{:<, :"$1", offset}], [:"$1"]}]
    for id <- :ets.select(table(), finished) -- given, do: :ets.delete(table(), id)
    :ok
  end

  # The rows of the updates that aren't finished, by their ids.
  defp unfinished(table \\ table()) do
    :ets.select(table, [{{:_, :_, :_, :"$1", :_, :_, :_}, [{:"/=", :"$1", :done}], [:"$_"]}])
  end

  @doc """
  Telegram doesn't have this update any more: the press of a button, which it keeps for 150
  seconds, or one that the bot has gone on without.

  Nothing is to be held back for it. If it isn't finished, its handler comes yet, as long as
  its queue lives.
  """
  def forgotten(id), do: unless_done(id, :forgotten)

  # Its handler may have finished since we looked.
  defp unless_done(id, state) do
    row = {id, :"$1", :"$2", :"$3", :"$4", :"$5", :"$6"}
    new = {{id, :"$1", :"$2", state, :"$4", :"$5", :"$6"}}
    :ets.select_replace(table(), [{row, [{:"/=", :"$3", :done}], [new]}])
  end

  @doc """
  Is this update to be handled? Not if it already was, or is being. It is the calling
  process's then, which puts it into a queue and calls `hand_over/2`.

  Telegram keeps an update of its kind for `kept_for` ms.
  """
  def take?(id, kept_for) do
    case :ets.lookup(table(), id) do
      [] ->
        :ets.insert_new(table(), {id, self(), 0, :open, nil, now(), now() + kept_for})

      [{_, _, _, :done, _, _, _}] ->
        false

      [{_, holder, _, _, _, _, _} = row] ->
        not Process.alive?(holder) and take_over?(row)
    end
  end

  # Its dispatcher was killed, with the handler: this was a try too.
  defp take_over?({id, _holder, starts, _state, _at, _came, _until}) when starts > 1,
    do: give_up(id)

  # Only if nobody else has taken it since. Telegram has just brought it, so it has it, and
  # keeps it until it is handled: whatever the bot has gone on without before.
  defp take_over?({id, _holder, starts, _state, _at, came, until} = row) do
    mine = {{id, self(), starts, :open, nil, came, until}}
    :ets.select_replace(table(), [{row, [], [mine]}]) == 1
  end

  @doc """
  The update stands in the queue of `dispatcher` and is no longer the calling process's.

  Not before it stands there: a web server ends the process of a request whose client has
  hung up, and an update that names a dispatcher which has never heard of it would be
  "being handled" for good. The dispatcher may have started it by now: `start?/1`.
  """
  def hand_over(id, dispatcher) do
    mine = {id, self(), :"$1", :"$2", :"$3", :"$4", :"$5"}
    its = {{id, dispatcher, :"$1", :"$2", :"$3", :"$4", :"$5"}}
    :ets.select_replace(table(), [{mine, [], [its]}])
  end

  @doc "Who has the update, or `:done`, or `:let_go`. `nil` for one that isn't here."
  def holder(id) do
    case :ets.lookup(table(), id) do
      [{_, _, _, :done, _, _, _}] -> :done
      [{_, _, _, state, _, _, _}] when state in [:let_go, :forgotten] -> :let_go
      [{_, holder, _, _, _, _, _}] -> holder
      [] -> nil
    end
  end

  def done?(id), do: holder(id) == :done

  @doc "The handler of the update starts now, unless it already has, or the bot is closing."
  def start?(id) do
    case {holder(id), :ets.lookup(table(), :closing)} do
      # It stood in the queue twice: its first request had ended before hand_over/2.
      {:done, _} ->
        false

      # First the holder, then the count: an update that has started twice and whose holder
      # is dead is given up, and somebody may be looking just now.
      {_, []} ->
        :ets.update_element(table(), id, [{2, self()}, {5, now()}])
        # One that was taken for lost has no row any more: say_lost/2.
        new = {id, self(), 0, :open, now(), now(), now() + @a_day}
        :ets.update_counter(table(), id, {3, 1}, new)
        true

      # If only the Poller has stopped, the next one finds the holder dead and hands
      # the update out again.
      {_, [{:closing, poller}]} ->
        :ets.update_element(table(), id, {2, poller})
        false
    end
  end

  @doc """
  The process of its handler has died. The handler starts once more now, and no third time: the
  update may be what kills it.
  """
  def start_again?(id) do
    case :ets.lookup(table(), id) do
      [{_, _, starts, _, _, _, _}] when starts > 1 -> give_up(id)
      _ -> start?(id)
    end
  end

  defp give_up(id) do
    Logger.error(
      "#{Config.tag("Sexy.Bot")} | update #{id} killed the process of its handler twice, it is not tried again"
    )

    done(id)
    false
  end

  def done(id) do
    # If Telegram has forgotten it, nobody has to tell it that this one is done.
    forgotten? = match?([{_, _, _, :forgotten, _, _, _}], :ets.lookup(table(), id))
    told = if forgotten?, do: [{2, :told}], else: []
    :ets.update_element(table(), id, [{4, :done}, {5, now()} | told])
  end

  @doc "A webhook has answered Telegram that the update is done."
  def told(id), do: :ets.update_element(table(), id, {2, :told})

  @doc "Is there one that is done, and Telegram doesn't know?"
  def untold?, do: :ets.select(table(), untold(), 1) != :"$end_of_table"

  # What it doesn't have any more it doesn't have to know.
  defp untold do
    still_there = [{:is_pid, :"$1"}, {:>, :"$2", now()}]
    [{{:_, :"$1", :_, :done, :_, :_, :"$2"}, still_there, [true]}]
  end

  @doc "Forget the updates that were finished more than `ago` ms ago. For a webhook."
  def forget_finished(ago) do
    old = [{{:_, :_, :_, :done, :"$1", :_, :_}, [{:<, :"$1", now() - ago}], [true]}]
    :ets.select_delete(table(), old)
  end

  @doc """
  Stop holding the offset back for the oldest updates, as far as each of them waits for
  a handler that has been at work for more than `stuck_after` ms. Up to the id `last`.

  For when nothing else gets through any more. Returns how many they are.
  """
  def let_go(last, stuck_after) do
    stuck = at_work_for(stuck_after)
    open = [{{:"$1", :"$2", :_, :open, :_, :_, :_}, [{:"=<", :"$1", last}], [{{:"$1", :"$2"}}]}]

    ids =
      for {id, _} <- Enum.take_while(:ets.select(table(), open), &(elem(&1, 1) in stuck)), do: id

    go_on_without(ids, stuck_after)
  end

  @doc """
  The same for a webhook, which has no offset: every update that waits for such a handler,
  once they are `at_least`. Telegram is then told that they have come through.

  Telegram holds back all chats as soon as 80 of them wait for an answer.
  """
  def let_go_many(at_least, stuck_after) do
    # Nearly always nobody: the table is then read once, not twice.
    with [_ | _] = stuck <- at_work_for(stuck_after),
         open = [{{:"$1", :"$2", :_, :open, :_, :_, :_}, [], [{{:"$1", :"$2"}}]}],
         ids = for({id, holder} <- :ets.select(table(), open), holder in stuck, do: id),
         true <- length(ids) >= at_least do
      go_on_without(ids, stuck_after)
    else
      _ -> 0
    end
  end

  # The dispatchers whose handler has been at work for longer than that.
  defp at_work_for(stuck_after) do
    at_work = [{{:_, :"$1", :_, :"$2", :"$3", :_, :_}, still_at_work(stuck_after), [:"$1"]}]
    :ets.select(table(), at_work)
  end

  defp go_on_without(ids, stuck_after) do
    if ids != [] do
      Logger.error(
        "#{Config.tag("Sexy.Bot")} | update #{hd(ids)} is held up by a handler that takes more than " <>
          "#{stuck_after} ms. For new updates to get through the bot goes on without " <>
          "#{updates(length(ids))}, lost if the bot stops first"
      )
    end

    Enum.each(ids, &unless_done(&1, :let_go))
    length(ids)
  end

  defp still_at_work(stuck_after),
    do: [{:"/=", :"$2", :done}, {:is_integer, :"$3"}, {:<, :"$3", now() - stuck_after}]

  @doc """
  Does Telegram keep updates back from a bot that polls, because it gives no more at a time?
  Those of all chats then wait there, and this table doesn't know of them.
  """
  def kept_back(true), do: :ets.insert_new(table(), {:kept_back, now()})
  def kept_back(false), do: :ets.delete(table(), :kept_back)

  # The unfinished updates, the oldest first, and since when Telegram has kept others back,
  # `nil` if it doesn't. One whose holder has died is with Telegram again.
  defp behind do
    here = Enum.filter(unfinished(), &Process.alive?(elem(&1, 1)))
    kept_back = for {_, since} <- :ets.lookup(table(), :kept_back), do: since
    {Enum.sort_by(here, &elem(&1, 5)), List.first(kept_back)}
  end

  # Not the oldest alone: under a lasting load the updates here are young, and the old ones
  # are still with Telegram.
  defp behind_since({here, kept_back}) do
    came = for row <- Enum.take(here, 1), do: elem(row, 5)
    Enum.min(came ++ List.wrap(kept_back), fn -> nil end)
  end

  @doc """
  An error in the log for each queue with an update that is unfinished after `after_ms`, one
  for each handler that has been at work for that long, and one if Telegram has kept others
  back for that long, as then all chats wait. Each once as long as it lasts: `said` is what
  the last call has returned, `[]` at first.

  And one for the updates that are lost.
  """
  def say_if_behind(said, after_ms) do
    missing = missing()
    {_, missing_before} = List.keyfind(said, :missing, 0, {:missing, MapSet.new()})
    taken_out = MapSet.intersection(missing, missing_before)
    say_lost(taken_out)

    look = %{said: said, after_ms: after_ms, taken_out: taken_out}
    {here, kept_back} = behind()
    queues = Enum.group_by(here, &elem(&1, 1))
    open = here |> Enum.filter(&(elem(&1, 3) == :open)) |> Enum.sort()

    Enum.flat_map(queues, fn {queue, rows} -> say_queue(queue, rows, look) end) ++
      say_all_wait(open, kept_back, look) ++
      if(MapSet.size(missing) > 0, do: [{:missing, missing}], else: [])
  end

  # The updates that wait for their handler and don't stand in its queue. If that is so twice in
  # a row, a `receive` in another handler has taken them out. Once, they may just have been on
  # their way from the queue to their handler.
  #
  # The queue is not asked but looked up, as it may be busy with another. Its messages are only
  # read if they are fewer than the updates that wait: behind a handler that hangs there may be
  # thousands.
  defp missing do
    waiting = for {id, queue, _, _, nil, _, _} <- unfinished(), do: {queue, id}

    for {queue, ids} <- Enum.group_by(waiting, &elem(&1, 0), &elem(&1, 1)),
        {_, n} when n < length(ids) <- [Process.info(queue, :message_queue_len)],
        {_, messages} <- [Process.info(queue, :messages)],
        there = for({:"$gen_cast", {:dispatch, id, _}} <- messages, into: MapSet.new(), do: id),
        id <- ids,
        id not in there,
        into: MapSet.new(),
        do: id
  end

  # Those that Telegram has forgotten and no handler will see.
  defp say_lost(taken_out) do
    gone = Enum.filter(unfinished(), &gone?/1)
    for {id, _, _, state, _, _, _} <- gone, state != :forgotten, do: forgotten(id)

    gone
    |> Enum.group_by(&why_lost(&1, taken_out))
    |> Enum.each(fn {why, rows} -> say_lost(why, rows) end)
  end

  defp say_lost(nil, _rows), do: :ok

  defp say_lost(why, rows) do
    say_what_is_lost(rows, why)

    # Should Telegram bring one again all the same, because it hasn't got our answer, or should
    # its handler come after all, it is handled. So the row goes, unless somebody has it by now.
    for row <- rows, do: :ets.delete_object(table(), put_elem(row, 3, :forgotten))
  end

  # Telegram was told to forget it, or has thrown it away: with a webhook it doesn't say so.
  defp gone?({_id, _holder, _starts, state, _at, _came, until}),
    do: state == :forgotten or until < now()

  defp why_lost({id, holder, _starts, _state, _at, _came, _until}, taken_out) do
    cond do
      # Looked at once more after that: its last act may have been to finish the update.
      not Process.alive?(holder) -> if not done?(id), do: :died
      id in taken_out -> :taken_out
      true -> nil
    end
  end

  defp lost(ids, :perhaps) do
    it = them(length(ids))

    lost_are(ids, "may be") <>
      "the bot has gone on without #{it} and stopped. Telegram brings #{it} again at the next " <>
      "start if it still has #{it}"
  end

  defp lost(ids, why) do
    n = length(ids)

    reason =
      case why do
        :died -> "the process that had #{them(n)} died"
        :taken_out -> "a `receive` in another handler has taken #{them(n)} out of the queue"
        :stopped -> "the bot stopped"
      end

    lost_are(ids, are(n)) <> "#{reason}, and Telegram doesn't have #{them(n)} any more"
  end

  defp lost_are([id], are), do: "update #{id} #{are} lost: "

  defp lost_are([id | _] = ids, are),
    do: "#{length(ids)} updates #{are} lost, the first is update #{id}: "

  # Two things can be wrong with a queue, and neither may hide the other: its oldest update has
  # waited for too long, and its handler has been at work for too long.
  defp say_queue(queue, [oldest | _] = rows, look) do
    causes = late(queue, oldest, look) ++ hangs(queue, rows, look)
    news = Enum.reject(causes, fn {cause, _} -> cause in look.said end)

    # Mostly they are one: the line of an update that waits says where the handler stands.
    lines = if match?([{{_, :waits}, _} | _], news), do: [hd(news)], else: news

    for {_, {id, _, _, _, _, came, _} = row} <- lines do
      behind = Enum.count(rows) - 1 - Enum.find_index(rows, &(&1 == row))

      Logger.error(
        "#{Config.tag("Sexy.Bot")} | update #{id} came #{seconds(now() - came)} ago and isn't " <>
          "finished#{behind_it(behind)}. " <> what_keeps(row, look)
      )
    end

    for {cause, _} <- causes, do: cause
  end

  # Known until the lag is half of that: right at the limit it would be news all the time.
  # So what has waited for a handler that hung is no news when that one has ended.
  defp late(queue, {id, _, _, _, _, came, _} = oldest, look) do
    cause = {queue, if(id in look.taken_out, do: :taken_out, else: :waits)}
    at_most = if cause in look.said, do: div(look.after_ms, 2), else: look.after_ms
    if now() - came > at_most, do: [{cause, oldest}], else: []
  end

  defp hangs(queue, rows, look) do
    for {_, _, _, _, at, _, _} = row <- rows,
        at && at < now() - look.after_ms,
        do: {{queue, at}, row}
  end

  defp behind_it(0), do: ""
  defp behind_it(n), do: ", with #{n} more behind it"

  # `open` begins with the one that holds the offset back.
  defp say_all_wait(open, kept_back, look) do
    cond do
      kept_back == nil or kept_back > now() - look.after_ms ->
        []

      :all in look.said ->
        [:all]

      true ->
        Logger.error(
          "#{Config.tag("Sexy.Bot")} | all chats wait: for #{seconds(now() - kept_back)} Telegram " <>
            "has had more updates than it gives at a time" <> for_whom(open, look)
        )

        [:all]
    end
  end

  # Between two polls everything here may be done.
  defp for_whom([], _look), do: ""

  defp for_whom([row | _], look),
    do: ". They wait for update #{elem(row, 0)}. " <> what_keeps(row, look)

  # What an unfinished update waits for.
  defp what_keeps({id, queue, _starts, _state, nil, _came, _until}, look) do
    at_work = [{{:"$1", queue, :_, :"$2", :"$3", :_, :_}, still_at_work(0), [{{:"$1", :"$3"}}]}]

    case {id in look.taken_out, :ets.select(table(), at_work)} do
      {true, _} ->
        "It stands in no queue any more: a `receive` in another handler has taken it out. " <>
          "Telegram brings it again at the next start. " <> @presses

      {false, [{other, at} | _]} ->
        "It waits for the handler of update #{other}, which " <> at_work(queue, at)

      {false, []} ->
        "It waits in its queue"
    end
  end

  defp what_keeps({_id, queue, _starts, _state, at, _came, _until}, _look),
    do: "Its handler " <> at_work(queue, at)

  # Where in the code a handler stands, and nothing of what it works with. The callback by
  # name: the stack shows eight calls, and never a function that has made its last one.
  defp at_work(queue, at) do
    with handler when is_pid(handler) <- noted(queue, :handler),
         {_, place} <- Process.info(handler, :current_stacktrace) do
      "has been at work for #{seconds(now() - at)}#{callback(handler)} and stands at\n" <>
        Exception.format_stacktrace(place)
    else
      nil -> "has just ended"
    end
  end

  defp callback(handler) do
    case noted(handler, :callback) do
      {module, name, arity} -> " in " <> Exception.format_mfa(module, name, arity)
      nil -> ""
    end
  end

  # What a queue or a handler has noted in its dictionary. Neither can be asked: it is busy.
  defp noted(pid, what) do
    with {_, dictionary} <- Process.info(pid, :dictionary),
         {_, value} <- List.keyfind(dictionary, {Sexy.Bot, what}, 0),
         do: value
  end

  @doc "For the log at the beginning of a stop, which may be cut off before its end."
  def say_whom_a_stop_waits_for(within) do
    n = length(unfinished())

    if n > 0 do
      Logger.info(
        "#{Config.tag("Sexy.Bot")} | stopping, #{how_many(n)}: up to #{seconds(within)} for " <>
          "the handlers"
      )
    end
  end

  defp how_many(n), do: "#{updates(n)} #{are(n)} unfinished"

  defp updates(1), do: "1 update"
  defp updates(n), do: "#{n} updates"

  defp are(1), do: "is"
  defp are(_), do: "are"

  defp them(1), do: "it"
  defp them(_), do: "them"

  defp seconds(ms), do: "#{div(ms, 1000)} s"

  @doc "From here on no handler is started: what is unfinished now stays with Telegram."
  def close, do: :ets.insert(table(), {:closing, self()})

  def reopen do
    :ets.delete(table(), :closing)
    :ets.delete(table(), :refusing)
  end

  @doc "The bot is closed by `Sexy.Bot.close/1`: its webhook is to go with it."
  def leave, do: :ets.insert(table(), {:leaving, true})
  def leaving?, do: :ets.member(table(), :leaving)

  @doc "A webhook lets nothing new in from here on, what it has is still handled."
  def refuse, do: :ets.insert(table(), {:refusing, true})
  def refusing?, do: :ets.member(table(), :refusing)

  @doc "Telegram has answered a poll."
  def answered, do: :ets.insert(table(), {:last_ok, DateTime.utc_now()})

  @doc "A poll has failed."
  def failed(reason), do: :ets.insert(table(), {:last_error, DateTime.utc_now(), reason})

  def health do
    ok_at =
      case :ets.lookup(table(), :last_ok) do
        [{_, at}] -> at
        [] -> nil
      end

    {error_at, error} =
      case :ets.lookup(table(), :last_error) do
        [{_, at, reason}] -> {at, reason}
        [] -> {nil, nil}
      end

    since = behind_since(behind())
    behind_since = since && DateTime.add(DateTime.utc_now(), since - now(), :millisecond)

    %{last_ok_at: ok_at, last_error_at: error_at, last_error: error, behind_since: behind_since}
  rescue
    # No table: the bot isn't running, and nothing has heard from Telegram. If others are,
    # the question is which of them was meant.
    error in ArgumentError ->
      if Config.current() == nil and Config.names() != [], do: reraise(error, __STACKTRACE__)
      %{last_ok_at: nil, last_error_at: nil, last_error: nil, behind_since: nil}
  end

  @doc """
  The bot has ended, in whatever way, and its table goes: what is unfinished now stays so. The
  log says what has become of it, and the next bot in this VM is to begin with the oldest that
  Telegram still has.

  Sexy.Bot.Config hands in what is its own. Looked up, it wouldn't be found by a bot that
  the registry of the names has forgotten, and the next one would begin behind the
  unfinished ones: Telegram would never give them again.
  """
  def ended(table, offset_ref) do
    # Telegram may have been told to forget everything below, and only its answer got lost:
    # there stand those that the bot has gone on without. With a webhook nobody asks, and the
    # offset is 0.
    asked = min(oldest_open(table) || :infinity, :atomics.get(offset_ref, 1))

    {gone, here} = Enum.split_with(unfinished(table), &gone?/1)
    with [oldest | _] <- here, do: :atomics.put(offset_ref, 1, elem(oldest, 0))
    {perhaps, again} = Enum.split_with(here, &(elem(&1, 0) < asked))

    say_what_comes_again(length(again), :ets.select_count(table, untold()))
    say_what_is_lost(gone, :stopped)
    say_what_is_lost(perhaps, :perhaps)
  end

  defp say_what_is_lost([], _why), do: :ok

  defp say_what_is_lost(rows, why) do
    ids = for row <- rows, do: elem(row, 0)
    Logger.error("#{Config.tag("Sexy.Bot")} | " <> lost(ids, why))
  end

  defp say_what_comes_again(0, 0), do: :ok

  defp say_what_comes_again(0, finished) do
    Logger.warning(
      "#{Config.tag("Sexy.Bot")} | at the stop Telegram doesn't know yet that " <>
        "#{updates(finished)} #{are(finished)} finished. It may bring #{them(finished)} again " <>
        "at the next start"
    )
  end

  defp say_what_comes_again(n, finished) do
    also = if finished > 0, do: ", and #{finished} that #{are(finished)} finished", else: ""

    Logger.warning(
      "#{Config.tag("Sexy.Bot")} | at the stop #{how_many(n)}. Telegram brings #{them(n)} again " <>
        "at the next start#{also}. " <> @presses
    )
  end

  # Atomics, not a term somewhere: it changes with every update.
  defp offset_ref, do: Config.get(:offset_ref)
  defp table, do: Config.get(:updates)

  defp now, do: System.monotonic_time(:millisecond)
end
