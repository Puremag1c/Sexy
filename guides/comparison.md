# Sexy vs ExGram vs Telegex

Three libraries for Telegram bots in Elixir, and when to take which. The author of Sexy has written
this page, so don't take its word for it: what it says about the others links to their source. It
is about Sexy 1.0, ExGram 0.72.0 and Telegex 1.8.0, in December 2026. If something is wrong or out
of date, please [open an issue](https://github.com/Puremag1c/Sexy/issues).

## Which one

- **[ExGram](https://hex.pm/packages/ex_gram)** if you want all of the Bot API as typed functions and
  structs, or commands, middlewares, a router, conversations in steps, telemetry and a test adapter
  ready to use. It has been on Hex since 2018, has the most downloads of the three, and had Bot API
  10.5 one day after Telegram.
- **[Telegex](https://hex.pm/packages/telegex)** if your app runs on it already. It is typed as well.
  Its last stable release is of May 2024, with a candidate for the next one in September 2024. What
  Telegram has added since is missing.
- **[Sexy](https://hex.pm/packages/sexy)** if no message may get lost at a deploy or a crash, in a
  shop for example. If your bot is an app within one message. If you open the bots of your customers
  while the app runs. Or if you need user accounts too, through TDLib.

## What they have

| | Sexy | ExGram | Telegex |
|:---|:---|:---|:---|
| Methods of the Bot API | functions for the common ones, `request/3` for any other | all, typed | all of Bot API 7.4, typed |
| Updates and answers | maps with atoms for keys | structs | structs |
| One message that changes, as an app | yes | by hand | by hand |
| Commands, middlewares | pattern matching | yes | chains |
| Router, conversations in steps | no | packages of their own | no |
| User accounts through TDLib | yes | no | no |
| Several bots in one app | yes, also opened while it runs | yes, also opened while it runs | one |
| Polling and webhooks | both | both | both |
| HTTP client | the one of OTP | Req, Tesla or your own | Finch, HTTPoison or your own |
| Telemetry | no, `health/0` and the log | yes, OpenTelemetry too | no |
| Tests | a stand-in server of yours, through `api_url:` | an adapter that comes with it | nothing ready |
| [Rules for coding agents](../usage-rules.md) | yes | no | no |
| Elixir, at least | 1.17 | 1.15 | 1.15 |
| License | MIT | Beerware | MIT |

## What happens to an update

Telegram keeps an update until the bot asks for the next one: that is how the bot confirms it. The
three do this at different moments, and it shows when a server stops, crashes or was off for a while.

Measured with polling and the default settings, against a stand-in that hands out updates by the
rules of Telegram's own server. In the two rows with 40 messages each takes its handler 3 seconds.

| | Sexy | ExGram | Telegex |
|:---|:---|:---|:---|
| 20 messages came while the bot was off | handles 20 | handles 1 | handles 20 |
| SIGTERM while 40 messages are being handled | finishes 40 | finishes 0 | finishes 0 |
| `kill -9` while 40 messages are being handled, then a start | finishes 40 | finishes 0 | finishes 0 |
| Two messages of one chat, the first one is slow | in their order | the second first | the second first |

The reasons are in the source:

- **ExGram** [begins with the offset -1](https://github.com/rockneurotiko/ex_gram/blob/0.72.0/lib/ex_gram/updates/polling.ex#L39).
  To Telegram that means: [forget all but the last update](https://core.telegram.org/bots/api#getupdates).
  Then it gives each update [a process of its own](https://github.com/rockneurotiko/ex_gram/blob/0.72.0/lib/ex_gram/dispatcher.ex#L493-L504)
  and asks for the next ones without waiting for it. With `handler_mode: :sync` it does wait, and
  handles all chats one after another. What was open at a stop is forgotten at the next start, but
  for the last update.
- **Telegex** starts [a task for each update](https://github.com/telegex/telegex/blob/v1.8.0/lib/telegex/polling/gen_handler.ex#L112-L116)
  and asks for the next ones without waiting for it.
- **Sexy** confirms an update once its handler has finished, keeps the order within a chat, and
  waits up to 20 seconds for its handlers when the app stops.

With a webhook it is another picture. Telegex [runs your code first and answers then](https://github.com/telegex/telegex/blob/v1.8.0/lib/telegex/hook/server.ex#L42),
and so does Sexy: Telegram repeats what got no answer. ExGram [answers first](https://github.com/rockneurotiko/ex_gram/blob/0.72.0/lib/ex_gram/plug.ex#L70-L71).

A handler that takes milliseconds is seldom hit by a stop. And for many bots none of this matters:
whoever gets no answer writes `/start` once more. It matters where a message is a payment, an order
or a text that somebody has typed for ten minutes.

## What Sexy costs

- **Some updates come twice** after a crash, because Sexy can't know how far the handler got. Your
  code has to stand that: a payment needs a unique index, see [the shop](https://hexdocs.pm/sexy/example-stars-shop.html).
- **Long work needs a process of its own**, otherwise the chat waits for it.
- **No types for what Telegram sends.** Neither the compiler nor the editor tells you the fields of a
  message. With ExGram they do.
- **You build routes and conversations yourself.**
- **It is young.** It has been on Hex since February 2026, and fewer people have found its mistakes.

| On 31 December 2026 | Sexy | ExGram | Telegex |
|:---|:---|:---|:---|
| Last stable release | December 2026 | November 2026 | May 2024 |
| Downloads from Hex in 90 days | 2,104 | 15,727 | 6,318 |
