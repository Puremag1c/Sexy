defmodule ManyBots.CustomerBot do
  @moduledoc "A bot that somebody has connected. Its id is the number in front of its token."
  use Ecto.Schema

  @primary_key {:id, :integer, autogenerate: false}
  schema "customer_bots" do
    field :token, :string, redact: true
    field :username, :string
    field :owner_id, :integer
  end
end
