import Config

config :stars_shop,
  ecto_repos: [StarsShop.Repo],
  # `mix test` starts the app too, and its tests start a bot of their own.
  start_bot: config_env() != :test

# SQLite lets one write at a time anyway.
config :stars_shop, StarsShop.Repo, pool_size: 1

if config_env() == :test do
  config :stars_shop, StarsShop.Repo, database: ":memory:"
  config :logger, level: :warning
end
