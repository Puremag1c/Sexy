defmodule Sexy.TDL.Binary do
  @moduledoc """
  Finds the program `tdlib_json_cli`, which runs TDLib for `Sexy.TDL`.

  Sexy makes it while it is compiled, with the TDLib of the machine. With
  `config :sexy, build_tdlib: true` it builds TDLib too, from Telegram's source. See
  [Get TDLib](tdl-quickstart.md#get-tdlib).

  The first of these counts:

  1. `config :sexy, :tdlib_binary`, the path of a program of your own
  2. The environment variable `SEXY_TDLIB_PATH`, the same for where a config is no good place
  3. The program that Sexy has made. It is in Sexy's `priv`, so a release has it too

  If there is none, or if your path leads to no program, `Sexy.TDL` doesn't start.
  """

  # Telegram's tag v1.8.72. lib/tdl/object.ex and lib/tdl/method.ex are made from it.
  @manifest %{
    "tdlib_version" => "1.8.72",
    "tdlib_commit" => "54c71aa51458b0e4ab6cab2fda1fb61a35ccf607"
  }

  # Where Sexy looks for a TDLib while it is compiled.
  @places ~w(/opt/homebrew /usr/local /usr /home/linuxbrew/.linuxbrew)

  @doc "Path to the program. Raises with instructions if there is none."
  @spec resolve!() :: String.t()
  def resolve!, do: path() || raise(no_path())

  @doc "Is the program there? For a status page, for example."
  @spec find() :: {:ok, String.t()} | :error
  def find do
    path = path()
    if path && program?(path), do: {:ok, path}, else: :error
  end

  @doc "Is there a program to run, and if not, what to do about it. `Sexy.TDL` starts with this."
  @spec ensure_installed() :: :ok | {:error, String.t()}
  def ensure_installed do
    case path() do
      nil -> {:error, no_path()}
      path -> if program?(path), do: :ok, else: {:error, no_program(path)}
    end
  end

  @doc """
  The TDLib that the structs of this version are made from: `"tdlib_version"` and
  `"tdlib_commit"`. Yours may be another one, see [Get TDLib](tdl-quickstart.md#get-tdlib).
  """
  @spec manifest() :: map()
  def manifest, do: @manifest

  @doc false
  def places, do: @places

  # Also for those who come from 1.0, which downloaded it: to them it is news.
  @doc false
  def get_tdlib do
    "Since 1.1.0 Sexy downloads no TDLib. It takes the one of your system, or builds one: " <>
      "https://hexdocs.pm/sexy/tdl-quickstart.html#get-tdlib. How to go on with the one that " <>
      "Sexy 1.0 has downloaded: " <>
      "https://hexdocs.pm/sexy/upgrading.html#tdlib-is-no-longer-downloaded"
  end

  # Private

  defp path do
    Application.get_env(:sexy, :tdlib_binary) || System.get_env("SEXY_TDLIB_PATH") || made()
  end

  # By Mix.Tasks.Compile.TdlibJsonCli.
  defp made do
    path = Application.app_dir(:sexy, "priv/tdlib_json_cli")
    if File.exists?(path), do: path
  end

  defp no_path do
    "there is no program tdlib_json_cli. Sexy makes it while it is compiled, if TDLib is in one " <>
      "of these places then: #{Enum.join(@places, ", ")}. Install TDLib and run " <>
      "mix deps.compile sexy --force, once for each MIX_ENV. Or name a program of your own in " <>
      "config :sexy, :tdlib_binary or in SEXY_TDLIB_PATH. " <> get_tdlib()
  end

  defp program?(path) do
    case File.stat(path) do
      {:ok, %{type: :regular, mode: mode}} -> Bitwise.band(mode, 0o111) != 0
      _ -> false
    end
  end

  defp no_program(path) do
    "#{inspect(path)} is no program that can be run. " <>
      "This path comes from config :sexy, :tdlib_binary or from SEXY_TDLIB_PATH"
  end
end
