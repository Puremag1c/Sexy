# Bot Reference

What every call of `Sexy.Bot` takes and what it answers. The exact types are in the specs of
`Sexy.Bot`. What has changed from version to version stands at the top of
[Upgrading](../UPGRADING.md).

## Where is what

| Module | For |
|---|---|
| `Sexy.Bot` | Everything an app calls |
| `Sexy.Bots` | The place in the supervision tree for bots that are opened while the app runs |
| `Sexy.Bot.Webhook` | The address on your site where Telegram brings the updates, if the bots don't poll |
| `Sexy.Bot.Session` | The callbacks an app implements |
| `Sexy.Utils.Object` | The fields of a screen, for `send/2` and `notify/3` |
| `Sexy.Bot.Notification` | The options of `notify/3` |
| `Sexy.Utils.Bot`, `Sexy.Utils` | Commands, values in buttons, parts of a message |
| `Sexy.Bot.Api` | The same calls, behind `Sexy.Bot`, and `with_429_retry/1`: waits and tries once more after a 429 |

## Rules for every call

1. **Parameters are a map**, `%{chat_id: 123, text: "hi"}`. `params` goes to Telegram as it
   is: nothing is added, no `parse_mode` either. The JSON of the map, as a string, works too.
2. **A screen is a map** with the fields of an Object. `build/1` turns it into a struct and
   tells a misspelled field; `send/2` and `notify/3` do that by themselves.
3. **A chat** is an id or the `"@name"` of a public channel or group. With a name use
   `send(screen, update_mid: false)`: a channel has no screen, and the callbacks that keep one
   expect an id.
4. **Buttons** are a map, `%{inline_keyboard: [[%{text: "Yes", callback_data: "/yes"}]]}`.
5. **A file** to upload is its content, or `{:path, path}` for one on the disk. A plain string
   is content, never a path.
6. **Keys are atoms**, at every depth, in Telegram's answers, `answer.result.message_id`, and in
   updates, `update.message.chat.id`. JSON that you decode yourself is not Sexy's: it has the
   strings that `Jason.decode!/1` gives.
7. **A refusal is an answer, not an exception:** `%{ok: false, description: "..."}`. So are a
   timeout, a lost connection and a file that can't be read. Only if it was Telegram that
   refused, there is an `:error_code`, so read it as `answer[:error_code]` or in a pattern.
8. **`executed: :unknown`** stands in a refusal after which nobody knows whether Telegram has done
   what it was asked: after a timeout, a lost connection, an error 500. Sexy doesn't repeat such a
   call, a message might come twice. After any other refusal nothing was done.
9. **A mistake in the code raises**, see [below](#what-raises).

## Calls

"Answer" is Telegram's answer by rule 6 and 7.

### Screens

| Call | Gives |
|---|---|
| `send(screen, update_mid: true)` | Answer. For a list of screens a list of answers, in order |
| `notify(chat_id, screen, opts)` | Answer. `ok: false` with a `:result`: sent, but without its buttons |
| `build(map)` | An Object. For a list of maps a list of Objects |

### Messages

| Call | Gives |
|---|---|
| `send_message(chat_id, text)` | Answer. The text is HTML |
| `send_message(params)` | Answer |
| `send_photo(params)`, `send_video(params)`, `send_animation(params)` | Answer. By file_id or link |
| `send_photo(chat_id, file, filename, caption, kb)`, the same for `send_video`, `send_animation` and `send_document(chat_id, file, filename, caption, kb)` | Answer. Uploads the file, the caption is HTML |
| `send_poll(params)`, `forward_message(params)` | Answer |
| `send_dice(chat_id, emoji)`, `send_chat_action(chat_id, action)` | Answer |
| `copy_message(chat_id, from_chat_id, message_id)` | Answer |
| `edit_text(params)`, `edit_reply_markup(params)`, `edit_media(params)` | Answer |
| `delete_message(chat_id, message_id)` | Answer |
| `delete_message(chat_id, message_id, after: seconds)` | `{:ok, pid}` at once; a failure is in the log |
| `answer_callback(id, text, alert)`, `answer_callback(params)` | Answer |

### Payments

| Call | Gives |
|---|---|
| `send_invoice(chat_id, title, description, payload, currency, prices)` | Answer. `prices` is a list of `%{label: "Premium", amount: 100}` |
| `answer_pre_checkout(id)` | Answer. Approves |
| `answer_pre_checkout(id, error: "Sold out")` | Answer. Refuses, with words for the buyer |
| `refund_star_payment(user_id, charge_id)` | Answer |

### Chats, users, files

| Call | Gives |
|---|---|
| `get_me()`, `get_chat(chat_id)`, `get_chat_member(chat_id, user_id)` | Answer |
| `get_user_photo(user_id)` | A file_id, or `nil`: no photo, or a failure, which is in the log |
| `download(file_id, max_bytes: 20_971_520, timeout: 60_000)` | `{:ok, content}`, `{:error, :too_big}` or `{:error, answer}` |
| `set_commands("start - Launch, help - Help")`, `delete_commands()` | Answer |
| `set_commands([%{command: "start", description: "Launch"}])` | Answer. The same as a list |

### Several bots

| Call | Gives |
|---|---|
| `open(token: token, session: module, name: name, api_url: url)` | `{:ok, name}`, `{:error, {:already_started, pid}}`, or `{:error, :no_token}` for a token that is `nil` or empty. Without a `name:` it is the number of the bot, and `{:error, :bad_token}` if the token doesn't begin with a number and a colon. Needs `Sexy.Bots` in your supervision tree. The options are those of `{Sexy.Bot, ...}`, `webhook:` is the fifth |
| `close(name)` | `:ok` once its handlers have finished, or `{:error, :not_found}`, also for a bot that `open` hasn't started. Removes the bot's webhook |
| `with_bot(name, fun)` | What `fun` returns. The calls in it are this bot's |
| `current_bot()` | The name of the bot whose update is handled, or `nil` |
| `list()` | The names of the bots that run |
| `whereis(name)` | The pid of the bot, or `nil` |

[How they go together](bot-quickstart.md#several-bots).

### Anything else

| Call | Gives |
|---|---|
| `request(method, params, timeout: 15_000)` | Answer. Any method by [Telegram's name](https://core.telegram.org/bots/api#available-methods) |
| `request_multipart(method, {field, file, filename}, params, timeout: 20_000)` | Answer. Any method that takes a file. `params` is a map, not JSON: they travel as fields of a form |
| `healthy?()`, of several bots `healthy?(name)` | `true` if Telegram has answered within the last minute, no other copy of the bot polls, and the bot has caught up within two minutes |
| `health()`, of several bots `health(name)` | `%{last_ok_at: at, last_error_at: at, last_error: reason, behind_since: at}`, `nil` for what hasn't happened, and all of them for a bot that isn't running |
| `get_updates(offset)` | `{:ok, updates}` or `{:error, reason}`. For the poller: don't call it next to a running bot |

## What raises

| Exception | When |
|---|---|
| `KeyError` | A screen with a field that an Object doesn't have |
| `ArgumentError` | An option the function doesn't know, or a `timeout:` that is no number of milliseconds |
| `ArgumentError` | A screen, alone or in a list of which none is sent then, with `upload_type:` but no `file:`, with an `upload_type:` other than `:photo`, `:video`, `:animation` and `:document`, or with `params:` that name a field Sexy sets itself |
| `ArgumentError` | `answer_pre_checkout` with an `error:` that is `nil` or empty: it must not approve |
| `KeyError` | At the start: `token:` or `session:` is missing |
| `ArgumentError` | At the start: the token is `nil` or empty (`open` answers `{:error, :no_token}` for it), `session:` is no module that is there, or `api_url:` is no address |
| `ArgumentError` | At the start: the webhook, in `config :sexy` or in `webhook:`, is no address (an empty string isn't one), or `:plug` is missing |
| `ArgumentError` | At the start: a bot with a webhook, but no `webhook_secret:` in `config :sexy`, or one shorter than 32 characters |
| `ArgumentError` | At the start: a bot without a `name:` next to others |
| `ArgumentError` | `open` without `Sexy.Bots` |
| `ArgumentError` | With a bot that has a name: a call outside of a callback and of `with_bot`, or `with_bot` for a bot that isn't running |
| `ArgumentError` | `set_commands` with a text that isn't `"command - description, ..."` |
| `ArgumentError` | Any call to Telegram while the bot isn't running |
| `FunctionClauseError` | `params` that are neither a map nor a string, a keyword list for example. `request_multipart` takes one |
| `BadMapError` | `notify` with a message that isn't a map |
| `Jason.EncodeError` | A text that is no valid UTF-8: cut with `binary_part/3` in the middle of a letter. `String.slice/3` cuts between letters. With an upload it goes to Telegram as it is, and Telegram refuses it |
| `Protocol.UndefinedError` | A value in `params` that JSON doesn't have, a pid for example |

## What the callbacks get

Every callback of `Sexy.Bot.Session` for an update gets the whole update, atoms for keys (for
fields newer than Sexy see [Webhook](bot-quickstart.md#webhook)). What it returns is ignored.

| Update | Callback | Without it |
|---|---|---|
| `message`, the text starts with `/`, and not for another bot: `/start@other_bot` | `handle_command(update)` | required |
| `message`, any other | `handle_message(update)` | required |
| `callback_query` | `handle_query(update)` | required |
| `my_chat_member` | `handle_chat_member(update)` | required |
| `message` with `successful_payment` | `handle_successful_payment(update)` | a warning with the id of the payment and of the payer |
| `pre_checkout_query` | `handle_pre_checkout(update)` | the payment is approved |
| `poll`, `poll_answer` | `handle_poll(update)` | a line in the log |
| the button of `notify/3` with `navigate:` | `handle_transit(chat_id, command, query)` | a warning in the log, the message stays |
| any other kind | `handle_update(update)` | a warning in the log |

Two more keep the id of the current screen: `get_message_id(chat_id)` returns it, or `nil`, and
`on_message_sent(chat_id, message_id, type, update_data)` saves it.
