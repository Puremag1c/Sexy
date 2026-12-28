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

  # {update_id, dispatcher, how many times its handler was started, state, when it was
  # started last}, where the state is
  #   :open    not finished, holds the offset back
  #   :let_go  not finished, Telegram may forget it (let_go/2)
  #   :done    finished, stays until Telegram has forgotten it
  #
  # A row, not "every id below the offset is an old one": after a week without
  # updates Telegram goes on from a random id, a lower one too.
  #
  # Besides, {:closing, poller} from the stop of a Poller to the start of the next,
  # {:last_ok, at} and {:last_error, at, reason}: how the last polls went.

  def new(bot) do
    named = if bot == nil, do: [:named_table], else: []
    :ets.new(__MODULE__, [:public, :ordered_set | named])
  end

  @doc "The offset to ask Telegram with."
  def offset do
    case :ets.select(table(), [{{:"$1", :_, :_, :open, :_}, [], [:"$1"]}], 1) do
      {[oldest], _} -> oldest
      :"$end_of_table" -> :atomics.get(offset_ref(), 1)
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

  @doc "Is this update to be handled by `dispatcher`? Not if it already was, or is being."
  def take?(id, dispatcher) do
    case :ets.lookup(table(), id) do
      [] ->
        :ets.insert(table(), {id, dispatcher, 0, :open, nil})
        :atomics.put(offset_ref(), 1, id + 1)
        true

      [{_, _, _, :done, _}] ->
        false

      [{_, holder, starts, _, _}] ->
        not Process.alive?(holder) and take_over?(id, dispatcher, starts)
    end
  end

  # Its dispatcher was killed. One more try for the update it was busy with, and no
  # third: the update may be what kills it, and would take the whole app down.
  defp take_over?(id, _dispatcher, starts) when starts > 1 do
    Logger.error(
      "#{Config.tag("Sexy.Bot")} | update #{id} killed the process of its handler twice, it is not tried again"
    )

    done(id)
    false
  end

  defp take_over?(id, dispatcher, _starts),
    do: :ets.update_element(table(), id, [{2, dispatcher}, {5, nil}])

  @doc "The handler of the update starts now, unless the bot is closing."
  def start?(id) do
    :ets.insert_new(table(), {id, self(), 0, :open, nil})

    case :ets.lookup(table(), :closing) do
      [] ->
        :ets.update_counter(table(), id, {3, 1})
        :ets.update_element(table(), id, {5, now()})

      # If only the Poller has stopped, the next one finds the holder dead and hands
      # the update out again.
      [{:closing, poller}] ->
        :ets.update_element(table(), id, {2, poller})
        false
    end
  end

  def done(id), do: :ets.update_element(table(), id, {4, :done})

  @doc """
  Stop holding the offset back for the oldest updates, as far as each of them waits for
  a handler that has been at work for more than `stuck_after` ms. Up to the id `last`.

  For when nothing else gets through any more. Returns how many they are.
  """
  def let_go(last, stuck_after) do
    at_work = [{{:_, :"$1", :_, :"$2", :"$3"}, still_at_work(stuck_after), [:"$1"]}]
    stuck = :ets.select(table(), at_work)
    open = [{{:"$1", :"$2", :_, :open, :_}, [{:"=<", :"$1", last}], [{{:"$1", :"$2"}}]}]

    ids =
      for {id, _} <- Enum.take_while(:ets.select(table(), open), &(elem(&1, 1) in stuck)), do: id

    if ids != [] do
      Logger.error(
        "#{Config.tag("Sexy.Bot")} | update #{hd(ids)} is held up by a handler that takes more than " <>
          "#{stuck_after} ms, and new updates don't get through. Going on without waiting " <>
          "for #{length(ids)} unfinished: they are lost if the bot stops or dies first"
      )
    end

    Enum.each(ids, &let_go/1)
    length(ids)
  end

  defp let_go(id), do: :ets.update_element(table(), id, {4, :let_go})

  defp still_at_work(stuck_after),
    do: [{:"/=", :"$2", :done}, {:is_integer, :"$3"}, {:<, :"$3", now() - stuck_after}]

  @doc "From here on no handler is started: what is unfinished now stays with Telegram."
  def close, do: :ets.insert(table(), {:closing, self()})

  def reopen, do: :ets.delete(table(), :closing)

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

  @doc "The table goes, and the next bot in this VM is to begin with the unfinished ones."
  def rewind, do: :atomics.put(offset_ref(), 1, offset())

  # Atomics, not a term somewhere: it changes with every update.
  defp offset_ref, do: Config.get(:offset_ref)
  defp table, do: Config.get(:updates)

  defp now, do: System.monotonic_time(:millisecond)
end
