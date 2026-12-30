defmodule Sexy.Bot.Webhook do
  @moduledoc """
  The address on your site where Telegram brings the updates, instead of the bot asking for
  them again and again. One for all the bots of the app.

  Say once where it is, and every bot uses it:

      # config/runtime.exs
      config :sexy,
        webhook: System.get_env("WEBHOOK_URL"),
        webhook_secret: System.get_env("WEBHOOK_SECRET")

      # router.ex, outside of the scopes that go through :browser
      forward "/telegram", Sexy.Bot.Webhook

  With `WEBHOOK_URL=https://example.com/telegram` the bots tell Telegram this address when
  they start. Without `WEBHOOK_URL` they poll. The callbacks are the same either way. A bot
  that is to differ has a `:webhook` of its own, see `Sexy.Bot.start_link/1`.

  `WEBHOOK_SECRET` is a key of your app, at least 32 characters that nobody can guess, the same
  at every start and on every server. `mix phx.gen.secret` makes one, or
  `openssl rand -hex 32`. A bot with a webhook doesn't start without it.

  Needs `:plug`, which Phoenix brings along.

  ## Whose update is it

  Every bot gives Telegram a secret of its own, made from the key of your app and its token,
  and Telegram sends it with each update, in the header `X-Telegram-Bot-Api-Secret-Token`. By
  it an update is known to come from Telegram, and for which bot. A request with none, or with
  that of a bot that isn't running, is answered 401 and not handled. Telegram repeats it every 5
  seconds for as long as it keeps the update, so a bot that is started later misses nothing.
  `Sexy.Bot.close/1` takes the webhook of its bot along.

  Keep that header out of your logs. If the key has become known, set another one: the bots
  tell Telegram their new secrets when they start.

  The keys of an update are atoms, as with polling. A request makes no new ones, so a field that
  is newer than this version of Sexy has a string for its key unless your code names it. Name it
  in the module of the session: that one is loaded before the bot starts, the others not until
  they are called, except in a release.

  ## Delivery

  At least once, as with polling (`Sexy.Bot.Poller`):

    * **200** goes out after the handler has finished, not before. If the server dies,
      Telegram brings the update again. It keeps a message for a day, the press of a
      button for two and a half minutes
    * **425** means "not now, come again in a second": the handler takes more than 2 seconds,
      its process was killed, or the bot is stopping. An update that is handled meanwhile
      isn't handled again when it comes back. Only the request that brings an update waits
      those 2 seconds, one that finds it at work is answered at once

  **The order** holds within a kind: the messages of a chat among themselves, and the
  presses of one person. Telegram brings each kind by itself, so a press and a message, or
  the unblocking of the bot and the `/start` after it, may come the other way round, mostly
  after the server was away. A bot that polls gets them in one row.

  **A handler that hangs** holds up the chats of its queue. Telegram brings nothing more to
  any chat once 80 of them wait for an answer. So when 40 updates wait behind handlers that
  have been at work for more than 5 seconds, they are answered 200 unhandled, with an error
  in the log. They are handled when the handler lets them, and lost if its process dies or
  the bot stops first.

  Put the bots **after** your site in the list of the supervisor. Then they stop first and
  can still tell Telegram what is done. The other way round it comes again after a deploy.

  What is handled is remembered for an hour and not over a restart, so **handlers with side
  effects (payments!) must recognize a repeated update**, as with polling.

  A bot has to run on one server: two copies behind one address know nothing of each other.

  ## Is it reached

  Every 30 seconds the bot asks Telegram how it goes. An address that somebody has changed is
  set again. That, and whatever Telegram has met with at the address, is an error in the log
  and in `Sexy.Bot.health/0`. If Telegram comes without the secret, because somebody has
  set the same address by hand, the bot sets both again.

  `:behind_since` in `health/0` counts from when Telegram has brought an update. It brings the
  messages of a chat one after another, so those of a chat that writes faster than its handler
  works wait there, and don't show here.

  The webhook stays when the bot stops, so Telegram keeps the updates for the next start.
  `Sexy.Bot.close/1` removes it, after its handlers have finished and Telegram knows of it.
  Don't call `deleteWebhook` in a handler: the update it handles would stay with Telegram.
  """
  # A plug by its two functions only, and always compiled. If that hung on Plug being there,
  # an app that adds Plug later would go without: Mix doesn't compile Sexy again for it.
  @compile {:no_warn_undefined, Plug.Conn}

  alias Plug.Conn
  alias Sexy.Bot.{Config, Poller, Updates}
  alias Sexy.Bot.Webhook.Fields

  # A quiet bot has a single connection from Telegram: one slow handler must not keep it
  # from the other chats.
  @answer_within 2_000

  # An update has some KB.
  @max_body 1_000_000

  @doc false
  def init(opts), do: opts

  @doc false
  def call(%{method: "POST"} = conn, _opts) do
    with {:ok, bot, secret} <- whose(conn),
         {:ok, update, conn} <- read(conn) do
      if handled?(update, bot, secret), do: answer(conn, 200), else: later(conn, 425, 1)
    else
      # Perhaps a bot of ours that isn't running just now, see "Whose update is it".
      :unknown -> later(conn, 401, 5)
      {:refused, status} -> answer(conn, status)
    end
  end

  def call(conn, _opts), do: conn |> Conn.put_resp_header("allow", "POST") |> answer(405)

  defp answer(conn, status), do: conn |> Conn.send_resp(status, "") |> Conn.halt()

  # Without Retry-After Telegram doubles its pause each time, up to two minutes.
  defp later(conn, status, seconds),
    do: conn |> Conn.put_resp_header("retry-after", "#{seconds}") |> answer(status)

  defp whose(conn) do
    with [secret] <- Conn.get_req_header(conn, "x-telegram-bot-api-secret-token"),
         {:ok, _name, _pid} = bot <- Config.by_secret(secret) do
      {:ok, bot, secret}
    else
      _ -> :unknown
    end
  end

  # In Phoenix Plug.Parsers has read it already, unless it doesn't know JSON.
  defp read(%{body_params: %{"update_id" => id} = update} = conn) when is_integer(id),
    do: {:ok, Fields.to_atoms(update), conn}

  defp read(conn) do
    with {:ok, body, conn} <- Conn.read_body(conn, length: @max_body),
         {:ok, %{"update_id" => id} = update} when is_integer(id) <- Jason.decode(body) do
      {:ok, Fields.to_atoms(update), conn}
    else
      {:more, _body, _conn} -> {:refused, 413}
      _ -> {:refused, 400}
    end
  end

  # The process goes on to other requests, for other bots.
  defp handled?(update, {:ok, name, _pid} = bot, secret) do
    Config.work_for(name, fn -> handled?(update) end)
  rescue
    # Stopped in the meantime, perhaps started again: its table is gone, and what it knew.
    error in ArgumentError ->
      if Config.by_secret(secret) == bot, do: reraise(error, __STACKTRACE__), else: false
  end

  defp handled?(%{update_id: id} = update) do
    Updates.answered()

    # At a stop only what is here already gets its answer.
    new? = not Updates.refusing?() and Poller.hand_out(update)

    case Updates.holder(id) do
      :done ->
        told(id)

      # Not handled yet, and Telegram is to forget it all the same: Updates.let_go_many/2.
      :let_go ->
        Updates.forgotten(id)
        true

      # Only the request that has put it into the queue waits for it. One that finds it at
      # work would wait for a handler that is known to be slow, and keep the other chats from
      # the connection.
      queue when new? and is_pid(queue) ->
        GenServer.call(queue, {:done?, id}, @answer_within) and told(id)

      _at_work_or_unknown ->
        false
    end
  catch
    # Not in time, or its process is dead. It comes again.
    :exit, _ -> false
  end

  defp told(id) do
    Updates.told(id)
    true
  end
end
