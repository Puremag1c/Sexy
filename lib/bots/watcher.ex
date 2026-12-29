defmodule Sexy.Bots.Watcher do
  @moduledoc false
  # Says in the log that a bot from Sexy.Bot.open/1 has stopped by itself. Such a bot isn't
  # started again, and nothing else tells: Elixir leaves the reports of supervisors out of
  # the log, and a process that is killed leaves no line of its own.
  #
  # One bot is started anew: that which the registry of the names has forgotten. It hasn't
  # failed, Sexy has. Such a bot ends by itself (Sexy.Bot.Config), or couldn't start at all,
  # and neither way says why. It is known by the registry, which is another one than at the
  # start of the bot (Sexy.Bot.Config.registry/0). For this the options of each bot are kept
  # here, the token concealed as everywhere.
  #
  # The last child of Sexy.Bots. At a stop it goes before the bots, so it takes none of them
  # for one that has failed.
  use GenServer

  alias Sexy.Bot.Config

  require Logger

  @opened Sexy.Bots.Opened

  def start_link(_opts), do: GenServer.start_link(__MODULE__, :ok, name: __MODULE__)

  @doc """
  For Sexy.Bot.open/1, once the bot runs. `spec` is what it was started with, `registry`
  what Sexy.Bots.start/1 has given.
  """
  def watch(name, pid, spec, registry),
    do: GenServer.cast(__MODULE__, {:watch, name, pid, spec, registry})

  @impl true
  def init(:ok), do: {:ok, %{}, {:continue, :look}}

  # After a crash of this process there are bots that run already. With what they were
  # opened is lost, DynamicSupervisor doesn't keep it for a child that isn't restarted.
  @impl true
  def handle_continue(:look, watched) do
    opened = for {_, pid, _, _} <- DynamicSupervisor.which_children(@opened), is_pid(pid), do: pid

    watched =
      for name <- names(opened), pid = Config.whereis(name), pid in opened, reduce: watched do
        watched -> watch(watched, name, pid, nil, nil)
      end

    {:noreply, watched}
  end

  @impl true
  def handle_cast({:watch, name, pid, spec, registry}, watched),
    do: {:noreply, watch(watched, name, pid, spec, registry)}

  @impl true
  def handle_info({:DOWN, _ref, :process, pid, reason}, watched) do
    {bot, watched} = Map.pop(watched, pid)

    watched =
      cond do
        # Sexy.Bot.close/1 says that it is the one who stops the bot.
        reason == {:shutdown, :closed} -> watched
        forgotten?(bot) -> open_again(watched, bot)
        true -> gone(watched, bot, reason)
      end

    {:noreply, watched}
  end

  def handle_info(_other, watched), do: {:noreply, watched}

  # The registry of the names isn't the one any more that knew the bot.
  defp forgotten?(bot), do: bot.spec != nil and Config.registry() != bot.registry

  defp open_again(watched, bot) do
    case Sexy.Bots.start(bot.spec) do
      {:ok, pid, registry} -> watch(watched, bot.name, pid, bot.spec, registry)
      # The app has been quicker, and open/1 brings that one here.
      {:error, {:already_started, _pid}} -> watched
      {:error, why} -> gone(watched, bot, why)
    end
  end

  defp gone(watched, bot, reason) do
    Logger.error(
      "Sexy.Bots | the bot #{inspect(bot.name)} has stopped by itself and isn't started again " <>
        "(#{inspect(reason, limit: 5, printable_limit: 100)}). Its processes kept failing, " <>
        "or something else than Sexy.Bot.close/1 has stopped it. Sexy.Bot.open/1 starts it anew"
    )

    watched
  end

  # Once: after a crash open/1 and the look above may both bring the same bot. What open/1
  # knows of it is the better.
  defp watch(watched, name, pid, spec, registry) when is_map_key(watched, pid) do
    Map.update!(watched, pid, fn bot ->
      %{bot | name: name, spec: spec || bot.spec, registry: registry || bot.registry}
    end)
  end

  defp watch(watched, name, pid, spec, registry) do
    Process.monitor(pid)
    Map.put(watched, pid, %{name: name, spec: spec, registry: registry})
  end

  # The registry of the names isn't asked at the start of the app, when no bot is open yet.
  defp names([]), do: []
  defp names(_opened), do: Config.names()
end
