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

  # {update_id, holder, how many times its handler was started, state, when it was started
  # last or finished, when it came}, where the state is
  #   :open    not finished, holds the offset back
  #   :let_go  not finished, Telegram may forget it (let_go/2, let_go_many/2)
  #   :done    finished, stays until Telegram has forgotten it. With :told for a holder
  #            once a webhook has answered so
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
    case :ets.select(table, [{{:"$1", :_, :_, :open, :_, :_}, [], [:"$1"]}], 1) do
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
    forgotten(unfinished(last) -- given)

    finished = [{{:"$1", :_, :_, :done, :_, :_}, [{:<, :"$1", offset}], [:"$1"]}]
    for id <- :ets.select(table(), finished) -- given, do: :ets.delete(table(), id)
    :ok
  end

  @doc "The updates that aren't finished, up to the id `last`."
  def unfinished(last \\ :infinity) do
    # A number is less than an atom.
    rows = [
      {{:"$1", :_, :_, :"$2", :_, :_}, [{:"/=", :"$2", :done}, {:"=<", :"$1", last}], [:"$1"]}
    ]

    :ets.select(table(), rows)
  end

  @doc """
  Telegram doesn't have these updates any more, and they aren't finished: a press of a button
  that it has kept for 150 seconds, or one that the bot has gone on without.

  Nothing is to be held back for them. Those in the queue of a living process are handled yet,
  the others are lost: nobody brings them again.
  """
  def forgotten(ids) do
    {lost, here} = Enum.split_with(ids, &orphan?/1)
    Enum.each(here, &let_go/1)

    if lost != [] do
      Logger.error("#{Config.tag("Sexy.Bot")} | " <> lost(lost))
      Enum.each(lost, &:ets.delete(table(), &1))
    end
  end

  # Looked at once more after that: its last act may have been to finish the update.
  defp orphan?(id) do
    holder = :ets.lookup_element(table(), id, 2)
    is_pid(holder) and not Process.alive?(holder) and not done?(id)
  end

  defp lost([id]),
    do:
      "update #{id} is lost: the process of its handler has died, and Telegram doesn't have it " <>
        "any more"

  defp lost([id | _] = ids),
    do:
      "#{length(ids)} updates are lost, the first is update #{id}: the process of their handlers " <>
        "has died, and Telegram doesn't have them any more"

  @doc """
  Is this update to be handled? Not if it already was, or is being. It is the calling
  process's then, which puts it into a queue and calls `hand_over/2`.
  """
  def take?(id) do
    case :ets.lookup(table(), id) do
      [] ->
        :ets.insert_new(table(), {id, self(), 0, :open, nil, now()})

      [{_, _, _, :done, _, _}] ->
        false

      [{_, holder, _, _, _, _} = row] ->
        not Process.alive?(holder) and take_over?(row)
    end
  end

  # Its dispatcher was killed. One more try for the update it was busy with, and no
  # third: the update may be what kills it, and would take the whole app down.
  defp take_over?({id, _holder, starts, _state, _at, _came}) when starts > 1 do
    Logger.error(
      "#{Config.tag("Sexy.Bot")} | update #{id} killed the process of its handler twice, it is not tried again"
    )

    done(id)
    false
  end

  # Only if nobody else has taken it since.
  defp take_over?({id, _holder, starts, state, _at, came} = row),
    do: :ets.select_replace(table(), [{row, [], [{{id, self(), starts, state, nil, came}}]}]) == 1

  @doc """
  The update stands in the queue of `dispatcher` and is no longer the calling process's.

  Not before it stands there: a web server ends the process of a request whose client has
  hung up, and an update that names a dispatcher which has never heard of it would be
  "being handled" for good. The dispatcher may have started it by now: `start?/1`.
  """
  def hand_over(id, dispatcher) do
    mine = {id, self(), :"$1", :"$2", :"$3", :"$4"}
    :ets.select_replace(table(), [{mine, [], [{{id, dispatcher, :"$1", :"$2", :"$3", :"$4"}}]}])
  end

  @doc "Who has the update, or `:done`, or `:let_go`. `nil` for one that isn't here."
  def holder(id) do
    case :ets.lookup(table(), id) do
      [{_, _, _, :done, _, _}] -> :done
      [{_, _, _, :let_go, _, _}] -> :let_go
      [{_, holder, _, _, _, _}] -> holder
      [] -> nil
    end
  end

  def done?(id), do: holder(id) == :done

  @doc "The handler of the update starts now, unless it already has, or the bot is closing."
  def start?(id) do
    :ets.insert_new(table(), {id, self(), 0, :open, nil, now()})

    case {holder(id), :ets.lookup(table(), :closing)} do
      # It stood in the queue twice: its first request had ended before hand_over/2.
      {:done, _} ->
        false

      # First the holder, then the count: an update that has started twice and whose holder
      # is dead is given up, and somebody may be looking just now.
      {_, []} ->
        :ets.update_element(table(), id, [{2, self()}, {5, now()}])
        :ets.update_counter(table(), id, {3, 1})
        true

      # If only the Poller has stopped, the next one finds the holder dead and hands
      # the update out again.
      {_, [{:closing, poller}]} ->
        :ets.update_element(table(), id, {2, poller})
        false
    end
  end

  def done(id), do: :ets.update_element(table(), id, [{4, :done}, {5, now()}])

  @doc "A webhook has answered Telegram that the update is done."
  def told(id), do: :ets.update_element(table(), id, {2, :told})

  @doc "Is there one that is done, and Telegram doesn't know?"
  def untold? do
    :ets.select(table(), [{{:_, :"$1", :_, :done, :_, :_}, [{:is_pid, :"$1"}], [true]}], 1) !=
      :"$end_of_table"
  end

  @doc "Forget the updates that were finished more than `ago` ms ago. For a webhook."
  def forget_finished(ago) do
    old = [{{:_, :_, :_, :done, :"$1", :_}, [{:<, :"$1", now() - ago}], [true]}]
    :ets.select_delete(table(), old)
  end

  @doc """
  Stop holding the offset back for the oldest updates, as far as each of them waits for
  a handler that has been at work for more than `stuck_after` ms. Up to the id `last`.

  For when nothing else gets through any more. Returns how many they are.
  """
  def let_go(last, stuck_after) do
    stuck = at_work_for(stuck_after)
    open = [{{:"$1", :"$2", :_, :open, :_, :_}, [{:"=<", :"$1", last}], [{{:"$1", :"$2"}}]}]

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
         open = [{{:"$1", :"$2", :_, :open, :_, :_}, [], [{{:"$1", :"$2"}}]}],
         ids = for({id, holder} <- :ets.select(table(), open), holder in stuck, do: id),
         true <- length(ids) >= at_least do
      go_on_without(ids, stuck_after)
    else
      _ -> 0
    end
  end

  # The dispatchers whose handler has been at work for longer than that.
  defp at_work_for(stuck_after) do
    at_work = [{{:_, :"$1", :_, :"$2", :"$3", :_}, still_at_work(stuck_after), [:"$1"]}]
    :ets.select(table(), at_work)
  end

  defp go_on_without(ids, stuck_after) do
    if ids != [] do
      Logger.error(
        "#{Config.tag("Sexy.Bot")} | update #{hd(ids)} is held up by a handler that takes more than " <>
          "#{stuck_after} ms, and new updates don't get through. Going on without waiting " <>
          "for #{length(ids)} unfinished: they are lost if the process of that handler dies " <>
          "or the bot stops first"
      )
    end

    Enum.each(ids, &let_go/1)
    length(ids)
  end

  # Only one that is still open: its handler may have finished since we looked.
  defp let_go(id) do
    row = fn state -> {:"$1", :"$2", :"$3", state, :"$4", :"$5"} end
    :ets.select_replace(table(), [{row.(:open), [{:"=:=", :"$1", id}], [{row.(:let_go)}]}])
  end

  defp still_at_work(stuck_after),
    do: [{:"/=", :"$2", :done}, {:is_integer, :"$3"}, {:<, :"$3", now() - stuck_after}]

  @doc """
  Does Telegram keep updates back, because as many are unfinished here as it gives at most?
  Those of all chats then wait there, and this table doesn't know of them.
  """
  def kept_back(true), do: :ets.insert_new(table(), {:kept_back, now()})
  def kept_back(false), do: :ets.delete(table(), :kept_back)

  # The unfinished updates, the oldest first, and since when Telegram has kept others back,
  # `nil` if it doesn't. One whose holder has died is with Telegram again.
  defp behind do
    unfinished = [{{:_, :_, :_, :"$1", :_, :_}, [{:"/=", :"$1", :done}], [:"$_"]}]
    here = Enum.filter(:ets.select(table(), unfinished), &Process.alive?(elem(&1, 1)))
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
  An error in the log if the bot has been behind for more than `after_ms`: when an update
  here is that old, and once more when Telegram has kept others back for that long, as then
  all chats wait. `said` is what the last call has returned, 0 at first.
  """
  def say_if_behind(said, after_ms) do
    {here, kept_back} = behind = behind()
    since = behind_since(behind)
    how_bad = how_bad(kept_back, since, now() - after_ms)

    cond do
      how_bad == 0 ->
        0

      # Between two polls everything here may be done, and Telegram still has more.
      how_bad <= said or here == [] ->
        said

      true ->
        others = if how_bad == 2, do: ", and Telegram keeps back others, of all chats", else: ""

        Logger.error(
          "#{Config.tag("Sexy.Bot")} | the bot has been behind for #{seconds(now() - since)}: " <>
            "#{how_many(length(here))}#{others}. The oldest is update #{elem(hd(here), 0)}. " <>
            what_keeps(hd(here))
        )

        how_bad
    end
  end

  # 2 if all chats have waited since before `limit`, 1 if one update here has.
  defp how_bad(kept_back, _, limit) when is_integer(kept_back) and kept_back < limit, do: 2
  defp how_bad(_, since, limit) when is_integer(since) and since < limit, do: 1
  defp how_bad(_, _, _), do: 0

  # Where in the code a handler stands, and nothing of what it works with.
  defp what_keeps({id, queue, _starts, _state, nil, _came}) do
    at_work = [{{:"$1", queue, :_, :"$2", :"$3", :_}, still_at_work(0), [{{:"$1", :"$3"}}]}]

    case :ets.select(table(), at_work) do
      [{other, at} | _] ->
        "It waits for update #{other}. " <> handler(queue, at)

      [] ->
        if lost?(id, queue),
          do:
            "It stands in no queue any more: a `receive` in the handler of another update has " <>
              "taken it out. It is handled after a restart of the bot",
          else: "It waits in its queue"
    end
  end

  defp what_keeps({_id, queue, _starts, _state, at, _came}), do: handler(queue, at)

  defp handler(queue, at) do
    case Process.info(queue, :current_stacktrace) do
      {_, place} ->
        "Its handler has been at work for #{seconds(now() - at)} and stands at\n" <>
          Exception.format_stacktrace(place)

      nil ->
        "Its handler has just ended"
    end
  end

  # The queue answers once it has worked off all that stands in it.
  defp lost?(id, queue) do
    GenServer.call(queue, :finish, 100)
    not done?(id)
  catch
    :exit, _ -> false
  end

  @doc "For the log at a stop: the updates whose handlers haven't finished in time."
  def say_what_is_left do
    states = [{{:_, :_, :_, :"$1", :_, :_}, [{:"/=", :"$1", :done}], [:"$1"]}]
    {open, let_go} = table() |> :ets.select(states) |> Enum.split_with(&(&1 == :open))

    if open != [] do
      Logger.warning(
        "#{Config.tag("Sexy.Bot")} | at the stop #{how_many(length(open))}. " <>
          "Telegram brings #{them(open)} again at the next start"
      )
    end

    if let_go != [] do
      Logger.error(
        "#{Config.tag("Sexy.Bot")} | at the stop #{how_many(length(let_go))} that the bot " <>
          "had gone on without. Lost: Telegram has forgotten #{them(let_go)}"
      )
    end
  end

  defp how_many(1), do: "1 update is unfinished"
  defp how_many(n), do: "#{n} updates are unfinished"

  defp them([_]), do: "it"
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
  The table goes, and the next bot in this VM is to begin with the unfinished ones.

  Sexy.Bot.Config hands in what is its own. Looked up, it wouldn't be found by a bot that
  the registry of the names has forgotten, and the next one would begin behind the
  unfinished ones: Telegram would never give them again.
  """
  def rewind(table, offset_ref) do
    if oldest = oldest_open(table), do: :atomics.put(offset_ref, 1, oldest)
    :ok
  end

  # Atomics, not a term somewhere: it changes with every update.
  defp offset_ref, do: Config.get(:offset_ref)
  defp table, do: Config.get(:updates)

  defp now, do: System.monotonic_time(:millisecond)
end
