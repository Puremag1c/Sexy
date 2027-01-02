defmodule Sexy.TDL.BinaryTest do
  use ExUnit.Case, async: false

  alias Sexy.TDL.Binary

  setup do
    config = Application.get_env(:sexy, :tdlib_binary)
    # The tests with the real program are told by it where that is.
    env = System.get_env("SEXY_TDLIB_PATH")
    Application.delete_env(:sexy, :tdlib_binary)
    System.delete_env("SEXY_TDLIB_PATH")
    # There is one if this Sexy is compiled with tdlib: true, as in CI.
    made = Application.app_dir(:sexy, "priv/tdlib_json_cli")
    File.mkdir_p!(Path.dirname(made))
    there = File.exists?(made)
    if there, do: File.rename!(made, made <> ".aside")

    on_exit(fn ->
      File.rm(made)
      if there, do: File.rename!(made <> ".aside", made)
      System.put_env(%{"SEXY_TDLIB_PATH" => env})

      if config,
        do: Application.put_env(:sexy, :tdlib_binary, config),
        else: Application.delete_env(:sexy, :tdlib_binary)
    end)

    %{made: made}
  end

  test "the config counts most, then SEXY_TDLIB_PATH, then what Sexy has made", %{made: made} do
    File.cp!("/bin/ls", made)
    assert Binary.resolve!() == made
    assert Binary.find() == {:ok, made}
    assert Binary.ensure_installed() == :ok

    System.put_env("SEXY_TDLIB_PATH", "/bin/echo")
    assert Binary.resolve!() == "/bin/echo"
    assert Binary.find() == {:ok, "/bin/echo"}
    assert Binary.ensure_installed() == :ok

    Application.put_env(:sexy, :tdlib_binary, "/bin/cat")
    assert Binary.resolve!() == "/bin/cat"
    assert Binary.find() == {:ok, "/bin/cat"}
    assert Binary.ensure_installed() == :ok
  end

  @tag :tmp_dir
  test "a path that leads to no program is an error at the start", %{tmp_dir: tmp} do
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

  test "without a program Sexy.TDL doesn't start, and says how to get TDLib" do
    Process.flag(:trap_exit, true)
    assert {:error, {%RuntimeError{message: message}, _}} = Sexy.TDL.start_link()
    assert message =~ "config :sexy, tdlib: true" and message =~ "config/config.exs"
    assert message =~ ":tdlib_binary" and message =~ "SEXY_TDLIB_PATH"
    assert message =~ Binary.get_tdlib()
    # A line that Mix has seen changes nothing any more.
    assert message =~ "mix deps.compile sexy --force, once for each MIX_ENV"
    assert_raise RuntimeError, ~r/SEXY_TDLIB_PATH/, &Binary.resolve!/0
    assert Binary.find() == :error
  end

  # A Dockerfile from the times of 1.0 has it.
  test "mix sexy.tdl.install says what to do in its place" do
    error = assert_raise Mix.Error, fn -> Mix.Tasks.Sexy.Tdl.Install.run(["--to", "/opt/x"]) end
    assert error.message =~ Binary.get_tdlib()
  end

  test "the pages that the errors name are there" do
    pages = %{"tdl-quickstart" => "guides/tdl-quickstart.md", "upgrading" => "UPGRADING.md"}
    links = Regex.scan(~r{hexdocs\.pm/sexy/([\w-]+)\.html#([\w-]+)}, Binary.get_tdlib())
    assert length(links) == 2

    for [_, page, anchor] <- links do
      headings =
        for [_, heading] <- Regex.scan(~r/^##+ (.+)$/m, File.read!(pages[page])),
            do: heading |> String.downcase() |> String.replace(" ", "-")

      assert anchor in headings, "#{page} has no heading for ##{anchor}"
    end
  end

  test "manifest/0 names the TDLib that the structs are made from" do
    assert %{"tdlib_version" => version, "tdlib_commit" => commit} = Binary.manifest()
    assert File.read!("guides/tdl-quickstart.md") =~ "made from the schema of TDLib #{version}:"
    assert commit =~ ~r/^[0-9a-f]{40}$/
  end
end
