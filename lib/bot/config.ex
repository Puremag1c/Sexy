defmodule Sexy.Bot.Config do
  @moduledoc false
  # What belongs to one bot, and how the processes that work for it find that: its address,
  # its session and the table of its updates in work (Sexy.Bot.Updates).
  #
  # The name of the bot stands in the dictionary of the process. With it, everything is in
  # Sexy.Bot.Registry, and goes with the bot. The bot without a name, the only one of its
  # app, has it in :persistent_term, and its processes are named by their modules.
  #
  # The bot's supervisor puts it there, keep/1. So it is there before the first of these
  # processes starts and for as long as the bot runs, whichever of them ends. Once the
  # supervisor has ended, in whatever way, it is good for nothing: a stopped bot must not keep
  # sending with a stale token. This process is the first child and the last to stop: it says
  # what becomes of the updates.
  #
  use GenServer

  alias Sexy.Bot.Updates

  require Logger

  @telegram "https://api.telegram.org"
  @registry Sexy.Bot.Registry
  @bot {Sexy.Bot, :name}
  @kept {Sexy.Bot, :kept}

  def start_link(opts) do
    started = GenServer.start_link(__MODULE__, opts, name: process(opts[:name], __MODULE__))

    # The bot's supervisor runs this, and the table of the updates is its own. If it is killed,
    # the table goes to the process that was started here, which has the last word: terminate/2.
    with {:ok, pid} <- started,
         %{updates: table} <- opts[:kept],
         do: :ets.setopts(table, {:heir, pid, nil})

    started
  end

  @impl true
  def init(opts) do
    Process.flag(:trap_exit, true)
    work_for(opts[:name])

    # One that is started by itself keeps everything itself.
    if forgotten?(opts[:name], opts[:supervisor]),
      do: {:stop, {:shutdown, :forgotten}},
      else: {:ok, opts[:kept] || keep(opts)}
  end

  # The supervisor has taken the name of the bot a moment ago. If the registry has failed
  # since, the name is gone and never comes back, and nothing else would say so: what is put
  # into the registry after its failure finds each other. This process stands there by now,
  # under its own name, so a failure from here on reaches it: handle_info/2.
  defp forgotten?(name, supervisor),
    do: name != nil and supervisor != nil and whereis(name) != supervisor

  @doc """
  Makes what belongs to the bot and puts it where `get/1` finds it, for as long as the calling
  process lives. Returns what the parts of the bot are to have without looking for it.
  """
  def keep(opts) do
    token = opts |> Keyword.fetch!(:token) |> reveal()
    server = opts |> Keyword.get(:api_url, @telegram) |> String.trim_trailing("/")

    # Before the api_url: no Bot API call can run without its HTTP profile.
    :ok = Sexy.HTTP.start_profile()

    values = %{
      api_url: "#{server}/bot#{token}",
      file_url: "#{server}/file/bot#{token}",
      session: Keyword.fetch!(opts, :session),
      offset_ref: offset_ref(id(token), opts[:webhook]),
      webhook: webhook(opts[:webhook], token)
    }

    # Those that the parts of the bot have already, if a release is upgraded while it runs: the
    # supervisor is asked for its children once more then.
    kept = Process.get(@kept) || %{updates: Updates.new(), offset_ref: values.offset_ref}
    Process.put(@kept, kept)
    put(opts[:name], Map.merge(values, kept))
    kept
  end

  # This process is linked to nothing but its supervisor and, through its own name, to the
  # part of the registry that holds the names. That one has failed.
  #
  # Only a process itself can put its name there again, so the bot ends as a whole: this
  # process is the one that the bot's supervisor ends with (Sexy.Bot.init/1). Whoever has
  # started the bot starts it anew: its supervisor, or Sexy.Bots.Watcher, which tells by
  # registry/0 that this is what has happened.
  @impl true
  def handle_info({:EXIT, _registry, _reason}, state) do
    Logger.error(
      "#{tag("Sexy.Bot")} | the registry of the names has failed and has forgotten the bot. " <>
        "It ends, and is started anew"
    )

    {:stop, {:shutdown, :forgotten}, state}
  end

  def handle_info(message, state) do
    Logger.debug("Sexy.Bot.Config ignored message: #{inspect(message)}")
    {:noreply, state}
  end

  @doc """
  The parts of the registry of the names, once all of them run. They are others after it
  has failed, and by that a bot is known to have been forgotten, whatever has ended it.
  From then on a bot can take its name again, too: that is a matter of microseconds, but
  whoever starts a bot anew does so at once. `:stopped` if the app :sexy has stopped.
  """
  def registry do
    cond do
      parts = running_parts() ->
        parts

      Process.whereis(Sexy.Supervisor) == nil ->
        :stopped

      true ->
        Process.sleep(5)
        registry()
    end
  end

  defp running_parts do
    parts = for {_, pid, _, _} <- Supervisor.which_children(@registry), do: pid
    if Enum.all?(parts, &(is_pid(&1) and Process.alive?(&1))), do: parts
  catch
    # All of the registry is being started anew.
    :exit, _ -> nil
  end

  # The bot stops, or its supervisor was killed.
  @impl true
  def terminate(reason, state)
      when reason in [:normal, :shutdown, :killed] or elem(reason, 0) == :shutdown do
    # Here and not in the Poller, which may have crashed: this is the last to stop.
    Updates.ended(state.updates, state.offset_ref)
  end

  # This process alone has failed. As a rule the bot goes on, and the next Config finds all as
  # it is.
  def terminate(_reason, _state), do: :ok

  defp put(nil, values), do: :persistent_term.put({Sexy.Bot, :config}, [{self(), values}])
  defp put(name, values), do: {:ok, _} = Registry.register(@registry, {name, :config}, values)

  # Whoever has the secret can speak for Telegram. So it is made with a key that only the app
  # has: the token alone may be known to others, as to the customer whose bot it is. It is the
  # same at every start, so nobody has to keep it, and Telegram's requests from before are
  # still good.
  defp webhook(url, token) when is_binary(url) do
    secret = :crypto.mac(:hmac, :sha256, webhook_key!(), "Sexy.Bot.Webhook" <> token)
    {url, Base.url_encode64(secret, padding: false)}
  end

  defp webhook(_none, _token), do: nil

  @doc "The key of the app for the secrets of its webhooks. Raises without one, or with a weak one."
  def webhook_key! do
    key = Application.get_env(:sexy, :webhook_secret)

    if is_binary(key) and byte_size(String.trim(key)) >= 32 do
      key
    else
      # Not the value: it may be a real one, cut short.
      raise ArgumentError,
            "Sexy.Bot | a bot with a webhook needs a key of your app, by which Telegram's requests are " <>
              "told from forged ones, at least 32 characters. In config/runtime.exs: " <>
              "config :sexy, webhook_secret: System.get_env(\"WEBHOOK_SECRET\"). " <>
              "Make one with `mix phx.gen.secret` or `openssl rand -hex 32`. " <>
              if(key in [nil, ""],
                do: "There is none",
                else: "The one that is set is no such key"
              )
    end
  end

  @doc """
  From here on the bot is found by the secret of its webhook, for as long as the calling
  process lives. That is the Keeper, the last to start and the first to stop: a bot that is
  found has all it needs.
  """
  def answer_to_secret do
    {_url, secret} = get(:webhook)
    {:ok, _} = Registry.register(@registry, by_secret_key(secret), current())
    :ok
  end

  @doc "The name of the bot whose webhook has this secret, and the pid, another at each start."
  def by_secret(secret) do
    # The registry learns that a process has ended a moment after everybody else.
    with [{pid, name}] <- Registry.lookup(@registry, by_secret_key(secret)),
         true <- Process.alive?(pid) do
      {:ok, name, pid}
    else
      _ -> :error
    end
  end

  # Hashed: how long the search takes says nothing about how much of a guess is right.
  defp by_secret_key(secret), do: {:secret, :crypto.hash(:sha256, secret)}

  # With a webhook Telegram may hold an older update than the last that has come. Polling
  # from there would confirm it unseen.
  defp offset_ref(_id, url) when is_binary(url), do: :atomics.new(1, signed: true)
  defp offset_ref(id, _none), do: offset_ref(id)

  # Outlives the bot, for one that ends and is started again in the same VM. So it has nothing
  # that is true only together with the table: Updates.confirmed/2. By the number of the bot:
  # under the same name another one would go on from the place of the first, and confirm
  # updates that nobody has seen.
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

  @doc """
  This process is a part of the bot, and has the table of its updates from the bot's supervisor.

  Not by the name: a part may outlive its bot for a moment, and by then the name may be that of
  the next bot. What it did in the table of that one would count there: updates that nobody has
  handled would be confirmed, or none would be handled any more.
  """
  def part_of(opts) do
    Process.put(@kept, opts[:kept] || %{})
    work_for(opts[:bot])
  end

  def work_for(name, fun) do
    previous = work_for(name)

    try do
      fun.()
    after
      work_for(previous)
    end
  end

  @doc """
  Does the bot of this part still run? A part may outlive it for a moment: the bot was killed, or
  the registry has forgotten it. Its handlers then find neither its session nor its address, or
  those of the next bot.
  """
  def runs?, do: find(current(), :updates) == {:ok, get(:updates)}

  @doc "What belongs to the bot this process works for. Raises if it isn't running."
  def get(key) do
    with :error <- Map.fetch(Process.get(@kept, %{}), key),
         :error <- find(current(), key) do
      raise ArgumentError, not_running(current())
    else
      {:ok, value} -> value
    end
  end

  # The test of an app may have put a value there itself: UPGRADING.md.
  defp find(nil, key) do
    case :persistent_term.get({Sexy.Bot, key}, nil) do
      nil -> find_in(:persistent_term.get({Sexy.Bot, :config}, []), key)
      value -> {:ok, value}
    end
  end

  defp find(name, key), do: find_in(Registry.lookup(@registry, {name, :config}), key)

  # Good for as long as the process lives that has put it there. The registry learns a moment
  # later than everybody else that it has ended, and :persistent_term never does.
  defp find_in([{pid, values}], key),
    do: if(Process.alive?(pid), do: Map.fetch(values, key), else: :error)

  defp find_in([], _key), do: :error

  def not_running(name) do
    case {name, names()} do
      {nil, []} ->
        "Sexy.Bot isn't running"

      {nil, names} ->
        "Sexy.Bot | which bot? Outside of a handler name it: Sexy.Bot.with_bot(name, fn -> " <>
          "... end). A Task is outside too. Running: #{inspect(names, limit: 10)}"

      {name, names} ->
        # It has its name first, and all the rest a moment later.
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
  def conceal(token) when is_function(token, 0), do: token
  def conceal(token), do: fn -> token end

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
