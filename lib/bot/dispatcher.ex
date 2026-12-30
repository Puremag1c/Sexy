defmodule Sexy.Bot.Dispatcher do
  @moduledoc """
  Serial update executor — your `Sexy.Bot.Session` callbacks run here.

  The `Sexy.Bot.Poller` routes each update to one of the partitions
  (a `PartitionSupervisor` pool) keyed by chat id, so updates of the **same
  chat are processed in order** — the session state machine never sees them
  race — while different chats run concurrently across partitions.

  A crashing handler is logged and the partition's queue moves on: isolation
  without losing ordering. So it does when a process linked to a handler crashes.
  Texts in the values that Elixir quotes with an error, the update among them, are logged
  at the level `debug` only.

  Note the ceiling: a slow handler delays other chats that hash into the same
  partition (head-of-line blocking). There are as many partitions as the machine has
  cores, and at least 16.
  """
  # ponytail: hashed pool → HOL blocking within a partition. Per-chat
  # processes are the upgrade if that matters.
  # When the bot stops, the Poller waits for the handlers. Whatever is still at work
  # after that has had its time, and the partitions are stopped one after another.
  use GenServer, shutdown: :brutal_kill

  alias Sexy.Bot.{Config, Updates}

  require Logger

  # The option :bot is the name of the bot, if it has one.
  def start_link(opts), do: GenServer.start_link(__MODULE__, opts[:bot])

  @impl true
  def init(bot) do
    # The callbacks run here, and what they send is this bot's.
    Config.work_for(bot)
    # A handler's Task that crashes would take the whole queue along.
    Process.flag(:trap_exit, true)
    # Sexy.Bot.Api.with_429_retry/1 looks whether chats wait behind it, Sexy.Bot.close/1
    # whether it is asked by the bot itself.
    Process.put({Sexy.Bot, :handles_updates}, {:bot, bot})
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

    Process.delete({Sexy.Bot, :callback})
    # A crash counts too: the same update would crash the same way again.
    Updates.done(id)
  end

  defp log_crash(id, kind, reason, stacktrace) do
    reason = Exception.normalize(kind, reason, stacktrace)
    plain = Exception.format(kind, without_text(reason), without_text(stacktrace))
    Logger.error("#{Config.tag("Sexy.Bot")} | the handler of update #{id} crashed: #{plain}")

    Logger.debug(fn ->
      "#{Config.tag("Sexy.Bot")} | update #{id}, the crash with its values: " <>
        Exception.format(kind, reason, stacktrace)
    end)
  end

  # Elixir quotes the values it stumbled over, and here these are what people have written
  # to the bot. Every string in them is hidden, names of fields, numbers and atoms stay:
  # %{chat: %{id: 5, first_name: "[hidden]"}}. The message of an exception stays as well.
  @quoted [:term, :value, :args, :original, :changeset]

  # Its message is the exception: it quotes the text that an app could not encode.
  defp without_text(%Jason.EncodeError{message: message} = error),
    do: %{error | message: String.replace(message, ~r/ in .*/s, " in a text")}

  defp without_text(error) when is_exception(error),
    do: :maps.map(fn k, v -> if k in @quoted, do: without_text(v), else: v end, error)

  defp without_text(map) when is_map(map), do: :maps.map(fn _key, v -> without_text(v) end, map)

  defp without_text(tuple) when is_tuple(tuple),
    do: tuple |> Tuple.to_list() |> without_text() |> List.to_tuple()

  # Not Enum.map/2: the tail of an improper list is no list.
  defp without_text([head | tail]), do: [without_text(head) | without_text(tail)]
  defp without_text(text) when is_bitstring(text), do: "[hidden]"
  defp without_text(value), do: value

  # Answered once everything dispatched before is done.
  @impl true
  def handle_call(:finish, _from, state), do: {:reply, :ok, state}
  def handle_call({:done?, id}, _from, state), do: {:reply, Updates.done?(id), state}

  @impl true
  def handle_info({:EXIT, _pid, reason}, state) when reason in [:normal, :shutdown],
    do: {:noreply, state}

  def handle_info({:EXIT, pid, reason}, state) do
    died = "#{Config.tag("Sexy.Bot")} | #{inspect(pid)}, linked to an update handler, died: "
    Logger.warning(died <> Exception.format_exit(without_text(reason)))
    Logger.debug(fn -> died <> Exception.format_exit(reason) end)
    {:noreply, state}
  end

  # Late answers to calls a handler has given up on, for example.
  def handle_info(msg, state) do
    Logger.debug("Sexy.Bot.Dispatcher ignored message: #{inspect(msg)}")
    {:noreply, state}
  end
end
