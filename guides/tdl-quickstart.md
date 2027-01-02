# TDLib Quick Start

Build a Telegram client with `Sexy.TDL`.

## Prerequisites

- Telegram API credentials from [my.telegram.org](https://my.telegram.org)
- TDLib, Telegram's own library for clients

## Get TDLib

Sexy leaves [TDLib](https://core.telegram.org/tdlib) alone until your app asks for it, with one line in its
config:

| Your app | Its line |
|---|---|
| is a bot only | none |
| needs TDLib | `config :sexy, tdlib: true` |
| has [a program of its own](#a-program-of-your-own) with TDLib | `config :sexy, tdlib_binary: "/path/to/tdlib_json_cli"` |

`tdlib: true` belongs in `config/config.exs`, not in `runtime.exs`, which is read too late for it:

```elixir
import Config

config :sexy, tdlib: true
```

The next `mix compile` takes the TDLib of your system, and makes the small program that runs it for Sexy from
[one file in C](https://github.com/Puremag1c/Sexy/blob/master/c_src/tdlib_json_cli.c). If your system has no
TDLib, Sexy [builds one](#without-a-package) from Telegram's source. That takes 10 to 20 minutes, once. A
package saves you the time, so install it before.

With [Homebrew](https://brew.sh), on a Mac with Apple silicon from macOS 15 on, or on Ubuntu from 24.04 on:

```sh
# Mac, and Ubuntu with Homebrew
brew install tdlib
```

On Debian 13, for example in the image `elixir:1.19`. For your own image see [Docker](#docker):

```sh
# Debian, as root
echo "deb http://deb.debian.org/debian trixie-backports main" > /etc/apt/sources.list.d/backports.list
apt-get update
apt-get install -y gcc tdlib-dev
```

Sexy looks for TDLib only while it is compiled, in `/opt/homebrew`, `/usr/local`, `/usr` and
`/home/linuxbrew/.linuxbrew`. After every update of TDLib, such as `brew upgrade`, have it look again, once
for each `MIX_ENV`:

```sh
mix deps.compile sexy --force
MIX_ENV=test mix deps.compile sexy --force
```

A release has the program in it, but not the TDLib of a package. Install that on the server too, on Debian the
package `libtdjson1` from the same place.

Tests that open no session need no TDLib. With this in `config/config.exs`, next to `tdlib: true`, Sexy makes
nothing for them, and your CI doesn't wait for it:

```elixir
if config_env() == :test do
  config :sexy, tdlib_binary: "/bin/cat"
end
```

### Without a package

Ubuntu itself has none, and Alpine neither. There `mix compile` builds TDLib, in the version that the structs
are made from. It takes 10 to 20 minutes, but only once: the program stays in `~/.cache/sexy`, on a Mac in
`~/Library/Caches/sexy`, also for your other projects. Let your CI keep that folder too. TDLib is inside the
program, so a server needs none. The tools for it:

```sh
# Ubuntu
sudo apt-get update
sudo apt-get install -y git cmake make g++ gperf libssl-dev zlib1g-dev
```

```sh
# Alpine, as root
apk add git cmake make g++ gperf openssl-dev zlib-dev linux-headers
```

If the compiler is killed, the memory was too small for as many at a time as there are cores. Then
`CMAKE_BUILD_PARALLEL_LEVEL=1 mix compile` goes on, one by one. On Windows take WSL.

### A program of your own

If you have a `tdlib_json_cli` already, from your CI for example, name it, and Sexy runs that one. Leave
`tdlib: true` out then, it is for a program that Sexy makes. In the environment of your app:

```sh
export SEXY_TDLIB_PATH=/path/to/tdlib_json_cli
```

Or in its config, which counts if both are there:

```elixir
config :sexy, tdlib_binary: "/path/to/tdlib_json_cli"
```

## 1. Add to supervision tree

```elixir
children = [
  Sexy.TDL,
  {MyApp.TDLWorker, api_id: "12345", api_hash: "abc123def456"}
]
```

## 2. Open a session and log in

The worker opens a session and receives all of TDLib's events as messages. Sexy sends
TDLib the config passed to `open/3`. Then TDLib asks for the phone number, the code and,
if the account has one, the password. An account that is logged in already gets
`AuthorizationStateReady` at once.

Each account needs a `database_directory` of its own, `open/3` raises without one. The
account's login lives there: take a folder that stays, not one under `/tmp`, and in a container
one on a volume. Name it by its whole path, TDLib doesn't know `~`.

```elixir
defmodule MyApp.TDLWorker do
  use GenServer

  alias Sexy.TDL
  alias Sexy.TDL.{Method, Object}

  @session "my_account"

  def start_link(opts), do: GenServer.start_link(__MODULE__, opts)

  def init(opts) do
    config = %{TDL.default_config() |
      api_id: opts[:api_id],
      api_hash: opts[:api_hash],
      database_directory: "/var/lib/my_app/tdlib/my_account"
    }

    case TDL.open(@session, config, app_pid: self()) do
      {:ok, _pid} -> {:ok, nil}
      {:error, {:already_started, _pid}} -> take_over()
    end
  end

  # This worker crashed and is back, its session went on without it: take the events
  # over and ask where TDLib stands.
  defp take_over do
    case TDL.attach(@session) do
      :ok ->
        TDL.transmit(@session, %Method.GetAuthorizationState{"@extra": "auth"})
        {:ok, nil}

      # Somebody is closing the session at this moment.
      {:error, :not_found} ->
        :ignore
    end
  end

  # TDLib authorization flow
  def handle_info({:recv, %Object.UpdateAuthorizationState{authorization_state: auth}}, state) do
    handle_auth(auth)
    {:noreply, state}
  end

  # The answer to GetAuthorizationState
  def handle_info({:recv, %{"@extra": "auth"} = auth}, state) do
    handle_auth(auth)
    {:noreply, state}
  end

  # New incoming message
  def handle_info({:recv, %Object.UpdateNewMessage{message: msg}}, state) do
    IO.puts("New message in chat #{msg.chat_id}")
    {:noreply, state}
  end

  # All other TDLib events
  def handle_info({:recv, _other}, state), do: {:noreply, state}

  # The program has died (:port_exited), or runs again (:restarted)
  def handle_info({:system_event, type, details}, state) do
    IO.puts("System event: #{type} — #{inspect(details)}")
    {:noreply, state}
  end

  # The log of the proxy, if there is one
  def handle_info({:proxy_event, text}, state) do
    IO.puts("Proxy: #{text}")
    {:noreply, state}
  end

  defp handle_auth(%Object.AuthorizationStateWaitPhoneNumber{}) do
    TDL.transmit(@session, %Method.SetAuthenticationPhoneNumber{phone_number: "+1234567890"})
  end

  # AuthorizationStateWaitCode: send Method.CheckAuthenticationCode,
  # AuthorizationStateWaitPassword: Method.CheckAuthenticationPassword,
  # AuthorizationStateReady: logged in.
  # AuthorizationStateWaitTdlibParameters: TDLib refused the config, the log says why.
  defp handle_auth(auth), do: IO.inspect(auth, label: "TDLib")
end
```

If the program dies, Sexy starts it again and sends the config again, so an account that is
logged in goes on. What the program before was asked gets no answer any more once
`{:system_event, :restarted, nil}` has come, though TDLib may have done it. When
`AuthorizationStateReady` has come again, look what is done, and send the rest. After the sixth
crash within 30 seconds Sexy gives up:
[a monitor of the session](tdl-reference.md#supervision-model) tells you.

## 3. Send commands

```elixir
# Get current user info
Sexy.TDL.transmit("my_account", %Sexy.TDL.Method.GetMe{})

# Send a message
Sexy.TDL.transmit("my_account", %Sexy.TDL.Method.SendMessage{
  chat_id: 123456,
  input_message_content: %Sexy.TDL.Object.InputMessageText{
    text: %Sexy.TDL.Object.FormattedText{text: "Hello from Elixir!"}
  }
})

# Or use a plain map
Sexy.TDL.transmit("my_account", %{
  "@type" => "sendMessage",
  "chat_id" => 123456,
  "input_message_content" => %{
    "@type" => "inputMessageText",
    "text" => %{"@type" => "formattedText", "text" => "Hello!"}
  }
})
```

## 4. Close session

```elixir
Sexy.TDL.close("my_account")
```

It returns once TDLib has closed its database and exited, in about a second. What TDLib has
said until then is in the worker's mailbox. `transmit/2` answers `{:error, :no_backend}` in that
second, so don't write `:ok = Sexy.TDL.transmit(...)` in the worker.

[When the app stops](tdl-reference.md#when-the-app-stops) the worker is stopped before the
session. To lose nothing of that last second, close the sessions in `prep_stop/1`.

## Auto-generated types

Sexy has 3753 structs, made from the schema of TDLib 1.8.72:

- `Sexy.TDL.Method.*` — 1139 methods (GetMe, SendMessage, GetChat, ...)
- `Sexy.TDL.Object.*` — 2614 types (UpdateNewMessage, User, Chat, Message, ...)

Each struct has `@moduledoc` with field descriptions and a link to the official
Telegram documentation.

Your TDLib may be another version:

- An older one, like Debian's 1.8.66, answers a request that it doesn't know with
  `%Sexy.TDL.Object.Error{code: 400}`. **A field that it doesn't know it ignores, without an error.**
- A newer one sends events that Sexy has no struct for. They reach your app as TDLib has sent them,
  a map with strings for keys: `{:recv, %{"@type" => "updateSomethingNew"}}`. The same goes for a
  new object inside of a struct. Only a new field of a struct is left out.

To regenerate from a newer TDLib version (inside the sexy repository or a fork —
not in your app, where the modules would duplicate the dependency's):

```bash
mix sexy.tdl.generate_types /path/to/td_api.tl
```

## Proxy support

Pass the path to a proxychains4 config file:

```elixir
Sexy.TDL.open("my_account", config,
  app_pid: self(),
  proxy: "/etc/proxychains/my_account.conf"
)
```

`proxychains4` must be installed. See [Proxy](tdl-reference.md#proxy) for the
config format and errors.

## Docker

With `tdlib: true` in `config/config.exs` these lines bring in Debian's TDLib. They are for the Dockerfile
that `mix phx.gen.release --docker` writes, or any other with two stages. Both have to be Debian 13, `trixie`:

```dockerfile
# In the first stage, before `RUN mix deps.compile`
RUN echo "deb http://deb.debian.org/debian trixie-backports main" > /etc/apt/sources.list.d/backports.list
RUN apt-get update && apt-get install -y gcc tdlib-dev

# In the last stage, before `USER nobody`
RUN echo "deb http://deb.debian.org/debian trixie-backports main" > /etc/apt/sources.list.d/backports.list
RUN apt-get update && apt-get install -y libtdjson1
```

The release has the program in it. The accounts' `database_directory` belongs on a volume.

Without these lines Sexy builds TDLib in the first stage. That one needs the tools from
[above](#without-a-package) then, and the last stage nothing. Docker compiles the dependencies again after
every change of `mix.lock` or of the config. With this line it keeps the program from one build to the next:

```dockerfile
RUN --mount=type=cache,target=/root/.cache/sexy mix deps.compile
```

## Running alongside Bot API

Both engines can coexist in the same supervision tree:

```elixir
children = [
  Sexy.TDL,
  {Sexy.Bot, token: "BOT_TOKEN", session: MyApp.Session}
]
```
