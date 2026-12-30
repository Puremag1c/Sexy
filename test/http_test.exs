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

  # Answers a status line, then one header byte per 100 ms: every read returns
  # data, so a per-read idle timer (hackney 1.x recv_timeout, which hung on
  # this) never fires; only the whole-request deadline ends it.
  defp dripping_peer do
    {:ok, listen} =
      :gen_tcp.listen(0, [:binary, active: false, reuseaddr: true, ip: {127, 0, 0, 1}])

    {:ok, port} = :inet.port(listen)

    pid =
      spawn(fn ->
        {:ok, socket} = :gen_tcp.accept(listen)
        {:ok, _request} = :gen_tcp.recv(socket, 0, 5_000)
        :ok = :gen_tcp.send(socket, "HTTP/1.1 200 OK\r\nx-slow: ")
        drip(socket)
      end)

    :ok = :gen_tcp.controlling_process(listen, pid)
    on_exit(fn -> Process.exit(pid, :kill) end)
    port
  end

  defp drip(socket) do
    Process.sleep(100)
    if :gen_tcp.send(socket, "a") == :ok, do: drip(socket)
  end

  # Answers a request before its body is in, then never reads again: httpc sees
  # an idle connection and reuses it, but nothing more can be written to it.
  defp deaf_peer do
    {:ok, listen} =
      :gen_tcp.listen(
        0,
        [:binary, active: false, reuseaddr: true, recbuf: 4_096, ip: {127, 0, 0, 1}]
      )

    {:ok, port} = :inet.port(listen)

    pid =
      spawn(fn ->
        {:ok, socket} = :gen_tcp.accept(listen)
        {:ok, _head} = :gen_tcp.recv(socket, 0, 5_000)
        :ok = :gen_tcp.send(socket, "HTTP/1.1 200 OK\r\ncontent-length: 2\r\n\r\nok")
        Process.sleep(:infinity)
      end)

    :ok = :gen_tcp.controlling_process(listen, pid)
    on_exit(fn -> Process.exit(pid, :kill) end)
    port
  end

  @ok_response "HTTP/1.1 200 OK\r\ncontent-length: 2\r\n\r\nok"
  @busy_response "HTTP/1.1 503 Busy\r\nretry-after: 0\r\ncontent-length: 4\r\n\r\nbusy"

  # Keep-alive server. `script.(connection, nth_request)` returns the raw
  # response or :close. Reports {:request, connection, body} for every request
  # that arrived whole and {:incomplete, connection} for one that did not.
  defp scripted_peer(script) do
    # Without a word gen_tcp lets five connections wait to be taken. Of 24 that come at once Linux
    # resets one now and then.
    options = [:binary, active: false, reuseaddr: true, backlog: 128, ip: {127, 0, 0, 1}]
    {:ok, listen} = :gen_tcp.listen(0, options)

    {:ok, port} = :inet.port(listen)
    test = self()
    pid = spawn(fn -> accept_loop(listen, test, script, 1) end)
    :ok = :gen_tcp.controlling_process(listen, pid)
    on_exit(fn -> Process.exit(pid, :kill) end)
    port
  end

  # One process per connection: a half-sent request must not hold up the next.
  defp accept_loop(listen, test, script, conn) do
    {:ok, socket} = :gen_tcp.accept(listen)
    pid = spawn_link(fn -> receive(do: (:go -> serve(socket, test, script, conn, 1, ""))) end)
    :ok = :gen_tcp.controlling_process(socket, pid)
    send(pid, :go)
    accept_loop(listen, test, script, conn + 1)
  end

  defp serve(socket, test, script, conn, nth, buffer) do
    case read_request(socket, buffer) do
      {:ok, body, rest} ->
        send(test, {:request, conn, body})

        with response when is_binary(response) <- script.(conn, nth) do
          :ok = :gen_tcp.send(socket, response)
          serve(socket, test, script, conn, nth + 1, rest)
        end

      {:error, _closed} when buffer == "" ->
        send(test, {:incomplete, conn})
    end
  end

  # Bodies of the requests that reached the server whole, in order.
  defp whole_requests(acc \\ []) do
    receive do
      {:request, _conn, body} -> whole_requests([body | acc])
    after
      100 -> Enum.reverse(acc)
    end
  end

  defp read_request(socket, buffer) do
    with [head, rest] <- :binary.split(buffer, "\r\n\r\n"),
         [_, size] <- Regex.run(~r/content-length: *(\d+)/i, head),
         size = String.to_integer(size),
         true <- byte_size(rest) >= size do
      {body, more} = :erlang.split_binary(rest, size)
      {:ok, body, more}
    else
      _incomplete ->
        case :gen_tcp.recv(socket, 0, 5_000) do
          {:ok, data} -> read_request(socket, buffer <> data)
          {:error, _} = error -> error
        end
    end
  end

  defp elapsed_ms(fun) do
    t0 = System.monotonic_time(:millisecond)
    result = fun.()
    {System.monotonic_time(:millisecond) - t0, result}
  end

  defp wait_until(fun, tries \\ 200) do
    cond do
      fun.() ->
        :ok

      tries == 0 ->
        flunk("condition not reached in 2 s")

      true ->
        Process.sleep(10)
        wait_until(fun, tries - 1)
    end
  end

  # Who monitors this process. An open file does: it is a process of its own,
  # and closing it answers a moment before that process is gone.
  defp watchers do
    Process.sleep(50)
    {:monitored_by, watchers} = Process.info(self(), :monitored_by)
    for pid <- watchers, do: {pid, is_pid(pid) && Process.info(pid, :current_function)}
  end

  # unique_integer alone repeats between test runs that share a machine.
  defp tmp_path(name) do
    unique = "#{System.pid()}_#{System.unique_integer([:positive])}"
    Path.join(System.tmp_dir!(), "sexy_#{name}_#{unique}")
  end

  # httpc's idle keep-alive handler on 127.0.0.1:port. #session{} is {:session,
  # {{Host, Port}, HandlerPid}, _, _, _, _, queue_length, _, available}. httpc
  # lists a session first and marks it idle only after the caller has its answer.
  defp idle_handler(profile, port) do
    {sessions, _, _} = :httpc.which_sessions(profile)

    idle =
      for s <- sessions,
          {{_host, ^port}, pid} <- [elem(s, 1)],
          elem(s, 6) == 0 and elem(s, 8),
          do: pid

    case idle do
      [pid] -> pid
      _none_yet -> nil
    end
  end

  # Kills a profile's manager. httpc_profile_sup restarts it in place, under
  # the same name and with httpc's default options.
  defp restart_manager(profile) do
    name = :"httpc_#{profile}"
    old = Process.whereis(name)
    ref = Process.monitor(old)
    Process.exit(old, :kill)
    assert_receive {:DOWN, ^ref, _, _, _}
    wait_until(fn -> Process.whereis(name) not in [nil, old] end)
  end

  test "a peer that never answers the TLS handshake fails the call by its deadline" do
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
    tmp = tmp_path("http")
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

  test "an in-memory upload to a peer that stops reading fails via send_timeout too" do
    port = silent_peer(recbuf: 4_096)
    content = :binary.copy(<<0>>, 16 * 1024 * 1024)

    # Written as one send, a binary body sits in the port's queue where
    # send_timeout never arms, so the call waited out its ~131 s deadline and
    # the queued body kept going out after the error.
    {ms, result} =
      elapsed_ms(fn ->
        HTTP.post_multipart(
          "http://127.0.0.1:#{port}/x",
          [],
          {"document", "f.bin", content},
          300
        )
      end)

    assert {:error, reason} = result
    assert inspect(reason) =~ "timeout"
    assert ms < 10_000
  end

  # httpc writes to a reused connection from inside the profile manager's call:
  # without send_timeout this peer stopped every Bot API call for good.
  test "a peer that stops reading a reused connection doesn't stop the other calls" do
    :ok = HTTP.start_profile()
    # Shorter than the shipped 5 s, which "profile managers" pins.
    stalls = [nodelay: true, send_timeout: 300, send_timeout_close: true]
    if send_timeout?(:sexy), do: :ok = :httpc.set_options([socket_opts: stalls], :sexy)
    on_exit(fn -> HTTP.start_profile() end)

    deaf = deaf_peer()
    healthy = scripted_peer(fn _conn, _nth -> @ok_response end)
    body = :binary.copy("x", 16 * 1024 * 1024)
    url = "http://127.0.0.1:#{deaf}/x"

    assert {:ok, 200, "ok"} = HTTP.post(url, "application/json", body, 5_000)
    wait_until(fn -> idle_handler(:sexy, deaf) end)

    stuck = Task.async(fn -> HTTP.post(url, "application/json", "{}", 1_000) end)

    wait_until(fn ->
      Process.info(Process.whereis(:httpc_sexy), :current_function) ==
        {:current_function, {:gen, :do_call, 4}}
    end)

    other =
      Task.async(fn ->
        HTTP.post("http://127.0.0.1:#{healthy}/x", "application/json", "{}", 5_000)
      end)

    assert {:ok, {:ok, 200, "ok"}} = Task.yield(other, 3_000) || Task.shutdown(other)
    assert {:ok, {:error, _reason}} = Task.yield(stuck, 3_000) || Task.shutdown(stuck)
  end

  defp send_timeout?(profile) do
    {:ok, [socket_opts: opts]} = :httpc.get_options([:socket_opts], profile)
    Keyword.has_key?(opts, :send_timeout)
  end

  # A task killed at its own timeout is usually retried: the first copy must not
  # go on to complete behind its back.
  test "an upload stops when its caller dies" do
    {:ok, listen} =
      :gen_tcp.listen(
        0,
        [:binary, active: false, reuseaddr: true, recbuf: 4_096, ip: {127, 0, 0, 1}]
      )

    {:ok, port} = :inet.port(listen)
    test = self()

    peer =
      spawn_link(fn ->
        {:ok, socket} = :gen_tcp.accept(listen)
        {:ok, first} = :gen_tcp.recv(socket, 0, 5_000)
        send(test, :uploading)
        receive(do: (:read_on -> :ok))
        send(test, {:received, count_bytes(socket, byte_size(first))})
      end)

    size = 16 * 1024 * 1024
    upload = {"document", "f", :binary.copy(<<0>>, size)}

    caller =
      spawn(fn -> HTTP.post_multipart("http://127.0.0.1:#{port}/x", [], upload, 5_000) end)

    assert_receive :uploading, 5_000
    ref = Process.monitor(caller)
    Process.exit(caller, :kill)
    assert_receive {:DOWN, ^ref, _, _, _}
    send(peer, :read_on)

    assert_receive {:received, received}, 20_000
    assert received < size
  end

  defp count_bytes(socket, total) do
    case :gen_tcp.recv(socket, 0, 500) do
      {:ok, data} -> count_bytes(socket, total + byte_size(data))
      {:error, _no_more} -> total
    end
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

  # In two packets Telegram closes the connection now and then, see ssl_opts/0. Some 1400
  # bytes go into one. Only OTP 29 and later would send more by themselves.
  test "the first TLS message fits into one packet, with every key exchange still on offer" do
    port = handshake_peer(fn _conn -> :close end)
    assert {:error, _closed} = post_tls(port, 5_000)
    assert_received {:hello_size, size}
    assert size < 1_200

    assert Enum.sort(HTTP.ssl_opts()[:supported_groups]) == Enum.sort(:ssl.groups(:default))
  end

  # Telegram does this now and then, see reconnect/2.
  describe "a connection that fails before the request" do
    test "is opened once more, and only once" do
      port = handshake_peer(fn _conn -> :close end)

      assert {:error, {:failed_connect, _}} = post_tls(port, 5_000)
      assert_received {:hello, 1}
      assert_received {:hello, 2}
      refute_receive {:hello, 3}, 100
    end

    test "the second try has the time that is left, and its result is the answer" do
      port =
        handshake_peer(fn
          1 -> Process.sleep(400) && :close
          _again -> Process.sleep(:infinity)
        end)

      {ms, result} = elapsed_ms(fn -> post_tls(port, 1_600) end)

      assert_received {:hello, 2}
      assert inspect(result) =~ "timeout"
      assert ms < 1_900
    end

    # Opening may take 8 of the 15 seconds that a message has.
    test "one that isn't opened in time is tried once more too, if the call has time left" do
      port = handshake_peer(fn _conn -> Process.sleep(:infinity) end)

      {ms, result} = elapsed_ms(fn -> post_tls(port, 8_300) end)

      assert {:error, _timeout} = result
      assert_received {:hello, 1}
      assert_received {:hello, 2}
      assert ms < 9_000
    end

    test "but not if it has none" do
      port = handshake_peer(fn _conn -> Process.sleep(:infinity) end)

      assert {:error, _timeout} = post_tls(port, 300)
      assert_received {:hello, 1}
      refute_receive {:hello, 2}, 100
    end
  end

  defp post_tls(port, timeout),
    do: HTTP.post("https://127.0.0.1:#{port}/x", "application/json", "{}", timeout)

  # Tells the test of every first TLS message, `then` says what becomes of the connection.
  defp handshake_peer(then) do
    {:ok, listen} =
      :gen_tcp.listen(0, [:binary, active: false, reuseaddr: true, ip: {127, 0, 0, 1}])

    {:ok, port} = :inet.port(listen)
    test = self()

    pid = spawn(fn -> hello_loop(listen, test, then, 1) end)
    :ok = :gen_tcp.controlling_process(listen, pid)
    on_exit(fn -> Process.exit(pid, :kill) end)
    port
  end

  defp hello_loop(listen, test, then, conn) do
    {:ok, socket} = :gen_tcp.accept(listen)
    {:ok, <<22, _version::16, size::16, _hello::binary>>} = :gen_tcp.recv(socket, 0)
    send(test, {:hello, conn})
    send(test, {:hello_size, size})

    # On its own: a silent one must not hold up the next. It waits until the socket is its own,
    # as one that is closed by then can't be handed over.
    pid =
      spawn_link(fn ->
        receive(do: (:yours -> with(:close <- then.(conn), do: :gen_tcp.close(socket))))
      end)

    :ok = :gen_tcp.controlling_process(socket, pid)
    send(pid, :yours)
    hello_loop(listen, test, then, conn + 1)
  end

  test "ssl_opts trust castore's bundle, not the host's" do
    opts = HTTP.ssl_opts()
    assert opts[:verify] == :verify_peer
    assert opts[:cacertfile] == String.to_charlist(CAStore.file_path())
    refute Keyword.has_key?(opts, :cacerts)
    # Telegram's and GitHub's certificates are signed by an intermediate, and
    # some chains add a cross-signed root.
    assert opts[:depth] >= 2
    # Wildcard certificates (GitHub's download hosts) need the HTTPS rules.
    assert [match_fun: match] = opts[:customize_hostname_check]
    assert match.({:dns_id, ~c"a.example.com"}, {:dNSName, ~c"*.example.com"})
  end

  test "a CR/LF in the method is rejected before anything is sent" do
    {:ok, listen} = :gen_tcp.listen(0, [:binary, active: false, ip: {127, 0, 0, 1}])
    {:ok, port} = :inet.port(listen)
    :persistent_term.put({Sexy.Bot, :api_url}, "http://127.0.0.1:#{port}/bot1:T")
    on_exit(fn -> :persistent_term.erase({Sexy.Bot, :api_url}) end)

    method = "getMe?x=1\r\nX-Injected: 1"
    assert %{ok: false, description: "not sent" <> _} = Api.request(~s({}), method)

    # The client refuses it too, whoever calls it.
    assert %{ok: false, description: description} =
             Api.request_multipart(method, {"photo", "x", "x.jpg"}, %{})

    assert description =~ "invalid_uri"
    assert {:error, :timeout} = :gen_tcp.accept(listen, 200)
  end

  # A node that can't start them must fail at boot, not at the first message.
  test "Sexy.Bot starts the profiles before any call" do
    on_exit(fn -> HTTP.start_profile() end)

    for profile <- [:sexy, :sexy_upload] do
      _ = :inets.stop(:httpc, profile)
      :persistent_term.erase({HTTP, profile})
    end

    start_supervised!({Sexy.Bot.Config, token: "1:FAKE", session: __MODULE__})

    for profile <- [:sexy, :sexy_upload],
        do: assert(Process.alive?(:persistent_term.get({HTTP, profile})))
  end

  # Sexy.Bot (Config) starts the profiles; a consumer test that only sets the
  # api_url doesn't.
  test "a request starts the profiles when nothing else did" do
    for profile <- [:sexy, :sexy_upload] do
      _ = :inets.stop(:httpc, profile)
      :persistent_term.erase({HTTP, profile})
    end

    bypass = Bypass.open()
    Bypass.expect_once(bypass, "GET", "/x", &Plug.Conn.resp(&1, 200, "up"))

    log =
      capture_log(fn ->
        assert {:ok, 200, "up"} = HTTP.get("http://localhost:#{bypass.port}/x", [], 5_000)
      end)

    refute log =~ "restarted"
    assert {:ok, [max_keep_alive_length: 0]} = :httpc.get_options([:max_keep_alive_length], :sexy)
    assert {:ok, [socket_opts: [_ | _]]} = :httpc.get_options([:socket_opts], :sexy_upload)
  end

  # The managers' supervisor learns of a crash a moment after the callers do.
  # Unlinked, this manager dies without the supervisor ever knowing.
  test "a call in the middle of a manager crash gets an error, not an exception" do
    :ok = HTTP.start_profile()
    manager = Process.whereis(:httpc_sexy)

    on_exit(fn ->
      _ = :inets.stop(:httpc, :sexy)
      HTTP.start_profile()
    end)

    :sys.replace_state(manager, fn state ->
      true = Process.unlink(Process.whereis(:httpc_profile_sup))
      state
    end)

    ref = Process.monitor(manager)
    Process.exit(manager, :kill)
    assert_receive {:DOWN, ^ref, _, _, _}

    capture_log(fn ->
      assert HTTP.get("http://127.0.0.1:1/x", [], 1_000) == {:error, :httpc_manager_down}
    end)
  end

  test "a manager that is gone by the time of the call is started again, and the send goes out" do
    port = scripted_peer(fn _conn, _nth -> @ok_response end)
    :ok = HTTP.start_profile()
    :ok = :inets.stop(:httpc, :sexy)
    # Looks alive to the check before the call, so only the call finds out.
    :persistent_term.put({HTTP, :sexy}, self())

    url = "http://127.0.0.1:#{port}/x"

    log =
      capture_log(fn ->
        assert {:ok, 200, "ok"} = HTTP.post(url, "application/json", "message", 5_000)
      end)

    assert whole_requests() == ["message"]
    assert log =~ "httpc manager of profile :sexy restarted"
  end

  # Left open, each upload of a long-lived caller (a dispatcher partition) would
  # keep one more file.
  test "an upload closes its file, whether it succeeds or not" do
    tmp = tmp_path("close")
    File.write!(tmp, "content")
    on_exit(fn -> File.rm(tmp) end)
    ok = scripted_peer(fn _conn, _nth -> @ok_response end)
    before = watchers()

    for {port, expected} <- [{ok, {:ok, 200, "ok"}}, {silent_peer(), {:error, :timeout}}] do
      url = "http://127.0.0.1:#{port}/x"
      assert HTTP.post_multipart(url, [], {"document", "f", {:path, tmp}}, 300) == expected
      assert watchers() == before
    end
  end

  describe "proxy variables" do
    setup do
      names = ~w(HTTPS_PROXY https_proxy HTTP_PROXY http_proxy ALL_PROXY all_proxy)
      saved = Map.new(names, &{&1, System.get_env(&1)})
      Enum.each(names, &System.delete_env/1)

      on_exit(fn ->
        Enum.each(saved, fn
          {name, nil} -> System.delete_env(name)
          {name, value} -> System.put_env(name, value)
        end)
      end)
    end

    test "a non-empty HTTPS/ALL proxy variable is reported: Bot API requests don't use it" do
      for name <- ~w(HTTPS_PROXY https_proxy ALL_PROXY all_proxy) do
        System.put_env(name, "http://127.0.0.1:9")
        assert capture_log(fn -> assert :ok = HTTP.start_profile() end) =~ "#{name} is set"
        System.put_env(name, "")
        refute capture_log(fn -> assert :ok = HTTP.start_profile() end) =~ name
      end
    end

    # Bot API URLs are https: HTTP_PROXY never routed them, before 0.13 either.
    test "HTTP_PROXY alone is not reported" do
      System.put_env("HTTP_PROXY", "http://127.0.0.1:9")
      System.put_env("http_proxy", "http://127.0.0.1:9")

      log = capture_log(fn -> assert :ok = HTTP.start_profile() end)
      refute log =~ "is set"
    end
  end

  # Opening one takes longer than most calls. httpc keeps `max_sessions` of them, those that have
  # answered, and closes each above that after its call.
  test "connections are kept for the next calls, also if there are many at once" do
    port = scripted_peer(fn _conn, _nth -> Process.sleep(100) && @ok_response end)
    HTTP.start_profile()
    call = fn _ -> Task.async(fn -> HTTP.post(url(port), "text/plain", "{}", 5_000) end) end

    for at_once <- [20, 24, 24],
        answer <- 1..at_once |> Enum.map(call) |> Task.await_many(),
        do: assert({:ok, 200, "ok"} = answer)

    connections = for _ <- 1..68, do: assert_received({:request, _, _}) |> elem(1)
    assert connections |> Enum.uniq() |> length() <= 24
  end

  defp url(port), do: "http://127.0.0.1:#{port}/x"

  describe "profile managers" do
    setup do
      bypass = Bypass.open()
      Bypass.stub(bypass, "POST", "/x", &Plug.Conn.resp(&1, 200, "ok"))
      %{url: "http://localhost:#{bypass.port}/x", port: bypass.port}
    end

    test "a manager restarted in place gets Sexy's options back on the next request", %{
      url: url
    } do
      :ok = HTTP.start_profile()
      keys = [:max_sessions, :max_keep_alive_length, :keep_alive_timeout, :socket_opts]

      log =
        capture_log(fn ->
          restart_manager(:sexy)

          assert {:ok, defaults} = :httpc.get_options(keys, :sexy)
          assert defaults[:max_sessions] == 2
          assert defaults[:socket_opts] == []

          assert {:ok, 200, "ok"} = HTTP.post(url, "application/json", "{}", 5_000)

          assert {:ok, options} = :httpc.get_options(keys, :sexy)
          assert options[:max_sessions] == 256
          assert options[:max_keep_alive_length] == 0
          assert options[:keep_alive_timeout] == 20_000
          # Without nodelay every send waits an extra round trip: httpc writes
          # headers and body separately.
          assert options[:socket_opts] ==
                   [nodelay: true, send_timeout: 5_000, send_timeout_close: true]

          restart_manager(:sexy_upload)
          assert {:ok, [socket_opts: []]} = :httpc.get_options([:socket_opts], :sexy_upload)
          assert {:ok, 200, "ok"} = HTTP.post_multipart(url, [], {"document", "f", "x"}, 5_000)

          assert {:ok, [socket_opts: [send_timeout: 20_000, send_timeout_close: true]]} =
                   :httpc.get_options([:socket_opts], :sexy_upload)
        end)

      assert log =~ "httpc manager of profile :sexy restarted"
      assert log =~ "httpc manager of profile :sexy_upload restarted"
    end

    test "a manager that crashes during a call yields {:error, _}, not a raise", %{
      url: url,
      port: port
    } do
      assert {:ok, 200, "ok"} = HTTP.post(url, "application/json", "{}", 5_000)
      wait_until(fn -> idle_handler(:sexy, port) end)
      handler = idle_handler(:sexy, port)
      manager = Process.whereis(:httpc_sexy)

      # The natural trigger, ordered: the reused handler stops on a socket
      # error while the manager hands it the next request. The manager then
      # crashes inside its call, and :httpc.request raises a case_clause on
      # the reply; callers already queued behind it exit.
      :ok = :sys.suspend(handler)
      send(handler, {:tcp_error, :injected, :econnreset})

      log =
        capture_log(fn ->
          task = Task.async(fn -> HTTP.post(url, "application/json", "{}", 5_000) end)

          wait_until(fn ->
            Process.info(manager, :current_function) == {:current_function, {:gen, :do_call, 4}}
          end)

          :ok = :sys.resume(handler)
          assert {:error, :httpc_manager_down} = Task.await(task)
          # It answers first and dies then, so it may still be there.
          wait_until(fn -> Process.whereis(:httpc_sexy) not in [nil, manager] end)
          # The restarted manager is picked up like any other restart.
          assert {:ok, 200, "ok"} = HTTP.post(url, "application/json", "{}", 5_000)
        end)

      assert log =~ "restarted"
    end

    # The exit's reason quotes the queued #request{}: URL with the bot token,
    # body. Only a fixed tag may come back.
    test "a caller queued at a manager that dies gets a fixed error, not the request", %{
      port: port
    } do
      :ok = HTTP.start_profile()
      manager = Process.whereis(:httpc_sexy)
      :ok = :sys.suspend(manager)
      url = "http://localhost:#{port}/bot1:SECRET-TOKEN/sendMessage"

      task =
        Task.async(fn -> HTTP.post(url, "application/json", ~s({"text":"PRIVATE"}), 5_000) end)

      wait_until(fn -> elem(Process.info(manager, :message_queue_len), 1) >= 1 end)

      capture_log(fn ->
        Process.exit(manager, :kill)
        result = Task.await(task)
        assert result == {:error, :httpc_manager_down}
        refute inspect(result) =~ ~r/SECRET-TOKEN|PRIVATE/
      end)
    end
  end

  # httpc re-sends some requests by itself. Telegram may have executed the
  # first copy, so a second one must never arrive whole.
  describe "a send reaches the server at most once" do
    test "when a reused connection drops; the next send is unaffected" do
      port =
        scripted_peer(fn
          1, 2 -> :close
          _conn, _nth -> @ok_response
        end)

      url = "http://127.0.0.1:#{port}/x"

      assert {:ok, 200, "ok"} = HTTP.post(url, "application/json", "first", 5_000)
      wait_until(fn -> idle_handler(:sexy, port) end)
      assert {:error, :timeout} = HTTP.post(url, "application/json", "second", 500)
      assert {:ok, 200, "ok"} = HTTP.post(url, "application/json", "third", 5_000)

      assert whole_requests() == ["first", "second", "third"]
      # httpc did re-send it, without the body: the reason for all this.
      assert_receive {:incomplete, 2}
    end

    # OTP < 28.4 re-sends these and has no switch for it, newer ones are told
    # not to: the caller sees a timeout there and the 503 here.
    test "when it is answered 503 + Retry-After" do
      for send <- [
            &HTTP.post(&1, "application/json", "message", 500),
            &HTTP.post_multipart(&1, [], {"document", "f", "message"}, 500)
          ] do
        port =
          scripted_peer(fn
            1, 1 -> @busy_response
            _conn, _nth -> @ok_response
          end)

        assert send.("http://127.0.0.1:#{port}/x") in [{:ok, 503, "busy"}, {:error, :timeout}]
        assert [body] = whole_requests()
        assert body =~ "message"
      end
    end
  end

  test "a repeatable call on a reused connection that drops is re-sent by httpc and answered" do
    port =
      scripted_peer(fn
        1, 2 -> :close
        _conn, _nth -> @ok_response
      end)

    url = "http://127.0.0.1:#{port}/x"

    assert {:ok, 200, "ok"} = HTTP.post_repeatable(url, "application/json", "first", 5_000)
    wait_until(fn -> idle_handler(:sexy, port) end)
    assert {:ok, 200, "ok"} = HTTP.post_repeatable(url, "application/json", "second", 5_000)
    assert whole_requests() == ["first", "second", "second"]
  end

  # OTP reports a crashed httpc process with the request it held: the URL with
  # the bot token and the message.
  describe "crash reports of httpc processes" do
    # Every report as it leaves Sexy's filter, SASL ones included (Elixir's own
    # filter, which drops those by default, runs later).
    setup do
      test = self()
      _ = :logger.remove_primary_filter(:sexy_httpc)

      :ok =
        :logger.add_primary_filter(
          :capture,
          {fn event, _ -> send(test, {:log, event.msg}) && :ignore end, []}
        )

      on_exit(fn -> :logger.remove_primary_filter(:capture) end)
      :ok = HTTP.start_profile()
    end

    defp crash_reports(acc \\ []) do
      receive do
        {:log, {:report, %{label: {source, _} = label} = report}}
        when source in [:gen_server, :proc_lib, :supervisor] and label != {:supervisor, :progress} ->
          crash_reports([report | acc])

        {:log, _other} ->
          crash_reports(acc)
      after
        300 -> Enum.reverse(acc)
      end
    end

    defp assert_redacted(reports) do
      text = inspect(reports, limit: :infinity, printable_limit: :infinity)
      refute text =~ "SECRET-TOKEN"
      refute text =~ "PRIVATE"
      assert text =~ "redacted_by_sexy"
      # The reason of the crash stays.
      assert text =~ "econnreset"
    end

    test "a manager crash, with more requests queued behind it" do
      port = scripted_peer(fn _conn, _nth -> @ok_response end)
      url = "http://127.0.0.1:#{port}/bot1:SECRET-TOKEN/sendMessage"
      post = fn -> HTTP.post(url, "application/json", ~s({"text":"PRIVATE"}), 5_000) end

      capture_log(fn ->
        assert {:ok, 200, "ok"} = post.()
        wait_until(fn -> idle_handler(:sexy, port) end)
        handler = idle_handler(:sexy, port)
        manager = Process.whereis(:httpc_sexy)

        :ok = :sys.suspend(handler)
        send(handler, {:tcp_error, :injected, :econnreset})
        first = Task.async(post)

        wait_until(fn ->
          Process.info(manager, :current_function) == {:current_function, {:gen, :do_call, 4}}
        end)

        queued = Task.async(post)
        wait_until(fn -> elem(Process.info(manager, :message_queue_len), 1) >= 1 end)
        :ok = :sys.resume(handler)
        Task.await_many([first, queued])
      end)

      reports = crash_reports()

      assert Enum.any?(
               reports,
               &match?(%{label: {:gen_server, :terminate}, name: :httpc_sexy}, &1)
             )

      assert_redacted(reports)
    end

    # Breaks the connection `handler` holds and waits until it has logged that.
    defp break_connection(handler, message \\ {:tcp_error, :injected, :econnreset}) do
      ref = Process.monitor(handler)
      send(handler, message)
      assert_receive {:DOWN, ^ref, _, _, _}, 5_000
    end

    test "a connection that fails with a request in flight" do
      # The second request gets no answer, so the error arrives while it waits.
      port =
        scripted_peer(fn
          _conn, 1 -> @ok_response
          _conn, _nth -> Process.sleep(:infinity)
        end)

      url = "http://127.0.0.1:#{port}/bot1:SECRET-TOKEN/sendMessage"
      post = fn -> HTTP.post(url, "application/json", ~s({"text":"PRIVATE"}), 5_000) end

      capture_log(fn ->
        assert {:ok, 200, "ok"} = post.()
        assert_receive {:request, 1, _first}
        wait_until(fn -> idle_handler(:sexy, port) end)
        handler = idle_handler(:sexy, port)

        task = Task.async(post)
        assert_receive {:request, 1, _second}
        break_connection(handler)
        assert {:error, _reason} = Task.await(task)
      end)

      reports = crash_reports()
      assert Enum.any?(reports, &match?(%{label: {:gen_server, :terminate}}, &1))
      assert_redacted(reports)
    end

    # A mistake in httpc's own process is no report but the answer of the call, with all that
    # the process held.
    test "the answer of a call whose connection has crashed" do
      port =
        scripted_peer(fn
          _conn, 1 -> @ok_response
          _conn, _nth -> Process.sleep(:infinity)
        end)

      url = "http://127.0.0.1:#{port}/bot1:SECRET-TOKEN/sendMessage"
      post = fn -> HTTP.post(url, "application/json", ~s({"text":"PRIVATE"}), 5_000) end

      assert {:ok, 200, "ok"} = post.()
      assert_receive {:request, 1, _first}
      wait_until(fn -> idle_handler(:sexy, port) end)
      handler = idle_handler(:sexy, port)

      task = Task.async(post)
      assert_receive {:request, 1, _second}
      break_connection(handler, :nothing_it_knows)
      assert {:error, reason} = Task.await(task)

      text = inspect(reason, limit: :infinity, printable_limit: :infinity)
      refute text =~ "SECRET-TOKEN"
      refute text =~ "PRIVATE"
      # What has happened stays.
      assert text =~ "function_clause"
    end

    # What is half-read here is getUpdates: other people's messages.
    test "a connection that fails with an answer half-read" do
      port =
        scripted_peer(fn
          _conn, 1 -> @ok_response
          _conn, _nth -> ~s(HTTP/1.1 200 OK\r\ncontent-length: 500\r\n\r\n{"text":"PRIVATE)
        end)

      url = "http://127.0.0.1:#{port}/bot1:SECRET-TOKEN/getUpdates"
      poll = fn -> HTTP.post_repeatable(url, "application/json", "{}", 5_000) end

      capture_log(fn ->
        assert {:ok, 200, "ok"} = poll.()
        wait_until(fn -> idle_handler(:sexy, port) end)
        handler = idle_handler(:sexy, port)

        task = Task.async(poll)
        wait_until(fn -> inspect(:sys.get_state(handler), limit: :infinity) =~ "PRIVATE" end)
        break_connection(handler)
        assert {:error, _reason} = Task.await(task)
      end)

      reports = crash_reports()
      assert Enum.any?(reports, &match?(%{label: {:gen_server, :terminate}}, &1))
      assert_redacted(reports)
    end

    # A crash report also quotes the message being handled and the mailbox.
    test "pieces of an answer the crashed process had not read yet" do
      data = {:ssl, :socket, "PRIVATE"}

      report = %{
        label: {:proc_lib, :crash},
        report: [[messages: [data], reason: :econnreset], []]
      }

      task =
        Task.async(fn ->
          Process.put(:"$initial_call", {:httpc_handler, :init, 1})
          HTTP.redact_log(%{level: :error, msg: {:report, report}, meta: %{}}, [])
        end)

      assert %{msg: {:report, redacted}} = Task.await(task)
      assert_redacted([redacted])
    end

    # A supervisor's report quotes the request its dead connection started with.
    # The filter knows httpc's processes by their initial call.
    test "httpc's supervisors" do
      :ok = HTTP.start_profile()
      request = List.to_tuple([:request | List.duplicate("SECRET-TOKEN", 16)])
      child = {:httpc_handler, :start_link, [request]}
      details = [reason: :econnreset, offender: [mfargs: child]]
      report = %{label: {:supervisor, :child_terminated}, report: details}

      for name <- [:httpc_handler_sup, :httpc_profile_sup] do
        {:dictionary, dictionary} = Process.info(Process.whereis(name), :dictionary)

        task =
          Task.async(fn ->
            Process.put(:"$initial_call", dictionary[:"$initial_call"])
            HTTP.redact_log(%{level: :error, msg: {:report, report}, meta: %{}}, [])
          end)

        assert %{msg: {:report, redacted}} = Task.await(task)
        assert_redacted([redacted])
      end
    end

    # An app that restarts Logger or replaces the primary filters drops it.
    test "the filter is put back before the next request" do
      :ok = HTTP.start_profile()
      :ok = :logger.remove_primary_filter(:sexy_httpc)
      assert {:error, _reason} = HTTP.get("http://127.0.0.1:1/x", [], 1_000)
      assert List.keymember?(:logger.get_primary_config().filters, :sexy_httpc, 0)
    end

    # :ignore leaves the event as it is, for the other filters to decide; the
    # event itself would let it past an app's `filter_default: :stop`.
    test "events of other processes are none of its business" do
      report = %{label: {:gen_server, :terminate}, state: {:request, "theirs"}}
      assert HTTP.redact_log(%{level: :error, msg: {:report, report}, meta: %{}}, []) == :ignore
      assert HTTP.redact_log(%{level: :info, msg: {:string, "hi"}, meta: %{}}, []) == :ignore
    end
  end

  # Runs fun in a task whose :httpc.request/5 call is traced; returns the task
  # and the call's arguments as soon as httpc is called.
  defp traced(fun) do
    task = Task.async(fn -> receive(do: (:go -> fun.())) end)
    1 = :erlang.trace(task.pid, true, [:call, {:tracer, self()}])
    send(task.pid, :go)
    assert_receive {:trace, _, :call, {:httpc, :request, args}}, 5_000
    {task, args}
  end

  defp drain(fun, acc, chunks \\ []) do
    case fun.(acc) do
      :eof -> Enum.reverse(chunks)
      {:ok, data, acc} -> drain(fun, acc, [data | chunks])
    end
  end

  describe "what reaches :httpc" do
    setup do
      {:module, :httpc} = Code.ensure_loaded(:httpc)
      :erlang.trace_pattern({:httpc, :request, 5}, true, [:global])
      on_exit(fn -> :erlang.trace_pattern({:httpc, :request, 5}, false, [:global]) end)
    end

    # The outcome tests above can't tell these apart from their alternatives:
    # with a 300 ms deadline connect_timeout collapses into it, and a peer
    # with a self-signed root is rejected by the host store as well.
    test "Bot API calls: profile :sexy, castore trust, connect capped at 8 s" do
      bypass = Bypass.open()
      Bypass.expect_once(bypass, "POST", "/x", &Plug.Conn.resp(&1, 200, "ok"))
      url = "http://localhost:#{bypass.port}/x"

      {task, [:post, _request, http_opts, _opts, profile]} =
        traced(fn -> HTTP.post(url, "application/json", "{}", 20_000) end)

      assert profile == :sexy
      assert http_opts[:timeout] == 20_000
      assert http_opts[:connect_timeout] == 8_000
      assert http_opts[:ssl] == HTTP.ssl_opts()
      assert {:ok, 200, "ok"} = Task.await(task)
    end

    defp fake_bot_api do
      bypass = Bypass.open()
      previous = :persistent_term.get({Sexy.Bot, :api_url}, nil)
      :persistent_term.put({Sexy.Bot, :api_url}, "http://localhost:#{bypass.port}")

      on_exit(fn ->
        if previous,
          do: :persistent_term.put({Sexy.Bot, :api_url}, previous),
          else: :persistent_term.erase({Sexy.Bot, :api_url})
      end)

      Bypass.stub(bypass, "GET", "/getMe", &Plug.Conn.resp(&1, 200, ~s({"ok":true})))
      Bypass.stub(bypass, "POST", "/sendMessage", &Plug.Conn.resp(&1, 200, ~s({"ok":true})))
      Bypass.stub(bypass, "POST", "/getChat", &Plug.Conn.resp(&1, 200, ~s({"ok":true})))
      Bypass.stub(bypass, "POST", "/sendDocument", &Plug.Conn.resp(&1, 200, ~s({"ok":true})))
      Bypass.stub(bypass, "POST", "/getUpdates", &Plug.Conn.resp(&1, 200, ~s({"result":[]})))
    end

    # A call without a deadline is the hang 0.13.0 exists to remove. One that
    # Telegram may hold for 8 s of flood limit needs a longer deadline: see
    # @json_timeout in Api.
    test "Api: every call has its documented deadline" do
      fake_bot_api()
      document = {"document", "x", "f"}

      for {deadline, call} <- [
            {15_000, fn -> Api.send_message(1, "hi") end},
            {15_000, fn -> Api.request("{}", "getChat") end},
            {5_000, fn -> Api.get_me() end},
            {10_000, fn -> Api.get_updates(0) end},
            {20_000, fn -> Api.request_multipart("sendDocument", document, %{chat_id: 1}) end}
          ] do
        {task, [_method, _request, http_opts | _]} = traced(call)
        # Uploads add 1 ms per 128 bytes of the body.
        assert http_opts[:timeout] in deadline..(deadline + 10)
        assert http_opts[:connect_timeout] == min(deadline, 8_000)
        Task.await(task)
      end
    end

    test "Api: sends go out at most once, getUpdates may repeat" do
      fake_bot_api()

      {task, [:post, {_url, _headers, _type, body} | _]} =
        traced(fn -> Api.send_message(1, "hi") end)

      assert {generator, _start} = body
      assert is_function(generator, 1)
      assert %{ok: true} = Task.await(task)

      {task, [:post, {_url, _headers, _type, body} | _]} = traced(fn -> Api.get_updates(0) end)
      assert is_binary(body)
      assert {:ok, []} = Task.await(task)
    end

    test "uploads: profile :sexy_upload, own connection, sent in 64 KiB pieces" do
      # The manager is suspended, so httpc never starts the body generator: it
      # runs once, and it is driven here (preads by offset, from this process).
      :ok = HTTP.start_profile()
      :ok = :sys.suspend(:httpc_sexy_upload)
      on_exit(fn -> :sys.resume(:httpc_sexy_upload) end)
      port = silent_peer()
      url = "http://127.0.0.1:#{port}/x"
      content = :crypto.strong_rand_bytes(300_000)
      tmp = tmp_path("chunks")
      File.write!(tmp, content)
      on_exit(fn -> File.rm(tmp) end)

      for file <- [{:path, tmp}, content] do
        {task, [:post, {_url, headers, _type, {fun, acc}}, http_opts, opts, profile]} =
          traced(fn ->
            HTTP.post_multipart(url, [{"chat_id", "1"}], {"document", "f", file}, 5_000)
          end)

        assert profile == :sexy_upload
        assert {~c"connection", ~c"close"} in headers
        assert opts[:socket_opts] == [send_timeout: 5_000, send_timeout_close: true]
        {~c"content-length", length} = List.keyfind(headers, ~c"content-length", 0)
        length = List.to_integer(length)
        assert http_opts[:timeout] == 5_000 + div(length, 128)

        chunks = drain(fun, acc)
        assert Enum.all?(chunks, &(IO.iodata_length(&1) <= 65_536))
        assert IO.iodata_length(chunks) == length
        assert IO.iodata_to_binary(chunks) =~ content
        # A re-send by httpc starts the body over; there is nothing left to send.
        assert drain(fun, acc) == []

        Task.shutdown(task, :brutal_kill)
      end
    end

    test "uploads: nothing more is handed out once the call has returned" do
      url = "http://127.0.0.1:#{silent_peer()}/x"
      test = self()

      # The caller lives on: its death would stop the body as well.
      {task, [:post, {_url, _headers, _type, {fun, _start}} | _]} =
        traced(fn ->
          send(test, HTTP.post_multipart(url, [], {"document", "f", "x"}, 300))
          Process.sleep(:infinity)
        end)

      assert_receive {:error, :timeout}, 5_000
      assert fun.(["the next piece"]) == :eof
      Task.shutdown(task, :brutal_kill)
    end

    test "uploads: a file that shrinks on the way ends the body short, without a crash" do
      :ok = HTTP.start_profile()
      :ok = :sys.suspend(:httpc_sexy_upload)
      on_exit(fn -> :sys.resume(:httpc_sexy_upload) end)
      tmp = tmp_path("shrink")
      File.write!(tmp, :binary.copy("x", 200_000))
      on_exit(fn -> File.rm(tmp) end)

      {task, [:post, {_url, headers, _type, {fun, acc}} | _]} =
        traced(fn ->
          HTTP.post_multipart("http://127.0.0.1:9/x", [], {"document", "f", {:path, tmp}}, 5_000)
        end)

      File.write!(tmp, "x")
      {~c"content-length", length} = List.keyfind(headers, ~c"content-length", 0)
      assert IO.iodata_length(drain(fun, acc)) < List.to_integer(length)
      Task.shutdown(task, :brutal_kill)
    end
  end
end
