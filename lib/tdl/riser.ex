defmodule Sexy.TDL.Riser do
  @moduledoc """
  Per-session supervisor for a TDLib account.

  Supervises `Sexy.TDL.Backend` and `Sexy.TDL.Handler` with a `:one_for_all` strategy
  (if one crashes, both restart). Additional child specs can be injected via the
  `:children` option in `Sexy.TDL.open/3`.

  Started automatically by `Sexy.TDL` via `DynamicSupervisor` — not called directly.

  Per-session resilience lives here: `:one_for_all` restarts the Backend/Handler
  pair up to 5 times in 30 seconds (e.g. when the tdlib binary dies). A session
  that keeps failing dies alone — `restart: :temporary` ensures it is never
  resurrected by the `AccountVisor`, so one broken account can't cascade into
  the others. Monitor the pid returned by `Sexy.TDL.open/3` to detect this.
  """
  use Supervisor, restart: :temporary

  alias Sexy.TDL.{Backend, Handler, Registry}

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
      ] ++ extra_children

    Supervisor.init(children, strategy: :one_for_all, max_restarts: 5, max_seconds: 30)
  end
end
