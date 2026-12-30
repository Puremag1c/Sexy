# For a new version of the Bot API: which fields of an update does Telegram's page have that
# lib/bot/webhook/fields.ex hasn't? They belong into its first list.
#
#     mix run scripts/webhook_fields.exs

:ok = Sexy.HTTP.start_profile()
{:ok, 200, page} = Sexy.HTTP.get("https://core.telegram.org/bots/api", [], 60_000)

text = fn html -> html |> String.replace(~r/<[^>]+>/, "") |> String.trim() end
words = fn text -> ~r/\b[A-Z]\w+/ |> Regex.scan(text) |> List.flatten() end

# A type has a table of its fields, or a list of the types that it may be.
types =
  for part <- page |> String.split("<h4>") |> tl(), into: %{} do
    [title, body] = String.split(part, "</h4>", parts: 2)
    [table | _] = Regex.run(~r{<table class="table">.*?</table>}s, body) || [""]

    if table =~ "<th>Field</th>" do
      rows = Regex.scan(~r{<tr>\s*<td>(.*?)</td>\s*<td>(.*?)</td>}s, table)
      fields = for [_, name, type] <- rows, do: {text.(name), words.(text.(type))}
      {text.(title), {Enum.map(fields, &elem(&1, 0)), Enum.flat_map(fields, &elem(&1, 1))}}
    else
      {text.(title),
       {[], ~r/<li><a href="#\w+">(\w+)/ |> Regex.scan(body) |> Enum.map(&List.last/1)}}
    end
  end

reach = fn reach, type, seen ->
  if type in seen or not is_map_key(types, type),
    do: seen,
    else: types[type] |> elem(1) |> Enum.reduce([type | seen], &reach.(reach, &1, &2))
end

names = reach.(reach, "Update", []) |> Enum.flat_map(&elem(types[&1], 0)) |> Enum.uniq()
if length(names) < 500, do: raise("only #{length(names)} names: the page has another form now")

[_, version] = Regex.run(~r/Bot API (\d+\.\d+)/, page)
IO.puts("Bot API #{version}, #{length(names)} fields that an update leads to")

case Enum.sort(names -- Sexy.Bot.Webhook.Fields.names()) do
  [] -> IO.puts("lib/bot/webhook/fields.ex has all of them")
  new -> IO.puts("lib/bot/webhook/fields.ex lacks: #{Enum.join(new, " ")}")
end
