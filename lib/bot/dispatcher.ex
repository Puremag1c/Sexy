defmodule Sexy.Bot.Dispatcher do
  @moduledoc """
  Serial update executor — your `Sexy.Bot.Session` callbacks run here.

  The `Sexy.Bot.Poller` routes each update to one of the partitions
  (a `PartitionSupervisor` pool) keyed by chat id, so updates of the **same
  chat are processed in order** — the session state machine never sees them
  race — while different chats run concurrently across partitions.

  A crashing handler is logged and the partition's queue moves on: isolation
  without losing ordering. So it does when a process linked to a handler crashes.

  Note the ceiling: a slow handler delays other chats that hash into the same
  partition (head-of-line blocking).
  """
  # ponytail: hashed pool → HOL blocking within a partition. Per-chat
  # processes are the upgrade if that matters.
  use GenServer

  alias Sexy.Bot.Updates

  require Logger

  def start_link(_opts), do: GenServer.start_link(__MODULE__, :ok)

  @impl true
  def init(:ok) do
    # A handler's Task that crashes would take the whole queue along.
    Process.flag(:trap_exit, true)
    {:ok, :ok}
  end

  @impl true
  def handle_cast({:dispatch, id, fun}, state) do
    Updates.started(id)

    try do
      fun.()
    rescue
      e ->
        Logger.error(
          "Sexy.Bot update handler crashed: #{Exception.format(:error, e, __STACKTRACE__)}"
        )
    catch
      kind, reason ->
        Logger.error("Sexy.Bot update handler #{kind}: #{inspect(reason)}")
    end

    # A crash counts too: the same update would crash the same way again.
    Updates.done(id)
    {:noreply, state}
  end

  # Answered once everything dispatched before is done.
  @impl true
  def handle_call(:finish, _from, state), do: {:reply, :ok, state}

  @impl true
  def handle_info({:EXIT, _pid, reason}, state) when reason in [:normal, :shutdown],
    do: {:noreply, state}

  def handle_info({:EXIT, pid, reason}, state) do
    Logger.warning(
      "Sexy.Bot | #{inspect(pid)}, linked to an update handler, died: #{inspect(reason)}"
    )

    {:noreply, state}
  end

  # Late answers to calls a handler has given up on, for example.
  def handle_info(msg, state) do
    Logger.debug("Sexy.Bot.Dispatcher ignored message: #{inspect(msg)}")
    {:noreply, state}
  end
end
