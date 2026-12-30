defmodule Mix.Tasks.Sexy.Tdl.Install do
  @shortdoc "Download the pinned tdlib_json_cli binary for this machine"

  @moduledoc """
  Download the `tdlib_json_cli` binary pinned in `priv/tdlib/manifest.json`
  into the per-user cache, verifying its sha256:

      mix sexy.tdl.install

  `Sexy.TDL` does this automatically at startup. Run the task to have it done before, in CI for
  example. If `config :sexy, :tdlib_binary` or `SEXY_TDLIB_PATH` names a program of yours, the
  task checks only that it is there. It doesn't read `config/runtime.exs`.

  An image or a release that is built here and runs elsewhere has another cache. Bring the
  program along in a file of its own, and name that in `SEXY_TDLIB_PATH` where the app runs:

      mix sexy.tdl.install --to /opt/tdlib_json_cli

  The lines for a Dockerfile are in the
  [TDLib Quick Start](tdl-quickstart.md#docker).
  """
  use Mix.Task

  alias Sexy.TDL.Binary

  @impl true
  def run(args) do
    # Not app.config: config/runtime.exs asks for variables that the build of an image lacks.
    Mix.Task.run("loadpaths")

    case OptionParser.parse!(args, strict: [to: :string]) do
      {[], []} -> ready(Binary.ensure_installed(), &Binary.resolve!/0)
      {[to: path], []} -> ready(Binary.put(path), fn -> path end)
      _ -> Mix.raise("Usage: mix sexy.tdl.install [--to PATH]")
    end
  end

  defp ready(:ok, path), do: Mix.shell().info("tdlib_json_cli ready: #{path.()}")
  defp ready({:error, message}, _path), do: Mix.raise(message)
end
