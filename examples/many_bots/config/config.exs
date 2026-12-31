import Config

config :many_bots,
  ecto_repos: [ManyBots.Repo],
  # `mix test` starts the app too, and its tests start bots of their own.
  start_bots: config_env() != :test

# SQLite lets one write at a time anyway.
config :many_bots, ManyBots.Repo, pool_size: 1

if config_env() == :test do
  config :many_bots, ManyBots.Repo, database: ":memory:"
  config :logger, level: :error
end
