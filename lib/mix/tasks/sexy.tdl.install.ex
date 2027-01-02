defmodule Mix.Tasks.Sexy.Tdl.Install do
  # The docs had it for Dockerfiles and for CI.
  @moduledoc """
  Gone since 1.1.0. It downloaded TDLib, and now your app brings its own:
  [Get TDLib](tdl-quickstart.md#get-tdlib).

  The task fails, and says the same.
  """
  use Mix.Task

  @impl true
  @spec run([String.t()]) :: no_return()
  def run(_args), do: Mix.raise("sexy.tdl.install is gone. " <> Sexy.TDL.Binary.get_tdlib())
end
