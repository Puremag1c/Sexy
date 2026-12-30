defmodule Sexy.TDL.Watcher do
  @moduledoc false
  # Says in the log that a session has given up. It isn't started again, and nothing else tells:
  # Elixir leaves the reports of supervisors out of the log. Sexy.Bots.Watcher does so for bots.
  #
  # The last child of Sexy.TDL. At a stop it goes before the sessions, so it takes none of them
  # for one that has failed.
  use GenServer

  alias Sexy.TDL.Registry

  require Logger

  def start_link(_opts), do: GenServer.start_link(__MODULE__, :ok, name: __MODULE__)

  @doc "For `Sexy.TDL.open/3`, once the session runs."
  def watch(session_name, pid), do: GenServer.cast(__MODULE__, {:watch, session_name, pid})

  # After a crash of this process there are sessions that run already.
  @impl true
  def init(:ok) do
    names =
      for {name, %{supervisor_pid: pid}} <- Registry.list(), reduce: %{} do
        names -> watch(names, name, pid)
      end

    {:ok, names}
  end

  @impl true
  def handle_cast({:watch, name, pid}, names), do: {:noreply, watch(names, name, pid)}

  @impl true
  def handle_info({:DOWN, _ref, :process, pid, reason}, names) do
    {name, names} = Map.pop(names, pid)

    # Sexy.TDL.close/1 says that it is the one who stops the session.
    if reason != {:shutdown, :closed} do
      Logger.error(
        "#{name}: the session has stopped by itself and isn't started again " <>
          "(#{inspect(reason, limit: 5, printable_limit: 100)}). TDLib or another of its processes " <>
          "kept failing, or something else than Sexy.TDL.close/1 has stopped it. " <>
          "Sexy.TDL.open/3 starts it anew"
      )
    end

    {:noreply, names}
  end

  def handle_info(_other, names), do: {:noreply, names}

  # Once: after a crash open/3 and the look in init/1 may both bring the same session.
  defp watch(names, _name, pid) when is_map_key(names, pid), do: names

  defp watch(names, name, pid) do
    Process.monitor(pid)
    Map.put(names, pid, name)
  end
end
