defmodule Sexy.Bots.Watcher do
  @moduledoc false
  # Says in the log that a bot from Sexy.Bot.open/1 has stopped by itself. Such a bot isn't
  # started again, and nothing else tells: Elixir leaves the reports of supervisors out of
  # the log, and a process that is killed leaves no line of its own.
  #
  # The last child of Sexy.Bots. At a stop it goes before the bots, so it takes none of them
  # for one that has failed.
  use GenServer

  alias Sexy.Bot.Config

  require Logger

  @opened Sexy.Bots.Opened

  def start_link(_opts), do: GenServer.start_link(__MODULE__, :ok, name: __MODULE__)

  @doc "For Sexy.Bot.open/1, once the bot runs."
  def watch(name, pid), do: GenServer.cast(__MODULE__, {:watch, name, pid})

  @impl true
  def init(:ok), do: {:ok, %{}, {:continue, :look}}

  # After a crash of this process there are bots that run already.
  @impl true
  def handle_continue(:look, watched) do
    opened = for {_, pid, _, _} <- DynamicSupervisor.which_children(@opened), is_pid(pid), do: pid

    watched =
      for name <- names(opened), pid = Config.whereis(name), pid in opened, reduce: watched do
        watched -> watch(watched, name, pid)
      end

    {:noreply, watched}
  end

  @impl true
  def handle_cast({:watch, name, pid}, watched), do: {:noreply, watch(watched, name, pid)}

  @impl true
  def handle_info({:DOWN, _ref, :process, pid, reason}, watched) do
    {name, watched} = Map.pop(watched, pid)

    # Sexy.Bot.close/1 says that it is the one who stops the bot.
    if reason != {:shutdown, :closed} do
      Logger.error(
        "Sexy.Bots | the bot #{inspect(name)} has stopped by itself and isn't started again " <>
          "(#{inspect(reason, limit: 5, printable_limit: 100)}). Its processes kept failing, " <>
          "or something else than Sexy.Bot.close/1 has stopped it. Sexy.Bot.open/1 starts it anew"
      )
    end

    {:noreply, watched}
  end

  def handle_info(_other, watched), do: {:noreply, watched}

  # Once: after a crash open/1 and the look above may both bring the same bot.
  defp watch(watched, _name, pid) when is_map_key(watched, pid), do: watched

  defp watch(watched, name, pid) do
    Process.monitor(pid)
    Map.put(watched, pid, name)
  end

  # The registry of the names isn't asked at the start of the app, when no bot is open yet.
  defp names([]), do: []
  defp names(_opened), do: Config.names()
end
