defmodule Sexy.DocsTest do
  # The api_url of the bot is global.
  use ExUnit.Case, async: false

  test "the README names every public function of Sexy.Bot and Sexy.TDL" do
    readme = File.read!("README.md")

    for {module, not_for_apps} <- [
          {Sexy.Bot, [:child_spec, :init, :start_link]},
          {Sexy.TDL, [:child_spec, :init, :start_link]}
        ],
        {name, _arity} <- module.__info__(:functions),
        name not in not_for_apps do
      assert readme =~ "`#{name}(", "#{inspect(module)}.#{name} is missing in README.md"
    end
  end

  test "the bot of the quick start works as it is written" do
    bot = quick_start_bot()
    test = self()
    bypass = Bypass.open()

    Bypass.expect(bypass, fn conn ->
      {:ok, body, conn} = Plug.Conn.read_body(conn)
      send(test, {List.last(conn.path_info), Jason.decode!(body)})

      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(200, ~s({"ok":true,"result":{"message_id":501}}))
    end)

    :persistent_term.put({Sexy.Bot, :api_url}, "http://localhost:#{bypass.port}")
    :persistent_term.put({Sexy.Bot, :session}, bot)

    on_exit(fn ->
      for key <- [:api_url, :session], do: :persistent_term.erase({Sexy.Bot, key})
    end)

    start_supervised!(bot)

    bot.handle_command(%{message: %{chat: %{id: 7}, text: "/start"}})
    assert_received {"sendMessage", %{"chat_id" => 7, "text" => "<b>Welcome to MyBot!</b>" <> _}}
    refute_received {"deleteMessage", _}

    bot.handle_query(%{
      callback_query: %{id: "q1", message: %{chat: %{id: 7}}, data: "/about"}
    })

    assert_received {"sendMessage", %{"text" => "This bot was built with" <> _}}
    assert_received {"deleteMessage", %{"chat_id" => 7, "message_id" => 501}}
    assert_received {"answerCallbackQuery", %{"callback_query_id" => "q1"}}
  end

  test "the test of the quick start works as it is written" do
    start_supervised!(quick_start_bot())
    on_exit(fn -> :persistent_term.erase({Sexy.Bot, :offset_ref}) end)

    [setup, test] =
      Regex.run(
        ~r/```elixir\nsetup do\n(.*?)\nend\n\ntest "[^\n]*\n(.*?)\nend\n```/s,
        guide(),
        capture: :all_but_first
      )

    {context, _} = Code.eval_string(setup, [], __ENV__)
    Code.eval_string(test, [telegram: context.telegram], __ENV__)
  end

  test "the health check of the quick start works as it is written" do
    [check] =
      Regex.run(~r/```elixir\n(def bot_ok\? do.*?)\n```/s, guide(), capture: :all_but_first)

    [{checker, _}] = Code.compile_string("defmodule Sexy.DocsTest.Check do\n#{check}\nend")

    refute checker.bot_ok?()

    on_exit(fn -> :persistent_term.erase({Sexy.Bot, :offset_ref}) end)
    start_supervised!({Sexy.Bot.Config, token: "x", session: nil})
    refute checker.bot_ok?()
    Sexy.Bot.Updates.failed(:timeout)
    refute checker.bot_ok?()
    Sexy.Bot.Updates.answered()
    assert checker.bot_ok?()
    Sexy.Bot.Updates.failed({:http_status, 409})
    Sexy.Bot.Updates.answered()
    refute checker.bot_ok?()
  end

  # The session, put together from its three blocks.
  defp quick_start_bot do
    code =
      for block <- [
            ~r/# lib\/my_bot\/session\.ex\n(.*?)\n```/s,
            ~r/```elixir\n(  # ── Dispatch ──.*?)\n```/s,
            ~r/```elixir\n(  # ── Screens ──.*?)\n```/s
          ],
          do: Regex.run(block, guide(), capture: :all_but_first)

    # Two tests compile it.
    :code.purge(MyBot.Session)
    :code.delete(MyBot.Session)
    [{bot, _}] = Code.compile_string(Enum.join(code))
    bot
  end

  defp guide, do: File.read!("guides/bot-quickstart.md")
end
