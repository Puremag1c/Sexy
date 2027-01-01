import Config

if config_env() != :test do
  config :telegram_client, :account,
    # Both from https://my.telegram.org
    api_id: System.fetch_env!("API_ID"),
    api_hash: System.fetch_env!("API_HASH"),
    words: "WORDS" |> System.fetch_env!() |> String.split(",", trim: true),
    # The login lives here, so it has to be a folder that stays.
    folder: System.get_env("ACCOUNT_PATH", "account")
end
