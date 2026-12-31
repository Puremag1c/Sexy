defmodule ManyBots.Screen do
  @moduledoc """
  Which message is the screen of a chat. A person has the same chat id with every bot, so the
  bot belongs to the key.
  """
  use Ecto.Schema

  alias ManyBots.Repo

  @primary_key false
  schema "screens" do
    field :bot, :string, primary_key: true
    field :chat_id, :integer, primary_key: true
    field :message_id, :integer
  end

  def get(chat_id) do
    case Repo.get_by(__MODULE__, bot: bot(), chat_id: chat_id) do
      nil -> nil
      screen -> screen.message_id
    end
  end

  def save(chat_id, message_id) do
    Repo.insert!(%__MODULE__{bot: bot(), chat_id: chat_id, message_id: message_id},
      on_conflict: {:replace, [:message_id]},
      conflict_target: [:bot, :chat_id]
    )
  end

  defp bot, do: to_string(Sexy.Bot.current_bot())
end
