defmodule StarsShop.Application do
  @moduledoc false
  use Application

  @impl true
  def start(_type, _args) do
    children =
      [
        StarsShop.Repo,
        # Makes the tables before the bot needs them
        {Ecto.Migrator, repos: [StarsShop.Repo]}
      ] ++ bot(Application.fetch_env!(:stars_shop, :start_bot))

    Supervisor.start_link(children, strategy: :one_for_one, name: StarsShop.Supervisor)
  end

  # The last child: at a stop it goes first, and its handlers still have the database.
  defp bot(true) do
    [{Sexy.Bot, token: Application.fetch_env!(:stars_shop, :token), session: StarsShop.Bot}]
  end

  defp bot(false), do: []
end
