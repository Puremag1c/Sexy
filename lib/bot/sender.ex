defmodule Sexy.Bot.Sender do
  @moduledoc """
  Delivers `Sexy.Utils.Object` structs to Telegram and manages the message lifecycle.

  This is the engine behind `Sexy.Bot.send/2`. You typically don't call it directly.

  ## How it works

  1. Detects content type via `Sexy.Utils.Object.detect_object_type/1`
  2. Builds the request body, merges `Object.params` into it, and calls
     `Sexy.Bot.Api` (`send_message`, `request`, `request_multipart`)
  3. If `update_mid: true` (default):
     - Once the new message is out, deletes the old one (`Session.get_message_id/1`).
       If the new one can't be sent, the old screen stays
     - Saves the new message id via `Session.on_message_sent/4`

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
  failures are visible to the caller.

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
      objects when is_list(objects) -> Enum.map(objects, &deliver_one(&1, update_mid))
      object -> deliver_one(object, update_mid)
    end
  end

  defp deliver_one(%{chat_id: nil} = item, _update_mid) do
    Logger.warning("#{Config.tag("Sexy.Bot.Sender")} | chat_id is nil, message not sent")
    log_content(item)
    refuse("chat_id is nil")
  end

  defp deliver_one(object, update_mid) do
    objtype = Utils.Object.detect_object_type(object)
    {parse, text} = parse_mode(object)
    message = send_with_retry(objtype, object, parse, text)

    case message do
      %{ok: true} ->
        if update_mid, do: update_screen(objtype, object, message)

      error ->
        Logger.error(
          "#{Config.tag("Sexy.Bot.Sender")} | Failed to send message to chat #{object.chat_id} (#{objtype}): " <>
            "#{error[:description]}"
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

  # Telegram rate limit: wait the advertised retry_after once and retry.
  # ponytail: single retry, blocking sleep — a queued/throttled sender is the
  # upgrade path if broadcasts outgrow this.
  defp send_with_retry(objtype, object, parse, text) do
    Api.with_429_retry(fn -> send_by_type(objtype, object, parse, text) end)
  end

  defp parse_mode(%{entity: [], text: text}), do: {"HTML", text}
  defp parse_mode(%{text: text}), do: {"", text}

  defp send_by_type("txt", object, parse, text) do
    %{
      chat_id: object.chat_id,
      text: text,
      entities: object.entity,
      parse_mode: parse,
      reply_markup: object.kb
    }
    |> with_params(object.params)
    |> Api.send_message()
  end

  # Without the media itself: this goes to the log, and a link may open something.
  defp send_by_type("unknown", _object, _parse, _text),
    do: refuse("can't tell what the media is, name its type: media: {:photo, file_id or link}")

  # Telegram would send it and drop the text without a word.
  defp send_by_type(objtype, _object, _parse, text)
       when objtype in ["sticker", "video_note"] and text not in [nil, ""],
       do: refuse("a #{objtype} has no caption, send the text as a message of its own")

  defp send_by_type(objtype, %{file: nil}, _parse, _text)
       when objtype in ["file", "photo_upload", "video_upload", "animation_upload"] do
    raise ArgumentError,
          "Sexy.Bot.Sender | an upload needs file: content or {:path, path}. " <>
            "To send a file Telegram already has: media: {:photo, file_id} without upload_type"
  end

  defp send_by_type(objtype, object, parse, text)
       when objtype in ["file", "photo_upload", "video_upload", "animation_upload"] do
    {method, field} = upload_target(objtype)

    object
    |> caption_body(parse, text)
    |> with_params(object.params, [field])
    |> then(&Api.request_multipart(method, {field, object.file, object.filename}, &1))
  end

  defp send_by_type(objtype, object, parse, text) do
    object
    |> caption_body(parse, text)
    |> Map.put(objtype, with({_type, media} <- object.media, do: media))
    |> with_params(object.params)
    |> Api.request("send" <> Macro.camelize(objtype))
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

  defp update_screen(objtype, object, message) do
    mtype = if objtype == "txt", do: "txt", else: "media"
    session = session_module()
    old_mid = session.get_message_id(object.chat_id)
    if old_mid, do: Api.clear_away(object.chat_id, old_mid)

    session.on_message_sent(
      object.chat_id,
      message[:result][:message_id],
      mtype,
      object.update_data
    )
  end

  defp session_module, do: Config.get(:session)
end
