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

  describe "the cache" do
    setup do
      home = Path.join(System.tmp_dir!(), "sexy_cache_#{System.unique_integer([:positive])}")
      File.mkdir_p!(home)
      real = Binary.find()
      saved = Map.new(["HOME", "XDG_CACHE_HOME"], &{&1, System.get_env(&1)})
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

      File.write!(old <> "-" <> String.slice(sha, 0, 12), "this build")
      assert {:ok, path} = Binary.find()
      assert File.read!(path) == "this build"
      assert Binary.ensure_installed() == :ok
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
