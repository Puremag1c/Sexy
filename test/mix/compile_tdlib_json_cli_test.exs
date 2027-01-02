defmodule Mix.Tasks.Compile.TdlibJsonCliTest do
  # With stand-ins for cc, git and cmake. CI has the real ones, and a real TDLib.
  use ExUnit.Case, async: false

  import ExUnit.CaptureIO

  alias Mix.Tasks.Compile.TdlibJsonCli

  @moduletag :tmp_dir
  @git System.find_executable("git")

  setup %{tmp_dir: tmp} do
    # What the package of Sexy has for it. The app is next to it, in a folder with a space.
    File.cp_r!("c_src", Path.join(tmp, "c_src"))
    File.mkdir!(Path.join(tmp, "bin"))

    shell = Mix.shell()
    Mix.shell(Mix.Shell.Process)

    env = %{"PATH" => "#{tmp}/bin:/usr/bin:/bin", "HOME" => tmp, "XDG_CACHE_HOME" => nil}
    others = ~w(CC CMAKE_BUILD_PARALLEL_LEVEL GIT_DIR GIT_INDEX_FILE GIT_DEFAULT_HASH)
    before = Map.new(others ++ Map.keys(env), &{&1, System.get_env(&1)})
    System.put_env(env)

    on_exit(fn ->
      Mix.shell(shell)
      System.put_env(before)
      for key <- [:tdlib, :tdlib_binary], do: Application.delete_env(:sexy, key)
    end)
  end

  # Mix compiles a dependency again at the next call only if it didn't get as far as :app.
  test "it comes before :app, so a build that has failed goes on with the next mix compile" do
    assert [:tdlib_json_cli, :app] = Enum.take(Mix.Project.config()[:compilers], -2)
  end

  # Nobody uses the value there, so nothing else would notice if it went or had another name.
  test "Mix compiles Sexy again when the app changes the line" do
    path = Application.app_dir(:sexy, "ebin/sexy.app")
    assert {:ok, [{:application, :sexy, app}]} = :file.consult(path)
    assert List.keymember?(app[:compile_env] || [], [:tdlib], 1)
  end

  describe "without config :sexy, tdlib: true" do
    # Also one that runs where TDLib is, or that has asked for it before.
    test "a bot gets nothing made, and hears nothing of it", %{tmp_dir: tmp} do
      header(tmp)

      for no <- [nil, false] do
        Application.put_env(:sexy, :tdlib, no)
        File.mkdir_p!(Path.dirname(program(tmp)))
        File.write!(program(tmp), "the one from before")

        assert make(tmp, [tmp]) == :noop
        refute_received {:mix_shell, _, _}
        refute File.exists?(program(tmp))
      end
    end

    test "a path there is an error that says where it goes", %{tmp_dir: tmp} do
      Application.put_env(:sexy, :tdlib, "/opt/tdlib_json_cli")
      error = assert_raise Mix.Error, fn -> make(tmp, [tmp]) end
      assert error.message =~ ~s("/opt/tdlib_json_cli") and error.message =~ "tdlib_binary:"
    end
  end

  # The one line is enough. With both, such as /bin/cat in config/test.exs, it counts more.
  test "an app that names a program gets none made", %{tmp_dir: tmp} do
    header(tmp)
    Application.put_env(:sexy, :tdlib_binary, "/bin/cat")

    for line <- [nil, true] do
      Application.put_env(:sexy, :tdlib, line)
      assert make(tmp, [tmp]) == :noop
      refute_received {:mix_shell, _, _}
    end
  end

  describe "with config :sexy, tdlib: true, where TDLib is" do
    setup do: Application.put_env(:sexy, :tdlib, true)

    test "it compiles the program", %{tmp_dir: tmp} do
      header(tmp)
      compiler(tmp, ~S(echo "echo made by: cc $*" > "$last"; chmod +x "$last"))

      assert make(tmp, ["/nonexistent", tmp]) == :ok

      {said, 0} = System.cmd("/bin/sh", [program(tmp)])
      assert said =~ "cc c_src/tdlib_json_cli.c -I#{tmp}/include -L#{tmp}/lib"
      # Where the system doesn't look, as in /home/linuxbrew.
      assert said =~ "-Wl,-rpath,#{tmp}/lib -ltdjson"
      assert_received {:mix_shell, :info, [text]}
      assert text =~ tmp
    end

    # Of a path dependency, for example: that one Mix doesn't compile from scratch.
    test "what is left of the priv of Sexy 1.0 is no obstacle", %{tmp_dir: tmp} do
      header(tmp)
      compiler(tmp, ~S(echo > "$last"))
      priv = Path.dirname(program(tmp))
      File.mkdir_p!(Path.dirname(priv))
      File.ln_s!("../../../../deps/sexy/priv", priv)
      assert make(tmp, [tmp]) == :ok
      assert File.exists?(program(tmp))
    end

    # And builds none for 20 minutes, which nobody has asked for here.
    test "if the compiler can't, that is an error that says why", %{tmp_dir: tmp} do
      header(tmp)
      compiler(tmp, ~S(echo "ld: library 'tdjson' not found"; exit 1))
      error = assert_raise Mix.Error, fn -> make(tmp, [tmp]) end
      assert error.message =~ "ld: library 'tdjson' not found" and error.message =~ tmp
    end

    test "it says so if there is no compiler", %{tmp_dir: tmp} do
      header(tmp)
      System.put_env("PATH", Path.join(tmp, "bin"))
      assert_raise Mix.Error, ~r/cc: .*not found/, fn -> make(tmp, [tmp]) end
    end

    test "CC names another compiler, as for make", %{tmp_dir: tmp} do
      header(tmp)
      compiler(tmp, "exit 1")
      stand_in(tmp, "other", ~S(test "$1" = -static && shift && echo "$*" > "$HOME/log"))
      System.put_env("CC", "other -static")

      assert make(tmp, [tmp]) == :ok
      assert ["c_src/tdlib_json_cli.c -I" <> _] = log(tmp)
    end
  end

  describe "with config :sexy, tdlib: true, where no TDLib is" do
    setup %{tmp_dir: tmp} do
      Application.put_env(:sexy, :tdlib, true)
      stand_in(tmp, "git", ~S(echo "git $*" >> "$HOME/log"; test "$1" != init || mkdir -p "$3"))
      cmake(tmp)
      %{work: Path.join(tmp, "my app/_build/dev/sexy_tdlib")}
    end

    test "it builds the TDLib that the structs are made from, and once only", context do
      %{tmp_dir: tmp, work: work} = context

      assert make(tmp, ["/nonexistent"]) == :ok
      assert runs?(program(tmp))
      # Who has it in another place, or could have installed it, hears that before the 20 minutes.
      assert_received {:mix_shell, :info, [text]}
      assert text =~ "/opt/homebrew, /usr/local" and text =~ "10 to 20 minutes"
      assert text =~ "tdl-quickstart.html#get-tdlib"
      # 400 MB.
      refute File.exists?(work)

      assert [_init, fetch, _checkout, configure, compile] = log(tmp)
      commit = Sexy.TDL.Binary.manifest()["tdlib_commit"]
      assert fetch =~ ~r{fetch .*https://github.com/tdlib/td #{commit}$}
      assert configure =~ ~r{-S c_src -B #{work}/[^/]+/build -D TD=#{work}/[^/]+/td }
      assert compile =~ ~r{--build #{work}/.*, #{System.schedulers_online()} at a time}

      # Another environment of Mix, and the next project.
      assert make(tmp, [], "test") == :ok
      assert runs?(program(tmp, "test"))
      assert length(log(tmp)) == 5
      assert [_] = Path.wildcard(Path.join(cache(), "*"))
    end

    # The line may stand in config/prod.exs alone.
    test "an environment without it leaves the program of the others alone", %{tmp_dir: tmp} do
      assert make(tmp, [], "prod") == :ok

      Application.delete_env(:sexy, :tdlib)
      assert make(tmp, [], "dev") == :noop

      refute File.exists?(program(tmp, "dev"))
      assert runs?(program(tmp, "prod"))
    end

    # After an update of the system, say, when its OpenSSL is another one.
    test "it builds again what doesn't run any more", %{tmp_dir: tmp} do
      assert make(tmp) == :ok
      assert [kept] = Path.wildcard(Path.join(cache(), "*"))
      File.write!(kept, "exit 127")

      assert make(tmp) == :ok
      assert runs?(program(tmp))
      assert length(log(tmp)) == 10
    end

    test "another version of TDLib or of the program is another build", %{tmp_dir: tmp} do
      assert make(tmp) == :ok
      File.write!(Path.join(tmp, "c_src/tdlib_json_cli.c"), "/* a new one */")
      assert make(tmp) == :ok
      assert length(Path.wildcard(Path.join(cache(), "*"))) == 2
    end

    test "a build that fails is an error that says what it takes, and the next one goes on",
         %{tmp_dir: tmp, work: work} do
      stand_in(tmp, "cmake", ~S(mkdir -p "$4"; echo 'Could NOT find gperf'; exit 1))

      said =
        capture_io(fn ->
          error = assert_raise Mix.Error, fn -> make(tmp) end
          assert error.message =~ "cmake ended with status 1"
          assert error.message =~ "brew install tdlib"
          assert error.message =~ "libssl-dev" and error.message =~ "apk add"
          assert error.message =~ "CMAKE_BUILD_PARALLEL_LEVEL=1"

          # The way out of a folder that is no good any more.
          assert [_, folder] = Regex.run(~r/start over:\nrm -rf "(.*)"/, error.message)
          assert Path.dirname(folder) == work and File.dir?(folder)
          # What the compiler has done until then.
          File.write!(Path.join(folder, "build/half"), "")
        end)

      assert said =~ "Could NOT find gperf"
      refute File.exists?(program(tmp))

      cmake(tmp, ~S(test -f "$2/half" || exit 1))
      assert make(tmp) == :ok
      assert runs?(program(tmp))
      assert Enum.count(log(tmp), &(&1 =~ "git")) == 3
    end

    # As the error advises. Nobody would find the 400 MB later.
    test "a build that is stopped leaves nothing once it isn't needed", context do
      %{tmp_dir: tmp, work: work} = context
      header(tmp)
      compiler(tmp, ~S(echo > "$last"))
      stand_in(tmp, "cmake", "exit 1")

      for since <- [[tdlib: true], [tdlib: true, tdlib_binary: "/bin/cat"], [tdlib: false]] do
        Application.put_all_env(sexy: [tdlib: true, tdlib_binary: nil])
        capture_io(fn -> assert_raise Mix.Error, fn -> make(tmp) end end)
        assert File.dir?(work)

        Application.put_all_env(sexy: since)
        make(tmp, [tmp])
        refute File.exists?(work)
      end
    end

    test "it names the tool that is missing", %{tmp_dir: tmp} do
      File.rm!(Path.join(tmp, "bin/git"))
      System.put_env("PATH", Path.join(tmp, "bin"))
      assert_raise Mix.Error, ~r/there is no git/, fn -> make(tmp) end
    end

    # As a user without a home, in a container.
    test "if the program can't be kept, it says so before the build", %{tmp_dir: tmp} do
      caches = Path.dirname(cache())
      File.mkdir_p!(Path.dirname(caches))
      File.write!(caches, "")
      assert_raise File.Error, ~r/#{cache()}/, fn -> make(tmp) end
      refute File.exists?(Path.join(tmp, "log"))
    end

    test "on a small machine it takes as many at a time as you say", %{tmp_dir: tmp} do
      System.put_env("CMAKE_BUILD_PARALLEL_LEVEL", "1")
      assert make(tmp) == :ok
      assert List.last(log(tmp)) =~ ", 1 at a time"
    end

    # It moved HEAD there, and uncommitted work was gone.
    test "it keeps away from the repository of the app", %{tmp_dir: tmp, work: work} do
      app = Path.join(tmp, "my app")
      repository(app, %{".gitignore" => "/_build/", "app.ex" => "committed"})
      File.write!(Path.join(app, "app.ex"), "not committed")
      File.write!(Path.join(app, "new.ex"), "staged")
      git(app, ~w(add new.ex))
      before = {git(app, ~w(rev-parse HEAD)), git(app, ~w(status --porcelain))}

      # The real git, with a repository that is made here in place of Telegram's.
      telegram = Path.join(tmp, "telegram")
      commit = repository(telegram, %{"td.cpp" => ""})

      stand_in(tmp, "git", """
      test -e "$HOME/online" || test "$1" = init || exit 1
      for a; do
        shift
        case "$a" in
          https:*) a="#{telegram}" ;;
          #{Sexy.TDL.Binary.manifest()["tdlib_commit"]}) a="#{commit}" ;;
        esac
        set -- "$@" "$a"
      done
      exec "#{@git}" "$@"
      """)

      # The first try stops, and a power cut does the rest: git takes this repository for none.
      capture_io(fn -> assert_raise Mix.Error, fn -> make(tmp) end end)
      assert [head] = Path.wildcard("#{work}/*/td.part/.git/HEAD", match_dot: true)
      File.write!(head, "")
      File.write!(Path.join(tmp, "online"), "")

      # And the next one is in a hook of git, of somebody who wants another kind of repository.
      hook = %{"GIT_DIR" => "#{app}/.git", "GIT_INDEX_FILE" => "#{app}/.git/index"}
      System.put_env(Map.put(hook, "GIT_DEFAULT_HASH", "sha256"))
      capture_io(fn -> assert make(tmp) == :ok end)
      for {name, _} <- hook, do: System.delete_env(name)

      assert {git(app, ~w(rev-parse HEAD)), git(app, ~w(status --porcelain))} == before
      assert File.read!(Path.join(app, "app.ex")) == "not committed"
      refute File.exists?(Path.join(app, "td.cpp"))
    end
  end

  defp make(tmp, places \\ [], env \\ "dev"),
    do: File.cd!(tmp, fn -> TdlibJsonCli.make(sexy(tmp, env), places) end)

  defp sexy(tmp, env), do: Path.join(tmp, "my app/_build/#{env}/lib/sexy")
  defp program(tmp, env \\ "dev"), do: Path.join(sexy(tmp, env), "priv/tdlib_json_cli")
  defp cache, do: :filename.basedir(:user_cache, "sexy")
  defp log(tmp), do: tmp |> Path.join("log") |> File.read!() |> String.split("\n", trim: true)

  defp runs?(program) do
    {_, status} = System.cmd("/bin/sh", ["-c", ~S(echo exit | "$0"), program])
    status == 0
  end

  defp header(tmp) do
    File.mkdir_p!(Path.join(tmp, "include/td/telegram"))
    File.write!(Path.join(tmp, "include/td/telegram/td_json_client.h"), "")
  end

  defp compiler(tmp, source), do: stand_in(tmp, "cc", "for last; do :; done\n" <> source)

  # It makes a program that ends well if it is told to.
  defp cmake(tmp, first \\ ":") do
    stand_in(tmp, "cmake", ~s"""
    if [ "$1" = --build ]; then
      #{first}
      echo "cmake $*, $CMAKE_BUILD_PARALLEL_LEVEL at a time" >> "$HOME/log"
      printf '#!/bin/sh\\nread word; test "$word" = exit\\n' > "$2/tdlib_json_cli"
      chmod +x "$2/tdlib_json_cli"
    else
      echo "cmake $*" >> "$HOME/log"
      mkdir -p "$4"
    fi
    """)
  end

  defp stand_in(tmp, name, source) do
    path = Path.join([tmp, "bin", name])
    File.write!(path, "#!/bin/sh\n" <> source <> "\n")
    File.chmod!(path, 0o755)
  end

  # Gives the commit.
  defp repository(path, files) do
    File.mkdir_p!(path)
    for {name, text} <- files, do: File.write!(Path.join(path, name), text)
    git(path, ~w(init --quiet))
    git(path, ~w(add .))
    git(path, ~w(-c user.name=x -c user.email=x@example.com commit --quiet -m x))
    String.trim(git(path, ~w(rev-parse HEAD)))
  end

  defp git(path, args) do
    {said, 0} = System.cmd(@git, args, cd: path, stderr_to_stdout: true)
    said
  end
end
