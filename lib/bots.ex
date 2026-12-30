defmodule Sexy.Bots do
  @moduledoc """
  The place in your supervision tree for the bots that `Sexy.Bot.open/1` starts while the app
  runs.

      children = [
        MyApp.Repo,
        Sexy.Bots
      ]

  Put it after whatever the handlers need, the database for example: at a stop the bots go
  first then, all at once, and their handlers can finish.

  Bots known beforehand may stand in the same list, `{Sexy.Bot, name: :admin, ...}`. Then each
  needs a `:name`.

  A crash inside a bot is repaired inside. One that keeps failing stops alone and isn't
  started again: the log has an error that names it, and `Sexy.Bot.whereis/1` is there to
  monitor, if your app is to hear of it.

  If Sexy's own registry of the names fails, the bots are started anew, and what they were
  handling at that moment is handled again.
  """
  use Supervisor

  @doc "Your supervisor calls this: put `Sexy.Bots` into its children."
  def start_link(_opts) do
    if Process.whereis(Sexy.Bot) do
      raise ArgumentError,
            "Sexy.Bots | a bot without a name is running. Next to others it needs one: " <>
              "{Sexy.Bot, name: :main, token: ..., session: ...}"
    end

    Supervisor.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  @doc false
  # Start a bot here. With it comes the registry of the names as it was before: the watcher
  # tells by it whether the bot has been forgotten since.
  def start(spec) do
    registry = Sexy.Bot.Config.registry()

    case DynamicSupervisor.start_child(Sexy.Bots.Opened, spec) do
      {:ok, pid} ->
        {:ok, pid, registry}

      {:error, {:already_started, _pid}} = error ->
        error

      # If the registry has failed in the middle of it, the bot couldn't take its name, or
      # has lost it at once: once more.
      error ->
        if Sexy.Bot.Config.registry() == registry, do: error, else: start(spec)
    end
  end

  @impl true
  def init(:ok) do
    children = [
      {DynamicSupervisor, name: Sexy.Bots.Opened, strategy: :one_for_one},
      # After the bots: at a stop it goes first, and takes none of them for one that failed.
      Sexy.Bots.Watcher
    ]

    Supervisor.init(children, strategy: :rest_for_one)
  end
end
