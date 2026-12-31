defmodule StarsShop.Purchase do
  @moduledoc "A payment that has come through."
  use Ecto.Schema

  schema "purchases" do
    field :charge_id, :string
    field :user_id, :integer
    field :recipe_id, :integer
    field :stars, :integer
    field :refunded, :boolean, default: false
  end
end
