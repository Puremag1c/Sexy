defmodule Userbot.MixProject do
  use Mix.Project

  def project do
    [
      app: :userbot,
      version: "1.0.0",
      elixir: "~> 1.17",
      start_permanent: Mix.env() == :prod,
      deps: [{:sexy, "~> 1.0"}]
    ]
  end

  def application do
    [mod: {Userbot.Application, []}, extra_applications: [:logger]]
  end
end
