defmodule Sexy.Bot.WebhookTest do
  # The whole bot with a webhook. What Telegram does was read in its server's source
  # (telegram-bot-api, WebhookActor.cpp): it repeats an update until the answer is 2xx, waits
  # as long as Retry-After says, and holds back the later ones of the chat meanwhile.
  use ExUnit.Case, async: false

  import ExUnit.CaptureLog
  import Plug.Conn
  import Plug.Test, only: [conn: 3]

  alias Sexy.Bot.{Config, Poller, Updates, Webhook}
  alias Sexy.Bot.Webhook.Fields

  @moduletag :capture_log
  @url "https://example.com/telegram"
  @key "a key of the app, 32 characters.."

  # Telegram's side: which webhook each token has.
  defmodule Telegram do
    use Agent

    def start_link(_),
      do: Agent.start_link(fn -> %{hooks: %{}, calls: [], fail: 0} end, name: __MODULE__)

    def call(token, method, params) do
      Agent.get_and_update(__MODULE__, fn s ->
        s = %{s | calls: s.calls ++ [{token, method, params}]}
        answer(s, token, method, params)
      end)
    end

    defp answer(%{fail: n} = s, _token, "setWebhook", _) when n > 0,
      do:
        {{400, %{ok: false, error_code: 400, description: "Bad Request: bad webhook: no answer"}},
         %{s | fail: n - 1}}

    # As Telegram: the same address again changes nothing, its last error stays.
    defp answer(s, token, "setWebhook", %{"url" => url}) do
      hook =
        case s.hooks[token] do
          %{url: ^url} = old -> old
          _ -> %{url: url}
        end

      {{200, %{ok: true, result: true}}, put_in(s.hooks[token], hook)}
    end

    defp answer(s, token, "deleteWebhook", _),
      do: {{200, %{ok: true, result: true}}, put_in(s.hooks[token], nil)}

    defp answer(s, token, "getWebhookInfo", _) do
      case s.hooks[token] do
        :no_answer -> {{502, %{ok: false, error_code: 502, description: "Bad Gateway"}}, s}
        :revoked -> {{401, %{ok: false, error_code: 401, description: "Unauthorized"}}, s}
        look when is_function(look) -> {{200, %{ok: true, result: look.()}}, s}
        hook -> {{200, %{ok: true, result: hook || %{url: ""}}}, s}
      end
    end

    defp answer(s, token, "getUpdates", _) do
      if s.hooks[token],
        do:
          {{409,
            %{
              ok: false,
              error_code: 409,
              description:
                "Conflict: can't use getUpdates method while webhook is active; use deleteWebhook to delete the webhook first"
            }}, s},
        else: {{200, %{ok: true, result: []}}, s}
    end

    defp answer(s, _, _, _), do: {{200, %{ok: true, result: %{message_id: 1}}}, s}

    def fail(times), do: Agent.update(__MODULE__, &%{&1 | fail: times})
    def hook(token, info), do: Agent.update(__MODULE__, &put_in(&1.hooks[token], info))
    def hook(token), do: Agent.get(__MODULE__, & &1.hooks[token])

    def calls(method),
      do: Agent.get(__MODULE__, fn s -> for {t, ^method, p} <- s.calls, do: {t, p} end)
  end

  defmodule Session do
    @behaviour Sexy.Bot.Session

    @impl true
    def handle_message(%{update_id: id, message: %{text: text}}) do
      say({:started, id, Sexy.Bot.current_bot()})
      act(text)
      say({:done, id})
    end

    defp act("sleep " <> ms), do: ms |> String.to_integer() |> Process.sleep()
    defp act("die"), do: Process.exit(self(), :kill)
    defp act("close"), do: :ok = Sexy.Bot.close(Sexy.Bot.current_bot())

    defp act("close late") do
      Process.sleep(2_300)
      act("close")
    end

    # Until the test lets it go.
    defp act("hang") do
      say({:hangs, self()})

      receive do
        :go -> :ok
      end
    end

    defp act("raise"), do: raise("boom")
    defp act(_), do: :ok

    defp say(message), do: send(:persistent_term.get(__MODULE__), message)

    @impl true
    def get_message_id(_), do: nil
    @impl true
    def on_message_sent(_, _, _, _), do: :ok
    @impl true
    def handle_command(_), do: :ok
    @impl true
    def handle_query(_), do: :ok
    @impl true
    def handle_chat_member(_), do: :ok
  end

  setup do
    bypass = Bypass.open()
    start_supervised!(Telegram)
    :persistent_term.put(Session, self())

    for token <- ["1:x", "2:x"],
        do: Registry.delete_meta(Sexy.Bot.Registry, {:offset, Config.id(token)})

    Bypass.stub(bypass, :any, :any, fn conn ->
      ["bot" <> token, method] = conn.path_info
      {:ok, body, conn} = read_body(conn)

      {status, answer} =
        Telegram.call(token, method, if(body == "", do: %{}, else: Jason.decode!(body)))

      resp(conn, status, Jason.encode!(answer))
    end)

    Application.put_env(:sexy, :webhook_secret, @key)

    on_exit(fn ->
      for key <- [:webhook, :webhook_secret], do: Application.delete_env(:sexy, key)
    end)

    %{api: "http://localhost:#{bypass.port}"}
  end

  defp start(api, opts \\ []) do
    opts = Keyword.merge([token: "1:x", session: Session, api_url: api, webhook: @url], opts)
    pid = start_supervised!({Sexy.Bot, opts})
    token = opts[:token]

    if opts[:webhook],
      do: wait_until(fn -> Telegram.hook(token) != nil and looked?(opts[:name]) end)

    pid
  end

  # The keeper has asked Telegram once how the webhook is doing.
  defp looked?(bot), do: :sys.get_state(keeper(bot)).seen != nil

  # The queue of a chat.
  defp queue(chat, bot \\ nil),
    do:
      GenServer.whereis(
        {:via, PartitionSupervisor, {Config.process(bot, Sexy.Bot.Dispatchers), chat}}
      )

  defp update(id, text \\ "hi", chat \\ 1),
    do: %{update_id: id, message: %{text: text, chat: %{id: chat}}}

  defp secret(token \\ "1:x"),
    do: List.last(for {^token, p} <- Telegram.calls("setWebhook"), do: p["secret_token"])

  defp post(update, secret \\ secret()), do: post_raw(Jason.encode!(update), secret)

  # As Phoenix does it: the body is read before the webhook gets the request.
  defp post_parsed(update, parsers \\ [:json]) do
    opts = Plug.Parsers.init(parsers: parsers, pass: ["*/*"], json_decoder: Jason)

    conn(:post, "/", Jason.encode!(update))
    |> put_req_header("content-type", "application/json")
    |> put_req_header("x-telegram-bot-api-secret-token", secret())
    |> Plug.Parsers.call(opts)
    |> Webhook.call([])
  end

  defp post_raw(body, secret) do
    conn(:post, "/", body)
    |> put_req_header("content-type", "application/json")
    |> then(
      &if secret, do: put_req_header(&1, "x-telegram-bot-api-secret-token", secret), else: &1
    )
    |> Webhook.call(Webhook.init([]))
  end

  defp keeper(bot \\ nil), do: GenServer.whereis(Config.process(bot, Sexy.Bot.Webhook.Keeper))

  # A round of the keeper without waiting for its time.
  defp check(bot \\ nil) do
    send(keeper(bot), :check)
    :sys.get_state(keeper(bot))
  end

  defp wait_until(fun, tries \\ 200) do
    unless fun.() do
      if tries == 0, do: flunk("condition not met in time")
      Process.sleep(10)
      wait_until(fun, tries - 1)
    end
  end

  describe "the start" do
    test "tells Telegram the address and a secret, and doesn't poll", %{api: api} do
      start(api)

      assert [{"1:x", %{"url" => @url, "secret_token" => secret, "allowed_updates" => []}}] =
               Telegram.calls("setWebhook")

      assert secret =~ ~r/^[A-Za-z0-9_-]{43}$/
      Process.sleep(150)
      assert Telegram.calls("getUpdates") == []
    end

    test "takes the address of the configuration, for every bot", %{api: api} do
      Application.put_env(:sexy, :webhook, @url)
      start_supervised!({Sexy.Bot, name: :listed, token: "1:x", session: Session, api_url: api})
      start_supervised!(Sexy.Bots)
      {:ok, 2} = Sexy.Bot.open(token: "2:x", session: Session, api_url: api)

      wait_until(fn ->
        Telegram.hook("1:x") == %{url: @url} and Telegram.hook("2:x") == %{url: @url}
      end)
    end

    test "one bot may differ from the configuration", %{api: api} do
      Application.put_env(:sexy, :webhook, @url)
      start_supervised!({Sexy.Bot, token: "1:x", session: Session, api_url: api, webhook: false})
      wait_until(fn -> Telegram.calls("getUpdates") != [] end)
      assert Telegram.calls("setWebhook") == []
    end

    test "an address that is none raises, wherever it stands", %{api: api} do
      opts = [token: "1:x", session: Session, api_url: api]

      for bad <- ["", "example.com/telegram", 5],
          do:
            assert_raise(ArgumentError, ~r/webhook/, fn ->
              Sexy.Bot.start_link([webhook: bad] ++ opts)
            end)

      Application.put_env(:sexy, :webhook, "")
      assert_raise ArgumentError, ~r/webhook/, fn -> Sexy.Bot.start_link(opts) end
    end

    test "needs a key of the app, wherever the address stands", %{api: api} do
      opts = [token: "1:x", session: Session, api_url: api]
      start_supervised!(Sexy.Bots)

      too_short = String.slice(@key, 0, 31)

      for bad <- [nil, "", String.duplicate(" ", 40), too_short, ~c"#{@key}", 5],
          set <- [:option, :config] do
        Application.put_env(:sexy, :webhook_secret, bad)
        if set == :config, do: Application.put_env(:sexy, :webhook, @url)
        opts = if set == :option, do: [webhook: @url] ++ opts, else: opts

        for start <- [&Sexy.Bot.start_link/1, &Sexy.Bot.open/1] do
          error =
            assert_raise ArgumentError, ~r/runtime.exs: .*webhook_secret: .*openssl/, fn ->
              start.(opts)
            end

          shown = if is_binary(bad), do: String.trim(bad), else: inspect(bad)
          refute shown != "" and error.message =~ shown
        end

        Application.delete_env(:sexy, :webhook)
      end

      stop_supervised!(Sexy.Bots)
      # As long as it has to be, or random bytes. A bot that polls needs none.
      Application.put_env(:sexy, :webhook_secret, too_short <> ".")
      start(api)
      stop_supervised!(Sexy.Bot)
      Application.put_env(:sexy, :webhook_secret, :crypto.strong_rand_bytes(48))
      start(api)
      stop_supervised!(Sexy.Bot)
      Application.delete_env(:sexy, :webhook_secret)
      start_supervised!({Sexy.Bot, opts})
      wait_until(fn -> Telegram.calls("getUpdates") != [] end)
    end

    test "the secret is the same each time, and another with another key or token", %{api: api} do
      {secrets, log} =
        with_log([level: :debug], fn ->
          for {token, key} <- [{"1:x", @key}, {"1:x", @key}, {"1:x", @key <> "."}, {"1:y", @key}] do
            Application.put_env(:sexy, :webhook_secret, key)
            start(api, token: token)
            stop_supervised!(Sexy.Bot)
            secret(token)
          end
        end)

      assert [same, same, other_key, other_token] = secrets
      assert length(Enum.uniq([same, other_key, other_token])) == 3
      for hidden <- [@key, same], do: refute(log =~ hidden)
    end

    # The key is there to be changed, and Config may crash a year after that.
    test "keeps its secret for as long as it runs, with another key in the configuration too",
         %{api: api} do
      start(api)
      Application.put_env(:sexy, :webhook_secret, "another" <> @key)
      config = Process.whereis(Config)
      Process.exit(config, :kill)
      wait_until(fn -> Process.whereis(Config) not in [nil, config] and Config.get(:webhook) end)
      assert Config.get(:webhook) == {@url, secret()}
      assert post(update(10)).status == 200
    end

    test "goes on trying while Telegram refuses, the site may start later", %{api: api} do
      Telegram.fail(1)

      log =
        capture_log(fn ->
          start_supervised!(
            {Sexy.Bot, token: "1:x", session: Session, api_url: api, webhook: @url}
          )

          wait_until(fn -> Telegram.calls("setWebhook") != [] end)
          :sys.get_state(keeper())

          assert %{last_ok_at: nil, last_error: "Bad Request: bad webhook: no answer"} =
                   Sexy.Bot.health()

          send(keeper(), :register)
          wait_until(fn -> Telegram.hook("1:x") end)
        end)

      :sys.get_state(keeper())
      assert log =~ "bad webhook: no answer"
      assert %{last_ok_at: %DateTime{}} = Sexy.Bot.health()
    end
  end

  describe "an update" do
    test "is answered once it is handled, by the same callbacks", %{api: api} do
      start(api)
      conn = post(update(10, "sleep 100"))
      assert conn.status == 200
      assert_received {:started, 10, nil}
      assert_received {:done, 10}
    end

    test "comes through after Plug.Parsers too, as in Phoenix", %{api: api} do
      start(api)

      for {parsers, id} <- [{[:urlencoded, :json], 10}, {[:urlencoded], 11}] do
        assert post_parsed(update(id), parsers).status == 200
        assert_received {:done, ^id}
      end
    end

    test "without the right secret is refused unread", %{api: api} do
      start(api)

      for secret <- [nil, "", "wrong", "1:x", secret() <> "x"],
          do: assert(post_raw("no json", secret).status == 401)

      # Whoever adds a second one doesn't know which of them counts.
      twice = List.duplicate({"x-telegram-bot-api-secret-token", secret()}, 2)
      assert Webhook.call(%{conn(:post, "/", "no json") | req_headers: twice}, []).status == 401

      assert conn(:get, "/", "") |> Webhook.call([]) |> Map.get(:status) == 405
      refute_received {:started, _, _}
    end

    test "has the keys that a polled one has" do
      markup = %{"inline_keyboard" => [[%{"text" => "Go", "callback_data" => "/go"}]]}

      message = %{
        "chat" => %{"id" => 5},
        "entities" => [%{"offset" => 0}],
        "reply_markup" => markup
      }

      update = %{"update_id" => 1, "message" => message, "photo" => [1, nil, true, 1.5]}
      assert Fields.to_atoms(update) == Sexy.Utils.strip(update)
    end

    # The list itself is asked too: a VM that has just compiled it has the atoms anyway. The
    # last name isn't on Telegram's page, but Telegram sends it.
    test "has atoms for all that Telegram sends, whatever code is loaded" do
      for name <- ~w(guest_bot_caller_user suggested_post_approval_failed forward_from_chat) do
        assert name in Fields.names()
        assert [key] = Map.keys(Fields.to_atoms(%{name => 1}))
        assert is_atom(key), "#{name} has stayed a string"
      end

      # Newer than the list, but the app has it in its code.
      refute "a_field_of_tomorrow" in Fields.names()
      assert Fields.to_atoms(%{"a_field_of_tomorrow" => 1}) == %{a_field_of_tomorrow: 1}
    end

    # As with `json_decoder: {Jason, :decode!, [[floats: :decimals]]}` of Plug.Parsers.
    test "may have structs for values, if the parser of the app makes some" do
      update = %{"location" => %{"latitude" => ~D[2026-12-30]}}
      assert Fields.to_atoms(update) == %{location: %{latitude: ~D[2026-12-30]}}
    end

    # An atom is there for good, and the VM ends when there are too many.
    test "makes no atom of a name that nobody knows, and is handled", %{api: api} do
      start(api)
      [a, b, c] = for _ <- 1..3, do: "n" <> Base.encode16(:crypto.strong_rand_bytes(8))
      too_long = String.duplicate("n", 300)
      unknown = %{a => [%{b => 1, "text" => "x"}], c => nil, too_long => 2}
      assert post(Map.merge(update(10), unknown)).status == 200
      assert post_parsed(Map.merge(update(11), unknown)).status == 200
      for id <- [10, 11], do: assert_received({:done, ^id})

      for name <- [a, b, c],
          do: assert_raise(ArgumentError, fn -> String.to_existing_atom(name) end)

      assert Fields.to_atoms(unknown) == %{a => [%{b => 1, text: "x"}], c => nil, too_long => 2}
    end

    test "that is none gets no place in a queue", %{api: api} do
      start(api)

      for body <- ["no json", "[]", "{}", ~s({"update_id":"5"})],
          do: assert(post_raw(body, secret()).status == 400)

      assert post_raw(String.duplicate(" ", 2_000_000), secret()).status == 413
    end

    test "that comes again isn't handled again", %{api: api} do
      start(api)
      assert post(update(10)).status == 200
      assert_received {:started, 10, _}
      assert post(update(10)).status == 200
      refute_received {:started, 10, _}
    end

    test "whose handler raises counts as handled, as with polling", %{api: api} do
      start(api)
      assert post(update(10, "raise")).status == 200
      assert post(update(10, "raise")).status == 200
      assert_received {:started, 10, _}
      refute_received {:started, 10, _}
    end

    test "with a slow handler is put off, and is handled once", %{api: api} do
      start(api)
      started = System.monotonic_time(:millisecond)
      conn = post(update(10, "sleep 2500"))
      assert conn.status == 425
      assert get_resp_header(conn, "retry-after") == ["1"]
      assert (System.monotonic_time(:millisecond) - started) in 1_900..2_400

      # Telegram comes again. Only the request that brings an update waits for it: a quiet
      # bot has one connection from Telegram, and every wait keeps the other chats from it.
      {us, conn} = :timer.tc(fn -> post(update(10, "sleep 2500")) end)
      assert conn.status == 425
      assert us < 300_000
      assert_receive {:done, 10}, 1_000
      # The queue says so once the process of the handler has ended.
      wait_until(fn -> Updates.done?(10) end)
      assert post(update(10, "sleep 2500")).status == 200
      assert_received {:started, 10, _}
      refute_received {:started, 10, _}
    end

    test "twice at the same moment is handled once", %{api: api} do
      start(api)
      s = secret()

      for id <- 1..50 do
        answers =
          for(_ <- 1..3, do: Task.async(fn -> post(update(id), s).status end))
          |> Task.await_many()

        # 425 for one that asks before the first has passed the update on.
        assert 200 in answers and answers -- [200, 200, 200, 425, 425] == []
        assert post(update(id), s).status == 200
        assert_received {:started, ^id, _}
        refute_received {:started, ^id, _}
      end
    end

    test "that kills its process is tried twice and no third time", %{api: api} do
      start(api)

      log =
        capture_log(fn ->
          assert post(update(10, "die")).status == 200
          assert post(update(10, "die")).status == 200
        end)

      assert_received {:started, 10, _}
      assert_received {:started, 10, _}
      refute_received {:started, 10, _}
      assert log =~ "killed the process of its handler twice"
      # The others go on.
      assert post(update(11)).status == 200
    end

    test "taken over from a dead process by two at once is handled by one", %{api: api} do
      start(api)
      s = secret()

      for id <- 1..30 do
        {dead, ref} = spawn_monitor(fn -> :ok end)
        assert_receive {:DOWN, ^ref, _, _, _}
        :ets.insert(Config.get(:updates), {id, dead, 1, :open, nil, 0, :infinity})
        for(_ <- 1..4, do: Task.async(fn -> post(update(id), s).status end)) |> Task.await_many()
        assert_received {:started, ^id, _}
        refute_received {:started, ^id, _}
      end
    end

    # A web server ends the process of a request when the client hangs up, wherever it stands.
    test "whose request has ended before it was queued is handled when it comes again",
         %{api: api} do
      start(api)
      cut_off(fn -> Updates.take?(10, 60_000) end)
      assert post(update(10)).status == 200
      assert_received {:started, 10, _}
    end

    test "whose request has ended right after that is at work, like any other", %{api: api} do
      start(api)
      queue = queue(1)

      cut_off(fn ->
        Updates.take?(10, 60_000)

        GenServer.cast(
          queue,
          {:dispatch, 10, fn -> Session.handle_message(update(10, "hang")) end}
        )
      end)

      assert_receive {:hangs, handler}, 1_000
      assert post(update(10, "hang")).status == 425
      # The keeper sees what a handler that hangs holds up by the queue it is in.
      assert Updates.holder(10) == queue
      wait_until(fn -> Updates.let_go_many(1, 1) == 1 end)
      send(handler, :go)
      assert_receive {:done, 10}, 1_000
      wait_until(fn -> Updates.done?(10) end)
      assert post(update(10, "hang")).status == 200
      assert_received {:started, 10, _}
      refute_received {:started, 10, _}
    end

    test "that is queued twice, as its first request has ended, is handled once", %{api: api} do
      start(api)
      s = secret()
      queue = queue(1)
      first = Task.async(fn -> post(update(9, "hang"), s).status end)
      assert_receive {:hangs, handler}, 1_000

      cut_off(fn ->
        Updates.take?(10, 60_000)
        GenServer.cast(queue, {:dispatch, 10, fn -> Session.handle_message(update(10)) end})
      end)

      again = Task.async(fn -> post(update(10), s).status end)
      wait_until(fn -> Updates.holder(10) == queue end)
      send(handler, :go)
      assert Task.await_many([first, again]) == [200, 200]
      GenServer.call(queue, :finish)
      assert_received {:started, 10, _}
      refute_received {:started, 10, _}
    end

    # A request may be ended after each of its steps. With the last two the other way round no
    # test would fail by itself, only now and then an update would be stuck for good.
    test "stands in the queue before it is the queue's", %{api: api} do
      start(api)
      request = spawn(fn -> receive do: (:go -> Poller.hand_out(update(10))) end)
      calls = [{Updates, :take?, 2}, {Updates, :hand_over, 2}]
      for call <- calls, do: :erlang.trace_pattern(call, true, [])
      :erlang.trace(request, true, [:call, :send])
      send(request, :go)
      assert steps(request) == [:take?, :queued, :hand_over]
      for call <- calls, do: :erlang.trace_pattern(call, false, [])
    end

    defp steps(request) do
      receive do
        {:trace, ^request, :call, {Updates, name, _}} -> [name | steps(request)]
        {:trace, ^request, :send, {_, {:dispatch, _, _}}, _} -> [:queued | steps(request)]
        {:trace, ^request, :send, _, _} -> steps(request)
      after
        500 -> []
      end
    end

    test "is handed over by nobody but its holder", %{api: api} do
      start(api)
      row = {10, spawn(fn -> :ok end), 1, :open, nil, 0, :infinity}
      :ets.insert(Config.get(:updates), row)
      Updates.hand_over(10, self())
      assert :ets.lookup(Config.get(:updates), 10) == [row]
    end

    test "is taken over from a dead process by one, however many ask at once", %{api: api} do
      start(api)
      {dead, ref} = spawn_monitor(fn -> :ok end)
      assert_receive {:DOWN, ^ref, _, _, _}
      ids = Enum.to_list(1..3_000)

      :ets.insert(
        Config.get(:updates),
        for(id <- ids, do: {id, dead, 1, :open, nil, 0, :infinity})
      )

      test = self()

      for _ <- 1..4 do
        spawn_link(fn ->
          send(test, {:taken, Enum.filter(ids, &Updates.take?(&1, 60_000))})
          # What a dead one has taken could be taken over once more.
          Process.sleep(:infinity)
        end)
      end

      taken = for _ <- 1..4, do: assert_receive({:taken, _}, 5_000) |> elem(1)
      assert taken |> Enum.concat() |> Enum.sort() == ids
    end

    # Runs a part of what a request does, in a process that is gone afterwards.
    defp cut_off(fun) do
      {_, ref} = spawn_monitor(fun)
      assert_receive {:DOWN, ^ref, _, _, :normal}
    end

    test "of another chat doesn't wait for a slow one", %{api: api} do
      start(api)
      s = secret()
      slow = Task.async(fn -> post(update(1, "sleep 1500", 1), s).status end)
      assert_receive {:started, 1, _}, 1_000
      other = Enum.find(2..100, &(queue(&1) != queue(1)))
      assert post(update(2, "hi", other), s).status == 200
      refute_received {:done, 1}
      assert Task.await(slow) == 200
    end
  end

  describe "a handler that hangs" do
    test "holds up its own queue only: what waits behind it is let go, and the log says so",
         %{api: api} do
      start(api)
      s = secret()
      # The keeper looks at the handlers every `stuck_after`: from now on, not in 5 s.
      :sys.replace_state(keeper(), &%{&1 | stuck_after: 300, let_go_from: 4, finish_within: 100})
      send(keeper(), :stuck)
      [a, b, c] = 2..400 |> Enum.filter(&(queue(&1) == queue(1))) |> Enum.take(3)

      first = Task.async(fn -> post(update(1, "hang", 1), s).status end)
      assert_receive {:hangs, handler}, 1_000

      behind =
        for {chat, id} <- [{a, 2}, {b, 3}],
            do: Task.async(fn -> post(update(id, "hi", chat), s).status end)

      assert Task.await_many([first | behind]) == [425, 425, 425]

      # Three wait: Telegram has room for more.
      refute capture_log(fn -> Process.sleep(800) end) =~ "held up"
      assert post(update(2, "hi", a), s).status == 425

      # With the fourth Telegram hears that they have come through, and goes on to the
      # other chats.
      log =
        capture_log(fn ->
          assert post(update(4, "hi", c), s).status == 425
          wait_until(fn -> post(update(1, "hang", 1), s).status == 200 end)
        end)

      assert log =~ "update 1 is held up by a handler that takes more than 300 ms"
      assert log =~ "the bot goes on without 4 updates, lost if the bot stops first"

      for {id, chat} <- [{2, a}, {3, b}, {4, c}],
          do: assert(post(update(id, "hi", chat), s).status == 200)

      refute_received {:started, 2, _}

      # They are handled all the same, as soon as the handler lets them.
      send(handler, :go)
      for id <- 2..4, do: assert_receive({:started, ^id, _}, 1_000)
    end

    # Telegram has updates for the bot all the time, so asking what it has doesn't tell.
    # The death of the handler alone costs nothing: dispatcher_test.exs, delivery_test.exs.
    test "loses what has been let go when its queue is killed, and the log says so", %{api: api} do
      start(api)
      s = secret()
      :sys.replace_state(keeper(), &%{&1 | stuck_after: 300, let_go_from: 2, finish_within: 100})
      send(keeper(), :stuck)
      same = Enum.find(2..400, &(queue(&1) == queue(1)))
      first = Task.async(fn -> post(update(1, "hang", 1), s).status end)
      assert_receive {:hangs, _handler}, 1_000
      assert post(update(2, "sleep 300", same), s).status == 425
      assert Task.await(first) == 425
      wait_until(fn -> Updates.holder(2) == :let_go end)

      # The second is with Telegram yet, and comes again.
      assert post(update(1, "hang", 1), s).status == 200

      log =
        capture_log(fn ->
          Process.exit(queue(1), :kill)
          wait_until(fn -> Updates.holder(1) == nil end)
        end)

      assert log =~ "update 1 is lost: the process that had it died"
      # Its queue works again: so Telegram hears that it is done when it is.
      wait_until(fn -> post(update(2, "sleep 300", same), s).status == 200 end)
      assert_received {:done, 2}
    end
  end

  test "a bot that is behind says so, once", %{api: api} do
    start(api)
    s = secret()
    # Left by a request that has ended: it is with Telegram, not with the bot.
    {_, ref} = spawn_monitor(fn -> Updates.take?(5, 60_000) end)
    assert_receive {:DOWN, ^ref, _, _, :normal}
    assert Sexy.Bot.health().behind_since == nil

    set = %{behind_after: 300, stuck_after: 100, finish_within: 100}
    :sys.replace_state(keeper(), &Map.merge(&1, set))

    log =
      capture_log(fn ->
        send(keeper(), :stuck)
        hung = Task.async(fn -> post(update(1, "hang"), s).status end)
        assert_receive {:hangs, _handler}, 1_000
        assert Task.await(hung) == 425
      end)

    assert %DateTime{} = Sexy.Bot.health().behind_since
    assert [_, said] = String.split(log, "update 1 came ")
    assert said =~ "ago and isn't finished. Its handler has been at work"
    assert said =~ "in Sexy.Bot.WebhookTest.Session.handle_message/1 and stands at"
    log = capture_log(fn -> stop_supervised!(Sexy.Bot) end)
    assert log =~ "2 updates are unfinished. Telegram brings them again at the next start"
  end

  test "while the queues are being started again an update is put off, not an error", %{api: api} do
    bot = start(api)
    s = secret()
    :ok = Supervisor.terminate_child(bot, Sexy.Bot.Dispatchers)
    assert post(update(1), s).status == 425
    {:ok, _} = Supervisor.restart_child(bot, Sexy.Bot.Dispatchers)
    assert post(update(1), s).status == 200
  end

  test "a crash of the keeper alone loses nothing of what is at work", %{api: api} do
    start(api)
    s = secret()
    slow = Task.async(fn -> post(update(1, "sleep 700"), s).status end)
    assert_receive {:started, 1, _}, 1_000
    old = keeper()
    Process.exit(old, :kill)
    wait_until(fn -> keeper() not in [nil, old] end)
    assert Task.await(slow) == 200
    wait_until(fn -> post(update(2), s).status == 200 end)
    assert_received {:started, 2, _}
    refute_received {:started, 1, _}
  end

  # One that outlives its bot for a moment would shut the next one, which has its name.
  test "the keeper has the table of its bot, whatever the name leads to", %{api: api} do
    start(api)
    next = Updates.new()
    :persistent_term.put({Sexy.Bot, :updates}, next)
    on_exit(fn -> :persistent_term.erase({Sexy.Bot, :updates}) end)
    check()
    ref = Process.monitor(keeper())
    stop_supervised!(Sexy.Bot)
    assert_receive {:DOWN, ^ref, _, _, :shutdown}
    assert :ets.tab2list(next) == []
  end

  test "nor does the end of Config: it is handled once, though Telegram repeats it", %{api: api} do
    for {opts, id} <- [{[], 1}, {[name: :shop], 2}] do
      name = opts[:name]
      start(api, opts)
      s = secret()
      first = Task.async(fn -> post(update(id, "hang"), s).status end)
      assert_receive {:hangs, handler}, 1_000

      config = fn -> GenServer.whereis(Config.process(name, Config)) end
      old = config.()
      Process.exit(old, :kill)
      wait_until(fn -> config.() not in [nil, old] end)

      assert post(update(id, "hang"), s).status == 425
      send(handler, :go)
      assert Task.await(first) == 200
      assert post(update(id, "hang"), s).status == 200
      assert_received {:started, ^id, ^name}
      refute_received {:started, _, _}
      :ok = stop_supervised(if name, do: {Sexy.Bot, name}, else: Sexy.Bot)
    end
  end

  test "one address serves many bots, the secret says whose it is", %{api: api} do
    for {name, token} <- [a: "1:x", b: "2:x"], do: start(api, name: name, token: token)
    assert secret("1:x") != secret("2:x")

    # Each bot has ids of its own.
    assert post(update(10), secret("1:x")).status == 200
    assert_received {:started, 10, :a}
    assert post(update(10), secret("2:x")).status == 200
    assert_received {:started, 10, :b}
    # A web server serves the next request in the same process.
    assert Sexy.Bot.current_bot() == nil

    :ok = stop_supervised({Sexy.Bot, :a})
    assert post(update(11), secret("1:x")).status == 401
    assert post(update(11), secret("2:x")).status == 200
  end

  test "for a bot that isn't running is wanted again soon", %{api: api} do
    # Without Retry-After Telegram doubles the pause each time, up to two minutes. So a bot
    # that is started a little later than the site would stay silent that long.
    start(api)
    s = secret()
    stop_supervised(Sexy.Bot)
    conn = post(update(1), s)
    assert conn.status == 401
    assert get_resp_header(conn, "retry-after") == ["5"]
  end

  # The registry of the names learns that a process has ended a moment after the others.
  test "for a bot that has just stopped too, while the registry still has it", %{api: api} do
    for {name, token} <- [a: "1:x", b: "2:x"], do: start(api, name: name, token: token)
    [{_, registry, _, _}] = Supervisor.which_children(Sexy.Bot.Registry)
    :sys.suspend(registry)

    answers =
      try do
        :ok = stop_supervised({Sexy.Bot, :a})
        for token <- ["1:x", "2:x"], do: post(update(11), secret(token))
      after
        :sys.resume(registry)
      end

    assert [%{status: 401} = stopped, %{status: 200}] = answers
    assert get_resp_header(stopped, "retry-after") == ["5"]
  end

  test "whose bot goes away in the middle is put off, not an error", %{api: api} do
    start(api)
    s = secret()
    ids = :counters.new(1, [])
    test = self()

    posting = fn posting ->
      :counters.add(ids, 1, 1)
      conn = post(update(:counters.get(ids, 1)), s)
      send(test, {:answer, conn.status, get_resp_header(conn, "retry-after")})
      posting.(posting)
    end

    tasks = for _ <- 1..8, do: Task.async(fn -> posting.(posting) end)

    for _ <- 1..25 do
      Process.sleep(10)
      stop_supervised(Sexy.Bot)
      start_supervised!({Sexy.Bot, token: "1:x", session: Session, api_url: api, webhook: @url})
    end

    assert Enum.all?(tasks, &Process.alive?(&1.pid))
    for task <- tasks, do: Task.shutdown(task, :brutal_kill)
    {:messages, messages} = Process.info(self(), :messages)
    answers = for {:answer, status, again} <- messages, uniq: true, do: {status, again}
    assert {200, []} in answers
    assert answers -- [{200, []}, {425, ["1"]}, {401, ["5"]}] == []
  end

  describe "the stop" do
    test "waits for the handlers, puts off what comes, and leaves the webhook", %{api: api} do
      start(api)
      s = secret()
      busy = Task.async(fn -> post(update(1, "sleep 800"), s).status end)

      queued =
        Task.async(fn ->
          Process.sleep(50)
          post(update(2), s).status
        end)

      assert_receive {:started, 1, _}, 1_000
      # The second is in the queue by now. One that comes after the stop has begun is put
      # off like the third, and under load a pause alone doesn't keep the two apart.
      wait_until(fn -> is_pid(Updates.holder(2)) end)

      late =
        Task.async(fn ->
          wait_until(fn -> Updates.refusing?() end)
          post(update(3), s)
        end)

      stop_supervised(Sexy.Bot)
      late = Task.await(late)
      assert late.status == 425
      assert get_resp_header(late, "retry-after") == ["1"]
      assert Task.await(busy) == 200
      assert Task.await(queued) == 200
      assert_received {:done, 1}
      assert_received {:done, 2}
      refute_received {:started, 3, _}
      assert Telegram.calls("deleteWebhook") == []
      assert Telegram.hook("1:x") == %{url: @url}
    end

    test "still tells Telegram of what it has put off, so that it doesn't come again", %{api: api} do
      start(api)
      s = secret()
      assert post(update(1, "sleep 2300"), s).status == 425

      again =
        Task.async(fn ->
          wait_until(fn -> Updates.refusing?() end)
          Process.sleep(1_000)
          post(update(1, "sleep 2300"), s).status
        end)

      {us, _} = :timer.tc(fn -> stop_supervised(Sexy.Bot) end)
      assert Task.await(again) == 200
      assert us < 2_500_000
      assert_received {:started, 1, _}
      refute_received {:started, 1, _}
    end

    test "that runs out of time starts no handler that it would have to cut off", %{api: api} do
      start(api)
      s = secret()
      other = Enum.find(2..100, &(queue(&1) != queue(1)))
      same = Enum.find(2..400, &(queue(&1) == queue(1)))
      :sys.replace_state(keeper(), &%{&1 | finish_within: 300})

      # Done, and Telegram doesn't know yet: the stop gives it three seconds to come again.
      assert post(update(1, "sleep 2100", other), s).status == 425
      assert_receive {:done, 1}, 1_000
      spawn(fn -> post(update(2, "sleep 1000", 1), s) end)
      assert_receive {:started, 2, _}, 1_000
      spawn(fn -> post(update(3, "hi", same), s) end)
      Process.sleep(50)
      stop_supervised(Sexy.Bot)
      refute_received {:started, 3, _}
    end

    test "doesn't wait long for a Telegram that doesn't come", %{api: api} do
      start(api)
      assert post(update(1, "sleep 2100")).status == 425
      assert_receive {:done, 1}, 1_000
      {us, _} = :timer.tc(fn -> stop_supervised(Sexy.Bot) end)
      assert us in 2_800_000..3_500_000
    end

    test "polling in the same VM doesn't go on from an update of the webhook", %{api: api} do
      # Telegram may still hold an older one of another chat, which such an offset would drop.
      start(api)
      assert post(update(500)).status == 200
      stop_supervised(Sexy.Bot)
      Telegram.hook("1:x", nil)
      start(api, webhook: false)
      wait_until(fn -> Telegram.calls("getUpdates") != [] end)
      assert [{_, %{"offset" => 0}} | _] = Telegram.calls("getUpdates")
    end
  end

  describe "close/1" do
    setup %{api: api} do
      start_supervised!(Sexy.Bots)
      opts = [name: :shop, token: "1:x", session: Session, api_url: api, webhook: @url]
      {:ok, :shop} = Sexy.Bot.open(opts)
      wait_until(fn -> Telegram.hook("1:x") != nil and looked?(:shop) end)
      :ok
    end

    test "takes the webhook along, so that Telegram keeps what comes next" do
      assert Sexy.Bot.close(:shop) == :ok
      assert [{"1:x", _}] = Telegram.calls("deleteWebhook")
      assert Telegram.hook("1:x") == nil
    end

    test "by the bot's own handler: Telegram first hears that its update is done" do
      s = secret()
      # Put off after 2 s. At 2.3 s the handler closes its bot.
      assert post(update(1, "close late"), s).status == 425
      wait_until(fn -> Config.work_for(:shop, &Updates.refusing?/0) end)
      Process.sleep(300)
      # Deleted now, the webhook would leave the update with Telegram: it would come again
      # with the next open/1, and close the bot once more.
      assert Telegram.calls("deleteWebhook") == []
      assert post(update(1, "close late"), s).status == 200
      wait_until(fn -> Telegram.calls("deleteWebhook") != [] end, 400)
      wait_until(fn -> Sexy.Bot.whereis(:shop) == nil end)
      assert_received {:started, 1, :shop}
      refute_received {:started, 1, _}
    end

    test "of a bot that polls asks Telegram for nothing of the kind", %{api: api} do
      {:ok, 2} = Sexy.Bot.open(token: "2:x", session: Session, api_url: api, webhook: false)
      assert Sexy.Bot.close(2) == :ok
      assert for({"2:x", _} = call <- Telegram.calls("deleteWebhook"), do: call) == []
    end
  end

  describe "the check" do
    test "sets the address again if Telegram has another or none, and says so", %{api: api} do
      start(api)

      for {url, said} <- [{"https://other.example/x", "https://other.example/x"}, {"", "none"}] do
        Telegram.hook("1:x", %{url: url})
        log = capture_log(fn -> check() end)
        assert log =~ "[error]"
        assert log =~ said
        assert Telegram.hook("1:x") == %{url: @url}
      end
    end

    test "a revoked token looks as it does to a bot that polls", %{api: api} do
      start(api)
      Telegram.hook("1:x", :revoked)
      assert capture_log(fn -> check() end) =~ "Unauthorized"
      assert Sexy.Bot.health().last_error == {:http_status, 401}
    end

    test "reports what Telegram has met with at the address, once each time", %{api: api} do
      start(api)
      now = System.system_time(:second)

      refused = %{
        url: @url,
        last_error_date: now + 1,
        last_error_message: "Wrong response from the webhook: 404 Not Found"
      }

      Telegram.hook("1:x", refused)
      assert capture_log(fn -> check() end) =~ "404 Not Found"

      assert %{
               last_error: "Wrong response from the webhook: 404 Not Found",
               last_error_at: %DateTime{}
             } = Sexy.Bot.health()

      refute capture_log(fn -> check() end) =~ "404 Not Found"
      Telegram.hook("1:x", %{refused | last_error_date: now + 2})
      assert capture_log(fn -> check() end) =~ "404 Not Found"
    end

    test "doesn't call an address well that Telegram tries ever more seldom", %{api: api} do
      start(api)

      broken = %{
        url: @url,
        last_error_date: System.system_time(:second) + 1,
        last_error_message: "Connection refused",
        pending_update_count: 3
      }

      Telegram.hook("1:x", broken)
      check()
      %{last_ok_at: before} = Sexy.Bot.health()

      # No new error, but the three are still waiting.
      check()
      assert %{last_ok_at: ^before} = Sexy.Bot.health()

      # One has come, so the address works.
      s = secret()
      assert post(update(1), s).status == 200
      %{last_ok_at: came} = Sexy.Bot.health()
      assert DateTime.after?(came, before)
      check()
      %{last_ok_at: checked} = Sexy.Bot.health()
      assert DateTime.after?(checked, came)

      # Nothing is waiting any more.
      Telegram.hook("1:x", %{broken | last_error_date: broken.last_error_date + 1})
      check()
      assert %{last_ok_at: ^checked} = Sexy.Bot.health()

      Telegram.hook("1:x", %{
        broken
        | last_error_date: broken.last_error_date + 1,
          pending_update_count: 0
      })

      check()
      assert DateTime.after?(Sexy.Bot.health().last_ok_at, checked)
    end

    # Telegram keeps the press of a button for 150 s, and doesn't say when it throws it away.
    test "says that a press is lost, however much else Telegram has", %{api: api} do
      start(api)
      s = secret()
      same = Enum.find(2..400, &(queue(&1) == queue(1)))
      first = Task.async(fn -> post(update(1, "hang", 1), s).status end)
      assert_receive {:hangs, _handler}, 1_000
      press = %{id: "7", data: "/buy", from: %{id: same}, message: %{chat: %{id: same}}}
      assert post(%{update_id: 2, callback_query: press}, s).status == 425
      assert Task.await(first) == 425

      table = Config.get(:updates)
      [{2, _, _, :open, nil, came, until}] = :ets.lookup(table, 2)
      assert until - came == 152_000
      :ets.update_element(table, 2, {7, System.monotonic_time(:millisecond) - 1})
      Process.exit(queue(1), :kill)
      Telegram.hook("1:x", %{url: @url, pending_update_count: 50})
      check()
      look = fn -> send(keeper(), :stuck) && :sys.get_state(keeper()) end
      assert capture_log(look) =~ "update 2 is lost: the process that had it died"

      # The message is with Telegram for a day.
      assert is_pid(Updates.holder(1))
      assert Updates.holder(2) == nil
    end

    test "takes its own 425 for no error", %{api: api} do
      start(api)
      message = "Wrong response from the webhook: 425 Too Early"
      Telegram.hook("1:x", %{url: @url, last_error_date: 5, last_error_message: message})
      check()
      assert %{last_ok_at: %DateTime{}, last_error: nil} = Sexy.Bot.health()
    end

    test "tells an old error from a new one by Telegram's clock, not by the server's", %{api: api} do
      # An hour ago by the server's clock, which may be wrong.
      at = System.system_time(:second) - 3_600
      error = %{url: @url, last_error_date: at, last_error_message: "Connection refused"}

      # From before the start: the bot wasn't running then.
      Telegram.hook("1:x", error)
      start(api)
      check()
      assert %{last_error: nil} = Sexy.Bot.health()

      Telegram.hook("1:x", %{error | last_error_date: at + 1})
      assert capture_log(fn -> check() end) =~ "Connection refused"
    end

    test "sets the secret again if Telegram comes without it", %{api: api} do
      # Somebody has set the same address anew by hand, and no secret with it.
      start(api)
      message = "Wrong response from the webhook: 401 Unauthorized"
      Telegram.hook("1:x", %{url: @url, last_error_date: 5, last_error_message: message})
      assert capture_log(fn -> check() end) =~ "401 Unauthorized"
      wait_until(fn -> length(Telegram.calls("setWebhook")) == 2 end)
      assert [_, {"1:x", %{"secret_token" => again}}] = Telegram.calls("setWebhook")
      assert again == secret()
    end

    test "forgets the updates handled an hour ago, not the later ones", %{api: api} do
      start(api)
      for id <- 1..3, do: post(update(id))
      table = Config.get(:updates)
      :ets.update_element(table, 1, {5, System.monotonic_time(:millisecond) - 3_601_000})
      check()
      assert :ets.lookup(table, 1) == []
      assert [_] = :ets.lookup(table, 2)
    end
  end

  describe "if the registry of the names crashes" do
    # Its supervisor gives up at the fourth crash in five seconds, and these tests are quick.
    setup do
      :ok = Supervisor.terminate_child(Sexy.Supervisor, Sexy.Bot.Registry)
      {:ok, _} = Supervisor.restart_child(Sexy.Supervisor, Sexy.Bot.Registry)
      :ok
    end

    # Nothing of it is in the registry but the secret by which Telegram's requests find it.
    test "the bot without a name is found again, and goes on", %{api: api} do
      bot = start(api)
      assert post(update(10)).status == 200
      crash_registry()
      wait_until(fn -> post(update(11)).status == 200 end)
      assert_received {:done, 11}
      assert Process.whereis(Sexy.Bot) == bot
      assert length(Telegram.calls("setWebhook")) == 1
    end

    test "bots with a name come back, and are found by their secrets", %{api: api} do
      listed = [name: :listed, token: "1:x", session: Session, api_url: api, webhook: @url]
      start_supervised!({Sexy.Bot, listed}, restart: :permanent)
      start_supervised!(Sexy.Bots)
      {:ok, 2} = Sexy.Bot.open(token: "2:x", session: Session, api_url: api, webhook: @url)
      wait_until(fn -> Telegram.hook("1:x") != nil and Telegram.hook("2:x") != nil end)
      old = for name <- [:listed, 2], do: Sexy.Bot.whereis(name)
      assert post(update(10), secret("2:x")).status == 200

      crash_registry()

      wait_until(fn ->
        now = for name <- [:listed, 2], do: Sexy.Bot.whereis(name)
        Enum.all?(now) and now -- old == now
      end)

      wait_until(fn -> post(update(11), secret("1:x")).status == 200 end)
      assert_received {:started, 11, :listed}
      wait_until(fn -> post(update(11), secret("2:x")).status == 200 end)
      assert_received {:started, 11, 2}
    end
  end

  # Its only part holds all the names, and takes them along.
  defp crash_registry do
    [{_, part, _, _}] = Supervisor.which_children(Sexy.Bot.Registry)
    Process.exit(part, :kill)

    wait_until(fn ->
      match?(
        [{_, new, _, _}] when is_pid(new) and new != part,
        Supervisor.which_children(Sexy.Bot.Registry)
      )
    end)
  end

  test "a polling bot leaves the webhook of another copy alone, and says how to remove it", %{
    api: api
  } do
    Telegram.hook("1:x", %{url: @url})

    log =
      capture_log(fn ->
        start(api, webhook: false)
        wait_until(fn -> Sexy.Bot.health().last_error end)
      end)

    assert log =~ ~s|Sexy.Bot.request("deleteWebhook", %{})|
    refute log =~ "with_bot"
    assert Telegram.calls("deleteWebhook") == []
  end

  test "the hint for a bot with a name says how to call it", %{api: api} do
    Telegram.hook("1:x", %{url: @url})
    opts = [name: :admin, token: "1:x", session: Session, api_url: api, webhook: false]

    log =
      capture_log(fn ->
        start_supervised!({Sexy.Bot, opts})
        wait_until(fn -> Sexy.Bot.health(:admin).last_error end)
      end)

    assert log =~
             ~s|Sexy.Bot.with_bot(:admin, fn -> Sexy.Bot.request("deleteWebhook", %{}) end)|
  end
end
