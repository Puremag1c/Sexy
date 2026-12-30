defmodule Sexy.Utils.Bot do
  @moduledoc """
  Helpers for working with Telegram bot updates: command parsing, user/message
  extraction, media handling, text formatting, and pagination.

  ## Command parsing

      iex> Sexy.Utils.Bot.parse_command_and_query("/buy id=42-page=1")
      {"buy", %{id: 42, page: 1}}

      iex> Sexy.Utils.Bot.get_command_name("/start deep_link")
      "start"

  ## Update extraction

      # Works with both message and callback_query updates
      msg = Sexy.Utils.Bot.extract_msg(update)
      user = Sexy.Utils.Bot.extract_user_obj(update)

  ## Media detection

      type = Sexy.Utils.Bot.get_message_type(update)
      # => "text", "photo", "video", "animation", "document", etc.

  ## Pagination

      page_items = Sexy.Utils.Bot.paginate(all_items, 2, 10)
      # => items 11-20
  """

  alias Sexy.Utils

  require Logger

  @message_types ~w(video_note animation document sticker contact photo audio video voice text)a

  @doc """
  Parse a command string into `{command_name, query_map}`.

  ## Example

      iex> Sexy.Utils.Bot.parse_command_and_query("/buy id=42-amount=100")
      {"buy", %{id: 42, amount: 100}}
  """
  @spec parse_command_and_query(String.t()) :: {String.t(), map()}
  def parse_command_and_query(string) do
    {get_command_name(string), Utils.get_query(string)}
  end

  @doc "The old, misspelled name of `parse_command_and_query/1`. It stays."
  @spec parse_comand_and_query(String.t()) :: {String.t(), map()}
  def parse_comand_and_query(string), do: parse_command_and_query(string)

  @doc """
  Extract just the command name from a string (without `/` prefix and query).

  ## Example

      iex> Sexy.Utils.Bot.get_command_name("/start some_param")
      "start"

      iex> Sexy.Utils.Bot.get_command_name("/start@my_bot")
      "start"
  """
  @spec get_command_name(String.t()) :: String.t()
  def get_command_name(string) do
    name =
      string
      |> String.trim("/")
      |> String.split(" ", parts: 2)
      |> List.first()

    # In groups Telegram completes a command with the name of the bot.
    if String.starts_with?(string, "/"),
      do: name |> String.split("@", parts: 2) |> List.first(),
      else: name
  end

  @doc """
  What stands after the command, as it was sent, or `nil`.

  For deep links: `https://t.me/my_bot?start=ref123` arrives as `/start ref123`, which
  is not a `key=value` query, so `parse_command_and_query/1` finds nothing in it.

  ## Example

      iex> Sexy.Utils.Bot.command_payload("/start ref123")
      "ref123"

      iex> Sexy.Utils.Bot.command_payload("/start")
      nil
  """
  @spec command_payload(String.t()) :: String.t() | nil
  def command_payload(string) do
    case String.split(string, " ", parts: 2) do
      [_command, payload] when payload != "" -> payload
      _ -> nil
    end
  end

  @doc """
  Extract the message map from a Telegram update.

  Works with both direct messages and callback queries:

    * `%{message: msg}` → returns `msg`
    * `%{callback_query: %{message: msg}}` → returns `msg`
    * anything else → returns the input as-is
  """
  @spec extract_msg(map()) :: map()
  def extract_msg(obj) do
    cond do
      Map.has_key?(obj, :message) -> obj.message
      Map.has_key?(obj, :callback_query) -> obj.callback_query.message
      true -> obj
    end
  end

  @doc """
  Extract the user (`from`) map from a Telegram update.

  Checks `callback_query.from`, then `message.from`, then `obj.from`.
  """
  @spec extract_user_obj(map()) :: map()
  def extract_user_obj(obj) do
    cond do
      Map.has_key?(obj, :callback_query) -> obj.callback_query.from
      Map.has_key?(obj, :message) -> obj.message.from
      true -> obj.from
    end
  end

  @doc """
  Detect the content type of a message.

  Returns one of: `"video_note"`, `"animation"`, `"document"`, `"sticker"`,
  `"contact"`, `"photo"`, `"audio"`, `"video"`, `"voice"`, `"text"`, `"unknown"`.
  """
  @spec get_message_type(map()) :: String.t()
  def get_message_type(u) do
    msg = extract_msg(u)

    Enum.find_value(@message_types, "unknown", fn type ->
      if Map.has_key?(msg, type), do: Atom.to_string(type)
    end)
  end

  @doc """
  Wrap `text` with `wrapper` on both sides.

  ## Example

      iex> Sexy.Utils.Bot.wrap_text("**", "Hello")
      "**Hello**"
  """
  @spec wrap_text(String.t(), String.t()) :: String.t()
  def wrap_text(wrapper, text), do: wrapper <> text <> wrapper

  @doc """
  Make a text fit for HTML: a name, a search, whatever people have written.

  Sexy sends texts as HTML. A `<` that opens no tag of Telegram's, and Telegram refuses the
  whole message. What you write yourself keeps its tags, what comes from people goes through here:

      text: "<b>\#{Sexy.Utils.Bot.escape_html(name)}</b>, your order is ready"

  ## Example

      iex> Sexy.Utils.Bot.escape_html("Tom & Jerry <3")
      "Tom &amp; Jerry &lt;3"
  """
  @spec escape_html(String.t()) :: String.t()
  def escape_html(text) do
    String.replace(text, ["&", "<", ">", "\""], fn
      "&" -> "&amp;"
      "<" -> "&lt;"
      ">" -> "&gt;"
      "\"" -> "&quot;"
    end)
  end

  @doc """
  Extract the `file_id` from a message by media type.

  Supports `"video"` and `"photo"`. For photos, returns the highest-resolution version.
  """
  @spec get_message_media(map(), String.t()) :: String.t() | nil
  def get_message_media(msg, type) do
    case type do
      "video" ->
        msg.video.file_id

      "photo" ->
        get_photo_id(msg.photo)

      any ->
        Logger.debug("get_message_media: unknown media type #{any}")
        nil
    end
  end

  @doc "Get the `file_id` of the highest-resolution photo from a Telegram photo array."
  @spec get_photo_id([map()]) :: String.t()
  # ponytail: assumes a non-empty array (Telegram always sends ≥1 size)
  def get_photo_id(photo), do: List.last(photo).file_id

  @doc """
  Paginate a list by page index (1-based) and page size.

  ## Example

      iex> Sexy.Utils.Bot.paginate(Enum.to_list(1..50), 2, 10)
      [11, 12, 13, 14, 15, 16, 17, 18, 19, 20]
  """
  @spec paginate(list(), pos_integer(), pos_integer()) :: list()
  def paginate(list, page_index, size) when page_index >= 1 do
    offset = (page_index - 1) * size
    Enum.slice(list, offset, size)
  end

  def paginate(list, _page_index, size) do
    Enum.slice(list, 0, size)
  end
end
