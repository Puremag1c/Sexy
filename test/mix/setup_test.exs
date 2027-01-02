defmodule Mix.Tasks.Sexy.Tdl.SetupTest do
  use ExUnit.Case, async: false

  alias Sexy.TDL

  setup do
    shell = Mix.shell()
    Mix.shell(Mix.Shell.Process)
    # The app names a program, unless a test says something else.
    Application.put_env(:sexy, :tdlib_binary, "/bin/cat")
    env = System.get_env("SEXY_TDLIB_PATH")
    System.delete_env("SEXY_TDLIB_PATH")

    on_exit(fn ->
      Mix.shell(shell)
      System.put_env(%{"SEXY_TDLIB_PATH" => env})
      for key <- [:tdlib, :tdlib_binary, :tdlib_data_root], do: Application.delete_env(:sexy, key)
    end)
  end

  # The folder went into the config, and the example kept the login under /tmp.
  @tag :tmp_dir
  test "the example it prints keeps every login in the folder it was told", %{tmp_dir: tmp} do
    Application.put_env(:sexy, :tdlib_binary, Path.expand("test/tdl/fake_tdlib.sh"))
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

      # With the program that Sexy 1.0 has downloaded, nobody had to name one.
      Application.delete_env(:sexy, :tdlib_binary)
      run("/srv/tdlib")
      assert [sexy: now] = Config.Reader.read!("config/config.exs")
      assert Enum.sort(now) == [tdlib: true, tdlib_data_root: "/tmp/tdlib_data"]
    end)
  end

  @tag :tmp_dir
  test "it says whether TDLib is there", %{tmp_dir: tmp} do
    File.cd!(tmp, fn ->
      run("/srv/tdlib")
      assert printed() =~ "TDLib is there: /bin/cat"

      Application.put_env(:sexy, :tdlib_binary, "/nonexistent/tdlib_json_cli")
      run("/srv/tdlib")
      text = printed()
      assert text =~ ~s(TDLib isn't there yet: "/nonexistent/tdlib_json_cli" is no program)
      refute text =~ "config :sexy, tdlib: true"
    end)
  end

  # Or it says "Done!", and the app doesn't start.
  @tag :tmp_dir
  test "it asks for TDLib in the config if the app names no program", %{tmp_dir: tmp} do
    Application.delete_env(:sexy, :tdlib_binary)

    File.cd!(tmp, fn ->
      File.mkdir!("config")
      File.write!("config/config.exs", "import Config\n")

      for _ <- 1..2 do
        run("/srv/tdlib")
        config = File.read!("config/config.exs")
        assert length(String.split(config, "config :sexy")) == 3

        assert Config.Reader.read!("config/config.exs") ==
                 [sexy: [tdlib: true, tdlib_data_root: "/srv/tdlib"]]
      end

      File.write!("config/config.exs", "import Config\n")
      Application.delete_env(:sexy, :tdlib)
      System.put_env("SEXY_TDLIB_PATH", "/nonexistent/tdlib_json_cli")
      run("/srv/tdlib")
      assert Config.Reader.read!("config/config.exs") == [sexy: [tdlib_data_root: "/srv/tdlib"]]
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

  # Mix reads the config before it runs a task.
  defp run(data_root) do
    if File.exists?("config/config.exs"),
      do: Application.put_all_env(Config.Reader.read!("config/config.exs"))

    send(self(), {:mix_shell_input, :prompt, data_root})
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
