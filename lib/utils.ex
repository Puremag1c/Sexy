defmodule Sexy.Utils do
  @moduledoc """
  Utility functions used across Sexy: query parsing, number formatting,
  UUID compression, and struct conversion.

  ## Query format

  Sexy uses a compact query format for Telegram callback data:

      "/command key1=value1-key2=value2-key3=value3"

  Values are parsed as integers, floats, or booleans when they look exactly like one:
  `42` is a number, `0012` stays text. A string `"42"` therefore comes back as a number.

  ## Examples

      iex> Sexy.Utils.get_query("/buy id=42-amount=9.99-gift=true")
      %{id: 42, amount: 9.99, gift: true}

      iex> Sexy.Utils.stringify_query(%{id: 42, page: 1})
      "id=42-page=1"

      iex> Sexy.Utils.fiat_chunk(1234567, 0)
      "1 234 567"
  """

  @doc """
  Parse a command string and extract query parameters.

  Returns an empty map if no parameters are present.

  ## Examples

      iex> Sexy.Utils.get_query("/buy id=42-page=1")
      %{id: 42, page: 1}

      iex> Sexy.Utils.get_query("/start")
      %{}
  """
  @spec get_query(String.t()) :: map()
  def get_query(string) do
    case String.split(string, " ", parts: 2) do
      [_command] -> %{}
      [_command, query] -> split_query(query)
    end
  end

  @doc """
  Parse a query string in `"key=val-key=val"` format into an atom-keyed map.

  Values may contain `-` (negative numbers, UUIDs, dates): a `-` splits pairs
  only when followed by a `key=` sequence. The character sequence `-<key>=`
  inside a value is reserved as the pair separator.

  ## Examples

      iex> Sexy.Utils.split_query("id=42-name=hello")
      %{id: 42, name: "hello"}

      iex> Sexy.Utils.split_query("id=-1001234-page=2")
      %{id: -1001234, page: 2}

      iex> Sexy.Utils.split_query(nil)
      %{}
  """
  @spec split_query(String.t() | nil) :: map()
  def split_query(nil), do: %{}

  def split_query(query_string) do
    for {key, value} <- split_pairs(query_string), key = known_key(key), into: %{} do
      {key, parse_value(value)}
    end
  end

  defp split_pairs(query_string) do
    query_string
    |> String.split(~r/-(?=[A-Za-z_][A-Za-z0-9_]*=)/)
    |> Enum.map(&String.split(&1, "=", parts: 2))
    |> Enum.flat_map(fn
      [key, value] -> [{key, value}]
      _ -> []
    end)
  end

  # ponytail: to_existing_atom, not to_atom — key comes from user callback data,
  # to_atom would let a flood of distinct keys exhaust the atom table (DoS).
  # Unknown/malformed keys are dropped.
  defp known_key(key) do
    String.to_existing_atom(key)
  rescue
    ArgumentError -> nil
  end

  defp parse_value(val) do
    cond do
      Regex.match?(~r/^-?(0|[1-9]\d*)\z/, val) and val != "-0" ->
        String.to_integer(val)

      Regex.match?(~r/^-?(0|[1-9]\d*)\.\d+(e[-+]?\d+)?\z/, val) ->
        parse_float(val)

      val in ["true", "false"] ->
        String.to_existing_atom(val)

      true ->
        val
    end
  end

  # Digits from outside may be more than a float holds.
  defp parse_float(val) do
    String.to_float(val)
  rescue
    ArgumentError -> val
  end

  @doc false
  # Jason's error quotes the text it can't encode, byte by byte: a message or a password.
  # Same exception, value left out. Built from scratch, not by trimming Jason's text, so a
  # format change can't leak.
  def to_json!(request, name) do
    case Jason.encode(request) do
      {:ok, json} ->
        json

      {:error, %Jason.EncodeError{}} ->
        raise Jason.EncodeError,
          message:
            "#{inspect(name)} request is not JSON-encodable " <>
              "(invalid UTF-8 or duplicate key; value redacted)"

      {:error, error} ->
        raise error
    end
  end

  @doc """
  Convert an atom-keyed map back to a `"key=val-key=val"` query string.

  `split_query/1` reads the same map from it. Floats are written with two decimals
  (`59.97`, `100.00`), or with all of their digits if two are not enough (`55.751244`).

  Raises `ArgumentError` if the string would be read as something else: a value with
  `-<key>=` inside, or a key other than letters, digits and `_`.

  ## Example

      iex> Sexy.Utils.stringify_query(%{id: 42, page: 1})
      "id=42-page=1"
  """
  @spec stringify_query(map()) :: String.t()
  def stringify_query(query) do
    pairs = Enum.map(query, fn {k, v} -> {to_string(k), to_string(stringify_value(v))} end)
    string = Enum.map_join(pairs, "-", fn {k, v} -> k <> "=" <> v end)

    if split_pairs(string) != pairs do
      raise ArgumentError,
            "can't be written as a query that reads the same: a value has \"-<key>=\" inside, or " <>
              "a key other characters than letters, digits and _. Keys: " <>
              Enum.map_join(pairs, ", ", &elem(&1, 0))
    end

    string
  end

  @doc false
  # Two decimals are the way money is written, and what arithmetic leaves behind them
  # (59.970000000000006) is noise. More of a difference than noise is data.
  def stringify_value(val) when is_float(val) and abs(val) < 1.0e15 do
    money = :erlang.float_to_binary(val, decimals: 2)

    if abs(String.to_float(money) - val) <= abs(val) * 1.0e-12,
      do: money,
      else: :erlang.float_to_binary(val, [:short])
  end

  def stringify_value(val) when is_float(val), do: :erlang.float_to_binary(val, [:short])

  def stringify_value(val), do: val

  @doc """
  Get a value from a map, falling back to `default` if the key is missing **or** `nil`.

  Unlike `Map.get/3`, this also replaces explicit `nil` values with the default.
  """
  @spec get_and_avoid_nil(map(), atom(), term()) :: term()
  def get_and_avoid_nil(map, key, default) do
    case Map.get(map, key, default) do
      nil -> default
      val -> val
    end
  end

  @doc """
  Recursively convert string keys to atoms and structs to plain maps.

  Used internally to normalize Telegram API responses and TDLib JSON before processing.

  > #### Not for data from outside {: .warning}
  >
  > Every key becomes an atom, and atoms are never freed. Only for data whose keys come
  > from a fixed set, like the ones of Telegram: a stranger's JSON (a webhook, an HTTP
  > request) can fill the atom table and bring the VM down.
  """
  @spec strip(map() | struct() | list() | term()) :: map() | list() | term()
  def strip(map) when is_non_struct_map(map) do
    Enum.reduce(map, %{}, fn {k, v}, acc ->
      if is_atom(k),
        do: Map.put(acc, k, strip(v)),
        else: Map.put(acc, String.to_atom(k), strip(v))
    end)
  end

  def strip(map) when is_struct(map) do
    map
    |> Map.from_struct()
    |> Enum.reduce(%{}, fn {k, v}, acc ->
      Map.put(acc, k, strip(v))
    end)
  end

  def strip(list) when is_list(list) do
    Enum.map(list, &strip/1)
  end

  def strip(value) do
    value
  end

  @doc """
  Format a number with thousands separators (space-separated groups).

  ## Examples

      iex> Sexy.Utils.fiat_chunk(1234567, 0)
      "1 234 567"

      iex> Sexy.Utils.fiat_chunk(1234.5, 2)
      "1 234.50"
  """
  @spec fiat_chunk(number(), non_neg_integer()) :: String.t()
  def fiat_chunk(val, _dec) when is_integer(val) do
    format_integer_part(Integer.to_string(val))
  end

  def fiat_chunk(float, 0) do
    float
    |> :erlang.float_to_binary(decimals: 0)
    |> format_integer_part()
  end

  def fiat_chunk(float, dec) do
    str = :erlang.float_to_binary(float, decimals: dec)
    [int_part, dec_part] = String.split(str, ".")
    format_integer_part(int_part) <> "." <> dec_part
  end

  # Strip the sign before chunking so "-123456" formats as "-123 456",
  # not "- 123 456" (the reversed "-" used to land in its own chunk).
  defp format_integer_part("-" <> str), do: "-" <> format_integer_part(str)

  defp format_integer_part(str) do
    str
    |> String.to_charlist()
    |> Enum.reverse()
    |> Enum.chunk_every(3)
    |> join_chunks()
  end

  defp join_chunks(chunks) do
    chunks
    |> Enum.reverse()
    |> Enum.map_join(" ", fn chunk -> chunk |> Enum.reverse() |> List.to_string() end)
  end

  @doc false
  @spec titlecase_once(String.t()) :: String.t()
  def titlecase_once(str) do
    first = String.first(str)
    String.replace_prefix(str, first, String.upcase(first))
  end

  @doc """
  Compress a UUID string into a short Base62 representation.

  ## Example

      iex> Sexy.Utils.stringify_uuid("550e8400-e29b-41d4-a716-446655440000")
      "2aUyqjCzEIiEcYMKj7TZtw"
  """
  @spec stringify_uuid(String.t()) :: String.t()
  def stringify_uuid(uuid) when is_binary(uuid) do
    uuid
    |> String.replace("-", "")
    |> Base.decode16!(case: :lower)
    |> :binary.decode_unsigned()
    |> to_base62()
  end

  @doc """
  Expand a Base62-compressed UUID back to the standard `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx` format.

  ## Example

      iex> Sexy.Utils.normalize_uuid("2aUyqjCzEIiEcYMKj7TZtw")
      "550e8400-e29b-41d4-a716-446655440000"
  """
  @spec normalize_uuid(String.t()) :: String.t()
  def normalize_uuid(compact) when is_binary(compact) and compact != "" do
    compact
    |> from_base62()
    |> :binary.encode_unsigned()
    |> Base.encode16(case: :lower)
    |> String.pad_leading(32, "0")
    |> String.replace(~r/^(.{8})(.{4})(.{4})(.{4})(.{12})$/, "\\1-\\2-\\3-\\4-\\5")
  end

  # Buttons that are already in chats carry these strings: neither the characters nor their
  # order may change.
  @base62 ~c"0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"

  defp to_base62(number) do
    for digit <- Integer.digits(number, 62), into: "", do: <<Enum.at(@base62, digit)>>
  end

  defp from_base62(text) do
    text
    |> :binary.bin_to_list()
    |> Enum.map(&base62_value/1)
    |> Integer.undigits(62)
  end

  defp base62_value(char) do
    Enum.find_index(@base62, &(&1 == char)) ||
      raise ArgumentError, "not a compressed UUID, it has the character #{inspect(<<char>>)}"
  end
end
