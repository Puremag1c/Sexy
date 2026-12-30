defmodule Sexy.Bot.PollerTest do
  use ExUnit.Case, async: false

  import ExUnit.CaptureLog

  alias Sexy.Bot.{Poller, Updates}

  defmodule TestSession do
    @behaviour Sexy.Bot.Session

    defp notify(event, payload) do
      send(:persistent_term.get({__MODULE__, :test_pid}), {:called, event, payload})
    end

    @impl true
    def get_message_id(_chat_id), do: nil
    @impl true
    def on_message_sent(_c, _m, _t, _u), do: :ok
    @impl true
    def handle_command(%{message: %{text: "/boom"}}), do: raise("boom")

    def handle_command(%{message: %{text: "/crash " <> how} = message}),
      do: how |> String.split() |> hd() |> crash(message)

    def handle_command(u), do: notify(:handle_command, u)
    # What Elixir quotes in the log when a handler falls over a message.
    defp crash("key", message), do: message.photo
    defp crash("args", message), do: String.upcase(message)
    defp crash("throw", message), do: throw(message)
    defp crash("exit", message), do: exit({:shutdown, [message | "improper list"]})
    defp crash("call", message), do: GenServer.call(NobodyHome, {:save, message})

    defp crash("struct", message),
      do: %{photo: _} = struct!(Sexy.Utils.Object, text: message.text)

    defp crash("raise", _message), do: raise("disk is full")
    defp crash("decode", message), do: {:ok, _} = Jason.decode(message.text)
    defp crash("menu", message), do: Map.fetch!(%{"Buy" => 1}, message.text)
    defp crash("dot", message), do: message.text.first_name()
    defp crash("search", message), do: message.text |> Regex.compile!() |> Regex.run(message)

    defp crash("match", message) do
      %{photo: photo} = message
      photo
    end

    defp crash("case", message) do
      case message do
        %{photo: photo} -> photo
      end
    end

    @impl true
    def handle_query(%{callback_query: %{data: "/boom"}}), do: raise("boom")
    def handle_query(u), do: notify(:handle_query, u)
    @impl true
    def handle_message(%{message: %{text: "slow"}} = u) do
      Process.sleep(80)
      notify(:handle_message, u)
    end

    # At work until the test lets it go.
    def handle_message(%{message: %{text: "wait"}} = u) do
      notify(:at_work, self())
      receive do: (:go -> notify(:handle_message, u))
    end

    def handle_message(u), do: notify(:handle_message, u)
    @impl true
    def handle_chat_member(u), do: notify(:handle_chat_member, u)
    @impl true
    def handle_poll(u), do: notify(:handle_poll, u)
    @impl true
    def handle_transit(_chat_id, "boom", _query), do: raise("boom")

    def handle_transit(chat_id, cmd, query) do
      if cmd == "slow", do: Process.sleep(80)
      notify(:handle_transit, {chat_id, cmd, query})
    end

    @impl true
    def handle_pre_checkout(u), do: notify(:handle_pre_checkout, u)
    @impl true
    def handle_successful_payment(u), do: notify(:handle_successful_payment, u)
  end

  # An exception of an app whose message/1 fails.
  defmodule Speechless do
    defexception [:how, :user]
    @impl true
    def message(%{how: how}), do: how.()
  end

  defmodule MinimalSession do
    # only the required callbacks — all optional ones absent
    @behaviour Sexy.Bot.Session

    defp notify(event, payload) do
      send(
        :persistent_term.get({Sexy.Bot.PollerTest.TestSession, :test_pid}),
        {:called, event, payload}
      )
    end

    @impl true
    def get_message_id(_chat_id), do: nil
    @impl true
    def on_message_sent(_c, _m, _t, _u), do: :ok
    @impl true
    def handle_command(u), do: notify(:handle_command, u)
    @impl true
    def handle_query(u), do: notify(:handle_query, u)
    @impl true
    def handle_message(u), do: notify(:handle_message, u)
    @impl true
    def handle_chat_member(u), do: notify(:handle_chat_member, u)
  end

  # With the callback for all other kinds of updates. An even one takes longer.
  defmodule CuriousSession do
    @behaviour Sexy.Bot.Session

    defp notify(event, %{update_id: id} = u) do
      if rem(id, 2) == 0, do: Process.sleep(80)
      send(:persistent_term.get({TestSession, :test_pid}), {:called, event, u})
    end

    @impl true
    def handle_update(u), do: notify(:handle_update, u)
    @impl true
    def handle_poll(u), do: notify(:handle_poll, u)
    @impl true
    def handle_query(u), do: notify(:handle_query, u)
    @impl true
    defdelegate get_message_id(chat_id), to: MinimalSession
    @impl true
    defdelegate on_message_sent(chat_id, message_id, type, data), to: MinimalSession
    @impl true
    defdelegate handle_command(u), to: MinimalSession
    @impl true
    defdelegate handle_message(u), to: MinimalSession
    @impl true
    defdelegate handle_chat_member(u), to: MinimalSession
  end

  setup do
    bypass = Bypass.open()
    start_supervised!({Sexy.Bot.Config, token: "x", session: TestSession})
    :persistent_term.put({Sexy.Bot, :api_url}, "http://localhost:#{bypass.port}")
    :persistent_term.put({TestSession, :test_pid}, self())

    start_supervised!(
      {PartitionSupervisor, child_spec: Sexy.Bot.Dispatcher, name: Sexy.Bot.Dispatchers}
    )

    on_exit(fn ->
      for k <- [:api_url, :session], do: :persistent_term.erase({Sexy.Bot, k})
      Registry.delete_meta(Sexy.Bot.Registry, {:offset, Sexy.Bot.Config.id("x")})
      :persistent_term.erase({TestSession, :test_pid})
    end)

    %{bypass: bypass}
  end

  # One poll, as the loop does it. Returns the offset Telegram was asked with.
  defp poll do
    state = %{asked: nil, again_from: nil, stuck_after: 5_000}
    {:noreply, %{asked: asked}} = Poller.handle_cast(:update, state)
    asked
  end

  defp expect_updates(bypass, updates) do
    Bypass.expect_once(bypass, "POST", "/getUpdates", fn conn ->
      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => updates}))
    end)
  end

  # Until the handlers are done with them.
  defp handle_all(bypass, updates) do
    expect_updates(bypass, updates)
    poll()

    for {_, pid, _, _} <- PartitionSupervisor.which_children(Sexy.Bot.Dispatchers),
        do: :ok = GenServer.call(pid, :finish)
  end

  defp stub_api(bypass, path, tag, test_pid, result \\ true) do
    Bypass.stub(bypass, "POST", path, fn conn ->
      {:ok, body, conn} = Plug.Conn.read_body(conn)
      send(test_pid, {:api, tag, Jason.decode!(body)})

      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => result}))
    end)
  end

  # A press as Telegram sends it: with the message that was pressed, and all its buttons.
  defp press(id, data, message \\ %{}) do
    pressed = %{message_id: 77, date: 1, chat: %{id: 5}, reply_markup: buttons([data])}
    query = %{id: "q#{id}", data: data, message: Map.merge(pressed, message)}
    %{update_id: id, callback_query: query}
  end

  defp buttons(data) do
    site = %{text: "Site", url: "https://example.org"}
    %{inline_keyboard: [[site], [button("/other") | Enum.map(data, &button/1)]]}
  end

  defp button(data), do: %{text: "x", callback_data: data}

  # ── Offset handling ─────────────────────────────────────────

  describe "offset handling" do
    setup do
      :atomics.put(Sexy.Bot.Config.get(:offset_ref), 1, 500)
    end

    test "empty poll keeps the current offset", %{bypass: bypass} do
      expect_updates(bypass, [])
      assert poll() == 500
      assert Updates.offset() == 500
    end

    test "transport error keeps the current offset, and nothing counts as confirmed",
         %{bypass: bypass} do
      Bypass.down(bypass)
      assert poll() == nil
      assert Updates.offset() == 500
    end

    test "the offset moves on once the handler has finished", %{bypass: bypass} do
      expect_updates(bypass, [%{update_id: 600, message: %{text: "wait", chat: %{id: 1}}}])
      assert poll() == 500
      assert_receive {:called, :at_work, handler}, 1_000
      assert Updates.offset() == 600

      send(handler, :go)
      :ok = GenServer.call({:via, PartitionSupervisor, {Sexy.Bot.Dispatchers, 1}}, :finish)
      assert_received {:called, :handle_message, %{update_id: 600}}
      assert Updates.offset() == 601
    end
  end

  test "a handler that hangs is given up on when nothing new gets through, not before",
       %{bypass: bypass} do
    full = for id <- 1..100, do: %{update_id: id, message: %{text: "hi", chat: %{id: id}}}
    at_work_for_long = System.monotonic_time(:millisecond) - 10_000
    row = {1, self(), 1, :open, at_work_for_long, at_work_for_long, :infinity}
    :ets.insert(Sexy.Bot.Config.get(:updates), row)

    handle_all(bypass, full)
    assert Updates.holder(1) == self()

    log = capture_log(fn -> handle_all(bypass, full) end)
    assert Updates.holder(1) == :let_go
    assert log =~ "update 1 is held up by a handler that takes more than 5000 ms"
  end

  test "knows how long Telegram keeps an update of each kind", %{bypass: bypass} do
    press = %{id: "7", data: "/buy", from: %{id: 7}, message: %{chat: %{id: 7}}}
    payment = %{id: "8", from: %{id: 8}}
    message = %{text: "hi", chat: %{id: 9}}

    handle_all(bypass, [
      %{update_id: 1, message: message},
      %{update_id: 2, callback_query: press},
      %{update_id: 3, pre_checkout_query: payment}
    ])

    # Two seconds more than Telegram's, which counts in whole ones.
    rows = :ets.tab2list(Sexy.Bot.Config.get(:updates))

    assert for({id, _, _, _, _, came, until} <- rows, do: {id, until - came}) ==
             [{1, 86_402_000}, {2, 152_000}, {3, 152_000}]
  end

  # The last poll may have been before the bot went on without the first one.
  @tag :capture_log
  test "what a stop lets Telegram forget is gone, once Telegram has heard so", %{bypass: bypass} do
    rows = Sexy.Bot.Config.get(:updates)
    states = fn -> for {id, _, _, state, _, _, _} <- :ets.tab2list(rows), do: {id, state} end
    stop = fn -> Poller.terminate(:shutdown, %{asked: 1, finish_within: 50}) end

    for {id, state} <- [{1, :let_go}, {2, :done}, {3, :open}, {4, :done}],
        do: :ets.insert(rows, {id, self(), 1, state, 0, 0, :infinity})

    Updates.seen(4)
    Bypass.down(bypass)
    stop.()
    assert states.() == [{1, :let_go}, {2, :done}, {3, :open}, {4, :done}]

    Bypass.up(bypass)
    expect_updates(bypass, [%{update_id: 3}])
    stop.()
    assert states.() == [{1, :forgotten}, {3, :open}, {4, :done}]
  end

  # ── Health ──────────────────────────────────────────────────

  describe "Sexy.Bot.health/0" do
    defp answer(bypass, status, body) do
      Bypass.expect(bypass, "POST", "/getUpdates", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(status, Jason.encode!(body))
      end)
    end

    defp just_now?(at), do: DateTime.diff(DateTime.utc_now(), at) in 0..2

    test "nothing yet before the first poll" do
      assert Sexy.Bot.health() ==
               %{last_ok_at: nil, last_error_at: nil, last_error: nil, behind_since: nil}
    end

    # A second copy of the bot, or a webhook: getMe goes on answering, and only the
    # poller knows that the bot is deaf. Both copies get an answer now and then, so the
    # error has to outlive the next success.
    @tag :capture_log
    test "keeps the last success and the last error apart", %{bypass: bypass} do
      answer(bypass, 200, %{ok: true, result: []})
      poll()
      assert %{last_ok_at: ok, last_error_at: nil, last_error: nil} = Sexy.Bot.health()
      assert just_now?(ok)

      answer(bypass, 409, %{ok: false, description: "Conflict: terminated by other"})
      poll()
      assert %{last_ok_at: ^ok, last_error_at: at} = health = Sexy.Bot.health()
      assert health.last_error == {:http_status, 409}
      assert just_now?(at)

      answer(bypass, 200, %{ok: true, result: []})
      poll()
      assert %{last_ok_at: later, last_error_at: ^at} = Sexy.Bot.health()
      assert DateTime.after?(later, ok)

      answer(bypass, 200, %{ok: true})
      poll()
      assert Sexy.Bot.health().last_error == :unexpected_format

      Bypass.down(bypass)
      poll()
      assert %{last_ok_at: ^later, last_error: error} = Sexy.Bot.health()
      assert error not in [nil, :unexpected_format]
    end

    # How much Telegram has, nobody knows then. That it can't be reached is an error of its own.
    @tag :capture_log
    test "doesn't say that the bot is behind when it can't reach Telegram", %{bypass: bypass} do
      full = for id <- 1..100, do: %{update_id: id, message: %{text: "hi", chat: %{id: id}}}
      handle_all(bypass, full)
      assert Sexy.Bot.health().behind_since

      Bypass.down(bypass)
      poll()
      assert Sexy.Bot.health().behind_since == nil
    end

    test "healthy?/0 is all of it in one word" do
      refute Sexy.Bot.healthy?()
      Updates.failed(:timeout)
      refute Sexy.Bot.healthy?()
      Updates.answered()
      assert Sexy.Bot.healthy?()

      table = Sexy.Bot.Config.get(:updates)
      now = System.monotonic_time(:millisecond)

      # An update whose handler hangs.
      for {ago, healthy?} <- [{119, true}, {121, false}] do
        :ets.insert(table, {1, self(), 1, :open, now, now - ago * 1000, :infinity})
        assert Sexy.Bot.healthy?() == healthy?
      end

      Updates.done(1)
      assert Sexy.Bot.healthy?()

      # Two copies on one token take turns.
      Updates.failed({:http_status, 409})
      Updates.answered()
      refute Sexy.Bot.healthy?()

      long_ago = DateTime.add(DateTime.utc_now(), -61)
      :ets.insert(table, {:last_error, long_ago, {:http_status, 409}})
      assert Sexy.Bot.healthy?()
      :ets.insert(table, {:last_ok, long_ago})
      refute Sexy.Bot.healthy?()

      stop_supervised!(Sexy.Bot.Config)
      refute Sexy.Bot.healthy?()
    end

    test "of a bot that isn't running" do
      stop_supervised!(Sexy.Bot.Config)

      assert Sexy.Bot.health() ==
               %{last_ok_at: nil, last_error_at: nil, last_error: nil, behind_since: nil}
    end
  end

  # ── Routing table (one fixture per row) ─────────────────────

  describe "update routing" do
    test "routes every update type to the right callback", %{bypass: bypass} do
      updates = [
        %{update_id: 1, message: %{text: "/start", chat: %{id: 1}}},
        %{update_id: 2, message: %{text: "hello", chat: %{id: 1}}},
        %{update_id: 3, message: %{photo: [], chat: %{id: 1}}},
        %{update_id: 4, message: %{successful_payment: %{}, chat: %{id: 1}}},
        %{update_id: 5, callback_query: %{id: "q1", data: "/go", message: %{chat: %{id: 1}}}},
        %{update_id: 6, pre_checkout_query: %{id: "pc1"}},
        %{update_id: 7, poll: %{id: "p1"}},
        %{update_id: 8, poll_answer: %{poll_id: "p1"}},
        %{update_id: 9, my_chat_member: %{chat: %{id: 1}}}
      ]

      expect_updates(bypass, updates)
      poll()

      assert_receive {:called, :handle_command, %{update_id: 1}}
      assert_receive {:called, :handle_message, %{update_id: 2}}
      assert_receive {:called, :handle_message, %{update_id: 3}}
      assert_receive {:called, :handle_successful_payment, %{update_id: 4}}
      assert_receive {:called, :handle_query, %{update_id: 5}}
      assert_receive {:called, :handle_pre_checkout, %{update_id: 6}}
      assert_receive {:called, :handle_poll, %{update_id: 7}}
      assert_receive {:called, :handle_poll, %{update_id: 8}}
      assert_receive {:called, :handle_chat_member, %{update_id: 9}}
    end

    test "same-chat updates are processed in order (slow handler first)", %{bypass: bypass} do
      updates = [
        %{update_id: 50, message: %{text: "slow", chat: %{id: 7}}},
        %{update_id: 51, message: %{text: "fast", chat: %{id: 7}}}
      ]

      expect_updates(bypass, updates)
      poll()

      # serial per-chat dispatch: the slow update must finish first
      assert_receive {:called, :handle_message, %{update_id: first}}, 1_000
      assert_receive {:called, :handle_message, %{update_id: second}}, 1_000
      assert {first, second} == {50, 51}
    end

    # Each in a queue of its own, the quick one would be done first.
    for {what, one, other} <- [
          {"answers of one person to polls", %{poll_answer: %{poll_id: "a", user: %{id: 9}}},
           %{poll_answer: %{poll_id: "b", user: %{id: 9}}}},
          {"counts of one poll", %{poll: %{id: "p1", n: 1}}, %{poll: %{id: "p1", n: 2}}},
          {"presses of one person without a chat",
           %{callback_query: %{id: "1", data: "/a", from: %{id: 9}}},
           %{callback_query: %{id: "2", data: "/b", from: %{id: 9}}}},
          {"edits and posts of one chat", %{edited_message: %{chat: %{id: -9}, from: %{id: 1}}},
           %{channel_post: %{chat: %{id: -9}}}},
          {"searches of one person", %{inline_query: %{id: "1", from: %{id: 9}}},
           %{inline_query: %{id: "2", from: %{id: 9}}}}
        ] do
      test "#{what} are handled in order", %{bypass: bypass} do
        :persistent_term.put({Sexy.Bot, :session}, CuriousSession)
        updates = [unquote(Macro.escape(one)), unquote(Macro.escape(other))]
        ids = for {u, id} <- Enum.with_index(updates, 90), do: Map.put(u, :update_id, id)
        handle_all(bypass, ids)
        assert_received {:called, _, %{update_id: first}}
        assert first == 90
        assert_received {:called, _, %{update_id: 91}}
      end
    end

    test "kinds without a callback of their own go to handle_update/1", %{bypass: bypass} do
      :persistent_term.put({Sexy.Bot, :session}, CuriousSession)

      updates = [
        %{update_id: 81, edited_message: %{chat: %{id: 9}, text: "better so"}},
        %{update_id: 83, chat_join_request: %{chat: %{id: -9}, from: %{id: 9}}},
        %{update_id: 85, shipping_query: %{id: "s", from: %{id: 9}}}
      ]

      log = capture_log([level: :info], fn -> handle_all(bypass, updates) end)
      for u <- updates, do: assert_received({:called, :handle_update, ^u})
      refute log =~ "there is no callback"
    end

    test "a crashing handler doesn't stop the partition queue", %{bypass: bypass} do
      updates = [
        # no :text key → handle_message; make it crash via a poison fixture:
        # TestSession.handle_command raises only for this marker
        %{update_id: 60, message: %{text: "/boom", chat: %{id: 8}}},
        %{update_id: 61, message: %{text: "after", chat: %{id: 8}}}
      ]

      expect_updates(bypass, updates)
      poll()

      assert_receive {:called, :handle_message, %{update_id: 61}}, 1_000
    end

    # Whatever people write to the bot: names, free text. Not for the log of a server.
    test "the log names an unknown update without its content", %{bypass: bypass} do
      from = %{id: 9, first_name: "Olena", username: "olena_k"}
      edited = %{chat: %{id: 9}, from: from, text: "my passport is 42"}
      handle = fn -> handle_all(bypass, [%{update_id: 70, edited_message: edited}]) end

      log = capture_log([level: :info], handle)
      assert log =~ "update 70"
      assert log =~ "edited_message"
      for content <- ["Olena", "olena_k", "passport"], do: refute(log =~ content)
    end

    test "and at the level debug with it", %{bypass: bypass} do
      update = %{update_id: 71, edited_message: %{chat: %{id: 9}, text: "my passport is 42"}}
      assert capture_log(fn -> handle_all(bypass, [update]) end) =~ "my passport is 42"
    end

    # `%{text: text} = message` meets a photo: Elixir quotes the message in the error.
    for {how, reason} <- [
          key: "key :photo not found",
          args: "no function clause matching in String.upcase/2",
          match: "no match of right hand side value",
          case: "no case clause matching",
          struct: "%Sexy.Utils.Object{",
          throw: "(throw)",
          exit: "(exit)",
          call: "NobodyHome",
          raise: "disk is full",
          decode: "%Jason.DecodeError{",
          menu: ~s(key "[hidden]" not found in),
          dot: "named :first_name on",
          search: "no function clause matching in Regex.run/3"
        ] do
      test "a crash of a handler (#{how}) is logged without what was written",
           %{bypass: bypass} do
        crash = fn id ->
          from = %{id: 4242, first_name: "Olena"}
          message = %{text: "/crash #{unquote(how)} my passport", chat: %{id: 1}, from: from}
          fn -> handle_all(bypass, [%{update_id: id, message: message}]) end
        end

        log = capture_log([level: :info], crash.(80))
        assert log =~ "update 80"
        assert log =~ unquote(reason)
        # The others are the last call of the handler, which leaves no trace of it.
        if unquote(how) not in [:args, :call, :menu, :dot, :search],
          do: assert(log =~ "test/bot/poller_test.exs:")

        for content <- ["Olena", "passport"], do: refute(log =~ content)

        # What is not text stays: it tells which update it was, and how it looked.
        if unquote(how) in [:key, :args, :match, :case, :throw, :exit, :call],
          do: assert(log =~ "first_name:" and log =~ "4242")

        log = capture_log(crash.(81))
        if unquote(how) != :raise, do: assert(log =~ "my passport")
        # The queue goes on.
        assert Updates.offset() == 82
      end
    end

    # Jason quotes the whole text it can't encode, byte by byte, and a text cut in the
    # middle of a letter is such a one.
    test "a text that can't be sent isn't in the log of the crash" do
      cut = binary_part("my passport, паспорт", 0, 14)
      kb = %{inline_keyboard: [[%{text: cut, callback_data: "/a"}]]}

      calls = [
        fn -> Sexy.Bot.send_message(1, cut) end,
        fn -> Sexy.Bot.send(%{chat_id: 1, text: cut}) end,
        fn -> Sexy.Bot.send(%{chat_id: 1, text: cut, media: {:photo, "AgAC"}}) end,
        fn -> Sexy.Bot.send_document(1, "content", "a.txt", "text", kb) end,
        fn -> Sexy.Bot.edit_text(%{chat_id: 1, message_id: 2, text: cut}) end,
        fn -> Sexy.Bot.answer_callback("q", cut, false) end,
        fn -> Sexy.Bot.answer_pre_checkout("q", error: cut) end,
        # An app that encodes by itself.
        fn -> Jason.encode!(%{text: cut}) end,
        # Not Jason, but it quoted the text as well.
        fn -> Sexy.Utils.stringify_query(%{id: 1, name: "my passport-x=1"}) end
      ]

      for {call, i} <- Enum.with_index(calls, 90) do
        log = log_of(i, call)
        assert log =~ "the handler of update #{i} crashed", "call #{i} did not crash"
        for content <- ["passport", "<<", "112, 97, 115"], do: refute(log =~ content)
      end
    end

    test "a quotation mark that stands alone hides the rest of its line, not the stacktrace" do
      error = %RuntimeError{message: ~s(no user O"Brien)}
      stacktrace = [{Mod, :fun, ["my passport"], []}]
      log = log_of(110, fn -> :erlang.raise(:error, error, stacktrace) end)
      assert log =~ ~s{(RuntimeError) no user O"[hidden]"\n    Mod.fun("[hidden]")}
    end

    # Nothing else would catch what is thrown there, and the handler would run once more.
    test "a crash whose message can't be made is logged as a value, and the handler runs once" do
      for {how, i} <- Enum.with_index([fn -> throw(:up) end, fn -> exit(:up) end], 120) do
        log = log_of(i, fn -> raise Speechless, how: how, user: "my passport" end)
        assert log =~ "the handler of update #{i} crashed: (its message can't be made)"
        assert log =~ ~s(user: "[hidden]")
        refute log =~ "one of its two tries"
      end
    end

    defp log_of(id, handler) do
      {:ok, d} = Sexy.Bot.Dispatcher.start_link([])
      Updates.take?(id, 60_000)

      capture_log([level: :info], fn ->
        GenServer.cast(d, {:dispatch, id, handler})
        GenServer.call(d, :finish)
      end)
    end

    test "nor does the crash of a process linked to a handler show it" do
      stacktrace = [{Mod, :fun, ["my passport"], []}]

      crashes = fn ->
        for reason <- [
              {:function_clause, stacktrace},
              {{:badmatch, %{text: "my passport"}}, stacktrace},
              {%KeyError{key: :photo, term: %{text: "my passport"}}, stacktrace},
              {%Speechless{how: fn -> exit(:up) end, user: "my passport"}, stacktrace},
              :linked_crash
            ],
            do: spawn_link(fn -> exit(reason) end)

        # Until the handler has heard of all five.
        heard = fn -> elem(Process.info(self(), :message_queue_len), 1) end
        Stream.repeatedly(fn -> Process.sleep(5) end) |> Enum.find(fn _ -> heard.() == 5 end)
      end

      {:ok, d} = Sexy.Bot.Dispatcher.start_link([])

      handle = fn ->
        GenServer.cast(d, {:dispatch, System.unique_integer([:positive]), crashes})
        GenServer.call(d, :finish)
      end

      log = capture_log([level: :info], handle)
      assert log =~ "no function clause matching in Mod.fun/1"
      assert log =~ "no match of right hand side value"
      assert log =~ "key :photo not found"
      assert log =~ ":linked_crash"
      assert log =~ "Speechless"
      refute log =~ "one of its two tries"
      refute log =~ "passport"
      assert capture_log(handle) =~ "my passport"
    end

    test "callback_query without :data routes to handle_query and doesn't kill the batch",
         %{bypass: bypass} do
      updates = [
        %{update_id: 20, callback_query: %{id: "q", message: %{chat: %{id: 1}}}},
        %{update_id: 21, message: %{text: "after", chat: %{id: 1}}}
      ]

      expect_updates(bypass, updates)
      poll()

      assert_receive {:called, :handle_query, %{update_id: 20}}
      assert_receive {:called, :handle_message, %{update_id: 21}}
    end
  end

  # Where people have more than one bot.
  describe "a command in a group" do
    setup %{bypass: bypass} do
      {:ok, telegram} = Agent.start_link(fn -> %{name: "My_Bot", asked: 0} end)

      Bypass.stub(bypass, "GET", "/getMe", fn conn ->
        case Agent.get_and_update(telegram, &{&1.name, %{&1 | asked: &1.asked + 1}}) do
          nil -> Plug.Conn.resp(conn, 502, "Bad Gateway")
          name -> Plug.Conn.resp(conn, 200, Jason.encode!(%{ok: true, result: %{username: name}}))
        end
      end)

      %{telegram: telegram}
    end

    defp says(id, text, type \\ "supergroup"),
      do: %{update_id: id, message: %{text: text, chat: %{id: -5, type: type}}}

    test "with the name of another bot is a message like any other", %{bypass: bypass} do
      handle_all(bypass, [
        says(1, "/start@other_bot"),
        says(2, "/start@my_bot"),
        says(3, "/start@My_Bot id=1"),
        says(4, "/start"),
        says(5, "/help@other_bot please"),
        # Nobody else is there.
        says(6, "/start@other_bot", "private")
      ])

      for id <- [1, 5], do: assert_received({:called, :handle_message, %{update_id: ^id}})
      for id <- [2, 3, 4, 6], do: assert_received({:called, :handle_command, %{update_id: ^id}})
    end

    test "is looked at once more before it is left to another bot", c do
      handle_all(c.bypass, [says(1, "/start@my_bot"), says(2, "/start@my_bot")])
      assert Agent.get(c.telegram, & &1.asked) == 1
      # The bot has been given a new name.
      Agent.update(c.telegram, &%{&1 | name: "tea_bot"})
      handle_all(c.bypass, [says(3, "/start@tea_bot"), says(4, "/start@my_bot")])
      for id <- 1..3, do: assert_received({:called, :handle_command, %{update_id: ^id}})
      assert_received {:called, :handle_message, %{update_id: 4}}
    end

    test "is this bot's while Telegram doesn't say what it is called", c do
      Agent.update(c.telegram, &%{&1 | name: nil})
      handle_all(c.bypass, [says(1, "/start@other_bot")])
      assert_received {:called, :handle_command, %{update_id: 1}}
    end
  end

  # ── Fallbacks for absent optional callbacks ─────────────────

  describe "session without optional callbacks" do
    test "pre_checkout is auto-approved, poll is ignored, batch continues", %{bypass: bypass} do
      :persistent_term.put({Sexy.Bot, :session}, MinimalSession)
      stub_api(bypass, "/answerPreCheckoutQuery", :pre_checkout_answer, self())

      updates = [
        %{update_id: 70, pre_checkout_query: %{id: "pc9", from: %{id: 3}}},
        %{update_id: 71, poll: %{id: "p9"}},
        %{update_id: 72, message: %{text: "after", chat: %{id: 3}}}
      ]

      expect_updates(bypass, updates)
      poll()

      # missing handle_pre_checkout → library must approve within 10s or the payment dies
      assert_receive {:api, :pre_checkout_answer,
                      %{"pre_checkout_query_id" => "pc9", "ok" => true}}

      # missing handle_poll → logged and ignored, no crash; the batch continues
      assert_receive {:called, :handle_message, %{update_id: 72}}
    end

    # The buyer sees an error, and the owner of the shop would never know.
    test "an approval that didn't get through is an error in the log", %{bypass: bypass} do
      :persistent_term.put({Sexy.Bot, :session}, MinimalSession)
      late = ~s({"ok":false,"error_code":400,"description":"Bad Request: query is too old"})
      Bypass.stub(bypass, "POST", "/answerPreCheckoutQuery", &Plug.Conn.resp(&1, 400, late))
      update = %{update_id: 73, pre_checkout_query: %{id: "pc9", from: %{id: 3}}}

      log = capture_log([level: :error], fn -> handle_all(bypass, [update]) end)
      assert log =~ "payment" and log =~ "query is too old"
    end

    test "a payment that no callback takes is a warning with its id", %{bypass: bypass} do
      :persistent_term.put({Sexy.Bot, :session}, MinimalSession)
      payment = %{telegram_payment_charge_id: "ch_1", total_amount: 100, currency: "XTR"}
      # In a group the payer is not the chat.
      message = %{successful_payment: payment, chat: %{id: -100}, from: %{id: 4242}}

      updates = [
        %{update_id: 74, message: message},
        %{update_id: 75, message: Map.delete(message, :from)}
      ]

      log = capture_log([level: :warning], fn -> handle_all(bypass, updates) end)
      assert log =~ ~s|payment "ch_1" of user 4242|
      assert log =~ "handle_successful_payment/1"
      refute log =~ "crashed"
    end
  end

  # ── Built-in routes ─────────────────────────────────────────

  describe "built-in callback routes" do
    setup %{bypass: bypass} do
      stub_api(bypass, "/deleteMessage", :delete, self())
      stub_api(bypass, "/answerCallbackQuery", :answer, self())
      :ok
    end

    test "/_delete deletes the message with the button and answers; malformed data only answers",
         %{bypass: bypass} do
      handle_all(bypass, [press(30, "/_delete mid=77"), press(31, "/_delete")])

      assert_received {:api, :delete, %{"chat_id" => 5, "message_id" => 77}}
      assert_received {:api, :answer, %{"callback_query_id" => "q30"}}
      assert_received {:api, :answer, %{"callback_query_id" => "q31"}}
      refute_received {:api, :delete, _}
    end

    test "/_transit checks handle_transit and params before deleting", %{bypass: bypass} do
      updates = [press(40, "/_transit mid=77-cmd=order-id=42"), press(41, "/_transit mid=77")]
      handle_all(bypass, updates)

      assert_received {:called, :handle_transit, {5, "order", %{id: 42}}}
      assert_received {:api, :delete, %{"chat_id" => 5, "message_id" => 77}}
      assert_received {:api, :answer, %{"callback_query_id" => "q40"}}
      # malformed /_transit (no cmd): answered, nothing deleted, no callback
      assert_received {:api, :answer, %{"callback_query_id" => "q41"}}
      refute_received {:api, :delete, _}
      refute_received {:called, :handle_transit, _}
    end

    test "/_transit without handle_transit/3 only answers, and the log says why",
         %{bypass: bypass} do
      :persistent_term.put({Sexy.Bot, :session}, MinimalSession)
      press = press(45, "/_transit mid=77-cmd=order-id=42")
      log = capture_log([level: :warning], fn -> handle_all(bypass, [press]) end)

      assert_received {:api, :answer, %{"callback_query_id" => "q45"}}
      refute_received {:api, :delete, _}
      assert log =~ "MinimalSession"
      assert log =~ "handle_transit/3"
    end

    # Until there is something else to look at.
    test "/_transit deletes the message once the handler has finished", %{bypass: bypass} do
      handle_all(bypass, [press(46, "/_transit mid=77-cmd=slow")])
      assert_received first
      assert_received second
      assert_received third
      assert {:api, :answer, %{"callback_query_id" => "q46"}} = first
      assert {:called, :handle_transit, {5, "slow", %{}}} = second
      assert {:api, :delete, %{"message_id" => 77}} = third
    end

    @tag :capture_log
    test "and leaves it if the handler crashes: the button is there for another try",
         %{bypass: bypass} do
      handle_all(bypass, [press(47, "/_transit mid=77-cmd=boom")])
      assert_received {:api, :answer, %{"callback_query_id" => "q47"}}
      refute_received {:api, :delete, _}
    end

    # Telegram shows a clock on the button until then.
    test "a press whose handler crashes is answered", %{bypass: bypass} do
      log = capture_log(fn -> handle_all(bypass, [press(48, "/boom")]) end)
      assert_received {:api, :answer, %{"callback_query_id" => "q48"}}
      assert log =~ "the handler of update 48 crashed"
      assert log =~ "(RuntimeError) boom"
    end

    # The data of a press come from the client, the buttons of the message from Telegram.
    test "data that are on no button of the message do nothing", %{bypass: bypass} do
      menu = %{reply_markup: buttons(["/menu"])}

      updates = [
        press(50, "/_delete mid=77", menu),
        press(51, "/_delete mid=78", menu),
        press(52, "/_transit mid=77-cmd=order-id=42", menu),
        # A message without any buttons.
        press(53, "/_delete mid=77", %{reply_markup: nil})
      ]

      log = capture_log([level: :info], fn -> handle_all(bypass, updates) end)

      refute_received {:api, :delete, _}
      refute_received {:called, _, _}

      for id <- ["q50", "q51", "q52", "q53"],
          do: assert_received({:api, :answer, %{"callback_query_id" => ^id}})

      assert log =~ "message 77 in chat 5"
      # A stranger's words are not for the log.
      refute log =~ "mid="
    end

    test "a button with the id of another message deletes nothing, and the log says so",
         %{bypass: bypass} do
      updates = [press(60, "/_delete mid=78"), press(61, "/_transit mid=78-cmd=order-id=42")]
      log = capture_log([level: :warning], fn -> handle_all(bypass, updates) end)

      refute_received {:api, :delete, _}
      assert_received {:api, :answer, %{"callback_query_id" => "q60"}}
      assert_received {:api, :answer, %{"callback_query_id" => "q61"}}
      assert_received {:called, :handle_transit, {5, "order", %{id: 42}}}
      assert log =~ "message 77 in chat 5"
      assert log =~ "mid=78"
    end

    test "a button in the body of a rich message is one of its buttons", %{bypass: bypass} do
      [hide, order] = ["/_delete mid=77", "/_transit mid=77-cmd=order-id=42"]

      blocks = [
        %{type: "paragraph", text: ["Hi ", %{type: "button", button: button(hide)}]},
        %{type: "buttons", buttons: [%{text: "Site", url: "https://example.org"}, button(order)]}
      ]

      rich = %{reply_markup: nil, rich_message: %{blocks: blocks}}
      handle_all(bypass, [press(62, hide, rich), press(63, order, rich)])

      assert_received {:api, :delete, %{"chat_id" => 5, "message_id" => 77}}
      assert_received {:api, :delete, %{"chat_id" => 5, "message_id" => 77}}
      assert_received {:called, :handle_transit, {5, "order", %{id: 42}}}
    end

    # Its ids are those of the business account: in the bot's own chat with the same person
    # this one may be another message.
    test "a message of a business account is not deleted, and the log says so", %{bypass: bypass} do
      business = %{business_connection_id: "b1"}

      updates = [
        press(64, "/_delete mid=77", business),
        press(65, "/_transit mid=77-cmd=order-id=42", business)
      ]

      log = capture_log([level: :warning], fn -> handle_all(bypass, updates) end)

      refute_received {:api, :delete, _}
      assert_received {:api, :answer, %{"callback_query_id" => "q64"}}
      assert_received {:api, :answer, %{"callback_query_id" => "q65"}}
      assert_received {:called, :handle_transit, {5, "order", %{id: 42}}}
      assert log =~ "message 77 in chat 5"
      assert log =~ "business"
    end

    # So Telegram sends one that is deleted, or that it could not fetch: without its buttons.
    test "an inaccessible message is not deleted, and /_transit goes on", %{bypass: bypass} do
      gone = %{date: 0, reply_markup: nil}

      updates = [
        press(70, "/_delete mid=77", gone),
        press(71, "/_transit mid=77-cmd=order-id=42", gone)
      ]

      log = capture_log([level: :info], fn -> handle_all(bypass, updates) end)

      refute_received {:api, :delete, _}
      assert_received {:api, :answer, %{"callback_query_id" => "q70"}}
      assert_received {:api, :answer, %{"callback_query_id" => "q71"}}
      assert_received {:called, :handle_transit, {5, "order", %{id: 42}}}
      assert log =~ "message 77 in chat 5"
    end

    # A bot can choose to get presses that way (`callback_query_mode`).
    test "a press without its message is answered", %{bypass: bypass} do
      updates =
        for {id, data} <- [{80, "/_delete mid=77"}, {81, "/_transit mid=77-cmd=order-id=42"}] do
          %{update_id: id, callback_query: %{id: "q#{id}", data: data, inline_message_id: "AgA"}}
        end

      log = capture_log([level: :info], fn -> handle_all(bypass, updates) end)

      refute_received {:api, :delete, _}
      refute_received {:called, _, _}
      assert_received {:api, :answer, %{"callback_query_id" => "q80"}}
      assert_received {:api, :answer, %{"callback_query_id" => "q81"}}
      assert log =~ "without its message"
      refute log =~ "crashed"
    end

    # The button as Notification makes it, pressed.
    for {path, cmd, query} <- [
          {"/message mid=42", "message", %{mid: 42}},
          {"/run cmd=stop-id=1", "run", %{cmd: "stop", id: 1}},
          {"/show-all id=1", "show-all", %{id: 1}},
          {"/42", "42", %{}},
          {"/order id=0012", "order", %{id: "0012"}}
        ] do
      test "navigate to #{path} deletes the notification and passes all on", %{bypass: bypass} do
        stub_api(bypass, "/sendMessage", :send, self(), %{message_id: 777})
        stub_api(bypass, "/editMessageReplyMarkup", :buttons, self())

        Sexy.Bot.notify(5, %{text: "news"}, navigate: {"Open", unquote(path)})
        assert_received {:api, :buttons, %{"message_id" => 777, "reply_markup" => markup}}
        [[%{"callback_data" => data}] | _] = markup["inline_keyboard"]

        handle_all(bypass, [press(90, data, %{message_id: 777, reply_markup: markup})])

        assert_received {:api, :delete, %{"message_id" => 777}}
        expected = {5, unquote(cmd), unquote(Macro.escape(query))}
        assert_received {:called, :handle_transit, ^expected}
      end
    end
  end
end
