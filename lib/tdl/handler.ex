defmodule Sexy.TDL.Handler do
  @moduledoc """
  GenServer that deserializes TDLib JSON into Elixir structs and forwards them to the app.

  Receives raw JSON strings from `Sexy.TDL.Backend`, decodes them, and recursively
  converts nested `@type` objects into the corresponding `Sexy.TDL.Object.*` structs.

  Started automatically by `Sexy.TDL.Riser` — not called directly.

  ## Event types

  The handler forwards deserialized objects to `app_pid` as `{:recv, struct}`
  (e.g. `%Sexy.TDL.Object.UpdateNewMessage{}`). System and proxy events
  (`{:system_event, type, details}`, `{:proxy_event, text}`) are sent to
  `app_pid` directly by `Sexy.TDL.Backend`.

  One event is not forwarded: that TDLib waits for its parameters, if it is Sexy that sends
  them (see `Sexy.TDL.open/3`).
  """
  use GenServer

  alias Sexy.TDL.Registry

  require Logger

  @wait %{"@type" => "authorizationStateWaitTdlibParameters"}

  # The queue off the heap: see Sexy.TDL.Backend.
  def start_link(session_name) do
    GenServer.start_link(__MODULE__, session_name, spawn_opt: [message_queue_data: :off_heap])
  end

  def init(session) do
    # The registry entry can be gone (session closed mid-restart) — stop
    # cleanly instead of crash-looping the whole Riser.
    case Registry.update(session, handler_pid: self()) do
      true -> {:ok, session}
      false -> {:stop, :session_unregistered}
    end
  end

  # Backend asks before it stops. Messages are taken in their order: all that it has sent is
  # with the app by now.
  def handle_call(:handed_on, _from, session), do: {:reply, :ok, session}

  # Messages from Backend
  def handle_info({:backend, text}, session) do
    case Jason.decode(text) do
      {:ok, json} ->
        keys = Map.keys(json)

        cond do
          "@cli" in keys -> handle_cli(json, session)
          "@type" in keys -> handle_object(json, session)
          true -> Logger.warning("#{session}: unknown JSON structure received")
        end

      {:error, _} ->
        # Cut or broken, it may still be somebody's message.
        Logger.warning("#{session}: invalid JSON from backend, #{byte_size(text)} bytes")
        Logger.debug(fn -> "#{session}: invalid JSON from backend: #{inspect(text)}" end)
    end

    {:noreply, session}
  end

  def terminate(_reason, _session) do
    Logger.warning("TDL Handler closing")
  end

  # Private

  defp handle_cli(json, session) do
    event = json |> Map.get("@cli") |> Map.get("event")
    Logger.debug("#{session}: CLI event #{event}")
  end

  # The answer to Backend's own request.
  defp handle_object(%{"@extra" => "sexy_log"} = json, session) do
    if json["@type"] == "error" do
      Logger.warning(
        "#{session}: TDLib's log still shares the pipe with its answers: #{json["message"]}"
      )
    end
  end

  # The answer to the parameters that Sexy has sent. After a refusal TDLib goes on waiting,
  # but doesn't ask again: now the app is asked in its place.
  defp handle_object(%{"@extra" => "sexy_login"} = json, session) do
    if json["@type"] == "error" do
      Logger.error("#{session}: TDLib refused the parameters: #{json["message"]}")
      forward(%{"@type" => "updateAuthorizationState", "authorization_state" => @wait}, session)
    end
  end

  # Sexy has the parameters and sends them by itself, so this is no question for the app.
  defp handle_object(%{"authorization_state" => @wait} = json, session) do
    unless Registry.get(session, :login) == :auto, do: forward(json, session)
  end

  defp handle_object(json, session), do: forward(json, session)

  defp forward(json, session) do
    type = Map.get(json, "@type")

    try do
      struct = recursive_match(json, "Elixir.Sexy.TDL.Object.")
      Registry.send_to_app(session, {:recv, struct})
    rescue
      _ -> Logger.warning("#{session}: no matching object for type #{inspect(type)}")
    end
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
