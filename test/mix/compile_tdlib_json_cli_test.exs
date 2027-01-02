defmodule Mix.Tasks.Compile.TdlibJsonCliTest do
  # With stand-ins for cc, git and cmake. CI has the real ones, and a real TDLib.
  use ExUnit.Case, async: false

  import ExUnit.CaptureIO

  alias Mix.Tasks.Compile.TdlibJsonCli

  @moduletag :tmp_dir
  @program "priv/tdlib_json_cli"

  setup %{tmp_dir: tmp} do
    # What the package of Sexy has for it, in a place where the program does no harm.
    File.cp_r!("c_src", Path.join(tmp, "c_src"))
    for folder <- ["bin", "priv"], do: File.mkdir!(Path.join(tmp, folder))

    shell = Mix.shell()
    Mix.shell(Mix.Shell.Process)

    env = %{"PATH" => "#{tmp}/bin:/usr/bin:/bin", "HOME" => tmp, "XDG_CACHE_HOME" => nil}
    others = ["CC", "GIT_DIR", "GIT_INDEX_FILE"]
    before = Map.new(others ++ Map.keys(env), &{&1, System.get_env(&1)})
    System.put_env(env)

    on_exit(fn ->
      Mix.shell(shell)
      System.put_env(before)
    end)
  end

  # Mix compiles a dependency again at the next call only if it didn't get as far as :app.
  test "it comes before :app, so a build that has failed goes on with the next mix compile" do
    assert [:tdlib_json_cli, :app] = Enum.take(Mix.Project.config()[:compilers], -2)
  end

  describe "with the TDLib of this machine" do
    test "it compiles the program", %{tmp_dir: tmp} do
      header(tmp)
      compiler(tmp, ~S(echo "echo made by: cc $*" > "$last"; chmod +x "$last"))

      assert in_package(tmp, fn -> TdlibJsonCli.take_tdlib(["/nonexistent", tmp]) end) == :ok

      {said, 0} = System.cmd("/bin/sh", [Path.join(tmp, @program)])
      assert said =~ "cc c_src/tdlib_json_cli.c -I#{tmp}/include -L#{tmp}/lib"
      # Where the system doesn't look, as in /home/linuxbrew.
      assert said =~ "-Wl,-rpath,#{tmp}/lib -ltdjson"
      assert_received {:mix_shell, :info, [text]}
      assert text =~ tmp
      assert File.ls!(Path.join(tmp, "priv")) == ["tdlib_json_cli"]
    end

    # A bot needs none.
    test "it does nothing and says nothing if there is none", %{tmp_dir: tmp} do
      compiler(tmp, "exit 1")
      assert in_package(tmp, fn -> TdlibJsonCli.take_tdlib([tmp]) end) == :noop
      refute_received {:mix_shell, _, _}
      assert File.ls!(Path.join(tmp, "priv")) == []
    end

    test "it says why the compiler can't, and Sexy is compiled all the same", %{tmp_dir: tmp} do
      header(tmp)
      compiler(tmp, ~S(echo "ld: library 'tdjson' not found"; echo half > "$last"; exit 1))
      File.write!(Path.join(tmp, @program), "the one from before")

      assert in_package(tmp, fn -> TdlibJsonCli.take_tdlib([tmp]) end) == :noop

      assert_received {:mix_shell, :error, [text]}
      assert text =~ "ld: library 'tdjson' not found" and text =~ tmp
      assert text =~ "mix deps.compile sexy --force"
      assert File.read!(Path.join(tmp, @program)) == "the one from before"
      assert File.ls!(Path.join(tmp, "priv")) == ["tdlib_json_cli"]
    end

    test "it says so if there is no compiler", %{tmp_dir: tmp} do
      header(tmp)
      System.put_env("PATH", Path.join(tmp, "bin"))
      assert in_package(tmp, fn -> TdlibJsonCli.take_tdlib([tmp]) end) == :noop
      assert_received {:mix_shell, :error, [text]}
      assert text =~ ~r/cc: .*not found/
    end

    test "CC names another compiler, as for make", %{tmp_dir: tmp} do
      header(tmp)
      compiler(tmp, "exit 1")
      stand_in(tmp, "other", ~S(test "$1" = -static && shift && echo "$*" > "$HOME/log"))
      System.put_env("CC", "other -static")
      File.write!(Path.join(tmp, "#{@program}.#{System.pid()}"), "")

      assert in_package(tmp, fn -> TdlibJsonCli.take_tdlib([tmp]) end) == :ok
      assert ["c_src/tdlib_json_cli.c -I" <> _] = log(tmp)
    end
  end

  describe "with config :sexy, build_tdlib: true" do
    setup %{tmp_dir: tmp} do
      stand_in(tmp, "git", ~S"""
      echo "git $*" >> "$HOME/log"
      echo "${GIT_DIR-none} ${GIT_INDEX_FILE-none}" >> "$HOME/repository"
      """)

      cmake(tmp)
      %{build: Path.join(tmp, "my app/_build/dev/tdlib"), commit: manifest()["tdlib_commit"]}
    end

    test "it builds the TDLib that the structs are made from, and once only", context do
      %{tmp_dir: tmp, build: build, commit: commit} = context

      assert build(context) == :ok
      assert runs?(Path.join(tmp, @program))
      # A gigabyte.
      refute File.exists?(build)

      assert [_init, fetch, _checkout, configure, compile] = log(tmp)
      assert fetch =~ ~r{fetch .*https://github.com/tdlib/td #{commit}$}
      assert configure =~ "-S c_src -B #{build}/build -D TD=#{build}/td"
      assert compile =~ "--build #{build}/build, #{System.schedulers_online()} at a time"

      # What the other environments of Mix do, and the next project.
      File.rm!(Path.join(tmp, @program))
      assert build(context) == :ok
      assert runs?(Path.join(tmp, @program))
      assert length(log(tmp)) == 5
      assert File.ls!(Path.join(tmp, "priv")) == ["tdlib_json_cli"]
    end

    # After an update of the system, say, when its OpenSSL is another one.
    test "it builds again what doesn't run any more", %{tmp_dir: tmp} = context do
      assert build(context) == :ok
      assert [kept] = Path.wildcard(Path.join(cache(), "*"))
      File.write!(kept, "exit 127")

      assert build(context) == :ok
      assert runs?(Path.join(tmp, @program))
      assert length(log(tmp)) == 10
    end

    test "another version of TDLib or of the program is another build", context do
      assert build(context) == :ok
      File.write!(Path.join(context.tmp_dir, "c_src/tdlib_json_cli.c"), "/* a new one */")
      assert build(context) == :ok
      assert length(Path.wildcard(Path.join(cache(), "*"))) == 2
    end

    test "a build that fails is an error that says what it takes, and the next one goes on",
         %{tmp_dir: tmp, build: build} = context do
      stand_in(tmp, "cmake", "echo 'Could NOT find gperf'; exit 1")

      said =
        capture_io(fn ->
          error = assert_raise Mix.Error, fn -> build(context) end
          assert error.message =~ "cmake ended with status 1"
          assert error.message =~ "libssl-dev" and error.message =~ "apk add"
          assert error.message =~ "CMAKE_BUILD_PARALLEL_LEVEL=1"
        end)

      assert said =~ "Could NOT find gperf"
      assert File.ls!(Path.join(tmp, "priv")) == []

      # What the compiler has done until then.
      File.mkdir_p!(build)
      File.write!(Path.join(build, "half"), "")
      cmake(tmp, ~S(test -f "$2/../half" || exit 1))
      assert build(context) == :ok
    end

    test "it names the tool that is missing", %{tmp_dir: tmp} = context do
      File.rm!(Path.join(tmp, "bin/git"))
      System.put_env("PATH", Path.join(tmp, "bin"))
      assert_raise Mix.Error, ~r/there is no git/, fn -> build(context) end
    end

    test "on a small machine it takes as many at a time as you say", context do
      System.put_env("CMAKE_BUILD_PARALLEL_LEVEL", "1")
      on_exit(fn -> System.delete_env("CMAKE_BUILD_PARALLEL_LEVEL") end)
      assert build(context) == :ok
      assert List.last(log(context.tmp_dir)) =~ ", 1 at a time"
    end

    # It moved HEAD there, and threw away what was staged.
    test "in a hook of git it keeps away from the repository of the app", context do
      System.put_env(%{"GIT_DIR" => "/app/.git", "GIT_INDEX_FILE" => "/app/.git/index"})
      assert build(context) == :ok

      assert context.tmp_dir |> Path.join("repository") |> File.read!() |> String.split("\n") ==
               ["none none", "none none", "none none", ""]
    end
  end

  defp build(context),
    do: in_package(context.tmp_dir, fn -> TdlibJsonCli.build_tdlib(context.build) end)

  defp in_package(tmp, fun), do: File.cd!(tmp, fun)
  defp manifest, do: Sexy.TDL.Binary.manifest()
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
end
