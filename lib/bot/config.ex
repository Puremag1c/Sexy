defmodule Sexy.Bot.Config do
  @moduledoc false
  # What belongs to one bot, and how the processes that work for it find that: its address,
  # its session and the table of its updates in work (Sexy.Bot.Updates).
  #
  # The name of the bot stands in the dictionary of the process. With it, everything is in
  # Sexy.Bot.Registry, and goes with the bot. The bot without a name, the only one of its
  # app, has it in :persistent_term, and its processes are named by their modules.
  #
  # Being the supervisor's first child, this process guarantees that all of it exists before
  # the Poller starts and is gone when the bot has stopped: a stopped bot must not keep
  # sending with a stale token.
  use GenServer

  alias Sexy.Bot.Updates

  @telegram "https://api.telegram.org"
  @registry Sexy.Bot.Registry
  @bot {Sexy.Bot, :name}
  @keys [:api_url, :file_url, :session, :offset_ref, :updates]

  def start_link(opts),
    do: GenServer.start_link(__MODULE__, opts, name: process(opts[:name], __MODULE__))

  @impl true
  def init(opts) do
    Process.flag(:trap_exit, true)
    token = opts |> Keyword.fetch!(:token) |> reveal()
    server = opts |> Keyword.get(:api_url, @telegram) |> String.trim_trailing("/")
    work_for(opts[:name])

    # Before the api_url: no Bot API call can run without its HTTP profile.
    :ok = Sexy.HTTP.start_profile()

    put(%{
      api_url: "#{server}/bot#{token}",
      file_url: "#{server}/file/bot#{token}",
      session: Keyword.fetch!(opts, :session),
      offset_ref: offset_ref(id(token)),
      updates: Updates.new(opts[:name])
    })

    {:ok, :ok}
  end

  @impl true
  def terminate(_reason, _state) do
    # Here and not in the Poller, which may have crashed: this is the last to stop.
    Updates.rewind()
    if current() == nil, do: for(key <- @keys, do: :persistent_term.erase({Sexy.Bot, key}))
  end

  defp put(values) do
    case current() do
      nil -> for {key, value} <- values, do: :persistent_term.put({Sexy.Bot, key}, value)
      name -> {:ok, _} = Registry.register(@registry, {name, :config}, values)
    end
  end

  # Outlives the bot, for one that is stopped and started in the same VM. By the number of
  # the bot: under the same name another one would go on from the place of the first, and
  # confirm updates that nobody has seen.
  defp offset_ref(id) do
    case Registry.meta(@registry, {:offset, id}) do
      {:ok, ref} ->
        ref

      :error ->
        ref = :atomics.new(1, signed: true)
        :ok = Registry.put_meta(@registry, {:offset, id}, ref)
        ref
    end
  end

  @doc "The bot this process works for. `nil` is the one without a name."
  def current, do: Process.get(@bot)

  def work_for(name), do: Process.put(@bot, name)

  def work_for(name, fun) do
    previous = work_for(name)

    try do
      fun.()
    after
      work_for(previous)
    end
  end

  @doc "What belongs to the bot this process works for. Raises if it isn't running."
  def get(key) do
    case find(current(), key) do
      {:ok, value} -> value
      :error -> raise ArgumentError, not_running(current())
    end
  end

  defp find(nil, key) do
    case :persistent_term.get({Sexy.Bot, key}, @registry) do
      @registry -> :error
      value -> {:ok, value}
    end
  end

  defp find(name, key) do
    case Registry.lookup(@registry, {name, :config}) do
      [{_pid, values}] -> Map.fetch(values, key)
      [] -> :error
    end
  end

  def not_running(name) do
    case {name, names()} do
      {nil, []} ->
        "Sexy.Bot isn't running"

      {nil, names} ->
        "Sexy.Bot | which bot? Outside of a handler name it: Sexy.Bot.with_bot(name, fn -> " <>
          "... end). A Task is outside too. Running: #{inspect(names, limit: 10)}"

      {name, names} ->
        # Its parts are gone for a moment when one of them has crashed.
        if name in names,
          do: "Sexy.Bot | the bot #{inspect(name)} is being started",
          else: unknown(name, names)
    end
  end

  defp unknown(name, names) do
    "Sexy.Bot | no bot #{inspect(name)} is running. Running: #{inspect(names, limit: 10)}"
  end

  @doc "The names of the bots that run."
  def names do
    for name <- Registry.select(@registry, [{{{:"$1", Sexy.Bot}, :_, :_}, [], [:"$1"]}]),
        whereis(name),
        do: name
  end

  def whereis(name), do: name |> process(Sexy.Bot) |> GenServer.whereis()

  @doc "The name of the process that does the work of `module` for the bot."
  def process(name \\ current(), module)
  def process(nil, module), do: module
  def process(name, module), do: {:via, Registry, {@registry, {name, module}}}

  @doc "Take the bot for this process, unless it runs already, under whatever name."
  def claim(token), do: Registry.register(@registry, {:id, id(token)}, nil)

  def claimed_by(token) do
    with [{pid, _}] <- Registry.lookup(@registry, {:id, id(token)}),
         true <- Process.alive?(pid) do
      pid
    else
      _ -> nil
    end
  end

  @doc "The number Telegram has given the bot. A new token of the same bot has it too."
  def id(token) do
    token = reveal(token)

    case Integer.parse(token) do
      {number, ":" <> _} -> number
      # A stand-in's. It may be anything, so not the token itself.
      _ -> :crypto.hash(:sha256, token)
    end
  end

  # Supervisors write the arguments of a child that has died into the log.
  def conceal(token) when is_binary(token), do: fn -> token end
  def conceal(token), do: token

  def reveal(token) when is_function(token, 0), do: token.()
  def reveal(token), do: token

  @doc "Who writes into the log, with the name of the bot if it has one."
  def tag(who) do
    case current() do
      nil -> who
      name -> "#{who} #{inspect(name)}"
    end
  end
end
