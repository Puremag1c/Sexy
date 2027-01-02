# A Telegram client that looks for words

It reads along in the chats of your own Telegram account and forwards each message with one of your
words to Saved Messages. Written with [Sexy](https://hexdocs.pm/sexy), the Telegram framework for
Elixir, and TDLib, Telegram's own library for clients.

## Run it

You need an `api_id` and an `api_hash` from [my.telegram.org](https://my.telegram.org). TDLib comes with
`config :sexy, tdlib: true` in `config/config.exs`: Sexy takes the one of your system or builds one, which
takes 10 to 20 minutes, once. On a Mac `brew install tdlib` saves you that,
[elsewhere](https://hexdocs.pm/sexy/tdl-quickstart.html#get-tdlib) another package.

```sh
mix deps.get
API_ID=12345 API_HASH=abcdef WORDS=elixir,phoenix mix run --no-halt
```

The first start asks for your phone number, the code that Telegram sends, and your password if you
have one. The login then stays in the folder `account`, or where `ACCOUNT_PATH` says: whoever has
that folder has your account. `mix test` needs no account.

This one writes to nobody but you. An account that sends people what they haven't asked for gets
banned.

## Open the account

Each account needs a `database_directory` of its own that stays. All that TDLib says comes to
`app_pid` as messages.

```elixir
# lib/telegram_client/account.ex
case TDL.open(@session, config, app_pid: self()) do
  {:ok, _pid} ->
    :ok

  # This process has crashed and is back, its session went on without it.
  {:error, {:already_started, _pid}} ->
    :ok = TDL.attach(@session)
    ask_for_state()
end
```

## Log in

TDLib says what it waits for, and each state has a request that answers it:

```elixir
# lib/telegram_client/account.ex
defp log_in(%Object.AuthorizationStateWaitPhoneNumber{}) do
  ask("Phone number: ", &%Method.SetAuthenticationPhoneNumber{phone_number: &1})
end

defp log_in(%Object.AuthorizationStateWaitCode{}) do
  ask("Code from Telegram: ", &%Method.CheckAuthenticationCode{code: &1})
end

defp log_in(%Object.AuthorizationStateWaitPassword{}) do
  ask("Password: ", &%Method.CheckAuthenticationPassword{password: &1})
end

defp log_in(%Object.AuthorizationStateReady{}) do
  TDL.transmit(@session, %Method.GetMe{"@extra": "me"})
end
```

## Which answer belongs to which request

`Sexy.TDL.transmit/2` only sends. What you put into `"@extra"` comes back with the answer:

```elixir
# lib/telegram_client/account.ex
def handle_info({:recv, %Object.User{"@extra": "me", id: id}}, state) do
  TDL.transmit(@session, %Method.CreatePrivateChat{"@extra": "saved", user_id: id})
  {:noreply, state}
end
```

## New messages

A message has a text, a photo a caption, and both are a `FormattedText`:

```elixir
# lib/telegram_client/account.ex
defp text(%Object.MessageText{text: %{text: text}}), do: text
defp text(%{caption: %{text: text}}), do: text
defp text(_content), do: ""
```

`Sexy.TDL` has 3753 structs for the requests and the objects of TDLib. They are too many for
HexDocs, so look them up in the source: `deps/sexy/lib/tdl/method.ex` has the requests with their
fields and the answer, `deps/sexy/lib/tdl/object.ex` all the rest.

```sh
sed -n '/^defmodule Sexy.TDL.Method.ForwardMessages do/,/^end/p' deps/sexy/lib/tdl/method.ex
```
