<p align="center">
  <img src="images/hero.svg" width="100%" alt="Sexy: Telegram framework for Elixir. Three screens of a bot in code, and its chat, where each press of a button replaces the message with the next screen.">
</p>

<p align="center">
  <a href="https://hex.pm/packages/sexy"><img src="https://img.shields.io/hexpm/v/sexy?style=flat-square&label=hex&labelColor=1d1226&color=ff2e74" alt="Version on Hex"></a>
  <a href="https://hexdocs.pm/sexy"><img src="https://img.shields.io/badge/docs-hexdocs-8b5cf6?style=flat-square&labelColor=1d1226" alt="Documentation"></a>
  <a href="https://github.com/Puremag1c/Sexy/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/Puremag1c/Sexy/ci.yml?branch=master&style=flat-square&label=tests&labelColor=1d1226" alt="Tests"></a>
  <img src="https://img.shields.io/badge/elixir-1.17%2B-8b5cf6?style=flat-square&labelColor=1d1226" alt="Elixir 1.17 or newer">
  <img src="https://img.shields.io/badge/license-MIT-ff2e74?style=flat-square&labelColor=1d1226" alt="MIT license">
</p>

<p align="center">
  <a href="https://hexdocs.pm/sexy/bot-quickstart.html"><b>Your first bot</b></a> &nbsp;·&nbsp;
  <a href="https://hexdocs.pm/sexy/tdl-quickstart.html"><b>Your first client</b></a> &nbsp;·&nbsp;
  <a href="#examples">Examples</a> &nbsp;·&nbsp;
  <a href="https://hexdocs.pm/sexy/comparison.html">Comparison</a> &nbsp;·&nbsp;
  <a href="https://hexdocs.pm/sexy">Documentation</a> &nbsp;·&nbsp;
  <a href="https://hexdocs.pm/sexy/upgrading.html">Upgrading</a> &nbsp;·&nbsp;
  <a href="https://hexdocs.pm/sexy/changelog.html">Changelog</a>
</p>

---

## What is Sexy?

**Sexy — Telegram framework for Elixir.** It has two engines:

- **Sexy.Bot** — Bot API with a single-message UI pattern. Every screen replaces the previous one, creating an app-like experience inside Telegram.
- **Sexy.TDL** — TDLib integration for building Telegram clients. Manages port to `tdlib_json_cli`, deserializes JSON into Elixir structs, routes events to your app.

Both can run in the same application simultaneously. Sexy is tested with Elixir 1.17 to 1.20
on OTP 27 to 29.

| One message, many screens | A deploy loses nothing | Many bots in one app |
|:---|:---|:---|
| A press replaces the screen instead of adding a message. The chat works like an app. [How](#single-message-pattern-bot) | An update is confirmed to Telegram once its handler has finished. [What happens at a stop](#stops-crashes-and-repeated-updates) | Listed in the code, or opened and closed while it runs. [Several bots](https://hexdocs.pm/sexy/bot-quickstart.html#several-bots) |
| **Polling or webhooks** | **Telegram Stars** | **Telegram clients on TDLib** |
| One address on your site for all bots, each with a secret of its own. [Webhook](https://hexdocs.pm/sexy/bot-quickstart.html#webhook) | Invoice, checkout that can refuse, refund. [Payments](#payments-telegram-stars) | TDLib's objects are Elixir structs, and a session that dies is started again. [Clients](#quick-start-tdlib-telegram-clients) |

Not sure whether it is the right one for you? [Sexy vs ExGram vs Telegex](https://hexdocs.pm/sexy/comparison.html)
says when to take another one.

## Examples

Whole apps with tests, each in a folder to copy:

- [A shop on Telegram Stars](https://hexdocs.pm/sexy/example-stars-shop.html): a payment that arrives
  twice is one purchase, and a refund is one call. [Code](https://github.com/Puremag1c/Sexy/tree/master/examples/stars_shop)
- [Many bots in one app](https://hexdocs.pm/sexy/example-many-bots.html): people connect bots of their
  own while it runs. [Code](https://github.com/Puremag1c/Sexy/tree/master/examples/many_bots)
- [A Telegram client that looks for words](https://hexdocs.pm/sexy/example-telegram-client.html): your own account
  collects what you are waiting for. [Code](https://github.com/Puremag1c/Sexy/tree/master/examples/telegram_client)

---

## Quick Start: Bot API

### 1. Add dependency

```elixir
# mix.exs
defp deps do
  [{:sexy, "~> 1.1"}]
end
```

A bot needs nothing else. TDLib comes in only [if you ask for it](#1-get-tdlib).

### 2. Start in your supervision tree

```elixir
children = [
  MyApp.Repo,
  # After everything its handlers use: at a stop they finish their work first
  {Sexy.Bot, token: "123456:ABC-DEF...", session: MyApp.Session},
]
```

An update is confirmed to Telegram once its handler has finished, so a deploy loses none. The bot takes up to 20 s for that: give the app at least 45 s to stop. See [Stops, crashes and repeated updates](#stops-crashes-and-repeated-updates).

Several bots in one app, known beforehand or opened while it runs:

```elixir
children = [
  MyApp.Repo,
  {Sexy.Bot, name: :admin, token: admin_token, session: MyApp.Admin},
  Sexy.Bots
]

{:ok, name} = Sexy.Bot.open(token: token, session: MyApp.Shop)
```

A callback answers by the bot that got the update, see [Several bots](https://hexdocs.pm/sexy/bot-quickstart.html#several-bots).

The bots poll. To have Telegram bring the updates to your site instead, give the address once, for all of them:

```elixir
# config/runtime.exs
config :sexy,
  webhook: System.get_env("WEBHOOK_URL"),
  webhook_secret: System.get_env("WEBHOOK_SECRET")

# router.ex, outside of the scopes with pipe_through :browser
forward "/telegram", Sexy.Bot.Webhook
```

See [Webhook](https://hexdocs.pm/sexy/bot-quickstart.html#webhook).

In tests `api_url: "http://localhost:4000"` sends the bot to a stand-in instead of Telegram, see [Tests without Telegram](https://hexdocs.pm/sexy/bot-quickstart.html#tests-without-telegram).

### 3. Implement Session

```elixir
defmodule MyApp.Session do
  @behaviour Sexy.Bot.Session

  # Persistence — Sexy manages one active message per chat
  @impl true
  def get_message_id(chat_id), do: MyApp.Users.get_mid(chat_id)

  @impl true
  def on_message_sent(chat_id, message_id, type, update_data) do
    MyApp.Users.save_mid(chat_id, message_id, type, update_data)
  end

  # Dispatch — Sexy routes updates to these callbacks
  @impl true
  def handle_command(update), do: MyApp.Bot.command(update)

  @impl true
  def handle_query(update), do: MyApp.Bot.query(update)

  @impl true
  def handle_message(update), do: MyApp.Bot.message(update)

  @impl true
  def handle_chat_member(_update), do: :ok
end
```

### 4. Build and send screens

```elixir
%{
  chat_id: chat_id,
  text: "Welcome!",
  kb: %{inline_keyboard: [[%{text: "Start", callback_data: "/start"}]]}
}
|> Sexy.Bot.build()
|> Sexy.Bot.send()
```

That's it. Sexy sends the new message, deletes the old one, and saves state via your Session.

---

## Quick Start: TDLib (Telegram clients)

### 1. Get TDLib

TDLib is Telegram's own library. Ask for it in `config/config.exs`:

```elixir
config :sexy, tdlib: true
```

Sexy takes the TDLib of your system. If there is none, it builds one from Telegram's source, which takes 10 to
20 minutes, once. On a Mac, or on Ubuntu with Homebrew, this saves you the time:

```sh
brew install tdlib
```

[Debian](guides/tdl-quickstart.md#get-tdlib) has a package too. If you have a program with TDLib already, only
[name it](guides/tdl-quickstart.md#a-program-of-your-own).

### 2. Add to supervision tree

```elixir
children = [
  Sexy.TDL,
  # optionally alongside Sexy.Bot:
  {Sexy.Bot, token: "...", session: MyApp.Session},
]
```

### 3. Open a session

```elixir
config = %{Sexy.TDL.default_config() |
  api_id: "12345",
  api_hash: "abc123",
  database_directory: "/var/lib/my_app/tdlib/my_account"
}

Sexy.TDL.open("my_account", config, app_pid: self())
```

### 4. Handle events

```elixir
# A new account is asked for its phone number first.
# The whole login: guides/tdl-quickstart.md
def handle_info({:recv, %Sexy.TDL.Object.UpdateAuthorizationState{
      authorization_state: %Sexy.TDL.Object.AuthorizationStateWaitPhoneNumber{}
    }}, state) do
  Sexy.TDL.transmit("my_account", %Sexy.TDL.Method.SetAuthenticationPhoneNumber{
    phone_number: "+1234567890"
  })

  {:noreply, state}
end

def handle_info({:recv, struct}, state) do
  # TDLib object as Elixir struct (e.g. %Sexy.TDL.Object.UpdateNewMessage{})
end

def handle_info({:proxy_event, text}, state) do
  # proxychains output
end

def handle_info({:system_event, type, details}, state) do
  # :port_exited — tdlib died, the session is restarting
  # :restarted — it runs again; what it was asked before gets no answer any more
end
```

If this process may crash and come back while the session goes on, let it take the events over with `Sexy.TDL.attach/2`.

### 5. Send commands

```elixir
Sexy.TDL.transmit("my_account", %Sexy.TDL.Method.GetMe{})
Sexy.TDL.transmit("my_account", %Sexy.TDL.Method.SendMessage{
  chat_id: 123456,
  input_message_content: %Sexy.TDL.Object.InputMessageText{
    text: %Sexy.TDL.Object.FormattedText{text: "Hello from Elixir!"}
  }
})
```

---

## Coding agents

What an agent would get wrong is in [usage-rules.md](usage-rules.md), and the package brings it along.
One line in the `AGENTS.md` or `CLAUDE.md` of your app is enough:

```markdown
Read deps/sexy/usage-rules.md before you write code that uses Sexy.
```

With [usage_rules](https://hexdocs.pm/usage_rules) the rules of all your dependencies go into that file:
`usage_rules: [file: "AGENTS.md", usage_rules: :all]` in `project/0` of your `mix.exs`, then
`mix usage_rules.sync`.

---

## Concepts

### Single-message pattern (Bot)

```
User clicks button  ->  new message sent  ->  state saved  ->  old message deleted
```

Every chat has one active screen. `Sexy.Bot.send/1` handles the full cycle: detect content type, call Telegram API, ask for the previous message via `Session.get_message_id/1`, save the new one via `Session.on_message_sent/4`, delete the previous one.

### Stops, crashes and repeated updates

Sexy confirms an update to Telegram after your handler has finished. What this means for an app:

- **A deploy loses nothing if the handlers finish in time.** At a stop the bot takes no new updates and gives them up to 20 s. What is unfinished then, Telegram brings again as long as it keeps it: a message for a day, the press of a button for 150 s. Give the app at least 45 s to stop (`TimeoutStopSec` of systemd, `stop_grace_period` of Docker Compose, 10 s by default), and put `Sexy.Bot` after your Repo in the supervision tree.
- **After a crash some updates come twice.** Telegram can only be told "everything up to here", so it also repeats updates that were finished behind an unfinished one. Whatever moves money has to recognize a repeat: a payment by `telegram_payment_charge_id`, a "confirm" button by the status it changes.
- **A handler that raises has finished.** It is logged and not repeated.
- **A handler has a process of its own**, which ends with it. If it is killed, by a limit of memory for example, it is started once more, and the other chats go on. Don't keep anything in it for the next update: a Gettext locale, `Process.put/2`.
- **What people write stays out of the log.** Messages are logged in full at the level `debug` only, above it by chat, type and reason. With a crash, all that stands in quotation marks is hidden there: [what stays](guides/bot-quickstart.md#what-is-in-the-log).
- **Updates of one chat are handled in order.** The chats are spread over at least 16 queues (more on a server with more cores), and a slow handler holds up its whole queue. Telegram gives no more than 100 updates at a time, counted from the oldest unfinished one. Once so many have come, all chats wait for it. If its handler has been at work for more than 5 s, the bot goes on without it, and [may lose it](guides/bot-quickstart.md#stops-crashes-and-repeated-updates). Long work belongs in a process of its own.
- **A bot that is behind says so.** After two minutes an error in the log names the oldest update, the callback and the place in the code where its handler stands. `Sexy.Bot.health/0` has the time since when. With a webhook it knows of what Telegram has brought, not of what waits there for its turn in a chat.
- **One copy of the bot per token.** Stop the old one before you start the new one, or both handle the same updates.

### Object struct

Every message goes through `Sexy.Utils.Object` — the universal message container. Build one with `Sexy.Bot.build/1`:

```elixir
Sexy.Bot.build(%{chat_id: 123, text: "Hello!"})
#=> %Sexy.Utils.Object{chat_id: 123, text: "Hello!", ...}
```

**Fields:**

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `chat_id` | integer | `nil` | Telegram chat id (**required**) |
| `text` | string | `""` | Message text or caption, as HTML. What people have written goes through `Sexy.Utils.Bot.escape_html/1` |
| `media` | `{type, file_id or link}`/string/nil | `nil` | What to send (see table below) |
| `kb` | map | `%{inline_keyboard: []}` | Telegram reply markup |
| `entity` | list | `[]` | Telegram entities (bold, links, etc.). When non-empty, `parse_mode` is omitted |
| `update_data` | map | `%{}` | App-specific data passed to `Session.on_message_sent/4` |
| `file` | binary/`{:path, path}`/nil | `nil` | File content, or `{:path, path}` to upload a file from disk. A plain string is content, not a path |
| `filename` | string/nil | `nil` | Filename for multipart uploads |
| `upload_type` | atom/nil | `nil` | `:photo`, `:video`, `:animation`, `:document` — what `file` is. Without it a document |
| `params` | map | `%{}` | Extra Bot API parameters merged into the `send*` request (any content type) |

`build/1` raises `KeyError` on a key that is not a field — nothing is dropped silently.

**Content type detection** — `upload_type` wins, otherwise falls back to `media`:

| Condition | Sent as | API method |
|-----------|---------|------------|
| `upload_type: :photo` | photo upload | `sendPhoto` (multipart) |
| `upload_type: :video` | video upload | `sendVideo` (multipart) |
| `upload_type: :animation` | animation upload | `sendAnimation` (multipart) |
| `upload_type: :document`, or `file` alone | document upload | `sendDocument` (multipart) |
| `media: nil` | text message | `sendMessage` |
| `media: "file"` (legacy) | document upload | `sendDocument` (multipart) |
| `media: {type, file_id or link}` | that type | `sendPhoto`, `sendVoice`, ... |
| `media: file_id` | by its first letters | `sendPhoto`, `sendVoice`, ... |

`type` is `:photo`, `:video`, `:animation`, `:document`, `:audio`, `:voice`, `:video_note` or `:sticker`. A bare file_id is told by its first letters; Telegram doesn't promise them, so name the type where you know it. A link always needs the type.

**Examples:**

```elixir
# A name goes into HTML escaped: Telegram refuses the message for a "<" in it
%{chat_id: id, text: "<b>#{Sexy.Utils.Bot.escape_html(name)}</b>, hello!"}

# Text message with buttons
%{chat_id: id, text: "Pick:", kb: %{inline_keyboard: [[%{text: "Go", callback_data: "/go"}]]}}

# Photo by file_id
%{chat_id: id, text: "Nice photo", media: {:photo, "AgACAgIAAxk..."}}

# Voice message by file_id, photo by link
%{chat_id: id, media: {:voice, "AwACAgIAAxk..."}}
%{chat_id: id, media: {:photo, "https://example.com/cat.jpg"}}

# Upload from binary or from disk
%{chat_id: id, text: "Your report", upload_type: :document, file: csv_binary, filename: "report.csv"}
%{chat_id: id, text: "Look", upload_type: :photo, file: File.read!("p.jpg"), filename: "p.jpg"}
%{chat_id: id, text: "Clip", upload_type: :video, file: {:path, "/tmp/clip.mp4"}, filename: "clip.mp4"}

# Any other Bot API parameter
%{chat_id: id, text: "https://example.com", params: %{link_preview_options: %{is_disabled: true}}}
%{chat_id: id, text: "Quiet", params: %{disable_notification: true, protect_content: true}}

# Pass state to on_message_sent
%{chat_id: id, text: "Cart", update_data: %{screen: "cart", page: 1}}
```

### `send/2` options

`Sexy.Bot.send(object, opts)` sends an Object and manages the message lifecycle.

| Option | Default | Description |
|--------|---------|-------------|
| `update_mid: true` | `true` | Delete previous message, save new mid via Session |
| `update_mid: false` | — | Send without touching the current screen state |

```elixir
# Normal send — replaces current screen (default)
Sexy.Bot.build(%{chat_id: id, text: "Home"}) |> Sexy.Bot.send()

# Send without replacing — useful for secondary messages
Sexy.Bot.build(%{chat_id: id, text: "Tip of the day"}) |> Sexy.Bot.send(update_mid: false)
```

### Notifications

`Sexy.Bot.notify(chat_id, message, opts)` sends notification messages separate from the main screen flow. If the message has buttons (`kb:`), they stay, and those of the notification stand below them.

**Options:**

| Option | Default | Description |
|--------|---------|-------------|
| `replace: false` | `false` | **Overlay** — sends without replacing current screen, adds dismiss button |
| `replace: true` | — | **Replace** — becomes new active screen (mid updated via Session) |
| `navigate: {text, path}` | `nil` | Adds a button that calls `Session.handle_transit/3` and then deletes the notification. The path may have about 35 bytes |
| `navigate: {text, fn}` | `nil` | A button with `callback_data` of your own, `fn mid -> callback_data end`. Its press comes to `handle_query/1`: the notification stays, `handle_transit/3` isn't called. To delete it there, take the id from `callback_query.message`, not from the data |
| `dismiss_text: "text"` | `"OK"` | Custom dismiss button text |
| `extra_buttons: [[...]]` | `[]` | Additional button rows appended after navigate/dismiss |
| `after: seconds` | `nil` | Auto-delete notification after N seconds |

```elixir
# Overlay — dismiss button, current screen untouched
Sexy.Bot.notify(chat_id, %{text: "Done!"})

# Custom dismiss text
Sexy.Bot.notify(chat_id, %{text: "Saved!"}, dismiss_text: "Got it")

# Replace — becomes new active screen
Sexy.Bot.notify(chat_id, %{text: "Payment received!"}, replace: true)

# Navigate — click calls Session.handle_transit/3, then deletes the notification
Sexy.Bot.notify(chat_id, %{text: "New order!"},
  navigate: {"View Order", "/order id=123"}
)

# A button of your own, handled in handle_query/1, + extra buttons
Sexy.Bot.notify(chat_id, %{text: "Alert!"},
  navigate: {"Details", fn _mid -> "/alert id=7" end},
  extra_buttons: [[%{text: "Mute", callback_data: "/mute"}]]
)

# Auto-delete after 3 seconds
Sexy.Bot.notify(chat_id, %{text: "Saved!"}, after: 3)
```

### Payments (Telegram Stars)

Sexy supports Telegram Stars payments out of the box.

**1. Send an invoice:**

```elixir
Sexy.Bot.send_invoice(chat_id, "Premium Access", "Unlock all features", "premium_123", "XTR", [
  %{label: "Premium Access", amount: 100}
])
```

- `currency` must be `"XTR"` for Stars
- `prices` is a list of `%{label, amount}` maps

**2. Handle the payment flow:**

When a user confirms payment, Telegram sends a `pre_checkout_query`. By default Sexy auto-approves it. To add validation, implement the optional callback:

```elixir
@impl true
def handle_pre_checkout(update) do
  query = update.pre_checkout_query
  # validate payload, check inventory, etc.
  Sexy.Bot.answer_pre_checkout(query.id)
end
```

After payment succeeds, Telegram sends a message with `successful_payment`. Implement the optional callback to process it. After a crash of the server Telegram may send it a second time, so `activate` below has to look for the charge id before it credits anything:

```elixir
@impl true
def handle_successful_payment(update) do
  payment = update.message.successful_payment
  chat_id = update.message.chat.id
  # payment.telegram_payment_charge_id — for refunds
  # payment.total_amount — amount in Stars
  # payment.invoice_payload — your payload string
  MyApp.Payments.activate(chat_id, payment)
end
```

**3. Refund (if needed):**

```elixir
Sexy.Bot.refund_star_payment(user_id, telegram_payment_charge_id)
```

### TDL supervision tree

```
Sexy.TDL (Supervisor)
  |-- Sexy.TDL.Registry (ETS session storage)
  |-- Sexy.TDL.Workers (Elixir Registry, for your workers)
  |-- AccountVisor (DynamicSupervisor)
        |-- Riser per session (one_for_all)
              |-- Handler (JSON -> structs -> events)
              |-- Backend (port to tdlib_json_cli)
              |-- ...extra children from your app
```

Open a session with `Sexy.TDL.open/3`, close it with `Sexy.TDL.close/1`: it returns once TDLib has closed its database, in about a second. Before the app stops, `Sexy.TDL.close_all/1` closes all of them side by side. Each session gets its own supervision subtree. Pass `children: [MyWorker]` in opts to inject app-specific processes.

### Auto-generated types

Sexy has 3753 structs, made from the schema of **TDLib 1.8.72** ([tdlib/td@54c71aa](https://github.com/tdlib/td/commit/54c71aa51458b0e4ab6cab2fda1fb61a35ccf607)):

- `Sexy.TDL.Method.*` — 1139 API methods (GetMe, SendMessage, etc.)
- `Sexy.TDL.Object.*` — 2614 response types (UpdateNewMessage, User, Chat, etc.)

Your TDLib may be [older or newer](guides/tdl-quickstart.md#auto-generated-types): what has no struct comes as a map.

Regenerate for a different TDLib version: `mix sexy.tdl.generate_types /path/to/td_api.tl`
(run inside the sexy repository or a fork — in a consumer project the generated
modules would duplicate the ones compiled in the dependency; see UPGRADING.md).

---

## API Reference

### Sexy.Bot

[Bot Reference](guides/bot-reference.md): every call, what it takes and what it answers, what raises, and what the callbacks get.

### Sexy.TDL

| Function | Description |
|----------|-------------|
| `open(session, config, opts)` | Start TDLib session. Options: `app_pid`, `children`, `proxy`, `login` |
| `attach(session, pid)` | Another receiver for the events, the caller by default |
| `close(session)` | Close the database, stop TDLib and wait until it has left |
| `close_all(timeout)` | Close all sessions side by side: `%{closed: n, left: [names]}` |
| `transmit(session, msg)` | Send command to TDLib |
| `default_config()` | TDLib's parameters. Set `api_id`, `api_hash` and `database_directory`, the folder of the login |

### Sexy.Bot.Session callbacks

| Callback | Required | Description |
|----------|----------|-------------|
| `get_message_id(chat_id)` | yes | Return current active mid |
| `on_message_sent(chat_id, mid, type, update_data)` | yes | Save new active mid |
| `handle_command(update)` | yes | `/command` messages |
| `handle_query(update)` | yes | Button callbacks |
| `handle_message(update)` | yes | All other messages |
| `handle_chat_member(update)` | yes | The bot itself was blocked, unblocked, added to a group or removed from it |
| `handle_poll(update)` | no | Poll responses |
| `handle_transit(chat_id, cmd, query)` | no | Transit button clicks |
| `handle_pre_checkout(update)` | no | Payment pre-checkout (auto-approved if missing) |
| `handle_successful_payment(update)` | no | Successful payment notification |
| `handle_update(update)` | no | Every other kind: edited messages, posts in channels, inline queries, requests to join |

---

## Module Map

```
Sexy                        Namespace module
Sexy.Bot                    Bot API supervisor + public API
Sexy.Bots                   Holds the bots opened while the app runs
Sexy.Bot.Api                Telegram HTTP client
Sexy.Bot.Sender             Object -> Telegram + mid lifecycle
Sexy.Bot.Session            Behaviour: persistence + dispatch
Sexy.Bot.Notification       Overlay/replace notifications
Sexy.Bot.Poller             GenServer polling + routing
Sexy.Bot.Webhook            Plug for updates that Telegram brings to your site
Sexy.Bot.Dispatcher         Runs your callbacks, in order per chat
Sexy.TDL                    TDLib supervisor + open/close/transmit API
Sexy.TDL.Backend            Port to tdlib_json_cli binary
Sexy.TDL.Handler            JSON deserialization + event routing
Sexy.TDL.Registry           ETS session storage + worker discovery
Sexy.TDL.Binary             Finds tdlib_json_cli
Sexy.TDL.Riser              Per-account supervisor
Sexy.TDL.Object             2614 auto-generated TDLib object structs
Sexy.TDL.Method             1139 auto-generated TDLib method structs
Sexy.Utils                  Query parsing, formatting, type conversion
Sexy.Utils.Bot              Command parsing, pagination
Sexy.Utils.Object           Message struct + type detection
```

---

## Mix Tasks

| Task | Description |
|------|-------------|
| `mix sexy.tdl.setup` | Interactive TDLib configuration wizard |
| `mix sexy.tdl.generate_types [path]` | Regenerate Method/Object structs from td_api.tl (or legacy types.json) |

---

## License

MIT. The structs in `lib/tdl/object.ex` and `lib/tdl/method.ex` and their descriptions are made from
the schema of [TDLib](https://github.com/tdlib/td), which is under the Boost Software License 1.0:
`lib/tdl/LICENSE_1_0.txt`.
