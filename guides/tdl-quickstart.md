# TDLib Quick Start

Build a Telegram client with `Sexy.TDL`.

## Prerequisites

- Telegram API credentials from [my.telegram.org](https://my.telegram.org)

- TDLib itself, see below.

## Get TDLib

[TDLib](https://core.telegram.org/tdlib) is Telegram's own library for clients. Sexy doesn't bring
it along: your app takes it from where you trust it. What Sexy brings is `tdlib_json_cli`, the small
program between the two. Its source is
[one file](https://github.com/Puremag1c/Sexy/blob/master/c_src/tdlib_json_cli.c), and you compile it
with your TDLib.

On a Mac with Apple silicon TDLib comes from Homebrew:

```sh
# Mac
brew install tdlib
cc deps/sexy/c_src/tdlib_json_cli.c -I"$(brew --prefix)/include" -L"$(brew --prefix)/lib" -ltdjson -o tdlib_json_cli
```

On Debian 13 it comes from Debian's backports:

```sh
# Debian 13, as root
echo "deb http://deb.debian.org/debian trixie-backports main" > /etc/apt/sources.list.d/backports.list
apt-get update
apt-get install -y tdlib-dev
cc deps/sexy/c_src/tdlib_json_cli.c -ltdjson -o tdlib_json_cli
```

Anywhere else compile Telegram's source, which takes half an hour once:

```sh
# Ubuntu, as root
apt-get install -y git cmake g++ gperf libssl-dev zlib1g-dev
git clone --depth 1 --branch v1.8.72 https://github.com/tdlib/td
cmake -S deps/sexy/c_src -B build -D TD="$PWD/td" -D CMAKE_BUILD_TYPE=Release
cmake --build build --parallel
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

Sexy targets TDLib 1.8.66 and ships 3380 structs matching its API:

- `Sexy.TDL.Method.*` — 1010 methods (GetMe, SendMessage, GetChat, ...)
- `Sexy.TDL.Object.*` — 2370 types (UpdateNewMessage, User, Chat, Message, ...)

Each struct has `@moduledoc` with field descriptions and a link to the official
Telegram documentation.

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

A container has no cache of its own that stays, and often no home that can be written. Without
these lines it downloads 50 MB at each start, or doesn't start. They are for the Dockerfile that
`mix phx.gen.release --docker` writes, or any other with two stages:

```dockerfile
# In the first stage, after `RUN mix deps.compile`
RUN mix sexy.tdl.install --to /opt/tdlib_json_cli

# In the last stage
COPY --from=builder /opt/tdlib_json_cli /opt/tdlib_json_cli
ENV SEXY_TDLIB_PATH=/opt/tdlib_json_cli
```

Take Debian or Ubuntu for both stages, not Alpine. If the build reaches the internet through a
proxy, `HTTPS_PROXY` counts. The accounts' `database_directory` belongs on a volume.

## Running alongside Bot API

Both engines can coexist in the same supervision tree:

```elixir
children = [
  Sexy.TDL,
  {Sexy.Bot, token: "BOT_TOKEN", session: MyApp.Session}
]
```
