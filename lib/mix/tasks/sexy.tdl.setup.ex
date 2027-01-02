defmodule Mix.Tasks.Sexy.Tdl.Setup do
  @moduledoc """
  Interactive setup for Sexy.TDL (TDLib integration).

  Guides through configuration:
  1. Path to the program `tdlib_json_cli`. How to get it:
     [Get TDLib](tdl-quickstart.md#get-tdlib). Without an answer `SEXY_TDLIB_PATH` has to name it
  2. Data root directory for session storage. The example that is printed at the end
     keeps each session in a folder of its own under it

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

    binary = prompt_binary()
    data_root = prompt_data_root()

    write_config(binary, data_root)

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

  defp prompt_binary do
    input = prompt("Path to tdlib_json_cli [none, SEXY_TDLIB_PATH will name it]:")

    if input == "" do
      nil
    else
      path = Path.expand(input)

      unless File.exists?(path) do
        Mix.shell().info("Warning: #{path} not found. Make sure it exists at runtime.")
      end

      path
    end
  end

  defp prompt_data_root do
    # Not /tmp: systems clean it up, and the accounts' logins live here.
    default = :filename.basedir(:user_data, "sexy") |> to_string() |> Path.join("tdlib")
    input = prompt("Data root directory for sessions [#{default}]:")
    # TDLib takes "~" for a name, and begins a relative path where the app was started.
    if input == "", do: default, else: Path.expand(input)
  end

  defp write_config(binary, data_root) do
    config_path = "config/config.exs"

    binary_line = if binary, do: "\n  tdlib_binary: #{inspect(binary)},", else: ""

    snippet = """

    # Sexy.TDL configuration (without :tdlib_binary SEXY_TDLIB_PATH names the program)
    config :sexy,#{binary_line}
      tdlib_data_root: #{inspect(data_root)}
    """

    if File.exists?(config_path) do
      content = File.read!(config_path)

      if String.contains?(content, "tdlib_data_root:") do
        Mix.shell().info("""

        #{config_path} has a :tdlib_data_root already, and it stays: the example below takes
        the folder from there. If it isn't the one you have just named, change it to this:

            config :sexy, tdlib_data_root: #{inspect(data_root)}
        """)

        name_program(binary)
      else
        File.write!(config_path, content <> snippet)
        Mix.shell().info("\nAppended TDL config to #{config_path}")
      end
    else
      Mix.shell().info("\nNo #{config_path} found. Make one with this in it:\n")
      Mix.shell().info("import Config" <> "\n" <> snippet)
    end
  end

  defp name_program(nil), do: :ok

  defp name_program(binary) do
    Mix.shell().info("""
    Nothing was written there, so name the program too, in a line of its own:

        config :sexy, tdlib_binary: #{inspect(binary)}
    """)
  end
end
