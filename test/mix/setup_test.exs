defmodule Mix.Tasks.Sexy.Tdl.SetupTest do
  use ExUnit.Case, async: false

  @tag :tmp_dir
  test "a second run doesn't write the config again", %{tmp_dir: tmp} do
    shell = Mix.shell()
    Mix.shell(Mix.Shell.Process)
    on_exit(fn -> Mix.shell(shell) end)

    File.cd!(tmp, fn ->
      File.mkdir!("config")
      File.write!("config/config.exs", "import Config\n")

      for _ <- 1..2 do
        for answer <- ["", "/srv/tdlib"], do: send(self(), {:mix_shell_input, :prompt, answer})
        Mix.Tasks.Sexy.Tdl.Setup.run([])
      end

      config = File.read!("config/config.exs")
      assert length(String.split(config, "config :sexy")) == 2
      assert Config.Reader.read!("config/config.exs") == [sexy: [tdlib_data_root: "/srv/tdlib"]]
    end)
  end
end
