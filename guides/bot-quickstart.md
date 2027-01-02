# Bot Quick Start

Build a Telegram bot with `Sexy.Bot` in 5 minutes.

## What is Sexy?

Sexy is a **single-message UI** framework for Telegram bots. Instead of flooding
the chat with messages, your bot keeps **one active message per chat**. Every
action sends a new message and deletes the old one — the result looks and feels
like an interactive app inside Telegram.

The `Session` behaviour is the bridge between the framework and your code.
It has two responsibilities:

- **Persistence** — remember which message is currently on screen
- **Dispatch** — route incoming Telegram updates to your handlers

## 1. Get a bot token

Open [@BotFather](https://t.me/BotFather) in Telegram, send `/newbot`,
follow the prompts, and copy the token (looks like `123456:ABC-DEF...`).

## 2. Create a new project

```bash
mix new my_bot --sup
cd my_bot
```

`--sup` generates a supervision tree so the bot starts automatically with your app.

## 3. Add Sexy to dependencies

```elixir
# mix.exs
defp deps do
  [
    {:sexy, "~> 1.1"}
  ]
end
```

```bash
mix deps.get
```

## 4. Implement the Session

Create `lib/my_bot/session.ex`. We'll build it in three blocks: storage,
dispatch, and screens.

### Block A — Storage (persistence)

The framework calls two callbacks to manage the active message:

- `get_message_id/1` — after sending, to find and delete the old message
- `on_message_sent/4` — after sending, to save the new message id

For this quickstart we use an `Agent` (a simple key-value process). In a real
project you would use a database (Ecto).

```elixir
# lib/my_bot/session.ex
defmodule MyBot.Session do
  @behaviour Sexy.Bot.Session

  use Agent

  def start_link(_), do: Agent.start_link(fn -> %{} end, name: __MODULE__)

  # ── Persistence ──

  @impl true
  def get_message_id(chat_id) do
    Agent.get(__MODULE__, &Map.get(&1, chat_id))
  end

  @impl true
  def on_message_sent(chat_id, message_id, _type, _update_data) do
    Agent.update(__MODULE__, &Map.put(&1, chat_id, message_id))
  end
```

The two unused parameters:

- `type` — `"txt"` for text messages, `"media"` for photos/videos/documents
- `update_data` — a map you attach to the Object (e.g. `%{screen: "products",
  page: 2}`). Useful for saving app state alongside the message id.

### Block B — Dispatch (routing updates)

Telegram sends your bot **updates**. Each update is a map with one key that
tells you what happened:

| Update key | Meaning | Session callback |
|---|---|---|
| `message` (text starts with `/`) | User sent a command | `handle_command/1` |
| `message` (otherwise) | User sent a regular message | `handle_message/1` |
| `message` (with `successful_payment`) | Payment completed | `handle_successful_payment/1` * |
| `callback_query` | User pressed an inline button | `handle_query/1` |
| `pre_checkout_query` | Payment pre-checkout | `handle_pre_checkout/1` * |
| `poll`, `poll_answer` | Votes in a poll | `handle_poll/1` * |
| `my_chat_member` | User blocked/unblocked the bot, or it was added to or removed from a group | `handle_chat_member/1` |
| any other: `edited_message`, `channel_post`, `inline_query`, `chat_join_request`... | See [Telegram's list](https://core.telegram.org/bots/api#update) | `handle_update/1` * |

\* Optional. For payments see [Accepting Payments](#accepting-payments-telegram-stars) below.

In a group with several bots a command may be for another one, `/start@other_bot`. If your bot sees
it, it is a regular message.

Here is what a command update looks like (simplified):

```elixir
%{
  message: %{
    chat: %{id: 123456},
    text: "/start"
  }
}
```

And a callback query update (when a user presses an inline button):

```elixir
%{
  callback_query: %{
    id: "abc123",                   # you must answer this (see below)
    message: %{message_id: 42, chat: %{id: 123456}},  # the one with the button
    data: "/about"                  # the callback_data string you set on the button
  }
}
```

Add the dispatch callbacks to the same module:

```elixir
  # ── Dispatch ──

  @impl true
  def handle_command(update) do
    chat_id = update.message.chat.id
    {cmd, _query} = Sexy.Utils.Bot.parse_command_and_query(update.message.text)

    case cmd do
      "start" -> show_home(chat_id)
      "help"  -> show_help(chat_id)
      _       -> :ok
    end
  end

  @impl true
  def handle_query(update) do
    chat_id = update.callback_query.message.chat.id
    {cmd, _query} = Sexy.Utils.Bot.parse_command_and_query(update.callback_query.data)

    case cmd do
      "home"  -> show_home(chat_id)
      "about" -> show_about(chat_id)
      "help"  -> show_help(chat_id)
      _       -> :ok
    end

    # Telegram waits for a response to every button press.
    # answer_callback removes the "loading" spinner on the button.
    # Arguments: callback_id, tooltip text (empty = none), show_alert flag.
    Sexy.Bot.answer_callback(update.callback_query.id, "", false)
  end

  # Required callbacks — return :ok if you don't need them yet.
  @impl true
  def handle_message(_update), do: :ok

  @impl true
  def handle_chat_member(_update), do: :ok
```

### Block C — Screens

Each screen follows the same pattern: **build a map → convert to Object → send**.

```elixir
  # ── Screens ──

  defp show_home(chat_id) do
    %{
      chat_id: chat_id,
      text: "<b>Welcome to MyBot!</b>\n\nPick an option below:",
      kb: %{inline_keyboard: [
        [%{text: "About", callback_data: "/about"}],
        [%{text: "Help", callback_data: "/help"}]
      ]}
    }
    |> Sexy.Bot.build()
    |> Sexy.Bot.send()
  end

  defp show_about(chat_id) do
    %{
      chat_id: chat_id,
      text: "This bot was built with <b>Sexy</b> framework.",
      kb: %{inline_keyboard: [
        [%{text: "Back", callback_data: "/home"}]
      ]}
    }
    |> Sexy.Bot.build()
    |> Sexy.Bot.send()
  end

  defp show_help(chat_id) do
    %{
      chat_id: chat_id,
      text: "Available commands:\n/start — Home screen\n/help — This message",
      kb: %{inline_keyboard: [
        [%{text: "Back", callback_data: "/home"}]
      ]}
    }
    |> Sexy.Bot.build()
    |> Sexy.Bot.send()
  end
end
```

**Inline keyboard layout:** `kb` expects a `%{inline_keyboard: rows}` map where
`rows` is a list of lists. Each inner list is one row of buttons. For example,
two buttons on the same row:

```elixir
kb: %{inline_keyboard: [
  [%{text: "Yes", callback_data: "/yes"}, %{text: "No", callback_data: "/no"}],
  [%{text: "Cancel", callback_data: "/home"}]
]}
# Row 1: [Yes] [No]
# Row 2: [Cancel]
```

**`callback_data`** is the string that arrives in `update.callback_query.data`
when the user presses that button. Convention: start with `/` and a command
name so you can route it in `handle_query/1`. Values go behind it, see
[Values in buttons and links](#values-in-buttons-and-links).

## 5. Start the bot in your supervision tree

```elixir
# lib/my_bot/application.ex
defmodule MyBot.Application do
  use Application

  @impl true
  def start(_type, _args) do
    children = [
      MyBot.Session,                  # start the Agent first
      {Sexy.Bot, token: System.get_env("BOT_TOKEN"), session: MyBot.Session}
    ]

    Supervisor.start_link(children, strategy: :one_for_one, name: MyBot.Supervisor)
  end
end
```

Order matters: `MyBot.Session` must start before `Sexy.Bot` because the bot
will call session callbacks as soon as updates arrive. The same goes for your Repo and
everything else the callbacks use: at a stop the bot goes first, and its handlers can
still finish.

## 6. Run

```bash
BOT_TOKEN="123456:ABC-DEF..." mix run --no-halt
```

Open your bot in Telegram and send `/start`.

## How it works

```
User sends /start
  → Poller receives update
    → handle_command/1
      → show_home/1: build map → build() → send()
        → Sexy calls Telegram API (sendMessage)
        → Sexy saves message_id via on_message_sent/4
          → User sees "Welcome to MyBot!"

User presses [About]
  → Poller receives callback_query (data: "/about")
    → handle_query/1
      → show_about/1: build map → build() → send()
        → Sexy sends new message
        → Sexy asks for the old message via get_message_id/1
        → Sexy saves new message_id via on_message_sent/4 → deletes old message
        → answer_callback removes button spinner
          → User sees "This bot was built with Sexy"
```

---

## Reference

### Object fields

Every message sent through `Sexy.Bot.send/1` is a `Sexy.Utils.Object` struct.
You build one from a plain map via `Sexy.Bot.build/1`:

```elixir
Sexy.Bot.build(%{chat_id: 123, text: "Hello!"})
```

| Field | Type | Default | Description |
|---|---|---|---|
| `chat_id` | integer | `nil` | Telegram chat id (required) |
| `text` | string | `""` | Message text or caption, as HTML. For [text from people](#text-from-people) see below |
| `media` | `{type, file_id or link}` \| string \| nil | `nil` | What to send. `nil` = text only |
| `kb` | map | `%{inline_keyboard: []}` | Reply markup (inline keyboard) |
| `entity` | list | `[]` | Telegram entities instead of HTML |
| `update_data` | map | `%{}` | App data passed to `Session.on_message_sent/4` |
| `upload_type` | atom \| nil | `nil` | `:photo`, `:video`, `:animation` or `:document`: what `file` is. Without it a document |
| `file` | binary \| `{:path, path}` \| nil | `nil` | Content of the upload, or where it is on disk. A plain string is content, not a path |
| `filename` | string \| nil | `nil` | Filename of the upload |
| `params` | map | `%{}` | Any other Bot API parameter, e.g. `%{disable_notification: true}` |

A key that is not in this table raises `KeyError`.

### Sending different content types

The `media` field controls which Telegram API method is called:

```elixir
# Text message (media: nil — default)
%{chat_id: id, text: "<b>Bold</b> text with HTML"}

# By file_id or by link: {type, it}. Types: :photo, :video, :animation, :document,
# :audio, :voice, :video_note, :sticker
%{chat_id: id, text: "Caption", media: {:photo, "AgACAgIAAxk..."}}
%{chat_id: id, text: "Listen", media: {:voice, "AwACAgIAAxk..."}}
%{chat_id: id, media: {:animation, "https://example.com/cat.gif"}}

# A bare file_id works too: its type is told by its first letters
%{chat_id: id, text: "Watch this", media: "BAACAgIAAxk..."}

# Document — upload binary with filename
%{chat_id: id, text: "Your export", upload_type: :document, file: File.read!("data.csv"), filename: "data.csv"}

# Photo / video / animation upload (multipart)
%{chat_id: id, text: "Look", upload_type: :photo, file: File.read!("p.jpg"), filename: "p.jpg"}
%{chat_id: id, text: "Clip", upload_type: :video, file: {:path, "/tmp/clip.mp4"}, filename: "clip.mp4"}
```

### Text from people

A text goes out as HTML. Whatever people have written, a name for example, may have a `<` or an
`&` in it, and Telegram refuses the whole message for it. So it is escaped first:

```elixir
name = Sexy.Utils.Bot.escape_html(update.message.from.first_name)
%{chat_id: id, text: "<b>#{name}</b>, welcome!"}
```

### Inline keyboard

```elixir
%{
  chat_id: id,
  text: "Choose:",
  kb: %{inline_keyboard: [
    [%{text: "Option A", callback_data: "/pick val=a"}],
    [%{text: "Option B", callback_data: "/pick val=b"}],
    [%{text: "Cancel", callback_data: "/home"}]
  ]}
}
```

Each inner list is a row. Buttons in the same list appear side by side.
Buttons in separate lists stack vertically.

### Values in buttons and links

`/pick id=42-size=xl` is a command with a query: `key=value` pairs, joined by `-`.

```elixir
Sexy.Utils.Bot.parse_command_and_query("/pick id=42-size=xl")
#=> {"pick", %{id: 42, size: "xl"}}

"/pick " <> Sexy.Utils.stringify_query(%{id: 42, size: "xl"})
#=> "/pick id=42-size=xl"
```

- What looks exactly like a number comes back as one, `42` or `9.5`. `0012` stays a string.
- `stringify_query/1` raises on what couldn't be read back. Text typed by users doesn't
  belong in a button: keep it in your database and put its id there.
- Telegram allows 64 bytes of `callback_data`.
- **Check in the handler that this user may do this**, not only when you show the button.
  If `handle_command/1` and `handle_query/1` share their routes, anyone can type
  `/pick id=42` by hand.

A deep link, `https://t.me/my_bot?start=ref123`, arrives as the command `/start ref123`:

```elixir
Sexy.Utils.Bot.command_payload("/start ref123")
#=> "ref123"
```

### Passing state between screens

Use `update_data` to save app-specific context. It is passed as the fourth
argument to `Session.on_message_sent/4`:

```elixir
%{
  chat_id: id,
  text: "Page 2 of products",
  update_data: %{screen: "products", page: 2, category: "electronics"}
}
|> Sexy.Bot.build()
|> Sexy.Bot.send()
```

Then in your Session:

```elixir
def on_message_sent(chat_id, message_id, type, update_data) do
  # update_data == %{screen: "products", page: 2, category: "electronics"}
  MyApp.Users.update(chat_id, %{mid: message_id, state: update_data})
end
```

### `send/2` options

| Option | Default | Effect |
|--------|---------|--------|
| `update_mid: true` | yes | Deletes old message, saves new mid via Session |
| `update_mid: false` | — | Sends without touching the current screen state |

```elixir
# Normal — replaces current screen
Sexy.Bot.build(map) |> Sexy.Bot.send()

# Fire-and-forget — doesn't replace the screen
Sexy.Bot.build(map) |> Sexy.Bot.send(update_mid: false)
```

### Notifications

`Sexy.Bot.notify/3` sends messages outside the main screen flow.

#### Overlay (default)

Sends a message with a dismiss button. The current screen stays intact:

```elixir
Sexy.Bot.notify(chat_id, %{text: "Action completed!"})
Sexy.Bot.notify(chat_id, %{text: "Saved!"}, dismiss_text: "Got it")
```

#### Replace

Replaces the current screen (mid is updated via Session):

```elixir
Sexy.Bot.notify(chat_id, %{text: "Payment received!"}, replace: true)
```

#### Navigate

Adds a button that calls `Session.handle_transit/3` and then deletes the notification:

```elixir
Sexy.Bot.notify(chat_id, %{text: "New order #42!"},
  navigate: {"View Order", "/order id=42"}
)
```

The path stands in the 64 bytes of the button, with some words of Sexy's: about 35 are left for
it. A UUID fits if it goes through `Sexy.Utils.stringify_uuid/1`.

In your Session, implement the optional callback:

```elixir
@impl true
def handle_transit(chat_id, "order", %{id: order_id}) do
  show_order_screen(chat_id, order_id)
end

# The last clause: a press on a button of a version before this one
def handle_transit(_chat_id, _command, _query), do: :ok
```

#### Extra buttons

Buttons of the message itself, `kb:`, stay and stand above. `extra_buttons:` stand below navigate
and dismiss:

```elixir
Sexy.Bot.notify(chat_id, %{text: "New message from Alice"},
  navigate: {"Open Chat", "/chat user=alice"},
  extra_buttons: [[%{text: "Mute", callback_data: "/mute user=alice"}]]
)
```

#### Auto-delete

```elixir
Sexy.Bot.notify(chat_id, %{text: "Saved!"}, after: 3)
```

### Any other method

Whatever has no function of its own is called by its name in
[Telegram's documentation](https://core.telegram.org/bots/api#available-methods), with a map:

```elixir
Sexy.Bot.request("pinChatMessage", %{chat_id: chat_id, message_id: mid})
Sexy.Bot.request_multipart("sendVoice", {"voice", {:path, "/tmp/a.ogg"}, "a.ogg"}, %{chat_id: chat_id})
```

### Files people send

A message brings the `file_id` of a file, and `download/2` its content:

```elixir
def handle_message(%{message: %{document: %{file_id: file_id}, chat: %{id: chat_id}}}) do
  case Sexy.Bot.download(file_id, max_bytes: 5_000_000) do
    {:ok, content} -> MyApp.Reports.import(chat_id, content)
    {:error, :too_big} -> Sexy.Bot.send_message(chat_id, "No more than 5 MB, please")
    {:error, _answer} -> Sexy.Bot.send_message(chat_id, "That didn't work, send it again")
  end
end
```

Telegram gives a bot at most 20 MB. The call may take up to a minute (`timeout:`), and other
chats of the same queue wait behind the handler: fetch large files in a process of your own.
Send them from one too: over a slow line an upload takes up to 20 s and 8 more for each MB.

## Stops, crashes and repeated updates

Telegram keeps an update until your handler has finished with it: a message for a day at most,
the press of a button and a payment that waits for your approval for 150 seconds.

- **At a stop** the bot takes no new updates and lets the handlers finish, up to 20 s.
  Give the app at least 45 s to stop: `TimeoutStopSec` of systemd, `stop_grace_period`
  of Docker Compose (10 s by default), `terminationGracePeriodSeconds` of Kubernetes (30 s).
- **After a crash**, or a stop that ran out of its 20 s, Telegram sends the unfinished updates
  again, and with them some that were finished. So a handler that moves money has to recognize a
  repeat. Let the database decide, with the check and the change in one transaction:

  ```elixir
  Repo.transaction(fn ->
    pending = from(i in Invoice, where: i.id == ^id and i.status == :pending)

    # 1 the first time, 0 for a repeat or a double tap
    case Repo.update_all(pending, set: [status: :paid]) do
      {1, _} -> credit_wallet(id)
      {0, _} -> :already_done
    end
  end)
  ```

- **A handler that raises** has finished: it is logged, its update is not repeated.
- **A handler has a process of its own**, which ends with it. If it is killed, by a limit of
  memory for example, it is started once more, and not a third time, while the other chats go
  on. What it leaves in its process is gone with it: set the locale of Gettext and the metadata
  of the Logger in each, and make an ETS table or a job of `:timer.apply_interval/4` where your
  app starts.
- **Long work** (a report, a mailing) belongs in a process of its own. Updates of one chat
  are handled in order, so the user's next press waits for it. Some other chats wait too:
  all chats share 16 queues, or as many as the server has cores if those are more.
- **All chats wait**, if the bot polls, for the oldest unfinished update once 100 have come, that
  one and those after it, finished or not: Telegram gives no more at a time. One chat that writes
  faster than its handler works is enough for that. If a handler has been at work for more than
  5 s then, the bot goes on without it and the updates of its queue, and the log has an error.
  They are handled when the handler lets them, and lost if the bot stops first: Telegram has
  forgotten them. The log says that too.
- **Up to 16 handlers run at once**, and each may want a database connection. Don't call
  other services inside a transaction: ten handlers that wait there hold ten connections,
  the whole pool of a usual Ecto app.
- **Run one copy of the bot per token.** Stop the old one before you start the new one.

### Is the bot alive?

A second copy of the bot on the same token, a forgotten webhook or a revoked token make
the bot deaf, and so does a [webhook](#webhook) that Telegram can't reach, while its process
lives and `get_me/0` may still answer. And a bot can hear Telegram and still not get on, behind a
handler that hangs for example.

`Sexy.Bot.healthy?()` is `false` for all of these, for the health page of your app. It takes a
minute until a bot counts for deaf, and two until it counts for behind. `Sexy.Bot.health()` has the
reason: when Telegram last answered, what went wrong last, and since when the bot hasn't caught up.

After the same two minutes an error in the log names the update that has waited the longest, the
callback and the place in the code where its handler stands, for each queue by itself.

Let this check call somebody, not restart the app. After a restart Telegram brings the same
update first, so a handler that hangs on it does so again. To a bot that polls it also brings
those that were finished behind it. A bot with too much to do only has to begin again.

### What is in the log

What people write to the bot and what it answers is logged at the level `debug` only. The
levels above name the chat, the type and the reason: a message that could not be sent, an
update without a callback, a crash of a handler. With a crash, all that stands in quotation
marks is hidden:

```
** (MatchError) no match of right hand side value: %{chat: %{id: 5, first_name: "[hidden]"}}
```

That goes for every string, whoever has written it: the name of a file too, or that of a
table in an error of your database. Which exception it is and where it was raised stays, and
at the level `debug` the same crash is there in full.

What stands there without quotation marks stays, so look at it if your bot gets passwords or
names:

- a text that you put into a message as it is, `raise "no user #{name}"`. Quotation marks of
  your own around it are not enough: what comes after a line break or a quotation mark in the
  text may stay. With `inspect(name)` it is hidden;
- a text that is no string any more: an atom, or a charlist, which Elixir may write as numbers;
- the crash of a process of your own, a `Task` or a GenServer: Elixir logs it, not Sexy, with
  all the values;
- Telegram's own reason, which may quote a button's broken link.

### Rate limits

After a 429 `send/2` and `notify/3` wait as long as Telegram asks and try once more. In a
handler they do so only up to 60 s. Beyond that you get the 429 as the answer, with the time
in `answer.parameters.retry_after`.

## Several bots

One app can run many bots. Then each has a name, and what a callback sends is sent by the bot
that got the update. There are two ways to start them, and they go together:

```elixir
# lib/my_app/application.ex
children = [
  MyApp.Repo,
  # Known beforehand
  {Sexy.Bot, name: :admin, token: System.fetch_env!("ADMIN_BOT_TOKEN"), session: MyApp.Admin},
  # The place for those that are opened while the app runs
  Sexy.Bots,
  {Task, &MyApp.Shops.open_bots/0}
]
```

A bot without a `:name` is for an app with one: next to others it doesn't start.

### Opened while the app runs

As many as you like, for the bots of your customers for example:

```elixir
# lib/my_app/shops.ex
defmodule MyApp.Shops do
  # Sexy doesn't remember them, so this is for every start of the app.
  def open_bots, do: Enum.each(MyApp.Store.shops(), &open_bot/1)

  def open_bot(shop), do: Sexy.Bot.open(name: shop.id, token: shop.token, session: MyApp.Shop)

  def close_bot(shop), do: Sexy.Bot.close(shop.id)

  # Is it a good token? Telegram knows.
  def connect(shop) do
    with {:ok, name} <- open_bot(shop) do
      case Sexy.Bot.with_bot(name, &Sexy.Bot.get_me/0) do
        %{ok: true, result: %{username: username}} ->
          {:ok, username}

        %{ok: false, description: description} ->
          Sexy.Bot.close(name)
          {:error, description}
      end
    end
  end
end
```

- **The name** is anything you like. Leave it out, and it is the number of the bot, which
  stands in the token before the colon: `{:ok, 123456789} = Sexy.Bot.open(token: token, session: MyApp.Shop)`.
- **The same bot twice**, under whatever name, is `{:error, {:already_started, pid}}`. Two that
  poll with one token would take the updates from each other.
- **A token that is `nil` or empty** is `{:error, :no_token}`: a row of your data, not a mistake
  in the code. At the start of the app, in `{Sexy.Bot, ...}`, it raises: there it is a variable
  that isn't set.
- **A token without the number of the bot**, what a customer has mistyped, is
  `{:error, :bad_token}` if you give no `:name`: there is nothing to name the bot by. With a
  `:name` the token isn't looked into, and Telegram says whether it is good, as in `connect/1`
  above.
- **`close/1`** waits for the handlers, up to 20 s. If they finish in time, nothing is lost or
  repeated, otherwise it is as [at any stop](#stops-crashes-and-repeated-updates). A handler may
  close its own bot. If it asks another process to, a GenServer for example, and waits for the
  answer, that one has to close the bot in a process of its own,
  `spawn(fn -> Sexy.Bot.close(name) end)`: otherwise each waits for the other.
- **A crash** is repaired inside the bot. One that keeps failing stops alone, so that the
  others go on, and isn't started again. The log has an error that names it:
  `the bot 42 has stopped by itself`. If your app is to hear of it,
  `Process.monitor(Sexy.Bot.whereis(name))` in a process of yours tells, and `Sexy.Bot.list()`
  has the names of those that run. If it is Sexy's own registry of the names that fails, the
  bots are started anew, and what they were handling at that moment is handled again, as
  [after a crash](#stops-crashes-and-repeated-updates).
- **At a stop of the app** the bots under `Sexy.Bots` stop all at once, those in the list one
  after another. Reckon with 45 s for each of the latter.
- **How many?** Each takes about 40 processes and asks Telegram once a second. 500 on one
  laptop, against a stand-in for Telegram, got their updates without a delay.

### One module for many bots

`Sexy.Bot.current_bot/0` says whose update a callback handles. A person has the same chat id
with every bot, so keep the screens by bot and chat:

```elixir
# lib/my_app/shop.ex
defmodule MyApp.Shop do
  @behaviour Sexy.Bot.Session

  def get_message_id(chat_id), do: MyApp.Store.screen({Sexy.Bot.current_bot(), chat_id})

  def on_message_sent(chat_id, message_id, _type, _data),
    do: MyApp.Store.save_screen({Sexy.Bot.current_bot(), chat_id}, message_id)

  def handle_command(%{message: %{chat: %{id: chat_id}}}) do
    shop = MyApp.Store.shop(Sexy.Bot.current_bot())
    Sexy.Bot.send(%{chat_id: chat_id, text: "Welcome to #{shop.title}!"})

    # Another bot, for as long as the function runs
    Sexy.Bot.with_bot(:admin, fn ->
      Sexy.Bot.notify(shop.owner_chat_id, %{text: "Somebody has come"})
    end)
  end

  def handle_query(_update), do: :ok
  def handle_message(_update), do: :ok
  def handle_chat_member(_update), do: :ok
end
```

### Outside of the callbacks

A job, a web page or a `Task` works for no bot, so name it. The name stays with the process: a
`Task` that a handler starts doesn't have it.

```elixir
Sexy.Bot.with_bot(shop.id, fn -> Sexy.Bot.notify(chat_id, %{text: "Your order is ready"}) end)

# In a callback
bot = Sexy.Bot.current_bot()
Task.start(fn -> Sexy.Bot.with_bot(bot, fn -> send_report(chat_id) end) end)
```

Without a name such a call raises `ArgumentError` and lists the bots that run. So does
`with_bot/2` for a bot that doesn't. The log names the bot in every line:
`Sexy.Bot.Poller :admin | getUpdates failed: ...`.

`Sexy.Bot.healthy?(name)` and `Sexy.Bot.health(name)` are the [health](#is-the-bot-alive) of one
bot, `Sexy.Bot.list()` has the names of all. So these are the bots whose token is no good any more,
because a customer has revoked it for example:

```elixir
for name <- Sexy.Bot.list(),
    not Sexy.Bot.healthy?(name),
    Sexy.Bot.health(name).last_error in [{:http_status, 401}, {:http_status, 404}],
    do: name
```

## Webhook

A bot polls: it asks Telegram for updates again and again. That needs no address and works on a
laptop too, so stay with it unless you have a reason. With a webhook Telegram brings every update
to your site itself. That saves the asking, which counts if you have many bots. It needs an
address with HTTPS, on port 443, 80, 88 or 8443.

One address serves all bots of the app, and you say it once:

```elixir
# config/runtime.exs
config :sexy,
  webhook: System.get_env("WEBHOOK_URL"),
  webhook_secret: System.get_env("WEBHOOK_SECRET")
```

```elixir
# lib/my_app_web/router.ex, outside of the scopes with pipe_through :browser
forward "/telegram", Sexy.Bot.Webhook
```

```elixir
# lib/my_app/application.ex: the bots after the site
children = [
  MyApp.Repo,
  MyAppWeb.Endpoint,
  {Sexy.Bot, token: System.fetch_env!("BOT_TOKEN"), session: MyApp.Session}
]
```

The secret is a key of your app, by which Telegram's requests are told from forged ones. Make
one with `mix phx.gen.secret` or `openssl rand -hex 32`, and keep it as you keep
`SECRET_KEY_BASE`: the same at every start, and out of the repository.

Start the server with `WEBHOOK_URL=https://example.com/telegram` and `WEBHOOK_SECRET`, and every
bot tells Telegram the address, those that `Sexy.Bot.open/1` starts too. Without the secret a bot
with a webhook doesn't start, and says so. Where `WEBHOOK_URL` isn't set, on your laptop for
example, they poll. The callbacks are the same. Use another token on the laptop: a bot with a
webhook can't be polled. Without Phoenix it is `forward "/telegram", to: Sexy.Bot.Webhook` in a
`Plug.Router`.

What to know:

- **An update isn't lost with the server.** Telegram is told that it has come through after its
  handler has finished. Until then it brings it again, a message for a day, the press of a button
  for 150 s, also after a crash.
- **A repeat is possible**, as with polling, so a handler that moves money has to
  [recognize it](#stops-crashes-and-repeated-updates).
- **A slow handler** may take its time. After 2 seconds Telegram is asked to come again later,
  and the update isn't handled twice. To a quiet bot Telegram brings one update at a time, so
  ten people who write at once to a bot with such handlers are begun 2 seconds apart. If most
  of your handlers take seconds, poll.
- **A handler that hangs** holds up the chats of its queue, as with polling. Once 40 updates
  wait behind handlers that have been at work for more than 5 seconds, Telegram is told that
  they have come through: it would bring nothing more to any chat otherwise. The log has an
  error then. They are handled when the handler lets them, and lost if the bot stops first.
- **A chat that writes faster than its handler works** doesn't show in
  [`:behind_since`](#is-the-bot-alive). Telegram brings the messages of a chat one after another,
  and the bot counts from when it was brought one.
- **The order** holds within a kind: the messages of a chat among themselves, and the presses
  of one person. A press and a message may come the other way round, and so may the
  unblocking of the bot and the `/start` after it, mostly after the server was away. Telegram
  brings each kind by itself. If your bot depends on their order, poll.
- **A field that is newer than your version of Sexy** has a string for its key unless the code of
  your app names it, `update.message[:new_field]`: a request makes no atoms. With polling every key
  is an atom.
- **The site before the bots** in the list, as above. A stop goes the other way round: the bots
  finish while the site still answers. Otherwise some finished updates come again after a deploy.
- **One server.** Two copies of the app behind one address don't know what the other has handled.
- **If the address doesn't work**, the log says what Telegram has met with there, and
  [`Sexy.Bot.healthy?()`](#is-the-bot-alive) turns false within a minute. Every 30 seconds the bot looks
  after that, and sets the address again if somebody has changed it.
- **`Sexy.Bot.close/1`** takes the webhook of its bot along, so Telegram keeps what comes until
  the next `open/1`. At a stop of the app the webhook stays.

Back to polling: take `WEBHOOK_URL` away and remove the webhook once, in `iex` or in the remote
console of the server:

```elixir
Sexy.Bot.request("deleteWebhook", %{})
# A bot with a name
Sexy.Bot.with_bot(:admin, fn -> Sexy.Bot.request("deleteWebhook", %{}) end)
```

Until then Telegram doesn't answer a bot that polls, and the log says so, with this call. Don't
call it in a handler of a bot that still has the webhook: the update it handles would stay with
Telegram and come again.

One bot may differ from the others, to try it out for example: it has a `:webhook` of its own, an
address or `false`.

```elixir
{Sexy.Bot, name: :admin, token: token, session: MyApp.Admin, webhook: false}
```

## Tests without Telegram

`mix test` starts your application, and with it the real bot, if there is a token. Leave it
out there:

```elixir
# config/config.exs
import Config
config :my_bot, start_bot: config_env() != :test
```

```elixir
# lib/my_bot/application.ex
def start(_type, _args) do
  children = [MyBot.Session] ++ bot(Application.fetch_env!(:my_bot, :start_bot))
  Supervisor.start_link(children, strategy: :one_for_one, name: MyBot.Supervisor)
end

defp bot(true), do: [{Sexy.Bot, token: System.get_env("BOT_TOKEN"), session: MyBot.Session}]
defp bot(false), do: []
```

A test then starts a bot of its own, and `:api_url` sends it to a stand-in, here
[Bypass](https://hex.pm/packages/bypass) (`{:bypass, "~> 2.1", only: :test}`). It has to
answer `getUpdates`, which the bot asks for ten times a second:

```elixir
setup do
  telegram = Bypass.open()

  Bypass.stub(telegram, "POST", "/bottest/getUpdates", fn conn ->
    Plug.Conn.resp(conn, 200, ~s({"ok": true, "result": []}))
  end)

  # The screen that the test before has left in the chat is deleted by the next one.
  Bypass.stub(telegram, "POST", "/bottest/deleteMessage", fn conn ->
    Plug.Conn.resp(conn, 200, ~s({"ok": true, "result": true}))
  end)

  start_supervised!(
    {Sexy.Bot, token: "test", session: MyBot.Session, api_url: "http://localhost:#{telegram.port}"}
  )

  %{telegram: telegram}
end

test "/start greets", %{telegram: telegram} do
  Bypass.expect_once(telegram, "POST", "/bottest/sendMessage", fn conn ->
    {:ok, body, conn} = Plug.Conn.read_body(conn)
    assert %{"chat_id" => 7, "text" => "<b>Welcome" <> _} = Jason.decode!(body)
    Plug.Conn.resp(conn, 200, ~s({"ok": true, "result": {"message_id": 1}}))
  end)

  MyBot.Session.handle_command(%{message: %{chat: %{id: 7}, text: "/start"}})
end
```

The same option takes the address of
[a Bot API server of your own](https://github.com/tdlib/telegram-bot-api), which handles
files over 20 MB. Before you switch, call `Sexy.Bot.request("logOut", %{})` once, or updates
may get lost. Run the server with `--local`: it then leaves files on its disk, and
`download/2` reads them there, so both need the same folder.

## Accepting Payments (Telegram Stars)

Sexy has built-in support for Telegram Stars payments. Here is the full flow:

### 1. Send an invoice

```elixir
defp show_buy(chat_id) do
  Sexy.Bot.send_invoice(
    chat_id,
    "Premium Access",           # title
    "Unlock all features",      # description
    "premium_#{chat_id}",       # payload (your internal id)
    "XTR",                      # currency (XTR = Stars)
    [%{label: "Premium", amount: 100}]  # price list
  )
end
```

The user sees a payment card in the chat. When they tap "Pay", Telegram
sends a `pre_checkout_query` to your bot.

### 2. Approve the checkout or refuse it (optional)

By default Sexy **auto-approves** every pre-checkout. If you need validation
(check inventory, verify payload, etc.), add the optional callback to your Session:

```elixir
@impl true
def handle_pre_checkout(update) do
  query = update.pre_checkout_query

  if MyApp.Shop.in_stock?(query.invoice_payload) do
    Sexy.Bot.answer_pre_checkout(query.id)
  else
    # Telegram shows these words to the buyer and takes no money
    Sexy.Bot.answer_pre_checkout(query.id, error: "Sold out, sorry!")
  end
end
```

If you do not implement this callback, Sexy calls `answer_pre_checkout`
automatically so the payment is not cancelled by Telegram's 10-second timeout.

### 3. Handle successful payment

After the charge goes through, Telegram sends a message with `successful_payment`.
Implement the optional callback:

```elixir
@impl true
def handle_successful_payment(update) do
  payment = update.message.successful_payment
  chat_id = update.message.chat.id

  # payment.telegram_payment_charge_id — save this for refunds
  # payment.total_amount — amount in Stars
  # payment.invoice_payload — your payload string

  MyApp.Payments.activate(chat_id, payment)
  show_home(chat_id)
end
```

After a crash the same payment may arrive a second time: `activate` has to look for its
`telegram_payment_charge_id` before it credits anything. A unique index on that column is
the simplest way: `Repo.insert_all/3` with `on_conflict: :nothing` answers `{1, _}` for a new payment
and `{0, _}` for a repeat, while `Repo.insert/2` says `{:ok, _}` to both.
[The shop](https://hexdocs.pm/sexy/example-stars-shop.html) among the examples does it so.

If you do not implement this callback, Sexy just logs the event.

### 4. Refund (if needed)

```elixir
Sexy.Bot.refund_star_payment(user_id, telegram_payment_charge_id)
```

### Payment update routing

| Update | Session callback | Default if not implemented |
|---|---|---|
| `pre_checkout_query` | `handle_pre_checkout/1` | Auto-approve (`ok: true`) |
| `message` with `successful_payment` | `handle_successful_payment/1` | Log and ignore |

Both callbacks are optional. The pre-checkout default ensures payments are never
silently cancelled because your bot forgot to respond.

---

## Next steps

- Use `Sexy.Utils.Bot.paginate/3` for paginated lists
- Use `Sexy.Utils.Bot.get_message_type/1` to detect incoming media type
