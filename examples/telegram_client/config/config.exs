import Config

# `mix test` starts the app too, and its test starts an account of its own.
config :telegram_client, start_account: config_env() != :test

if config_env() == :test do
  # A stand-in for TDLib, so the test needs no account and no network.
  config :sexy, tdlib_binary: Path.expand("../test/fake_tdlib.sh", __DIR__)
  config :logger, level: :error
end
