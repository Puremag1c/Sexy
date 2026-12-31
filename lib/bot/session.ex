defmodule Sexy.Bot.Session do
  @moduledoc """
  Behaviour that bridges Sexy with your application.

  Implement this module to provide two things:

  1. **Persistence** — tell Sexy which message is currently active and save new ones
  2. **Dispatch** — handle incoming Telegram updates (commands, queries, messages)

  ## Example implementation

      defmodule MyApp.Session do
        @behaviour Sexy.Bot.Session

        # ── Persistence ──
        @impl true
        def get_message_id(chat_id) do
          case MyApp.Repo.get_by(MyApp.User, chat_id: chat_id) do
            nil -> nil
            user -> user.message_id
          end
        end

        @impl true
        def on_message_sent(chat_id, message_id, _type, update_data) do
          user = MyApp.Repo.get_by!(MyApp.User, chat_id: chat_id)
          MyApp.Repo.update!(Ecto.Changeset.change(user, %{
            message_id: message_id,
            screen: Map.get(update_data, :screen)
          }))
        end

        # ── Dispatch ──
        @impl true
        def handle_command(update) do
          {cmd, query} = Sexy.Utils.Bot.parse_command_and_query(update.message.text)
          case cmd do
            "start" -> MyApp.Screens.home(update)
            "help"  -> MyApp.Screens.help(update)
            _       -> :ok
          end
        end

        @impl true
        def handle_query(update) do
          {cmd, query} = Sexy.Utils.Bot.parse_command_and_query(update.callback_query.data)
          case cmd do
            "buy"  -> MyApp.Screens.buy(update, query)
            "back" -> MyApp.Screens.home(update)
            _      -> :ok
          end
        end

        @impl true
        def handle_message(update), do: :ok

        @impl true
        def handle_chat_member(update), do: :ok
      end

  ## Persistence callbacks

  Once a new message is sent, Sexy calls `get_message_id/1` to find the old one and
  `on_message_sent/4` to save the new one, and deletes the old one. If two are sent to a chat at
  the same time, by a handler and a job for example, these two calls are made for one message
  after the other. If they take longer than a second for the first, the second doesn't wait any
  more: the log says so, and an old screen may stay in the chat. Your implementation decides **where** state lives (database, ETS, Agent, etc.).

  If one module serves several bots, keep the state by `Sexy.Bot.current_bot/0` **and** chat: a
  person has the same chat id with each of them.

  ## Dispatch callbacks

  The `Sexy.Bot.Poller` routes every Telegram update to one of these callbacks.
  Each callback receives the full Telegram update map with atom keys. What
  `Sexy.Bot.Webhook` says of new fields holds for a bot with a webhook.

  Each call has a process of its own, which ends with it, see `Sexy.Bot.Dispatcher`. Keep what
  the next one is to know with your app, not in the process.

  ## Optional callbacks

    * `handle_update/1` — for every kind of update that has no callback of its own (a warning in the
      log if not implemented)
    * `handle_poll/1` — for poll and poll answer updates (logged if not implemented)
    * `handle_transit/3` — for built-in `/_transit` navigation buttons
      (see `Sexy.Bot.Notification`)
    * `handle_pre_checkout/1` — for payment pre-checkout queries (auto-approved if not implemented)
    * `handle_successful_payment/1` — for successful payment notifications (logged if not implemented)
  """

  # ── Persistence ──────────────────────────────────────────────

  @doc """
  Return the current active `message_id` for this chat, or `nil` if none.

  Called by `Sexy.Bot.Sender` after it has sent a new message. If a message id is
  returned, that message is deleted. If the new one can't be sent, this is not called
  and the old screen stays. Telegram deletes messages up to 48 hours old; an older
  screen stays in the chat, with a line in the log.
  """
  @callback get_message_id(chat_id :: integer()) :: integer() | nil

  @doc """
  Called after a message is successfully sent and becomes the active screen.

  ## Parameters

    * `chat_id` — Telegram chat id
    * `message_id` — new message id from the Telegram response
    * `type` — `"txt"` for text messages, `"media"` for everything else
    * `update_data` — the `update_data` map from the Object (app-specific data like
      screen name, selected city, current page, etc.)
  """
  @callback on_message_sent(
              chat_id :: integer(),
              message_id :: integer(),
              type :: String.t(),
              update_data :: map()
            ) :: any()

  # ── Dispatch ─────────────────────────────────────────────────

  @doc """
  Handle messages starting with `/` (bot commands). In a group those for another bot,
  `/start@other_bot`, go to `handle_message/1`.
  """
  @callback handle_command(update :: map()) :: any()

  @doc "Handle inline keyboard button presses (callback queries)."
  @callback handle_query(update :: map()) :: any()

  @doc "Handle every other message: a text, a photo, a file, somebody who has joined a group."
  @callback handle_message(update :: map()) :: any()

  @doc "The bot itself was blocked, unblocked, added to a group or removed from it."
  @callback handle_chat_member(update :: map()) :: any()

  @doc """
  Handle poll updates. Optional — if not implemented, poll updates are logged and ignored.

  Receives both update kinds Telegram delivers for polls:

    * `%{poll: ...}` — aggregated poll state (anonymous vote counts)
    * `%{poll_answer: ...}` — an individual user's vote in a non-anonymous poll
  """
  @callback handle_poll(update :: map()) :: any()

  @doc """
  Handle transit button clicks (built-in `/_transit` route).

  Called when a user clicks a navigation button created by `Sexy.Bot.Notification`.
  Sexy has answered the callback by then, and deletes the notification message once this
  has returned — your implementation only needs to render the target screen. If it
  crashes, the notification stays, and its button for another try.

  In a group every member can press the button, and nothing here says who did. If Telegram
  doesn't show the message, a deleted one for example, Sexy can't compare the press with its
  buttons either. So check `command` and `query` like the data of any other button.

  ## Parameters

    * `chat_id` — Telegram chat id
    * `command` — target command name (e.g. `"order"`, `"wallet"`)
    * `query` — parsed query params as an atom-keyed map

  Optional — only implement if you use `Sexy.Bot.notify/3` with the `:navigate` option.
  """
  @callback handle_transit(chat_id :: integer(), command :: String.t(), query :: map()) :: any()

  @doc """
  Handle pre-checkout queries for Telegram Payments (Stars).

  Called when a user confirms a payment but before the charge is finalized.
  You must respond within 10 seconds or Telegram cancels the payment.

  Optional — if not implemented, Sexy auto-approves with `ok: true`.
  """
  @callback handle_pre_checkout(update :: map()) :: any()

  @doc """
  Handle successful payment notifications.

  Called when a payment is completed. The update contains
  `update.message.successful_payment` with payment details.

  Optional — if not implemented, the event is logged and ignored.
  """
  @callback handle_successful_payment(update :: map()) :: any()

  @doc """
  Handle every other kind of update: an edited message, a post in a channel, an inline query, a
  request to join a chat, the shipping address of a payment.

  Which one it is, its key says:

      def handle_update(%{edited_message: message}), do: ...
      def handle_update(%{inline_query: query}), do: ...
      def handle_update(_update), do: :ok

  Telegram brings all kinds but `chat_member`, `message_reaction` and `message_reaction_count`.

  Optional — if not implemented, the log has a warning with the kind of the update.
  """
  @callback handle_update(update :: map()) :: any()

  @optional_callbacks [
    handle_update: 1,
    handle_poll: 1,
    handle_transit: 3,
    handle_pre_checkout: 1,
    handle_successful_payment: 1
  ]
end
