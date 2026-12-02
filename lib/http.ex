defmodule Sexy.HTTP do
  @moduledoc false
  # Sexy's only HTTP client: OTP :httpc (inets + ssl). Trust comes from
  # castore's Mozilla CA bundle, not from the host. Bot API calls run on the
  # dedicated httpc profile :sexy; the TDLib binary download (Sexy.TDL.Binary)
  # keeps the default profile but shares ssl_opts/0.

  require Logger

  @profile :sexy
  @user_agent "sexy/#{Mix.Project.config()[:version]}"

  # A bot is one long poll plus bursts of sends from the dispatcher partitions.
  # httpc's default queues up to 5 requests behind a *busy* keep-alive
  # connection, so a send could wait out the long poll; with 0 a request takes
  # an idle connection or opens a new one. During a burst httpc opens a new
  # persistent connection per concurrent request (max_sessions only limits
  # reuse of idle ones), so keep_alive_timeout is what drains them afterwards.
  # It also closes idle connections before the server does, which keeps
  # httpc's re-send of a request caught by a server-side idle close rare.
  # Profile options live in the profile's manager: if inets ever restarts it,
  # start_profile/0 runs again on the next request (see request/6).
  @profile_opts [max_sessions: 16, max_keep_alive_length: 0, keep_alive_timeout: 20_000]

  @connect_timeout 8_000
  # Upload deadline allowance: 1 ms per 128 bytes (~1 Mbit/s uplink floor).
  @upload_bytes_per_ms 128
  @chunk_size 65_536

  # Env vars hackney (Sexy < 0.13) picked a proxy from. httpc reads none.
  @proxy_env ~w(HTTPS_PROXY https_proxy HTTP_PROXY http_proxy ALL_PROXY all_proxy)

  @type response :: {:ok, pos_integer(), binary()} | {:error, term()}
  @type upload :: {name :: String.t(), filename :: String.t(), binary() | {:path, Path.t()}}

  @doc "Start (idempotent) and configure the :sexy httpc profile."
  @spec start_profile() :: :ok
  def start_profile do
    {:ok, _} = Application.ensure_all_started([:inets, :ssl])

    unless autoretry_switch?() do
      Logger.warning(
        "Sexy.HTTP: inets #{inets_vsn()} (OTP < 28.4) re-sends requests " <>
          "answered 503 + Retry-After by itself and cannot be told not to, so a Bot API " <>
          "send may be delivered twice. Use OTP >= 28.4 to rule this out."
      )
    end

    warn_ignored_proxy_env()

    case :inets.start(:httpc, profile: @profile) do
      {:ok, _pid} -> :ok
      {:error, {:already_started, _pid}} -> :ok
    end

    :ok = :httpc.set_options(@profile_opts, @profile)
  end

  # Before 0.13 these variables silently routed Bot API traffic through a
  # proxy; now they silently would not. Say so once per profile start.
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
  def get(url, headers, timeout), do: request(:get, url, headers, nil, timeout, [])

  @spec post(String.t(), String.t(), iodata(), timeout()) :: response()
  def post(url, content_type, body, timeout),
    do: request(:post, url, [], {content_type, body}, timeout, [])

  @doc """
  multipart/form-data POST (RFC 7578): text `fields`, then one file part. A
  `{:path, path}` file is streamed from disk in #{@chunk_size}-byte reads with
  an exact Content-Length — never read whole into memory.

  Uploads get a deadline that grows with the body (see @upload_bytes_per_ms)
  and their own connection: on a reused keep-alive connection httpc writes the
  body from inside its profile manager, stalling every other request.
  """
  @spec post_multipart(String.t(), [{String.t(), String.t()}], upload(), timeout()) :: response()
  def post_multipart(url, fields, {name, filename, file}, timeout) do
    boundary = Base.encode16(:crypto.strong_rand_bytes(16), case: :lower)
    head = [Enum.map(fields, &field_part(&1, boundary)), file_head(name, filename, boundary)]
    tail = ["\r\n--", boundary, "--\r\n"]
    content_type = "multipart/form-data; boundary=" <> boundary
    # send_timeout: a peer that stops reading fails the upload instead of
    # blocking it forever. Also the only stall guard on OTPs whose httpc
    # deadline starts after the body is sent (27.0/27.1, older 25/26 patches).
    options = [socket_opts: [send_timeout: timeout, send_timeout_close: true]]

    with_body(file, head, tail, fn headers, body, size ->
      deadline = timeout + div(size, @upload_bytes_per_ms)
      request(:post, url, headers, {content_type, body}, deadline, options)
    end)
  end

  defp request(method, url, headers, body, timeout, options) do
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

    case httpc_request(method, request, http_opts, [body_format: :binary] ++ options) do
      {:ok, {{_version, status, _reason}, _headers, body}} -> {:ok, status, body}
      {:error, reason} -> {:error, reason}
    end
  end

  # The profile is down when Sexy.Bot (whose Config starts it) isn't running,
  # e.g. a consumer test that only sets the api_url, or after inets dropped it.
  # httpc then exits with noproc before the request reaches its manager, so
  # starting the profile and sending once more cannot send anything twice.
  defp httpc_request(method, request, http_opts, opts) do
    :httpc.request(method, request, http_opts, opts, @profile)
  catch
    :exit, {:noproc, _} ->
      :ok = start_profile()
      :httpc.request(method, request, http_opts, opts, @profile)
  end

  # httpc re-sends a request answered 503 + Retry-After by itself — POST
  # included, and even after the caller already got {:error, :timeout}. Sexy
  # never re-sends behind the caller's back (429: Api.with_429_retry/1). The
  # switch exists since inets 9.6 (OTP 28.4); older httpc can't turn it off.
  defp no_autoretry, do: if(autoretry_switch?(), do: [autoretry: 0], else: [])

  defp autoretry_switch? do
    vsn = inets_vsn() |> to_string() |> String.split(".")
    Enum.map(vsn, &String.to_integer/1) >= [9, 6]
  end

  # nil until inets is loaded — the case for a request that runs before
  # anything started the profile (see httpc_request/4).
  defp inets_vsn do
    with nil <- Application.spec(:inets, :vsn) do
      _ = Application.load(:inets)
      Application.spec(:inets, :vsn)
    end
  end

  defp with_body(content, head, tail, send) when is_binary(content) do
    body = [head, content, tail]
    send.([], body, IO.iodata_length(body))
  end

  # Opened here, in the caller, so the handle is closed whatever httpc does;
  # httpc's handler process reads it by offset (pread).
  defp with_body({:path, path}, head, tail, send) do
    case File.open(path, [:read, :binary]) do
      {:ok, device} ->
        try do
          {:ok, size} = :file.position(device, :eof)
          length = IO.iodata_length(head) + size + IO.iodata_length(tail)
          headers = [{"content-length", Integer.to_string(length)}]
          send.(headers, {&next_chunk/1, [head, {device, 0, size}, tail]}, length)
        after
          File.close(device)
        end

      {:error, reason} ->
        {:error, {:file, reason}}
    end
  end

  # httpc body generator, run in the connection's handler process: the
  # multipart head, the file in pread chunks, the tail. Offsets live in the
  # accumulator, so a re-send from the original accumulator starts over.
  defp next_chunk([]), do: :eof
  defp next_chunk([{_device, _offset, 0} | rest]), do: next_chunk(rest)

  defp next_chunk([{device, offset, left} | rest]) do
    case :file.pread(device, offset, min(left, @chunk_size)) do
      {:ok, data} ->
        {:ok, data, [{device, offset + byte_size(data), left - byte_size(data)} | rest]}

      # File shrank or became unreadable mid-upload. Raising here would kill
      # httpc's handler without answering the caller; stopping short of the
      # Content-Length instead means the server never completes the request
      # and the caller gets {:error, :timeout}.
      _eof_or_error ->
        :eof
    end
  end

  defp next_chunk([iodata | rest]), do: {:ok, iodata, rest}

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
