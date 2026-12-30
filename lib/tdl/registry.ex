defmodule Sexy.TDL.Registry do
  @moduledoc """
  ETS-based session registry for TDLib sessions.

  Stores per-session metadata (pids, config) in a public ETS table
  with read concurrency enabled. Write operations go through the GenServer to
  ensure serialization.

  Started automatically by `Sexy.TDL` — not called directly.

  ## Stored fields

    * `:name` — session identifier
    * `:config` — TDLib configuration (`SetTdlibParameters` struct). `inspect/1` leaves it out:
      the keys of the account are in it
    * `:login` — who sends it to TDLib: `:auto` (Sexy) or `:manual` (the app)
    * `:supervisor_pid` — Riser supervisor pid
    * `:backend_pid` — Backend GenServer pid
    * `:port` — the pipe to TDLib, `nil` while there is none to write into
    * `:handler_pid` — Handler GenServer pid
    * `:app_pid` — target process for events
    * `:tdlib_pid` — OS pid of the tdlib process. A `:tdlib_binary` that is a
      wrapper script of yours must start the program with `exec`, or this is the
      script's pid
    * `:shell_pid` — the same pid
    * `:closing` — `true` once `Sexy.TDL.close/1` has begun

  ## Worker discovery

  Client workers (Sorter, Updater, Sender, etc.) register via `Sexy.TDL.Workers`
  (Elixir `Registry`). Use `register_worker/2`, `get_worker/2`, `list_workers/1`
  for discovery. Workers auto-unregister when they die — no stale PIDs.

  Reading works without `Sexy.TDL` running too, on a machine that holds no
  sessions for example: there are none, so the answer is `nil` or `[]`.
  """
  @doc false
  use GenServer

  require Logger

  # An exit has the arguments of the call in it, and this is one of them.
  @derive {Inspect, except: [:config]}
  defstruct [
    :name,
    :config,
    :login,
    :supervisor_pid,
    :backend_pid,
    :port,
    :handler_pid,
    :app_pid,
    :shell_pid,
    :tdlib_pid,
    closing: false
  ]

  @type t :: %__MODULE__{}

  @name __MODULE__

  @doc false
  def start_link(_) do
    GenServer.start_link(__MODULE__, :ok, name: @name)
  end

  @doc false
  def init(:ok) do
    table = :ets.new(@name, [:named_table, :set, :public, read_concurrency: true])
    {:ok, %{table: table, monitors: %{}}}
  end

  # Public API

  @doc false
  @spec set(String.t(), t()) :: true
  def set(session_name, %__MODULE__{} = struct) do
    GenServer.call(@name, {:set, session_name, struct})
  end

  @doc "What is known of a session, `nil` if there is none of this name."
  @spec get(String.t()) :: t() | nil
  def get(session_name) do
    case :ets.lookup(@name, session_name) do
      [{_key, value}] -> value
      [] -> nil
    end
  rescue
    # No table: Sexy.TDL isn't running, or stops this moment.
    ArgumentError -> nil
  end

  @doc "One field of it, `:supervisor_pid` for example."
  @spec get(String.t(), atom()) :: term() | nil
  def get(session_name, field) do
    case get(session_name) do
      nil -> nil
      struct -> Map.get(struct, field)
    end
  end

  @doc false
  @spec update(String.t(), keyword() | map()) :: true | false
  def update(session_name, change) do
    # Checked in the caller: struct/2 in the server would silently drop a
    # misspelled key (and raising there would crash the shared Registry).
    _ = struct!(__MODULE__, change)
    GenServer.call(@name, {:update, session_name, change})
  end

  @doc false
  # Only if `field` still holds `value`: the name may belong to another session by now.
  @spec update_if(String.t(), {atom(), term()}, keyword()) :: boolean()
  def update_if(session_name, {field, value}, change),
    do: call_if_there({:update_if, session_name, field, value, change}, false)

  @doc false
  @spec drop(String.t()) :: true
  def drop(session_name) do
    GenServer.call(@name, {:drop, session_name})
  end

  @doc false
  # For a session that has just stopped: its entry goes at once, not when the
  # Registry hears of it. One opened under the same name meanwhile stays.
  @spec drop_dead(String.t()) :: :ok
  def drop_dead(session_name), do: call_if_there({:drop_dead, session_name}, :ok)

  # Of a session on its way out. If all of Sexy.TDL stops this process may be the first to go,
  # and what it knows goes with it.
  defp call_if_there(request, otherwise) do
    GenServer.call(@name, request)
  catch
    :exit, {reason, _} when reason in [:noproc, :normal, :shutdown, :killed] -> otherwise
  end

  @doc "All the sessions, as `[{name, what is known of it}]`."
  @spec list() :: [{String.t(), t()}]
  def list do
    :ets.tab2list(@name)
  rescue
    ArgumentError -> []
  end

  # Worker discovery (delegates to Sexy.TDL.Workers registry)

  @doc """
  Register the calling process as a worker for the given session.

      # In your worker's init/1:
      Sexy.TDL.Registry.register_worker(session_name, :sorter)
  """
  @spec register_worker(String.t(), atom()) ::
          {:ok, pid()} | {:error, {:already_registered, pid()}}
  def register_worker(session_name, role) do
    Elixir.Registry.register(Sexy.TDL.Workers, {session_name, role}, nil)
  end

  @doc "Look up a worker PID by session and role. Returns `nil` if not found or dead."
  @spec get_worker(String.t(), atom()) :: pid() | nil
  def get_worker(session_name, role) do
    with true <- workers_running?(),
         [{pid, _}] <- Elixir.Registry.lookup(Sexy.TDL.Workers, {session_name, role}) do
      pid
    else
      _ -> nil
    end
  end

  @doc "List all registered workers for a session as `[{role, pid}]`."
  @spec list_workers(String.t()) :: [{atom(), pid()}]
  def list_workers(session_name) do
    if workers_running?() do
      Elixir.Registry.select(Sexy.TDL.Workers, [
        {{{session_name, :"$1"}, :"$2", :_}, [], [{{:"$1", :"$2"}}]}
      ])
    else
      []
    end
  end

  defp workers_running?, do: is_pid(Process.whereis(Sexy.TDL.Workers))

  # Server callbacks

  def handle_call({:set, key, value}, _from, state) do
    reply = :ets.insert(state.table, {key, value})
    {:reply, reply, monitor_supervisor(state, key, value.supervisor_pid)}
  end

  def handle_call({:update, session_name, change}, _from, state) do
    case :ets.lookup(state.table, session_name) do
      [{_key, struct}] ->
        new_struct = struct(struct, change)
        :ets.insert(state.table, {session_name, new_struct})

        {:reply, true, monitor_supervisor(state, session_name, change[:supervisor_pid])}

      [] ->
        {:reply, false, state}
    end
  end

  def handle_call({:update_if, key, field, value, change}, _from, state) do
    case :ets.lookup(state.table, key) do
      [{_key, %{^field => ^value} = struct}] ->
        {:reply, :ets.insert(state.table, {key, struct(struct, change)}), state}

      _ ->
        {:reply, false, state}
    end
  end

  def handle_call({:drop, key}, _from, state) do
    reply = :ets.delete(state.table, key)
    {:reply, reply, state}
  end

  def handle_call({:drop_dead, key}, _from, state) do
    with [{_key, %{supervisor_pid: pid}}] when is_pid(pid) <- :ets.lookup(state.table, key),
         false <- Process.alive?(pid) do
      :ets.delete(state.table, key)
    end

    {:reply, :ok, state}
  end

  def handle_info({:DOWN, ref, :process, pid, _reason}, state) do
    {name, monitors} = Map.pop(state.monitors, ref)

    # Drop only if the entry still belongs to the dead supervisor —
    # the session may have been re-opened in the meantime.
    with [{^name, %{supervisor_pid: ^pid}}] <- :ets.lookup(state.table, name) do
      :ets.delete(state.table, name)
    end

    {:noreply, %{state | monitors: monitors}}
  end

  def handle_info(msg, state) do
    Logger.debug("Sexy.TDL.Registry ignored message: #{inspect(msg)}")
    {:noreply, state}
  end

  # When a session's supervisor dies (a crash loop it gave up on), its entry is
  # dropped by itself: no stale pids accumulate.
  defp monitor_supervisor(state, session_name, pid) when is_pid(pid) do
    %{state | monitors: Map.put(state.monitors, Process.monitor(pid), session_name)}
  end

  defp monitor_supervisor(state, _session_name, _no_pid), do: state
end
