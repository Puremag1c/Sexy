defmodule ManyBots.Letter do
  @moduledoc "A message in the chat of an owner, and whose it is: the way back for the answer."
  use Ecto.Schema

  @primary_key false
  schema "letters" do
    field :bot_id, :integer, primary_key: true
    field :message_id, :integer, primary_key: true
    field :chat_id, :integer
  end
end
