defmodule StarsShop.Shop do
  @moduledoc "What is sold, and who has paid for it."
  import Ecto.Query

  alias StarsShop.{Purchase, Repo}

  # A table in a real shop. The text is what people pay for.
  @recipes %{
    1 => %{
      title: "Flat white",
      price: 10,
      text: "18 g of coffee, 36 g in the cup, 120 ml of milk."
    },
    2 => %{
      title: "Cold brew",
      price: 15,
      text: "80 g of coarse coffee, 1 l of cold water, 16 hours."
    }
  }

  def recipes, do: Enum.sort(@recipes)
  def recipe(id), do: @recipes[id]

  def bought?(user_id, recipe_id) do
    Repo.exists?(
      from p in Purchase,
        where: p.user_id == ^user_id and p.recipe_id == ^recipe_id and not p.refunded
    )
  end

  @doc "May this payment go through? If not, the buyer reads why."
  def check(user_id, recipe_id, stars) do
    case recipe(recipe_id) do
      nil -> {:error, "This recipe is not sold any more."}
      %{price: price} when price != stars -> {:error, "The price has changed, open it again."}
      _ -> if bought?(user_id, recipe_id), do: {:error, "You have this one already."}, else: :ok
    end
  end

  @doc """
  Saves a payment, once. After a crash of the server Telegram may bring the same payment again,
  and the unique index on `charge_id` lets it in one time only.
  """
  def save(user_id, recipe_id, payment) do
    purchase = %{
      charge_id: payment.telegram_payment_charge_id,
      user_id: user_id,
      recipe_id: recipe_id,
      stars: payment.total_amount
    }

    case Repo.insert_all(Purchase, [purchase], on_conflict: :nothing, conflict_target: :charge_id) do
      {1, _} -> :new
      {0, _} -> :known
    end
  end

  @doc "Gives the stars back and takes the recipe away. For the console."
  def refund(charge_id) do
    purchase = Repo.get_by!(Purchase, charge_id: charge_id)

    with %{ok: true} <- Sexy.Bot.refund_star_payment(purchase.user_id, charge_id) do
      Repo.update!(Ecto.Changeset.change(purchase, refunded: true))
      :ok
    end
  end
end
