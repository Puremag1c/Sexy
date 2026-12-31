defmodule StarsShop.Bot do
  @moduledoc "The screens of the shop, and what a press or a payment does."
  @behaviour Sexy.Bot.Session

  import Sexy.Utils.Bot, only: [parse_command_and_query: 1, escape_html: 1]

  alias StarsShop.{Screen, Shop}

  @impl true
  def get_message_id(chat_id), do: Screen.get(chat_id)

  @impl true
  def on_message_sent(chat_id, message_id, _type, _data), do: Screen.save(chat_id, message_id)

  @impl true
  def handle_command(%{message: %{chat: %{id: chat_id}, from: user, text: text}}) do
    case parse_command_and_query(text) do
      # Telegram asks every shop for this command.
      {"paysupport", _} -> show_support(chat_id)
      _ -> show_home(chat_id, user)
    end
  end

  @impl true
  def handle_query(%{callback_query: %{id: id, data: data, from: user, message: message}}) do
    chat_id = message.chat.id

    case parse_command_and_query(data) do
      {"recipe", %{id: recipe_id}} -> show_recipe(chat_id, user, recipe_id)
      {"buy", %{id: recipe_id}} -> send_invoice(chat_id, recipe_id)
      _ -> show_home(chat_id, user)
    end

    Sexy.Bot.answer_callback(id, "", false)
  end

  # Telegram waits 10 seconds for this. After a refusal no star is taken.
  @impl true
  def handle_pre_checkout(%{pre_checkout_query: query}) do
    {"recipe", %{id: recipe_id}} = parse_command_and_query(query.invoice_payload)

    case Shop.check(query.from.id, recipe_id, query.total_amount) do
      :ok -> Sexy.Bot.answer_pre_checkout(query.id)
      {:error, why} -> Sexy.Bot.answer_pre_checkout(query.id, error: why)
    end
  end

  # The same payment may come twice. It is saved once, and the recipe is shown each time: the
  # first message may be what the crash has cut off.
  @impl true
  def handle_successful_payment(%{message: %{chat: %{id: chat_id}, from: user} = message}) do
    payment = message.successful_payment
    {"recipe", %{id: recipe_id}} = parse_command_and_query(payment.invoice_payload)

    Shop.save(user.id, recipe_id, payment)
    show_recipe(chat_id, user, recipe_id)
  end

  @impl true
  def handle_message(_update), do: :ok

  @impl true
  def handle_chat_member(_update), do: :ok

  defp show_home(chat_id, user) do
    buttons =
      for {id, recipe} <- Shop.recipes() do
        label = if Shop.bought?(user.id, id), do: "✓ #{recipe.title}", else: recipe.title
        [%{text: label, callback_data: "/recipe id=#{id}"}]
      end

    Sexy.Bot.send(%{
      chat_id: chat_id,
      text: "Hello, <b>#{escape_html(user.first_name)}</b>! Which coffee shall it be?",
      kb: %{inline_keyboard: buttons}
    })
  end

  defp show_recipe(chat_id, user, id) do
    recipe = Shop.recipe(id)
    back = [%{text: "Back", callback_data: "/home"}]

    {text, buttons} =
      if Shop.bought?(user.id, id),
        do: {recipe.text, [back]},
        else:
          {"Costs #{recipe.price} ⭐",
           [[%{text: "Buy for #{recipe.price} ⭐", callback_data: "/buy id=#{id}"}], back]}

    Sexy.Bot.send(%{
      chat_id: chat_id,
      text: "<b>#{recipe.title}</b>\n\n#{text}",
      kb: %{inline_keyboard: buttons}
    })
  end

  # The payload comes back with the payment. An invoice can be passed on, so it doesn't say who
  # pays: the payment does.
  defp send_invoice(chat_id, id) do
    recipe = Shop.recipe(id)
    price = [%{label: recipe.title, amount: recipe.price}]
    payload = "/recipe id=#{id}"
    Sexy.Bot.send_invoice(chat_id, recipe.title, "The recipe, to keep", payload, "XTR", price)
  end

  defp show_support(chat_id) do
    Sexy.Bot.send(%{
      chat_id: chat_id,
      text: "Something wrong with a payment? Write to shop@example.com, and we give it back.",
      kb: %{inline_keyboard: [[%{text: "Back", callback_data: "/home"}]]}
    })
  end
end
