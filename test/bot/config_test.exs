defmodule Sexy.Bot.ConfigTest do
  use ExUnit.Case, async: false

  alias Sexy.Bot.Config

  @keys [:api_url, :file_url, :session, :offset_ref]

  setup do
    on_exit(fn -> for k <- @keys, do: :persistent_term.erase({Sexy.Bot, k}) end)
    :ok
  end

  test "writes api_url/session/offset_ref on start, erases api_url/session on stop" do
    start_supervised!({Config, token: "abc", session: MyApp.FakeSession})

    assert :persistent_term.get({Sexy.Bot, :api_url}) == "https://api.telegram.org/botabc"
    assert :persistent_term.get({Sexy.Bot, :session}) == MyApp.FakeSession
    assert :atomics.get(:persistent_term.get({Sexy.Bot, :offset_ref}), 1) == 0

    stop_supervised!(Config)

    # a stopped bot must not keep sending with the stale token/session
    assert :persistent_term.get({Sexy.Bot, :api_url}, :gone) == :gone
    assert :persistent_term.get({Sexy.Bot, :session}, :gone) == :gone

    # The bot ends with this process too, unless it has failed.
    {:ok, config} = Config.start_link(token: "abc", session: MyApp.FakeSession)
    GenServer.stop(config)
    assert :persistent_term.get({Sexy.Bot, :api_url}, :gone) == :gone
  end

  test "a bot with a name that has stopped has no token any more, at once" do
    {:ok, config} = Config.start_link(name: :shop, token: "1:a", session: M)
    api_url = fn -> Config.work_for(:shop, fn -> Config.get(:api_url) end) end
    assert api_url.() == "https://api.telegram.org/bot1:a"

    # The registry of the names hears of it a moment later than this process.
    [{_, part, _, _}] = Supervisor.which_children(Sexy.Bot.Registry)
    :sys.suspend(part)
    GenServer.stop(config)
    assert_raise ArgumentError, api_url
    :sys.resume(part)
  end

  test "api_url: another Bot API server for the calls and for the files" do
    start_supervised!({Config, token: "1:a", session: M})
    assert :persistent_term.get({Sexy.Bot, :file_url}) == "https://api.telegram.org/file/bot1:a"
    stop_supervised!(Config)
    assert :persistent_term.get({Sexy.Bot, :file_url}, :gone) == :gone

    start_supervised!({Config, token: "1:a", session: M, api_url: "http://localhost:8081/tg/"})
    assert :persistent_term.get({Sexy.Bot, :api_url}) == "http://localhost:8081/tg/bot1:a"
    assert :persistent_term.get({Sexy.Bot, :file_url}) == "http://localhost:8081/tg/file/bot1:a"
  end

  test "an api_url that is no address stops the start, and the token isn't shown" do
    # nil: a test that forgot its stand-in must not talk to the real Telegram.
    for url <- [
          nil,
          "",
          "localhost:8081",
          "api.telegram.org/bot1:secret",
          "ftp://host",
          "http://"
        ] do
      error =
        assert_raise ArgumentError, fn ->
          Sexy.Bot.start_link(token: "1:secret", session: __MODULE__, api_url: url)
        end

      assert error.message =~ ":api_url"
      refute error.message =~ "secret"
    end
  end

  test "offset_ref survives a bot restart (reused, not recreated)" do
    start_supervised!({Config, token: "a", session: M})
    ref = :persistent_term.get({Sexy.Bot, :offset_ref})
    :atomics.put(ref, 1, 42)
    stop_supervised!(Config)

    start_supervised!({Config, token: "a", session: M})
    # same ref, offset preserved across the restart
    assert :persistent_term.get({Sexy.Bot, :offset_ref}) == ref
    assert :atomics.get(ref, 1) == 42
    stop_supervised!(Config)

    # Another bot: from there it would confirm updates that nobody has seen.
    start_supervised!({Config, token: "b", session: M})
    assert Sexy.Bot.Updates.offset() == 0
  end

  # The registry of the names has failed between the two. All the rest of such a bot would
  # find each other, and nobody the bot.
  test "doesn't start for a bot whose supervisor has lost its name" do
    Process.flag(:trap_exit, true)
    opts = [name: :shop, token: "1:a", session: M]

    assert Config.start_link([supervisor: self()] ++ opts) == {:error, {:shutdown, :forgotten}}

    {:ok, _} = Registry.register(Sexy.Bot.Registry, {:shop, Sexy.Bot}, nil)
    assert {:ok, config} = Config.start_link([supervisor: self()] ++ opts)
    GenServer.stop(config)
  end
end
