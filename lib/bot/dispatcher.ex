defmodule Sexy.Bot.Dispatcher do
  @moduledoc """
  Serial update executor: runs your `Sexy.Bot.Session` callbacks, one after another.

  The `Sexy.Bot.Poller` routes each update to one of the partitions
  (a `PartitionSupervisor` pool) keyed by chat id, so updates of the **same
  chat are processed in order** — the session state machine never sees them
  race — while different chats run concurrently across partitions.

  Each callback runs in a process of its own, which ends with it. What it leaves there is gone
  then: `Process.put/2`, a Gettext locale, the metadata of the Logger, an ETS table that it
  owns, a job of `:timer.apply_interval/4`. So nothing that a handler does to its process
  concerns another chat.

  A handler that crashes is logged, and the queue moves on. If its process is killed, by a
  limit of memory for example, it is started once more, and not a third time. When a process
  that is linked to a handler crashes, that is logged and the handler goes on. If the VM has no
  process left for a handler, its queue waits for one, and the log says so.
  Texts in the values that Elixir quotes with an error, the update among them, are logged
  at the level `debug` only.

  Note the ceiling: a slow handler delays other chats that hash into the same
  partition (head-of-line blocking). There are as many partitions as the machine has
  cores, and at least 16.
  """
  # ponytail: hashed pool → HOL blocking within a partition. Per-chat
  # processes are the upgrade if that matters.
  # When the bot stops, the Poller waits for the handlers. Whatever is still at work after that
  # has had its time: this process doesn't trap exits, so it ends at once, and its handler too.
  use GenServer

  alias Sexy.Bot.{Config, Updates}

  require Logger

  # So long a queue waits before it looks for a process again.
  @look_again 1_000

  # The option :bot is the name of the bot, if it has one.
  def start_link(opts), do: GenServer.start_link(__MODULE__, opts[:bot])

  # The state is the supervisor of the handler. Each queue has its own, linked to it, so that
  # the handler ends with its queue, however that ends: the next queue would handle the same
  # chat beside it. Under Sexy.Bot.TaskSupervisor it would go on.
  @impl true
  def init(bot) do
    Config.work_for(bot)
    {:ok, handlers} = Task.Supervisor.start_link()
    {:ok, handlers}
  end

  @impl true
  def handle_cast({:dispatch, id, fun}, handlers) do
    if Updates.start?(id), do: handle(id, fun, handlers)
    {:noreply, handlers}
  end

  defp handle(id, fun, handlers) do
    bot = Config.current()

    case start(handlers, fn -> run(bot, id, fun) end) do
      {:ok, task} ->
        # If it hangs, the log says where it stands: Updates.say_if_behind/2.
        Process.put({Sexy.Bot, :handler}, task.pid)
        ended(Task.yield(task, :infinity), id, fun, handlers)

      {:error, error} ->
        Updates.not_started(id)

        Logger.error(
          "#{Config.tag("Sexy.Bot")} | update #{id} waits, there is no process for its handler: " <>
            inspect(error, limit: 4, printable_limit: 60)
        )

        Process.sleep(@look_again)
        if Updates.start?(id), do: handle(id, fun, handlers)
    end
  end

  # The VM may have as many processes as it may have. The queue waits then and doesn't end:
  # nobody could start it again, so the bot would end, and the app with it.
  defp start(handlers, run) do
    {:ok, Task.Supervisor.async_nolink(handlers, run, shutdown: :brutal_kill)}
  rescue
    error -> {:error, error}
  end

  # A crash counts too: the same update would crash the same way again.
  defp ended({:ok, _}, id, _fun, _handlers), do: Updates.done(id)

  defp ended({:exit, reason}, id, fun, handlers) do
    lost = "update #{id} has lost one of its two tries, the process of its handler died: "
    log_exit(lost, reason, :error)
    if Updates.start_again?(id), do: handle(id, fun, handlers)
  end

  # In the process of the handler. Its answer goes to the queue, so it is a short one.
  defp run(bot, id, fun) do
    # What the callback sends is this bot's.
    Config.work_for(bot)
    # Sexy.Bot.Api.with_429_retry/1 looks whether chats wait behind it, Sexy.Bot.close/1
    # whether it is asked by the bot itself.
    Process.put({Sexy.Bot, :handles_updates}, {:bot, bot})
    # A Task of the callback that crashes would take it along.
    Process.flag(:trap_exit, true)

    try do
      fun.()
    catch
      kind, reason -> log_crash(id, kind, reason, __STACKTRACE__)
    end

    log_linked()
  end

  # Elixir reports a Task or a GenServer that crashes, but not every process that ends.
  defp log_linked do
    receive do
      {:EXIT, _pid, reason} when reason in [:normal, :shutdown] ->
        log_linked()

      {:EXIT, pid, reason} ->
        log_exit("#{inspect(pid)}, linked to an update handler, died: ", reason, :warning)
        log_linked()
    after
      0 -> :ok
    end
  end

  defp log_exit(who, reason, level) do
    died = "#{Config.tag("Sexy.Bot")} | " <> who
    plain = plain(:exit, reason)
    Logger.log(level, died <> Exception.format_exit(plain))
    if plain != reason, do: Logger.debug(fn -> died <> Exception.format_exit(reason) end)
  end

  defp log_crash(id, kind, reason, stacktrace) do
    # Hidden before Elixir words it: it puts values into the messages of its own errors.
    plain = Exception.format(kind, plain(kind, reason), without_text(stacktrace))
    Logger.error("#{Config.tag("Sexy.Bot")} | the handler of update #{id} crashed: #{plain}")

    Logger.debug(fn ->
      "#{Config.tag("Sexy.Bot")} | update #{id}, the crash with its values: " <>
        Exception.format(kind, reason, stacktrace)
    end)
  end

  # Elixir quotes the values it stumbled over, and here these are what people have written
  # to the bot. Every string in them is hidden, names of fields, numbers and atoms stay:
  # %{chat: %{id: 5, first_name: "[hidden]"}}.
  #
  # The message of an exception stays as well, and so do the fields that it may be made of. But
  # only of the one that is the reason itself. In a value, {:error, exception} for example, it
  # is a value too: Elixir doesn't show its message there, but all its fields.
  defp plain(:error, reason), do: plain_error(reason)
  defp plain(:exit, reason), do: plain_exit(reason)
  defp plain(:throw, value), do: without_text(value)

  # What these fields have is quoted in the message.
  @quoted [:term, :key, :value, :args, :enumerable, :original, :changeset]

  # Its message is the exception: it quotes the text that an app could not encode.
  defp plain_error(%Jason.EncodeError{message: message} = error),
    do: %{error | message: String.replace(message, ~r/ in .*/s, " in a text")}

  defp plain_error(error) when is_exception(error),
    do: :maps.map(fn k, v -> if k in @quoted, do: without_text(v), else: v end, error)

  # One of Erlang's own, {:badmatch, value} for example.
  defp plain_error(reason), do: without_text(reason)

  # The reason stands where Exception.format_exit/1 looks for it.
  defp plain_exit({error, [{module, function, _, _} | _] = stacktrace})
       when is_atom(module) and is_atom(function),
       do: {plain_error(error), without_text(stacktrace)}

  defp plain_exit({:shutdown, {:failed_to_start_child, child, {:EXIT, reason}}}),
    do: {:shutdown, {:failed_to_start_child, without_text(child), {:EXIT, plain_exit(reason)}}}

  defp plain_exit({:shutdown, {:failed_to_start_child, child, reason}}),
    do: {:shutdown, {:failed_to_start_child, without_text(child), plain_exit(reason)}}

  defp plain_exit({reason, {module, function, args}})
       when is_atom(module) and is_atom(function) and is_list(args),
       do: {plain_exit(reason), {module, function, without_text(args)}}

  defp plain_exit(reason), do: without_text(reason)

  defp without_text(map) when is_map(map), do: :maps.map(fn _key, v -> without_text(v) end, map)

  defp without_text(tuple) when is_tuple(tuple),
    do: tuple |> Tuple.to_list() |> without_text() |> List.to_tuple()

  # Not Enum.map/2: the tail of an improper list is no list.
  defp without_text([head | tail]), do: [without_text(head) | without_text(tail)]
  defp without_text(text) when is_bitstring(text), do: "[hidden]"
  defp without_text(value), do: value

  # Answered once everything dispatched before is done.
  @impl true
  def handle_call(:finish, _from, handlers), do: {:reply, :ok, handlers}
  def handle_call({:done?, id}, _from, handlers), do: {:reply, Updates.done?(id), handlers}

  # What a library sends to all `$callers` of a handler, for example.
  @impl true
  def handle_info(msg, handlers) do
    Logger.debug("Sexy.Bot.Dispatcher ignored message: #{inspect(msg)}")
    {:noreply, handlers}
  end
end
