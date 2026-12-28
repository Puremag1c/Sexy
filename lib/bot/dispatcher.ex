defmodule Sexy.Bot.Dispatcher do
  @moduledoc """
  Serial update executor — your `Sexy.Bot.Session` callbacks run here.

  The `Sexy.Bot.Poller` routes each update to one of the partitions
  (a `PartitionSupervisor` pool) keyed by chat id, so updates of the **same
  chat are processed in order** — the session state machine never sees them
  race — while different chats run concurrently across partitions.

  A crashing handler is logged and the partition's queue moves on: isolation
  without losing ordering. So it does when a process linked to a handler crashes.
  The values that Elixir prints with an error, the update among them, are logged at the
  level `debug` only.

  Note the ceiling: a slow handler delays other chats that hash into the same
  partition (head-of-line blocking). There are as many partitions as the machine has
  cores, and at least 16.
  """
  # ponytail: hashed pool → HOL blocking within a partition. Per-chat
  # processes are the upgrade if that matters.
  # When the bot stops, the Poller waits for the handlers. Whatever is still at work
  # after that has had its time, and the partitions are stopped one after another.
  use GenServer, shutdown: :brutal_kill

  alias Sexy.Bot.Updates

  require Logger

  def start_link(_opts), do: GenServer.start_link(__MODULE__, :ok)

  @impl true
  def init(:ok) do
    # A handler's Task that crashes would take the whole queue along.
    Process.flag(:trap_exit, true)
    # Sexy.Bot.Api.with_429_retry/1 looks whether chats wait behind it.
    Process.put({Sexy.Bot, :handles_updates}, true)
    {:ok, :ok}
  end

  @impl true
  def handle_cast({:dispatch, id, fun}, state) do
    if Updates.start?(id), do: handle(id, fun)
    {:noreply, state}
  end

  defp handle(id, fun) do
    try do
      fun.()
    catch
      kind, reason -> log_crash(id, kind, reason, __STACKTRACE__)
    end

    # A crash counts too: the same update would crash the same way again.
    Updates.done(id)
  end

  defp log_crash(id, kind, reason, stacktrace) do
    reason = Exception.normalize(kind, reason, stacktrace)
    plain = Exception.format(kind, without_values(reason), Enum.map(stacktrace, &arity_only/1))
    Logger.error("Sexy.Bot | the handler of update #{id} crashed: #{plain}")

    Logger.debug(fn ->
      "Sexy.Bot | update #{id}, the crash with its values: " <>
        Exception.format(kind, reason, stacktrace)
    end)
  end

  # Elixir prints the values it stumbled over, and here that is what people have written
  # to the bot. In these cases the reason is clear without them. In the others (a
  # MatchError) the value is the reason and stays.
  defp without_values(%KeyError{message: nil, key: key, term: %{} = term} = error) do
    keys = term |> Map.keys() |> Enum.sort()
    %{error | message: "key #{inspect(key)} not found, there are #{inspect(keys)}"}
  end

  defp without_values({reason, {GenServer, :call, [server, _request, timeout]}}),
    do: {reason, {GenServer, :call, [server, :hidden, timeout]}}

  # The exit of a process that has crashed.
  defp without_values({reason, [{_, _, _, _} | _] = stacktrace}),
    do: {without_values(reason), Enum.map(stacktrace, &arity_only/1)}

  defp without_values(reason), do: reason

  defp arity_only({module, function, args, location}) when is_list(args),
    do: {module, function, length(args), location}

  defp arity_only(entry), do: entry

  # Answered once everything dispatched before is done.
  @impl true
  def handle_call(:finish, _from, state), do: {:reply, :ok, state}

  @impl true
  def handle_info({:EXIT, _pid, reason}, state) when reason in [:normal, :shutdown],
    do: {:noreply, state}

  def handle_info({:EXIT, pid, reason}, state) do
    Logger.warning(
      "Sexy.Bot | #{inspect(pid)}, linked to an update handler, died: " <>
        Exception.format_exit(without_values(reason))
    )

    {:noreply, state}
  end

  # Late answers to calls a handler has given up on, for example.
  def handle_info(msg, state) do
    Logger.debug("Sexy.Bot.Dispatcher ignored message: #{inspect(msg)}")
    {:noreply, state}
  end
end
