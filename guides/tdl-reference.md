# TDLib Reference

Deeper reference for `Sexy.TDL` — the data layout, supervision model, how to inject
your own workers, the complete event model, and proxy setup. For a first run, start
with the [TDLib Quick Start](tdl-quickstart.md).

## Configuration

`Sexy.TDL` runs a program, `tdlib_json_cli`. One of two keys of `config :sexy` says where it comes from, and
[Get TDLib](tdl-quickstart.md#get-tdlib) has the commands:

| Key | |
|---|---|
| `tdlib: true` | Sexy makes it, with the TDLib of the system or with one that it builds from Telegram's source. That happens while Sexy is compiled, so this key belongs in `config.exs` |
| `tdlib_binary: "/opt/tdlib_json_cli"` | The path of a program of your own. Leave `tdlib: true` out then. If both are in `config.exs`, this one counts and Sexy makes none, which is good for tests. Without this key the environment variable `SEXY_TDLIB_PATH` counts, and then the program that Sexy has made |

If there is no program, or if your path leads to none, `Sexy.TDL` doesn't start, and the error says what to
do. Sexy starts the program with one argument, TDLib's log level (0, off). A wrapper script has to pass it on
and to start the program with `exec`: `exec tdlib_json_cli "$@"`.

(`mix sexy.tdl.setup` writes `tdlib: true`, unless you name a program of your own, and
`:tdlib_data_root`, the root of the folders below. Sexy doesn't read that one: it is for your app,
and the example that the task prints uses it.)

Per-session paths come from the `SetTdlibParameters` config you pass to `open/3`
(`Sexy.TDL.default_config/0`):

| Field | Purpose |
|---|---|
| `database_directory` | TDLib database for this account, its login with it. Has to be set: the whole path of a folder that stays, not one under `/tmp` |
| `files_directory` | downloaded media for this account |
| `api_id` / `api_hash` | credentials from [my.telegram.org](https://my.telegram.org) |
| `database_encryption_key` | encrypts the database; a database made without a key doesn't open with one |

`open/3` starts TDLib and sends it this config, again after every restart of the program.
If TDLib refuses it (a wrong `api_id`, the wrong key), the reason is an error in the log, and
your app gets `AuthorizationStateWaitTdlibParameters`.

With `login: :manual` Sexy only keeps the config, and **your app sends it** each time that
`AuthorizationStateWaitTdlibParameters` arrives. That is for an app that has to do something
before TDLib opens the database, like [turning on the log](#the-log-of-tdlib):

```elixir
Sexy.TDL.open("my_account", config, app_pid: self(), login: :manual)

def handle_info({:recv, %Sexy.TDL.Object.UpdateAuthorizationState{
      authorization_state: %Sexy.TDL.Object.AuthorizationStateWaitTdlibParameters{}
    }}, config) do
  # what has to come first
  Sexy.TDL.transmit("my_account", config)
  {:noreply, config}
end
```

### Per-account folder layout

Keep each account self-contained under `tdlib_data_root/<session>/`:

```
<tdlib_data_root>/
  my_account/
    db/            # database_directory
    files/         # files_directory
    proxy.conf     # optional, passed as proxy: "<path>" (see Proxy)
```

This layout is a convention, not a requirement: Sexy uses exactly the paths you pass
in the config and in `:proxy`.

## Supervision model

`Sexy.TDL.open/3` starts a per-session supervisor (`Sexy.TDL.Riser`) under the
`Sexy.TDL.AccountVisor` DynamicSupervisor:

```
Sexy.TDL.Riser (one_for_all, max_restarts: 5, max_seconds: 30)
  ├── Sexy.TDL.Handler   (JSON → structs, forwards to app_pid)
  ├── Sexy.TDL.Backend   (Port to tdlib_json_cli)
  └── ...your extra children (see below)
```

**`:one_for_all` is deliberate and has a consequence:** if any child crashes, the whole
session restarts together — Backend, Handler, and every worker you injected. A flaky
app worker will therefore restart the TDLib port too. Keep crash-prone logic out of the
Riser's children, or isolate it under its own supervisor passed as one child.

What TDLib has said until then reaches the receiver first, and then comes
[the news of the restart](#system_event-type-details). But a receiver that is one of the
children is started again as well: what it had in its mailbox is gone, and its own `init/1`
is the news.

`close/1` stops your children first, then asks TDLib to close its database, waits until
the program has exited and drops the session from the registry: about a second, 10 for a
program that hangs, and then it is killed. Then the files are free, and what TDLib has said
meanwhile is in the receiver's mailbox, if that is not one of the children. Only the closing
itself stays inside, so an `AuthorizationStateClosed` you do receive is never the echo of your
`close/1`. A session that is behind, after thousands of requests at once for example, takes
longer: it first passes on all that TDLib has said. Many sessions close side by side with
`Sexy.TDL.close_all/1`, which also names those that didn't make it in time:

```elixir
%{closed: 75, left: []} = Sexy.TDL.close_all(15_000)
```

**A session that keeps failing dies for good** with the sixth crash within 30 seconds, and
its children with it, the receiver of the events too if it is one of them. The log has an error
that names it, `my_account: the session has stopped by itself`, and if the program can't start,
another one with its path and with what it has said: a library that the system lacks, for example. One
that ended without a word may be made for another system: run it by hand, and the shell says so. Behind
a proxy the reason may be in a `{:proxy_event, text}`. For your app to hear of it, monitor the session's
pid from a process outside:

```elixir
{:ok, pid} = Sexy.TDL.open("my_account", config, app_pid: self())
ref = Process.monitor(pid)
# Later: Sexy.TDL.Registry.get("my_account", :supervisor_pid) is the same pid.

# With %{ref: ref} in the state of that process. By close/1:
def handle_info({:DOWN, ref, :process, _pid, {:shutdown, :closed}}, %{ref: ref} = state), do: ...
# It died:
def handle_info({:DOWN, ref, :process, _pid, _reason}, %{ref: ref} = state), do: ...
```

### When the app stops

It closes its sessions too. But a receiver that stands behind `Sexy.TDL` in the list of children
is stopped before it, and gets nothing of what TDLib says in that last second. If something was
lost that way, the log says so. TDLib says each thing once, so close the sessions first:

```elixir
# In the module with `use Application`
def prep_stop(state) do
  Sexy.TDL.close_all(15_000)
  state
end
```

A receiver that is behind needs time for its mailbox as well: `GenServer.call/3` it after that,
and it has worked off all of it when it answers.

An app that stops in the middle of a restart may wait for two programs, the old one and the new
one.

In a systemd unit set `KillMode=mixed`. By default systemd sends its SIGTERM to TDLib too, which
dies of it with the database open. In the log that is `TDLib ended with status 143 before it had
closed its database`, or `port exited with status 143`. `docker stop` asks the app only.

## Injecting your own workers (`children:` option)

Pass extra child specs to run inside the session's supervisor:

```elixir
Sexy.TDL.open("my_account", config,
  app_pid: self(),
  children: [
    MyApp.Sorter,
    {MyApp.Updater, account: "my_account"}
  ]
)
```

TDLib gets its parameters once they have all started, and does nothing before. So a child
that calls `Sexy.TDL.attach/2` in its `init/1` misses nothing of the login.

- **Start order is sequential, in list position.** Handler starts first (registers as the
  event sink), Backend second (opens the port), then your children — so by the time your
  workers' `init/1` runs, the program does too. It has no parameters yet: a worker that waits
  in its `init/1` for the login waits for good, and no other session opens meanwhile. Wait in
  `handle_continue/2`, or open the session with `login: :manual`. The same goes for a worker
  that opens another session there: they open one after the other.
- **TDLib's first updates go to the `app_pid` passed to `open/3`.** A worker that takes over in
  its `init/1` can be too late for them. With `login: :manual` the question for the parameters
  is one of them, so let the worker ask for the state with `GetAuthorizationState` then.
- A worker may close its own session, also in its `init/1`. `Sexy.TDL.close/1` answers it at
  once then, and the session stops it next.
- All of them share the `:one_for_all` strategy above.

## Worker discovery

Children injected into one session find each other by role via the `Sexy.TDL.Workers`
registry (Elixir `Registry`, unique keys). No PIDs to thread around; entries auto-clear
when a worker dies.

```elixir
# in a worker's init/1:
Sexy.TDL.Registry.register_worker("my_account", :sorter)

# elsewhere:
Sexy.TDL.Registry.get_worker("my_account", :sorter)   # pid | nil
Sexy.TDL.Registry.list_workers("my_account")          # [{role, pid}]
```

## Event model

Everything reaches your `app_pid` as a plain message. If that process dies, the session
goes on without it: events are dropped, and the log says so. `Sexy.TDL.attach/2` names a
new receiver.

Handle these three shapes:

```elixir
def handle_info({:recv, struct}, state), do: ...          # a TDLib object
def handle_info({:proxy_event, text}, state), do: ...      # a proxychains line
def handle_info({:system_event, type, details}, state), do: ...
```

### `{:recv, struct}`

A deserialized TDLib object — a `Sexy.TDL.Object.*` struct, with nested `@type` objects
recursively converted (e.g. `%Sexy.TDL.Object.UpdateNewMessage{message: %...Message{}}`).

If your TDLib is newer than the structs, some of its objects have none. They come as TDLib has
sent them, a map with strings for keys: `{:recv, %{"@type" => "updateSomethingNew"}}`, also
inside of a struct. So a receiver needs a last clause that takes any `{:recv, _other}`. The log
names each such type once in a session, at the level `info`.

A refused request is answered with `%Sexy.TDL.Object.Error{code: code, message: text}`,
which carries the request's `@extra`. A message that could not be sent comes later, as
`UpdateMessageSendFailed`; a frozen account as `UpdateFreezeState`.

### `{:proxy_event, text}`

Output from `proxychains4` when the session was opened with `:proxy`, one event per
line, without the `[proxychains]` prefix:

- a connection: `"Strict chain  ...  <proxy>  ...  <target>  ...  OK"`;
- a failed one: the same line ending in `...  timeout`, `<--denied` or
  `<--socket error or timeout!`. With several connections at once an ending may
  arrive as an event of its own;
- `"error: no valid proxy found in config"` when the chain is unusable.

### `{:system_event, type, details}`

Lifecycle signals from the backend. More types may come, so take any `type`:

| `type` | `details` | Meaning |
|---|---|---|
| `:port_exited` | the exit status, or an atom | The `tdlib_json_cli` process has died; the session is restarting. What TDLib had said has come before this. If TDLib gave up by itself, only [its log](#the-log-of-tdlib) says why. |
| `:restarted` | `nil` | The program runs again, and tells its state from the beginning. What you have set for its run is forgotten, options and the log for example: set it again at the next `AuthorizationStateReady`. |

There is an atom, `:epipe`, instead of the status if the program died while a request was
being written to it. Then its very last words can be missing.

`:restarted` comes without a `:port_exited` before it if it was another process of the
session that crashed, one of your children for example. **What the program before was asked
gets no answer any more**, and whether TDLib has carried it out is unknown. The same goes for
an answer with the code 500, `Request aborted`: that is no refusal, but what TDLib says to all
that is open when it closes, before a restart like this one or at your `close/1`. It takes new
requests once it has logged in again: wait for the next `AuthorizationStateReady`.

An answer may still come after `:restarted`, if the request went to the new program before your
receiver got to read this. So look what is done before you send something a second time, and
take an answer that comes late.

The session may still give up, before `:restarted` or right after it, if one of your children
can't start again for example. Only [its monitor](#supervision-model) says so.

A port that cannot be opened at all is not an event: `Sexy.TDL.open/3` returns
`{:error, {:shutdown, {:failed_to_start_child, Sexy.TDL.Backend, {:port_failed, reason}}}}`.

## Sending commands

`Sexy.TDL.transmit/2` accepts a `Sexy.TDL.Method.*` struct or a plain map; both are
JSON-encoded and written to TDLib by the calling process. `:ok` means that it is on its way,
the answer comes as an event. Anything else means that it was not sent:

- `{:error, :no_backend}`: the session isn't running, or is being closed or started again;
- `{:error, :no_port}`: TDLib has just died, and is started again;
- `{:error, :timeout}`: TDLib hangs. The pipe is full, and it has read nothing for 5 seconds.
  `close/1` ends it.

If you write faster than TDLib reads, `transmit/2` waits for room. One that hangs goes on
getting requests until the pipe is full, hundreds of them, so if you wait for an answer, set a
time limit of your own.

```elixir
Sexy.TDL.transmit("my_account", %Sexy.TDL.Method.GetMe{})
Sexy.TDL.transmit("my_account", %{"@type" => "getMe"})
```

## The log of TDLib

Off by default. To have it from the start, open the session with `login: :manual`, and name
a file and a level when `AuthorizationStateWaitTdlibParameters` arrives, before you send the
parameters:

```elixir
Sexy.TDL.transmit("my_account", %Sexy.TDL.Method.SetLogStream{
  log_stream: %Sexy.TDL.Object.LogStreamFile{
    path: "/var/log/my_app/my_account.log",
    max_file_size: 1_000_000,
    redirect_stderr: false
  }
})

Sexy.TDL.transmit("my_account", %Sexy.TDL.Method.SetLogVerbosityLevel{new_verbosity_level: 2})
```

- The level alone does nothing: until a file is named, the log goes nowhere.
- Don't use `LogStreamDefault`. That is the pipe TDLib's answers come through, and
  TDLib prints other people's texts into its log as they came: a line of such a
  text could arrive as an event that never happened.
- `redirect_stderr: true` takes the `{:proxy_event, text}` messages away.
- If TDLib can't open the file, it answers with an error. If it can't write to it
  later, a full disk for example, it exits. At `max_file_size` it renames the file
  to `*.old` and starts a new one.

Level 2 (warnings) also says why Telegram ended a session: by itself a ban looks like a
logout. When `AuthorizationStateLoggingOut` arrives, look for the last line like this one,
with a tab behind the header:

```
[ 2][t 4][1798368148.426009178][AuthManager.cpp:1445][#1][!AuthManager]	Lost authorization because of USER_DEACTIVATED_BAN
```

Take it only if the line starts with such a header and its time (Unix seconds) is less than
a minute old. An older one is from an earlier login, or somebody's text: a header can be
forged, but nobody can time it to a logout.

## Proxy

```elixir
Sexy.TDL.open("my_account", config,
  app_pid: self(),
  proxy: "/etc/proxychains/my_account.conf"
)
```

`:proxy` is the path to a proxychains4 config, or `false` (default) for no proxy. The
binary is then wrapped in `proxychains4 -f <path> <binary>`, so `proxychains4` must be
installed, and the config must exist **before** you open the session.

The config is standard proxychains4 format, e.g.:

```
[ProxyList]
http  proxy.example.com 8080 user pass
```

Only HTTP proxies are exercised here; SOCKS is up to your proxychains setup. Keep the
proxychains log on (no `quiet_mode`): without it connections and their failures produce
no `{:proxy_event, text}`. If the file is missing, `open/3` fails with `:proxy_conf_missing` as the
`{:port_failed, reason}` shown above.

## Type generation

`Sexy` ships the structs for TDLib's methods and objects — no generation step is
needed in your app. To regenerate from a newer TDLib (its `td_api.tl` schema,
found at `td/generate/scheme/td_api.tl` in the TDLib tree), run **inside the
sexy repository (or a fork)**:

```bash
mix sexy.tdl.generate_types /path/to/td_api.tl   # writes lib/tdl/{object,method}.ex
```

The task refuses to run in a consumer project: the generated modules would
duplicate the ones compiled in the `:sexy` dependency and break `mix release`.

`mix sexy.tdl.setup` runs an interactive wizard that writes the config.
