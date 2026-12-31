defmodule StarsShop.BotTest do
  use ExUnit.Case

  alias StarsShop.{Bot, Purchase, Repo, Shop}

  @ann %{id: 7, first_name: "Ann <3"}

  # A stand-in for Telegram: says yes to everything and tells the test what it was asked.
  setup do
    Repo.delete_all(Purchase)
    test = self()
    telegram = Bypass.open()

    Bypass.stub(telegram, :any, :any, fn conn ->
      {:ok, body, conn} = Plug.Conn.read_body(conn)
      method = List.last(conn.path_info)
      if method != "getUpdates", do: send(test, {method, Jason.decode!(body, keys: :atoms)})
      result = if method == "getUpdates", do: [], else: %{message_id: 1}
      Plug.Conn.resp(conn, 200, Jason.encode!(%{ok: true, result: result}))
    end)

    start_supervised!(
      {Sexy.Bot, token: "test", session: Bot, api_url: "http://localhost:#{telegram.port}"}
    )

    :ok
  end

  test "a name with a < in it doesn't break the first screen" do
    Bot.handle_command(%{message: %{chat: %{id: 7}, from: @ann, text: "/start"}})
    assert_received {"sendMessage", %{text: "Hello, <b>Ann &lt;3</b>!" <> _}}
  end

  test "a press on Buy sends an invoice in stars" do
    press("/buy id=1")
    assert_received {"sendInvoice", %{currency: "XTR", payload: "/recipe id=1", prices: [price]}}
    assert price == %{label: "Flat white", amount: 10}
    assert_received {"answerCallbackQuery", _}
  end

  test "a payment that comes twice is one purchase, and the recipe is shown both times" do
    for _ <- 1..2, do: pay("charge-1")
    assert [%{charge_id: "charge-1", user_id: 7, recipe_id: 1, stars: 10}] = Repo.all(Purchase)
    assert_received {"sendMessage", %{text: "<b>Flat white</b>\n\n18 g" <> _}}
    assert_received {"sendMessage", %{text: "<b>Flat white</b>\n\n18 g" <> _}}
  end

  test "what is bought already, or has another price now, is refused before a star is taken" do
    check(10)
    assert_received {"answerPreCheckoutQuery", %{ok: true}}
    check(9)
    assert_received {"answerPreCheckoutQuery", %{ok: false, error_message: "The price" <> _}}
    pay("charge-1")
    check(10)
    assert_received {"answerPreCheckoutQuery", %{ok: false, error_message: "You have" <> _}}
  end

  test "a refund takes the recipe away, and the payment stays known" do
    pay("charge-1")
    assert Shop.refund("charge-1") == :ok
    assert_received {"refundStarPayment", %{user_id: 7, telegram_payment_charge_id: "charge-1"}}
    refute Shop.bought?(7, 1)
    pay("charge-1")
    refute Shop.bought?(7, 1)
  end

  defp press(data) do
    message = %{message_id: 1, chat: %{id: 7}}
    Bot.handle_query(%{callback_query: %{id: "q", data: data, from: @ann, message: message}})
  end

  defp check(stars) do
    query = %{id: "c", from: @ann, invoice_payload: "/recipe id=1", total_amount: stars}
    Bot.handle_pre_checkout(%{pre_checkout_query: query})
  end

  defp pay(charge_id) do
    payment = %{
      telegram_payment_charge_id: charge_id,
      invoice_payload: "/recipe id=1",
      total_amount: 10
    }

    Bot.handle_successful_payment(%{
      message: %{chat: %{id: 7}, from: @ann, successful_payment: payment}
    })
  end
end
