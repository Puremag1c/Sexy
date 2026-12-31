# Many bots in one app

People connect bots of their own, and one Elixir app runs them all, with
[Sexy](https://hexdocs.pm/sexy), the Telegram framework for Elixir. What somebody writes to such a
bot goes to its owner, and the owner's reply goes back.

## Run it

[@BotFather](https://t.me/BotFather) gives you a token for the admin bot, and later one for each bot
that you connect.

```sh
mix deps.get
BOT_TOKEN=123456:ABC-DEF mix run --no-halt
```

Send the admin bot the token of another bot. `mix test` needs no token: a stand-in answers instead
of Telegram.

## Bots in the supervision tree

The admin bot is known beforehand. `Sexy.Bots` is the place for those that are opened while the app
runs. Sexy doesn't remember them, so a task opens them at each start.

```elixir
# lib/many_bots/application.ex
[
  # Known beforehand
  {Sexy.Bot, name: :admin, token: token, session: ManyBots.Admin},
  # The place for those that are opened while the app runs
  Sexy.Bots,
  # Sexy doesn't remember them, so each start opens them
  {Task, &ManyBots.Customers.open_all/0}
]
```

## Connect a bot while the app runs

Open the bot with its token, then let it ask Telegram who it is. A token that Telegram refuses is
closed and forgotten again.

```elixir
# lib/many_bots/customers.ex
defp try_token(bot) do
  with {:ok, id} <- open(bot),
       %{ok: true, result: %{username: username}} <-
         Sexy.Bot.with_bot(id, &Sexy.Bot.get_me/0) do
    Repo.update_all(from(b in CustomerBot, where: b.id == ^id), set: [username: username])
    {:ok, username}
  else
    %{ok: false, description: why} ->
      remove(bot.id)
      {:error, why}

    {:error, {:already_started, _pid}} ->
      remove(bot.id)
      {:error, "this bot runs already"}
  end
end
```

A token is the whole power over a bot. The admin bot deletes the message with it, and the query that
saves it has `log: false`, because Ecto's log shows the values. In the database it stands as it is:
encrypt the column if others can read yours.

## One module for all of them

`Sexy.Bot.current_bot/0` says whose update a callback handles, and what the callback sends is sent
by that bot.

```elixir
# lib/many_bots/feedback.ex
def handle_message(%{message: %{chat: %{id: chat_id, type: "private"}} = message}) do
  bot = Customers.get(Sexy.Bot.current_bot())
  if chat_id == bot.owner_id, do: answer(bot, message), else: pass_on(bot, message)
end
```

`Sexy.Bot.with_bot/2` lets another bot speak:

```elixir
# lib/many_bots/feedback.ex
defp remind(bot) do
  text = "Somebody writes to @#{bot.username}, and it can't reach you. Open it and press Start."
  Sexy.Bot.with_bot(:admin, fn -> Sexy.Bot.notify(bot.owner_id, %{text: text}) end)
end
```

A person has the same `chat_id` with every bot, so the bot belongs to the key of a screen:

```elixir
# lib/many_bots/screen.ex
def get(chat_id) do
  case Repo.get_by(__MODULE__, bot: bot(), chat_id: chat_id) do
    nil -> nil
    screen -> screen.message_id
  end
end
```
