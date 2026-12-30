defmodule Sexy.BotTest do
  use ExUnit.Case, async: true

  # Boot-time validation: bad config must crash at start_link, not run a
  # silently-dead bot. All three raise before any process is started.

  test "raises on a nil token (unset env var)" do
    assert_raise ArgumentError, ~r/token/, fn ->
      Sexy.Bot.start_link(token: nil, session: Sexy.Bot.Session)
    end
  end

  test "raises on an empty token" do
    assert_raise ArgumentError, ~r/token/, fn ->
      Sexy.Bot.start_link(token: "", session: Sexy.Bot.Session)
    end
  end

  test "raises on an unloadable session module" do
    assert_raise ArgumentError, fn ->
      Sexy.Bot.start_link(token: "abc", session: NoSuchSessionModuleXYZ)
    end
  end

  test "raises when :token is missing entirely" do
    assert_raise KeyError, fn -> Sexy.Bot.start_link(session: Sexy.Bot.Session) end
  end

  test "raises on an option it does not know" do
    error =
      assert_raise ArgumentError, ~r/sesion/, fn ->
        Sexy.Bot.start_link(token: "1:secret", session: Sexy.Bot.Session, sesion: X)
      end

    refute error.message =~ "secret"

    # Before anything is sent: there is no server here at all.
    for call <- [
          fn -> Sexy.Bot.notify(1, %{text: "x"}, dissmis_text: "Close") end,
          fn -> Sexy.Bot.send(Sexy.Bot.build(%{chat_id: 1}), update_mdi: false) end,
          fn -> Sexy.Bot.send([], update_mdi: false) end,
          fn -> Sexy.Bot.delete_message(1, 2, afer: 5) end
        ] do
      assert_raise ArgumentError, ~r/dissmis_text|update_mdi|afer/, call
    end
  end

  # The error of a start that fails goes to the log, with the arguments of the call that raised.
  test "no mistake at the start shows the token" do
    token = "1:secret"

    for start <- [
          fn -> Sexy.Bot.start_link(token: token) end,
          fn -> Sexy.Bot.start_link(token: to_charlist(token), session: Sexy.Bot.Session) end,
          fn -> Sexy.Bot.start_link(token: [token], session: Sexy.Bot.Session) end,
          fn -> Sexy.Bot.start_link(%{token: token, session: Sexy.Bot.Session}) end,
          fn -> Sexy.Bot.child_spec(%{token: token, session: Sexy.Bot.Session}) end,
          fn -> Sexy.Bot.open(%{token: token, session: Sexy.Bot.Session}) end
        ] do
      text =
        try do
          start.()
          flunk("it has started")
        rescue
          error in [ArgumentError, KeyError, FunctionClauseError] ->
            {error, stacktrace} = Exception.blame(:error, error, __STACKTRACE__)
            Exception.format(:error, error, stacktrace)
        end

      refute text =~ "secret"
    end
  end

  # A supervisor writes the arguments of a child that has died into the log.
  test "the token isn't in the child spec for all to read" do
    # One of the wrong type is a token too, and stands there until the start has refused it.
    for token <- ["1:secret", ~c"1:secret", ["1:secret"]] do
      spec = Sexy.Bot.child_spec(token: token, session: Sexy.Bot.Session)
      refute inspect(spec, limit: :infinity) =~ "secret"
      assert %{start: {Sexy.Bot, :start_link, [opts]}} = spec
      assert Sexy.Bot.Config.reveal(opts[:token]) == token
    end

    {:ok, {_, children}} = Sexy.Bot.init(token: "1:secret", session: Sexy.Bot.Session)
    refute inspect(children, limit: :infinity) =~ "secret"
  end

  test "supervision tree wires Config, TaskSupervisor, Dispatchers and Poller" do
    {:ok, {_flags, children}} = Sexy.Bot.init(token: "x", session: Sexy.Bot.Session)
    ids = Enum.map(children, fn spec -> Supervisor.child_spec(spec, []).id end)

    assert Sexy.Bot.Config in ids
    assert Sexy.Bot.TaskSupervisor in ids
    assert Sexy.Bot.Dispatchers in ids
    assert Sexy.Bot.Poller in ids
  end
end
