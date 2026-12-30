defmodule Sexy.HTTP do
  @moduledoc false
  # Sexy's only HTTP client: OTP :httpc (inets + ssl). Trust comes from
  # castore's Mozilla CA bundle, not from the host. Bot API calls run on two
  # dedicated httpc profiles (@profiles); the TDLib binary download
  # (Sexy.TDL.Binary) keeps the default profile but shares ssl_opts/0.

  require Logger

  @user_agent "sexy/#{Mix.Project.config()[:version]}"

  # :sexy carries JSON calls, get_me and get_updates. A bot is one long poll
  # plus bursts of sends from the dispatcher partitions. httpc's default queues
  # up to 5 requests behind a *busy* keep-alive connection, so a send could
  # wait out the long poll; with 0 a request takes an idle connection or opens
  # a new one. During a burst httpc opens a connection per concurrent request
  # and keeps max_sessions of them for the next one. Those above it are closed
  # after a single request: with 16, and 100 calls at once, two calls of three
  # had to open one. The long poll of each bot takes one too. keep_alive_timeout
  # drains them after the burst; it also drops idle connections long before
  # Telegram does (> 330 s). nodelay: httpc writes the
  # headers and the body separately, and without it the body of every send
  # waits for the headers' ACK, one more round trip. send_timeout: on a reused
  # connection httpc writes the request from inside the profile manager's call,
  # so a peer that stops reading would stop every call of the profile for good.
  #
  # :sexy_upload carries multipart uploads, each on its own connection that is
  # never reused (connection: close), so that a long body never goes out from
  # inside the manager's call. httpc's own re-send of an
  # upload (see send_once/2) drops the request's socket_opts: here it still
  # finds no connection to reuse, and the profile's send_timeout (Api's default
  # upload timeout) guards the new one.
  #
  # Options live in each profile's manager process, which httpc restarts in
  # place, with defaults, if it crashes: ensure_started/1 re-applies them.
  @profiles [
    sexy: [
      max_sessions: 256,
      max_keep_alive_length: 0,
      keep_alive_timeout: 20_000,
      socket_opts: [nodelay: true, send_timeout: 5_000, send_timeout_close: true]
    ],
    sexy_upload: [socket_opts: [send_timeout: 20_000, send_timeout_close: true]]
  ]

  @connect_timeout 8_000
  # Upload deadline allowance: 1 ms per 128 bytes (~1 Mbit/s uplink floor).
  @upload_bytes_per_ms 128
  @chunk_size 65_536

  # Env vars HTTPoison/hackney (Sexy < 0.13) took a proxy for Bot API traffic
  # from. Bot API URLs are https, so HTTP_PROXY never applied. httpc reads none.
  @proxy_env ~w(HTTPS_PROXY https_proxy ALL_PROXY all_proxy)

  # Initial calls of the processes whose crash reports can quote requests and
  # answers.
  @httpc_processes [
    {:httpc_handler, :init, 1},
    {:httpc_manager, :init, 1},
    {:supervisor, :httpc_handler_sup, 1},
    {:supervisor, :httpc_profile_sup, 1}
  ]

  @type response :: {:ok, pos_integer(), binary()} | {:error, term()}
  @type upload :: {name :: String.t(), filename :: String.t(), binary() | {:path, Path.t()}}

  @doc "Start (idempotent) and configure Sexy's httpc profiles."
  @spec start_profile() :: :ok
  def start_profile do
    case start_profiles() do
      :ok -> :ok
      {:error, reason} -> raise "Sexy.HTTP: cannot start the httpc profiles: #{inspect(reason)}"
    end
  end

  defp start_profiles do
    with {:ok, _} <- Application.ensure_all_started([:inets, :ssl]),
         :ok <- start_profile(:sexy),
         :ok <- start_profile(:sexy_upload) do
      redact_crash_reports()
      warn_ignored_proxy_env()
      :ok
    end
  end

  defp start_profile(profile) do
    case :inets.start(:httpc, profile: profile) do
      {:ok, manager} -> configure(profile, manager)
      {:error, {:already_started, manager}} -> configure(profile, manager)
      {:error, _} = error -> error
    end
  end

  # set_options is a cast, so it reaches the manager before this process's
  # next request does. A manager that has just crashed can still be listed by
  # its supervisor. set_options then finds nobody: OTP 29 returns an error,
  # older ones raise. No request has been sent at this point.
  defp configure(profile, manager) do
    case :httpc.set_options(Keyword.fetch!(@profiles, profile), profile) do
      :ok -> :persistent_term.put({__MODULE__, profile}, manager)
      {:error, :inets_not_started} -> {:error, :httpc_manager_down}
    end
  rescue
    MatchError -> {:error, :httpc_manager_down}
  catch
    :exit, {_reason, {:gen_server, :call, _args}} -> {:error, :httpc_manager_down}
  end

  # A manager that is no longer the one Sexy configured (restarted in place
  # after a crash, or the profile stopped) gets the options again; so does a
  # profile nothing started yet (Sexy.Bot not running, e.g. a consumer test).
  defp ensure_started(profile) do
    case :persistent_term.get({__MODULE__, profile}, nil) do
      nil ->
        start_profiles()

      manager ->
        if Process.alive?(manager), do: redact_crash_reports(), else: restart(profile)
    end
  end

  defp restart(profile) do
    Logger.warning(
      "Sexy.HTTP: httpc manager of profile #{inspect(profile)} restarted " <>
        "(or the profile was stopped), which drops its options; re-applying them."
    )

    start_profiles()
  end

  # OTP reports a crashed httpc process with everything it held: the request (the
  # URL with the bot token, the message) and what it had read of the answer
  # (getUpdates: other people's messages). This logger filter takes those out
  # and leaves the rest, the crash reason included. A primary filter sees every
  # event in the VM, so it touches only reports logged by httpc's processes.
  # Checked before every request: restarting Logger drops the filter.
  defp redact_crash_reports do
    if List.keymember?(:logger.get_primary_config().filters, :sexy_httpc, 0) do
      :ok
    else
      case :logger.add_primary_filter(:sexy_httpc, {&__MODULE__.redact_log/2, []}) do
        :ok -> :ok
        {:error, {:already_exist, _id}} -> :ok
      end
    end
  end

  @doc false
  # Filters run in the process that logs, so its initial call says whose
  # report this is. Must never raise: logger drops a filter that does. :ignore
  # leaves the event to the app's own filters and `filter_default`.
  def redact_log(%{msg: {:report, %{label: {_, _}} = report}} = event, _extra) do
    if Process.get(:"$initial_call") in @httpc_processes,
      do: %{event | msg: {:report, redact(report)}},
      else: :ignore
  end

  def redact_log(_event, _extra), do: :ignore

  # Records of inets: #request{} (httpc_internal.hrl) and the handler's #state{},
  # which holds the answer read so far. {:request, _} is a call to the manager.
  defp redact(record)
       when tuple_size(record) > 10 and elem(record, 0) in [:request, :state],
       do: :redacted_by_sexy

  # A piece of the answer, as the socket delivered it.
  defp redact({transport, socket, data}) when transport in [:tcp, :ssl] and is_binary(data),
    do: {transport, socket, :redacted_by_sexy}

  defp redact(tuple) when is_tuple(tuple),
    do: tuple |> Tuple.to_list() |> redact() |> List.to_tuple()

  defp redact([head | tail]), do: [redact(head) | redact(tail)]
  defp redact(map) when is_map(map), do: :maps.map(fn _key, value -> redact(value) end, map)
  defp redact(term), do: term

  # Before 0.13 these variables silently routed Bot API traffic through a
  # proxy; now they silently would not. Say so on every profile start.
  defp warn_ignored_proxy_env do
    case Enum.filter(@proxy_env, &(System.get_env(&1, "") != "")) do
      [] ->
        :ok

      set ->
        Logger.warning(
          "Sexy.HTTP: #{Enum.join(set, ", ")} is set, but Bot API requests do not use " <>
            "a proxy: they connect to the Bot API server directly."
        )
    end
  end

  @doc """
  TLS client options: peer verified against castore's Mozilla CA bundle,
  hostname checked with the HTTPS wildcard rules. SNI comes from the URL host
  (ssl sets it for hostname connects).
  """
  @spec ssl_opts() :: [:ssl.tls_client_option()]
  def ssl_opts do
    [
      verify: :verify_peer,
      cacertfile: String.to_charlist(CAStore.file_path()),
      depth: 3,
      customize_hostname_check: [match_fun: :public_key.pkix_verify_hostname_match_fun(:https)],
      supported_groups: key_exchanges()
    ]
  end

  # What Erlang offers, with x25519 first. The client sends a key for the first one only,
  # and OTP 29 begins with x25519mlkem768, whose key makes the first TLS message 1.5 KB
  # long: two packets. Telegram closes 1 to 3% of such connections and none that begin with
  # one packet (0 of 4658, 2026-12-28). It asks for the post-quantum key by itself then, so
  # the connection is as safe, for one more round trip when it is opened.
  defp key_exchanges do
    {x25519, others} = Enum.split_with(:ssl.groups(:default), &(&1 == :x25519))
    x25519 ++ others
  end

  @spec get(String.t(), [{String.t(), String.t()}], timeout()) :: response()
  def get(url, headers, timeout), do: request(:sexy, :get, url, headers, nil, timeout, [])

  @doc "POST that reaches the server at most once (see send_once/2)."
  @spec post(String.t(), String.t(), iodata(), timeout()) :: response()
  def post(url, content_type, body, timeout) do
    headers = [{"content-length", Integer.to_string(IO.iodata_length(body))}]

    send_once([body], fn once ->
      request(:sexy, :post, url, headers, {content_type, once}, timeout, [])
    end)
  end

  @doc """
  POST for a call that is safe to repeat (getUpdates). When a reused connection
  drops, httpc sends it again by itself and the caller gets the answer instead
  of waiting out the deadline.
  """
  @spec post_repeatable(String.t(), String.t(), iodata(), timeout()) :: response()
  def post_repeatable(url, content_type, body, timeout),
    do: request(:sexy, :post, url, [], {content_type, body}, timeout, [])

  @doc """
  multipart/form-data POST (RFC 7578): text `fields`, then one file part,
  sent in #{@chunk_size}-byte pieces with an exact Content-Length. A
  `{:path, path}` file is read from disk piece by piece, never whole.

  Uploads get a deadline that grows with the body (see @upload_bytes_per_ms)
  and their own connection on the :sexy_upload profile (see @profiles).
  """
  @spec post_multipart(String.t(), [{String.t(), String.t()}], upload(), timeout()) :: response()
  def post_multipart(url, fields, {name, filename, file}, timeout) do
    boundary = Base.encode16(:crypto.strong_rand_bytes(16), case: :lower)
    head = [Enum.map(fields, &field_part(&1, boundary)), file_head(name, filename, boundary)]
    tail = ["\r\n--", boundary, "--\r\n"]
    content_type = "multipart/form-data; boundary=" <> boundary
    # send_timeout: a peer that stops reading for `timeout` fails the upload
    # instead of blocking it forever. It is also the only guard of the send
    # phase on OTPs whose httpc deadline starts after the body is sent
    # (27.0/27.1, older 25/26 patches). Non-empty socket_opts give the request
    # a connection of its own (httpc's ERL-441 path).
    options = [socket_opts: [send_timeout: timeout, send_timeout_close: true]]

    with_body(file, head, tail, fn headers, body, size ->
      deadline = timeout + div(size, @upload_bytes_per_ms)
      request(:sexy_upload, :post, url, headers, {content_type, body}, deadline, options)
    end)
  end

  defp request(profile, method, url, headers, body, timeout, options) do
    # httpc sends no User-Agent by default (hackney did); some front ends
    # reject requests without one (hex.pm answers 400).
    headers = [{"user-agent", @user_agent} | headers]
    headers = for {k, v} <- headers, do: {to_charlist(k), to_charlist(v)}

    request =
      case body do
        nil -> {to_charlist(url), headers}
        {content_type, data} -> {to_charlist(url), headers, to_charlist(content_type), data}
      end

    opts = [body_format: :binary] ++ options

    call = fn timeout ->
      http_opts =
        [
          ssl: ssl_opts(),
          timeout: timeout,
          connect_timeout: min(timeout, @connect_timeout),
          autoredirect: false
        ] ++ no_autoretry()

      call_httpc(profile, method, request, http_opts, opts, :first)
    end

    with :ok <- ensure_started(profile),
         {:ok, {{_version, status, _reason}, _headers, body}} <- reconnect(call, timeout) do
      {:ok, status, body}
    else
      # An exception in the process of the connection comes with all that process held.
      {:error, reason} -> {:error, redact(reason)}
    end
  end

  # A new connection that is closed or not opened in time is tried once more, if the call
  # has time left. The usual cause of the former is gone (key_exchanges/0), this is for the
  # others. Measured on Telegram, 2026-12-28: the second try worked in 235 of 242 cases
  # after a close and in 21 of 22 after a timeout. httpc says failed_connect only before it
  # has sent anything, so the request can't arrive twice.
  defp reconnect(call, timeout) do
    started = System.monotonic_time(:millisecond)

    with {:error, {:failed_connect, [_address | tried]}} = error <- call.(timeout) do
      left = timeout - (System.monotonic_time(:millisecond) - started)

      if left > 0 and Enum.any?(tried, &(elem(&1, 2) in [:closed, :econnreset, :timeout])) do
        Logger.debug("Sexy.HTTP: no connection, nothing is sent yet, trying once more")
        call.(left)
      else
        error
      end
    end
  end

  # Only the failures of the call into the profile manager are caught. Their
  # exit reasons quote the request (URL with the bot token, body), so they are
  # not passed on; OTP logs the manager's own crash.
  defp call_httpc(profile, method, request, http_opts, opts, attempt) do
    manager = manager_name(profile)

    try do
      :httpc.request(method, request, http_opts, opts, profile)
    catch
      # No manager (it died since ensure_started/1): the request never reached
      # httpc, so starting the profiles and sending once more can't send it
      # twice.
      :exit, {:noproc, {:gen_server, :call, [^manager | _]}} when attempt == :first ->
        with :ok <- restart(profile) do
          call_httpc(profile, method, request, http_opts, opts, :again)
        end

      # The manager died while handling the request, which may already be on
      # the wire: not re-sent.
      :exit, {_reason, {:gen_server, :call, [^manager | _]}} ->
        {:error, :httpc_manager_down}

      # The same crash, seen by the caller whose request it was handling:
      # httpc.erl doesn't match the manager's reply, {undefined, {error, _}}.
      :error, {:case_clause, {_id, {:error, _}}} ->
        {:error, :httpc_manager_down}
    end
  end

  # httpc registers a profile's manager as httpc_<profile>.
  defp manager_name(:sexy), do: :httpc_sexy
  defp manager_name(:sexy_upload), do: :httpc_sexy_upload

  # httpc re-sends a request answered 503 + Retry-After by itself. With the
  # switch, which exists since inets 9.6 (OTP 28.4), the caller sees the 503;
  # on older OTP the copy goes out without its body (send_once/2) and the
  # caller sees a timeout. Sexy adds no retries of its own (429:
  # Api.with_429_retry/1).
  defp no_autoretry, do: if(autoretry_switch?(), do: [autoretry: 0], else: [])

  defp autoretry_switch? do
    vsn = inets_vsn() |> to_string() |> String.split(".")
    Enum.map(vsn, &String.to_integer/1) >= [9, 6]
  end

  # nil until inets is loaded — the case for a request that runs before
  # anything started the profiles (see ensure_started/1).
  defp inets_vsn do
    with nil <- Application.spec(:inets, :vsn) do
      _ = Application.load(:inets)
      Application.spec(:inets, :vsn)
    end
  end

  # The file part is read in @chunk_size pieces, in-memory content and files
  # alike: each write waits for the socket, so send_timeout applies. Bytes
  # already in the socket buffers when the caller returns (at most a piece plus
  # the kernel's) still go out.
  defp with_body(file, head, tail, send) do
    with {:ok, source, size} <- open_source(file) do
      length = IO.iodata_length(head) + size + IO.iodata_length(tail)
      headers = [{"content-length", Integer.to_string(length)}, {"connection", "close"}]

      try do
        send_once([head, {source, 0, size}, tail], &send.(headers, &1, length))
      after
        close_source(source)
      end
    end
  end

  # Runs `send` with a request body that can be read only once, and only while
  # the caller waits for the answer. httpc re-sends some requests by itself: one
  # in flight on a reused connection that closes before any response byte (every
  # OTP) and one answered 503 + Retry-After (OTP < 28.4). Telegram may have
  # executed the first copy, so the second must not be complete: a re-send
  # starts the body over, gets nothing, and the server is left with a request
  # short of its Content-Length, which it can't execute. The caller gets
  # {:error, :timeout} at its deadline. A caller killed on the way stops the
  # body too: whoever killed it takes the call for failed and may repeat it.
  #
  # The body is an httpc generator, run in the connection's handler process.
  # httpc computes no Content-Length for one, so callers set it, exactly.
  defp send_once(parts, send) do
    gate = :atomics.new(1, [])
    caller = self()

    body = fn rest ->
      cond do
        not Process.alive?(caller) -> :eof
        rest == :start and :atomics.compare_exchange(gate, 1, 0, 1) == :ok -> next(parts)
        rest != :start and :atomics.get(gate, 1) == 1 -> next(rest)
        true -> :eof
      end
    end

    try do
      send.({body, :start})
    after
      :atomics.put(gate, 1, 2)
    end
  end

  defp open_source(content) when is_binary(content),
    do: {:ok, {:binary, content}, byte_size(content)}

  # Opened here, in the caller, so the handle is closed whatever httpc does;
  # httpc's handler process reads it by offset (pread).
  defp open_source({:path, path}) do
    case File.open(path, [:read, :binary]) do
      {:ok, device} ->
        case :file.position(device, :eof) do
          {:ok, size} ->
            {:ok, {:file, device}, size}

          {:error, reason} ->
            File.close(device)
            {:error, {:file, reason}}
        end

      {:error, reason} ->
        {:error, {:file, reason}}
    end
  end

  defp close_source({:file, device}), do: File.close(device)
  defp close_source({:binary, _content}), do: :ok

  # Next piece of the body: iodata as is, a {source, offset, left} in
  # @chunk_size reads.
  defp next([]), do: :eof
  defp next([{_source, _offset, 0} | rest]), do: next(rest)

  defp next([{source, offset, left} | rest]) do
    case read(source, offset, min(left, @chunk_size)) do
      {:ok, data} ->
        {:ok, data, [{source, offset + byte_size(data), left - byte_size(data)} | rest]}

      # File shrank or became unreadable mid-upload. Raising here would kill
      # httpc's handler without answering the caller; stopping short of the
      # Content-Length instead means the server never completes the request
      # and the caller gets {:error, :timeout}.
      _eof_or_error ->
        :eof
    end
  end

  defp next([iodata | rest]), do: {:ok, iodata, rest}

  defp read({:binary, content}, offset, size), do: {:ok, binary_part(content, offset, size)}
  defp read({:file, device}, offset, size), do: :file.pread(device, offset, size)

  # Part headers carry quoted name/filename as raw UTF-8, like browsers send
  # (RFC 7578 §4.2: filename* MUST NOT be used — the Bot API server ignores it).
  # %, ", \, CR and LF are percent-encoded: the server (tdlib HttpReader)
  # percent-decodes name and filename after unquoting, so they round-trip, and
  # CR/LF can never end the part header early.
  defp field_part({name, value}, boundary) do
    disposition = ["content-disposition: form-data; name=\"", escape(name), "\""]
    ["--", boundary, "\r\n", disposition, "\r\n\r\n", value, "\r\n"]
  end

  defp file_head(name, filename, boundary) do
    disposition = [
      "content-disposition: form-data; name=\"",
      escape(name),
      "\"; filename=\"",
      escape(filename),
      "\""
    ]

    ["--", boundary, "\r\ncontent-type: application/octet-stream\r\n", disposition, "\r\n\r\n"]
  end

  defp escape(value), do: String.replace(value, ["%", "\"", "\\", "\r", "\n"], &percent/1)
  defp percent(<<byte>>), do: "%" <> Base.encode16(<<byte>>)
end
