defmodule Sexy.TDL do
  @moduledoc """
  TDLib integration for Elixir — manage userbot sessions via a `tdlib_json_cli` binary.

  ## Setup

  Add to your supervision tree:

      children = [Sexy.TDL]

  The `tdlib_json_cli` binary is downloaded automatically for your platform
  on first start (pinned + checksum-verified via `priv/tdlib/manifest.json`;
  see `Sexy.TDL.Binary`). To use your own build instead, set
  `config :sexy, tdlib_binary: "/path/to/tdlib_json_cli"` — that path is then
  used as-is. Prefetch in CI/Dockerfile with `mix sexy.tdl.install`.

  ## Opening sessions

      config = %{Sexy.TDL.default_config() |
        api_id: "12345",
        api_hash: "abc123",
        database_directory: "/var/lib/my_app/tdlib/my_account"
      }

      {:ok, _pid} = Sexy.TDL.open("my_account", config, app_pid: self())

  TDLib then says what it needs for the login, the phone number first. The TDLib Quick Start
  guide goes on from here.

  ## Receiving events

  All TDLib events are sent as messages to the `app_pid` process:

      def handle_info({:recv, %Sexy.TDL.Object.UpdateNewMessage{} = msg}, state) do
        # Handle new message
        {:noreply, state}
      end

      def handle_info({:recv, _other}, state), do: {:noreply, state}

      def handle_info({:system_event, :port_exited, status}, state) do
        Logger.error("TDLib port exited: \#{status}")
        {:noreply, state}
      end

  ## Sending commands

      # Using auto-generated Method structs
      Sexy.TDL.transmit("my_account", %Sexy.TDL.Method.GetMe{})

      Sexy.TDL.transmit("my_account", %Sexy.TDL.Method.SendMessage{
        chat_id: 123456,
        input_message_content: %Sexy.TDL.Object.InputMessageText{
          text: %Sexy.TDL.Object.FormattedText{text: "Hello!"}
        }
      })

      # Or using plain maps
      Sexy.TDL.transmit("my_account", %{"@type" => "getMe"})

  ## Supervision tree

      Sexy.TDL (Supervisor)
        ├── Registry (ETS session storage)
        ├── Workers (Elixir Registry for client worker discovery)
        └── AccountVisor (DynamicSupervisor)
              └── Riser per session (one_for_all)
                    ├── Handler (JSON → Elixir structs)
                    ├── Backend (Port to tdlib_json_cli)
                    └── ...your extra children

  ## Worker discovery

  Client workers register themselves via `Sexy.TDL.Registry.register_worker/2`
  (backed by Elixir `Registry`). Workers auto-unregister when they die.

      # In worker init:
      Sexy.TDL.Registry.register_worker(session_name, :sorter)

      # Lookup:
      Sexy.TDL.Registry.get_worker(session_name, :sorter)

      # List all workers for a session:
      Sexy.TDL.Registry.list_workers(session_name)

  ## Auto-generated types

  Sexy targets **TDLib 1.8.66** and ships **3380 structs** generated from its
  schema (`priv/tdlib/manifest.json` pins the exact version and commit):

    * `Sexy.TDL.Method.*` — 1010 API methods
    * `Sexy.TDL.Object.*` — 2370 response/event types

  Regenerate for a different TDLib version:

      mix sexy.tdl.generate_types /path/to/td_api.tl
  """

  use Supervisor

  require Logger

  alias Sexy.TDL.{Backend, Registry, Riser}
  alias Sexy.Utils

  @doc """
  Default TDLib parameters, for `open/3`.

  Set `:api_id`, `:api_hash` and `:database_directory`, a folder of this account alone. The
  account's login lives there, and without it somebody has to log in again: take a folder
  that stays, not one under `/tmp`, and in a container one on a volume. There is no default.
  Name it by its whole path: TDLib takes `~` for a name, and a relative path begins where the
  app was started. `:database_encryption_key` encrypts the database.
  """
  @spec default_config() :: struct()
  def default_config do
    %Sexy.TDL.Method.SetTdlibParameters{
      database_encryption_key: nil,
      use_test_dc: false,
      database_directory: nil,
      files_directory: "",
      use_file_database: true,
      use_chat_info_database: true,
      use_message_database: true,
      use_secret_chats: false,
      api_id: "0",
      api_hash: "0",
      system_language_code: "en",
      device_model: "Unknown",
      system_version: "Unknown",
      application_version: "Unknown"
    }
  end

  @doc """
  Open a new TDLib session.

  This starts TDLib and sends it `config`, its parameters: `default_config/0` with yours in
  it. An account that is logged in goes on from there, a new one is asked for its phone
  number, see the TDLib Quick Start guide. If TDLib dies and is started again, it gets
  `config` again.

  If TDLib refuses the parameters (a wrong `api_id`, the wrong key of the database), the
  reason is logged as an error, and the app gets `AuthorizationStateWaitTdlibParameters`:
  it may send others with `transmit/2`.

  Options:
    - `:app_pid` — process receiving events (required), see also `attach/2`
    - `:proxy` — path to a proxychains4 config file; the binary is then
      wrapped in `proxychains4 -f <path>` (default: `false` — no proxy)
    - `:children` — extra child specs for the Riser supervisor. TDLib gets its parameters
      after they have started
    - `:login` — `:manual` if the app sends the parameters itself, once TDLib asks with
      `AuthorizationStateWaitTdlibParameters`. For an app that has to do something before
      that, or that receives the events in a process which isn't there yet. `config` is only
      kept then (default: `:auto`)

  Any other option raises `ArgumentError`, and so do parameters without a
  `:database_directory`: here, or in `transmit/2` if the app sends them. One under `/tmp` is
  a warning in the log.

  TDLib's log is off; the TDLib Reference guide says how to turn it on.

  Returns `{:error, {:already_started, pid}}` if a session with this name is
  already running, and `{:error, reason}` if the tdlib port can't be opened
  (wrong `:tdlib_binary` path, etc.).

  The returned pid is the session. Monitor it to learn that the session is gone for
  good: a crash or an exit of TDLib is repaired inside, and only a session that keeps
  failing dies, the `:app_pid` among its `:children` with it. After `close/1` the
  monitor's reason is `{:shutdown, :closed}`.
  """
  @spec open(
          session_name :: String.t(),
          config :: map(),
          app_pid: pid(),
          proxy: String.t() | false,
          login: :auto | :manual,
          children: [Supervisor.child_spec() | {module(), term()} | module()]
        ) ::
          {:ok, pid()} | {:error, {:already_started, pid()} | term()}
  def open(session_name, config, opts \\ []) do
    opts =
      opts
      |> refuse_encryption_key()
      |> Keyword.validate!([:app_pid, proxy: false, login: :auto, children: []])

    app_pid = Keyword.fetch!(opts, :app_pid)

    # Process.alive?/1 and the monitors know this node's processes only.
    unless is_pid(app_pid) and node(app_pid) == node() do
      raise ArgumentError, ":app_pid must be a pid of this node, got: #{inspect(app_pid)}"
    end

    check_login(session_name, opts[:login], config)
    entry = %Registry{config: config, login: opts[:login], app_pid: app_pid}

    case DynamicSupervisor.start_child(
           Sexy.TDL.AccountVisor,
           {Riser, {session_name, entry, opts[:proxy], opts[:children]}}
         ) do
      {:ok, pid} ->
        {:ok, pid}

      {:error, reason} ->
        Registry.drop_dead(session_name)
        {:error, reason}
    end
  end

  # The config may be anything then. The app sends the parameters, see check_parameters/1.
  defp check_login(_session_name, :manual, _config), do: :ok

  defp check_login(session_name, :auto, config) do
    parameters = if is_map(config), do: Utils.strip(config)

    if parameters[:"@type"] != "setTdlibParameters" do
      raise ArgumentError,
            "Sexy.TDL.open/3 sends the config to TDLib, so it has to be the parameters: " <>
              "%{Sexy.TDL.default_config() | api_id: ..., api_hash: ..., database_directory: ...}. " <>
              "If your app sends them itself, open the session with login: :manual"
    end

    check_folder(session_name, parameters[:database_directory])
  end

  defp check_login(_session_name, other, _config) do
    raise ArgumentError, ":login must be :auto or :manual, got: #{inspect(other)}"
  end

  # TDLib itself takes the directory in which the app was started, without a word.
  defp check_folder(session_name, folder) do
    cond do
      folder == nil or (is_binary(folder) and String.trim(folder) == "") ->
        raise ArgumentError,
              "TDLib's parameters need a :database_directory: a folder of this account alone that " <>
                "stays, because its login lives there. An account that is logged in already has it " <>
                "in /tmp/tdlib, the default up to 0.15, or in the directory the app was started in, " <>
                "if the folder was empty. Stop the app, move it to a place outside of /tmp and name " <>
                "that here, and the account stays logged in"

      # Sexy's own guides named one there up to 0.13.
      is_binary(folder) and String.starts_with?(Path.absname(folder), "/tmp/") ->
        Logger.warning(
          "#{session_name}: the login of this account is in #{folder}, and systems clean /tmp up. " <>
            "Stop the app, move the folder to a place that stays and name that as " <>
            ":database_directory, and the account stays logged in"
        )

      true ->
        :ok
    end
  end

  # Every request goes through here, so the parameters that the app sends itself do too.
  defp check_parameters(session_name, json) do
    with true <- String.contains?(json, "setTdlibParameters"),
         {:ok, %{"@type" => "setTdlibParameters"} = parameters} <- Jason.decode(json),
         do: check_folder(session_name, parameters["database_directory"])
  end

  # It was stored and never used: the database stayed unencrypted. It can't start
  # working now, a database made without a key doesn't open with one.
  defp refuse_encryption_key(opts) do
    if Keyword.has_key?(opts, :encryption_key) do
      raise ArgumentError,
            "Sexy.TDL.open/3 has no :encryption_key, set :database_encryption_key in the config. " <>
              "The option never did anything: a database opened with it is not encrypted, " <>
              "and won't open with a key"
    end

    opts
  end

  @doc """
  Make `pid` the receiver of a running session's events, in place of `:app_pid`.

  For a process that comes back after a crash: its session went on without it, so
  `open/3` answers `{:error, {:already_started, _}}`. What came in between is lost
  (a warning in the log says so). Ask TDLib where it stands with
  its method `getAuthorizationState`.

      with {:error, {:already_started, _pid}} <- Sexy.TDL.open(name, config, app_pid: self()),
           do: Sexy.TDL.attach(name)

  Answers `{:error, :not_found}` for a session that is being closed, too.
  """
  @spec attach(String.t(), pid()) :: :ok | {:error, :not_found}
  def attach(session_name, pid \\ self()) when is_pid(pid) and node(pid) == node() do
    if Registry.update_if(session_name, {:closing, false}, app_pid: pid),
      do: :ok,
      else: {:error, :not_found}
  end

  @doc """
  Close the session: stop all its processes and TDLib itself.

  Returns once TDLib has closed its database and its OS process is gone, so the
  database directory may be moved, and opened again, right away. That takes about a
  second. A TDLib that hasn't left after 10 seconds is killed, with a warning in the
  log.

  TDLib's own "closed" update is not passed on for a session closed this way.
  """
  @spec close(String.t()) :: :ok | {:error, :not_found}
  def close(session_name) do
    case Registry.get(session_name, :supervisor_pid) do
      pid when is_pid(pid) ->
        Registry.update_if(session_name, {:supervisor_pid, pid}, closing: true)
        %{backend_pid: backend, tdlib_pid: os_pid} = Registry.get(session_name) || %Registry{}
        ref = is_pid(backend) && Process.monitor(backend)
        result = stop_session(pid)
        if ref, do: Backend.gone(ref, session_name, os_pid)
        Registry.drop_dead(session_name)
        result

      _ ->
        {:error, :not_found}
    end
  end

  # Not DynamicSupervisor.terminate_child/2: the AccountVisor would wait for one
  # session at a time and open no other meanwhile. A Riser is :temporary, nothing
  # brings it back.
  defp stop_session(pid) do
    Supervisor.stop(pid, {:shutdown, :closed})
  catch
    :exit, {:noproc, _} -> {:error, :not_found}
    # It died of something else before we got to it. Gone all the same.
    :exit, _ -> :ok
  end

  @doc """
  Close all the sessions side by side, within `timeout` milliseconds.

  Returns how many are closed and the names of those that didn't make it in time;
  these go on closing. For an app that stops its sessions before the rest of its
  processes:

      %{closed: 75, left: []} = Sexy.TDL.close_all(15_000)
  """
  @spec close_all(timeout()) :: %{closed: non_neg_integer(), left: [String.t()]}
  def close_all(timeout) do
    names = for {name, _entry} <- Registry.list(), do: name

    left =
      names
      |> Task.async_stream(&close/1,
        max_concurrency: max(length(names), 1),
        timeout: timeout,
        on_timeout: :kill_task
      )
      |> Enum.zip(names)
      |> Enum.flat_map(fn
        {{:ok, _}, _name} -> []
        {{:exit, :timeout}, name} -> [name]
      end)

    %{closed: length(names) - length(left), left: left}
  end

  @doc """
  Send a TDLib command over the session. Accepts maps or pre-encoded JSON strings.

  Returns `:ok` when the command was written to the tdlib port,
  `{:error, :no_backend}` when the session has no live backend, or
  `{:error, :no_port}` when the port just died (the session is restarting).

  TDLib's parameters without a `database_directory` raise `ArgumentError`, see
  `default_config/0`.
  """
  @spec transmit(String.t(), map() | String.t()) :: :ok | {:error, :no_backend | :no_port}
  def transmit(session_name, msg) when is_map(msg) do
    stripped = Utils.strip(msg)

    transmit(session_name, Utils.to_json!(stripped, stripped[:"@type"]))
  end

  def transmit(session_name, json) when is_binary(json) do
    check_parameters(session_name, json)

    case Registry.get(session_name, :backend_pid) do
      pid when is_pid(pid) ->
        try do
          GenServer.call(pid, {:transmit, json})
        catch
          # The registry entry can briefly hold a dead pid during a restart —
          # same condition as a missing pid, same answer.
          :exit, {:noproc, _} ->
            {:error, :no_backend}

          # Timeout (tdlib stopped reading) or backend death mid-call: the exit
          # reason carries the request — plain-text passwords included — into
          # the caller's crash report. Same exit, payload replaced.
          :exit, {reason, {GenServer, :call, [server, request, timeout]}} ->
            redacted = {reason, {GenServer, :call, [server, Backend.redact(request), timeout]}}
            :erlang.raise(:exit, redacted, __STACKTRACE__)
        end

      _ ->
        {:error, :no_backend}
    end
  end

  # Supervisor

  def start_link(opts \\ []) do
    Supervisor.start_link(__MODULE__, opts, name: __MODULE__)
  end

  @impl true
  def init(_opts) do
    # Fail at application start, not at the first open() hours later: a
    # missing binary must surface at deploy time. No-op (and offline) when
    # the binary is configured or already cached.
    case Sexy.TDL.Binary.ensure_installed() do
      :ok -> :ok
      {:error, message} -> raise "Sexy.TDL: #{message}"
    end

    children = [
      Registry,
      {Elixir.Registry, keys: :unique, name: Sexy.TDL.Workers},
      {DynamicSupervisor, name: Sexy.TDL.AccountVisor, strategy: :one_for_one}
    ]

    # rest_for_one: everything below depends on the Registry's ETS table.
    # If the Registry crashes, sessions restart into a consistent empty state
    # instead of running as zombies against an empty table.
    Supervisor.init(children, strategy: :rest_for_one)
  end
end
