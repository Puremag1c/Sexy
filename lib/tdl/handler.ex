defmodule Sexy.TDL.Handler do
  @moduledoc """
  GenServer that deserializes TDLib JSON into Elixir structs and forwards them to the app.

  Receives raw JSON strings from `Sexy.TDL.Backend`, decodes them, and recursively
  converts nested `@type` objects into the corresponding `Sexy.TDL.Object.*` structs.

  Every event of a session goes through here, so the app gets them in the order in which
  they happened. When the session stops this process first works off what it still has.

  Started automatically by `Sexy.TDL.Riser` — not called directly.

  ## Event types

  The handler forwards deserialized objects to `app_pid` as `{:recv, struct}`
  (e.g. `%Sexy.TDL.Object.UpdateNewMessage{}`). Your TDLib may be newer than the structs: an event
  that has none comes as TDLib has sent it, a map with strings for keys, and so does an object
  inside of another one. System and proxy events (`{:system_event, type, details}`,
  `{:proxy_event, text}`) come from `Sexy.TDL.Backend` as they are.

  One event is not forwarded: that TDLib waits for its parameters, if it is Sexy that sends
  them (see `Sexy.TDL.open/3`).
  """
  # Stopped after the Backend, so its queue has an end by then, and the order to stop stands
  # behind it. However long that takes: what TDLib has said it doesn't say again.
  @doc false
  use GenServer, shutdown: :infinity

  alias Sexy.TDL.Registry

  require Logger

  @wait %{"@type" => "authorizationStateWaitTdlibParameters"}

  # receiver: {pid, monitor} of the process that gets the events. {pid, :dead} if it is, and
  #   {pid, :said} once the log has it
  # lost: the session is gone, and the log says so already
  defstruct [:session, :receiver, lost: false]

  # The queue off the heap: see Sexy.TDL.Backend.
  @doc false
  def start_link(session_name) do
    GenServer.start_link(__MODULE__, session_name, spawn_opt: [message_queue_data: :off_heap])
  end

  @doc false
  def init(session) do
    # The order to stop is to wait in the queue like a message.
    Process.flag(:trap_exit, true)

    # The registry entry can be gone (session closed mid-restart) — stop
    # cleanly instead of crash-looping the whole Riser.
    if Registry.update(session, handler_pid: self()),
      do: {:ok, %__MODULE__{session: session}},
      else: {:stop, :session_unregistered}
  end

  @doc false
  # For the Riser once all the children have started: a receiver that is dead before that may
  # be one of them, and about to come back.
  def watch_receiver(session) do
    with handler when is_pid(handler) <- Registry.get(session, :handler_pid),
         do: send(handler, :watch_receiver)

    :ignore
  end

  @doc false
  # Returns once the receiver of the moment has it.
  def tell(handler, event), do: GenServer.call(handler, {:event, event}, :infinity)

  def handle_call({:event, event}, _from, state), do: {:reply, :ok, hand_on(event, state)}

  # Messages from Backend
  def handle_info({:backend, text}, state),
    do: {:noreply, text |> events(state.session) |> Enum.reduce(state, &hand_on/2)}

  def handle_info({:event, event}, state), do: {:noreply, hand_on(event, state)}

  def handle_info(:watch_receiver, state) do
    # No receiver: the session was killed.
    pid = Registry.get(state.session, :app_pid)
    {:noreply, %{state | receiver: pid && watch(pid)}}
  end

  def handle_info({:DOWN, ref, _, pid, _reason}, %{receiver: {pid, ref}} = state),
    do: {:noreply, %{state | receiver: {pid, :dead}}}

  def handle_info(msg, state) do
    Logger.debug("Sexy.TDL.Handler ignored message: #{inspect(msg)}")
    {:noreply, state}
  end

  # The next Handler begins with the news that the session was started again, and that might
  # overtake the last event from here. Once the receiver is asked whether it lives, it has
  # that: is_process_alive/1.
  def terminate(_reason, state) do
    with pid when is_pid(pid) <- Registry.get(state.session, :app_pid), do: Process.alive?(pid)
  end

  # Crash reports print the last message, and this one holds what people write.
  @doc false
  def format_status(status) do
    Map.new(status, fn
      {:message, {:backend, text}} when is_binary(text) -> {:message, {:backend, byte_size(text)}}
      other -> other
    end)
  end

  # Private

  defp hand_on(event, %{session: session} = state) do
    case Registry.get(session) do
      # The name may belong to another session by now, if this one was killed.
      %{handler_pid: me, app_pid: pid, port: port} when me == self() ->
        send(pid, event)
        state = %{state | receiver: receiver(pid, state.receiver)}
        if state.receiver == {pid, :dead}, do: nobody_receives(pid, port, state), else: state

      _ ->
        unless state.lost,
          do: Logger.warning("#{session}: TDLib's last events are lost, the session is gone")

        %{state | lost: true}
    end
  end

  # Sexy.TDL.attach/2 has named another one. Seen here, where the events go out, and not told
  # by its caller, who may be killed before it gets to that.
  defp receiver(pid, {former, ref}) when pid != former do
    if is_reference(ref), do: Process.demonitor(ref, [:flush])
    watch(pid)
  end

  defp receiver(_pid, same_or_none_yet), do: same_or_none_yet

  # Asked once, not before each event: a receiver that is busy takes its time with the answer.
  defp watch(pid),
    do: {pid, if(Process.alive?(pid), do: Process.monitor(pid), else: :dead)}

  # Said when an event is lost, not when the receiver dies. No alarm if the session is about
  # to stop: an app that stops has often stopped its receiver first.
  defp nobody_receives(pid, port, state) do
    Logger.log(
      if(port, do: :warning, else: :info),
      "#{state.session}: nobody receives TDLib's events, #{inspect(pid)} is dead. They are " <>
        "dropped until another process takes over with Sexy.TDL.attach/2"
    )

    %{state | receiver: {pid, :said}}
  end

  # What a line of TDLib's is to the app: one event, or none.
  defp events(text, session) do
    case Jason.decode(text) do
      {:ok, %{"@cli" => cli}} ->
        Logger.debug("#{session}: CLI event #{inspect(cli)}")
        []

      {:ok, %{"@type" => _} = json} ->
        object(json, session)

      {:ok, _} ->
        Logger.warning("#{session}: unknown JSON structure received")
        []

      {:error, _} ->
        # Cut or broken, it may still be somebody's message.
        Logger.warning("#{session}: invalid JSON from backend, #{byte_size(text)} bytes")
        Logger.debug(fn -> "#{session}: invalid JSON from backend: #{inspect(text)}" end)
        []
    end
  end

  # The answer to Backend's own request.
  defp object(%{"@extra" => "sexy_log"} = json, session) do
    if json["@type"] == "error" do
      Logger.warning(
        "#{session}: TDLib's log still shares the pipe with its answers: #{json["message"]}"
      )
    end

    []
  end

  # The app was first: a receiver among the children, for example, that has asked TDLib where
  # it stands. Nobody waits for parameters any more.
  defp object(%{"@extra" => "sexy_login", "message" => "Unexpected setTdlibParameters"}, session) do
    Logger.info("#{session}: TDLib had its parameters already, the app has sent them")
    []
  end

  # The answer to the parameters that Sexy has sent. After a refusal TDLib goes on waiting,
  # but doesn't ask again: now the app is asked in its place.
  defp object(%{"@extra" => "sexy_login"} = json, session) do
    if json["@type"] == "error" do
      Logger.error("#{session}: TDLib refused the parameters: #{json["message"]}")
      event(%{"@type" => "updateAuthorizationState", "authorization_state" => @wait}, session)
    else
      []
    end
  end

  # Sexy has the parameters and sends them by itself, so this is no question for the app.
  defp object(%{"authorization_state" => @wait} = json, session),
    do: if(Registry.get(session, :login) == :auto, do: [], else: event(json, session))

  defp object(json, session), do: event(json, session)

  defp event(json, session), do: [{:recv, recurse_if_typed(json, session)}]

  # Once for each type: a TDLib that is newer than the structs may send thousands of them.
  defp no_object(%{"@type" => type}, session) do
    unless Process.put({:no_object, type}, true),
      do: Logger.info("#{session}: Sexy has no struct for #{inspect(type)}, the app gets a map")
  end

  defp recursive_match(json, session) when is_map(json) do
    struct = match_object(json)

    struct
    |> Map.from_struct()
    |> Enum.reduce(struct, fn
      {key, value}, acc when is_map(value) and not is_struct(value) ->
        %{acc | key => recurse_if_typed(value, session)}

      {key, value}, acc when is_list(value) ->
        %{acc | key => Enum.map(value, &recurse_if_typed(&1, session))}

      _, acc ->
        acc
    end)
  end

  # TDLib may be newer than the structs. Then this one object stays as it came, and nothing is
  # lost: neither an event of its own nor what is around it, a message for example.
  defp recurse_if_typed(%{"@type" => _} = item, session) do
    recursive_match(item, session)
  rescue
    _ ->
      no_object(item, session)
      item
  end

  # vector<vector<T>> fields (e.g. inline keyboard rows) nest lists in lists
  defp recurse_if_typed(item, session) when is_list(item),
    do: Enum.map(item, &recurse_if_typed(&1, session))

  defp recurse_if_typed(item, _session), do: item

  # ponytail: titlecase_once moved to Sexy.Utils (shared with generate_types)

  defp match_object(json) do
    type =
      json
      |> Map.get("@type")
      |> Sexy.Utils.titlecase_once()

    module = String.to_existing_atom("Elixir.Sexy.TDL.Object." <> type)
    empty = struct(module)

    Enum.reduce(Map.to_list(empty), empty, fn {k, _}, acc ->
      case Map.fetch(json, Atom.to_string(k)) do
        {:ok, v} -> %{acc | k => v}
        :error -> acc
      end
    end)
  end
end
