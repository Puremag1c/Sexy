# TDLib Reference

Deeper reference for `Sexy.TDL` — the data layout, supervision model, how to inject
your own workers, the complete event model, and proxy setup. For a first run, start
with the [TDLib Quick Start](tdl-quickstart.md).

## Configuration

Two application-level keys (set in `config/config.exs` or via `mix sexy.tdl.setup`):

```elixir
config :sexy,
  tdlib_binary: "/usr/local/bin/tdlib_json_cli",  # optional — omit to auto-download a prebuilt binary
  tdlib_data_root: "/tmp/tdlib_data"              # root for per-session files
```

Without `:tdlib_binary`, `Sexy.TDL` downloads the platform binary pinned in
`priv/tdlib/manifest.json` at startup into the user cache (sha256-verified;
`SEXY_TDLIB_PATH` env overrides, `mix sexy.tdl.install` prefetches — see
`Sexy.TDL.Binary`). A configured path is authoritative: if it is wrong the
session fails, it does not fall back to auto-download. Sexy starts the binary
with one argument, TDLib's log level; a wrapper script has to pass it on, or
TDLib logs everything, passwords included.

Per-session paths come from the `SetTdlibParameters` config you pass to `open/3`
(`Sexy.TDL.default_config/0`):

| Field | Purpose |
|---|---|
| `database_directory` | TDLib database for this account |
| `files_directory` | downloaded media for this account |
| `api_id` / `api_hash` | credentials from [my.telegram.org](https://my.telegram.org) |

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

`close/1` stops the Riser (all children) and drops the session from the registry.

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

- **Start order is sequential, in list position.** Handler starts first (registers as the
  event sink), Backend second (opens the port), then your children — so by the time your
  workers' `init/1` runs, the session is already up.
- **TDLib's first updates go to the `app_pid` passed to `open/3`.** A worker that makes
  itself the `app_pid` in its `init/1` can be too late for them, the first
  `updateAuthorizationState` included. Let it take over before it sends anything, and
  then ask for the state with `GetAuthorizationState`.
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

Everything reaches your `app_pid` as a plain message. Handle these three shapes:

```elixir
def handle_info({:recv, struct}, state), do: ...          # a TDLib object
def handle_info({:proxy_event, text}, state), do: ...      # a proxychains line
def handle_info({:system_event, type, details}, state), do: ...
```

### `{:recv, struct}`

A deserialized TDLib object — a `Sexy.TDL.Object.*` struct, with nested `@type` objects
recursively converted (e.g. `%Sexy.TDL.Object.UpdateNewMessage{message: %...Message{}}`).
Unknown `@type`s that have no matching struct are logged and dropped.

An error is a `%Sexy.TDL.Object.Error{code: code, message: text}`. With your request's
`@extra` it is the answer to it. Without one it may come from TDLib's log, where TDLib
writes the errors of the requests it makes itself, and it can repeat an answer you
already have. When Telegram ends the session, such an error has code 401 and names the
reason (`USER_DEACTIVATED_BAN` for a ban). It comes before `AuthorizationStateLoggingOut`
and `AuthorizationStateClosed`, which look the same for a ban and for a logout.

### `{:proxy_event, text}`

Output from `proxychains4` when the session was opened with `:proxy`, one event per
line, without the `[proxychains]` prefix:

- a connection: `"Strict chain  ...  <proxy>  ...  <target>  ...  OK"`;
- a failed one: the same line ending in `...  timeout`, `<--denied` or
  `<--socket error or timeout!`. With several connections at once an ending may
  arrive as an event of its own;
- `"error: no valid proxy found in config"` when the chain is unusable.

### `{:system_event, type, details}`

Lifecycle signals from the backend:

| `type` | `details` | Meaning |
|---|---|---|
| `:port_exited` | exit status | The `tdlib_json_cli` process exited; the session is restarting. |

A port that cannot be opened at all is not an event: `Sexy.TDL.open/3` returns
`{:error, {:shutdown, {:failed_to_start_child, Sexy.TDL.Backend, {:port_failed, reason}}}}`.

## Sending commands

`Sexy.TDL.transmit/2` accepts a `Sexy.TDL.Method.*` struct or a plain map; both are
JSON-encoded and written to the port. Returns `{:error, :no_backend}` if the session
isn't running.

```elixir
Sexy.TDL.transmit("my_account", %Sexy.TDL.Method.GetMe{})
Sexy.TDL.transmit("my_account", %{"@type" => "getMe"})
```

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

`Sexy` ships structs for every TDLib method and object — no generation step is
needed in your app. To regenerate from a newer TDLib (its `td_api.tl` schema,
found at `td/generate/scheme/td_api.tl` in the TDLib tree), run **inside the
sexy repository (or a fork)**:

```bash
mix sexy.tdl.generate_types /path/to/td_api.tl   # writes lib/tdl/{object,method}.ex
```

The task refuses to run in a consumer project: the generated modules would
duplicate the ones compiled in the `:sexy` dependency and break `mix release`.

`mix sexy.tdl.setup` runs an interactive wizard that writes the config.
