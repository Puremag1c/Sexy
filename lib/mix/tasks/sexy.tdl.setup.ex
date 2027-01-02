defmodule Mix.Tasks.Sexy.Tdl.Setup do
  @moduledoc """
  Interactive setup for Sexy.TDL (TDLib integration).

  It says whether TDLib is there, and asks for the folder of the sessions. Then it writes two
  lines into the config, unless they are there: the one that asks Sexy for TDLib, if your app
  names no program of its own ([Get TDLib](tdl-quickstart.md#get-tdlib)), and the folder. The
  example that is printed at the end keeps each session in a folder of its own under it.

  `Sexy.TDL.Object`/`Sexy.TDL.Method` types are bundled with the library —
  no generation step is needed. To regenerate them for a newer TDLib, run
  `mix sexy.tdl.generate_types` inside the sexy repository (or a fork).

  Usage:

      mix sexy.tdl.setup
  """
  use Mix.Task

  @impl true
  def run(_args) do
    Mix.shell().info("── Sexy.TDL Setup ──\n")

    case Sexy.TDL.Binary.ensure_installed() do
      :ok -> Mix.shell().info("TDLib is there: #{Sexy.TDL.Binary.resolve!()}\n")
      {:error, message} -> Mix.shell().info("TDLib isn't there yet: #{message}\n")
    end

    write_config(prompt_data_root())

    Mix.shell().info("""
    \n── Done! ──

    TDLib types (Sexy.TDL.Object/Method) are already bundled with the library.

    Add to your supervision tree:

        children = [
          Sexy.TDL,
          # ...
        ]

    Then open a session. Its login lives in its folder, so keep that. The paths are those of
    this computer: a server needs its own in config/runtime.exs, and a container a
    :tdlib_data_root on a volume.

        session = "my_account"
        root = Application.fetch_env!(:sexy, :tdlib_data_root)

        config = %{Sexy.TDL.default_config() |
          api_id: "YOUR_ID",
          api_hash: "YOUR_HASH",
          database_directory: Path.join([root, session, "db"])
        }

        Sexy.TDL.open(session, config, app_pid: self())
    """)
  end

  # Mix.shell().prompt returns :eof when there is no interactive stdin (CI,
  # piped input) — fail with a clear message instead of a FunctionClauseError.
  defp prompt(message) do
    case Mix.shell().prompt(message) do
      input when is_binary(input) -> String.trim(input)
      _eof -> Mix.raise("sexy.tdl.setup requires an interactive terminal")
    end
  end

  defp prompt_data_root do
    # Not /tmp: systems clean it up, and the accounts' logins live here.
    default = :filename.basedir(:user_data, "sexy") |> to_string() |> Path.join("tdlib")
    input = prompt("Data root directory for sessions [#{default}]:")
    # TDLib takes "~" for a name, and begins a relative path where the app was started.
    if input == "", do: default, else: Path.expand(input)
  end

  defp write_config(data_root) do
    config_path = "config/config.exs"
    content = if File.exists?(config_path), do: File.read!(config_path)
    stays? = content != nil and String.contains?(content, "tdlib_data_root:")

    line = """

    # Sexy takes the TDLib of the system, or builds one
    config :sexy, tdlib: true
    """

    folder = """

    # The folder of the sessions of Sexy.TDL
    config :sexy, tdlib_data_root: #{inspect(data_root)}
    """

    snippet =
      if(asks_for_tdlib?(), do: "", else: line) <> if(stays?, do: "", else: folder)

    if stays? do
      Mix.shell().info("""

      #{config_path} has a :tdlib_data_root already, and it stays: the example below takes
      the folder from there. If it isn't the one you have just named, change it to this:

          config :sexy, tdlib_data_root: #{inspect(data_root)}
      """)
    end

    cond do
      content == nil ->
        Mix.shell().info("\nNo #{config_path} found. Make one with this in it:\n")
        Mix.shell().info("import Config" <> "\n" <> snippet)

      snippet != "" ->
        File.write!(config_path, content <> snippet)
        Mix.shell().info("\nAppended this to #{config_path}:\n#{snippet}")

      true ->
        :ok
    end
  end

  # Or it names a program of its own. With a wrong path too: that one is to be repaired.
  defp asks_for_tdlib? do
    !!(Application.get_env(:sexy, :tdlib) || Application.get_env(:sexy, :tdlib_binary) ||
         System.get_env("SEXY_TDLIB_PATH"))
  end
end
