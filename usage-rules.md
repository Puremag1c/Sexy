# Sexy — Telegram framework for Elixir

Rules for code that uses `:sexy` 1.x. `Sexy.Bot` is for bots on the Bot API, `Sexy.TDL` for
Telegram clients on TDLib, which log in as a user.

- Every call, what it answers and what raises: `deps/sexy/guides/bot-reference.md`. Look there
  before you write a call that this project doesn't have yet.
- Whole apps to start from: `deps/sexy/examples/stars_shop`, `many_bots` and `telegram_client`.
- What you know about Sexy from before 1.0 is wrong now. The changes: `deps/sexy/UPGRADING.md`.

## Updates and answers

- **Keys are atoms at every depth, in updates and in answers:** `update.message.chat.id`,
  `answer.result.message_id`. Strings fail without a word: `update["message"]` is `nil`, and a
  pattern with the string `"ok"` takes every success for a failure.
- **A field that Telegram leaves out is missing, not `nil`.** `update.message.text` raises for a
  photo, `from.username` for a person without one. Match on it, `%{message: %{text: text}}`, or
  read `from[:username]`. Give every callback a last clause for all the rest.
- **An answer is a map, not a tuple, and a refusal doesn't raise:** `%{ok: true, result: result}`
  or `%{ok: false, description: text}`. Calls that do more than ask Telegram, `Sexy.Bot.open/1`
  and `Sexy.Bot.download/2`, answer `{:ok, _}` or `{:error, reason}`.
- Parameters are a map, never a keyword list.
- **Don't make up a function for a method of the Bot API.** Any of them is
  `Sexy.Bot.request("pinChatMessage", %{chat_id: chat_id, message_id: id})`, and with a file
  `Sexy.Bot.request_multipart/3`.

## Screens

- **A chat has one message, its screen.** `Sexy.Bot.send/2` sends the next one, saves its id
  through `on_message_sent/4` and deletes the one before. Don't edit, delete or save a screen
  yourself.
- A message beside the screen is `Sexy.Bot.notify/3`, or `Sexy.Bot.send(screen, update_mid: false)`.
- A screen has the fields `chat_id`, `text`, `kb`, `media`, `upload_type`, `file`, `filename`,
  `entity`, `update_data` and `params`. Any other raises. Buttons are
  `kb: %{inline_keyboard: [[%{text: "Buy", callback_data: "/buy id=1"}]]}`, not `reply_markup:`.
  All else that Telegram knows goes into `params:`, `%{disable_notification: true}` for example.
- **The text of a screen is HTML, never Markdown.** What people have written, their names too,
  goes through `Sexy.Utils.Bot.escape_html/1`: for one `<` Telegram refuses the whole message.
  Labels of buttons are plain text, so don't escape those.
- `Sexy.Bot.send_message/1`, the one that takes a map, adds nothing, no `parse_mode` either.
- `file:` is the content of a file. One on the disk is `{:path, "/tmp/report.pdf"}`.

## Buttons

- `callback_data` is a command with values, 64 bytes at most:
  `"/buy " <> Sexy.Utils.stringify_query(%{id: 42})`. `Sexy.Utils.Bot.parse_command_and_query/1`
  reads it back: `{"buy", %{id: 42}}`. A text that somebody has typed stays in the database, and
  its id goes into the button.
- Every way through `handle_query/1` ends with
  `Sexy.Bot.answer_callback(update.callback_query.id, "", false)`, that of an unknown button too.
  Until then the button shows that it is loading.
- Check in the handler that this person may do this. Anybody can type a command.

## Handlers

- **An update is done when its handler has returned.** If the server stops or crashes before,
  Telegram brings it again: nothing is lost, and some updates come twice. A handler that raises is
  done too and isn't repeated, so save first and send after that.
- **Long work goes into a process of its own:** a report, a mailing, a slow service. A handler
  holds up its chat and others in the same queue. Use a `Task.Supervisor` of the app. Such work
  isn't repeated after a crash. So what must not get lost is a row in the database before the
  handler returns, and each start of the app takes up the rows that are still open.
- A handler has a process of its own that ends with it, and with it go its ETS tables, its
  `Process.put/2` and its timers to itself.
- `Sexy.Bot` is the last of the children, behind the Repo and all that handlers use. Behind it comes
  only what sends messages at its own start, and no handler may depend on that. One copy of the bot
  runs per token.
- After a 429 `Sexy.Bot.send/2` and `Sexy.Bot.notify/3` wait and try once more by themselves. An
  `error_code` of 400 or 403 stays, however often you ask: the person has blocked the bot, for
  example. With `executed: :unknown` Telegram may have done it, so repeat only what may come twice.
- Bots poll, and that needs no setup. For a webhook set `config :sexy, webhook: url,
  webhook_secret: secret` and `forward "/telegram", Sexy.Bot.Webhook`. Never call `setWebhook`.
- In tests the app starts no bot. A test starts its own, with `api_url:` of a stand-in.

## Money

- **A payment may come twice, so credit it once.** Hand over the goods in
  `handle_successful_payment/1` only. Save Telegram's `telegram_payment_charge_id` in a column with
  a unique index, by `Repo.insert_all(Payment, [row], on_conflict: :nothing, conflict_target: :charge_id)`:
  `{1, _}` is a new payment and `{0, _}` a repeat. `Repo.insert/2` says `{:ok, _}` to a repeat too.
  What the payment gives goes into the same transaction, and only after `{1, _}`.
- `handle_pre_checkout/1` checks and answers, nothing else, within 10 seconds and in every branch:
  `Sexy.Bot.answer_pre_checkout(id)`, or `Sexy.Bot.answer_pre_checkout(id, error: "Sold out")`.
- Stars are the currency `"XTR"` with one entry in `prices`, and `amount: 50` is 50 stars.

## Several bots

- Each has a `name:`. In a callback every call is made by the bot that got the update. Any other
  process has to name one: `Sexy.Bot.with_bot(name, fn -> ... end)`. That goes for a `Task` of a
  handler too: take `Sexy.Bot.current_bot()` before you start it.
- A person has the same `chat_id` with every bot, so save a screen by bot and chat.

## TDLib

- `Sexy.TDL` needs `config :sexy, tdlib: true` in `config.exs`, a bot doesn't. Sexy then takes the
  TDLib of the system while it is compiled. If there is none, it builds one from source, in 10 to 20
  minutes, once. After an update of TDLib run `mix deps.compile sexy --force`, once for each
  `MIX_ENV`. An app that has a program of its own names it in `config :sexy, tdlib_binary: "/path"`
  or in `SEXY_TDLIB_PATH`, and leaves `tdlib: true` out. "Get TDLib" in
  `deps/sexy/guides/tdl-quickstart.md` has the commands.
- **The 3753 structs of TDLib are not on HexDocs. Look them up in the source, don't guess a name
  or a field.** The two files have 2.6 MB, so never open them whole:

  ```sh
  # Which requests have to do with pinning?
  grep -oE 'Sexy\.TDL\.Method\.\w*Pin\w*' deps/sexy/lib/tdl/method.ex | sort -u
  # One request: what it does, its fields with their types, and the struct of the answer
  sed -n '/^defmodule Sexy.TDL.Method.SendMessage do/,/^end/p' deps/sexy/lib/tdl/method.ex
  # The type of a field. With a capital letter it is a group, and "One of:" names its structs
  sed -n '/^defmodule Sexy.TDL.Object.InputMessageContent do/,/^end/p' deps/sexy/lib/tdl/object.ex
  sed -n '/^defmodule Sexy.TDL.Object.InputMessageText do/,/^end/p' deps/sexy/lib/tdl/object.ex
  ```

  Requests are in `deps/sexy/lib/tdl/method.ex`. All that goes into them and all that comes back is
  in `deps/sexy/lib/tdl/object.ex`. Never send or match the struct of a group itself, it is empty.
- The ids of chats, users and messages are numbers. A field of the type `string` stays a string,
  also if it looks like a number.
- `Sexy.TDL.transmit/2` only sends, its `:ok` is no answer. The answer comes to the receiver as
  `{:recv, struct}`, a refusal as `{:recv, %Sexy.TDL.Object.Error{}}`. Put `"@extra": "my-id"` into
  the request, and the answer has it too.
- A receiver takes any `{:recv, _}`, `{:system_event, _type, _details}` and `{:proxy_event, _text}`.
  What a newer TDLib says and Sexy has no struct for is a map with strings for keys.
  After `{:system_event, :restarted, nil}` what was asked before gets no answer any more.
- Each account has a `database_directory` of its own that stays, never one under `/tmp`: its login
  is in there.
