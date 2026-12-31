defmodule ManyBots.Admin do
  @moduledoc "The bot that takes the tokens of the others."
  @behaviour Sexy.Bot.Session

  import Sexy.Utils.Bot, only: [parse_command_and_query: 1, escape_html: 1]

  alias ManyBots.{Customers, Screen}

  @impl true
  def get_message_id(chat_id), do: Screen.get(chat_id)

  @impl true
  def on_message_sent(chat_id, message_id, _type, _data), do: Screen.save(chat_id, message_id)

  @impl true
  def handle_command(%{message: %{chat: %{id: chat_id, type: "private"}}}) do
    show_bots(chat_id, "Send me the token of your bot, @BotFather has it.")
  end

  def handle_command(_update), do: :ok

  # A token is a secret, so it doesn't stay in the chat.
  @impl true
  def handle_message(%{message: %{chat: %{id: chat_id, type: "private"}, text: text} = message}) do
    Sexy.Bot.delete_message(chat_id, message.message_id)

    case Customers.connect(chat_id, String.trim(text)) do
      {:ok, name} -> show_bots(chat_id, "Connected. Now open @#{name} and press Start.")
      {:error, why} -> show_bots(chat_id, "It didn't work: #{escape_html(why)}.")
    end
  end

  def handle_message(_update), do: :ok

  @impl true
  def handle_query(%{callback_query: %{id: id, data: data, message: %{chat: %{id: chat_id}}}}) do
    case parse_command_and_query(data) do
      {"disconnect", %{id: bot_id}} -> Customers.disconnect(chat_id, bot_id)
      _ -> :ok
    end

    show_bots(chat_id, "Send me the token of another bot, @BotFather has it.")
    Sexy.Bot.answer_callback(id, "", false)
  end

  @impl true
  def handle_chat_member(_update), do: :ok

  defp show_bots(chat_id, text) do
    buttons =
      for bot <- Customers.of(chat_id) do
        name = if bot.username, do: "@#{bot.username}", else: "#{bot.id}"
        [%{text: "Disconnect #{name}", callback_data: "/disconnect id=#{bot.id}"}]
      end

    Sexy.Bot.send(%{
      chat_id: chat_id,
      text: "<b>What people write to your bot comes to you.</b>\n\n#{text}",
      kb: %{inline_keyboard: buttons}
    })
  end
end
