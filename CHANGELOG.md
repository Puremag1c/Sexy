# Changelog

## 1.1.0

Bots stay as they are.

**If you use `Sexy.TDL` and name no program of your own, put `config :sexy, tdlib: true` into `config.exs` before you update:** Sexy doesn't download TDLib any more. `"~> 1.0"` in your `mix.exs` lets this version in, and without TDLib the app doesn't start. To go on with the one that Sexy has downloaded takes two lines: [TDLib is no longer downloaded](UPGRADING.md#tdlib-is-no-longer-downloaded).

### Added

- `config :sexy, tdlib: true` gets TDLib ready while Sexy is compiled. It takes the one of your system, from Homebrew or from Debian. If there is none, it builds one from Telegram's source, in 10 to 20 minutes, once. Without this line Sexy leaves TDLib alone: a bot needs none. [Get TDLib](guides/tdl-quickstart.md#get-tdlib).

### Changed

- **Breaking for `Sexy.TDL`:** TDLib comes only if the app asks for it, with the line above. Until now Sexy downloaded a ready program of 50 MB that its author had built, and you had to trust that. Now TDLib is that of your system or of Telegram's source, and the small program between it and Sexy is made on your machine from one file that you can read, `c_src/tdlib_json_cli.c`. Whoever names a program of their own already, in `config :sexy, :tdlib_binary` or in `SEXY_TDLIB_PATH`, goes on as before. The new program takes JSON only, no line like `verbose 2`: TDLib's method `setLogVerbosityLevel` does that.
- What Sexy has no struct for reaches your app, as a map with strings for keys: `{:recv, %{"@type" => "updateSomethingNew"}}`. Until now such an event was dropped. So your TDLib may be newer than the structs. **Your receiver needs a last clause for any `{:recv, _other}`.** The log names each such type once, at the level `info`. It was a warning each time.
- The structs are those of TDLib 1.8.72, 3753 in place of 3380. Telegram has renamed a few on the way, for gifts and stories: [the list](UPGRADING.md#the-structs-of-a-newer-tdlib). A TDLib that is older than the structs ignores a new field of a request, without an error.
- If the program can't start, the log says which one it is, also if it ends without a word.
- `mix sexy.tdl.setup` says whether TDLib is there, and doesn't ask for the path of a program any more. It writes `tdlib: true` into the config, unless your app names a program of its own.

### Removed

- `mix sexy.tdl.install`. In a Dockerfile it fails now, and says what takes its place.
- `target/0` of `Sexy.TDL.Binary`, and all of its `manifest/0` but the version and the commit. Its `find/0`, `resolve!/0` and `ensure_installed/0` look for the program that Sexy has made, no longer into the cache, and `ensure_installed/0` only checks.

## 1.0.3

Your code stays as it is.

### Changed

- The docs say what `Sexy.TDL` is for: building Telegram clients. The example of one is in `examples/telegram_client` now, and on the page [A Telegram client that looks for words](https://hexdocs.pm/sexy/example-telegram-client.html).

## 1.0.2

### Changed

- The packages `base62` and `custom_base` don't come with Sexy any more. `Sexy.Utils.stringify_uuid/1` and `normalize_uuid/1` do without them and give the same strings, so the buttons that are already in chats go on working. If your own code calls `Base62`, add `{:base62, "~> 1.2"}` to your deps: it was there only because Sexy brought it.

### Fixed

- Whoever installed Sexy saw a warning about single-quoted strings. It came from `base62`.

## 1.0.1

Your code stays as it is. New is what stands around the calls: rules for coding agents, whole apps to start from, and an honest word on when to take another library.

### Added

- `usage-rules.md` tells a coding agent what it would get wrong with Sexy: keys, texts, payments, long work, and how to look up a TDLib struct. It comes with the package, and [usage_rules](https://hexdocs.pm/usage_rules) puts it into your `AGENTS.md`. See [Coding agents](https://hexdocs.pm/sexy/readme.html#coding-agents).
- Three examples, each a whole app with tests: [a shop on Telegram Stars](https://hexdocs.pm/sexy/example-stars-shop.html), [many bots in one app](https://hexdocs.pm/sexy/example-many-bots.html) and [a Telegram client](https://hexdocs.pm/sexy/example-telegram-client.html). They are in the package too.
- [Sexy vs ExGram vs Telegex](guides/comparison.md): what each of them does better, and what happens to an update in each.
- The text of a TDLib request names the struct of its answer. The text of a group like `MessageSender` names the structs that belong to it: its own struct is empty, and nothing said so.

### Fixed

- The texts of the TDLib structs called the ids of chats, users and messages strings. They are numbers, and always came as numbers. A test now compares the texts with what TDLib sends.
- The page on payments said that a unique index recognizes a payment that comes twice, but not how the code sees it. `Repo.insert/2` with `on_conflict: :nothing` answers `{:ok, _}` to a repeat too, so an app that credits after it credits twice. `Repo.insert_all/3` answers `{1, _}` or `{0, _}`. **If you take payments, look at yours.**

## 1.0.0

**Breaking:** Telegram's answers have atoms for keys, like updates. Code that matches on `"ok"` goes on compiling and takes every answer for a failure, so follow [UPGRADING.md](UPGRADING.md) step by step.

One app can run several bots, also bots that are opened while it runs. Telegram can bring the updates to your site instead of being polled. Every call takes a map, a payment can be refused, and a file that somebody has sent is one call away.

### Security

- **If a bot of yours has buttons in a group or a channel, upgrade.** In every version up to 0.15.0 the built-in commands `/_delete` and `/_transit` trusted the id of a message that came with a press. So whoever can press a button there could have the bot delete another message of that chat: one of its own, and as an administrator with the right to delete messages anybody's. Now they delete the message they are on, and no other. It doesn't matter whether your app uses `notify/3`. Until you upgrade, take that right from the bot. [UPGRADING.md](UPGRADING.md#the-button-of-a-notification-deletes-its-own-message-only) says what changes for buttons written by hand.
- The bot's token was in the log when a supervisor reported a crash of the bot or of one of its parts, and in the error for a misspelled option.
- No error at the start of a bot shows its token, whichever option is missing or wrong, and neither does the answer of a call whose connection has crashed. `Sexy.TDL.open/3` without a running `Sexy.TDL` leaves the parameters of the account out of its exit.

### Added

- Several bots in one app. Those known beforehand have a `:name`, `{Sexy.Bot, name: :admin, ...}`. `Sexy.Bot.open/1` and `close/1` start and stop others while the app runs, as many as there are, under `Sexy.Bots`. A token that is `nil` or empty is `{:error, :no_token}` there, and one that has no number to name the bot by is `{:error, :bad_token}`: rows of data and not mistakes in the code. One of them that keeps failing stops alone, and the log names it. If Sexy's own registry of the names fails, the bots are started anew, and what they were handling is handled again. A callback sends by the bot that got the update, and `current_bot/0` names it. Everywhere else `with_bot/2` does, and a call that names none raises, so nothing is sent by the wrong bot. Queues, updates in work, stops and crashes are each bot's own. The log names the bot. A bot without a name is the only one of its app and works as before.
- Webhooks. `config :sexy, webhook: System.get_env("WEBHOOK_URL"), webhook_secret: System.get_env("WEBHOOK_SECRET")` and `forward "/telegram", Sexy.Bot.Webhook` in the router, once for all bots. Each bot tells Telegram the address and a secret of its own, made with that key of the app, by which its updates are known and forged ones refused. Without the key a bot with a webhook doesn't start. An update isn't lost with the server: Telegram hears that an update has come through after its handler has finished. The order holds within a kind of update, messages of a chat or presses of a person: Telegram brings each kind by itself. A handler that hangs doesn't make the bot deaf: 40 updates that wait behind such handlers are let go, with an error in the log, as a bot that polls does it. The bot looks after the address every 30 seconds, sets it again if somebody has changed it or has set it without the secret, and says in the log and in `health/0` if Telegram can't reach it. `close/1` removes the webhook of its bot, a stop of the app leaves it. Without the setting the bots poll as before. Needs `:plug`, an optional dependency.
- `:behind_since` in `Sexy.Bot.health/0`: since when the bot hasn't caught up with its updates. After two minutes an error in the log names the update that has waited the longest, the callback and the place in the code where its handler stands, for each queue by itself. So a handler that hangs is seen, and a chat that writes faster than its handler works. With a webhook the bot knows of what Telegram has brought, not of what waits there for its turn in a chat.
- A stop says in the log for how many updates it waits. If it runs out of time, it says how many Telegram brings again, finished ones among them, and which are lost or may be.
- `Sexy.Bot.download/2`: the content of a file by its `file_id`, up to `max_bytes`, within `timeout`.
- `Sexy.Bot.answer_pre_checkout(id, error: "Sold out")` refuses a payment with words for the buyer. An `:error` that is `nil` or empty raises, so that it never approves.
- `Sexy.Bot.request_multipart/3`: upload a file with any method. It was in `Sexy.Bot.Api` only.
- Parameters that TDLib refuses (a wrong `api_id`, the wrong key of the database) are an error in the log with TDLib's reason.
- `{:system_event, :restarted, nil}`: a TDLib session has started again, whatever the reason. What the TDLib before was asked gets no answer any more. The app heard of a program that had died by itself, not of the other restarts. **A receiver that takes `:port_exited` only, as the page of `Sexy.TDL` showed it, has to take any type.**
- `Sexy.Utils.Bot.escape_html/1` makes a name, or anything else that people have written, fit for HTML. Telegram refuses a message for a single `<` in it. The log of such a refusal names the function.
- `executed: :unknown` in an answer: nobody knows whether Telegram has done what it was asked, after a timeout, a lost connection or an error 500. After any other refusal nothing was done, and the call may be repeated.
- `request/3` and `request_multipart/4` take a `:timeout`.
- `Sexy.Bot.healthy?/0`: is all well with the bot? `health/0` in one word, for the health page of an app.
- `handle_update/1`, an optional callback for every kind of update that has none of its own: edited messages, posts in channels, inline queries, requests to join a chat. They were a warning in the log and no more.
- `mix sexy.tdl.install --to PATH` puts TDLib's program where an image or a release wants it. [Three lines in the Dockerfile](guides/tdl-quickstart.md#docker), and no container downloads it at its start.
- Every function of `Sexy.Bot` has a `@spec`. 31 had none, so their pages did not say what they take and answer. A new guide, [Bot Reference](guides/bot-reference.md), has the rules and all calls on one page. The guides are in the package too, not only on hexdocs.
- The option `:api_url` of `Sexy.Bot`: another Bot API server, for a stand-in in tests or a server of your own.

### Changed

- **Breaking:** the answer of every call has atoms for keys, at every depth: `%{ok: true, result: %{message_id: 7}}`. It had strings, while updates had atoms. The type `tg_response` says so exactly, so dialyzer names old patterns like `%{"ok" => true}`. It sees neither `answer["ok"]` nor what is inside `result`.
- An answer that is JSON but not Telegram's, a proxy's for example, is `%{ok: false, description: "HTTP 502: not an answer of Telegram"}`. It was handed on as it came, without an `ok`.
- **Breaking:** `Sexy.TDL.open/3` sends TDLib the parameters it is given, also after a restart of TDLib. It only kept them, the app had to send them once more, and an app that didn't had a login that hung without a word. `login: :manual` leaves it to the app as before. A config that isn't TDLib's parameters raises `ArgumentError`.
- Each handler has a process of its own, which ends with it. One that is killed, by a limit of memory for example, is started once more and not a third time, and the other chats go on. A `receive` in a handler finds nothing of theirs. What a handler leaves in its process is gone with it: `Process.put/2`, a Gettext locale, the metadata of the Logger, an ETS table, a job of `:timer.apply_interval/4`. See [what to look for](UPGRADING.md#each-handler-has-a-process-of-its-own).
- **Breaking:** `Sexy.TDL.default_config/0` has no `database_directory`, and `Sexy.TDL.open/3` raises without one, or `transmit/2` if the app sends the parameters itself. It was `/tmp/tdlib`: systems clean `/tmp` up, and the login of the account went with it. A folder under `/tmp`, where the guides had it up to 0.13, is a warning in the log. [UPGRADING.md](UPGRADING.md#a-tdlib-session-needs-a-folder) says how to keep a login that is there.
- **Breaking:** the buttons of a notification, `/_delete mid=<id>` and `/_transit mid=<id>-cmd=...`, delete the message they are on, and no other. In a button written by hand the id of another message deletes nothing now, and the log has a warning. Data that are on none of the buttons of the pressed message are only answered. What `notify/3` has sent works as it did, also before the upgrade. [UPGRADING.md](UPGRADING.md#the-button-of-a-notification-deletes-its-own-message-only) has the details.
- `set_commands/1` takes a list as well, `[%{command: "start", description: "Menu"}]`.
- `Sexy.Utils.Bot.parse_command_and_query/1` is the right name of `parse_comand_and_query/1`. The old one stays.
- `send_message/1`, `send_photo/1`, `send_video/1`, `send_animation/1`, `send_poll/1`, `edit_reply_markup/1`, `edit_media/1` and `forward_message/1` take a map, like `edit_text/1`. JSON still works.
- `send/2` takes a plain map, like `notify/3`: `Sexy.Bot.send(%{chat_id: 1, text: "hi"})`. It raised `key :upload_type not found` without `build/1`.
- `edit_text/1` and `answer_callback/1` take JSON as well, like the rest: one rule for all.
- `send_message/2` takes the `"@name"` of a channel, like the other calls. It raised.
- `get_updates/1` answers `{:error, :unexpected_format}` where it answered a bare `:error`.
- `get_user_photo/1` logs a warning when Telegram fails. Its `nil` looked like "no photo".
- `request/2` takes the method first: `request("getChat", %{chat_id: 1})`, with a map or JSON. `request(json, "getChat")` still works.
- Any call without a running bot raises `ArgumentError` with a text that says so. `delete_message/3` with `after:` exited with `:noproc`.
- `file:` without `upload_type:` is sent as a document. The file was left out, and the text went alone.
- `notify/3` leaves the buttons of the message where they are, `kb: %{inline_keyboard: [...]}`, and puts its own below them. It put them in their place.
- A list for `send/2` is checked as a whole before the first message goes out. A mistake in one of them raised in the middle: some were sent, and nobody got their answers.
- `on_message_sent/4` is called before the old screen is deleted, not after.
- A button with `navigate:` calls `handle_transit/3` first and deletes the notification after it. If the callback crashes, the notification stays for another try. It was gone before there was anything else to look at.
- In a group `/start@other_bot` is a message like any other and goes to `handle_message/1`. It came to `handle_command/1` as if it was for this bot. If the name isn't the one the bot knows as its own, it asks Telegram what it is called, `getMe`.
- Spaces and line breaks around a `:token` don't count.
- In development all modules of the app are loaded before its bot starts, as in a release. The first press of a button could come without its parameters.
- **Breaking:** if `config :sexy, :tdlib_binary` or `SEXY_TDLIB_PATH` leads to no program, `Sexy.TDL` doesn't start and names the path, so a deploy fails at once. It started, and each `Sexy.TDL.open/3` failed. [What to look at](UPGRADING.md#a-wrong-path-to-the-tdlib-program-stops-the-start).
- `mix sexy.tdl.install` doesn't read `config/runtime.exs`, which asks for variables that the build of an image lacks. The task failed there.
- Sexy is tested with each Elixir from 1.17 to 1.20, on OTP 27, 28 and 29, and the README says so. Elixir 1.17 and 1.18 run on OTP 25 and 26 too, but nobody has tried Sexy there.
- An `upload_type:` other than `:photo`, `:video`, `:animation` and `:document` raises `ArgumentError` and names them. It was a `FunctionClauseError` from inside Sexy.
- The log says how to remove a webhook that keeps a bot from polling, with the call as it is typed for that bot. It only had Telegram's words, "Conflict: can't use getUpdates method while webhook is active".
- `request/2` without the name of a method says so in its answer. Telegram used to be asked, and answered "Not Found".
- The keyboard of `send_photo/5`, `send_video/5`, `send_animation/5` and `send_document/5` may be a map. It could be before, and nothing said so.
- The application `:sexy` has to run before a bot starts, which Mix and a release see to by themselves: [UPGRADING.md](UPGRADING.md#the-application-sexy-has-to-run).
- The pages no longer show what isn't meant for apps: the functions of the processes behind `Sexy.Bot` and `Sexy.TDL`, and those that write into `Sexy.TDL.Registry`, in place of which there is `Sexy.TDL.attach/2`. They are still there, but may change in 1.x.
- The license of TDLib, from whose schema the structs and their descriptions are made, comes with the package.

### Fixed

- Other chats are served while the handler of one is at work, also if it takes long or hangs. The bot waits half a second before it asks Telegram for the same update again: asked for it sooner, Telegram gives out nothing else.
- The bot goes on when Telegram has thrown away an update that it still waits for, such as the press of a button after 150 seconds. What is lost is an error in the log now.
- A bot that was started with another token in the same VM went on from the place of the first one, and confirmed updates that nobody had seen. Each bot has its own place now.
- On OTP 29 one to three of a hundred calls that opened a new connection failed with `HTTP error: {:failed_connect, ... :closed}`, uploads above all: Telegram now and then closes a connection whose first TLS message comes in two packets, and OTP 29's is that long. Sexy offers the same key exchanges in another order, which makes the message short. The post-quantum one is still used. A connection that is closed all the same, or not opened in time, is tried once more before the request has left, within the time of the call.
- The log always says when the HTTP client was restarted after a crash. A request that met the crash halfway brought its settings back without a word.
- JSON that isn't Telegram's in answer to `getUpdates`, from a proxy for example, ended the bot: the poller crashed on it again and again until its supervisor gave up. It is `{:error, :unexpected_format}` now, and the poller asks again.
- A text that JSON can't hold, one cut in the middle of a letter for example, is no longer in the log of the crash. Jason quotes it byte by byte. `Sexy.TDL` has left it out since 0.12.1, `Sexy.Bot` does now, and so does the log of a handler whose own `Jason.encode!` fails.
- `Sexy.Utils.stringify_query/1` names the keys in its error, not the values.
- Two messages that are sent to a chat at the same time, by a handler and a job for example, leave one screen. Both took the same old one away, and one of the new ones stayed for good. Now the callbacks are called for one after the other, and nobody waits for that longer than a second.
- `download/2` with a `:timeout` below 1 raises. It waited without an end.
- If the buttons of a notification are too long for Telegram, the log says how long they are and how long they may be.
- A TDLib session that keeps failing and isn't started again is an error in the log that names it. If the program can't start, because the system lacks a library or `proxychains4` for example, the log has its words. They were there at the level `debug` only.
- An object of TDLib's whose type this version of Sexy doesn't have stays a map, and the update around it arrives. The whole update was dropped, a new message for example.
- `Sexy.TDL.open/3` raises for a name that can't be written into the log, a tuple for example. The session crashed with its first line there.
- Without a `HOME`, or with one that can't be written, `Sexy.TDL` says what to do. It crashed with a `MatchError` or a `File.Error`.
- TDLib's program is compared with its checksum at each start, and downloaded again if it is damaged. The download goes through `HTTPS_PROXY` if that is set, may take ten minutes, not two, and is tried again if GitHub answers with an error 500 or above.
- A press whose handler crashes is answered. Telegram went on showing a clock on the button.
- A press on a button with `navigate:` is a warning in the log if there is no `handle_transit/3`. Nothing said why it did nothing.
- Updates without a chat that belong together are handled in order: the answers of one person to polls, the counts of one poll.
- With more than 16 calls at once most of them opened a connection of their own, which takes longer than the call. 256 are kept for the next call now, and closed after 20 seconds without one.
- The example that `mix sexy.tdl.setup` prints keeps the login in the folder you have named, also in one like `~/tdlib`. It kept it under `/tmp`, whatever the answer was.
- An approval of a payment that didn't get through to Telegram is an error in the log. Without `handle_pre_checkout/1` nobody saw it, and the buyer couldn't pay.
- A press on a button of a notification is answered, and does nothing else, if it comes without its message, which a bot can choose since Bot API 10.5. The handler crashed, and the button went on spinning.
- A payment without `handle_successful_payment/1` is a warning with the id of the payment and of the payer. It was a line at `info` without them.
- What TDLib has said before its session is closed or starts again reaches the app: before `Sexy.TDL.close/1` returns, or before the news of the restart, however much it is. The last of it was dropped, new messages and answers to requests as well. When the whole app stops, its receiver is stopped first: [close the sessions before that](guides/tdl-reference.md#when-the-app-stops).
- `Sexy.TDL.transmit/2` never ends the process that calls it. That process writes to TDLib itself now, and a command that was not sent is answered with `{:error, :no_backend}`, `{:error, :no_port}` or, if TDLib hangs and has read nothing for 5 seconds, `{:error, :timeout}`. A request that found the program dead made the death itself invisible: the app got no `:port_exited`.
- JSON over several lines, given to `Sexy.TDL.transmit/2` as a string, is one request. TDLib took each line for one.
- A TDLib that hangs is killed after 10 seconds however its session ends. One that had stopped reading, its pipe full, was killed by a `Sexy.TDL.close/1` only. After a crash, or at a stop of the app, it stayed and held the database. One that dies before it has closed its database is a warning in the log: nothing said so.
- `Sexy.TDL.close/1` called by one of the session's own `:children` waited for itself, in an `init/1` for good. No other session opened then, and the app didn't stop. It answers at once now, and the session closes.
- That nobody receives TDLib's events is a warning in the log once an event is lost that way. It was one whenever the receiver had ended, also at every stop of the app.
- An update that a poller had taken and not yet handed on when it was killed is handled by the next one. It was taken for one that is being handled, for good.
- Which updates are unfinished is known for as long as the bot runs, whichever of its processes ends, and the next bot in the same VM begins no later than with the oldest of them, however the last one has ended.
- A bot without a name that was killed, or that has failed too often, sends nothing any more: calls raise, as they do after a stop.
- The path for `proxy:` in `Sexy.TDL.open/3`, and that of the TDLib program, may hold any character. The shell that starts the program takes them as they are.
- README and `Sexy.Bot.Session` say what `handle_chat_member/1` is called for: the bot's own place in a chat, not that of other people.

## 0.15.0

One slow chat no longer stops the bot on a small server, messages stay out of the server's log, and an app can ask whether its bot hears Telegram.
See [UPGRADING.md](UPGRADING.md).

### Added

- `Sexy.Bot.health/0`: when Telegram last answered the bot, and when and why a poll last failed. A second copy of the bot on the same token, a forgotten webhook or a revoked token made the bot deaf, and only the log knew.

### Changed

- A bot has at least 16 queues for its chats. There were as many as the server has cores, so on one core a single slow handler held up every chat.
- What people write to the bot and what it answers is logged at the level `debug` only: names, free text, links that log somebody in or pay. A message that could not be sent, an update without a callback, a crash of a handler and a broken line of TDLib name the chat or the update, the type and the reason. With a crash, all that stands in quotation marks is `"[hidden]"`: [what stays](guides/bot-quickstart.md#what-is-in-the-log).
- The log names the update whose handler has crashed, and where a handler exited.
- `Sexy.Bot.send/2` answers an Object without `chat_id` with `%{"ok" => false, "description" => ...}`, as any other failure. It answered `:ok`.

## 0.14.0

A restart no longer loses what users have sent, closing a TDLib session waits until it has closed, and what was dropped or changed in silence now arrives or says so. The library builds in seconds instead of minutes.
See [UPGRADING.md](UPGRADING.md).

### Added

- `Sexy.TDL.close_all/1` closes all sessions side by side within a deadline and names those left. `Sexy.TDL.attach/2` gives a running session another receiver. `Sexy.TDL.Binary.find/0` says whether the program is there without raising.
- `media: {:voice, file_id or link}`: an Object can name the type of its media. New types: `:document`, `:audio`, `:voice`, `:video_note` and `:sticker`, by file_id or link.
- `Sexy.Utils.Bot.command_payload/1`: what stands after a command, `"ref123"` for a deep link's `/start ref123`.

### Changed

- **Breaking:** stopping `Sexy.Bot` takes as long as its handlers need, up to 20 s, and a session of `Sexy.TDL` up to 10 s. Give the app time to stop, see UPGRADING.
- **Breaking:** an option that a function doesn't know raises `ArgumentError`: `Sexy.TDL.open/3`, `Sexy.Bot.start_link/1`, `send/2`, `notify/3` and `delete_message/3`. A misspelled `:proxy` used to start an account without its proxy.
- **Breaking:** `Sexy.TDL.open/3` raises on `:encryption_key`. It never did anything: the database stayed unencrypted. The key belongs into the config, as `database_encryption_key`.
- **Breaking:** `Sexy.Utils.stringify_query/1` raises on a query that `split_query/1` would read as another one.
- `split_query/1` and `get_query/1` take only what looks exactly like a number for one: `0012` stays text. A value may contain `=`.
- `get_updates/1` asks for the usual kinds of updates every time (`allowed_updates: []`). Without it Telegram went on with the list it was last given, by another framework for example, and buttons or payments could be missing.
- The handler of an update no longer sleeps through a 429 that asks for more than a minute: it gets the answer at once. Other chats waited behind it, for hours if Telegram said so. The app's own processes wait as before.
- A command in a group, `/start@my_bot`, is `"start"` for `get_command_name/1` and `parse_comand_and_query/1`.
- The cached TDLib binary has its checksum in the name. The file of 0.13 is taken over without a download.

### Fixed

- **Bot, lost updates:** an update was confirmed to Telegram when it was handed to its handler, not when it was handled. A deploy or a crash lost all that waited in the queue, payments included. Now Telegram keeps an update until its handler has finished, and gives it again if that never happens.
- A process linked to a handler that crashed took the dispatcher along, and with it the queue of every chat it served.
- `notify/3` with `navigate: {"Open", "/message mid=42"}` deleted message 42 instead of the notification, and the app's `mid` and `cmd` never reached `handle_transit/3`.
- Numbers in button data lost everything after two decimals: `55.751244` came back as `55.75`, `0.004` as `0.0`. Money is written as before.
- Voice messages, documents, stickers and audio files sent by file_id went to the wrong method. Media whose type can't be told, a link for example, is refused with a reason and without a request.
- `Sexy.TDL.close/1` returned while TDLib still held its database, which it never closed properly. Now it waits until TDLib has closed it and left, and kills a TDLib that doesn't within 10 s.
- Two simultaneous `Sexy.TDL.open/3` calls with one name started two TDLibs on one database.
- Events for a receiver that had died were dropped in silence. Now the first one is reported.
- No session opened on a system without `pgrep`.
- `set_commands/1` crashed on a dash or a comma in a description.
- Telegram's reason for refusing `getUpdates` (a second copy of the bot, a webhook, a revoked token) and for not deleting a message is in the log.
- `mix sexy.tdl.setup` run twice wrote its config twice, and suggested a directory under `/tmp` for the accounts.
- Reading `Sexy.TDL.Registry` while `Sexy.TDL` isn't running answers `nil` or `[]` instead of raising.
- Docs: the TDLib Quick Start stopped at the first event, because no text said that the app has to send the parameters. Its code is now run by a test, and so is the bot's. New in the README and the Bot Quick Start: what happens at a stop and after a crash, how to recognize a repeated update, values in buttons, rate limits. The README lists every function of `Sexy.Bot` and `Sexy.TDL`. The screen lifecycle was described in the wrong order: the new message is sent first, then the old one is deleted.

### Internal

- The TDLib types are compiled side by side, not nested: the library with its dependencies builds in 25 s on a laptop. 1200 nested types took 33 s and 2.2 GB, side by side 8 s and 0.2 GB. Names, fields and docs are the same.

## 0.13.2

Closes a hole: somebody else's text in TDLib's log could pass for an event of your account. The log is off now, turning it on is up to your app, and errors in it no longer reach your app.
See [UPGRADING.md](UPGRADING.md).

### Changed

- TDLib starts with its log off. Your app turns it on if it needs it, and says which file it goes to: see "TDLib's log" in the TDLib Reference. `verbose 0` is passed on again.
- **Breaking:** errors in TDLib's log no longer reach your app. Sexy sent them as `%Sexy.TDL.Object.Error{}` without an `@extra`, next to the real answers. Since 0.10.2 their `message` ran on to the end of the log line (`CHAT_WRITE_FORBIDDEN]`), so an app that compares the text exactly never recognized them. UPGRADING.md says where TDLib delivers the same errors.

### Fixed

- TDLib prints other people's texts into its log as they came, newlines included, and the log used the same pipe as TDLib's answers. A line of such a text could reach your app as an event that never happened: a closed session, an account error, a failed proxy.
- With the log out of the pipe, it no longer destroys answers either, the "Known limit" of 0.13.1. A proxychains line landing inside a long answer still can.

### Internal

- `mix test --only tdlib` writes such texts into the log of the pinned TDLib, at several levels, and checks that nothing reaches the app.

## 0.13.1

Answers that TDLib and the Bot API had given, and Sexy lost on the way to your app.
See [UPGRADING.md](UPGRADING.md).

### Changed

- Bot API JSON calls wait up to 15 s for an answer instead of 5. Telegram holds a call that hits a short flood limit for up to 8 s and then executes it. So in a burst of messages to one chat some arrived while the caller got `HTTP error: :timeout`, and `notify/3` left its message without buttons. The price: when Telegram doesn't answer at all, the call returns after 15 s. `get_me`, `get_updates` and uploads keep their deadlines.
- `tdlib_json_cli` is started with an argument: TDLib's log level, still 2 (warnings). A `verbose 0` from the app is ignored with a warning: at that level TDLib logs no errors, and Sexy reads bans and freezes from them. Before, it depended on timing whether that command or Sexy's own came last.

### Fixed

- TDLib's answers and its log share one pipe, and TDLib writes a log record there in four pieces. An answer that landed between them was dropped together with the record, at debug level: updates and responses vanished, and whoever waited for one ran into a timeout. `Sexy.TDL.Backend` now cuts the answer and the record apart and handles each on its own. That helps account errors (`FROZEN`/`BANNED`) too: one right behind an answer was lost with it, one in front had JSON in its text.
- The log level used to be set by a command once TDLib was up. Now and then the line that triggers the command got lost, and TDLib went on logging everything for the rest of the session; and the command's acknowledgement could tear the answer next to it.
- TDLib's first lines reach the `app_pid` given to `open/3`. TDLib was started before `Sexy.TDL.Handler`, so lines that came too early were dropped, `updateAuthorizationState` among them: the update an app logs in on. It took many sessions starting at once. `Sexy.TDL.Handler` now starts first. A worker that makes itself the `app_pid` later can still miss them, see UPGRADING.
- Docs: the timeouts in the `Sexy.Bot.Api` moduledoc asked for newer OTP patch levels than they need, and gave the TCP connect and the TLS handshake one limit of 8 s where each has its own.

Known limit: an answer that reaches the pipe in parts is still destroyed by a log record landing between them, now always with a warning (`invalid JSON from backend`). Answers over 4096 bytes do, shorter ones hardly ever. A proxychains step there does the same, unless it falls inside a string: then the answer arrives with the step in it. In a stress test with two log records to every answer, far more than TDLib writes at level 2, that was up to 7 of 500 answers of 10 KB (2 to 16 before) and a few of 5000 short ones (558 to 1034 before).

### Internal

- CI runs the pinned `tdlib_json_cli` itself, without an account or the network: `mix test --only tdlib` checks its log level and counts answers lost in its log.

## 0.13.0

The Bot API client moves from HTTPoison/hackney 1.x to OTP `:httpc`: no more silent hangs, and Sexy no longer pins your app to hackney 1.x.
See [UPGRADING.md](UPGRADING.md).

### Changed

- **Breaking:** HTTPoison is no longer a dependency, and with it hackney 1.25, certifi, idna, ssl_verify_fun, mimerl, metrics, parse_trans and unicode_util_compat. `Sexy.Bot.Api` uses OTP `:httpc` on its own profiles. The only new runtime dependency is `castore` (CA bundle). Code that calls HTTPoison or hackney must now declare it, and so must an app whose other libraries use hackney without requiring it (ex_aws, swoosh, sentry): see UPGRADING.md before you run `mix deps.unlock --unused`. Apps whose other dependencies need hackney 4 (ex_aws, stripity_stripe, aws, …) or HTTPoison 2.x now resolve together with Sexy.
- **Breaking:** `HTTPS_PROXY` / `ALL_PROXY` (either case) no longer route Bot API traffic; HTTPoison/hackney used to pick them up implicitly. `HTTP_PROXY` never applied: Bot API URLs are https. A warning is logged at start when `HTTPS_PROXY` or `ALL_PROXY` is set. TDLib proxy mode (`Sexy.TDL.open/3` `:proxy`) is unchanged.
- **Breaking:** Bot API calls connect over IPv4 only; hackney 1.25 tried IPv6 first. A host that reaches Telegram only over IPv6 (no IPv4, or IPv4 to Telegram blocked) gets `{:failed_connect, ...}`.
- **Breaking:** Bot API calls fail inside an escript (`mix escript.build`): castore's CA bundle has to be a file on disk. certifi had it compiled in. Releases are fine.
- **Breaking:** transport error descriptions change shape. For example, `"HTTP error: :econnrefused"` becomes `"HTTP error: {:failed_connect, [...]}"`. `get_updates/1` returns `{:error, reason}` with the httpc reason.
- TLS trust comes from castore's Mozilla bundle (≥ 1.0.22). Before, it came from certifi 2.15, which hackney 1.x froze and which still trusted emSign ECC Root CA - G3, whose intermediates had compromised keys (GHSA-6q48-6c7w-9gw2). The TDLib binary download uses the same options. It used the host's CA store before, so it now also works on images without `ca-certificates`, but fails with `unknown_ca` behind TLS inspection whose root CA is only in the host store (see UPGRADING.md).
- Timeouts are deadlines for the whole request, not idle timers:
  - JSON calls and `get_me`: 5 s;
  - `get_updates`: 10 s;
  - uploads: 20 s + 1 ms per 128 bytes.

  Within that, the TCP connect and the TLS handshake get at most 8 s each. The deadline holds on OTP 27.2+ (and 26.2.5.4+, 25.3.2.15+); older patches start the clock only once the request is sent (see UPGRADING.md).
- Parallel calls are no longer limited to 50 at a time, hackney's pool size. Each call that finds no idle connection opens its own, kept for 20 s after the answer. An app that sends to a thousand chats at once needs a limit of its own (see UPGRADING.md).
- Multipart uploads:
  - each runs on a connection of its own and is sent in 64 KiB pieces with an exact `Content-Length`; `{:path, p}` files stream from disk with flat memory use;
  - `name` and `filename` are quoted, and `%`, `"`, `\`, CR and LF are percent-encoded (Telegram decodes them back);
  - a `;` no longer cuts a filename short;
  - a `nil` filename is sent as `""` instead of the literal `nil`.
- Requests carry `User-Agent: sexy/<version>`.
- Sends still reach Telegram at most once. `:httpc` by itself repeats a call whose reused connection closes before any response byte (every OTP) and a call answered `503` + `Retry-After` (OTP < 28.4, no switch). Sexy hands out each request body only once, so the repeated copy is never complete and Telegram can't execute it: the caller gets an error at the call's deadline, not a duplicate message. Only `get_me` and `get_updates` may be repeated: they change nothing.
- `Sexy.Bot` adds a primary `:logger` filter, `:sexy_httpc`. OTP reports a crashed `:httpc` process with everything it held: the request (the URL with the bot token, the message) and what it had read of the answer. The filter puts `:redacted_by_sexy` in their place and keeps the rest, the crash reason included. It touches only reports logged by `:httpc`'s own processes, whichever profile they serve.

### Fixed

- A peer that accepted the connection but never answered the TLS handshake blocked the call forever, because hackney ≥ 1.22 calls `ssl:connect/2` without a timeout.
  - The Poller froze with no log.
  - Each stuck call held a slot of hackney's VM-wide pool, so 50 of them broke every HTTPoison call in the app.

  Now the connect timeout bounds it.
- Two more cases that blocked the caller forever now fail with `:timeout`:
  - an upload to a peer that stopped reading. Once the call has returned, no more of the body is read or queued; bytes already in the socket buffers may still arrive;
  - a response whose headers or chunked body trickle in. A trickling `Content-Length` body was already cut off by hackney's `recv_timeout`.
- A CR/LF in a multipart filename could silently alter the uploaded file's content as Telegram parsed it. The filename is now encoded.
- A CR/LF in the `method` given to `Sexy.Bot.Api.request/2` split the HTTP request, and on a pooled connection it could shift responses between later calls. It is now rejected with `%{"ok" => false, ...}` before anything is sent.
- An empty `HTTPS_PROXY=''` or `ALL_PROXY=''` raised in every call and took `Sexy.Bot` down.
- `:inets` and `:ssl` are declared in `extra_applications`, so releases bundle them. The TDLib binary download needed `:inets` without declaring it.

### Internal

- CI:
  - `mix hex.audit` is blocking. It was `continue-on-error`, which showed a failing audit as green.
  - It runs with `--check-unused-ignores` on Hex pinned to 2.7.0.
  - A weekly scheduled audit runs in its own workflow (`audit.yml`). GitHub pauses scheduled workflows of a public repository after 60 days without activity, so re-enable it after a quiet stretch.
- The Hex advisories of the old runtime tree are gone with the packages:
  - hackney: EEF-CVE-2026-115693, 47069, 47071, 47075, 47076;
  - idna: EEF-CVE-2026-117678;
  - ssl_verify_fun: EEF-CVE-2026-117666.
- Test-only deps bumped: cowboy 2.21, cowlib 2.22, plug 1.21.0, plug_crypto 2.2.1. The test stack needs OTP 27+.

## 0.12.2

TDLib messages are no longer lost while proxychains is connecting.

### Fixed

- With `proxy:`, TDLib's output and the proxychains log share one pipe, and proxychains prints a connection line in steps, waiting for the network between them. Whatever TDLib printed meanwhile was glued to the unfinished line and silently dropped: updates, responses (the caller waited out its timeout), and account errors such as `FROZEN`/`BANNED`. `Sexy.TDL.Backend` now cuts the proxychains steps off and handles the rest as a line of its own.
- `{:proxy_event, text}` for such a connection now carries the whole proxychains line, without TDLib's JSON inside. A failure torn off its line (` ...  timeout`, `<--socket error or timeout!`) used to be invisible and now arrives as a proxy event too, so an app that counts proxy failures may see more of them. The text of unbroken lines is unchanged.
- Docs: the README and TDLib guides still described `proxy: true` and the `:port_failed`/`:proxy_conf_missing` events, none of which exist any more. They now show `proxy: "<path>"` and the error `open/3` returns.

Known limit: a proxychains step landing inside a JSON line longer than 4096 bytes (written to the pipe in several parts) still breaks that line; it is logged as `invalid JSON from backend`.

## 0.12.1

TDLib requests no longer reach crash logs as plain text.

### Fixed

- `Sexy.TDL.transmit/2` carries the request to the backend as an encoded JSON string — 2FA passwords and login codes in plain text, invisible to field-level log redaction. Two failure paths printed it whole: the `Sexy.TDL.Backend` crash report (`Last message: {:transmit, "..."}`) and the caller's exit reason when the call timed out (tdlib stopped reading) or the backend died mid-call. Both now show `{:transmit, {:redacted, <byte_size>}}`. The caller's exit keeps its reason and `{GenServer, :call, [pid, request, timeout]}` shape, so code matching `{:timeout, _}` is unaffected.
- `Sexy.TDL.transmit/2` with a map: a string that is not valid UTF-8 raised `Jason.EncodeError` quoting the raw bytes (`invalid byte 0xFF in <<...>>`) — a password among them. Still `Jason.EncodeError`, now naming only the request `@type`, value redacted.

## 0.12.0

`Sexy.Bot`: any Bot API send parameter via `Object.params`; unknown Object keys fail loudly; uploads from disk via `file: {:path, path}`.
See [UPGRADING.md](UPGRADING.md).

### Added

- `Sexy.Utils.Object` field `params` (default `%{}`): extra Bot API parameters merged into the `send*` request for every content type, multipart uploads included — e.g. `params: %{link_preview_options: %{is_disabled: true}}`, `disable_notification`, `protect_content`, `reply_parameters`, `message_thread_id`, `has_spoiler`. New Telegram parameters work without a Sexy release. Keys may be atoms or strings; `nil` values are not sent. A key Sexy sets itself (`chat_id`, `text`/`caption`, `entities`/`caption_entities`, `parse_mode`, `reply_markup`, the media field) or the same key spelled as both atom and string raises `ArgumentError`.
- `Sexy.Bot.Api.request_multipart/3` — multipart counterpart of `request/2`.

### Changed

- **Breaking:** `Sexy.Bot.build/1` (and `notify/3`, which builds through it) raises `KeyError` on a key that is not an Object field. Such keys were silently dropped by `struct/2`, so a misspelled or unsupported option was never sent.
- `update/2` of `Sexy.TDL.Registry` raises `KeyError` in the caller on an unknown field (same silent `struct/2` drop).

### Fixed

- Multipart uploads (`upload_type: :photo | :video | :animation | :document`) dropped `entity` and always sent `parse_mode: "HTML"`: entity-formatted captions lost their formatting. Uploads now send `caption_entities` and the same `parse_mode` rule as every other send.
- **Breaking:** uploading by path never worked — `file: "/some/path"` sent the path text as the file content (docs promised a path). Pass `file: {:path, path}` to upload from disk; `file:` as a binary is the content. A missing or unreadable file returns `%{"ok" => false, ...}` (logged) before any request is sent. The positional `send_photo/5`, `send_video/5`, `send_animation/5`, `send_document/5` accept `{:path, path}` too (their docs promised a path the same way).
- Dialyzer CI red since 0.11.1 (`tdlib_pid/1 will never be called`). `Sexy.TDL.Backend` opened ports with bare `:line`, which works at runtime (512-byte chunks) but is outside OTP's `open_port` spec, so dialyzer treated every `{:ok, port}` branch as dead. Now `{:line, 512}` — identical runtime behavior — and the file-wide `.dialyzer_ignore.exs` that hid the same false positive since 0.10.1 is removed, so new warnings in `backend.ex` are no longer masked.

## 0.11.1

Proxy config comes from the caller; the session registry carries the real OS pids.

### Changed

- `Sexy.TDL.open/3` `:proxy` is now `false | String.t()`: pass the **path to a proxychains4 config** instead of `proxy: true`. The `<tdlib_data_root>/<session>/proxy.conf` auto-lookup is gone (`:tdlib_data_root` stays — it still drives the setup wizard and the session data directory). A missing config file fails `open/3` synchronously with the standard port error — `{:error, {:shutdown, {:failed_to_start_child, Sexy.TDL.Backend, {:port_failed, :proxy_conf_missing}}}}`, the same wrapper shape as any other port failure, so callers need no special case. The ad-hoc `{:system_event, :proxy_conf_missing, path}` message is removed (it had no consumers). `proxy: true` now fails with `{:port_failed, {:bad_proxy_option, true}}`.
- The proxychains launch uses `exec proxychains4 -f <conf> <binary>`, so the port's `os_pid` **is** the wrapped process — no orphaned shell left behind when the session stops.

### Added

- `Sexy.TDL.Registry` entries now carry `:shell_pid` (the port's OS pid) and `:tdlib_pid` (the tdlib process OS pid). They are equal today with the `exec` launch; a `pgrep -P` fallback covers a hypothetical shell-wrapped child. Lets tooling inspect or signal the exact OS process from outside BEAM.

## 0.11.0

TDLib delivery pipeline: prebuilt binaries + platform auto-detection.
`:tdlib_binary` config is now optional — see [UPGRADING.md](UPGRADING.md).

### Added

- Prebuilt `tdlib_json_cli` binaries (`linux-x64`, `linux-arm64`, `macos-arm64`) built by CI from a pinned TDLib commit and published as [GitHub releases of the wrapper fork](https://github.com/Puremag1c/tdlib-json-cli/releases); `priv/tdlib/manifest.json` (shipped in the hex package) pins the TDLib version, commit, and per-target sha256.
- `Sexy.TDL.Binary` — binary resolution with platform auto-detection: `config :sexy, :tdlib_binary` → `SEXY_TDLIB_PATH` env → per-user cache with checksum-verified auto-download. The download happens once at `Sexy.TDL` startup, so a missing binary fails at deploy time, not at the first `open/3`; port restarts never touch the network.
- `mix sexy.tdl.install` — prefetch the binary (CI, Docker, air-gapped prep).
- `mix sexy.tdl.generate_types` accepts `td_api.tl` directly (the schema file from the TDLib source tree — no TDLib build, doxygen, or scraper needed). Parse anomalies raise instead of silently dropping types. The legacy `types.json` input still works.

### Changed

- TDLib types regenerated for **TDLib 1.8.66** (`tdlib/td@d8d46df`): 2370 `Sexy.TDL.Object.*` + 1010 `Sexy.TDL.Method.*` structs (was 1772 + 786). The prebuilt binary and the generated modules come from the same TDLib commit — no schema skew.
- `mix sexy.tdl.setup`: the binary path prompt is optional (default `[auto]` uses the prebuilt binary; the wizard then only writes `:tdlib_data_root`).
- Proxy mode: the binary and `proxy.conf` paths are shell-quoted in the proxychains command (auto-resolved cache paths may contain spaces). Prebuilt linux binaries link libc **dynamically** precisely so proxychains (`LD_PRELOAD`) keeps intercepting; OpenSSL/zlib/libstdc++ are linked statically.

### Fixed

- `mix credo --strict` failed on master since 0.10.3 (`handle_line/2` over the complexity limit) — mechanical extraction of `internal_noise?/2`, behavior unchanged (locked by the backend tests).

## 0.10.3

### Fixed

- `Sexy.TDL.Backend` now distinguishes TDLib's internal connection/transport diagnostics from real API errors. Lines carrying transport framing (`FLOOD_WAIT` on `Connect::TCP → DcId`, ping timeouts) are TDLib retrying its own connection — it waits and reconnects itself, so they are logged at `debug` and **never forwarded** to the handler. Real API/auth errors (e.g. `ACCOUNT_FROZEN`, `FROZEN_METHOD_INVALID`) are still delivered unchanged, so consumer pipelines that act on them keep working. Fixes a warning/pipeline flood seen on **direct (non-proxy) connections** when Telegram throttles the connection frequency of the client's IP — surfaced since 0.10.0 added `:stderr_to_stdout` to the non-proxy port. Proxy sessions are unaffected.

## 0.10.2

### Fixed

- TDLib internal diagnostics (code `0`, e.g. `Error: 0: Ping timeout expired`) are no longer forwarded to the app as a fake `Object.Error` — they log at `debug`. Real Telegram API errors (400/401/…) are unaffected. This stops harmless TDLib noise from surfacing as application errors.
- `Sexy.TDL.Backend` error parsing captures the full message instead of truncating at the first non-`[A-Z0-9_]` character (`Ping timeout expired` was becoming `P`).
- `Sexy.Bot.Poller` getUpdates failures log with a `Sexy.Bot.Poller | getUpdates failed:` prefix instead of a bare `[error] :timeout`, so it's clear what timed out.

## 0.10.1

Completes two 0.10.0 fixes flagged by fix-verification, plus test coverage and a strict CI.

### Fixed

- `notify/3` now retries the button attach once on a 429 (via shared `Api.with_429_retry/1`), matching the send path; permanent errors (`BUTTON_DATA_INVALID`) are not retried.
- `mix sexy.tdl.generate_types` validates type/field names as identifiers, closing a code-injection vector that doc escaping alone left open.

### Changed

- Requires Elixir 1.17+ (was 1.14). `Sexy.Utils.strip/1` uses the `is_non_struct_map/1` guard again.

### Internal

- Regression tests for the bot config store (config erased on stop; offset ref survives a restart), boot validation, and `Sexy.TDL.Backend` line parsing.
- Strict CI: `mix format --check-formatted` (fails instead of auto-formatting and pushing), `credo --strict`, `dialyzer`, `deps.unlock --check-unused`, `hex.audit`, and a test matrix on the Elixir floor (1.17) and current (1.19).

## 0.10.0

Reliability release: 37 audited defects fixed. **Breaking changes** — see
[UPGRADING.md](UPGRADING.md) for the per-call migration guide.

### Breaking

- `Sexy.Bot.send/2` (and `Sender.deliver/2`) with a list returns per-item responses instead of `:ok`.
- `Sexy.Bot.start_link/1` raises `ArgumentError` on a nil/empty token or an unloadable session module.
- `Sexy.Bot.notify/3` returns `"ok" => false` (with `"result"` preserved) when buttons could not be attached.
- `Sexy.TDL.open/3` returns `{:error, {:already_started, pid}}` for duplicate session names and `{:error, reason}` when the port can't open (was `{:ok, pid}` + silence).
- `mix sexy.tdl.setup` no longer generates types (they ship with the package); `mix sexy.tdl.generate_types` refuses to run outside the sexy repo unless `--force`.

### Fixed

- **Poller:** a malformed update (e.g. `callback_query` without `data`) crash-looped the poller and took down the consumer's supervision tree via offset-0 replay. All update parsing now runs in supervised tasks; the offset survives restarts (atomics); the loop is driven by `send_after` and ignores stray messages instead of crashing (or stalling — the old GenServer-timeout loop was cancelled by any message).
- **Api:** all methods (not just `get_updates`) return the documented error map on non-JSON responses instead of raising `Jason.DecodeError`; transport-error descriptions no longer crash on tuple reasons.
- **Payments:** optional Session callbacks are resolved reliably (session module loaded at boot); `handle_poll` is guarded like the other optional callbacks; `poll_answer` updates are routed to `handle_poll` instead of being dropped; built-in `/_delete`//`_transit` no-op on forged/malformed callback data, and `/_transit` verifies the handler exists *before* deleting the message.
- **Rate limits:** sends retry once after Telegram's `retry_after` on 429.
- **Query format:** `-` inside values (negative chat ids, UUIDs, dates) no longer corrupts parsing — pairs split only on `-` followed by `key=`; the library's own `navigate:` flow round-trips.
- **TDL:** `close/1` resurrected the session (permanent child of a DynamicSupervisor) or crash-looped all sessions — now terminates for real; Backend/Handler init no longer `MatchError`-crash-loops when the registry entry is gone; tdlib binary death is detected in non-proxy mode (`:exit_status`) and restarts the pair via the Riser's `one_for_all` (was: silent zombie); system/proxy events go directly to `app_pid` (were undeliverable on cold start/restart); Registry monitors session supervisors and drops dead entries; `transmit/2` returns `{:error, :no_backend}` instead of `:noproc`-exiting the caller; nested `vector<vector<T>>` fields (inline keyboards) deserialize recursively.
- **Codegen:** output directory is created (`mkdir_p`); generation writes atomically (malformed `types.json` can't destroy previous files); doc text is escaped, closing a compile-time code-execution hole; setup prompts handle `:eof` with a clear error.
- **Utils:** `fiat_chunk(-123456, 0)` renders `"-123 456"` instead of `"- 123 456"`; `get_message_media/2` returns `nil` (not `:ok`) for unsupported types; `Object.build/1` is idempotent for already-built Objects.
- **Compatibility:** removed an Elixir 1.17+ guard (`is_non_struct_map/1`) — the declared `~> 1.14` support is real again.
- **Lifecycle:** persistent_term config is erased when the bot stops (a stopped bot no longer sends with a stale token); delayed deletions run under a supervised Task.Supervisor.

### Changed

- `Sexy.TDL` supervision uses `:rest_for_one`; per-session Risers are `restart: :temporary` (a persistently failing session dies alone instead of cascading into other sessions).
- Updates of the same chat are processed **in order** (partitioned dispatch by chat id via `Sexy.Bot.Dispatcher`); different chats run concurrently. Previously all updates were dispatched as unordered concurrent tasks.
- Documented delivery semantics: at-least-once — payment handlers should deduplicate by `update_id`. (Correction: updates could be lost on a restart until 0.14.0.)

## 0.9.15

### Fixed

- Poller no longer crashes (and crash-loops the whole supervision tree) when Telegram or a proxy returns a non-JSON body. `get_updates/1` now matches `status_code: 200` and decodes without `Jason.decode!`; a 502 HTML page returns `{:error, {:http_status, 502}}` instead of raising.
- Poller error diagnostics use `inspect/1` instead of `Atom.to_string/1`, which crashed on tuple reasons like `{:tls_alert, …}`.
- Empty and errored polls keep the current offset instead of resetting to `0`, so an unconfirmed update batch is no longer replayed after a transport failure (double-firing handlers, including `handle_successful_payment`). Errored polls also back off from 100ms to 5s instead of hot-looping.

### Changed

- `Sexy.Bot.get_updates/1` (and `Sexy.Bot.Api.get_updates/1`) error return widened: alongside `{:error, atom}` it can now return `{:error, {:http_status, integer}}` or `{:error, :invalid_json}`. Bare `:error` (no `result` key) was already possible.

## 0.9.14

Cleanup pass (ponytail audit). **Breaking changes** — see below.

### Breaking

- Removed `Sexy.Bot.Screen`. Use `Sexy.Bot.build/1` (now backed by `Sexy.Utils.Object.build/1`).
- Removed `wallet_init/5` (Wallet.tg integration + global `WALLET` env). Keep it in your app — it is not Telegram Bot API.
- `send_dice/2` now takes a Telegram dice emoji (`"🎲"`, `"🎯"`, `"🏀"`, `"⚽"`, `"🎳"`, `"🎰"`) instead of the `"dice"/"bowl"/"foot"/"bask"/"dart"/"777"` codes.
- `send_chat_action/2` now takes a real Telegram action string (`"typing"`, `"upload_photo"`, …) instead of the `"txt"/"pic"/"vid"` codes.
- `get_user_photo/1` returns `nil` when the user has no photo, instead of a hardcoded fallback `file_id`. It also handles any number of photo sizes.
- `Sexy.Utils.Bot.wrap_text` is now `wrap_text/2` (`wrapper, text`), replacing the previous `wrap_text/1` (decorative borders) and `wrap_text/3` (HTML tag).

### Fixed

- `Sexy.Utils` query parsing no longer calls `String.to_atom` on user-supplied callback keys (atom-table exhaustion / DoS). Unknown or malformed keys are dropped.
- `mix sexy.tdl.generate_types` now writes to `lib/tdl/{object,method}.ex` (the real paths), so regeneration overwrites the shipped files.

### Internal

- Deduplicated HTTP response decoding in `Sexy.Bot.Api` (`decode_response/1`).
- `get_photo_id/1` simplified to `List.last/1`; shared `titlecase_once/1` moved to `Sexy.Utils`.

## 0.9.13

- Multipart upload for photo, video and animation (parallel to `send_document`):
  - New: `Sexy.Bot.Api.send_photo/5`, `send_video/5`, `send_animation/5`
  - Top-level delegates: `Sexy.Bot.send_photo/5`, `send_video/5`, `send_animation/5`
- New `Sexy.Utils.Object` field `:upload_type` (`:photo | :video | :animation | :document | nil`)
  drives multipart uploads. Detection prefers `upload_type` over `media`.
- `detect_object_type/1` no longer crashes when `media` is not a binary
  (guards added; non-string media → `"unknown"`).
- Legacy `media: "file"` sentinel still works (equivalent to `upload_type: :document`).

## 0.9.12

- Fix `send_document` multipart format for hackney 1.25.0.
  Use standard 4-tuple `{"document", binary, disposition, []}` instead of `{binary, disposition, []}`.

## 0.9.11

- Add `after: seconds` option to `notify/3` for auto-deleting notifications.

## 0.9.10

- Add delayed deletion: `delete_message(chat_id, mid, after: seconds)`.
  Runs asynchronously via `Task` — accepts integers and floats.

## 0.9.9

- Fix `send_document` badarg when sending binary content as multipart.
  HTTPoison was interpreting `{:file, binary, ...}` as a file path instead of raw content.

## 0.9.8

- Replace individual `*_pid` fields in `Sexy.TDL.Registry` with Elixir `Registry`-backed
  worker discovery (`Sexy.TDL.Workers`). Workers auto-unregister on death — no stale PIDs.
  New API: `register_worker/2`, `get_worker/2`, `list_workers/1`
- Add `Sexy.TDL.Workers` (Elixir Registry, `:unique` keys) to supervision tree

## 0.9.7

- Add client process pid fields to `Sexy.TDL.Registry` defstruct
  (`sorter_pid`, `updater_pid`, `sender_pid`, `answerer_pid`, `reactor_pid`, `direct_pid`)

## 0.9.6

- Add Telegram Payments (Stars) support in Poller and Session:
  - Route `pre_checkout_query` updates to `handle_pre_checkout/1` callback
  - Route `successful_payment` messages to `handle_successful_payment/1` callback
  - Both callbacks are optional: pre_checkout auto-approves, successful_payment logs
  - `successful_payment` clause placed before general `message` to ensure correct matching

## 0.9.5

- Rewrite `bot-quickstart.md` for beginners: add intro (single-message UI concept),
  BotFather step, split Session into 3 blocks (Storage, Dispatch, Screens),
  explain update structure, callback_query, inline_keyboard layout, answer_callback,
  add "How it works" flow diagram
- Replace all Russian comments and log messages with English
- Rename `extra` → `update_data` in Session callback definition, docs, and examples
  for consistency with `Sexy.Utils.Object.update_data` field
- Fix Screen module examples to use `Sexy.Bot.build/send` (public API) instead of
  `Sexy.Bot.Screen.build` / `Sexy.Bot.Sender.deliver` (internal modules)

## 0.9.4

- Add comprehensive test suite: 113 tests, 0 failures (7 test files)
  - `mox` + `bypass` test dependencies for HTTP stubbing and behaviour mocking
  - Pure function tests: Utils, Utils.Bot, Utils.Object, Bot.Screen
  - Integration tests with Bypass: Bot.Api, Bot.Sender, Bot.Notification
- Add `credo` dependency, pass `mix credo --strict` (0 issues)
- Add 66 `@spec` annotations and `@type` definitions across 10 modules
- Refactor `get_message_type`: 11-branch cond → `Enum.find_value` over `@message_types`
- Refactor `fiat_chunk`: extract `format_integer_part/1` + `join_chunks/1`, remove 100 lines of duplication
- Refactor `Sender.deliver`: extract `parse_mode/1`, `send_by_type/4`, `update_screen/3` (complexity 10→3, nesting 3→1)
- Refactor `Handler.recursive_match`: extract `recurse_if_typed/2` (nesting 3→1)
- Fix credo issues: alias ordering, `Enum.map_join`, `unless`→`if`, nested module refs→aliases
- Run `mix format` on all files

## 0.9.3

- Add comprehensive ExDoc documentation with `@moduledoc` and `@doc` for all modules/functions
- Add quickstart guides: `bot-quickstart.md`, `tdl-quickstart.md`
- Add hex.pm packaging config (description, package, docs)
- Filter auto-generated TDL.Object/Method submodules from docs
- Expand README with Object struct, send options, and notify options documentation
- Add MIT LICENSE

## 0.9.2

- Flatten `lib/` structure: remove redundant `lib/sexy/` nesting

## 0.9.1

- Move all Bot modules under `Sexy.Bot` namespace:
  - `Sexy.Api` → `Sexy.Bot.Api`
  - `Sexy.Sender` → `Sexy.Bot.Sender`
  - `Sexy.Notification` → `Sexy.Bot.Notification`
  - `Sexy.Poller` → `Sexy.Bot.Poller`
  - `Sexy.Screen` → `Sexy.Bot.Screen`
  - `Sexy.Session` → `Sexy.Bot.Session`

## 0.9.0

**Breaking**: `Sexy` split into `Sexy.Bot` + `Sexy.TDL`.

- `Sexy` module is now a namespace only — use `Sexy.Bot` as supervisor entry point
- All Bot API functions moved: `Sexy.*` → `Sexy.Bot.*`
- New `Sexy.TDL` — TDLib integration for Telegram clients
  - `Sexy.TDL.open/3`, `close/1`, `transmit/2` — session management
  - `Sexy.TDL.Backend` — port to tdlib_json_cli binary
  - `Sexy.TDL.Handler` — JSON deserialization + event routing
  - `Sexy.TDL.Registry` — ETS-based session storage
  - `Sexy.TDL.Riser` — per-account supervisor
  - 2558 auto-generated Method/Object structs from TDLib API
- New mix tasks: `mix sexy.tdl.setup`, `mix sexy.tdl.generate_types`
- Migration guide: see MIGRATION.md

## 0.8.2

- Add Telegram Stars payment methods (send_invoice, answer_pre_checkout, refund_star_payment)
- Add wallet_init for Wallet.tg integration

## 0.8.1

- Built-in /_transit route for navigation between screens

## 0.8.0

**Breaking**: Sexy is now a Supervisor, not an Application.

- Start with `{Sexy, token: "...", session: MySession}` in supervision tree
- `Sexy.Session` behaviour — single integration point (persistence + dispatch)
- Removed `Sexy.Application`, `Sexy.Visor`, config-based dispatch
- Config replaced with `persistent_term` (no more `:sexycon`)
- Added `build/1`, `send/1-2`, `notify/2-3` facade functions
- Hardcoded dismiss_text default to "OK"
- Removed `wrap_text` from Sender

## 0.7.4

- Add `Sexy.Notification` — overlay/replace notification pattern
- Dismiss button with built-in `/_delete` route in Poller
- Configurable `dismiss_text` via `Application.get_env(:sexy, :dismiss_text)`

## 0.7.3

- Remove 26 legacy short-name delegates (pm, dm, um, ui, etc.)
- Remove unused `api_url/1`

## 0.7.2

- Add `Sexy.Session` behaviour (`get_message_id/1`, `on_message_sent/4`)
- Add `Sexy.Sender` — delivers Object, manages mid lifecycle via Session callbacks
- Add `Sexy.Screen` — converts app maps to Object structs
- `Sexy.Utils.Object`: add `chat_id`, rename `update_user` → `update_data`

## 0.7.1

- Create `Sexy.Api` with readable method names (send_message, delete_message, etc.)
- Consolidate HTTP into `do_request/3` and `do_multipart/3`
- Rewrite `Sexy` as facade with `defdelegate` to `Sexy.Api`
- Legacy short names kept as backward-compat delegates

## 0.7.0

- Initial extraction from OrderMachine into standalone library
- Modules: Sexy (API client), Sexy.Poller, Sexy.Visor, Sexy.Utils, Sexy.Utils.Bot, Sexy.Utils.Object
- Dependencies: HTTPoison, Jason, Base62
