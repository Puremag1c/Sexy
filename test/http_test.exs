defmodule Sexy.HTTPTest do
  # Transport failure modes behind the 0.13.0 switch to OTP :httpc. On
  # hackney 1.x the first two blocked the caller forever (the Poller froze
  # with no log). Small timeouts keep these fast; the shipped values are
  # 5-20 s (see Sexy.Bot.Api moduledoc).
  use ExUnit.Case, async: false

  import ExUnit.CaptureLog

  alias Sexy.Bot.Api
  alias Sexy.HTTP

  # Accepts TCP connections and never reads or writes: a TLS ClientHello goes
  # unanswered and a request body is never consumed. Sockets stay open until
  # the test ends, so a timeout can't be mistaken for a closed connection.
  defp silent_peer(listen_opts \\ []) do
    {:ok, listen} =
      :gen_tcp.listen(
        0,
        [:binary, active: false, reuseaddr: true, ip: {127, 0, 0, 1}] ++ listen_opts
      )

    {:ok, port} = :inet.port(listen)
    holder = spawn(fn -> hold(listen, []) end)
    :ok = :gen_tcp.controlling_process(listen, holder)
    on_exit(fn -> send(holder, :stop) end)
    port
  end

  defp hold(listen, sockets) do
    case :gen_tcp.accept(listen, 50) do
      {:ok, socket} -> hold(listen, [socket | sockets])
      {:error, :timeout} -> receive(do: (:stop -> :ok), after: (0 -> hold(listen, sockets)))
    end
  end

  # Answers with headers promising 100 kB, then sends one byte per 100 ms:
  # every read makes progress, so only a whole-request deadline ends it.
  defp dripping_peer do
    {:ok, listen} =
      :gen_tcp.listen(0, [:binary, active: false, reuseaddr: true, ip: {127, 0, 0, 1}])

    {:ok, port} = :inet.port(listen)

    pid =
      spawn(fn ->
        {:ok, socket} = :gen_tcp.accept(listen)
        {:ok, _request} = :gen_tcp.recv(socket, 0, 5_000)
        :ok = :gen_tcp.send(socket, "HTTP/1.1 200 OK\r\ncontent-length: 100000\r\n\r\n{")
        drip(socket)
      end)

    :ok = :gen_tcp.controlling_process(listen, pid)
    on_exit(fn -> Process.exit(pid, :kill) end)
    port
  end

  defp drip(socket) do
    Process.sleep(100)
    if :gen_tcp.send(socket, " ") == :ok, do: drip(socket)
  end

  defp elapsed_ms(fun) do
    t0 = System.monotonic_time(:millisecond)
    result = fun.()
    {System.monotonic_time(:millisecond) - t0, result}
  end

  test "a peer that never answers the TLS handshake fails the call within connect_timeout" do
    port = silent_peer()

    {ms, result} =
      elapsed_ms(fn ->
        HTTP.post("https://127.0.0.1:#{port}/x", "application/json", "{}", 300)
      end)

    assert {:error, reason} = result
    assert inspect(reason) =~ "timeout"
    assert ms < 3_000
  end

  test "a peer that stops reading an upload fails it via send_timeout" do
    port = silent_peer(recbuf: 4_096)
    tmp = Path.join(System.tmp_dir!(), "sexy_http_#{System.unique_integer([:positive])}.bin")
    File.write!(tmp, :binary.copy(<<0>>, 16 * 1024 * 1024))
    on_exit(fn -> File.rm(tmp) end)

    # 300 ms of no progress on the socket. The size-scaled deadline would be
    # ~131 s here, so returning fast proves send_timeout is what fired.
    {ms, result} =
      elapsed_ms(fn ->
        HTTP.post_multipart(
          "http://127.0.0.1:#{port}/x",
          [],
          {"document", "f.bin", {:path, tmp}},
          300
        )
      end)

    assert {:error, reason} = result
    assert inspect(reason) =~ "timeout"
    assert ms < 10_000
  end

  test "a response that trickles in is cut off at the deadline" do
    port = dripping_peer()

    {ms, result} =
      elapsed_ms(fn -> HTTP.post("http://127.0.0.1:#{port}/x", "application/json", "{}", 300) end)

    assert {:error, :timeout} = result
    assert ms < 3_000
  end

  test "a certificate outside castore's bundle is rejected" do
    # Explicit key + digest: pkix_test_data's defaults give a server that
    # fails every TLS 1.3 handshake (no_suitable_signature_algorithm).
    cert = [key: {:namedCurve, :secp256r1}, digest: :sha256]
    chain = %{root: cert, intermediates: [cert], peer: cert}

    %{server_config: server_config} =
      :public_key.pkix_test_data(%{server_chain: chain, client_chain: chain})

    {:ok, listen} = :ssl.listen(0, server_config ++ [reuseaddr: true, active: false])
    {:ok, {_, port}} = :ssl.sockname(listen)
    acceptor = spawn(fn -> handshake_loop(listen) end)
    :ok = :ssl.controlling_process(listen, acceptor)
    on_exit(fn -> Process.exit(acceptor, :kill) end)

    # Control: the server itself is healthy, so the failure below is trust.
    assert {:ok, _} =
             :ssl.connect(~c"127.0.0.1", port, [verify: :verify_none, active: false], 5_000)

    assert {:error, reason} = HTTP.get("https://127.0.0.1:#{port}/x", [], 5_000)
    assert inspect(reason) =~ "unknown_ca"
  end

  defp handshake_loop(listen) do
    {:ok, socket} = :ssl.transport_accept(listen)
    _ = :ssl.handshake(socket, 5_000)
    handshake_loop(listen)
  end

  test "ssl_opts trust castore's bundle, not the host's" do
    opts = HTTP.ssl_opts()
    assert opts[:verify] == :verify_peer
    assert opts[:cacertfile] == String.to_charlist(CAStore.file_path())
    refute Keyword.has_key?(opts, :cacerts)
  end

  test "a CR/LF in the method is rejected before anything is sent" do
    {:ok, listen} = :gen_tcp.listen(0, [:binary, active: false, ip: {127, 0, 0, 1}])
    {:ok, port} = :inet.port(listen)
    :persistent_term.put({Sexy.Bot, :api_url}, "http://127.0.0.1:#{port}/bot1:T")
    on_exit(fn -> :persistent_term.erase({Sexy.Bot, :api_url}) end)

    assert %{"ok" => false, "description" => description} =
             Api.request(~s({}), "getMe?x=1\r\nX-Injected: 1")

    assert description =~ "invalid_uri"
    assert {:error, :timeout} = :gen_tcp.accept(listen, 200)
  end

  test "a request starts the :sexy profile when nothing else did" do
    _ = :inets.stop(:httpc, :sexy)
    bypass = Bypass.open()
    Bypass.expect_once(bypass, "GET", "/x", &Plug.Conn.resp(&1, 200, "up"))

    assert {:ok, 200, "up"} = HTTP.get("http://localhost:#{bypass.port}/x", [], 5_000)
  end

  test "a non-empty proxy variable is reported: Bot API requests don't use it" do
    System.put_env("HTTPS_PROXY", "http://127.0.0.1:9")
    System.put_env("ALL_PROXY", "")

    on_exit(fn ->
      System.delete_env("HTTPS_PROXY")
      System.delete_env("ALL_PROXY")
    end)

    log = capture_log(fn -> assert :ok = HTTP.start_profile() end)
    assert log =~ "HTTPS_PROXY is set"
    refute log =~ "ALL_PROXY"
  end
end
