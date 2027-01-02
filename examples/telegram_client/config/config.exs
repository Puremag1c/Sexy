import Config

# Sexy takes the TDLib of this system, or builds one while it is compiled.
config :sexy, tdlib: true

# `mix test` starts the app too, and its test starts an account of its own.
config :telegram_client, start_account: config_env() != :test

if config_env() == :test do
  # A stand-in for TDLib, so the test needs no account and no network. It counts more than the
  # line above.
  config :sexy, tdlib_binary: Path.expand("../test/fake_tdlib.sh", __DIR__)
  config :logger, level: :error
end
