import Config

if config_env() != :test do
  config :stars_shop, token: System.fetch_env!("BOT_TOKEN")
  config :stars_shop, StarsShop.Repo, database: System.get_env("DATABASE_PATH", "stars_shop.db")
end
