defmodule ManyBots.Application do
  @moduledoc false
  use Application

  @impl true
  def start(_type, _args) do
    children =
      [
        ManyBots.Repo,
        # Makes the tables before the bots need them
        {Ecto.Migrator, repos: [ManyBots.Repo]}
      ] ++ bots(Application.fetch_env!(:many_bots, :start_bots))

    Supervisor.start_link(children, strategy: :one_for_one, name: ManyBots.Supervisor)
  end

  defp bots(true) do
    token = Application.fetch_env!(:many_bots, :token)

    [
      # Known beforehand
      {Sexy.Bot, name: :admin, token: token, session: ManyBots.Admin},
      # The place for those that are opened while the app runs
      Sexy.Bots,
      # Sexy doesn't remember them, so each start opens them
      {Task, &ManyBots.Customers.open_all/0}
    ]
  end

  defp bots(false), do: []
end
