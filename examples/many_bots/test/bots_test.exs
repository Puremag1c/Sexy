defmodule ManyBots.BotsTest do
  use ExUnit.Case

  alias ManyBots.{Admin, CustomerBot, Customers, Feedback, Repo}

  @owner 1
  @visitor 5

  # A stand-in for Telegram: tells the test which bot was asked for what.
  setup do
    Repo.delete_all(CustomerBot)
    test = self()
    telegram = Bypass.open()

    Bypass.stub(telegram, :any, :any, fn conn ->
      ["bot" <> token, method] = conn.path_info
      {:ok, body, conn} = Plug.Conn.read_body(conn)
      body = if body == "", do: %{}, else: Jason.decode!(body, keys: :atoms)
      if method != "getUpdates", do: send(test, {token, method, body})
      {status, answer} = answer(token, method, body)
      Plug.Conn.resp(conn, status, Jason.encode!(answer))
    end)

    url = "http://localhost:#{telegram.port}"
    Application.put_env(:many_bots, :bot_options, api_url: url)
    start_supervised!({Sexy.Bot, name: :admin, token: "2:admin", session: Admin, api_url: url})
    start_supervised!(Sexy.Bots)
    :ok
  end

  defp answer("9:revoked", _, _),
    do: {401, %{ok: false, error_code: 401, description: "Unauthorized"}}

  defp answer("4:unstarted", "forwardMessage", _),
    do: {403, %{ok: false, error_code: 403, description: "Forbidden: bot can't initiate ..."}}

  defp answer(_, "getUpdates", _), do: {200, %{ok: true, result: []}}
  defp answer(_, "getMe", _), do: {200, %{ok: true, result: %{username: "tea_bot"}}}
  defp answer(_, _, _), do: {200, %{ok: true, result: %{message_id: 70}}}

  test "what people write goes to the owner, and the answer goes back, by the same bot" do
    send_token(@owner, "3:tea")
    assert_received {"2:admin", "deleteMessage", %{chat_id: @owner, message_id: 10}}
    assert_received {"2:admin", "sendMessage", %{chat_id: @owner, text: text}}
    assert text =~ "Connected. Now open @tea_bot"

    write(3, @visitor, %{message_id: 20, text: "Is there green tea?"})
    assert_received {"3:tea", "forwardMessage", %{chat_id: @owner, from_chat_id: @visitor}}

    write(3, @owner, %{message_id: 71, text: "Yes", reply_to_message: %{message_id: 70}})
    assert_received {"3:tea", "copyMessage", %{chat_id: @visitor, message_id: 71}}

    write(3, @owner, %{message_id: 72, text: "And white"})
    assert_received {"3:tea", "sendMessage", %{chat_id: @owner, text: "Reply to a message" <> _}}
  end

  test "a token that Telegram refuses is not kept, and neither is one that is none" do
    send_token(@owner, "9:revoked")
    assert_received {"2:admin", "sendMessage", %{text: text}}
    assert text =~ "It didn't work: Unauthorized."
    assert Customers.connect(@owner, "hello") == {:error, "this is not a token"}
    assert Customers.connect(@owner, "2:admin") == {:error, "this bot runs already"}
    assert {Repo.all(CustomerBot), Sexy.Bot.list()} == {[], [:admin]}
  end

  test "an owner who hasn't started the bot hears of it from the admin" do
    {:ok, _} = Customers.connect(@owner, "4:unstarted")
    write(4, @visitor, %{message_id: 20, text: "Hello?"})
    assert_received {"4:unstarted", "sendMessage", %{chat_id: @visitor, text: "This didn't" <> _}}
    assert_received {"2:admin", "sendMessage", %{chat_id: @owner, text: "Somebody writes" <> _}}
  end

  test "a start opens the bots again" do
    {:ok, _} = Customers.connect(@owner, "3:tea")
    stop_supervised!(Sexy.Bots)
    assert Sexy.Bot.list() == [:admin]
    start_supervised!(Sexy.Bots)
    Customers.open_all()
    assert Enum.sort(Sexy.Bot.list()) == [3, :admin]
  end

  test "only the owner disconnects a bot" do
    {:ok, _} = Customers.connect(@owner, "3:tea")
    press(@visitor, "/disconnect id=3")
    assert 3 in Sexy.Bot.list()
    press(@owner, "/disconnect id=3")
    assert {Repo.all(CustomerBot), Sexy.Bot.list()} == {[], [:admin]}
  end

  defp send_token(chat_id, token) do
    message = %{chat: %{id: chat_id, type: "private"}, message_id: 10, text: token}
    Sexy.Bot.with_bot(:admin, fn -> Admin.handle_message(%{message: message}) end)
  end

  defp write(bot, chat_id, message) do
    message = Map.put(message, :chat, %{id: chat_id, type: "private"})
    Sexy.Bot.with_bot(bot, fn -> Feedback.handle_message(%{message: message}) end)
  end

  defp press(chat_id, data) do
    query = %{id: "q", data: data, message: %{message_id: 1, chat: %{id: chat_id}}}
    Sexy.Bot.with_bot(:admin, fn -> Admin.handle_query(%{callback_query: query}) end)
  end
end
