defmodule TelegramClient.MixProject do
  use Mix.Project

  def project do
    [
      app: :telegram_client,
      version: "1.0.0",
      elixir: "~> 1.17",
      start_permanent: Mix.env() == :prod,
      deps: [{:sexy, "~> 1.1"}]
    ]
  end

  def application do
    [mod: {TelegramClient.Application, []}, extra_applications: [:logger]]
  end
end
