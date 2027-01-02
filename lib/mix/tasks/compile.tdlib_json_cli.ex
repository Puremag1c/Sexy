defmodule Mix.Tasks.Compile.TdlibJsonCli do
  # The last step of compiling Sexy: the program that runs TDLib for Sexy.TDL. It is made with
  # the TDLib of this machine, or, if the app has `config :sexy, build_tdlib: true`, with one
  # that is built here from Telegram's source.
  @moduledoc false
  use Mix.Task.Compiler

  # With this Mix compiles Sexy again when the app changes it.
  Application.compile_env(:sexy, :build_tdlib)

  @program "priv/tdlib_json_cli"

  @impl true
  def run(_args) do
    if Application.get_env(:sexy, :build_tdlib),
      do: build_tdlib(Path.join(Mix.Project.build_path(), "tdlib")),
      else: take_tdlib(~w(/opt/homebrew /usr/local /usr /home/linuxbrew/.linuxbrew))
  end

  # Without a TDLib it says nothing: a bot needs none.
  @doc false
  def take_tdlib(places) do
    header = "include/td/telegram/td_json_client.h"
    place = Enum.find(places, &File.exists?(Path.join(&1, header)))

    case place && compile(place) do
      nil ->
        :noop

      :ok ->
        Mix.shell().info("Compiled tdlib_json_cli with the TDLib in #{place}")

      {:error, reason} ->
        Mix.shell().error("""
        There is a TDLib in #{place}, but tdlib_json_cli isn't compiled, and Sexy.TDL needs it:

        #{reason}

        When that is repaired: mix deps.compile sexy --force
        """)

        :noop
    end
  end

  defp compile(place) do
    new = new(@program)
    libraries = ["-I#{place}/include", "-L#{place}/lib", "-Wl,-rpath,#{place}/lib", "-ltdjson"]
    args = ["c_src/tdlib_json_cli.c" | libraries] ++ ["-o", new]

    case System.cmd("/bin/sh", ["-c", ~S(${CC:-cc} "$@"), "sh" | args], stderr_to_stdout: true) do
      {_, 0} ->
        File.rename!(new, @program)

      {said, _} ->
        File.rm(new)
        {:error, said}
    end
  end

  @doc false
  def build_tdlib(folder) do
    %{"tdlib_version" => version, "tdlib_commit" => commit} = Sexy.TDL.Binary.manifest()
    kept = Path.join(:filename.basedir(:user_cache, "sexy"), name(version, commit))

    unless runs?(kept) do
      Mix.shell().info(
        "Building TDLib #{version} from Telegram's source. That takes about 20 minutes, " <>
          "but only once: the program stays in #{kept}"
      )

      build(folder, commit, kept)
    end

    copy(kept, @program)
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
    [td, build] = for name <- ["td", "build"], do: Path.join(folder, name)

    command("git", ["init", "--quiet", td])
    command("git", ["-C", td, "fetch", "--depth", "1", "https://github.com/tdlib/td", commit])
    command("git", ["-C", td, "checkout", "--quiet", "--force", "FETCH_HEAD"])

    command(
      "cmake",
      ["-S", "c_src", "-B", build, "-D", "TD=#{td}"] ++ ~w(-D CMAKE_BUILD_TYPE=Release)
    )

    command("cmake", ["--build", build])

    program = Path.join(build, "tdlib_json_cli")
    unless runs?(program), do: failed("#{program} doesn't run")
    File.mkdir_p!(Path.dirname(kept))
    copy(program, kept)
    File.rm_rf!(folder)
  end

  defp command(name, args) do
    program = System.find_executable(name) || failed("there is no #{name}")
    # In a hook of git these lead to the repository of the app.
    hook = for name <- ~w(GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR), do: {name, nil}
    jobs = "CMAKE_BUILD_PARALLEL_LEVEL"
    env = [{jobs, System.get_env(jobs, "#{System.schedulers_online()}")} | hook]

    case System.cmd(program, args, into: IO.stream(), stderr_to_stdout: true, env: env) do
      {_, 0} -> :ok
      {_, status} -> failed("#{name} ended with status #{status}, and above is what it said")
    end
  end

  defp failed(reason) do
    Mix.raise("""
    TDLib isn't built: #{reason}

    It takes these packages:

        Debian, Ubuntu: apt-get install git cmake make g++ gperf libssl-dev zlib1g-dev
        Alpine:         apk add git cmake make g++ gperf openssl-dev zlib-dev linux-headers
        Mac:            brew install cmake gperf openssl

    If the compiler was killed, the memory was too small. Less at a time needs less of it:
    CMAKE_BUILD_PARALLEL_LEVEL=1 mix compile

    The next mix compile goes on from here.
    """)
  end

  defp copy(from, to) do
    File.cp!(from, new(to))
    File.rename!(new(to), to)
  end

  # What is written there takes its place in one step. Another mix, that of the editor for
  # example, may be at it too, and an app may be running the one that is there.
  defp new(path), do: "#{path}.#{System.pid()}"
end
