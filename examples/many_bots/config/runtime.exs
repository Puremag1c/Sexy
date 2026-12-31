import Config

if config_env() != :test do
  config :many_bots, token: System.fetch_env!("BOT_TOKEN")
  config :many_bots, ManyBots.Repo, database: System.get_env("DATABASE_PATH", "many_bots.db")
end
