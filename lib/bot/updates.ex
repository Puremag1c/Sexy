defmodule Sexy.Bot.Updates do
  @moduledoc false
  # Which updates are being handled, and up to where Telegram may forget them.
  #
  # Telegram takes everything below the offset of a getUpdates call for received
  # and never gives it again. So the offset is the oldest update still unfinished,
  # and Telegram repeats what stands behind it with every poll; this table tells the
  # repeated ones from the new.
  #
  # The table belongs to Sexy.Bot.Config: a crash of the Poller or of a Dispatcher
  # must not make it forget an update that is being handled.

  require Logger

  @table __MODULE__

  # {update_id, dispatcher, how many times its handler was started, state}, where
  #   :open    not finished, holds the offset back
  #   :let_go  not finished, Telegram may forget it (let_go/1)
  #   :done    finished, stays until Telegram has forgotten it
  #
  # A row, not "every id below the offset is an old one": after a week without
  # updates Telegram goes on from a random id, a lower one too.

  def init do
    :ets.new(@table, [:named_table, :public, :ordered_set])

    # Atomics, not persistent_term: it changes with every update, and frequent
    # persistent_term writes trigger a global GC. Outlives the bot, for one that is
    # stopped and started in the same VM.
    if :persistent_term.get({Sexy.Bot, :offset_ref}, nil) == nil do
      :persistent_term.put({Sexy.Bot, :offset_ref}, :atomics.new(1, signed: true))
    end

    :ok
  end

  @doc "The offset to ask Telegram with."
  def offset do
    case :ets.select(@table, [{{:"$1", :_, :_, :open}, [], [:"$1"]}], 1) do
      {[oldest], _} -> oldest
      :"$end_of_table" -> :atomics.get(offset_ref(), 1)
    end
  end

  @doc "Telegram has been asked with this offset: it won't repeat what is below."
  def confirmed(offset) do
    :ets.select_delete(@table, [{{:"$1", :_, :_, :done}, [{:<, :"$1", offset}], [true]}])
  end

  @doc "Is this update to be handled by `dispatcher`? Not if it already was, or is being."
  def take?(id, dispatcher) do
    case :ets.lookup(@table, id) do
      [] ->
        :ets.insert(@table, {id, dispatcher, 0, :open})
        :atomics.put(offset_ref(), 1, id + 1)
        true

      [{_, _, _, :done}] ->
        false

      [{_, holder, starts, _}] ->
        not Process.alive?(holder) and take_over?(id, dispatcher, starts)
    end
  end

  # Its dispatcher was killed. One more try for the update it was busy with, and no
  # third: the update may be what kills it, and would take the whole app down.
  defp take_over?(id, _dispatcher, starts) when starts > 1 do
    Logger.error(
      "Sexy.Bot | update #{id} killed the process of its handler twice, it is not tried again"
    )

    done(id)
    false
  end

  defp take_over?(id, dispatcher, _starts), do: :ets.update_element(@table, id, {2, dispatcher})

  def started(id), do: :ets.update_counter(@table, id, {3, 1}, {id, self(), 0, :open})

  def done(id), do: :ets.update_element(@table, id, {4, :done})

  @doc """
  Stop holding the offset back for the updates up to `id`, however far they are.

  For when nothing else gets through any more. If the bot dies now, they are lost.
  """
  def let_go(id) do
    open = [{{:"$1", :_, :_, :open}, [{:"=<", :"$1", id}], [:"$1"]}]
    [oldest | _] = ids = :ets.select(@table, open)

    Logger.error(
      "Sexy.Bot | the handler of update #{oldest} takes so long that new updates " <>
        "don't get through. Going on without waiting for #{length(ids)} unfinished: " <>
        "they are lost if the bot dies before they end"
    )

    Enum.each(ids, &:ets.update_element(@table, &1, {4, :let_go}))
  end

  @doc "The bot stops here: the next one in this VM is to begin with the unfinished ones."
  def rewind, do: :atomics.put(offset_ref(), 1, offset())

  defp offset_ref, do: :persistent_term.get({Sexy.Bot, :offset_ref})
end
