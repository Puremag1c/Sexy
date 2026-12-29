defmodule Mix.Tasks.Sexy.Tdl.SetupTest do
  use ExUnit.Case, async: false

  setup do
    shell = Mix.shell()
    Mix.shell(Mix.Shell.Process)
    on_exit(fn -> Mix.shell(shell) end)
  end

  # The folder went into the config, and the example kept the login under /tmp.
  @tag :tmp_dir
  test "the example it prints keeps the login in the folder it was told", %{tmp_dir: tmp} do
    for {answer, folder} <- [
          {"/srv/tdlib", "/srv/tdlib"},
          # TDLib would make a folder of this name.
          {"~/tdlib", Path.join(System.user_home!(), "tdlib")}
        ] do
      File.cd!(tmp, fn ->
        File.mkdir_p!("config")
        File.write!("config/config.exs", "import Config\n")
        for answer <- ["", answer], do: send(self(), {:mix_shell_input, :prompt, answer})
        Mix.Tasks.Sexy.Tdl.Setup.run([])

        [sexy: written] = Config.Reader.read!("config/config.exs")
        Application.put_all_env(sexy: written)
        on_exit(fn -> for {key, _} <- written, do: Application.delete_env(:sexy, key) end)
      end)

      assert [example] = Regex.run(~r/^ +session = .*(?=^ +Sexy\.TDL\.open)/ms, printed())
      {_, bindings} = Code.eval_string(example)
      assert bindings[:config].database_directory == Path.join(folder, "my_account/db")
    end
  end

  # A project of `mix new` has none.
  @tag :tmp_dir
  test "without a config file it prints a whole one", %{tmp_dir: tmp} do
    File.cd!(tmp, fn ->
      for answer <- ["", "/srv/tdlib"], do: send(self(), {:mix_shell_input, :prompt, answer})
      Mix.Tasks.Sexy.Tdl.Setup.run([])
      assert_received {:mix_shell, :info, ["import Config" <> _ = file]}
      File.write!("printed.exs", file)
      assert Config.Reader.read!("printed.exs") == [sexy: [tdlib_data_root: "/srv/tdlib"]]
    end)
  end

  defp printed do
    receive do
      {:mix_shell, :info, [text]} -> text <> "\n" <> printed()
    after
      0 -> ""
    end
  end

  @tag :tmp_dir
  test "a second run doesn't write the config again", %{tmp_dir: tmp} do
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
