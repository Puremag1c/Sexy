defmodule Sexy.TDL.Riser do
  @moduledoc """
  Per-session supervisor for a TDLib account.

  Supervises `Sexy.TDL.Backend` and `Sexy.TDL.Handler` with a `:one_for_all` strategy
  (if one crashes, both restart). Additional child specs can be injected via the
  `:children` option in `Sexy.TDL.open/3`.

  Last of all, and again after every restart, it sends TDLib the parameters given to
  `open/3`, unless the app does that itself (`login: :manual`).

  Started automatically by `Sexy.TDL` via `DynamicSupervisor` — not called directly.

  Per-session resilience lives here: `:one_for_all` restarts the Backend/Handler
  pair up to 5 times in 30 seconds (e.g. when the tdlib binary dies). A session
  that keeps failing dies alone — `restart: :temporary` ensures it is never
  resurrected by the `AccountVisor`, so one broken account can't cascade into
  the others. Monitor the pid returned by `Sexy.TDL.open/3` to detect this.
  """
  @doc false
  use Supervisor, restart: :temporary

  alias Sexy.TDL.{Backend, Handler, Registry}

  require Logger

  @doc false
  # The name makes a session unique: of several starts at once OTP lets one
  # through and answers the others {:error, {:already_started, pid}}.
  def start_link({session_name, _entry, _proxy, _extra_children} = arg) do
    name = {:via, Elixir.Registry, {Sexy.TDL.Workers, {__MODULE__, session_name}}}
    Supervisor.start_link(__MODULE__, arg, name: name)
  end

  @impl true
  def init({session_name, entry, proxy, extra_children}) do
    # Only here, with the name taken: a start that lost it must not touch the
    # running session's entry.
    Registry.set(session_name, %{entry | name: session_name, supervisor_pid: self()})

    # Handler first: Backend starts TDLib, whose first lines need somebody to
    # go to. The very first update is the one an app logs in on.
    children =
      [
        {Handler, session_name},
        {Backend, {session_name, proxy}}
      ] ++ extra_children ++ [started(session_name)] ++ login(session_name, entry)

    Supervisor.init(children, strategy: :one_for_all, max_restarts: 5, max_seconds: 30)
  end

  # A step, not a process. The receiver may be one of the children: only now it has to live.
  defp started(session_name),
    do: %{id: {__MODULE__, :started}, start: {Handler, :watch_receiver, [session_name]}}

  # TDLib does nothing until it has its parameters, so nobody misses anything as long as
  # the children start.
  defp login(session_name, %{login: :auto}),
    do: [%{id: {__MODULE__, :login}, start: {__MODULE__, :send_parameters, [session_name]}}]

  defp login(_session_name, _entry), do: []

  @doc false
  # The Handler takes the answer. If TDLib has died meanwhile there is nobody to send to:
  # its exit restarts all of this.
  def send_parameters(session_name) do
    parameters = session_name |> Registry.get(:config) |> Sexy.Utils.strip()

    case Sexy.TDL.transmit(session_name, Map.put(parameters, :"@extra", "sexy_login")) do
      # It lives and takes nothing: without this the login would never go on.
      {:error, :timeout} = error ->
        Logger.error("#{session_name}: TDLib has not taken its parameters, it hangs")
        error

      _ ->
        :ignore
    end
  end
end
