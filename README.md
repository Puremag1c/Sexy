<p align="center">
  <a href="https://hex.pm/packages/sexy"><img src="https://img.shields.io/hexpm/v/sexy?style=flat-square&color=blueviolet" alt="Hex.pm" /></a>
  <img src="https://img.shields.io/badge/elixir-%3E%3D%201.17-blueviolet?style=flat-square" />
  <img src="https://img.shields.io/badge/telegram-bot%20api%20%2B%20tdlib-26A5E4?style=flat-square&logo=telegram&logoColor=white" />
  <img src="https://img.shields.io/badge/license-MIT-green?style=flat-square" />
</p>

<h1 align="center">Sexy</h1>

<p align="center">
  <b>Telegram framework for Elixir — bots and userbots from one dependency</b><br/>
  <sub>Sexy.Bot for Bot API. Sexy.TDL for TDLib. Use one or both.</sub>
</p>

---

## What is Sexy?

Sexy is a Telegram framework with two engines:

- **Sexy.Bot** — Bot API with a single-message UI pattern. Every screen replaces the previous one, creating an app-like experience inside Telegram.
- **Sexy.TDL** — TDLib integration for userbot sessions. Manages port to `tdlib_json_cli`, deserializes JSON into Elixir structs, routes events to your app.

Both can run in the same application simultaneously.

---

## Quick Start: Bot API

### 1. Add dependency

```elixir
# mix.exs
defp deps do
  [{:sexy, "~> 0.16"}]
end
```

### 2. Start in your supervision tree

```elixir
children = [
  MyApp.Repo,
  # After everything its handlers use: at a stop they finish their work first
  {Sexy.Bot, token: "123456:ABC-DEF...", session: MyApp.Session},
]
```

An update is confirmed to Telegram once its handler has finished, so a deploy loses none. The bot takes up to 20 s for that: give the app at least 45 s to stop. See [Stops, crashes and repeated updates](#stops-crashes-and-repeated-updates).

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
  def handle_chat_member(update), do: :ok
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

## Quick Start: TDLib (Userbots)

### 1. Add to supervision tree

```elixir
children = [
  Sexy.TDL,
  # optionally alongside Sexy.Bot:
  {Sexy.Bot, token: "...", session: MyApp.Session},
]
```

The `tdlib_json_cli` binary is downloaded automatically for your platform on
first start (pinned and checksum-verified via `priv/tdlib/manifest.json`).
Prefetch it in CI/Docker with `mix sexy.tdl.install`, or use your own build
with `tdlib_binary: "/path/to/tdlib_json_cli"` — a configured path is
authoritative and never falls back to auto-download.

### 2. Open a session

```elixir
config = %{Sexy.TDL.default_config() |
  api_id: "12345",
  api_hash: "abc123",
  database_directory: "/var/lib/my_app/tdlib/my_account"
}

Sexy.TDL.open("my_account", config, app_pid: self())
```

### 3. Handle events

```elixir
# TDLib asks for its parameters first and does nothing until the app sends them.
# The whole login: guides/tdl-quickstart.md
def handle_info({:recv, %Sexy.TDL.Object.UpdateAuthorizationState{
      authorization_state: %Sexy.TDL.Object.AuthorizationStateWaitTdlibParameters{}
    }}, config) do
  Sexy.TDL.transmit("my_account", config)
  {:noreply, config}
end

def handle_info({:recv, struct}, state) do
  # TDLib object as Elixir struct (e.g. %Sexy.TDL.Object.UpdateNewMessage{})
end

def handle_info({:proxy_event, text}, state) do
  # proxychains output
end

def handle_info({:system_event, type, details}, state) do
  # :port_exited — tdlib died, the session is restarting
end
```

If this process may crash and come back while the session goes on, let it take the events over with `Sexy.TDL.attach/2`.

### 4. Send commands

```elixir
Sexy.TDL.transmit("my_account", %Sexy.TDL.Method.GetMe{})
Sexy.TDL.transmit("my_account", %Sexy.TDL.Method.SendMessage{
  chat_id: 123456,
  input_message_content: %Sexy.TDL.Object.InputMessageText{
    text: %Sexy.TDL.Object.FormattedText{text: "Hello from userbot!"}
  }
})
```

---

## Concepts

### Single-message pattern (Bot)

```
User clicks button  ->  new message sent  ->  old message deleted  ->  state saved
```

Every chat has one active screen. `Sexy.Bot.send/1` handles the full cycle: detect content type, call Telegram API, delete previous message via `Session.get_message_id/1`, save new mid via `Session.on_message_sent/4`.

### Stops, crashes and repeated updates

Sexy confirms an update to Telegram after your handler has finished. What this means for an app:

- **A deploy loses nothing.** At a stop the bot takes no new updates and lets the handlers finish, up to 20 s. Give the app at least 45 s to stop (`TimeoutStopSec` of systemd, `stop_grace_period` of Docker Compose, 10 s by default), and put `Sexy.Bot` after your Repo in the supervision tree.
- **After a crash some updates come twice.** Telegram can only be told "everything up to here", so it also repeats updates that were finished behind an unfinished one. Whatever moves money has to recognize a repeat: a payment by `telegram_payment_charge_id`, a "confirm" button by the status it changes.
- **A handler that raises has finished.** It is logged and not repeated.
- **What people write stays out of the log.** Messages are logged in full at the level `debug` only, above it by chat, type and reason. The words of an exception itself stay: `raise "no user #{name}"` is logged as it is.
- **Updates of one chat are handled in order.** The chats are spread over at least 16 queues (more on a server with more cores), and a slow handler holds up its whole queue. Long work belongs in a process of its own.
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
| `text` | string | `""` | Message text or caption (HTML supported) |
| `media` | `{type, file_id or link}`/string/nil | `nil` | What to send (see table below) |
| `kb` | map | `%{inline_keyboard: []}` | Telegram reply markup |
| `entity` | list | `[]` | Telegram entities (bold, links, etc.). When non-empty, `parse_mode` is omitted |
| `update_data` | map | `%{}` | App-specific data passed to `Session.on_message_sent/4` |
| `file` | binary/`{:path, path}`/nil | `nil` | File content, or `{:path, path}` to upload a file from disk. A plain string is content, not a path |
| `filename` | string/nil | `nil` | Filename for multipart uploads |
| `upload_type` | atom/nil | `nil` | `:photo`, `:video`, `:animation`, `:document` — forces multipart upload |
| `params` | map | `%{}` | Extra Bot API parameters merged into the `send*` request (any content type) |

`build/1` raises `KeyError` on a key that is not a field — nothing is dropped silently.

**Content type detection** — `upload_type` wins, otherwise falls back to `media`:

| Condition | Sent as | API method |
|-----------|---------|------------|
| `upload_type: :photo` | photo upload | `sendPhoto` (multipart) |
| `upload_type: :video` | video upload | `sendVideo` (multipart) |
| `upload_type: :animation` | animation upload | `sendAnimation` (multipart) |
| `upload_type: :document` | document upload | `sendDocument` (multipart) |
| `media: nil` | text message | `sendMessage` |
| `media: "file"` (legacy) | document upload | `sendDocument` (multipart) |
| `media: {type, file_id or link}` | that type | `sendPhoto`, `sendVoice`, ... |
| `media: file_id` | by its first letters | `sendPhoto`, `sendVoice`, ... |

`type` is `:photo`, `:video`, `:animation`, `:document`, `:audio`, `:voice`, `:video_note` or `:sticker`. A bare file_id is told by its first letters; Telegram doesn't promise them, so name the type where you know it. A link always needs the type.

**Examples:**

```elixir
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

`Sexy.Bot.notify(chat_id, message, opts)` sends notification messages separate from the main screen flow.

**Options:**

| Option | Default | Description |
|--------|---------|-------------|
| `replace: false` | `false` | **Overlay** — sends without replacing current screen, adds dismiss button |
| `replace: true` | — | **Replace** — becomes new active screen (mid updated via Session) |
| `navigate: {text, path}` | `nil` | Adds a button that deletes the notification and calls `Session.handle_transit/3` |
| `navigate: {text, fn}` | `nil` | Same, but with a function `fn mid -> callback_data end` for custom routing |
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

# Navigate — click deletes notification, calls Session.handle_transit/3
Sexy.Bot.notify(chat_id, %{text: "New order!"},
  navigate: {"View Order", "/order id=123"}
)

# Navigate with custom callback + extra buttons
Sexy.Bot.notify(chat_id, %{text: "Alert!"},
  navigate: {"Details", fn mid -> "/show mid=#{mid}" end},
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

Sexy targets **TDLib 1.8.66** ([tdlib/td@d8d46df](https://github.com/tdlib/td/commit/d8d46dfab55f40e2fcf30fc5cc7cd5950abe99e2)) and ships 3380 structs generated from its schema:

- `Sexy.TDL.Method.*` — 1010 API methods (GetMe, SendMessage, etc.)
- `Sexy.TDL.Object.*` — 2370 response types (UpdateNewMessage, User, Chat, etc.)

The pinned version, TDLib commit, and binary checksums live in `priv/tdlib/manifest.json`.
Regenerate for a different TDLib version: `mix sexy.tdl.generate_types /path/to/td_api.tl`
(run inside the sexy repository or a fork — in a consumer project the generated
modules would duplicate the ones compiled in the dependency; see UPGRADING.md).

---

## API Reference

### Sexy.Bot

| Function | Description |
|----------|-------------|
| `build(map)` | Map -> Object struct |
| `send(object, opts)` | Send to Telegram, manage mid lifecycle |
| `notify(chat_id, msg, opts)` | Notification with dismiss/navigate |
| `send_message(chat_id, text)` / `send_message(params)` | Send text message |
| `send_photo(params)` / `send_photo(chat_id, file, name, text, kb)` | Send photo by file_id or link, or upload it |
| `send_video(params)` / `send_video(chat_id, file, name, text, kb)` | Send video by file_id or link, or upload it |
| `send_animation(params)` / `send_animation(chat_id, file, name, text, kb)` | Send animation by file_id or link, or upload it |
| `send_document(chat_id, file, name, text, kb)` | Send document (multipart upload) |
| `send_poll(params)` | Send a poll |
| `send_dice(chat_id, emoji)` | Send a dice animation |
| `send_chat_action(chat_id, action)` | Show "typing" and the like |
| `edit_text(params)` | Edit message text |
| `edit_reply_markup(params)` | Edit buttons |
| `edit_media(params)` | Edit the media of a message |
| `forward_message(params)` | Forward a message |
| `copy_message(chat_id, from_chat_id, mid)` | Copy a message to another chat |
| `delete_message(chat_id, mid, opts)` | Delete message. `after: seconds` for delayed deletion |
| `answer_callback(id, text, alert)` / `answer_callback(params)` | Answer callback query |
| `send_invoice(chat_id, title, desc, payload, cur, prices)` | Telegram Stars payment |
| `answer_pre_checkout(id)` / `answer_pre_checkout(id, error: "Sold out")` | Approve a payment, or refuse it with words for the buyer |
| `refund_star_payment(user_id, charge_id)` | Refund a Stars payment |
| `get_me()` | The bot itself |
| `health()` | When Telegram last answered the bot, and the last error. For your health check |
| `get_chat(chat_id)` / `get_chat_member(chat_id, user_id)` | Chat, member of a chat |
| `get_user_photo(user_id)` | file_id of a user's profile photo |
| `download(file_id, opts)` | The content of a file by its file_id. Options: `max_bytes`, `timeout` |
| `set_commands("start - Launch, help - Help")` / `delete_commands()` | The bot's menu |
| `get_updates(offset)` | What the poller calls. Don't call it next to a running bot |
| `request(method, params)` | Any Telegram Bot API method |
| `request_multipart(method, {field, file, name}, params)` | Upload a file with any method |

`params` is a map with the parameters of the Telegram method, sent as it is: `%{chat_id: 123, text: "hi"}`. `kb` is the reply markup, a map as well. JSON strings still work where they did before 0.16. The calls return Telegram's answer as a map, `%{"ok" => true, "result" => ...}` or `%{"ok" => false, "description" => ...}`. Four don't: `get_user_photo` returns the file_id or `nil`, `get_updates` `{:ok, updates}` or `{:error, reason}`, `download` `{:ok, content}` or `{:error, reason}`, and `delete_message` with `after:` doesn't wait for the answer.

### Sexy.TDL

| Function | Description |
|----------|-------------|
| `open(session, config, opts)` | Start TDLib session. Options: `app_pid`, `children`, `proxy` |
| `attach(session, pid)` | Another receiver for the events, the caller by default |
| `close(session)` | Close the database, stop TDLib and wait until it has left |
| `close_all(timeout)` | Close all sessions side by side: `%{closed: n, left: [names]}` |
| `transmit(session, msg)` | Send command to TDLib |
| `default_config()` | Base TDLib config template |

### Sexy.Bot.Session callbacks

| Callback | Required | Description |
|----------|----------|-------------|
| `get_message_id(chat_id)` | yes | Return current active mid |
| `on_message_sent(chat_id, mid, type, update_data)` | yes | Save new active mid |
| `handle_command(update)` | yes | `/command` messages |
| `handle_query(update)` | yes | Button callbacks |
| `handle_message(update)` | yes | Text messages |
| `handle_chat_member(update)` | yes | Join/leave events |
| `handle_poll(update)` | no | Poll responses |
| `handle_transit(chat_id, cmd, query)` | no | Transit button clicks |
| `handle_pre_checkout(update)` | no | Payment pre-checkout (auto-approved if missing) |
| `handle_successful_payment(update)` | no | Successful payment notification |

---

## Module Map

```
Sexy                        Namespace module
Sexy.Bot                    Bot API supervisor + public API
Sexy.Bot.Api                Telegram HTTP client
Sexy.Bot.Sender             Object -> Telegram + mid lifecycle
Sexy.Bot.Session            Behaviour: persistence + dispatch
Sexy.Bot.Notification       Overlay/replace notifications
Sexy.Bot.Poller             GenServer polling + routing
Sexy.Bot.Dispatcher         Runs your callbacks, in order per chat
Sexy.TDL                    TDLib supervisor + open/close/transmit API
Sexy.TDL.Backend            Port to tdlib_json_cli binary
Sexy.TDL.Handler            JSON deserialization + event routing
Sexy.TDL.Registry           ETS session storage + worker discovery
Sexy.TDL.Binary             Finds or downloads tdlib_json_cli
Sexy.TDL.Riser              Per-account supervisor
Sexy.TDL.Object             2370 auto-generated TDLib object structs
Sexy.TDL.Method             1010 auto-generated TDLib method structs
Sexy.Utils                  Query parsing, formatting, type conversion
Sexy.Utils.Bot              Command parsing, pagination
Sexy.Utils.Object           Message struct + type detection
```

---

## Mix Tasks

| Task | Description |
|------|-------------|
| `mix sexy.tdl.setup` | Interactive TDLib configuration wizard |
| `mix sexy.tdl.install` | Prefetch the prebuilt tdlib_json_cli binary (CI/Docker) |
| `mix sexy.tdl.generate_types [path]` | Regenerate Method/Object structs from td_api.tl (or legacy types.json) |

---

## License

MIT
