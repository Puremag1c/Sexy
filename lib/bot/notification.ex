defmodule Sexy.Bot.Notification do
  @moduledoc """
  Send notification messages with dismiss and navigate buttons.

  Notifications are messages sent to a chat that are separate from the main screen flow.
  They support two modes:

  ## Overlay mode (default)

  Sends a message **without** replacing the current screen. Adds a dismiss button
  so the user can remove the notification:

      Sexy.Bot.notify(chat_id, %{text: "Action completed!"})

  ## Replace mode

  Replaces the current active screen. The notification **becomes** the new screen
  (mid is updated via Session):

      Sexy.Bot.notify(chat_id, %{text: "Payment received!"}, replace: true)

  ## Navigation buttons

  Add a button that navigates to a command and then deletes the notification.
  Sexy wraps this into the built-in `/_transit` route:

      Sexy.Bot.notify(chat_id, %{text: "New order #42"},
        navigate: {"View Order", "/order id=42"}
      )

  With a function the button has `callback_data` of your own. It gets the id of the
  notification. The press comes to `handle_query/1` as that of any button: the notification
  stays until your handler deletes it, and `handle_transit/3` isn't called.

      Sexy.Bot.notify(chat_id, %{text: "Alert"},
        navigate: {"Details", fn _mid -> "/alert id=7" end}
      )

  To delete it there, take the id of the pressed message, not one from the data, which a
  client can change:

      %{chat: chat, message_id: mid} = update.callback_query.message
      Sexy.Bot.delete_message(chat.id, mid)

  ## Buttons

  If the message has buttons, `kb: %{inline_keyboard: [...]}`, they stay, and those of the
  notification stand below them.

  The path of `:navigate` stands in the 64 bytes that Telegram gives a button, with some words of
  Sexy's: about 35 are left for it. A UUID fits if it goes through `Sexy.Utils.stringify_uuid/1`.
  With a path that is too long the message goes out without the buttons of the notification, and
  the log says how long it was.

  ## Options

    * `:replace` — `false` (default) for overlay, `true` to replace screen
    * `:navigate` — `{button_text, path}` or `{button_text, fn mid -> callback end}`
    * `:dismiss_text` — custom dismiss button text (default: `"OK"`)
    * `:extra_buttons` — additional button rows as `[[%{text: ..., callback_data: ...}]]`
    * `:after` — auto-delete the notification after N seconds (integer or float)
  """

  alias Sexy.Bot.{Api, Config, Sender}
  alias Sexy.Utils.Object
  require Logger

  @doc """
  Send a notification to a chat.

  `message` is a map like `%{text: "..."}` or `%{upload_type: :document, file: {:path, "..."}, filename: "..."}`
  (also supports `:photo`, `:video`, `:animation`).

  Options:
    - `navigate: {"Button Text", "/command query"}` — transit button (auto-wraps to /_transit)
    - `navigate: {"Button Text", fn mid -> "..." end}` — `callback_data` of your own
    - `replace: false` (default) — overlay mode, dismissable
    - `replace: true` — replaces current screen, no dismiss
    - `extra_buttons: [[%{text: ..., ...}]]` — extra button rows appended after navigate/dismiss
    - `dismiss_text: "text"` — custom dismiss button text
    - `after: seconds` — auto-delete the notification after delay

  Returns the Telegram response of the send. If the message was sent but the
  buttons could not be attached, returns that error map (`ok: false`) with
  `:result` holding the sent message, so `message_id` stays available.
  """
  @type navigate_opt :: {String.t(), String.t()} | {String.t(), (integer() -> String.t())}

  @type notify_opt ::
          {:replace, boolean()}
          | {:navigate, navigate_opt() | nil}
          | {:dismiss_text, String.t()}
          | {:extra_buttons, [[map()]]}
          | {:after, number() | nil}

  @spec notify(Sexy.Bot.chat_id(), map(), [notify_opt()]) :: Sexy.Bot.tg_response()
  def notify(chat_id, message, opts \\ []) do
    opts =
      Keyword.validate!(opts, [
        :navigate,
        :after,
        replace: false,
        extra_buttons: [],
        dismiss_text: "OK"
      ])

    object =
      message
      |> Map.put(:chat_id, chat_id)
      |> Object.build()

    response = Sender.deliver(object, update_mid: opts[:replace])

    case response do
      %{ok: true} ->
        mid = response[:result][:message_id]
        buttons = build_buttons(mid, opts)
        attached = edit_buttons(object, mid, buttons)
        maybe_schedule_delete(chat_id, mid, opts)

        case attached do
          %{ok: false} = error ->
            # The message went out but has no dismiss/navigate buttons — surface
            # the partial failure (ok: false) while keeping the sent
            # message's result (mid) available to the caller.
            Logger.error(
              "#{Config.tag("Sexy.Bot.Notification")} | failed to attach buttons: " <>
                "#{error[:description]}#{too_long(buttons)}"
            )

            Map.put(error, :result, response[:result])

          _ ->
            response
        end

      _ ->
        Logger.warning(
          "#{Config.tag("Sexy.Bot.Notification")} | send failed: #{inspect(response)}"
        )

        response
    end
  end

  defp build_buttons(mid, opts) do
    nav_row =
      case opts[:navigate] do
        {text, callback_fn} when is_function(callback_fn) ->
          [[%{text: text, callback_data: callback_fn.(mid)}]]

        {text, path} when is_binary(path) ->
          [[%{text: text, callback_data: transit_callback(mid, path)}]]

        nil ->
          []
      end

    dismiss_row =
      if opts[:replace],
        do: [],
        else: [[%{text: opts[:dismiss_text], callback_data: "/_delete mid=#{mid}"}]]

    nav_row ++ dismiss_row ++ opts[:extra_buttons]
  end

  # Nothing to add to those of the message: Telegram refuses an edit that changes nothing.
  defp edit_buttons(_object, _mid, []), do: :ok

  defp edit_buttons(object, mid, buttons) do
    # Retry once on 429: editMessageReplyMarkup is idempotent, so a rate-limited
    # button attach is safe to repeat — otherwise the notification is left
    # without its dismiss/navigate buttons.
    Api.with_429_retry(fn ->
      %{
        chat_id: object.chat_id,
        message_id: mid,
        reply_markup: %{inline_keyboard: own_rows(object.kb) ++ buttons}
      }
      |> Api.edit_reply_markup()
    end)
  end

  defp own_rows(%{inline_keyboard: rows}), do: rows
  defp own_rows(%{"inline_keyboard" => rows}), do: rows
  defp own_rows(_none), do: []

  # Telegram says BUTTON_DATA_INVALID and no more.
  defp too_long(buttons) do
    sizes =
      for row <- buttons, %{callback_data: data} <- row, is_binary(data), do: byte_size(data)

    most = Enum.max(sizes, fn -> 0 end)
    if most > 64, do: ". The callback_data has #{most} bytes, Telegram takes 64", else: ""
  end

  defp transit_callback(mid, path) do
    trimmed = String.trim_leading(path, "/")

    {cmd, query_part} =
      case String.split(trimmed, " ", parts: 2) do
        [cmd, query] when query != "" -> {cmd, "-" <> query}
        [cmd | _] -> {cmd, ""}
      end

    "/_transit mid=#{mid}-cmd=#{cmd}#{query_part}"
  end

  defp maybe_schedule_delete(chat_id, mid, opts) do
    case opts[:after] do
      nil -> :ok
      seconds when is_number(seconds) -> Api.delete_message(chat_id, mid, after: seconds)
    end
  end
end
