defmodule Mix.Tasks.Sexy.Tdl.SetupTest do
  use ExUnit.Case, async: false

  alias Sexy.TDL

  setup do
    shell = Mix.shell()
    Mix.shell(Mix.Shell.Process)
    on_exit(fn -> Mix.shell(shell) end)
  end

  # The folder went into the config, and the example kept the login under /tmp.
  @tag :tmp_dir
  test "the example it prints keeps every login in the folder it was told", %{tmp_dir: tmp} do
    Application.put_env(:sexy, :tdlib_binary, Path.expand("test/tdl/fake_tdlib.sh"))

    on_exit(fn ->
      for key <- [:tdlib_binary, :tdlib_data_root], do: Application.delete_env(:sexy, key)
    end)

    start_supervised!(TDL)

    for {answer, folder} <- [
          {"/srv/tdlib", "/srv/tdlib"},
          # TDLib would make a folder of this name.
          {"~/tdlib", Path.join(System.user_home!(), "tdlib")}
        ] do
      File.cd!(tmp, fn ->
        File.mkdir_p!("config")
        File.write!("config/config.exs", "import Config\n")
        run(answer)
        Application.put_all_env(Config.Reader.read!("config/config.exs"))
      end)

      # From its first line to the last, for two accounts.
      assert [example] = Regex.run(~r/^ +session = .*Sexy\.TDL\.open[^\n]*/ms, printed())

      for account <- ["my_account", "another"] do
        {{:ok, _pid}, _} =
          example
          |> String.replace(~s(session = "my_account"), ~s(session = "#{account}"))
          |> Code.eval_string([], __ENV__)

        assert TDL.Registry.get(account).config.database_directory ==
                 Path.join([folder, account, "db"])

        :ok = TDL.close(account)
      end
    end
  end

  @tag :tmp_dir
  test "the folder it proposes isn't under /tmp", %{tmp_dir: tmp} do
    File.cd!(tmp, fn ->
      run("")
      assert [root] = Regex.run(~r/tdlib_data_root: "(.*)"/, printed(), capture: :all_but_first)
      assert Path.type(root) == :absolute
      refute root =~ ~r/^\/tmp/
    end)
  end

  # Of an older run, which proposed it. The example takes the folder from the config.
  @tag :tmp_dir
  test "a folder that is in the config already stays, and it says so", %{tmp_dir: tmp} do
    File.cd!(tmp, fn ->
      File.mkdir!("config")
      config = ~s(import Config\nconfig :sexy, tdlib_data_root: "/tmp/tdlib_data"\n)
      File.write!("config/config.exs", config)
      run("/srv/tdlib")
      assert File.read!("config/config.exs") == config

      text = printed()
      assert text =~ ~r/already.* stays.* example .*from there/s
      assert text =~ ~s(tdlib_data_root: "/srv/tdlib")
    end)
  end

  # The wizard of 1.0 has written the folder, and needed no program.
  @tag :tmp_dir
  test "beside a folder that stays it says how to name the program", %{tmp_dir: tmp} do
    File.cd!(tmp, fn ->
      File.mkdir!("config")
      File.write!("config/config.exs", ~s(import Config\nconfig :sexy, tdlib_data_root: "/srv"\n))
      run("/srv", "/bin/cat")
      assert [line] = Regex.run(~r/config :sexy, tdlib_binary: .*/, printed())
      File.write!("config/config.exs", "\n" <> line, [:append])

      assert Config.Reader.read!("config/config.exs")[:sexy] |> Enum.sort() ==
               [tdlib_binary: "/bin/cat", tdlib_data_root: "/srv"]
    end)
  end

  # A project of `mix new` has none.
  @tag :tmp_dir
  test "without a config file it prints a whole one", %{tmp_dir: tmp} do
    File.cd!(tmp, fn ->
      run("/srv/tdlib")
      assert_received {:mix_shell, :info, ["import Config" <> _ = file]}
      File.write!("printed.exs", file)
      assert Config.Reader.read!("printed.exs") == [sexy: [tdlib_data_root: "/srv/tdlib"]]
    end)
  end

  defp run(data_root, binary \\ "") do
    for answer <- [binary, data_root], do: send(self(), {:mix_shell_input, :prompt, answer})
    Mix.Tasks.Sexy.Tdl.Setup.run([])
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

      for _ <- 1..2, do: run("/srv/tdlib")

      config = File.read!("config/config.exs")
      assert length(String.split(config, "config :sexy")) == 2
      assert Config.Reader.read!("config/config.exs") == [sexy: [tdlib_data_root: "/srv/tdlib"]]
    end)
  end
end
