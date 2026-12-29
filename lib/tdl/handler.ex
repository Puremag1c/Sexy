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
  (e.g. `%Sexy.TDL.Object.UpdateNewMessage{}`). System and proxy events
  (`{:system_event, type, details}`, `{:proxy_event, text}`) come from
  `Sexy.TDL.Backend` as they are.

  One event is not forwarded: that TDLib waits for its parameters, if it is Sexy that sends
  them (see `Sexy.TDL.open/3`).
  """
  # Stopped after the Backend, so its queue has an end by then, and the order to stop stands
  # behind it. However long that takes: what TDLib has said it doesn't say again.
  use GenServer, shutdown: :infinity

  alias Sexy.TDL.Registry

  require Logger

  @wait %{"@type" => "authorizationStateWaitTdlibParameters"}

  # again: TDLib has run before in this session
  # receiver: {pid, monitor} of the process that gets the events
  # lost: the session is gone, and the log says so already
  defstruct [:session, :again, :receiver, lost: false]

  # The queue off the heap: see Sexy.TDL.Backend.
  def start_link(session_name) do
    GenServer.start_link(__MODULE__, session_name, spawn_opt: [message_queue_data: :off_heap])
  end

  def init(session) do
    # The order to stop is to wait in the queue like a message.
    Process.flag(:trap_exit, true)

    # The registry entry can be gone (session closed mid-restart) — stop
    # cleanly instead of crash-looping the whole Riser.
    if Registry.update(session, handler_pid: self()) do
      again = Registry.get(session, :tdlib_pid) != nil
      {:ok, watch_receiver(%__MODULE__{session: session, again: again})}
    else
      {:stop, :session_unregistered}
    end
  end

  # Messages from Backend
  def handle_info({:backend, text}, state),
    do: {:noreply, text |> events(state.session) |> Enum.reduce(state, &hand_on/2)}

  def handle_info({:event, event}, state), do: {:noreply, hand_on(event, state)}

  # Sexy.TDL.attach/2 has named another one.
  def handle_info(:new_receiver, state), do: {:noreply, watch_receiver(state)}

  def handle_info({:DOWN, ref, _, pid, reason}, %{receiver: {pid, ref}} = state) do
    if Registry.get(state.session, :app_pid) == pid do
      Logger.log(
        if(expected?(reason, state), do: :info, else: :warning),
        "#{state.session}: nobody receives TDLib's events, #{inspect(pid)} is dead. They are " <>
          "dropped until another process takes over with Sexy.TDL.attach/2"
      )
    end

    {:noreply, state}
  end

  def handle_info(msg, state) do
    Logger.debug("Sexy.TDL.Handler ignored message: #{inspect(msg)}")
    {:noreply, state}
  end

  # The next Handler begins with the news that the session was started again, and that might
  # overtake the last event from here. Once the receiver is asked whether it lives, it has
  # that: is_process_alive/1.
  def terminate(_reason, %{receiver: {pid, _ref}}), do: Process.alive?(pid)
  def terminate(_reason, _state), do: :ok

  # Crash reports print the last message, and this one holds what people write.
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
      %{handler_pid: me, app_pid: pid} when me == self() ->
        send(pid, event)
        state

      _ ->
        unless state.lost,
          do: Logger.warning("#{session}: TDLib's last events are lost, the session is gone")

        %{state | lost: true}
    end
  end

  # Stopped by its supervisor: the app stops, or the session.
  defp expected?(:shutdown, _state), do: true
  defp expected?({:shutdown, _}, _state), do: true
  # Dead before this process saw it. After a restart that is no news, and one among the
  # session's children is about to be started again.
  defp expected?(:noproc, state), do: state.again
  defp expected?(_reason, _state), do: false

  # Not with a question before each event: a receiver that is busy takes its time with the
  # answer.
  defp watch_receiver(state) do
    with {_former, ref} <- state.receiver, do: Process.demonitor(ref, [:flush])
    pid = Registry.get(state.session, :app_pid)
    %{state | receiver: {pid, Process.monitor(pid)}}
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

  defp event(json, session) do
    [{:recv, recursive_match(json, "Elixir.Sexy.TDL.Object.")}]
  rescue
    _ ->
      Logger.warning("#{session}: no matching object for type #{inspect(json["@type"])}")
      []
  end

  defp recursive_match(json, prefix) when is_map(json) do
    struct = match_object(json, prefix)

    struct
    |> Map.from_struct()
    |> Enum.reduce(struct, fn
      {key, value}, acc when is_map(value) and not is_struct(value) ->
        %{acc | key => recurse_if_typed(value, prefix)}

      {key, value}, acc when is_list(value) ->
        %{acc | key => Enum.map(value, &recurse_if_typed(&1, prefix))}

      _, acc ->
        acc
    end)
  end

  defp recurse_if_typed(item, prefix) when is_map(item) do
    if Map.has_key?(item, "@type"),
      do: recursive_match(item, prefix),
      else: item
  end

  # vector<vector<T>> fields (e.g. inline keyboard rows) nest lists in lists
  defp recurse_if_typed(item, prefix) when is_list(item),
    do: Enum.map(item, &recurse_if_typed(&1, prefix))

  defp recurse_if_typed(item, _prefix), do: item

  # ponytail: titlecase_once moved to Sexy.Utils (shared with generate_types)

  defp match_object(json, prefix) do
    type =
      json
      |> Map.get("@type")
      |> Sexy.Utils.titlecase_once()

    module = String.to_existing_atom(prefix <> type)
    empty = struct(module)

    Enum.reduce(Map.to_list(empty), empty, fn {k, _}, acc ->
      case Map.fetch(json, Atom.to_string(k)) do
        {:ok, v} -> %{acc | k => v}
        :error -> acc
      end
    end)
  end
end
