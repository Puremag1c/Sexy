# Versions at a glance

`"~> 0.15"` in your `mix.exs` doesn't let 1.0.0 in. Nothing changes for you until you ask for it
with `"~> 1.0"`.

**`"~> 1.0"` lets 1.1.0 in.** If you use `Sexy.TDL`, first do what stands under
[TDLib is no longer downloaded](#tdlib-is-no-longer-downloaded).

| Version | What is different for an app | Do |
|---|---|---|
| **1.1.0** | Bots: nothing. `Sexy.TDL` **doesn't download TDLib any more**, [it takes the one of your system or builds one, if you ask for it](#tdlib-is-no-longer-downloaded). [What has no struct](#what-has-no-struct-reaches-your-app) reaches the app as a map. The structs are [those of TDLib 1.8.72](#the-structs-of-a-newer-tdlib) | TDLib only: `config :sexy, tdlib: true` before you update, unless you name a program of your own. Without either the app doesn't start. Give your receiver a last clause for any `{:recv, _other}` |
| **1.0.3** | Nothing. The docs say that `Sexy.TDL` is for building Telegram clients, and the example of one is in `examples/telegram_client` | Nothing |
| **1.0.2** | The packages `base62` and `custom_base` don't come with Sexy any more. `Sexy.Utils.stringify_uuid/1` gives the same strings as before | If your code calls `Base62` itself, add `{:base62, "~> 1.2"}` to your own deps |
| **1.0.1** | Nothing. New are rules for coding agents, three examples, and texts of the TDLib structs that say which ids are numbers | Nothing |
| **1.0.0** | **Answers have atoms for keys:** `answer.ok`, not `answer["ok"]`. Every call takes a map, JSON still works. Each handler has a process of its own. A `/_delete` or `/_transit` button deletes its own message only: [a security fix](#the-button-of-a-notification-deletes-its-own-message-only). `Sexy.TDL.open/3` sends TDLib its parameters, and wants a folder for the login | Change every place that reads an answer, in the same release: old code compiles and takes a sent message for a failure. [Step by step](#answers-have-atoms-for-keys). Look for [what handlers leave behind](#each-handler-has-a-process-of-its-own). With TDLib: [the login](#sexy-sends-tdlib-its-parameters), [its folder](#a-tdlib-session-needs-a-folder) and [the restarts](#the-app-hears-of-every-restart-of-tdlib) |
| **0.15.0** | At least 16 handlers at once. Messages are logged at `debug` only. `send/2` without a `chat_id` answers an error | Look at the size of your database pool |
| **0.14.0** | An update is confirmed after its handler: nothing is lost at a stop, some may come twice after a crash. An unknown option raises | Give the app 45 s to stop. Payments recognize a repeat. Run your tests |
| **0.13.2** | TDLib's log is off, and its errors no longer come as `%Error{}` without an `@extra` | TDLib only: if you matched on them, use the answers to your requests |
| **0.13.1** | A call may wait up to 15 s for Telegram, not 5 | Nothing |
| **0.13.0** | HTTPoison is gone. `HTTPS_PROXY` is ignored. IPv4 only | Add HTTPoison to your own deps if you use it. Check that the server reaches Telegram |
| **0.12.0** | A screen with an unknown field raises `KeyError`. A path to a file is `{:path, path}` | Move parameters of Telegram into `params:`. Run your tests |
| **0.11.1** | `proxy:` of `Sexy.TDL.open/3` is the path of the config, not `true` | TDLib only: pass the path |
| **0.11.0** | TDLib 1.8.66, its binary is downloaded (until 1.1.0) | TDLib only: run your tests |
| **0.10.0** | A list in `send/2` answers with a list. Failures are maps, not exceptions. No token, no start | Look where you match on `:ok` |
| **0.9.14** | `Sexy.Bot.Screen` is gone, use `Sexy.Bot.build/1`. `send_dice/2` takes an emoji, `send_chat_action/2` Telegram's words | See the CHANGELOG |

The same by call, for those that take or answer something else than they did:

| Call | Before | Now | Since |
|---|---|---|---|
| `Sexy.TDL` without a path in `config :sexy, :tdlib_binary` or `SEXY_TDLIB_PATH` | downloads TDLib | runs the program that Sexy has made for `config :sexy, tdlib: true`. If there is none, it doesn't start, and says what to do | 1.1.0 |
| `{:recv, _}` for what Sexy has no struct for | dropped | a map with strings for keys | 1.1.0 |
| `mix sexy.tdl.install` | downloads TDLib | fails, and says what to do | 1.1.0 |
| `Sexy.TDL.Binary.find()`, `resolve!()`, `ensure_installed()` without a path | look into Sexy's cache, the last one downloads | look for the program that Sexy has made. Without one: `:error`, raises, `{:error, message}` | 1.1.0 |
| `Sexy.TDL.Binary.target()` | the name of the platform | gone | 1.1.0 |
| The answer of every call | `%{"ok" => true, "result" => %{"message_id" => 7}}` | `%{ok: true, result: %{message_id: 7}}` | 1.0.0 |
| `set_commands` | a text | a text, or a list of maps | 1.0.0 |
| `Sexy.Utils.Bot.parse_comand_and_query` | the only name | `parse_command_and_query`, the old name works | 1.0.0 |
| `send(screen)` | an Object only | an Object or a map | 1.0.0 |
| `send(screen)` without `chat_id` | `:ok` | a refusal, `ok` is `false` | 0.15.0 |
| `send([...])` | `:ok` | a list of answers | 0.10.0 |
| `send`, `notify`, `delete_message`, `Sexy.TDL.open`, `Sexy.Bot` with an unknown option | ignored | `ArgumentError` | 0.14.0 |
| `notify`, sent but without its buttons | `ok` is `true` | `ok` is `false`, and there is a `result` | 0.10.0 |
| `Sexy.Utils.split_query("id=0012")` | the number 12 | the text `"0012"` | 0.14.0 |
| `Sexy.Utils.stringify_query(map)` that can't be read back | a broken button | `ArgumentError` | 0.14.0 |
| The buttons of `notify`: `/_delete mid=<id>`, `/_transit mid=<id>-cmd=...` | delete the message with that id | delete the message they are on | 1.0.0 |
| `build(map)` with an unknown field | dropped | `KeyError` | 0.12.0 |
| `file:` without `upload_type:` | the text went alone | the file goes out as a document | 1.0.0 |
| `notify` with buttons in the message, `kb:` | those of the notification took their place | they stay, the others stand below | 1.0.0 |
| The button of `notify` with `navigate:` | deleted the notification, then called `handle_transit` | calls `handle_transit`, then deletes the notification | 1.0.0 |
| `/start@other_bot` in a group | `handle_command` | `handle_message` | 1.0.0 |
| `file: "/a/path"` | documented, sent the path as content | content; a path is `{:path, path}` | 0.12.0 |
| `send_photo(json)` and 7 more, `request(json, method)` | JSON only | a map, or JSON | 1.0.0 |
| `edit_text(map)`, `answer_callback(map)` | a map only | a map, or JSON | 1.0.0 |
| `request` | `(json, method)` | `(method, params)`, a map or JSON, the old order works | 1.0.0 |
| `answer_pre_checkout` | could only approve | `error: "text"` refuses | 1.0.0 |
| `send_message("@channel", text)` | raised | works | 1.0.0 |
| `get_updates(offset)` | `{:ok, _}`, `{:error, _}` or `:error` | `{:ok, _}` or `{:error, _}` | 1.0.0 |
| `get_user_photo(id)` without a photo | the id of some other photo | `nil` | 0.9.14 |
| A proxy's page instead of an answer | an exception | a refusal; the same for a proxy's JSON since 1.0.0 | 0.10.0 |
| `Sexy.TDL.open(name, config, opts)` | kept `config`, the app sent it | sends `config` to TDLib, unless `login: :manual` | 1.0.0 |
| `Sexy.TDL.transmit(name, request)` that isn't sent | could exit | `{:error, :no_backend}`, `{:error, :no_port}` or `{:error, :timeout}` | 1.0.0 |
| The events of `Sexy.TDL` | `{:system_event, :port_exited, status}` | also `{:system_event, :restarted, nil}`: [every receiver needs a clause](#the-app-hears-of-every-restart-of-tdlib) | 1.0.0 |
| `Sexy.TDL.Registry.update(name, app_pid: pid)` | how a worker took the events over | `Sexy.TDL.attach(name, pid)`. The old call works, but may change in 1.x | 1.0.0 |
| `config :sexy, :tdlib_binary`, `SEXY_TDLIB_PATH` that lead to no program | `Sexy.TDL` starts, each `open` fails | `Sexy.TDL` doesn't start, and names the path | 1.0.0 |
| `Sexy.TDL.default_config()` | the login is in `/tmp/tdlib` | names no folder, and `open` raises without one. One under `/tmp` is a warning | 1.0.0 |
| `Sexy.TDL.close(name)` | `:ok` at once | `:ok` once TDLib has closed, up to 10 s | 0.14.0 |
| `Sexy.TDL.open(name, ...)` twice | `{:ok, pid}` | `{:error, {:already_started, pid}}` | 0.10.0 |

---

# Upgrading to 1.1.0

A bot needs nothing. All of this is about `Sexy.TDL`.

## TDLib is no longer downloaded

* **Before:** Sexy downloaded a ready program at the first start, or `mix sexy.tdl.install` did.
* **Now:** Sexy makes that program itself while it is compiled, if your app asks for it with
  `config :sexy, tdlib: true`. It takes the TDLib of your system, or builds one from Telegram's source.
  Without the program `Sexy.TDL` doesn't start, so an app that has it among its children doesn't start
  either. If yours names a program in `config :sexy, :tdlib_binary` or in `SEXY_TDLIB_PATH`, that one runs
  as before, and there is nothing to do here, except in a Dockerfile that calls `mix sexy.tdl.install`: see
  below.
* **Do:** one of the two, before `mix deps.update sexy`.

**Ask for TDLib** in `config/config.exs`:

```elixir
config :sexy, tdlib: true
```

On a Mac and on Debian [install it](guides/tdl-quickstart.md#get-tdlib) first, where the app is compiled and
where it runs. Anywhere else Sexy builds it then, in 10 to 20 minutes, once, and that takes
[a few tools](guides/tdl-quickstart.md#without-a-package). The accounts stay logged in, as long as each keeps
its `database_directory`. The new program takes JSON only. If your app sends it a line like `verbose 2`, send
`%Sexy.TDL.Method.SetLogVerbosityLevel{new_verbosity_level: 2}` instead.

**Or go on with the program that you have.** Sexy 1.0 has put it into the cache of the user who runs the
app. Copy it from there and name it, 1.0 takes the name too. It is TDLib 1.8.66, and it works with 1.1.0, on
the kind of system that it was downloaded for: one from a Mac is no good in an image with Linux.

```sh
# Linux
cp ~/.cache/sexy/tdlib_json_cli-1.8.66-*-*-???????????? tdlib_json_cli
# Mac
cp ~/Library/Caches/sexy/tdlib_json_cli-1.8.66-*-*-???????????? tdlib_json_cli

export SEXY_TDLIB_PATH="$PWD/tdlib_json_cli"
```

In a Dockerfile `RUN mix sexy.tdl.install --to /opt/tdlib_json_cli` fails now. Take it out, and then do one
of the two:

* **With `tdlib: true` in the config:** [these lines](guides/tdl-quickstart.md#docker). Those of the first
  stage stand before `RUN mix deps.compile`, the old one stood after it. Take out the `COPY` of the old
  program and the `SEXY_TDLIB_PATH` too, or that one still counts more than the program that Sexy makes.
* **Or keep the old program,** without `tdlib: true`. The last image that you have built with 1.0 has it.
  Copy it from there, and leave `SEXY_TDLIB_PATH` as it is:
  `COPY --from=my_app:1.0 /opt/tdlib_json_cli /opt/tdlib_json_cli`.

Tests that start the app but open no session need no TDLib. Any program will do there, and with this in
`config/config.exs` Sexy makes none for them, also next to `tdlib: true`:

```elixir
if config_env() == :test do
  config :sexy, tdlib_binary: "/bin/cat"
end
```

If you can't do it now, stay with 1.0: `{:sexy, "~> 1.0.3"}`.

## What has no struct reaches your app

* **Before:** an event that Sexy had no struct for was dropped, with a warning in the log each time.
* **Now:** your receiver gets it as TDLib has sent it, a map with strings for keys:
  `{:recv, %{"@type" => "updateSomethingNew"}}`. The log names each such type once in a session, at
  the level `info`.
* **Do:** look at every receiver of TDLib's events. Its last clause for them has to take anything,
  or such an event crashes it:

  ```elixir
  def handle_info({:recv, _other}, state), do: {:noreply, state}
  ```

## The structs of a newer TDLib

They are made from TDLib 1.8.72. Telegram has changed these since 1.8.66:

| Before | Now |
|---|---|
| `Object.MessageGiftedTon` | `Object.MessageGiftedGrams` |
| `Object.StoryAreaPosition` | `Object.AreaPosition` |
| `export_date` of `Object.ReceivedGift`, `MessageUpgradedGift` and `UpgradeGiftResult` | `mint_date` |
| `minimum_price` of `Object.UpgradedGiftValueInfo` | `min_price` |
| `gift_id` of `Method.SearchGiftsForResale` | `gift_ids`, a list |
| `custom_description` of `Method.SetMessageSenderBotVerification`, a text | an `Object.FormattedText` |
| `Object.InputStoryAreaTypeFoundVenue`, `Method.GetUpgradedGiftWithdrawalUrl` | gone |

* **Do:** nothing, unless your code names one of them. Where it matches on a struct or makes one, the
  compiler says so.

A TDLib that is older than 1.8.72 still has the old names. What it sends under one of them comes as a
map if it is an object, and is left out if it is a field. In a request it wants the old name too, and
a plain map can say it: `%{"@type" => "searchGiftsForResale", "gift_id" => id}`. A field that it
doesn't know it ignores, without an error.

# Upgrading to 1.0.0

What you give to a call of the bot stays as it is, except a button written by hand that deletes
[another message](#the-button-of-a-notification-deletes-its-own-message-only). What you read from its
answer has to change.
A handler that leaves something in its process for the next one has to
[keep it elsewhere](#each-handler-has-a-process-of-its-own).
With TDLib, look at [the login](#sexy-sends-tdlib-its-parameters),
[its folder](#a-tdlib-session-needs-a-folder),
[the restarts](#the-app-hears-of-every-restart-of-tdlib) and, if you have named one, at
[the path of the program](#a-wrong-path-to-the-tdlib-program-stops-the-start).

## Answers have atoms for keys

* **Before:** updates had atoms for keys, answers had strings:
  `%{"ok" => true, "result" => %{"message_id" => 7}}`.
* **Now:** both have atoms, at every depth: `%{ok: true, result: %{message_id: 7}}`.

**The compiler says nothing.** `%{"ok" => true}` still compiles, but no answer matches it any
more. Where nothing else follows, you get a `CaseClauseError`, `WithClauseError` or `MatchError`.
Where another clause follows, it is quiet: a message that was sent is taken for one that was not,
and is sent again or reported as an error. `answer["ok"]` is `nil`, without a word. So change the
app and the version of Sexy in one commit and one deploy, in this order.

### 1. Find who reads answers

List every file that uses the library, and look under which name. Search wherever you keep code
that runs on the server, scripts too:

```sh
grep -rn 'Sexy' lib priv
```

`alias Sexy.Bot, as: Tg`, `import`, `defdelegate`, `&Sexy.Bot.get_chat/1`, a module attribute, a
name in the config: search for the calls under that name, then for the functions of your own that
wrap them.

For each call ask who reads what it returns. Nobody, as with most of `answer_callback` and
`delete_message`: there is nothing to do. Otherwise follow the value to its end, through your
wrapper, out of `result` and into the next function. Write down the files it passes.

### 2. Raise the version, then change the tests

Set `{:sexy, "~> 1.0"}` in `mix.exs`, run `mix deps.get` and `mix test`. What turns red now has
a test that goes through a stand-in for Telegram. Other tests **stay green while the app is
broken**, because the old shape is written in them:

* A mock of `Sexy.Bot` or of your wrapper, and a test that hands an answer to your function by
  itself: give them atoms. Now they turn red where the code has to change.
* A test that expects an answer, or a part of it, from your function: atoms as well.
* A stand-in that speaks HTTP (Bypass, a small Plug) answers with JSON. It stays as it is, only
  `"ok"` must not be missing, and the answer to a screen needs its `message_id`, as Telegram's
  has it: `{"ok": true, "result": {"message_id": 1}}`. If one helper makes both the JSON and the
  answers handed over, make two of it.

A place without a test stays silent. Note it for step 5.

### 3. Change the code

| Before | Now |
|---|---|
| `%{"ok" => true, "result" => %{"message_id" => id}}` | `%{ok: true, result: %{message_id: id}}` |
| `%{"ok" => false, "error_code" => 403}` | `%{ok: false, error_code: 403}` |
| `answer["ok"]` | `answer.ok`, every answer has it |
| `answer["result"]["message_id"]` | `answer[:result][:message_id]`: `nil` for a refusal, as before. `answer.result` raises for one |
| `answer["error_code"]`, `answer["description"]` | `answer[:error_code]`, `answer[:description]`: not every answer has them |
| `get_in(answer, ["parameters", "retry_after"])` | `get_in(answer, [:parameters, :retry_after])` |
| `Map.get(chat, "username", "")` | `Map.get(chat, :username, "")` |
| `Map.take(chat, ~w(id username))` | `Map.take(chat, [:id, :username])` |
| `%{answer \| "ok" => true}` | `%{answer \| ok: true}` |
| `%{"ok" => false, "description" => "..."}` that your code makes to look like an answer | `%{ok: false, description: "..."}`, also in a function given to `with_429_retry/1` |

* **Change a pattern as a whole.** `%{ok: true, result: %{"username" => name}}` compiles and
  never matches.
* **Go on to the next function.** Half a change is worse than none: with `%{ok: true, result:
  me}` in place and `me["id"]` two lines below, the code goes on with `nil`, where before the
  change it would have stopped at the pattern.
* **Look at defaults.** `answer["description"] || ""`, `|| 1` and the third argument of `Map.get`
  hide a key that you missed.
* **Only keys change.** Values are what they were: `status: "administrator"`,
  `description: "Bad Request: chat not found"`.
* **The order of a map may change with its keys.** Don't rely on it: `Map.values(chat)` may give
  the last name before the first.

### 4. What keeps its strings

Don't search and replace over the whole project. What you decode yourself isn't Sexy's, and stays:

* what you ask Telegram for without Sexy, and the answers of other services;
* your own JSON files and columns, the parameters of Phoenix, arguments of Oban jobs, the data that
  a mini app sends in `web_app_data`;
* the body of a request that a stand-in decodes in a test: `Jason.decode!(body)["chat_id"]`.

An answer that you have saved, as JSON or as a term, has strings when it comes back. Read it as it
was saved, or save it anew.

### 5. Check

* Search for the keys that are left, in the folders of step 1. What it finds has to belong to
  step 4, or be no key of an answer at all:

  ```sh
  grep -rnE '"[a-z_]+" *(=>|->|in )|\["[a-z_]+"|[{(,] *"[a-z_]+" *[,)]|^ *"[a-z_]+",?$|== *"[a-z_]+"|~w' lib priv
  ```

  If that is too much to read, search in the files of step 1 only.
* Run dialyzer, if you have it. `The pattern can never match the type` names old patterns, behind
  a wrapper too. It sees neither `answer["ok"]` nor what is inside `result`, so a clean run
  proves nothing.
* Try the places without a test: a message, a button, a file, a payment, somebody who has blocked
  the bot. A stand-in is enough, see
  [Tests without Telegram](guides/bot-quickstart.md#tests-without-telegram).
* After the deploy search the errors and warnings in the log for `ok: true`, for `CaseClauseError`,
  `WithClauseError` and `MatchError`, and for a failure without a reason. What has gone wrong
  quietly isn't there.

### If it is too much for one time

Put this into your wrapper. It gives the old shape back, and you can go on place by place:

```elixir
def deliver(screen, opts \\ []), do: screen |> Sexy.Bot.send(opts) |> with_strings()

# TODO: remove once every reader has atoms
defp with_strings(answer), do: answer |> Jason.encode!() |> Jason.decode!()
```

Calls past the wrapper need the change at once. `delete_message` with `after:` answers
`{:ok, pid}`, and `download/2` a tuple: those don't go through it.

## The button of a notification deletes its own message only

* **Before:** the buttons that `notify/3` makes, `/_delete mid=<id>` and
  `/_transit mid=<id>-cmd=...`, deleted the message with that id, whichever message they were on.
  That was a hole: a person's client can send any id, so whoever can press a button of the bot in
  a group or a channel could have it delete other messages there, whether the app uses `notify/3`
  or not.
* **Now:** they delete the message they are on. With the id of another message nothing is deleted
  and the log has a warning; `handle_transit/3` is called all the same. Data that are on none of
  the buttons of the pressed message are only answered. If Telegram doesn't show the message, a
  deleted one for example, there are no buttons to compare with: nothing is deleted, and
  `handle_transit/3` is called with what has come.
* **Do:** nothing for the buttons of `notify/3`, those that are in chats already included. Only if
  your app edits a notification and leaves its buttons out, a press from a screen that still shows
  them is just answered. Look at three things:
  - Buttons that you write by hand, `grep -rnE '"/?_(delete|transit)' lib test`. One that is to
    delete another message gets a command of its own, and `handle_query/1` calls
    `Sexy.Bot.delete_message/2` and `answer_callback/3`. Take the id from your own data: what
    comes with a press comes from the person's client, which can send any. Such buttons that are
    in chats already delete nothing now, and `handle_query/1` doesn't get their presses. Send
    those screens again if it matters.
  - `navigate: {text, fn mid -> ... end}`: a handler that deletes the notification by the `mid`
    in the data takes `callback_query.message.message_id` instead.
  - Tests that press such a button: they need the message as Telegram sends it, with `message_id`
    and `reply_markup`.

## A list of commands, and a name without a mistake

* **Now:** `set_commands([%{command: "start", description: "Menu"}])` works like the text
  `"start - Menu"`. `Sexy.Utils.Bot.parse_command_and_query/1` is the right name of
  `parse_comand_and_query/1`.
* **Do:** nothing. The text and the old name stay.

## Maps instead of JSON

* **Before:** `send_photo/1`, `edit_reply_markup/1`, `request/2` and six more wanted a JSON
  string, `edit_text/1` a map.
* **Now:** all take a map. `request/2` has the method first.
* **Do:** nothing. When you touch such a call, drop the encoding:

  ```elixir
  %{chat_id: id, message_id: mid, reply_markup: kb} |> Jason.encode!() |> Sexy.Bot.edit_reply_markup()
  Sexy.Bot.edit_reply_markup(%{chat_id: id, message_id: mid, reply_markup: kb})

  Sexy.Bot.request(Jason.encode!(%{pre_checkout_query_id: id, ok: false, error_message: text}), "answerPreCheckoutQuery")
  Sexy.Bot.answer_pre_checkout(id, error: text)
  ```

## Each handler has a process of its own

* **Before:** the handlers of several chats ran one after another in the same process. What one
  left there, the next one found, of whatever chat.
* **Now:** each has its own, which ends with it. If it is killed, by a limit of memory for
  example, it is started once more, and the other chats go on.
* **Do:** look for what your handlers leave in their process:

  ```sh
  grep -rnE 'Process\.put|put_locale|Logger\.metadata|put_dynamic_repo' lib
  grep -rnE ':ets\.new|Registry\.register|start_link|spawn_link|:timer\.apply_(interval|repeatedly)' lib
  grep -rnE 'File\.open|Port\.open|\.connect\(|:dets\.open|random_file' lib
  ```

  - `Process.put/2`, the locale of Gettext, the metadata of the Logger, the dynamic repo of Ecto:
    set them in every handler that needs them. So far they were those of the chat before.
  - An ETS table goes with the process that has made it, and so does an entry in a `Registry`.
    Make the table where your app starts, and enter a process that lives on.
  - A job of `:timer.apply_interval/4` stops with the handler that has started it, and no log says
    so. Start it from a process that lives on.
  - A GenServer that a handler starts with `start_link` stops with the handler if it traps exits,
    and a supervisor always does. Others go on, now also after the bot has stopped. Start them
    under a supervisor of your app.
  - A file, a port or a socket is closed with the handler that has opened it, and a temporary file
    of `Plug.Upload` is deleted, also while a `Task` still works with it. Let the `Task` open it.
  - A bare `spawn_link` that calls `exit/1` after its handler has ended isn't in the log any more,
    nor is a linked process that is killed then. One that raises is, and so is a `Task` or a
    GenServer that fails.

## `handle_update/1` is a callback now

* **Before:** an edited message, a post in a channel, an inline query and every other update
  without a callback of its own was a warning in the log.
* **Now:** it goes to `handle_update/1`, if the session module has such a public function.
* **Do:** `grep -rn 'def handle_update' lib`. If your session module has one that does something
  else, give it another name. If there is none, nothing changes.

## Specs

* **Now:** every function of `Sexy.Bot` has a `@spec`, and the
  [Bot Reference](guides/bot-reference.md) has all of them on one page.
* **Do:** nothing. Dialyzer no longer complains about a map for the buttons of `send_photo/5` and
  the like.

## Several bots

* **Now:** `{Sexy.Bot, name: :admin, ...}` for bots known beforehand, `Sexy.Bot.open/1` for
  others while the app runs. See [Several bots](guides/bot-quickstart.md#several-bots).
* **Do:** nothing with one bot. It needs no name, and the names of its processes are the old
  ones. If you add a second, give the first a `:name` too, and put `with_bot/2` around every call
  outside of its callbacks: a job, a web page, a `Task`. A place you miss raises and says so.

## Webhook

* **Now:** Telegram can bring the updates to your site: `config :sexy, webhook: url,
  webhook_secret: key` and `forward "/telegram", Sexy.Bot.Webhook`. See
  [Webhook](guides/bot-quickstart.md#webhook).
* **Do:** nothing, the bots poll as before.

## Sexy sends TDLib its parameters

Only if you use `Sexy.TDL`.

* **Before:** `Sexy.TDL.open/3` kept its `config`. TDLib asked for it with
  `AuthorizationStateWaitTdlibParameters`, and the app sent it with `transmit/2`. An app that
  didn't had a login that hung without a word.
* **Now:** `open/3` sends it, also after a restart of TDLib, and that question doesn't reach the
  app. If TDLib refuses the parameters, the reason is an error in the log, and only then the
  question comes.
* **Do:** find the place, `grep -rn WaitTdlibParameters lib`.
  - It does nothing but send the config you gave to `open/3`: delete it. Left in place it does no
    harm.
  - It does something else too, like turning on TDLib's log: **that no longer happens, and nothing
    tells you.** Open the session with `login: :manual`, and all is as before.
  - It sends another config than `open/3` gets, another `database_directory` for example: give
    `open/3` the right one. Otherwise TDLib opens the wrong database, and the account looks
    logged out. `login: :manual` helps here too.
  - One of your `:children` waits in its `init/1` for the login: **it waits for good now, and no
    other session opens meanwhile.** TDLib gets its parameters once all the children have
    started. Wait in `handle_continue/2`, or open the session with `login: :manual`.
  - `open/3` gets something that isn't TDLib's parameters, `%{}` in a test for example: it
    raises `ArgumentError` now. Pass the parameters, or `login: :manual`.

## The app hears of every restart of TDLib

Only if you use `Sexy.TDL`.

* **Before:** the app got `{:system_event, :port_exited, status}` if the program had died by
  itself, and nothing if a request had found it dead or another process of the session had
  crashed. Some of what TDLib had said until then was lost. `transmit/2` could end the process
  that called it.
* **Now:** what TDLib has said comes first, then `:port_exited` if the program has died, and in
  every case `{:system_event, :restarted, nil}` when it runs again. Only a receiver among the
  `:children` doesn't get that: it is started again itself. `close/1` passes on what TDLib says
  until it has closed. `transmit/2` never exits: a command that was not sent is answered with
  `{:error, :no_backend}`, `{:error, :no_port}` or, if TDLib hangs and has read nothing for 5
  seconds, `{:error, :timeout}`.
* **Do:** find the places,
  `grep -rnE ':recv|system_event|port_exited|transmit|tdlib_pid|"@type":"close"' lib test`.
  - Each process that gets the events needs a clause for any `{:system_event, type, details}`.
    With one for `:port_exited` only, as the page of `Sexy.TDL` had it, or with clauses for
    `{:recv, _}` alone, the first restart crashes it.
  - A receiver that says `:ok = Sexy.TDL.transmit(...)` may crash at a restart and at `close/1`:
    events go on coming until TDLib has closed, about a second, and `transmit/2` answers
    `{:error, :no_backend}` by then. Take the answer as it comes.
  - The status may be an atom, `:epipe`: `inspect/1` it, don't count with it.
  - If the app waits for answers of TDLib, let it stop waiting at `:restarted`: what the TDLib
    before was asked gets none any more. `%Error{code: 500, message: "Request aborted"}` just
    before that is TDLib's word for what was open when it closed. In both cases it may have done
    the work, so look before you send a message a second time. TDLib takes new requests after the
    next `AuthorizationStateReady`. And take an answer that comes late: a request may have gone to
    the new TDLib before your receiver got to read that it runs.
  - A `catch` around `transmit/2` can go. Look at the answer instead.
  - What the app does of its own about a restart can go too: closing and opening the session at
    `:port_exited`, which Sexy starts again anyway, or watching the pid of the program.
  - Tests with a program of your own in place of `tdlib_json_cli`: Sexy closes it with
    `{"@type":"close","@extra":"sexy_close"}`. One that compares the whole line with
    `{"@type":"close"}` is killed after 10 seconds.

## A TDLib session needs a folder

Only if you use `Sexy.TDL`.

* **Before:** `Sexy.TDL.default_config/0` had the folder `/tmp/tdlib`, and up to 0.13 our guides
  named one under `/tmp` too. Systems clean `/tmp` up, and the login of the account goes with it.
* **Now:** there is no default. `Sexy.TDL.open/3` raises `ArgumentError` if `database_directory` is
  `nil` or empty, and if your app sends the parameters itself, `Sexy.TDL.transmit/2` does. A
  folder under `/tmp` works, with a warning in the log.
* **Do:** look which folder your config names, `grep -rnE 'database_directory|tdlib_data_root' lib config`.
  - One outside of `/tmp`: nothing.
  - One under `/tmp`, `/tmp/tdlib_data/my_account` for example: move it.
  - None: the account is logged in in `/tmp/tdlib`. Move that, with a new folder the account would
    have to log in again.
  - An empty one, from a variable that isn't set for example: the login is in the directory in
    which the app was started. Move `td.binlog` and the files `db.sqlite*` from there.

To move a folder, stop the app, and name the new place in the config before you start it again:

```bash
mkdir -p /var/lib/my_app/tdlib
mv /tmp/tdlib /var/lib/my_app/tdlib/my_account
```

If the app has already been started with the new place, there is a folder without your login.
Rename that one first, or `mv` puts the old folder inside of it.

In a container `/tmp` goes with the container: stop it, don't remove it, and copy the folder to a
volume with `docker cp`. A systemd service with `PrivateTmp` loses it when it stops: end the
session with `Sexy.TDL.close/1` in a remote shell and copy the folder first.

## A wrong path to the TDLib program stops the start

For apps with `config :sexy, :tdlib_binary` or `SEXY_TDLIB_PATH`.

* **Before:** `Sexy.TDL` started with any path. If there was no program, each `open/3` failed.
* **Now:** `Sexy.TDL` doesn't start and names the path, so an app that has it among its children
  doesn't start either.
* **Do:** look where a path is set, `grep -rnE 'tdlib_binary|SEXY_TDLIB_PATH' . --exclude-dir=deps --exclude-dir=_build`,
  and that the file is there and may be run.
  - A path that is wrong on purpose, for tests: name one that exists, `/bin/cat` for example, as
    long as they open no session.

## The application `:sexy` has to run

* **Before:** it had no processes of its own, and nobody noticed when it wasn't started.
* **Now:** it keeps the names of the bots. Without it a bot doesn't start: `Sexy.Bot | the
  application :sexy isn't started`.
* **Do:** nothing as a rule, Mix and a release start it before your app. If yours has
  `runtime: false` for Sexy, a list of `:applications` of its own, or runs with `--no-start`, call
  `Application.ensure_all_started(:sexy)` before the bot starts.

## Tests that write the address of Telegram into `:persistent_term`

* **Before:** the only way to a stand-in was `:persistent_term.put({Sexy.Bot, :api_url}, ...)`.
* **Now:** `{Sexy.Bot, token: "test", session: MyApp.Session, api_url: "http://localhost:4000"}`.
  The address is without `/bot<token>`, which Sexy adds.
* **Do:** nothing, the old way works for a bot without a name, except for `download/2`, which
  raises without a started bot. But the key is internal, so better use `:api_url`. With it the
  test starts the bot, and the bot polls: the stand-in answers `getUpdates` with
  `{"ok": true, "result": []}`.
  See [Tests without Telegram](guides/bot-quickstart.md#tests-without-telegram).

# Older versions

The sections from here on show answers as they were then, `%{"ok" => false}`. If you go to 1.0.0
in one step, write `%{ok: false}` wherever they tell you to look at an answer.

# Upgrading to 0.15.0

Function signatures and dependencies are unchanged, and most apps have nothing to do.

## At least 16 queues

* **Before:** a bot had as many queues for its chats as the server has cores. On one core
  a slow handler held up every chat.
* **Now:** at least 16. Updates of one chat are handled in order as before.
* **Do:** nothing, as a rule. On a server with fewer than 16 cores more handlers run at
  once, up to 16, and share the connections of your database pool (`pool_size`, 10 in a
  usual Ecto app). A handler that waits for another service inside a transaction holds its
  connection all that time: move the call out of the transaction.

## Messages are not in the log

* **Before:** a message that could not be sent was logged in full, an update without a
  callback too, and the crash of a handler came with the update.
* **Now:** at the levels above `debug` only the chat or the update, the type and the
  reason. The rest is logged at the level `debug`.
* **Do:** nothing, or `config :logger, level: :debug` where you want to see it. If you
  search your logs, `Sexy.Bot update handler crashed` is now
  `Sexy.Bot | the handler of update 123 crashed`, `Unknown update in poller` is
  `Sexy.Bot | Unknown update 123`, and `Failed to send message` goes on with the chat and
  the type. With a crash, all that stands in quotation marks is `"[hidden]"`. What you
  write without them stays, `raise "no user #{name}"` for example.

## `send/2` without a chat

* **Before:** an Object with `chat_id: nil` was logged, and the answer was `:ok`.
* **Now:** the answer is `%{"ok" => false, "description" => "not sent: chat_id is nil"}`.
* **Do:** nothing, unless you match on that `:ok`.

# Upgrading to 0.14.0

Function signatures and dependencies are unchanged. Three things to look at before
you deploy: the time your app gets to stop, handlers that must not run twice, and
options that were ignored so far.

## Updates are confirmed after they are handled

* **Before:** Telegram was told "received" when an update was handed to its handler.
  A deploy or a crash lost everything still in the queue.
* **Now:** Telegram is told once the handler has finished. At a stop the bot takes no
  new updates, lets the handlers work off what they have (up to 20 s), and confirms it.
  After a crash Telegram gives the unfinished ones again.
* **Do:**
  - Give the app at least 45 s to stop: `TimeoutStopSec` of systemd (90 by default),
    `stop_grace_period` of Docker Compose (10 by default), `terminationGracePeriodSeconds`
    of Kubernetes (30 by default). An app that is killed earlier loses nothing, but
    more updates are handled twice.
  - Put `Sexy.Bot` **after** your Repo and everything else the handlers use in the
    supervision tree: children stop in reverse order, and the handlers still work then.
  - Make everything that moves money or can't be undone safe to repeat: payments by
    `telegram_payment_charge_id`, a button "confirm" by the status it changes. Telegram
    can only be told "everything up to here". So after a crash, or a stop that ran out
    of its 20 s, it also repeats updates that were finished behind an unfinished one.
  - A handler that raises has finished, its update is not repeated.
  - Stop the old copy of the app before you start the new one. While two copies run on
    one token, as in a rolling update of Kubernetes, both get the updates that are
    still in work, and both handle them.
  - Long work belongs in a process of its own. When all chats wait for a handler that takes
    more than 5 s, because 100 updates have come since, the bot goes on without waiting for it
    and its queue. An error in the log says so: these are lost if the process of that handler
    dies, or the bot stops, before they end.

## A crash of a linked process stays away from the handlers

* **Before:** when a process that a handler had linked itself to (`spawn_link`,
  `Task.async`) crashed, the dispatcher died too, and the queue of its chats was lost.
* **Now:** it is logged, and the handler goes on. `Task.await/2` still raises there.
* **Do:** nothing, unless a handler relied on dying with such a process.

## Unknown options raise

* **Before:** `Sexy.TDL.open/3`, `Sexy.Bot.start_link/1`, `send/2`, `notify/3` and
  `delete_message/3` ignored options they don't have.
* **Now:** they raise `ArgumentError`, which names the option.
* **Do:** remove them. If you pass options through from your own functions, look
  there. `encryption_key:` in `open/3` never encrypted anything: such a database is
  **not encrypted**. To encrypt a new one set `database_encryption_key` in the config.
  It doesn't open an old one: change its key with TDLib's `setDatabaseEncryptionKey`.

## Closing a TDLib session

* **Before:** `Sexy.TDL.close/1` returned at once, and TDLib held its database for
  about a second more.
* **Now:** it returns when TDLib has closed the database and the program has left,
  usually after a second. A program that doesn't leave within 10 s is killed, with
  a warning.
* **Do:**
  - Drop your own waiting for the program after `close/1`.
  - Many sessions: `Sexy.TDL.close_all(timeout)` before the app stops, in
    `c:Application.prep_stop/1` for example. It closes them side by side.
  - Monitor the pid that `open/3` returns to learn that a session has died for good.
    The reason is `{:shutdown, :closed}` after `close/1`, and another one if it died.
  - A stand-in for the program in your tests should say
    `{"@type":"updateAuthorizationState","authorization_state":{"@type":"authorizationStateClosed"}}`
    to `close` and exit on `exit`, or closing it takes 10 s.
  - A wrapper script of your own in `:tdlib_binary` has to start the program with
    `exec`: Sexy takes the pid it has started for TDLib's.

## Button data

* **Before:** floats were cut to two decimals, `0012` was read as `12`, and a value
  with `=` was dropped.
* **Now:** what `Sexy.Utils.stringify_query/1` writes, `split_query/1` reads. Money
  looks as before: `59.97`, `100.00`, and `0.1 + 0.2` is `0.30`. Other floats keep
  their digits: `55.751244`. A string of digits like `"42"` still comes back as a number.
* **Do:**
  - `stringify_query/1` raises if a value contains `-<key>=`, or a key has other
    characters than letters, digits and `_`. Text typed by users doesn't belong there.
  - If a handler expects a number and people type codes with leading zeros, it gets
    a string for those now.
  - `handle_transit/3` gets the `mid` and `cmd` of your own path, if there are any.

## Media

* **Before:** the type was guessed from the first letter of a file_id: photo, video
  or animation. Everything else failed at Telegram.
* **Now:** `media: {:voice, file_id}` names it. Bare file_ids work as before, and
  those of voice messages, documents, audio files, stickers and video notes are
  recognized. What isn't gets `%{"ok" => false, "description" => "not sent: ..."}`
  without a request.
* **Do:** nothing. For a link name the type: `media: {:photo, "https://..."}`.

## Rate limits of more than a minute

* **Before:** `send/2` and `notify/3` slept as long as Telegram asked, then tried again.
* **Now:** so they do in your own processes. In the handler of an update, which other
  chats wait behind, they sleep up to 60 s. If Telegram asks for more, you get the 429
  at once, with the time in `response["parameters"]["retry_after"]`.
* **Do:** nothing, unless you send mailings from a handler. Start a process for them.

## The TDLib binary in the cache

* **Before:** `tdlib_json_cli-<version>-<target>`.
* **Now:** the checksum is part of the name. The first start copies the old file if
  it is the right one, and downloads it otherwise.
* **Do:** nothing, unless you put a build of your own there by hand. Name it in
  `config :sexy, :tdlib_binary` instead.

# Upgrading to 0.13.2

Function signatures and dependencies are unchanged. Nothing changes for apps that
only use `Sexy.Bot`.

## TDLib's log is off

* **Before:** Sexy started TDLib with its log at level 2 (warnings), in the pipe
  that TDLib's answers use. TDLib prints other people's texts there as they came,
  so a line of such a text could arrive as an event that never happened.
* **Now:** the log is off, and turning it on is up to your app. `verbose 0` is
  passed on again.
* **Do:**
  - If you don't need the log, nothing. `verbose` commands can go.
  - If you read TDLib's lines in your app's debug log, send the log to a file: see
    "TDLib's log" in the TDLib Reference. A higher level alone brings nothing.
  - A stand-in for the program in your tests now gets a `setLogStream` request
    before anything your app sends.

## Errors in TDLib's log no longer reach your app

* **Before:** Sexy sent your app the errors it found in TDLib's log, as
  `{:recv, %Sexy.TDL.Object.Error{}}` without an `@extra`.
* **Now:** an error without an `@extra` is the answer to a request you sent
  without one.
* **Do:** if your app acted on those errors, take them from where TDLib delivers
  them:
  - a refused request: the answer to it. Give the request an `@extra` to know
    which one it was;
  - a message that was not sent: `UpdateMessageSendFailed`. The answer to
    `sendMessage` only says that the message is on its way. Code and text can
    differ from the log's: `CHAT_WRITE_FORBIDDEN` has code 400 there, not 403;
  - a story that was not posted: `UpdateStoryPostFailed`;
  - a frozen account: `UpdateFreezeState`, and `FROZEN_METHOD_INVALID` in the
    answers and `UpdateMessageSendFailed`;
  - a banned account: the session closes as after a logout. The reason is in the
    answer to a request if Telegram refused one with it, otherwise only in TDLib's
    log. So is the cause of a failed download.

# Upgrading to 0.13.1

Function signatures and dependencies are unchanged.

## JSON calls wait up to 15 s

* **Before:** a Bot API JSON call gave up after 5 s.
* **Now:** after 15 s. Telegram itself holds a call that hits a short flood
  limit for up to 8 s and then executes it.
* **Do:**
  - Raise your own limits around Sexy calls: `Task.await/2`,
    `Task.async_stream/3` and `GenServer.call/3` give up after 5 s by default.
    Allow 15 s per call; `Sexy.Bot.send/2` makes up to two in a row (for each
    item of a list), `Sexy.Bot.notify/3` up to three. The wait after a 429
    comes on top. `:infinity` is safe: every call has its own deadline.
  - If your bot takes payments: updates of one chat wait for each other, and
    so do chats that share a dispatcher partition. A handler stuck on a call
    that Telegram never answers now holds them up for 15 s, and a pre-checkout
    query has to be answered within 10. A send that may wait can go to a task
    of its own, but then it is no longer in order with the rest of the chat.

## TDLib gets its log level at launch

* **Before:** Sexy sent the program a `verbose 2` command once it was up. If
  your app sent a `verbose 0` of its own, whichever came last won.
* **Now:** the level is the program's first argument, and `verbose 0` is ignored
  with a warning: at that level TDLib logs no errors, and Sexy reads bans and
  freezes from them.
* **Do:**
  - Drop `verbose 0` if your app sends it. TDLib's method
    `setLogVerbosityLevel` with level 0 has the same effect, and Sexy does not
    stop that one.
  - Does a worker from `children:` make itself the receiver in its `init/1`
    (`Sexy.TDL.Registry.update(session, app_pid: self())`)? It has to do that
    before it sends anything. TDLib's first `updateAuthorizationState` comes
    sooner than it used to, and a worker that sends first now mostly misses it.
    To be sure, ask for it afterwards:
    `Sexy.TDL.transmit(session, %Sexy.TDL.Method.GetAuthorizationState{})`.
  - Does `:tdlib_binary` or `SEXY_TDLIB_PATH` point at a wrapper script? It has
    to pass its arguments on (`exec /path/to/tdlib_json_cli "$@"`). Otherwise
    TDLib logs everything, 2FA passwords and login codes included, into your
    app's debug log.
  - A stand-in in your tests has to accept an argument: `/bin/cat` takes it for
    a file name and exits.

# Upgrading to 0.13.0

0.13.0 replaces the Bot API HTTP client: HTTPoison/hackney 1.x is gone, OTP
`:httpc` takes its place. Function signatures and the error-map contract are
unchanged. Sexy.TDL is unchanged apart from the TDLib download's trust store
(see below).

## HTTPoison is no longer pulled in

* **Before:** Sexy brought HTTPoison 1.8 and hackney 1.25 into your app and
  pinned them. Libraries that need hackney 4 (ex_aws ≥ 2.7, stripity_stripe,
  aws) or HTTPoison 2.x could not resolve together with Sexy.
* **Now:** Sexy's runtime dependencies are jason, base62 and castore.
* **Do:**
  - If your code calls `HTTPoison` or `:hackney`, add it to your own deps: it
    compiled before only because Sexy brought it.
  - If another library in your app uses hackney without requiring it (ex_aws,
    swoosh and sentry do by default), add `{:hackney, "~> 1.25"}`, or the
    version that library asks for. Nothing warns you otherwise: the app
    compiles, then swoosh and sentry stop it at boot, and ex_aws raises at
    its first request.
  - If castore is already in your lock (Req, Finch and Mint use it), run
    `mix deps.update sexy castore`: Sexy needs castore 1.0.22 or newer.
  - Then run `mix deps.unlock --unused`.

## Proxy environment variables are ignored

* **Before:** Bot API requests went through `HTTPS_PROXY` / `ALL_PROXY`
  (either case) when one was set, and an empty one crashed every call.
  `HTTP_PROXY` was never used: Bot API URLs are https.
* **Now:** Bot API requests always connect to api.telegram.org directly.
  Sexy logs a warning at start if `HTTPS_PROXY` or `ALL_PROXY` is set.
* **Do:** if your bot reaches Telegram only through such a proxy, stay on
  0.12.x and open an issue; 0.12.x keeps the silent hangs and the certifi
  2.15 trust store this release removes. TDLib proxy mode
  (`Sexy.TDL.open/3` `:proxy`) is unaffected.

## IPv4 only

* **Before:** hackney 1.25 tried IPv6 first, then IPv4.
* **Now:** Bot API calls connect over IPv4 only.
* **Do:** on the host that runs the bot, try
  `curl -4 https://api.telegram.org` before you upgrade. Where Telegram is
  reachable only over IPv6 (no IPv4, or IPv4 to Telegram blocked), calls fail
  with `{:failed_connect, ...}`: stay on 0.12.x and open an issue, at the cost
  noted in the section above.

## Parallel calls are not limited

* **Before:** hackney ran at most 50 calls at a time; the others waited for a
  slot and failed after 8 s.
* **Now:** every call starts at once. One that finds no idle connection opens
  its own, which stays open for 20 s after the answer.
* **Do:** nothing for normal use. If you send to many chats with a process per
  chat, set a limit, e.g.
  `Task.async_stream(chats, &notify/1, max_concurrency: 30, timeout: :infinity)`.
  About 1000 sends at once use up the usual limit of 1024 open files; until
  those connections close, every new socket of your app fails too.

## Timeouts are deadlines

* **Before:** TCP connect had hackney's 8 s default, but the TLS handshake
  had no limit: a peer that accepted TCP and never answered the handshake
  blocked the call (and the Poller) forever, and so did an upload to a peer
  that stopped reading. Response headers and chunked bodies had an idle
  timer per read, so a trickle never ended; a `Content-Length` body was read
  under one `recv_timeout`.
* **Now:** each call has a total deadline:
  - JSON calls: 15 s (5 s in 0.13.0);
  - `get_me`: 5 s;
  - `get_updates`: 10 s;
  - uploads: 20 s + 1 ms per 128 bytes. A 50 MB file gets about 7 minutes,
    which assumes an uplink of roughly 1 Mbit/s or faster. An upload whose
    peer stops reading for 20 s fails at once.

  Within it, the TCP connect and the TLS handshake get at most 8 s each. The
  deadline needs OTP 27.2+ (or 26.2.5.4+, 25.3.2.15+; the patch levels under
  OTP below are all newer). Older `:httpc` starts it only once the request is
  sent: connecting (up to 16 s, for `get_me` 10 s) comes on top, and an
  upload's send phase is bounded only by the 20 s stall guard.
* **Do:** nothing, unless you upload over links slower than about 1 Mbit/s.
  As with any client, a call that timed out may still have reached
  Telegram.

## A dropped connection reads as a timeout

* **Before:** a call whose pooled connection dropped returned an error at
  once.
* **Now:** it returns `:timeout` at its deadline (15 s for JSON calls).
  `:httpc` repeats such a call by itself; Sexy lets that copy go out without
  its body, so a message, invoice or poll never arrives twice. `get_me`
  and `get_updates` are repeated for real: they change nothing.
* **Do:** nothing. As before, an error does not tell whether Telegram executed
  the call.

## Error descriptions

* **Now:** transport errors read like
  `"HTTP error: {:failed_connect, [{:to_address, {~c\"api.telegram.org\", 443}}, {:inet, [...], :econnrefused}]}"`
  instead of `"HTTP error: :econnrefused"`; a crash of `:httpc`'s profile
  manager reads `"HTTP error: :httpc_manager_down"`. `get_updates/1` returns
  `{:error, reason}` with the httpc reason.
* **Do:** if you match on these strings, match on `"ok" => false` instead.

## Trust store

* **Now:** HTTPS is verified against castore's CA bundle (≥ 1.0.22), not
  against certifi 2.15. hackney 1.x froze certifi 2.15, and that bundle still
  trusted emSign ECC Root CA - G3, whose intermediates had compromised keys.
  The host's CA store is not used (the TDLib binary download used it before),
  so images without `ca-certificates` work. An escript has no files on disk,
  so the bundle can't be read there and every Bot API call fails with
  `{:options, {:cacertfile, ...}}`.
* **Do (escript):** ship the bot as a release (`mix release`), or stay on
  0.12.x.
* **Do (TLS inspection):** on a host whose private root CA is only in
  the OS store, the TDLib binary download now fails with `unknown_ca` when
  the cache is empty: `Sexy.TDL` fails at start, and so does
  `mix sexy.tdl.install`. Point `SEXY_TDLIB_PATH` or
  `config :sexy, :tdlib_binary` at a binary fetched outside the inspection.
  A cache filled by 0.11/0.12 keeps working (same TDLib 1.8.66 file). The
  override skips Sexy's sha256 check, so verify the file against
  `priv/tdlib/manifest.json`. A file placed into the cache by hand skipped it
  too, until 1.0.0.

## Crash reports of `:httpc`

* **Now:** `Sexy.Bot` adds a primary `:logger` filter, `:sexy_httpc`. OTP
  prints a crashed `:httpc` process with everything it held: the request (the
  URL with the bot token, the message) and what it had read of the answer. The
  filter puts `:redacted_by_sexy` in their place and keeps the crash reason.
* **Do:** nothing, unless your app uses `:httpc` itself: its crash reports are
  redacted the same way.

## OTP

* On OTP < 28.4 a call answered `503` with `Retry-After` returns `:timeout`
  instead of `HTTP 503`: older `:httpc` repeats it by itself, and there too
  the copy goes out without its body.
* Keep OTP on a current patch release (27.3.4.21+, 28.5.0.10+, 29.2+).
  Earlier ones have critical TLS-client CVEs (CVE-2026-129343,
  CVE-2026-124286, CVE-2026-89422, CVE-2026-55953), whichever HTTP client you
  use.

# Upgrading to 0.12.0

0.12.0 makes `Sexy.Bot.build/1` strict and adds `params` for extra Bot API
parameters. No TDL changes.

## Unknown Object keys raise

* **Before:** `Sexy.Bot.build/1` (and `Sexy.Bot.notify/3`) silently dropped
  keys that aren't Object fields — `%{chat_id: 1, text: "hi", silent: true}`
  sent a message with no trace of `silent`.
* **Now:** such a key raises `KeyError`.
* **Do:** run your test suite; for every `KeyError`, either fix the typo or
  move the key into `params` if it is a Bot API parameter
  (`%{..., params: %{disable_notification: true}}`). Keys only used by your
  app belong in `update_data`.

## Extra Bot API parameters: `params`

* **Now:** `params: %{...}` is merged into the `send*` request for every
  content type, multipart uploads included:
  `params: %{link_preview_options: %{is_disabled: true}}`. Text and
  file_id sends without `params` carry the same parameters as before;
  uploads change only as described below.
* Parameters Sexy sets itself (`chat_id`, `text`/`caption`,
  `entities`/`caption_entities`, `parse_mode`, `reply_markup`, the media
  field) can't be overridden through `params` — use the Object fields; a
  clash raises `ArgumentError`.

## Uploading from disk: `{:path, path}`

* **Before:** docs said `file:` accepts "content or path", but a path string
  was sent as the file's **content** — Telegram received a file containing
  the path text.
* **Now:** `file:` is content (binary); pass `file: {:path, path}` to upload
  a file from disk. A missing or unreadable file returns `%{"ok" => false, ...}` (logged)
  before any request is sent. Same for `Sexy.Bot.send_photo/5` & co.
* **Do:** replace `file: "/some/path"` with `file: {:path, "/some/path"}`
  (or `File.read!/1` it yourself).

## Upload captions with entities

* **Before:** uploads ignored `entity` and always used `parse_mode: "HTML"`.
* **Now:** uploads send `caption_entities`, and `parse_mode` follows the same
  rule as other sends (HTML only when `entity` is empty). If you relied on
  HTML markup in an upload caption **while** also passing `entity`, drop one
  of them.

---

# Upgrading to 0.11.1

0.11.1 changes how proxy mode is selected. No Bot API changes.

## Proxy mode: pass the config path

* **Before:** `Sexy.TDL.open/3` with `proxy: true` expected a `proxy.conf`
  at `<tdlib_data_root>/<session>/proxy.conf`; a missing file was reported
  as a `{:system_event, :proxy_conf_missing, path}` message and the port
  still tried to launch.
* **Now:** pass the path itself — `proxy: "/etc/proxychains/my-account.conf"`
  (`proxy: false`, the default, means no proxy). A missing file fails
  `open/3` synchronously with the standard port error
  (`{:port_failed, :proxy_conf_missing}` inside the usual supervisor
  wrapper) — the same shape as any other port failure, no special casing.
* **Do:** replace `proxy: true` with your config path; drop the per-session
  `proxy.conf` convention if you had one. Sessions started without a proxy
  are unaffected.

---

# Upgrading to 0.11.0

0.11.0 ships prebuilt `tdlib_json_cli` binaries with platform auto-detection
and regenerates the TDLib types for **TDLib 1.8.66**. No Bot API changes.

## Binary resolution

* **Before:** `config :sexy, :tdlib_binary` was required; you built
  `tdlib_json_cli` yourself.
* **Now:** optional. Without it, `Sexy.TDL` downloads the prebuilt binary for
  your platform (`linux-x64`, `linux-arm64`, `macos-arm64`) at startup into
  the user cache (`~/.cache/sexy` on Linux, `~/Library/Caches/sexy` on
  macOS), verifying its sha256 against `priv/tdlib/manifest.json`. A
  configured path stays authoritative — it is used as-is and never falls
  back to auto-download.
* **Do:** keep `:tdlib_binary` pointing at your binary, but rebuild it from TDLib 1.8.66 (see
  below). The download is gone again since 1.1.0:
  [TDLib is no longer downloaded](#tdlib-is-no-longer-downloaded).

## TDLib 1.8.66 types

* Object/Method structs jump from TDLib ~1.8.0-era to 1.8.66: 2370 objects +
  1010 methods (was 1772 + 786). Telegram renamed/removed some types in
  between — code matching on structs that no longer exist breaks; run your
  suite after upgrading.
* The shipped binary and the structs are generated from the **same TDLib
  commit**. An old self-built binary speaks the old schema and will produce
  events the new structs don't model — upgrade the binary together with the
  library.
* TDLib 1.8.66 reports a frozen account with `updateFreezeState`, and refuses
  requests and messages with `FROZEN_METHOD_INVALID`. Canary one session before
  rolling a fleet.

## Proxy mode

proxychains keeps working: prebuilt linux binaries link libc dynamically
(`LD_PRELOAD` requires that), with OpenSSL/zlib/libstdc++ static. The
proxychains command now quotes the binary and `proxy.conf` paths.

---

# Upgrading to 0.10.0

0.10.0 is a reliability release: 37 audited defects fixed across the Bot core,
the TDL runtime, and the mix tasks. Most fixes are invisible. This guide lists
every public call whose **observable behavior changed** and what to do about it.

## Sexy.Bot

### `Sexy.Bot.start_link/1` — fails fast on bad config

* **Before:** `token: nil` (unset env var) or a typo'd `session:` module started
  a green supervision tree that silently never worked.
* **Now:** raises `ArgumentError` at boot for a nil/empty token; raises if the
  session module can't be loaded.
* **Do:** nothing if your config is correct. If your deploy relied on the bot
  booting without a token, set `BOT_TOKEN` before start.

### `Sexy.Bot.send/2` with a list — returns per-item results

* **Before:** `send([a, b, c])` returned `:ok`, discarding every response.
* **Now:** returns the list of Telegram responses in order, so partial failures
  (blocked users, rate limits) are visible.
* **Do:** if you pattern-matched `:ok = Sexy.Bot.send(list)`, match the list
  instead: `results = Sexy.Bot.send(list)`. Single-object `send/2` is unchanged.

### Rate limiting — automatic single retry

* **Before:** a 429 from Telegram was logged and lost.
* **Now:** the send is retried once after the `retry_after` interval Telegram
  asks for. The call **blocks** for that time (seconds).
* **Do:** nothing. For large broadcasts, still check per-item results.

### `Sexy.Bot.notify/3` — button failure is no longer silent

* **Before:** if the message was sent but the dismiss/navigate buttons could not
  be attached (rate limit, `callback_data` over 64 bytes), `notify` returned
  `"ok" => true` and the user got an undismissable notification.
* **Now:** returns that error map (`"ok" => false`) with `"result"` still
  holding the sent message, so `message_id` stays available.
* **Do:** if you check `notify(...)["ok"]`, decide how to handle the partial
  case; `["result"]["message_id"]` is present either way when the send worked.

### API error returns — error maps instead of exceptions

* **Before:** a non-JSON response (e.g. an HTML 502 from a proxy during a
  Telegram outage) raised `Jason.DecodeError` in *your* calling process; some
  transport errors raised `Protocol.UndefinedError` inside the error handler.
* **Now:** every `Sexy.Bot.Api` method returns the documented
  `%{"ok" => false, "description" => ...}` map for any transport/JSON failure.
* **Do:** remove any `rescue Jason.DecodeError` you added around send calls.
  Note: transport error descriptions now use `inspect/1`
  (`"HTTP error: :timeout"` instead of `"HTTP error: timeout"`).

### Callback query format — dashes in values now parse

* **Before:** `Sexy.Utils.split_query/1` split pairs on every `-`, silently
  corrupting values containing dashes: `"id=-1001234-page=2"` parsed as
  `%{id: "", page: 2}`. The library's own `notify(..., navigate: ...)` flow was
  affected.
* **Now:** `-` splits pairs only when followed by `key=`. Negative IDs, UUIDs,
  and dates in values round-trip correctly. Old callback buttons already in
  chats keep parsing the same (or better).
* **Do:** nothing, unless a value must contain the literal sequence `-key=` —
  that sequence is reserved as the pair separator; `=` in values remains
  unsupported.

### Session callbacks — optional means optional

* **Before:** `handle_poll/1` was documented optional but dispatched
  unconditionally (crash per poll update if missing); `handle_transit/3` was
  invoked unguarded, *after* the message was already deleted.
* **Now:** all optional callbacks are guarded. `/_transit` verifies the handler
  exists before deleting anything. `handle_poll/1` now also receives
  `%{poll_answer: ...}` updates (individual votes), which were previously
  dropped as unknown.
* **Do:** if you implement `handle_poll/1`, be ready for both `%{poll: ...}`
  and `%{poll_answer: ...}` shapes.

### Delivery semantics (informational)

The poller now survives malformed updates, network noise, and handler crashes,
and the update offset survives poller restarts. Delivery is meant to be
**at-least-once**, but is only since 0.14.0: until then a restart could lose
updates that were waiting for their handler. Keep payment handlers idempotent (deduplicate by
`update_id` or `telegram_payment_charge_id`).

Updates of the **same chat are now processed in order** (partitioned dispatch
keyed by chat id) — previously all updates ran as unordered concurrent tasks
and two quick messages from one user could be handled in reverse. Different
chats still run concurrently. Note the ceiling: a slow handler delays other
chats that hash into the same partition.

## Sexy.TDL

### `Sexy.TDL.open/3` — honest returns

* **Before:** opening a session name that was already running silently clobbered
  the running session's registry entry and started a second tdlib on the same
  database. Opening with a broken `:tdlib_binary` returned `{:ok, pid}` and the
  failure event went nowhere.
* **Now:** returns `{:error, {:already_started, pid}}` for a duplicate name and
  `{:error, reason}` (synchronously) when the port can't be opened.
* **Do:** handle the two error tuples if you retry opens.

### `Sexy.TDL.close/1` — actually closes

* **Before:** `close/1` stopped the session supervisor, which the
  `DynamicSupervisor` then immediately resurrected: the session survived as a
  zombie or crash-looped the whole account supervisor. Closing a stale session
  could exit the caller with `:noproc`.
* **Now:** the session is terminated for real (`terminate_child`), never
  resurrected, and `close/1` never exits the caller.
* **Do:** nothing — `close/1` now does what its docs always claimed.

### Port death — automatic restart, then permanent stop

* **Before (no proxy):** tdlib dying was *undetectable* — transmits silently
  vanished, no event, no restart. **Before (proxy):** detected but the session
  stayed a zombie forever.
* **Now:** the Backend/Handler pair restarts with a fresh port automatically
  (up to 5 times in 30s). You still get `{:system_event, :port_exited, status}`
  before each restart. A session that keeps failing dies alone — it does not
  cascade into other sessions. Its registry entry is cleaned up automatically.
* **Do:** monitor the pid from `open/3` (or watch for repeated `:port_exited`)
  if you want to re-open persistently failing sessions yourself.

### System/proxy events — delivered directly

* **Before:** `{:system_event, ...}`/`{:proxy_event, ...}` were relayed through
  the Handler and were lost on cold start and during restarts.
* **Now:** the Backend sends them straight to your `app_pid`. Same tuples, same
  `handle_info` clauses — they just actually arrive now.
* **Do:** nothing.

### Supervision shape

`Sexy.TDL`'s children now use `:rest_for_one`: if the session Registry crashes,
dependent processes restart into a consistent empty state instead of running as
zombies against an empty table. After such a reset (or any session supervisor
death) re-open your sessions — entries no longer linger with dead pids.

### `Sexy.TDL.transmit/2` — meaningful return value

* **Before:** returned the raw message tuple from `Kernel.send/2` (useless), and
  "successfully" wrote into dead ports (the data silently vanished). During a
  Backend restart it exited the caller with `:noproc`.
* **Now:** returns `:ok` when the command was actually written to the port,
  `{:error, :no_backend}` / `{:error, :no_port}` otherwise. Writing to a dead
  port fails loudly and triggers the pair restart.
* **Do:** if you matched on transmit's return, match `:ok` now.

### Inline keyboards in received messages

`vector<vector<T>>` fields (e.g. `ReplyMarkupInlineKeyboard.rows`) are now
recursively deserialized: inner elements arrive as `%Sexy.TDL.Object.*` structs
instead of raw string-keyed maps. If you worked around this by matching raw
maps, switch to matching the structs.

## Mix tasks

### `mix sexy.tdl.setup`

No longer offers to generate types — `Sexy.TDL.Object`/`Method` are bundled
with the library. Prompts fail with a clear message instead of a crash when run
without an interactive terminal.

### `mix sexy.tdl.generate_types`

Still available for regenerating types when a new TDLib version ships — run it
**inside the sexy repository (or a fork)**. It now refuses to run in a consumer
project (the generated modules would duplicate the ones compiled in the `:sexy`
dependency and break `mix release`); `--force` overrides. Generation is atomic:
a malformed `types.json` no longer destroys the previous files. Doc text from
`types.json` is escaped, closing a compile-time code-execution hole.

## Compatibility

Declared Elixir support (`~> 1.14`) is now real: the accidental use of an
Elixir 1.17+ guard was removed, so the library compiles on 1.14–1.16 again.
