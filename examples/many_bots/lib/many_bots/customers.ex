defmodule ManyBots.Customers do
  @moduledoc "The bots of the customers: connect one, let it go, open all of them at a start."
  import Ecto.Query

  alias ManyBots.{CustomerBot, Repo}

  def get(id), do: Repo.get(CustomerBot, id)
  def of(owner_id), do: Repo.all(from b in CustomerBot, where: b.owner_id == ^owner_id)

  def open_all, do: Enum.each(Repo.all(CustomerBot), &open/1)

  def connect(owner_id, token) do
    case Integer.parse(token) do
      {id, ":" <> _} -> add(%{id: id, token: token, owner_id: owner_id})
      _ -> {:error, "this is not a token"}
    end
  end

  @doc "Only the owner can do this: the id comes from a button, so from outside."
  def disconnect(owner_id, id) do
    if Repo.exists?(from b in CustomerBot, where: b.id == ^id and b.owner_id == ^owner_id),
      do: remove(id)
  end

  # The row comes first. People may have written to this bot while it didn't run, and that
  # arrives in the moment it opens. The log shows the values of a query, and one is the token.
  defp add(bot) do
    case Repo.insert_all(CustomerBot, [bot], on_conflict: :nothing, log: false) do
      {1, _} -> try_token(bot)
      {0, _} -> {:error, "this bot is connected already"}
    end
  end

  # Is it a good token? Telegram knows.
  defp try_token(bot) do
    with {:ok, id} <- open(bot),
         %{ok: true, result: %{username: username}} <-
           Sexy.Bot.with_bot(id, &Sexy.Bot.get_me/0) do
      Repo.update_all(from(b in CustomerBot, where: b.id == ^id), set: [username: username])
      {:ok, username}
    else
      %{ok: false, description: why} ->
        remove(bot.id)
        {:error, why}

      {:error, {:already_started, _pid}} ->
        remove(bot.id)
        {:error, "this bot runs already"}
    end
  end

  defp open(bot) do
    Sexy.Bot.open(
      [name: bot.id, token: bot.token, session: ManyBots.Feedback] ++
        Application.get_env(:many_bots, :bot_options, [])
    )
  end

  # The bot goes first: its handlers finish, and they need the row.
  defp remove(id) do
    Sexy.Bot.close(id)
    Repo.delete_all(from b in CustomerBot, where: b.id == ^id)
  end
end
