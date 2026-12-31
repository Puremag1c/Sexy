defmodule StarsShop.Screen do
  @moduledoc "Which message is the screen of a chat. Sexy deletes it when the next one is there."
  use Ecto.Schema

  alias StarsShop.Repo

  @primary_key {:chat_id, :integer, autogenerate: false}
  schema "screens" do
    field :message_id, :integer
  end

  def get(chat_id) do
    case Repo.get(__MODULE__, chat_id) do
      nil -> nil
      screen -> screen.message_id
    end
  end

  def save(chat_id, message_id) do
    Repo.insert!(%__MODULE__{chat_id: chat_id, message_id: message_id},
      on_conflict: {:replace, [:message_id]},
      conflict_target: :chat_id
    )
  end
end
