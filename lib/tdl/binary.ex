defmodule Sexy.TDL.Binary do
  @moduledoc """
  Finds the program `tdlib_json_cli` that `Sexy.TDL` runs.

  TDLib is your app's own: Sexy neither brings it along nor downloads it. What comes with Sexy is
  the source of the small program between the two, `c_src/tdlib_json_cli.c`. How to get TDLib and
  to compile that with it: [Get TDLib](tdl-quickstart.md#get-tdlib).

  Where the program is, says the first of these that is set:

  1. `config :sexy, :tdlib_binary`
  2. The environment variable `SEXY_TDLIB_PATH`, for where a config is no good place.

  If there is none, or if the path leads to no program, `Sexy.TDL` doesn't start.
  """

  @doc "Path to the program. Raises with instructions if none is set."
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
  def manifest do
    Application.app_dir(:sexy, "priv/tdlib/manifest.json")
    |> File.read!()
    |> Jason.decode!()
  end

  # Also for those who come from 1.0, which downloaded it: to them it is news.
  @doc false
  def get_tdlib do
    "Since 1.1.0 Sexy downloads no TDLib, your app brings its own. How to get it: " <>
      "https://hexdocs.pm/sexy/tdl-quickstart.html#get-tdlib. How to go on with the one that " <>
      "Sexy 1.0 has downloaded: https://hexdocs.pm/sexy/upgrading.html#your-app-brings-tdlib"
  end

  # Private

  defp path, do: Application.get_env(:sexy, :tdlib_binary) || System.get_env("SEXY_TDLIB_PATH")

  defp no_path do
    "neither config :sexy, :tdlib_binary nor SEXY_TDLIB_PATH names the program " <>
      "tdlib_json_cli. " <> get_tdlib()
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
