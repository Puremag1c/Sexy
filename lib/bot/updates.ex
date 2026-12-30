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
  # last or finished}, where the state is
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
  # {:last_error, at, reason}: how the last polls went.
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
    case :ets.select(table, [{{:"$1", :_, :_, :open, :_}, [], [:"$1"]}], 1) do
      {[oldest], _} -> oldest
      :"$end_of_table" -> nil
    end
  end

  @doc """
  Forget the finished updates below `offset`: Telegram has been asked with it, and
  has answered with the updates `given`.
  """
  def confirmed(offset, given) do
    # Lower ids than asked for: they have begun anew. Telegram takes such an offset for
    # none at all, so those given are not confirmed, and it has forgotten all the old
    # ones, a handler that still hangs on one included.
    if Enum.any?(given, &(&1 < offset)) do
      open = [{{:"$1", :_, :_, :open, :_}, [], [:"$1"]}]
      for id <- :ets.select(table(), open) -- given, do: let_go(id)
    end

    finished = [{{:"$1", :_, :_, :done, :_}, [{:<, :"$1", offset}], [:"$1"]}]
    for id <- :ets.select(table(), finished) -- given, do: :ets.delete(table(), id)
    :ok
  end

  @doc """
  Is this update to be handled? Not if it already was, or is being. It is the calling
  process's then, which puts it into a queue and calls `hand_over/2`.
  """
  def take?(id) do
    case :ets.lookup(table(), id) do
      [] ->
        :ets.insert_new(table(), {id, self(), 0, :open, nil})

      [{_, _, _, :done, _}] ->
        false

      [{_, holder, _, _, _} = row] ->
        not Process.alive?(holder) and take_over?(row)
    end
  end

  # Its dispatcher was killed. One more try for the update it was busy with, and no
  # third: the update may be what kills it, and would take the whole app down.
  defp take_over?({id, _holder, starts, _state, _at}) when starts > 1 do
    Logger.error(
      "#{Config.tag("Sexy.Bot")} | update #{id} killed the process of its handler twice, it is not tried again"
    )

    done(id)
    false
  end

  # Only if nobody else has taken it since.
  defp take_over?({id, _holder, starts, state, _at} = row),
    do: :ets.select_replace(table(), [{row, [], [{{id, self(), starts, state, nil}}]}]) == 1

  @doc """
  The update stands in the queue of `dispatcher` and is no longer the calling process's.

  Not before it stands there: a web server ends the process of a request whose client has
  hung up, and an update that names a dispatcher which has never heard of it would be
  "being handled" for good. The dispatcher may have started it by now: `start?/1`.
  """
  def hand_over(id, dispatcher) do
    mine = {id, self(), :"$1", :"$2", :"$3"}
    :ets.select_replace(table(), [{mine, [], [{{id, dispatcher, :"$1", :"$2", :"$3"}}]}])
  end

  @doc "Who has the update, or `:done`, or `:let_go`. `nil` for one that isn't here."
  def holder(id) do
    case :ets.lookup(table(), id) do
      [{_, _, _, :done, _}] -> :done
      [{_, _, _, :let_go, _}] -> :let_go
      [{_, holder, _, _, _}] -> holder
      [] -> nil
    end
  end

  def done?(id), do: holder(id) == :done

  @doc "The handler of the update starts now, unless it already has, or the bot is closing."
  def start?(id) do
    :ets.insert_new(table(), {id, self(), 0, :open, nil})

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
    :ets.select(table(), [{{:_, :"$1", :_, :done, :_}, [{:is_pid, :"$1"}], [true]}], 1) !=
      :"$end_of_table"
  end

  @doc "Forget the updates that were finished more than `ago` ms ago. For a webhook."
  def forget_finished(ago) do
    old = [{{:_, :_, :_, :done, :"$1"}, [{:<, :"$1", now() - ago}], [true]}]
    :ets.select_delete(table(), old)
  end

  @doc """
  Stop holding the offset back for the oldest updates, as far as each of them waits for
  a handler that has been at work for more than `stuck_after` ms. Up to the id `last`.

  For when nothing else gets through any more. Returns how many they are.
  """
  def let_go(last, stuck_after) do
    stuck = at_work_for(stuck_after)
    open = [{{:"$1", :"$2", :_, :open, :_}, [{:"=<", :"$1", last}], [{{:"$1", :"$2"}}]}]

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
         open = [{{:"$1", :"$2", :_, :open, :_}, [], [{{:"$1", :"$2"}}]}],
         ids = for({id, holder} <- :ets.select(table(), open), holder in stuck, do: id),
         true <- length(ids) >= at_least do
      go_on_without(ids, stuck_after)
    else
      _ -> 0
    end
  end

  # The dispatchers whose handler has been at work for longer than that.
  defp at_work_for(stuck_after) do
    at_work = [{{:_, :"$1", :_, :"$2", :"$3"}, still_at_work(stuck_after), [:"$1"]}]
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
    row = fn state -> {:"$1", :"$2", :"$3", state, :"$4"} end
    :ets.select_replace(table(), [{row.(:open), [{:"=:=", :"$1", id}], [{row.(:let_go)}]}])
  end

  defp still_at_work(stuck_after),
    do: [{:"/=", :"$2", :done}, {:is_integer, :"$3"}, {:<, :"$3", now() - stuck_after}]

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

    %{last_ok_at: ok_at, last_error_at: error_at, last_error: error}
  rescue
    # No table: the bot isn't running, and nothing has heard from Telegram. If others are,
    # the question is which of them was meant.
    error in ArgumentError ->
      if Config.current() == nil and Config.names() != [], do: reraise(error, __STACKTRACE__)
      %{last_ok_at: nil, last_error_at: nil, last_error: nil}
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
