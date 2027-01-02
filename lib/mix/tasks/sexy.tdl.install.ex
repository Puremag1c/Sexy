defmodule Mix.Tasks.Sexy.Tdl.Install do
  # It downloaded TDLib until 1.1.0, and the docs had it for Dockerfiles and for CI.
  @moduledoc false
  use Mix.Task

  @impl true
  def run(_args), do: Mix.raise("sexy.tdl.install is gone. " <> Sexy.TDL.Binary.get_tdlib())
end
