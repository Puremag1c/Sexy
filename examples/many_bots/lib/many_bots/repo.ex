defmodule ManyBots.Repo do
  use Ecto.Repo, otp_app: :many_bots, adapter: Ecto.Adapters.SQLite3
end
