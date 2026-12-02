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
  # a new one. During a burst httpc opens a new persistent connection per
  # concurrent request (max_sessions only limits reuse of idle ones), so
  # keep_alive_timeout is what drains them afterwards; it also drops idle
  # connections long before Telegram does (> 330 s). A request in flight on a
  # reused connection that closes before any response byte is re-sent once by
  # httpc on a new one, on every OTP: Bot API calls are at-least-once.
  #
  # :sexy_upload carries multipart uploads, each on its own connection that is
  # never reused (connection: close). On a reused keep-alive connection httpc
  # writes the body from inside the profile manager's call, stalling every
  # request of that profile until the body is out. httpc's own re-send of an
  # upload answered 503 + Retry-After (OTP < 28.4) drops the request's
  # socket_opts: here it still finds no connection to reuse, and the profile's
  # send_timeout (Api's default upload timeout) guards the new one.
  #
  # Options live in each profile's manager process, which httpc restarts in
  # place, with defaults, if it crashes: ensure_started/1 re-applies them.
  @profiles [
    sexy: [max_sessions: 16, max_keep_alive_length: 0, keep_alive_timeout: 20_000],
    sexy_upload: [socket_opts: [send_timeout: 20_000, send_timeout_close: true]]
  ]

  @connect_timeout 8_000
  # Upload deadline allowance: 1 ms per 128 bytes (~1 Mbit/s uplink floor).
  @upload_bytes_per_ms 128
  @chunk_size 65_536

  # Env vars HTTPoison/hackney (Sexy < 0.13) took a proxy for Bot API traffic
  # from. Bot API URLs are https, so HTTP_PROXY never applied. httpc reads none.
  @proxy_env ~w(HTTPS_PROXY https_proxy ALL_PROXY all_proxy)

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
      warn_resend_on_503()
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
  # next request does.
  defp configure(profile, manager) do
    :ok = :httpc.set_options(Keyword.fetch!(@profiles, profile), profile)
    :persistent_term.put({__MODULE__, profile}, manager)
  end

  # A manager that is no longer the one Sexy configured (restarted in place
  # after a crash, or the profile stopped) gets the options again; so does a
  # profile nothing started yet (Sexy.Bot not running, e.g. a consumer test).
  defp ensure_started(profile) do
    case :persistent_term.get({__MODULE__, profile}, nil) do
      nil ->
        start_profiles()

      manager ->
        if Process.alive?(manager) do
          :ok
        else
          Logger.warning(
            "Sexy.HTTP: httpc manager of profile #{inspect(profile)} restarted " <>
              "(or the profile was stopped), which drops its options; re-applying them."
          )

          start_profiles()
        end
    end
  end

  defp warn_resend_on_503 do
    unless autoretry_switch?() do
      Logger.warning(
        "Sexy.HTTP: inets #{inets_vsn()} (OTP < 28.4) re-sends a request answered " <>
          "503 + Retry-After by itself and cannot be told not to, so a Bot API send may " <>
          "be delivered twice. OTP >= 28.4 turns that re-send off."
      )
    end
  end

  # Before 0.13 these variables silently routed Bot API traffic through a
  # proxy; now they silently would not. Say so on every profile start.
  defp warn_ignored_proxy_env do
    case Enum.filter(@proxy_env, &(System.get_env(&1, "") != "")) do
      [] ->
        :ok

      set ->
        Logger.warning(
          "Sexy.HTTP: #{Enum.join(set, ", ")} is set, but Bot API requests do not use " <>
            "a proxy: they connect to api.telegram.org directly."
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
      customize_hostname_check: [match_fun: :public_key.pkix_verify_hostname_match_fun(:https)]
    ]
  end

  @spec get(String.t(), [{String.t(), String.t()}], timeout()) :: response()
  def get(url, headers, timeout), do: request(:sexy, :get, url, headers, nil, timeout, [])

  @spec post(String.t(), String.t(), iodata(), timeout()) :: response()
  def post(url, content_type, body, timeout),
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

    http_opts =
      [
        ssl: ssl_opts(),
        timeout: timeout,
        connect_timeout: min(timeout, @connect_timeout),
        autoredirect: false
      ] ++ no_autoretry()

    opts = [body_format: :binary] ++ options

    with :ok <- ensure_started(profile),
         {:ok, {{_version, status, _reason}, _headers, body}} <-
           call_httpc(profile, method, request, http_opts, opts, :first) do
      {:ok, status, body}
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
        with :ok <- start_profiles() do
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

  # httpc re-sends a request answered 503 + Retry-After by itself — POST
  # included, and even after the caller already got {:error, :timeout}. The
  # switch exists since inets 9.6 (OTP 28.4); older httpc can't turn it off.
  # Sexy adds no retries of its own (429: Api.with_429_retry/1); httpc's
  # re-send on a dropped keep-alive connection is described at @profiles.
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

  # The file part goes out through httpc's body generator in @chunk_size
  # pieces, in-memory content and files alike: each write waits for the
  # socket, so send_timeout applies, and once the caller has returned (stop
  # flag set, file closed) no more of the body is read or queued — not by the
  # handler, and not by an httpc re-send of the request. Bytes already in the
  # socket buffers (at most a piece plus the kernel's) still go out. httpc
  # computes no Content-Length for a generator, so it is set here, exactly.
  defp with_body(file, head, tail, send) do
    with {:ok, source, size} <- open_source(file) do
      stop = :atomics.new(1, [])
      length = IO.iodata_length(head) + size + IO.iodata_length(tail)
      headers = [{"content-length", Integer.to_string(length)}, {"connection", "close"}]

      try do
        send.(headers, {&next_chunk/1, {stop, [head, {source, 0, size}, tail]}}, length)
      after
        :atomics.put(stop, 1, 1)
        close_source(source)
      end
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

  # httpc body generator, run in the connection's handler process: the
  # multipart head, the file part in @chunk_size reads, the tail. Offsets live
  # in the accumulator, so a re-send from the original accumulator starts
  # over — unless the stop flag says the caller is gone.
  defp next_chunk({stop, parts}) do
    if :atomics.get(stop, 1) == 1, do: :eof, else: next_part(stop, parts)
  end

  defp next_part(_stop, []), do: :eof
  defp next_part(stop, [{_source, _offset, 0} | rest]), do: next_part(stop, rest)

  defp next_part(stop, [{source, offset, left} | rest]) do
    case read(source, offset, min(left, @chunk_size)) do
      {:ok, data} ->
        {:ok, data, {stop, [{source, offset + byte_size(data), left - byte_size(data)} | rest]}}

      # File shrank or became unreadable mid-upload. Raising here would kill
      # httpc's handler without answering the caller; stopping short of the
      # Content-Length instead means the server never completes the request
      # and the caller gets {:error, :timeout}.
      _eof_or_error ->
        :eof
    end
  end

  defp next_part(stop, [iodata | rest]), do: {:ok, iodata, {stop, rest}}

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
