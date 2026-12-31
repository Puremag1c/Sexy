# A shop on Telegram Stars

A bot that sells recipes for Telegram Stars, written with
[Sexy](https://hexdocs.pm/sexy), the Telegram framework for Elixir. A payment that arrives twice is
one purchase, a refund is one call, and the whole shop is one message that changes.

## Run it

[@BotFather](https://t.me/BotFather) gives you a token. Stars need no payment provider.

```sh
mix deps.get
BOT_TOKEN=123456:ABC-DEF mix run --no-halt
```

`mix test` needs no token: a stand-in answers instead of Telegram.

## The invoice

Stars are the currency `"XTR"`, with one price in the list. `amount: 10` is ten stars. The payload
comes back with the payment and says what it is for.

```elixir
# lib/stars_shop/bot.ex
defp send_invoice(chat_id, id) do
  recipe = Shop.recipe(id)
  price = [%{label: recipe.title, amount: recipe.price}]
  payload = "/recipe id=#{id}"
  Sexy.Bot.send_invoice(chat_id, recipe.title, "The recipe, to keep", payload, "XTR", price)
end
```

## The last check before the payment

Telegram asks before it takes the stars and waits 10 seconds. Answer in every case, a refusal with
the reason that the buyer reads. Hand over nothing here: no star has been taken yet.

```elixir
# lib/stars_shop/bot.ex
def handle_pre_checkout(%{pre_checkout_query: query}) do
  {"recipe", %{id: recipe_id}} = parse_command_and_query(query.invoice_payload)

  case Shop.check(query.from.id, recipe_id, query.total_amount) do
    :ok -> Sexy.Bot.answer_pre_checkout(query.id)
    {:error, why} -> Sexy.Bot.answer_pre_checkout(query.id, error: why)
  end
end
```

## The payment

If the server crashes in the middle of a payment, Telegram brings it again. So the database decides
whether it is new: `charge_id` has a unique index, and a known one is left alone.

```elixir
# lib/stars_shop/shop.ex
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
```

Save first, then show. The recipe is shown both times, because its message may be what the crash
has cut off:

```elixir
# lib/stars_shop/bot.ex
def handle_successful_payment(%{message: %{chat: %{id: chat_id}, from: user} = message}) do
  payment = message.successful_payment
  {"recipe", %{id: recipe_id}} = parse_command_and_query(payment.invoice_payload)

  Shop.save(user.id, recipe_id, payment)
  show_recipe(chat_id, user, recipe_id)
end
```

If a payment adds to a balance, do that in the same transaction, and only for `:new`.

## A refund

From the console of the running app, `StarsShop.Shop.refund("the charge id")`. Telegram wants every
shop to answer the command `/paysupport`, and this one does.

```elixir
# lib/stars_shop/shop.ex
def refund(charge_id) do
  purchase = Repo.get_by!(Purchase, charge_id: charge_id)

  with %{ok: true} <- Sexy.Bot.refund_star_payment(purchase.user_id, charge_id) do
    Repo.update!(Ecto.Changeset.change(purchase, refunded: true))
    :ok
  end
end
```
