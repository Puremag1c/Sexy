defmodule Sexy.MixProject do
  use Mix.Project

  @version "1.1.0"
  @source_url "https://github.com/Puremag1c/Sexy"

  def project do
    [
      app: :sexy,
      version: @version,
      elixir: "~> 1.17",
      start_permanent: Mix.env() == :prod,
      compilers: compilers(),
      deps: deps(),
      dialyzer: [
        plt_add_apps: [:mix, :ex_unit, :inets],
        plt_file: {:no_warn, "priv/plts/dialyzer.plt"}
      ],
      name: "Sexy",
      description: description(),
      package: package(),
      docs: docs(),
      source_url: @source_url
    ]
  end

  def application do
    [
      mod: {Sexy.Bot.Application, []},
      # inets + ssl: the HTTP client (OTP :httpc). Listed so releases bundle them.
      extra_applications: [:logger, :inets, :ssl]
    ]
  end

  # The program for TDLib. Before :app, which marks Sexy as compiled: a build of TDLib that has
  # failed goes on with the next `mix compile` then.
  defp compilers, do: List.insert_at(Mix.compilers(), -2, :tdlib_json_cli)

  defp description do
    "Telegram framework for Elixir: bots on the Bot API and Telegram clients on TDLib, in one dependency."
  end

  defp package do
    [
      licenses: ["MIT"],
      links: %{"GitHub" => @source_url},
      # No priv: see Mix.Tasks.Compile.TdlibJsonCli.
      files: ~w(lib c_src guides mix.exs README.md CHANGELOG.md UPGRADING.md LICENSE
                usage-rules.md examples/*/{README.md,mix.exs,config,lib,priv,test}
                examples/stars_shop/.formatter.exs examples/many_bots/.formatter.exs
                examples/telegram_client/.formatter.exs)
    ]
  end

  defp docs do
    [
      main: "readme",
      extras: [
        "README.md": [title: "Sexy — Telegram framework for Elixir"],
        "CHANGELOG.md": [title: "Changelog"],
        "UPGRADING.md": [title: "Upgrading"],
        "guides/bot-quickstart.md": [title: "Bot Quick Start"],
        "guides/bot-reference.md": [title: "Bot Reference"],
        "guides/tdl-quickstart.md": [title: "TDLib Quick Start"],
        "guides/tdl-reference.md": [title: "TDLib Reference"],
        "guides/comparison.md": [title: "Sexy vs ExGram vs Telegex"],
        "usage-rules.md": [title: "Rules for coding agents"],
        # Each is called README.md, so link to these pages by their whole address.
        "examples/stars_shop/README.md": [
          filename: "example-stars-shop",
          title: "Example: a shop on Telegram Stars"
        ],
        "examples/many_bots/README.md": [
          filename: "example-many-bots",
          title: "Example: many bots in one app"
        ],
        "examples/telegram_client/README.md": [
          filename: "example-telegram-client",
          title: "Example: a Telegram client"
        ]
      ],
      # The pages of 1.0.1 and 1.0.2 link to the old address.
      redirects: %{"example-userbot" => "example-telegram-client"},
      filter_modules: fn module, _meta ->
        name = inspect(module)

        not String.starts_with?(name, "Sexy.TDL.Object.") and
          not String.starts_with?(name, "Sexy.TDL.Method.")
      end,
      groups_for_modules: [
        "Bot API": [
          Sexy.Bot,
          Sexy.Bots,
          Sexy.Bot.Api,
          Sexy.Bot.Sender,
          Sexy.Bot.Session,
          Sexy.Bot.Notification,
          Sexy.Bot.Poller,
          Sexy.Bot.Webhook,
          Sexy.Bot.Dispatcher
        ],
        TDLib: [
          Sexy.TDL,
          Sexy.TDL.Backend,
          Sexy.TDL.Handler,
          Sexy.TDL.Registry,
          Sexy.TDL.Riser,
          Sexy.TDL.Binary,
          Sexy.TDL.Object,
          Sexy.TDL.Method
        ],
        Utilities: [
          Sexy.Utils,
          Sexy.Utils.Bot,
          Sexy.Utils.Object
        ]
      ],
      # The pictures of the README, under the same path as on GitHub.
      assets: %{"images" => "images"},
      source_ref: "v#{@version}"
    ]
  end

  defp deps do
    [
      {:jason, "~> 1.2"},
      # Trust store for every HTTPS call (Sexy.HTTP.ssl_opts/0). >= 1.0.22 drops
      # emSign ECC Root CA - G3, whose intermediates had compromised keys
      # (GHSA-6q48-6c7w-9gw2).
      {:castore, "~> 1.0 and >= 1.0.22"},
      # Only for the webhook, Sexy.Bot.Webhook.
      {:plug, "~> 1.14", optional: true},
      {:ex_doc, "~> 0.34", only: :dev, runtime: false},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false},
      {:mox, "~> 1.0", only: :test},
      {:bypass, "~> 2.1", only: :test}
    ]
  end
end
