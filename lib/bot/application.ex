defmodule Sexy.Bot.Application do
  @moduledoc false
  # What bots have in common: the registry of their names (Sexy.Bot.Config). Everything else
  # is started by the app that uses it, in its own supervision tree.
  use Application

  @impl true
  def start(_type, _args) do
    Supervisor.start_link(
      [{Registry, keys: :unique, name: Sexy.Bot.Registry}],
      strategy: :one_for_one,
      name: Sexy.Supervisor
    )
  end
end
