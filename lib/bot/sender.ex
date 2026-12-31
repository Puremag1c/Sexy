defmodule Sexy.Bot.Sender do
  @moduledoc """
  Delivers `Sexy.Utils.Object` structs to Telegram and manages the message lifecycle.

  This is the engine behind `Sexy.Bot.send/2`. You typically don't call it directly.

  ## How it works

  1. Detects content type via `Sexy.Utils.Object.detect_object_type/1`
  2. Builds the request body, merges `Object.params` into it, and calls
     `Sexy.Bot.Api` (`send_message`, `request`, `request_multipart`)
  3. If `update_mid: true` (default):
     - Once the new message is out, asks for the old one (`Session.get_message_id/1`) and
       saves the new one (`Session.on_message_sent/4`), for one message of a chat at a time.
       If the new one can't be sent, the old screen stays
     - Deletes the old message

  ## Content type detection

  See `Sexy.Utils.Object`. What can't be sent as it is written (no `chat_id`, a link
  without its type, a sticker with a caption) is not sent: the answer is `%{ok: false, ...}`, as for an
  error of Telegram.
  """

  alias Sexy.Bot.{Api, Config}
  alias Sexy.Utils
  require Logger

  @doc """
  Send an Object (or list of Objects) to Telegram.

  For a list, returns the list of per-item responses (in order), so partial
  failures are visible to the caller. A mistake in one of them raises before the first
  is sent.

  A rate-limited request (Telegram 429) is retried once after the
  `retry_after` interval Telegram asks for; the call blocks for that time. The
  handler of an update doesn't wait more than a minute: it gets the 429.

  ## Options

    * `:update_mid` — `true` (default) to delete old message and save new mid,
      `false` to send without modifying screen state
  """
  @type tg_response :: Sexy.Bot.tg_response()

  @spec deliver(Utils.Object.t() | map(), update_mid: boolean()) :: tg_response()
  @spec deliver([Utils.Object.t() | map()], update_mid: boolean()) :: [tg_response()]
  def deliver(items, opts \\ []) do
    [update_mid: update_mid] = Keyword.validate!(opts, update_mid: true)

    case Utils.Object.build(items) do
      # All are prepared before the first is sent. What is wrong with one raises there, and
      # nobody would ever see the answers to those before it.
      objects when is_list(objects) ->
        objects |> Enum.map(&prepare/1) |> Enum.map(&deliver_one(&1, update_mid))

      object ->
        object |> prepare() |> deliver_one(update_mid)
    end
  end

  # With the call to Telegram, ready to be made.
  defp prepare(object) do
    objtype = Utils.Object.detect_object_type(object)
    {parse, text} = parse_mode(object)
    {object, objtype, request(objtype, object, parse, text)}
  end

  defp deliver_one({%{chat_id: nil} = item, _objtype, _request}, _update_mid) do
    Logger.warning("#{Config.tag("Sexy.Bot.Sender")} | chat_id is nil, message not sent")
    log_content(item)
    refuse("chat_id is nil")
  end

  defp deliver_one({object, objtype, request}, update_mid) do
    # Telegram rate limit: wait the advertised retry_after once and retry.
    # ponytail: single retry, blocking sleep — a queued/throttled sender is the
    # upgrade path if broadcasts outgrow this.
    message = Api.with_429_retry(request)

    case message do
      %{ok: true} ->
        if update_mid, do: update_screen(objtype, object, message)

      error ->
        Logger.error(
          "#{Config.tag("Sexy.Bot.Sender")} | Failed to send message to chat #{object.chat_id} (#{objtype}): " <>
            "#{error[:description]}#{advice(error[:description])}"
        )

        log_content(object)
    end

    message
  end

  # Names, free text, links that log somebody in or pay: not for the log of a server.
  defp log_content(object) do
    Logger.debug(fn ->
      "#{Config.tag("Sexy.Bot.Sender")} | not sent: #{inspect(object, pretty: true)}"
    end)
  end

  # Telegram speaks of a tag, and there is none in the code: a name has brought it.
  defp advice("Bad Request: can't parse entities" <> _),
    do: ". What people have written goes into HTML through Sexy.Utils.Bot.escape_html/1"

  defp advice(_description), do: ""

  defp parse_mode(%{entity: [], text: text}), do: {"HTML", text}
  defp parse_mode(%{text: text}), do: {"", text}

  defp request("txt", object, parse, text) do
    %{
      chat_id: object.chat_id,
      text: text,
      entities: object.entity,
      parse_mode: parse,
      reply_markup: object.kb
    }
    |> with_params(object.params)
    |> json_request("sendMessage")
  end

  # Without the media itself: this goes to the log, and a link may open something.
  defp request("unknown", _object, _parse, _text) do
    fn ->
      refuse("can't tell what the media is, name its type: media: {:photo, file_id or link}")
    end
  end

  # Telegram would send it and drop the text without a word.
  defp request(objtype, _object, _parse, text)
       when objtype in ["sticker", "video_note"] and text not in [nil, ""] do
    fn -> refuse("a #{objtype} has no caption, send the text as a message of its own") end
  end

  defp request(objtype, %{file: nil}, _parse, _text)
       when objtype in ["file", "photo_upload", "video_upload", "animation_upload"] do
    raise ArgumentError,
          "Sexy.Bot.Sender | an upload needs file: content or {:path, path}. " <>
            "To send a file Telegram already has: media: {:photo, file_id} without upload_type"
  end

  defp request(objtype, object, parse, text)
       when objtype in ["file", "photo_upload", "video_upload", "animation_upload"] do
    {method, field} = upload_target(objtype)

    fields =
      object
      |> caption_body(parse, text)
      |> with_params(object.params, [field])
      |> Api.form_fields(method)

    fn -> Api.request_multipart(method, {field, object.file, object.filename}, fields) end
  end

  defp request(objtype, object, parse, text) do
    object
    |> caption_body(parse, text)
    |> Map.put(objtype, with({_type, media} <- object.media, do: media))
    |> with_params(object.params)
    |> json_request("send" <> Macro.camelize(objtype))
  end

  # A text that JSON can't hold raises here too.
  defp json_request(body, method) do
    json = Utils.to_json!(body, method)
    fn -> Api.request(method, json) end
  end

  defp refuse(why), do: %{ok: false, description: "not sent: " <> why}

  defp upload_target("file"), do: {"sendDocument", "document"}
  defp upload_target("photo_upload"), do: {"sendPhoto", "photo"}
  defp upload_target("video_upload"), do: {"sendVideo", "video"}
  defp upload_target("animation_upload"), do: {"sendAnimation", "animation"}

  defp caption_body(object, parse, text) do
    %{
      chat_id: object.chat_id,
      caption: text,
      caption_entities: object.entity,
      parse_mode: parse,
      reply_markup: object.kb
    }
  end

  # Merge Object.params into the request body. Keys Sexy sets (the body's own
  # keys + `reserved`, e.g. the upload's file field) can't be overridden, and
  # an atom/string pair naming the same key is ambiguous — both raise.
  defp with_params(body, params, reserved \\ []) do
    body = Map.new(body, fn {k, v} -> {to_string(k), v} end)
    extra = for {k, v} <- params, v != nil, do: {to_string(k), v}
    keys = Enum.map(extra, &elem(&1, 0))

    dups = keys -- Enum.uniq(keys)
    clash = Enum.filter(keys, &(Map.has_key?(body, &1) or &1 in reserved))

    cond do
      dups != [] ->
        raise ArgumentError, "Sexy.Bot.Sender | params key given twice: #{inspect(dups)}"

      clash != [] ->
        raise ArgumentError,
              "Sexy.Bot.Sender | params can't override #{inspect(clash)} — use the Object fields"

      true ->
        Map.merge(body, Map.new(extra))
    end
  end

  defp update_screen(objtype, object, %{result: %{message_id: mid}}) do
    chat_id = object.chat_id
    session = Config.get(:session)
    mtype = if objtype == "txt", do: "txt", else: "media"

    old_mid =
      one_at_a_time(chat_id, fn ->
        old_mid = session.get_message_id(chat_id)
        session.on_message_sent(chat_id, mid, mtype, object.update_data)
        old_mid
      end)

    if old_mid, do: Api.clear_away(chat_id, old_mid)
  end

  # Two may send to a chat at the same time, a handler and a job. Both would find the same old
  # screen, and the one of them that is saved first would never be deleted. But a callback may wait
  # for the other one, for its process or for a row that it holds in the database, so nobody waits
  # here longer than a second: an old screen that stays is better than two who wait for each other.
  defp one_at_a_time(chat_id, fun, tries \\ 50) do
    case :global.trans({{Sexy.Bot, Config.current(), chat_id}, self()}, fun, [node()], 0) do
      :aborted when tries > 0 ->
        Process.sleep(20)
        one_at_a_time(chat_id, fun, tries - 1)

      :aborted ->
        Logger.warning(
          "#{Config.tag("Sexy.Bot.Sender")} | chat #{chat_id}: get_message_id/1 and " <>
            "on_message_sent/4 have been busy with another message for a second. This one goes on " <>
            "without waiting for them, and an old screen may stay in the chat"
        )

        fun.()

      old_mid ->
        old_mid
    end
  end
end
