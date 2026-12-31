defmodule ManyBots.MixProject do
  use Mix.Project

  def project do
    [
      app: :many_bots,
      version: "1.0.0",
      elixir: "~> 1.17",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  def application do
    [mod: {ManyBots.Application, []}, extra_applications: [:logger]]
  end

  defp deps do
    [
      {:sexy, "~> 1.0"},
      {:ecto_sqlite3, "~> 0.27"},
      {:bypass, "~> 2.1", only: :test}
    ]
  end
end
