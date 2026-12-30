defmodule Sexy.Bot.Api do
  @moduledoc """
  Low-level HTTP client for the Telegram Bot API.

  Every method builds a JSON (or multipart) body and POSTs it to
  `https://api.telegram.org/bot<TOKEN>/<method>`.

  Most users don't need to call this module directly — use `Sexy.Bot` which
  delegates here. For any Telegram method not explicitly wrapped, call `request/2`:

      Sexy.Bot.request("sendMessage", %{chat_id: 123, text: "hi"})

  ## Timeouts

  Each is a deadline for the whole request (connect, send, response), not an
  idle timer; within it the TCP connect and the TLS handshake get at most
  8 seconds each. That needs OTP 27.2+ (26.2.5.4+, 25.3.2.15+): older `:httpc`
  starts the clock only once the request is sent (see UPGRADING.md).

    * JSON requests: 15 seconds, or the `:timeout` of `request/3`. Telegram answers a call that hit a short flood
      limit (a burst of messages to one chat) up to 8 seconds late instead of
      rejecting it; only a longer wait gets a 429
    * Multipart uploads: 20 seconds, or the `:timeout` of `request_multipart/4`, + 1 ms per
      128 bytes of body (~1 Mbit/s floor)
    * Polling (`get_updates`): 10 seconds
    * `get_me/0`: 5 seconds
    * `download/2`: 60 seconds, or its `:timeout`

  ## Delivery

  A call reaches Telegram at most once, except `get_me/0`, `get_updates/1` and
  `download/2`, which change nothing and may be repeated. After a timeout or a dropped
  connection the result is `%{ok: false, executed: :unknown, ...}`: nobody knows whether
  Telegram executed the call, so repeating it yourself can duplicate a message.
  Two things are tried once more by themselves, because nothing was executed: a call that
  Telegram rejected with 429 (`with_429_retry/1`), and one that got no connection,
  so that the request never went out.
  """

  alias Sexy.Bot.Config
  alias Sexy.HTTP
  alias Sexy.Utils
  require Logger

  @type tg_response :: Sexy.Bot.tg_response()
  @type chat_id :: Sexy.Bot.chat_id()
  @type params :: Sexy.Bot.params()
  @type reply_markup :: Sexy.Bot.reply_markup()
  @type file :: Sexy.Bot.file()

  # Has to stay above the 8 s Telegram itself may hold a call: its server waits
  # out a bot's short flood limits (TDLib, NetQueryCreator.cpp:
  # total_timeout_limit = 8). A shorter deadline turns a delivered message into
  # an error. Not much above: a caller waits all of it out when the connection
  # drops.
  @json_timeout 15_000
  # And more for a large file, see Sexy.HTTP.post_multipart/4.
  @upload_timeout 20_000

  # What Telegram asks for in a busy group (20 messages a minute). It may also ask for
  # hours, and other chats wait behind the handler of an update.
  @max_retry_after 60

  @doc """
  Run `fun` (an API call returning a `tg_response`) and, on a Telegram 429 rate
  limit, sleep the advertised `retry_after` and try once more.

  In the handler of an update no longer than a minute, because other chats wait behind
  it: if Telegram asks for more, its answer is returned at once, with the time in
  `response.parameters.retry_after`.

  Safe to retry: a 429 means the request was rejected, not executed, and both
  send and edit are idempotent. Non-429 responses (incl. permanent errors like
  `BUTTON_DATA_INVALID`) are returned unchanged — no retry.
  """
  @spec with_429_retry((-> tg_response())) :: tg_response()
  def with_429_retry(fun) do
    case fun.() do
      %{ok: false, error_code: 429, parameters: %{retry_after: s}} = response
      when is_number(s) ->
        if s > @max_retry_after and Process.get({Sexy.Bot, :handles_updates}) do
          Logger.warning("#{Config.tag("Sexy.Bot.Api")} | rate limited for #{s}s, not sent")
          response
        else
          Logger.warning("#{Config.tag("Sexy.Bot.Api")} | rate limited, retrying in #{s}s")
          Process.sleep(round(s * 1000))
          fun.()
        end

      response ->
        response
    end
  end

  # ── Internal HTTP ──────────────────────────────────────────────

  defp api_url, do: Config.get(:api_url)

  defp do_request(method, params, timeout \\ @json_timeout) do
    url = api_url() <> "/" <> method
    HTTP.post(url, "application/json", json(method, params), timeout) |> decode_response()
  end

  # httpc takes a negative one for no limit, and what raises further down shows the address,
  # with the token in it.
  defp timeout!(opts, default) do
    case Keyword.get(opts, :timeout, default) do
      ms when is_integer(ms) and ms > 0 -> ms
      _ -> raise ArgumentError, "Sexy.Bot | :timeout has to be a number of ms, 1 or more"
    end
  end

  defp json(method, params) when is_map(params), do: Utils.to_json!(params, method)
  # A list is iodata. A keyword list is a mistake, and would fail far from here.
  defp json(_method, json)
       when is_binary(json) or (is_list(json) and not is_tuple(hd(json))),
       do: json

  defp do_multipart(method, fields, upload, timeout) do
    url = api_url() <> "/" <> method
    HTTP.post_multipart(url, fields, upload, timeout) |> decode_response()
  end

  # Never raise into the caller: any transport/JSON failure becomes the
  # documented %{ok: false, ...} error map. Telegram's own refusals (400/403/429
  # with JSON) are answers like any other. The keys become atoms only if it looks like
  # Telegram: what a proxy says in its place has keys of a stranger's choice.
  defp decode_response({:ok, status, body}) do
    with {:ok, json} <- Jason.decode(body),
         true <- telegrams?(json) do
      case Utils.strip(json) do
        %{ok: false, error_code: code} = answer when is_integer(code) and code >= 500 ->
          unknown(answer)

        answer ->
          answer
      end
    else
      false -> not_telegrams(status, "not an answer of Telegram")
      {:error, _} -> not_telegrams(status, "non-JSON response")
    end
  end

  # These two come before anything is sent.
  defp decode_response({:error, {why, _} = reason}) when why in [:failed_connect, :file],
    do: refuse("HTTP error: #{inspect(reason)}")

  defp decode_response({:error, reason}),
    do: unknown(refuse("HTTP error: #{inspect(reason)}"))

  # With 3xx and 4xx whoever stands in between has sent the call back.
  defp not_telegrams(status, what) do
    refusal = refuse("HTTP #{status}: " <> what)
    if status in 300..499, do: refusal, else: unknown(refusal)
  end

  # Telegram may have done what it was asked, and nobody knows.
  defp unknown(answer), do: Map.put(answer, :executed, :unknown)

  # The description goes into texts everywhere, so it has to be one.
  defp telegrams?(%{"ok" => ok} = answer),
    do: is_boolean(ok) and is_binary(Map.get(answer, "description", ""))

  defp telegrams?(_), do: false

  defp refuse(description), do: %{ok: false, description: description}

  # ── Polling ────────────────────────────────────────────────────

  @spec get_updates(offset :: integer()) :: {:ok, [map()]} | {:error, term()}
  def get_updates(offset) do
    url = api_url() <> "/getUpdates"
    # []: every kind of update but chat_member and reactions. Without it Telegram goes on
    # with the last list it was given, by whoever used the token before.
    body = json("getUpdates", %{offset: offset, timeout: 1, allowed_updates: []})

    # Repeating getUpdates with the same offset is harmless.
    case HTTP.post_repeatable(url, "application/json", body, 10_000) do
      {:ok, 200, resp_body} ->
        case Jason.decode(resp_body) do
          {:ok, %{"result" => updates}} when is_list(updates) -> updates(updates)
          {:ok, _} -> {:error, :unexpected_format}
          {:error, _} -> {:error, :invalid_json}
        end

      {:ok, status, resp_body} ->
        log_refusal(status, resp_body)
        {:error, {:http_status, status}}

      {:error, reason} ->
        {:error, reason}
    end
  end

  # The poller counts on the id. Whatever raised there would end the bot.
  defp updates(updates) do
    if Enum.all?(updates, &match?(%{"update_id" => id} when is_integer(id), &1)),
      do: {:ok, Utils.strip(updates)},
      else: {:error, :unexpected_format}
  end

  # A second copy of the bot, a webhook, a revoked token: Telegram says which.
  defp log_refusal(status, body) do
    with {:ok, %{"description" => description}} when is_binary(description) <-
           Jason.decode(body) do
      Logger.error(
        "#{Config.tag("Sexy.Bot.Api")} | Telegram refuses getUpdates (#{status}): " <>
          description <> webhook_hint(status, description)
      )
    end
  end

  # Not removed by itself: it may be that of the server, and this the copy on a laptop.
  defp webhook_hint(409, description) do
    if description =~ "webhook",
      do:
        ". If no other copy of the bot needs it: " <>
          for_this_bot(~s|Sexy.Bot.request("deleteWebhook", %{})|),
      else: ""
  end

  defp webhook_hint(_status, _description), do: ""

  # As it has to be typed outside of a callback.
  defp for_this_bot(call) do
    case Config.current() do
      nil -> call
      name -> "Sexy.Bot.with_bot(#{inspect(name)}, fn -> #{call} end)"
    end
  end

  @doc false
  # Telegram takes the updates below `offset` for received. What it answers stays with
  # it for the next poll.
  def confirm_updates(offset) do
    body = json("getUpdates", %{offset: offset, limit: 1, timeout: 0})

    case HTTP.post_repeatable(api_url() <> "/getUpdates", "application/json", body, 5_000) do
      {:ok, 200, _body} ->
        :ok

      other ->
        Logger.warning(
          "#{Config.tag("Sexy.Bot.Api")} | the last updates could not be confirmed, Telegram may give them " <>
            "again: #{inspect(other)}"
        )

        :error
    end
  end

  # ── Send Messages ──────────────────────────────────────────────

  @spec send_message(chat_id(), text :: String.t()) :: tg_response()
  def send_message(chat_id, text) do
    do_request("sendMessage", %{chat_id: chat_id, text: text, parse_mode: "HTML"})
  end

  @spec send_message(params()) :: tg_response()
  def send_message(params), do: do_request("sendMessage", params)

  @spec send_photo(params()) :: tg_response()
  def send_photo(params), do: do_request("sendPhoto", params)

  @spec send_photo(
          chat_id(),
          file(),
          filename :: String.t(),
          caption :: String.t(),
          reply_markup()
        ) :: tg_response()
  def send_photo(chat_id, file, filename, text, reply_markup),
    do: upload("sendPhoto", "photo", chat_id, file, filename, text, reply_markup)

  @spec send_video(params()) :: tg_response()
  def send_video(params), do: do_request("sendVideo", params)

  @spec send_video(
          chat_id(),
          file(),
          filename :: String.t(),
          caption :: String.t(),
          reply_markup()
        ) :: tg_response()
  def send_video(chat_id, file, filename, text, reply_markup),
    do: upload("sendVideo", "video", chat_id, file, filename, text, reply_markup)

  @spec send_animation(params()) :: tg_response()
  def send_animation(params), do: do_request("sendAnimation", params)

  @spec send_animation(
          chat_id(),
          file(),
          filename :: String.t(),
          caption :: String.t(),
          reply_markup()
        ) :: tg_response()
  def send_animation(chat_id, file, filename, text, reply_markup),
    do: upload("sendAnimation", "animation", chat_id, file, filename, text, reply_markup)

  @spec send_poll(params()) :: tg_response()
  def send_poll(params), do: do_request("sendPoll", params)

  @spec forward_message(params()) :: tg_response()
  def forward_message(params), do: do_request("forwardMessage", params)

  @spec copy_message(chat_id(), from_chat_id :: chat_id(), message_id :: integer()) ::
          tg_response()
  def copy_message(chat_id, from_chat_id, message_id) do
    do_request("copyMessage", %{
      chat_id: chat_id,
      from_chat_id: from_chat_id,
      message_id: message_id
    })
  end

  @spec send_document(
          chat_id(),
          file(),
          filename :: String.t(),
          caption :: String.t(),
          reply_markup()
        ) :: tg_response()
  def send_document(chat_id, file, filename, text, reply_markup),
    do: upload("sendDocument", "document", chat_id, file, filename, text, reply_markup)

  @doc ~S"""
  Send a dice animation. `emoji` is one of Telegram's dice emoji:
  `"🎲"`, `"🎯"`, `"🏀"`, `"⚽"`, `"🎳"`, `"🎰"`.
  """
  @spec send_dice(chat_id(), emoji :: String.t()) :: tg_response()
  def send_dice(chat_id, emoji) do
    do_request("sendDice", %{chat_id: chat_id, emoji: emoji})
  end

  @doc ~S"""
  Show a chat action indicator. `action` is a Telegram action string, e.g.
  `"typing"`, `"upload_photo"`, `"upload_video"`, `"record_voice"`.
  """
  @spec send_chat_action(chat_id(), action :: String.t()) :: tg_response()
  def send_chat_action(chat_id, action) do
    do_request("sendChatAction", %{chat_id: chat_id, action: action})
  end

  # ── Edit Messages ──────────────────────────────────────────────

  @spec edit_text(params()) :: tg_response()
  def edit_text(params), do: do_request("editMessageText", params)

  @spec edit_reply_markup(params()) :: tg_response()
  def edit_reply_markup(params), do: do_request("editMessageReplyMarkup", params)

  @spec edit_media(params()) :: tg_response()
  def edit_media(params), do: do_request("editMessageMedia", params)

  # ── Delete Messages ────────────────────────────────────────────

  @doc """
  Delete a message from a chat.

  ## Options

    * `:after` — delay in seconds before deleting. Accepts integers and floats.
      When provided, deletion runs asynchronously in a supervised background task.
      Best-effort: pending deletions are lost if the node restarts before the delay elapses.

  ## Examples

      # Immediate deletion
      delete_message(chat_id, message_id)

      # Delete after 5 seconds
      delete_message(chat_id, message_id, after: 5)

      # Delete after half a second
      delete_message(chat_id, message_id, after: 0.5)

  """
  @spec delete_message(chat_id(), message_id :: integer(), after: number() | nil) ::
          tg_response() | {:ok, pid()}
  def delete_message(chat_id, message_id, opts \\ []) do
    case Keyword.validate!(opts, [:after])[:after] do
      nil ->
        do_request("deleteMessage", %{chat_id: chat_id, message_id: message_id})

      seconds when is_number(seconds) ->
        # Raises here if there is no bot, not later in the Task.
        _ = api_url()
        bot = Config.current()

        Task.Supervisor.start_child(Config.process(bot, Sexy.Bot.TaskSupervisor), fn ->
          Config.work_for(bot)
          Process.sleep(trunc(seconds * 1000))
          clear_away(chat_id, message_id)
        end)
    end
  end

  @doc false
  # Delete a message where nobody looks at the answer. It stays in the chat, buttons
  # and all, if Telegram refuses: the message is older than 48 hours, or already gone.
  def clear_away(chat_id, message_id) do
    case delete_message(chat_id, message_id) do
      %{ok: true} = response ->
        response

      response ->
        level = if response[:error_code] == 400, do: :info, else: :warning

        Logger.log(
          level,
          "#{Config.tag("Sexy.Bot.Api")} | message #{message_id} in chat #{chat_id} was not deleted: " <>
            "#{response[:description]}"
        )

        response
    end
  end

  # ── Callback Queries ───────────────────────────────────────────

  @spec answer_callback(callback_id :: String.t(), text :: String.t(), alert :: boolean()) ::
          tg_response()
  def answer_callback(callback_id, text, alert) do
    do_request("answerCallbackQuery", %{
      callback_query_id: callback_id,
      text: text,
      show_alert: alert
    })
  end

  @spec answer_callback(params()) :: tg_response()
  def answer_callback(params), do: do_request("answerCallbackQuery", params)

  # ── User / Chat Info ───────────────────────────────────────────

  @spec get_me() :: tg_response()
  def get_me do
    url = api_url() <> "/getMe"

    HTTP.get(url, [{"content-type", "application/json"}], 5_000) |> decode_response()
  end

  @spec get_chat(chat_id()) :: tg_response()
  def get_chat(chat_id) do
    do_request("getChat", %{chat_id: chat_id})
  end

  @spec get_chat_member(chat_id(), user_id :: integer()) :: tg_response()
  def get_chat_member(chat_id, user_id) do
    do_request("getChatMember", %{chat_id: chat_id, user_id: user_id})
  end

  @spec get_user_photo(user_id :: integer()) :: String.t() | nil
  def get_user_photo(user_id) do
    response =
      do_request("getUserProfilePhotos", %{user_id: user_id, limit: "1"})

    case response do
      %{result: %{photos: [sizes | _]}} when sizes != [] ->
        List.last(sizes)[:file_id]

      %{ok: true} ->
        nil

      # nil too, as it always was, so the log has to tell the one from the other.
      refusal ->
        Logger.warning(
          "#{Config.tag("Sexy.Bot.Api")} | the photo of user #{user_id} is unknown: #{refusal[:description]}"
        )

        nil
    end
  end

  # ── Bot Menu ───────────────────────────────────────────────────

  @doc """
  Set the menu of commands, as a text or as Telegram's own list:

      set_commands("start - Menu, help - Help")
      set_commands([%{command: "start", description: "Menu"}])
  """
  @spec set_commands(String.t() | [map()]) :: tg_response()
  def set_commands(commands) when is_list(commands),
    do: do_request("setMyCommands", %{commands: commands})

  def set_commands(string) do
    # A comma starts the next command only if one follows: "name -". Any other comma,
    # and any later dash, belongs to the description.
    commands =
      string
      |> String.split(~r/,(?=\s*[A-Za-z0-9_]+\s*-)/)
      |> Enum.map(fn el ->
        case String.split(el, "-", parts: 2) do
          [cmd, desc] ->
            %{command: String.trim(cmd), description: String.trim(desc)}

          _ ->
            raise ArgumentError,
                  "expected \"command - description, ...\", got: #{inspect(el)}"
        end
      end)

    do_request("setMyCommands", %{commands: commands})
  end

  @spec delete_commands() :: tg_response()
  def delete_commands do
    do_request("deleteMyCommands", %{scope: %{type: "default"}})
  end

  # ── Payments ───────────────────────────────────────────────────

  @spec send_invoice(
          chat_id(),
          title :: String.t(),
          description :: String.t(),
          payload :: String.t(),
          currency :: String.t(),
          prices :: [map()]
        ) :: tg_response()
  def send_invoice(chat_id, title, description, payload, currency, prices) do
    do_request("sendInvoice", %{
      chat_id: chat_id,
      title: title,
      description: description,
      payload: payload,
      provider_token: "",
      currency: currency,
      prices: prices
    })
  end

  @doc """
  Approve a payment, or refuse it with `error: "text"`, which Telegram shows to the buyer.

  An `:error` that is `nil` or empty raises: it must not turn into an approval.
  """
  @spec answer_pre_checkout(pre_checkout_query_id :: String.t(), error: String.t()) ::
          tg_response()
  def answer_pre_checkout(pre_checkout_query_id, opts \\ []) do
    answer =
      case Keyword.validate!(opts, [:error]) do
        [] ->
          %{ok: true}

        [error: text] when is_binary(text) and text != "" ->
          %{ok: false, error_message: text}

        _ ->
          raise ArgumentError,
                "answer_pre_checkout: a refusal needs words for the buyer, error: \"text\". " <>
                  "To approve, leave :error out"
      end

    do_request(
      "answerPreCheckoutQuery",
      Map.put(answer, :pre_checkout_query_id, pre_checkout_query_id)
    )
  end

  @spec refund_star_payment(user_id :: integer(), charge_id :: String.t()) :: tg_response()
  def refund_star_payment(user_id, telegram_payment_charge_id) do
    do_request("refundStarPayment", %{
      user_id: user_id,
      telegram_payment_charge_id: telegram_payment_charge_id
    })
  end

  # ── Files ──────────────────────────────────────────────────────

  @doc "Get a file by its `file_id`. See `Sexy.Bot.download/2`."
  @spec download(file_id :: String.t(), max_bytes: pos_integer(), timeout: pos_integer()) ::
          {:ok, binary()} | {:error, :too_big | tg_response()}
  def download(file_id, opts \\ []) do
    opts = Keyword.validate!(opts, max_bytes: 20 * 1024 * 1024, timeout: 60_000)
    download(file_id, opts[:max_bytes], timeout!(opts, 60_000))
  end

  defp download(file_id, max_bytes, timeout) when is_integer(max_bytes) do
    deadline = System.monotonic_time(:millisecond) + timeout

    with {:ok, path, size} <- file_path(file_id, timeout),
         :ok <- fits(size, max_bytes),
         left = max(deadline - System.monotonic_time(:millisecond), 1),
         {:ok, content} <- fetch(Path.type(path), path, max_bytes, left),
         :ok <- fits(byte_size(content), max_bytes) do
      {:ok, content}
    end
  end

  # Answered once the server has the whole file, so the deadline of JSON calls is no
  # measure here.
  defp file_path(file_id, timeout) do
    body = json("getFile", %{file_id: file_id})

    case HTTP.post_repeatable(api_url() <> "/getFile", "application/json", body, timeout)
         |> decode_response() do
      %{ok: true, result: %{file_path: path} = file} when is_binary(path) ->
        {:ok, path, file[:file_size]}

      %{ok: true} ->
        {:error, refuse("no path to the file in the answer to getFile")}

      %{description: "Bad Request: file is too big"} ->
        {:error, :too_big}

      refusal ->
        {:error, refusal}
    end
  end

  # A server of one's own (--local) gives a path on its disk. The folder is named by the
  # token, so the path stays out of the error.
  defp fetch(:absolute, path, max_bytes, _timeout) do
    with {:ok, %{size: size}} <- File.stat(path),
         :ok <- fits(size, max_bytes),
         {:ok, content} <- File.read(path) do
      {:ok, content}
    else
      {:error, :too_big} ->
        {:error, :too_big}

      {:error, reason} ->
        {:error,
         refuse(
           "the Bot API server keeps the file on its own disk, and it can't be read from " <>
             "here (#{inspect(reason)}): do both have the same folder?"
         )}
    end
  end

  defp fetch(_relative, path, _max_bytes, timeout) do
    escaped = URI.encode(path, &(&1 == ?/ or URI.char_unreserved?(&1)))
    url = Config.get(:file_url) <> "/" <> escaped

    case HTTP.get(url, [], timeout) do
      {:ok, 200, content} -> {:ok, content}
      failure -> {:error, %{decode_response(failure) | ok: false}}
    end
  end

  defp fits(size, max_bytes) when is_integer(size) and size > max_bytes, do: {:error, :too_big}
  defp fits(_size, _max_bytes), do: :ok

  # ── Universal ──────────────────────────────────────────────────

  @doc """
  Call any method: `request("getChat", %{chat_id: 123})`.

  The parameters are a map or JSON. They may also stand first: `request(json, "getChat")`.
  With `timeout: ms` it may take longer than 15 seconds, or not as long.
  """
  @spec request(method :: String.t(), params(), timeout: pos_integer()) :: tg_response()
  @spec request(params(), method :: String.t(), timeout: pos_integer()) :: tg_response()
  def request(a, b, opts \\ []) do
    timeout = opts |> Keyword.validate!([:timeout]) |> timeout!(@json_timeout)

    cond do
      method?(a) ->
        do_request(a, b, timeout)

      method?(b) ->
        do_request(b, a, timeout)

      true ->
        # Without the string that came instead: it may be the message.
        refuse(
          "not sent: request/2 needs the name of a method, " <>
            ~s|request("sendMessage", %{chat_id: 123, text: "hi"})|
        )
    end
  end

  defp method?(name), do: is_binary(name) and name =~ ~r/\A[A-Za-z]+\z/

  @doc """
  Multipart counterpart of `request/2`: upload `file` as form field `field`,
  with `fields` as the other parameters. `file` is the content (binary) or
  `{:path, path}` to stream a file from disk (a missing or unreadable file
  returns `%{ok: false, ...}` without touching the network). Strings are sent as-is, maps/lists JSON-encoded (as
  Telegram expects for `reply_markup`, `caption_entities`, etc.), other
  scalars via `to_string/1`.

      Sexy.Bot.request_multipart("sendPhoto", {"photo", jpeg, "p.jpg"}, %{chat_id: 123})
      Sexy.Bot.request_multipart("sendDocument", {"document", {:path, "/tmp/r.pdf"}, "r.pdf"}, %{chat_id: 123})
  """
  @spec request_multipart(
          method :: String.t(),
          {field :: String.t(), file(), filename :: String.t() | nil},
          params :: map(),
          timeout: pos_integer()
        ) :: tg_response()
  def request_multipart(method, {field, file, filename}, fields, opts \\ []) do
    timeout = opts |> Keyword.validate!([:timeout]) |> timeout!(@upload_timeout)
    parts = fields |> form_fields(method) |> Map.to_list()

    case check_readable(file) do
      :ok ->
        # to_string: a nil filename (Object default) is sent as filename=""
        do_multipart(method, parts, {field, to_string(filename), file}, timeout)

      {:error, reason} ->
        refuse("file not readable: #{elem(file, 1)} (#{inspect(reason)})")
    end
  end

  @doc false
  # The parameters as texts. What can't be one raises here, before anything is sent.
  def form_fields(fields, method),
    do: Map.new(fields, fn {k, v} -> {to_string(k), form_value(method, v)} end)

  # Checked before connecting, with a precise reason: once the request is on
  # the wire a failing file can only cut the body short (Sexy.HTTP).
  # Also rejects FIFOs/devices, which would block the upload forever.
  defp check_readable({:path, path}) do
    case File.stat(path) do
      {:ok, %{type: :regular, access: access}} when access in [:read, :read_write] -> :ok
      {:ok, %{type: :regular}} -> {:error, :eacces}
      {:ok, %{type: type}} -> {:error, {:not_a_file, type}}
      {:error, reason} -> {:error, reason}
    end
  end

  defp check_readable(_content), do: :ok

  # Legacy positional upload helpers (send_photo/5 & co.): HTML caption.
  defp upload(method, field, chat_id, file, filename, text, reply_markup) do
    fields = %{chat_id: chat_id, caption: text, reply_markup: reply_markup, parse_mode: "HTML"}
    request_multipart(method, {field, file, filename}, fields)
  end

  defp form_value(_method, v) when is_binary(v), do: v

  defp form_value(method, v) when is_map(v) or is_list(v), do: Utils.to_json!(v, method)

  defp form_value(_method, v), do: to_string(v)
end
