defmodule ManyBots.Feedback do
  @moduledoc """
  What the bots of the customers do: people write to the bot, its owner gets it and answers.

  One module for all of them, `Sexy.Bot.current_bot/0` says whose update it is.
  """
  @behaviour Sexy.Bot.Session

  alias ManyBots.{Customers, Letter, Repo, Screen}

  @impl true
  def get_message_id(chat_id), do: Screen.get(chat_id)

  @impl true
  def on_message_sent(chat_id, message_id, _type, _data), do: Screen.save(chat_id, message_id)

  @impl true
  def handle_command(%{message: %{chat: %{id: chat_id}}}) do
    Sexy.Bot.send(%{chat_id: chat_id, text: "Write here, and you get an answer."})
  end

  @impl true
  def handle_message(%{message: %{chat: %{id: chat_id, type: "private"}} = message}) do
    bot = Customers.get(Sexy.Bot.current_bot())
    if chat_id == bot.owner_id, do: answer(bot, message), else: pass_on(bot, message)
  end

  def handle_message(_update), do: :ok

  @impl true
  def handle_query(%{callback_query: %{id: id}}), do: Sexy.Bot.answer_callback(id, "", false)

  @impl true
  def handle_chat_member(_update), do: :ok

  defp pass_on(bot, %{chat: %{id: chat_id}, message_id: message_id}) do
    letter = %{chat_id: bot.owner_id, from_chat_id: chat_id, message_id: message_id}

    # Sexy.Bot has no function for this method, and doesn't need one
    case Sexy.Bot.request("forwardMessage", letter) do
      %{ok: true, result: %{message_id: copy}} ->
        Repo.insert!(%Letter{bot_id: bot.id, message_id: copy, chat_id: chat_id})

      %{ok: false} ->
        Sexy.Bot.notify(chat_id, %{text: "This didn't arrive, please try it later."})
        remind(bot)
    end
  end

  # A bot can't write to somebody who hasn't started it, its owner neither. The admin can.
  defp remind(bot) do
    text = "Somebody writes to @#{bot.username}, and it can't reach you. Open it and press Start."
    Sexy.Bot.with_bot(:admin, fn -> Sexy.Bot.notify(bot.owner_id, %{text: text}) end)
  end

  defp answer(bot, %{chat: %{id: chat_id}, message_id: message_id} = message) do
    letter = Repo.get_by(Letter, bot_id: bot.id, message_id: replied_to(message))

    if letter do
      answer = %{chat_id: letter.chat_id, from_chat_id: chat_id, message_id: message_id}
      Sexy.Bot.request("copyMessage", answer)
    else
      Sexy.Bot.notify(chat_id, %{text: "Reply to a message, so that I know who gets this."})
    end
  end

  defp replied_to(%{reply_to_message: %{message_id: id}}), do: id
  defp replied_to(_message), do: 0
end
