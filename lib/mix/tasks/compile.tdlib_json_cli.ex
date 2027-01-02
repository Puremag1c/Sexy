defmodule Mix.Tasks.Compile.TdlibJsonCli do
  # The last step of compiling Sexy: the program that runs TDLib for Sexy.TDL. It is made with
  # the TDLib of this machine, or, if the app has `config :sexy, build_tdlib: true`, with one
  # that is built here from Telegram's source.
  @moduledoc false
  use Mix.Task.Compiler

  alias Sexy.TDL.Binary

  # With this Mix compiles Sexy again when the app changes it.
  Application.compile_env(:sexy, :build_tdlib)

  # Words that every terminal can show. No repository that a hook of git is about, the app's for
  # example. And a repository of Telegram's kind, also when git makes another one by default.
  @hook ~w(GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR GIT_OBJECT_DIRECTORY
           GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_QUARANTINE_PATH)
  @env [{"LC_ALL", "C"}, {"GIT_DEFAULT_HASH", "sha1"} | Enum.map(@hook, &{&1, nil})]

  @impl true
  def run(_args), do: make(Mix.Project.app_path(), Binary.places())

  # Each environment of Mix has a program of its own, in _build. So the package of Sexy must have
  # no priv: Mix would link that into all of them.
  @doc false
  def make(app_path, places) do
    priv = Path.join(app_path, "priv")
    # The program of an earlier compile may need a TDLib that is gone.
    File.rm_rf!(priv)
    File.mkdir_p!(priv)

    program = Path.join(priv, "tdlib_json_cli")
    header = "include/td/telegram/td_json_client.h"
    place = Enum.find(places, &File.exists?(Path.join(&1, header)))

    cond do
      # The app has one of its own, or /bin/cat in its tests.
      Application.get_env(:sexy, :tdlib_binary) -> :noop
      Application.get_env(:sexy, :build_tdlib) -> take_built(app_path, program)
      place -> compile(place, program)
      # Without a word, because a bot needs none.
      true -> :noop
    end
  end

  defp compile(place, program) do
    libraries = ["-I#{place}/include", "-L#{place}/lib", "-Wl,-rpath,#{place}/lib", "-ltdjson"]
    args = ["c_src/tdlib_json_cli.c" | libraries] ++ ["-o", program]
    cc = ["-c", ~S(${CC:-cc} "$@"), "sh" | args]

    case System.cmd("/bin/sh", cc, stderr_to_stdout: true, env: @env) do
      {_, 0} ->
        Mix.shell().info("Compiled tdlib_json_cli with the TDLib in #{place}")

      {said, _} ->
        File.rm(program)

        Mix.shell().error("""
        There is a TDLib in #{place}, but tdlib_json_cli isn't compiled, and Sexy.TDL needs it:

        #{said}
        When that is repaired: mix deps.compile sexy --force
        Or let Sexy build a TDLib that fits: config :sexy, build_tdlib: true
        """)

        :noop
    end
  end

  defp take_built(app_path, program) do
    %{"tdlib_version" => version, "tdlib_commit" => commit} = Binary.manifest()
    name = name(version, commit)
    kept = Path.join(:filename.basedir(:user_cache, "sexy"), name)
    # _build/dev/tdlib, for example
    work = Path.expand("../../tdlib", app_path)

    unless runs?(kept) do
      Mix.shell().info(
        "Building TDLib #{version} from Telegram's source. That takes 10 to 20 minutes, " <>
          "but only once: the program stays in #{kept}"
      )

      build(Path.join(work, name), commit, kept)
    end

    File.rm_rf!(work)
    File.cp!(kept, program)
    Mix.shell().info("Took tdlib_json_cli with TDLib #{version} from #{kept}")
  end

  # What makes it another program.
  defp name(version, commit) do
    sources = for file <- Path.wildcard("c_src/*"), do: File.read!(file)
    hash = :crypto.hash(:sha256, [commit | sources]) |> Base.encode16(case: :lower)
    # Without the version at the end, which a Mac has there.
    system = String.replace("#{:erlang.system_info(:system_architecture)}", ~r/[\d.]+$/, "")
    "tdlib_json_cli-#{version}-#{system}-#{binary_part(hash, 0, 12)}"
  end

  # The system may have changed since it was built.
  defp runs?(program) do
    {_, status} =
      System.cmd("/bin/sh", ["-c", ~S(echo exit | "$0"), program], stderr_to_stdout: true)

    status == 0
  end

  defp build(folder, commit, kept) do
    # If nothing can be written there, it is better to hear it now than in 20 minutes.
    new = "#{kept}.#{System.pid()}"
    File.mkdir_p!(Path.dirname(kept))
    File.touch!(new)
    File.rm!(new)

    [td, build] = for name <- ["td", "build"], do: Path.join(folder, name)
    unless File.dir?(td), do: fetch(folder, td, commit)

    release = ["-D", "TD=#{td}", "-D", "CMAKE_BUILD_TYPE=Release"]
    command(folder, "cmake", ["-S", "c_src", "-B", build | release])
    command(folder, "cmake", ["--build", build])

    program = Path.join(build, "tdlib_json_cli")
    unless runs?(program), do: failed(folder, "#{program} doesn't run")
    # In one step: another mix may be at it too, that of the editor for example.
    File.cp!(program, new)
    File.rename!(new, kept)
  end

  # It gets its name when all of it is there. What a stopped try has left is no good to go on
  # with: git takes a damaged repository for none and looks for another one further up, where the
  # app has its own. That is also why each call names the repository.
  defp fetch(folder, td, commit) do
    part = "#{td}.part"
    File.rm_rf!(part)
    command(folder, "git", ["init", "--quiet", part])

    git = ["--git-dir", "#{part}/.git", "--work-tree", part]
    source = "https://github.com/tdlib/td"
    command(folder, "git", git ++ ["fetch", "--depth", "1", source, commit])
    command(folder, "git", git ++ ["checkout", "--quiet", "FETCH_HEAD"])
    File.rename!(part, td)
  end

  defp command(folder, name, args) do
    program = System.find_executable(name) || failed(folder, "there is no #{name}")
    jobs = "CMAKE_BUILD_PARALLEL_LEVEL"
    env = [{jobs, System.get_env(jobs, "#{System.schedulers_online()}")} | @env]

    case System.cmd(program, args, into: IO.stream(), stderr_to_stdout: true, env: env) do
      {_, 0} ->
        :ok

      {_, status} ->
        failed(folder, "#{name} ended with status #{status}, and above is what it said")
    end
  end

  @spec failed(String.t(), String.t()) :: no_return()
  defp failed(folder, reason) do
    Mix.raise("""
    TDLib isn't built: #{reason}

    It takes these packages:

        Debian, Ubuntu: apt-get install git cmake make g++ gperf libssl-dev zlib1g-dev
        Alpine:         apk add git cmake make g++ gperf openssl-dev zlib-dev linux-headers
        Mac:            brew install cmake gperf openssl

    If the compiler was killed, the memory was too small. Less at a time needs less of it:
    CMAKE_BUILD_PARALLEL_LEVEL=1 mix compile

    The next mix compile goes on from here. If it stops at the same place again, start over:
    rm -rf "#{folder}"
    """)
  end
end
