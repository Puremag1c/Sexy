defmodule Sexy.TDL.BinaryTest do
  # Resolution order and target detection only — the actual download is
  # exercised by `mix sexy.tdl.install` in CI, not unit tests (network).
  use ExUnit.Case, async: false

  alias Sexy.TDL.Binary

  setup do
    saved = Application.get_env(:sexy, :tdlib_binary)

    on_exit(fn ->
      System.delete_env("SEXY_TDLIB_PATH")

      if saved,
        do: Application.put_env(:sexy, :tdlib_binary, saved),
        else: Application.delete_env(:sexy, :tdlib_binary)
    end)

    :ok
  end

  test "target maps this machine to a known release target" do
    assert Binary.target() in ~w(linux-x64 linux-x64-musl linux-arm64 linux-arm64-musl macos-arm64 macos-x64 windows-x64)
  end

  test "configured :tdlib_binary is authoritative and skips install work" do
    Application.put_env(:sexy, :tdlib_binary, "/bin/cat")
    assert Binary.resolve!() == "/bin/cat"
    assert Binary.ensure_installed() == :ok
  end

  test "SEXY_TDLIB_PATH wins when config is absent" do
    Application.delete_env(:sexy, :tdlib_binary)
    System.put_env("SEXY_TDLIB_PATH", "/bin/echo")
    assert Binary.resolve!() == "/bin/echo"
    assert Binary.ensure_installed() == :ok
  end

  test "find/0 says whether the program is there, a configured path included" do
    Application.put_env(:sexy, :tdlib_binary, "/bin/cat")
    assert Binary.find() == {:ok, "/bin/cat"}
    Application.put_env(:sexy, :tdlib_binary, "/nonexistent/tdlib_json_cli")
    assert Binary.find() == :error
  end

  @tag :tmp_dir
  test "a configured path that leads to no program is an error at the start", %{tmp_dir: tmp} do
    not_executable = Path.join(tmp, "tdlib_json_cli")
    File.write!(not_executable, "#!/bin/sh")

    for path <- ["/nonexistent/tdlib_json_cli", not_executable, tmp] do
      Application.put_env(:sexy, :tdlib_binary, path)
      assert {:error, message} = Binary.ensure_installed()
      assert message =~ path
      assert message =~ ":tdlib_binary"
      assert Binary.find() == :error
    end
  end

  # As under systemd or in a container. The VM of the tests has got its home at its start.
  test "without a home it says what to do" do
    paths = Enum.flat_map(:code.get_path(), &["-pa", to_string(&1)])
    ask = "Sexy.TDL.Binary.ensure_installed() |> inspect() |> IO.puts()"
    none = for name <- ~w(HOME XDG_CACHE_HOME SEXY_TDLIB_PATH), do: {name, nil}

    {said, 0} =
      System.cmd("elixir", paths ++ ["-e", ask], env: none, stderr_to_stdout: true)

    assert said =~ "{:error,"
    assert said =~ "HOME"
    assert said =~ "--to"
  end

  describe "the cache" do
    setup do
      home = Path.join(System.tmp_dir!(), "sexy_cache_#{System.unique_integer([:positive])}")
      File.mkdir_p!(home)
      real = Binary.find()

      saved =
        Map.new(~w(HOME XDG_CACHE_HOME HTTPS_PROXY https_proxy), &{&1, System.get_env(&1)})

      System.put_env(%{"HOME" => home, "XDG_CACHE_HOME" => Path.join(home, ".cache")})
      Application.delete_env(:sexy, :tdlib_binary)

      on_exit(fn ->
        System.put_env(saved)
        File.rm_rf!(home)
      end)

      manifest = Binary.manifest()
      %{"sha256" => sha} = manifest["targets"][Binary.target()]
      dir = :filename.basedir(:user_cache, "sexy") |> to_string()
      assert String.starts_with?(dir, home)
      File.mkdir_p!(dir)
      old_name = Path.join(dir, "tdlib_json_cli-#{manifest["tdlib_version"]}-#{Binary.target()}")
      %{old_name: old_name, sha: sha, real: real}
    end

    # TDLib keeps its version through many builds, and the types fit only one of them.
    test "another build of the same TDLib version is not taken", %{old_name: old, sha: sha} do
      File.write!(old, "another build")
      assert Binary.find() == :error

      this = old <> "-" <> String.slice(sha, 0, 12)
      File.write!(this, "this build")
      File.chmod!(this, 0o755)
      assert {:ok, path} = Binary.find()
      assert File.read!(path) == "this build"
    end

    test "a damaged file is downloaded again, through HTTPS_PROXY if there is one",
         %{old_name: old, sha: sha} do
      damaged = old <> "-" <> String.slice(sha, 0, 12)
      File.write!(damaged, "half of the prog")
      File.chmod!(damaged, 0o755)
      System.put_env("HTTPS_PROXY", "http://me:secret@127.0.0.1:#{refusing_proxy()}")

      assert {:error, message} = Binary.ensure_installed()
      assert message =~ "download failed"
      refute message =~ "secret"
      assert_received {:asked, request}
      assert request =~ "CONNECT github.com:443 "
      assert String.downcase(request) =~ "proxy-authorization: basic "
      assert request =~ Base.encode64("me:secret")
      # Nothing half done stays behind.
      assert File.ls!(Path.dirname(old)) == [Path.basename(damaged)]
    end

    # GitHub has such moments, and an image that is being built would fail with it.
    test "a server that fails for a moment is asked again" do
      System.put_env("HTTPS_PROXY", "127.0.0.1:#{refusing_proxy("502 Bad Gateway")}")
      assert {:error, message} = Binary.ensure_installed()
      assert message =~ "502"
      for _ <- 1..3, do: assert_received({:asked, "CONNECT github.com:443 " <> _})
      refute_received {:asked, _}
    end

    test "a folder that can't be written is an answer, not a crash", %{old_name: old} do
      home = System.get_env("HOME")
      File.write!(Path.join(home, "file"), "")

      System.put_env(%{
        "HOME" => Path.join(home, "file"),
        "XDG_CACHE_HOME" => Path.join(home, "file/.cache")
      })

      assert {:error, message} = Binary.ensure_installed()
      assert message =~ "can't be written"
      assert message =~ "--to"
      assert File.ls!(Path.dirname(old)) == []
    end

    @tag :tdlib
    test "a damaged file is replaced", %{old_name: old, sha: sha, real: {:ok, real}} do
      damaged = old <> "-" <> String.slice(sha, 0, 12)
      File.write!(damaged, "half of the prog")
      File.cp!(real, old)

      assert Binary.ensure_installed() == :ok
      assert File.stat!(damaged).size == File.stat!(real).size
    end

    @tag :tdlib
    test "mix sexy.tdl.install --to PATH brings it to where an image wants it",
         %{old_name: old, real: {:ok, real}} do
      File.cp!(real, old)
      wanted = Path.join(System.get_env("HOME"), "opt/tdlib_json_cli")
      # In an image this names the very file that isn't there yet.
      System.put_env("SEXY_TDLIB_PATH", wanted)

      ExUnit.CaptureIO.capture_io(fn ->
        Mix.Tasks.Sexy.Tdl.Install.run(["--to", wanted])
      end)

      assert Binary.ensure_installed() == :ok
      assert Binary.resolve!() == wanted
      assert File.stat!(wanted).size == File.stat!(real).size
    end

    # Notes what it is asked for, and refuses.
    defp refusing_proxy(answer \\ "403 Forbidden") do
      {:ok, listener} = :gen_tcp.listen(0, [:binary, active: false, ip: {127, 0, 0, 1}])
      {:ok, port} = :inet.port(listener)
      test = self()

      spawn_link(fn ->
        for _ <- Stream.cycle([:ok]) do
          {:ok, socket} = :gen_tcp.accept(listener)
          {:ok, request} = :gen_tcp.recv(socket, 0)
          send(test, {:asked, request})
          :gen_tcp.send(socket, "HTTP/1.1 #{answer}\r\ncontent-length: 0\r\n\r\n")
          :gen_tcp.close(socket)
        end
      end)

      port
    end

    @tag :tdlib
    test "the file of an earlier Sexy is taken over without the network",
         %{old_name: old, real: real} do
      assert {:ok, real} = real
      File.cp!(real, old)
      assert Binary.find() == :error

      log = ExUnit.CaptureLog.capture_log(fn -> assert Binary.ensure_installed() == :ok end)
      refute log =~ "downloading"
      assert {:ok, path} = Binary.find()
      assert path != old
      assert File.stat!(path).mode |> Bitwise.band(0o111) != 0
    end
  end

  # A Dockerfile runs the task while it builds, long before the server's variables are there.
  @tag :tmp_dir
  test "mix sexy.tdl.install doesn't read config/runtime.exs", %{tmp_dir: tmp} do
    File.mkdir_p!(Path.join(tmp, "config"))
    File.write!(Path.join(tmp, "config/runtime.exs"), ~s(raise "DATABASE_URL is missing"))

    File.write!(Path.join(tmp, "mix.exs"), """
    defmodule InstallInAnImage.MixProject do
      use Mix.Project
      def project, do: [app: :install_in_an_image, version: "1.0.0"]
    end
    """)

    System.put_env("SEXY_TDLIB_PATH", "/bin/cat")
    install = fn _ -> Mix.Tasks.Sexy.Tdl.Install.run([]) end

    said =
      ExUnit.CaptureIO.capture_io(fn ->
        Mix.Project.in_project(:install_in_an_image, tmp, install)
      end)

    assert said =~ "ready: /bin/cat"
  end

  test "manifest pins version, commit, and per-target checksums" do
    manifest = Binary.manifest()

    assert manifest["tdlib_version"] =~ ~r/^\d+\.\d+\.\d+$/
    assert manifest["tdlib_commit"] =~ ~r/^[0-9a-f]{40}$/
    assert manifest["release_url"] =~ ~r{^https://}

    assert %{"asset" => asset, "sha256" => sha} = manifest["targets"]["linux-x64"]
    assert asset =~ manifest["tdlib_version"]
    assert sha =~ ~r/^[0-9a-f]{64}$/
  end
end
