defmodule Sexy.Bot.SeveralBotsTest do
  # Whole bots, started the way an app does it, against one Telegram that tells them apart by
  # the token in the address.
  use ExUnit.Case, async: false

  import ExUnit.CaptureLog

  alias Sexy.Bot.Config

  @moduletag :capture_log

  defmodule Telegram do
    use Agent

    def start_link(test),
      do:
        Agent.start_link(
          fn -> %{test: test, pending: %{}, offsets: %{}, asked: %{}, poll_for: 20} end,
          name: __MODULE__
        )

    # So long it waits for something new, ms.
    def poll_for(ms), do: Agent.update(__MODULE__, &%{&1 | poll_for: ms})

    def put(bot, updates) do
      new = for {id, chat, text} <- updates, do: update(id, chat, text)
      Agent.update(__MODULE__, &update_in(&1.pending[bot], fn old -> (old || []) ++ new end))
    end

    defp update(id, chat, text),
      do: %{update_id: id, message: %{text: text, chat: %{id: chat}, from: %{id: chat}}}

    def pending(bot),
      do: Agent.get(__MODULE__, fn s -> for u <- s.pending[bot] || [], do: u.update_id end)

    # The offsets a bot has asked with, the last one first.
    def offsets(bot), do: Agent.get(__MODULE__, &(&1.offsets[bot] || []))

    def call(conn) do
      ["bot" <> token, method] = conn.path_info
      {bot, ":" <> _} = Integer.parse(token)
      {:ok, body, conn} = Plug.Conn.read_body(conn)
      {status, answer} = answer(bot, method, Jason.decode!(body))

      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(status, Jason.encode!(answer))
    end

    # Bot 409 is polled by somebody else too.
    defp answer(409, "getUpdates", _),
      do: {409, %{ok: false, error_code: 409, description: "Conflict: terminated by other"}}

    defp answer(bot, "getUpdates", %{"offset" => offset} = asked) do
      updates =
        Agent.get_and_update(__MODULE__, fn s ->
          kept = Enum.filter(s.pending[bot] || [], &(&1.update_id >= offset))
          # As in delivery_test.exs: one only if the same is asked again within 0.5 s.
          now = System.monotonic_time(:millisecond)
          {last, at} = s.asked[bot] || {nil, 0}
          limit = if offset == last and now < at + 500, do: 1, else: asked["limit"] || 100
          s = put_in(s.asked[bot], {kept != [] && offset, now})
          s = put_in(s.pending[bot], kept)
          {Enum.take(kept, limit), update_in(s.offsets[bot], &[offset | &1 || []])}
        end)

      if updates == [], do: Process.sleep(Agent.get(__MODULE__, & &1.poll_for))
      {200, %{ok: true, result: updates}}
    end

    defp answer(bot, method, body) do
      send(Agent.get(__MODULE__, & &1.test), {:sent_by, bot, method, body})
      {200, %{ok: true, result: %{message_id: 1}}}
    end
  end

  # One module for all of them, as in an app that runs the bots of its customers.
  defmodule Shop do
    @behaviour Sexy.Bot.Session

    @impl true
    def handle_message(%{update_id: id, message: %{text: text, chat: %{id: chat}}}) do
      say({:started, Sexy.Bot.current_bot(), id})
      act(text, chat)
      say({:done, Sexy.Bot.current_bot(), id})
    end

    defp act("sleep " <> ms, _), do: ms |> String.to_integer() |> Process.sleep()
    defp act("wait", _), do: say({:waits, self()}) && receive(do: (:go -> :ok))
    defp act("tell admin", chat), do: Sexy.Bot.with_bot(:admin, fn -> hello(chat) end)
    defp act("raise", _), do: raise("boom")

    defp act("in a task", chat) do
      task = Task.async(fn -> say({:task, catch_error(hello(chat))}) end)
      Task.await(task)
    end

    defp act("pass it on", chat) do
      bot = Sexy.Bot.current_bot()
      Task.await(Task.async(fn -> Sexy.Bot.with_bot(bot, fn -> hello(chat) end) end))
    end

    defp act("close me", _), do: say({:closed, Sexy.Bot.close(Sexy.Bot.current_bot())})
    defp act("for a moment", chat), do: Sexy.Bot.delete_message(chat, 5, after: 0.05)
    defp act("hi", chat), do: hello(chat)

    defp hello(chat), do: Sexy.Bot.send(%{chat_id: chat, text: "hello"})
    defp say(message), do: send(:persistent_term.get(__MODULE__), message)

    @impl true
    def get_message_id(_), do: nil
    @impl true
    def on_message_sent(_, _, _, _), do: say({:saved_for, Sexy.Bot.current_bot()})
    @impl true
    def handle_command(_), do: :ok
    @impl true
    def handle_query(_), do: :ok
    @impl true
    def handle_chat_member(_), do: :ok
  end

  setup do
    bypass = Bypass.open()
    start_supervised!({Telegram, self()})
    :persistent_term.put(Shop, self())
    Bypass.stub(bypass, :any, :any, &Telegram.call/1)

    # As in a new VM: where a bot was is kept by its number.
    on_exit(fn ->
      for id <- [1, 2, 3, 409], do: Registry.delete_meta(Sexy.Bot.Registry, {:offset, id})
    end)

    %{url: "http://localhost:#{bypass.port}"}
  end

  defp bot(url, number, opts \\ []),
    do: Keyword.merge([token: "#{number}:secret", session: Shop, api_url: url], opts)

  defp wait_until(fun, tries \\ 250) do
    cond do
      fun.() -> :ok
      tries == 0 -> flunk("condition not met in time")
      true -> Process.sleep(20) && wait_until(fun, tries - 1)
    end
  end

  describe "bots known beforehand" do
    setup %{url: url} do
      children = [{Sexy.Bot, bot(url, 1, name: :shop)}, {Sexy.Bot, bot(url, 2, name: :admin)}]

      start_supervised!(%{
        id: :app,
        type: :supervisor,
        start: {Supervisor, :start_link, [children, [strategy: :one_for_one]]}
      })

      :ok
    end

    # Chats and updates have the same numbers with both.
    test "each answers its own people" do
      Telegram.put(1, [{10, 7, "hi"}])
      assert_receive {:sent_by, 1, "sendMessage", %{"chat_id" => 7}}, 2_000
      assert_receive {:saved_for, :shop}
      assert_receive {:done, :shop, 10}

      Telegram.put(2, [{10, 7, "hi"}])
      assert_receive {:sent_by, 2, "sendMessage", %{"chat_id" => 7}}, 2_000
      assert_receive {:saved_for, :admin}
      assert_receive {:done, :admin, 10}
      refute_received {:sent_by, _, _, _}
    end

    test "with_bot/2 is another bot until it returns, however it does" do
      Telegram.put(1, [{10, 7, "tell admin"}])
      assert_receive {:sent_by, 2, "sendMessage", _}, 2_000
      assert_receive {:saved_for, :admin}
      assert_receive {:done, :shop, 10}, 2_000

      assert Sexy.Bot.with_bot(:shop, fn ->
               assert_raise RuntimeError, fn ->
                 Sexy.Bot.with_bot(:admin, fn -> raise "boom" end)
               end

               catch_throw(Sexy.Bot.with_bot(:admin, fn -> throw(:up) end))
               Sexy.Bot.current_bot()
             end) == :shop

      assert Sexy.Bot.current_bot() == nil
    end

    test "a call that names no bot raises and says what to do, also in a handler's Task" do
      Telegram.put(1, [{10, 7, "in a task"}, {11, 7, "pass it on"}])
      assert_receive {:task, %ArgumentError{message: message}}, 2_000
      assert message =~ "with_bot"
      assert message =~ ":admin" and message =~ ":shop"
      refute message =~ "secret"
      assert_receive {:sent_by, 1, "sendMessage", _}, 2_000

      for call <- [
            fn -> Sexy.Bot.send(%{chat_id: 1, text: "hi"}) end,
            fn -> Sexy.Bot.get_me() end,
            fn -> Sexy.Bot.delete_message(1, 2, after: 1) end,
            fn -> Sexy.Bot.download("AgAC") end,
            fn -> Sexy.Bot.health() end
          ],
          do: assert_raise(ArgumentError, ~r/with_bot/, call)

      assert_raise ArgumentError, ~r/:shoop.*:admin/s, fn ->
        Sexy.Bot.with_bot(:shoop, fn -> :never end)
      end
    end

    test "a message that is deleted later goes to its own bot" do
      Telegram.put(2, [{10, 7, "for a moment"}])
      assert_receive {:sent_by, 2, "deleteMessage", %{"message_id" => 5}}, 2_000
    end

    test "busy handlers and a crash of one leave the other alone" do
      Telegram.put(1, for(chat <- 1..20, do: {chat, chat, "sleep 600"}))
      assert_receive {:started, :shop, _}, 2_000
      Telegram.put(2, [{10, 7, "hi"}])
      assert_receive {:done, :admin, 10}, 2_000
      refute_received {:done, :shop, _}

      admin = Sexy.Bot.whereis(:admin)
      shop = Sexy.Bot.whereis(:shop)
      break(:shop)
      wait_until(fn -> Sexy.Bot.whereis(:shop) not in [nil, shop] end)
      Telegram.put(2, [{11, 7, "hi"}])
      assert_receive {:done, :admin, 11}, 2_000
      assert Sexy.Bot.whereis(:admin) == admin
    end

    test "what waits with one of them is not forgotten with another of its processes" do
      Telegram.put(1, [{10, 7, "wait"}, {11, 7, "hi"}])
      assert_receive {:waits, _handler}, 2_000

      Process.exit(GenServer.whereis(Config.process(:shop, Config)), :kill)
      polls = length(Telegram.offsets(1))
      wait_until(fn -> length(Telegram.offsets(1)) > polls + 1 end)
      assert Telegram.pending(1) == [10, 11]

      # So they come again if their queue is next.
      queues = Config.process(:shop, Sexy.Bot.Dispatchers)
      Process.exit(GenServer.whereis({:via, PartitionSupervisor, {queues, 7}}), :kill)
      assert_receive {:waits, handler}, 2_000
      send(handler, :go)
      assert_receive {:done, :shop, 11}, 2_000
    end

    test "what is at work with one of them is handled once, though Config ends" do
      handled_once(:shop, 1)
    end

    test "while one of its processes is started again a bot is there for all others" do
      bot = Sexy.Bot.whereis(:shop)
      config = GenServer.whereis(Config.process(:shop, Config))
      ref = Process.monitor(config)

      log =
        capture_log(fn ->
          # It takes as long as this test likes.
          :ok = :sys.suspend(bot)
          Process.exit(config, :kill)
          assert_receive {:DOWN, ^ref, _, _, _}

          Telegram.put(1, [{10, 7, "hi"}])
          assert_receive {:sent_by, 1, "sendMessage", %{"chat_id" => 7}}, 2_000
          assert_receive {:done, :shop, 10}, 2_000
          wait_until(fn -> Telegram.pending(1) == [] end)

          :ok = :sys.resume(bot)

          wait_until(fn ->
            GenServer.whereis(Config.process(:shop, Config)) not in [nil, config]
          end)

          Telegram.put(1, [{11, 7, "hi"}])
          assert_receive {:done, :shop, 11}, 2_000
        end)

      assert Sexy.Bot.whereis(:shop) == bot
      refute log =~ "[error]"
    end

    test "the log and the health say which bot" do
      Telegram.put(1, [{10, 7, "raise"}])

      log =
        capture_log(fn ->
          assert_receive {:started, :shop, 10}, 2_000
          Process.sleep(50)
        end)

      assert log =~ "Sexy.Bot :shop | the handler of update 10 crashed"

      wait_until(fn -> Sexy.Bot.health(:admin).last_ok_at end)
      assert %{last_ok_at: nil} = Sexy.Bot.health(:nobody)
      assert Enum.sort(Sexy.Bot.list()) == [:admin, :shop]
    end

    test "close/1 is for bots that open/1 has started" do
      assert Sexy.Bot.close(:shop) == {:error, :not_found}
      assert Sexy.Bot.whereis(:shop)
    end
  end

  describe "bots opened while the app runs" do
    setup do
      start_supervised!(Sexy.Bots)
      :ok
    end

    test "as many as there are, named by their number, one module for all", %{url: url} do
      for number <- 1..3, do: assert({:ok, ^number} = Sexy.Bot.open(bot(url, number)))
      for number <- 1..3, do: Telegram.put(number, [{10, 7, "hi"}])

      for number <- 1..3 do
        assert_receive {:done, ^number, 10}, 2_000
        assert_received {:sent_by, ^number, "sendMessage", _}
      end
    end

    test "next to those in the list, under any name", %{url: url} do
      start_supervised!({Sexy.Bot, bot(url, 1, name: :admin)})
      assert {:ok, {"shop", 42}} = Sexy.Bot.open(bot(url, 2, name: {"shop", 42}))
      Telegram.put(2, [{10, 7, "tell admin"}])
      assert_receive {:sent_by, 1, "sendMessage", _}, 2_000
      assert_receive {:done, {"shop", 42}, 10}
    end

    test "what is at work with one of them is handled once, though Config ends", %{url: url} do
      {:ok, 1} = Sexy.Bot.open(bot(url, 1))
      handled_once(1, 1)
    end

    test "one bot runs once, whatever its name, and a name belongs to one bot", %{url: url} do
      {:ok, 1} = Sexy.Bot.open(bot(url, 1))
      pid = Sexy.Bot.whereis(1)
      assert {:error, {:already_started, ^pid}} = Sexy.Bot.open(bot(url, 1))
      assert {:error, {:already_started, ^pid}} = Sexy.Bot.open(bot(url, 1, name: :other))
      # A new token of the same bot.
      assert {:error, {:already_started, ^pid}} = Sexy.Bot.open(bot(url, 1, token: "1:new"))
      assert {:error, {:already_started, ^pid}} = Sexy.Bot.open(bot(url, 2, name: 1))
      assert {:error, {:already_started, ^pid}} = Sexy.Bot.start_link(bot(url, 1, name: :other))
      assert Sexy.Bot.list() == [1]

      # Of many at once one gets through.
      opened =
        1..20 |> Task.async_stream(fn _ -> Sexy.Bot.open(bot(url, 2)) end) |> Enum.to_list()

      assert Enum.count(opened, &(&1 == {:ok, {:ok, 2}})) == 1
      assert Enum.count(opened, &match?({:ok, {:error, {:already_started, _}}}, &1)) == 19
    end

    test "close/1 lets the handlers finish, and the bot can be opened again", %{url: url} do
      {:ok, 1} = Sexy.Bot.open(bot(url, 1))
      ref = Process.monitor(Sexy.Bot.whereis(1))
      Telegram.put(1, [{10, 7, "sleep 200"}, {11, 7, "hi"}])
      assert_receive {:started, 1, 10}, 2_000

      assert Sexy.Bot.close(1) == :ok
      assert_received {:done, 1, 10}
      assert_received {:done, 1, 11}
      assert Telegram.pending(1) == []
      assert_receive {:DOWN, ^ref, _, _, {:shutdown, :closed}}
      assert Sexy.Bot.whereis(1) == nil
      assert Sexy.Bot.close(1) == {:error, :not_found}
      assert_raise ArgumentError, fn -> Sexy.Bot.with_bot(1, fn -> :never end) end

      assert {:ok, 1} = Sexy.Bot.open(bot(url, 1))
      Telegram.put(1, [{12, 7, "hi"}])
      assert_receive {:done, 1, 12}, 2_000
      refute_received {:started, 1, 10}
    end

    # Each would wait for the other, and the update would come again and close the next one.
    test "a handler may close its own bot", %{url: url} do
      {:ok, 1} = Sexy.Bot.open(bot(url, 1))
      ref = Process.monitor(Sexy.Bot.whereis(1))
      Telegram.put(1, [{10, 7, "close me"}])
      assert_receive {:closed, :ok}, 2_000
      assert_receive {:done, 1, 10}, 1_000
      assert_receive {:DOWN, ^ref, _, _, {:shutdown, :closed}}, 2_000
      assert Telegram.pending(1) == []
    end

    test "closing one that hangs holds up neither opening nor closing others", %{url: url} do
      for number <- 1..2, do: {:ok, _} = Sexy.Bot.open(bot(url, number))
      Telegram.put(1, [{10, 7, "sleep 1500"}])
      assert_receive {:started, 1, 10}, 2_000
      closing = Task.async(fn -> Sexy.Bot.close(1) end)
      Process.sleep(50)

      {time, _} =
        :timer.tc(fn ->
          assert {:ok, 3} = Sexy.Bot.open(bot(url, 3))
          assert :ok = Sexy.Bot.close(2)
        end)

      assert time < 1_000_000
      assert Task.await(closing) == :ok
    end

    test "one that keeps failing goes alone, and its token isn't in the log", %{url: url} do
      for number <- 1..2, do: {:ok, _} = Sexy.Bot.open(bot(url, number))
      ref = Process.monitor(Sexy.Bot.whereis(1))

      log =
        capture_log(fn ->
          break(1)
          assert_receive {:DOWN, ^ref, _, _, _}, 2_000
          Process.sleep(50)
        end)

      refute log =~ "secret"
      # Nothing else says so: Elixir leaves the reports of supervisors out of the log.
      assert log =~ "[error] Sexy.Bots | the bot 1 has stopped by itself"
      assert log =~ "Sexy.Bot.open/1 starts it anew"
      refute log =~ "the bot 2 has"
      assert Sexy.Bot.list() == [2]
      Telegram.put(2, [{10, 7, "hi"}])
      assert_receive {:done, 2, 10}, 2_000
      assert {:ok, 1} = Sexy.Bot.open(bot(url, 1))
    end

    test "one that is closed, or stops with the others, hasn't failed", %{url: url} do
      for number <- 1..3, do: {:ok, _} = Sexy.Bot.open(bot(url, number))

      log =
        capture_log(fn ->
          assert Sexy.Bot.close(1) == :ok
          stop_supervised!(Sexy.Bots)
        end)

      refute log =~ "has stopped by itself"
    end

    test "one that fails is named also after a crash of the watcher itself", %{url: url} do
      {:ok, 1} = Sexy.Bot.open(bot(url, 1))
      old = Process.whereis(Sexy.Bots.Watcher)
      Process.exit(old, :kill)
      wait_until(fn -> Process.whereis(Sexy.Bots.Watcher) not in [nil, old] end)
      ref = Process.monitor(Sexy.Bot.whereis(1))

      log =
        capture_log(fn ->
          break(1)
          assert_receive {:DOWN, ^ref, _, _, _}, 2_000
          Process.sleep(50)
        end)

      assert log =~ "Sexy.Bots | the bot 1 has stopped by itself"
      # The bots are still there.
      assert {:ok, 2} = Sexy.Bot.open(bot(url, 2))
    end

    test "one that is deaf says so", %{url: url} do
      log =
        capture_log(fn ->
          {:ok, 409} = Sexy.Bot.open(bot(url, 409))
          wait_until(fn -> Sexy.Bot.health(409).last_error end)
        end)

      assert Sexy.Bot.health(409).last_error == {:http_status, 409}
      assert log =~ "Sexy.Bot.Poller 409 | getUpdates failed"
    end

    # A name can be given to another bot. Going on from the place of the first would confirm
    # updates that nobody has seen.
    test "where a bot was is kept by its number, not by its name", %{url: url} do
      {:ok, :shop} = Sexy.Bot.open(bot(url, 1, name: :shop))
      Telegram.put(1, [{500, 7, "hi"}])
      assert_receive {:done, :shop, 500}, 2_000
      :ok = Sexy.Bot.close(:shop)

      Telegram.put(2, [{10, 7, "hi"}])
      {:ok, :shop} = Sexy.Bot.open(bot(url, 2, name: :shop))
      assert_receive {:done, :shop, 10}, 2_000
      assert List.last(Telegram.offsets(2)) == 0

      {:ok, :again} = Sexy.Bot.open(bot(url, 1, name: :again))
      asked = length(Telegram.offsets(1))
      wait_until(fn -> length(Telegram.offsets(1)) > asked end)
      assert hd(Telegram.offsets(1)) == 501
    end

    test "nothing of a closed bot is left", %{url: url} do
      left = fn ->
        {length(:ets.all()), length(Process.list()), Registry.count(Sexy.Bot.Registry)}
      end

      {:ok, 1} = Sexy.Bot.open(bot(url, 1))
      :ok = Sexy.Bot.close(1)
      wait_until(fn -> Registry.count(Sexy.Bot.Registry) == 0 end)
      {tables, processes, 0} = left.()

      for _ <- 1..3 do
        for n <- 1..3, do: {:ok, _} = Sexy.Bot.open(bot(url, n))
        for n <- 1..3, do: :ok = Sexy.Bot.close(n)
      end

      # The HTTP client keeps a few connections.
      wait_until(fn ->
        {t, p, r} = left.()
        r == 0 and t <= tables and p < processes + 16
      end)
    end

    test "the token isn't in the state of the bot's processes either", %{url: url} do
      {:ok, 1} = Sexy.Bot.open(bot(url, 1))
      supervisor = Sexy.Bot.whereis(1)

      for {_, pid, _, _} <- [{0, supervisor, 0, 0} | Supervisor.which_children(supervisor)],
          do: refute(inspect(:sys.get_state(pid), limit: :infinity) =~ "secret")
    end

    test "open/1 without a token is an error, not a raise: it is a row of a customer", %{url: url} do
      for empty <- [nil, "", " \n"], name <- [[], [name: :shop]] do
        assert Sexy.Bot.open(bot(url, 1, [token: empty] ++ name)) == {:error, :no_token}
      end

      assert Sexy.Bot.list() == []

      # A mistake in the code is none of that, with or without a token.
      assert_raise ArgumentError, ~r/nmae/, fn ->
        Sexy.Bot.open(bot(url, 1, token: nil, nmae: :shop))
      end

      # At the start of the app it is a variable that isn't set.
      assert_raise ArgumentError, ~r/:token/, fn ->
        Sexy.Bot.start_link(bot(url, 1, token: nil, name: :shop))
      end
    end

    test "a token is taken without what was copied along with it", %{url: url} do
      assert Sexy.Bot.open(bot(url, 1, token: " 1:secret\r\n")) == {:ok, 1}
      assert %{ok: true} = Sexy.Bot.with_bot(1, fn -> Sexy.Bot.send_message(5, "hi") end)
      assert_received {:sent_by, 1, "sendMessage", %{"chat_id" => 5}}

      # So it is the same bot, and not a second one that polls with the same token.
      assert {:error, {:already_started, _}} = Sexy.Bot.open(bot(url, 1, name: :again))
    end

    test "open/1 without a name is an error for a token that has no number to name it by" do
      # What a customer has typed: a row of your data, like an empty one.
      for token <- ["no-number", "1secret", "12 34:secret", ":secret"] do
        assert Sexy.Bot.open(bot("http://localhost:9", 1, token: token)) == {:error, :bad_token}
      end

      assert Sexy.Bot.list() == []

      # A mistake in the code raises all the same.
      assert_raise ArgumentError, ~r/nmae/, fn ->
        Sexy.Bot.open(bot("http://localhost:9", 1, token: "no-number", nmae: :shop))
      end

      # With a name the token isn't looked into. Whether it is good, Telegram says.
      assert {:ok, :shop} =
               Sexy.Bot.open(bot("http://localhost:9", 1, token: "no-number", name: :shop))

      assert Sexy.Bot.close(:shop) == :ok
    end

    test "open/1 raises in the caller, and what it needs is said", %{url: url} do
      for {error, opts} <- [
            {~r/:api_url/, bot("localhost", 1)},
            {~r/:name/, bot(url, 1, name: nil)},
            {~r/nmae/, bot(url, 1, nmae: :shop)}
          ] do
        error = assert_raise ArgumentError, error, fn -> Sexy.Bot.open(opts) end
        refute error.message =~ "secret"
      end

      stop_supervised!(Sexy.Bots)
      assert_raise ArgumentError, ~r/Sexy\.Bots/, fn -> Sexy.Bot.open(bot(url, 1)) end
      assert Sexy.Bot.close(1) == {:error, :not_found}
    end
  end

  describe "a bot without a name" do
    test "is alone", %{url: url} do
      start_supervised!({Sexy.Bot, bot(url, 1)})
      # The names it has always had.
      assert Process.whereis(Sexy.Bot) && Process.whereis(Sexy.Bot.Poller)
      assert Sexy.Bot.list() == []
      Telegram.put(1, [{10, 7, "hi"}, {11, 7, "pass it on"}])
      assert_receive {:done, nil, 11}, 2_000
      assert %{ok: true} = Sexy.Bot.send(%{chat_id: 1, text: "hi"})

      for start <- [
            fn -> Sexy.Bot.start_link(bot(url, 2, name: :shop)) end,
            fn -> Sexy.Bots.start_link([]) end
          ],
          do: assert_raise(ArgumentError, ~r/without a name/, start)
    end

    test "doesn't start where there are others", %{url: url} do
      start_supervised!(Sexy.Bots)
      assert_raise ArgumentError, ~r/:name/, fn -> Sexy.Bot.start_link(bot(url, 1)) end
      stop_supervised!(Sexy.Bots)
      start_supervised!({Sexy.Bot, bot(url, 2, name: :shop)})
      assert_raise ArgumentError, ~r/:name/, fn -> Sexy.Bot.start_link(bot(url, 1)) end
    end
  end

  describe "if the registry of the names crashes" do
    # Its supervisor gives up at the fourth crash in five seconds, and these tests are quick.
    setup do
      restart_registry()
    end

    test "bots in the list come back, at once", %{url: url} do
      start_supervised!({Sexy.Bot, bot(url, 1, name: :shop)}, restart: :permanent)
      Telegram.put(1, [{9, 7, "sleep 300"}])
      assert_receive {:started, :shop, 9}, 2_000
      # The bot has gone on without this one, and Telegram has forgotten it.
      [{_, %{updates: updates}}] = Registry.lookup(Sexy.Bot.Registry, {:shop, :config})
      now = System.monotonic_time(:millisecond)
      :ets.insert(updates, {8, self(), 1, :forgotten, now, now, :infinity})
      old = Sexy.Bot.whereis(:shop)
      ref = Process.monitor(old)

      log =
        capture_log(fn ->
          crash_registry()
          assert_receive {:DOWN, ^ref, _, _, _}, 1_000
          # What was being handled wasn't finished, so Telegram gives it again.
          assert_receive {:started, :shop, 9}, 5_000
          Telegram.put(1, [{10, 7, "hi"}])
          assert_receive {:done, :shop, 10}, 5_000
        end)

      assert Sexy.Bot.whereis(:shop) != old
      assert log =~ "[error] Sexy.Bot :shop | the registry of the names has failed"

      assert log =~
               "[error] Sexy.Bot :shop | update 8 is lost: the bot stopped"

      refute log =~ "unexpected message"
      refute log =~ "secret"
    end

    test "bots opened while the app runs come back too", %{url: url} do
      start_supervised!(Sexy.Bots)
      for number <- 1..3, do: {:ok, _} = Sexy.Bot.open(bot(url, number))
      old = for number <- 1..3, do: Sexy.Bot.whereis(number)
      # One of them is at work.
      Telegram.put(1, [{10, 7, "sleep 300"}])
      assert_receive {:started, 1, 10}, 2_000

      log =
        capture_log(fn ->
          crash_registry()

          wait_until(fn ->
            now = for number <- 1..3, do: Sexy.Bot.whereis(number)
            Enum.all?(now) and now -- old == now
          end)

          # What was being handled wasn't finished, so Telegram gives it again.
          assert_receive {:started, 1, 10}, 5_000
          assert_receive {:done, 1, 10}, 5_000
          Telegram.put(2, [{10, 7, "hi"}])
          assert_receive {:done, 2, 10}, 5_000
        end)

      assert Enum.sort(Sexy.Bot.list()) == [1, 2, 3]
      assert log =~ "[error] Sexy.Bot 3 | the registry of the names has failed"
      refute log =~ "has stopped by itself"
      refute log =~ "secret"

      # They are those of open/1 as before: closed by close/1, and watched.
      assert Sexy.Bot.close(3) == :ok
      ref = Process.monitor(Sexy.Bot.whereis(2))

      assert capture_log(fn ->
               break(2)
               assert_receive {:DOWN, ^ref, _, _, _}, 2_000
               Process.sleep(50)
             end) =~ "Sexy.Bots | the bot 2 has stopped by itself"

      assert Sexy.Bot.list() == [1]
    end

    test "twice in a row", %{url: url} do
      start_supervised!(Sexy.Bots)
      {:ok, 1} = Sexy.Bot.open(bot(url, 1))

      for _ <- 1..2 do
        old = Sexy.Bot.whereis(1)
        crash_registry()
        wait_until(fn -> Sexy.Bot.whereis(1) not in [nil, old] end)
      end

      Telegram.put(1, [{10, 7, "hi"}])
      assert_receive {:done, 1, 10}, 5_000
    end

    # Nobody finds the last one any more. It still waits for Telegram's answer, and ends then.
    test "one that the app opens again at once isn't deaf when the last one ends", %{url: url} do
      start_supervised!(Sexy.Bots)
      {:ok, 1} = Sexy.Bot.open(bot(url, 1))
      ref = Process.monitor(Sexy.Bot.whereis(1))
      Telegram.poll_for(1_000)
      polls = length(Telegram.offsets(1))
      wait_until(fn -> length(Telegram.offsets(1)) > polls + 1 end)

      Telegram.poll_for(20)
      crash_registry()
      wait_until(fn -> Sexy.Bot.whereis(1) || match?({:ok, 1}, Sexy.Bot.open(bot(url, 1))) end)
      refute_received {:DOWN, ^ref, _, _, _}
      assert_receive {:DOWN, ^ref, _, _, _}, 5_000

      Telegram.put(1, [{10, 7, "hi"}])
      assert_receive {:done, 1, 10}, 2_000
    end

    # The bot takes its name first, and all the rest a moment later.
    test "in the middle of open/1", %{url: url} do
      start_supervised!(Sexy.Bots)

      crashing =
        Task.async(fn ->
          for _ <- 1..3 do
            Process.sleep(Enum.random(1..15))
            crash_registry()
          end
        end)

      for number <- 1..40, do: assert({:ok, ^number} = Sexy.Bot.open(bot(url, number)))
      Task.await(crashing)
      wait_until(fn -> Enum.sort(Sexy.Bot.list()) == Enum.to_list(1..40) end)

      # None of them is one that runs and isn't found.
      wait_until(fn ->
        opened = DynamicSupervisor.which_children(Sexy.Bots.Opened)

        Enum.sort(for {_, pid, _, _} <- opened, do: pid) ==
          Enum.sort(for number <- 1..40, do: Sexy.Bot.whereis(number))
      end)

      for number <- [1, 20, 40], do: Telegram.put(number, [{10, 7, "hi"}])
      for number <- [1, 20, 40], do: assert_receive({:done, ^number, 10}, 5_000)
    end

    test "one that the app has closed meanwhile stays closed", %{url: url} do
      start_supervised!(Sexy.Bots)
      for number <- 1..2, do: {:ok, _} = Sexy.Bot.open(bot(url, number))
      :ok = Sexy.Bot.close(1)
      old = Sexy.Bot.whereis(2)
      crash_registry()
      wait_until(fn -> Sexy.Bot.whereis(2) not in [nil, old] end)
      assert Sexy.Bot.list() == [2]
    end

    test "also when all of the registry is started anew", %{url: url} do
      start_supervised!({Sexy.Bot, bot(url, 1, name: :shop)}, restart: :permanent)
      start_supervised!(Sexy.Bots)
      {:ok, 2} = Sexy.Bot.open(bot(url, 2))
      old = for name <- [:shop, 2], do: Sexy.Bot.whereis(name)
      Telegram.put(2, [{10, 7, "sleep 300"}])
      assert_receive {:started, 2, 10}, 2_000

      restart_registry(fn -> Process.sleep(50) end)

      wait_until(fn ->
        now = for name <- [:shop, 2], do: Sexy.Bot.whereis(name)
        Enum.all?(now) and now -- old == now
      end)

      # Where the bots were is gone with it. They begin with all that Telegram still has.
      assert_receive {:done, 2, 10}, 5_000
      Telegram.put(1, [{10, 7, "hi"}])
      assert_receive {:done, :shop, 10}, 5_000
    end

    # It has forgotten with what they were opened.
    test "after a crash of the watcher the log names the bots that are gone", %{url: url} do
      start_supervised!(Sexy.Bots)
      {:ok, 1} = Sexy.Bot.open(bot(url, 1))
      watcher = Process.whereis(Sexy.Bots.Watcher)
      Process.exit(watcher, :kill)
      wait_until(fn -> Process.whereis(Sexy.Bots.Watcher) not in [nil, watcher] end)
      ref = Process.monitor(Sexy.Bot.whereis(1))

      log =
        capture_log(fn ->
          crash_registry()
          assert_receive {:DOWN, ^ref, _, _, _}, 2_000
          Process.sleep(50)
        end)

      assert log =~ "Sexy.Bots | the bot 1 has stopped by itself"
      assert Sexy.Bot.list() == []
      assert {:ok, 1} = Sexy.Bot.open(bot(url, 1))
    end
  end

  # Telegram brings an update until it is told to forget it. Only the table of the bot says that
  # it is at work already.
  defp handled_once(name, number) do
    Telegram.put(number, [{10, 7, "wait"}, {11, 7, "hi"}])
    assert_receive {:waits, handler}, 2_000

    config = fn -> GenServer.whereis(Config.process(name, Config)) end
    old = config.()
    Process.exit(old, :kill)
    wait_until(fn -> config.() not in [nil, old] end)
    polls = length(Telegram.offsets(number))
    wait_until(fn -> length(Telegram.offsets(number)) > polls + 1 end)

    send(handler, :go)
    wait_until(fn -> Telegram.pending(number) == [] end)
    for id <- [10, 11], do: assert_received({:started, ^name, ^id})
    refute_received {:started, _, _}
  end

  # Its only part holds all the names, and takes them along.
  defp crash_registry do
    [{_, part, _, _}] = Supervisor.which_children(Sexy.Bot.Registry)
    Process.exit(part, :kill)
    await_another_part(part)
  end

  # Who looks into the registry before that finds none there at all.
  defp await_another_part(old) do
    case Supervisor.which_children(Sexy.Bot.Registry) do
      [{_, new, _, _}] when is_pid(new) and new != old -> :ok
      _ -> Process.sleep(1) && await_another_part(old)
    end
  end

  defp restart_registry(meanwhile \\ fn -> :ok end) do
    :ok = Supervisor.terminate_child(Sexy.Supervisor, Sexy.Bot.Registry)
    meanwhile.()
    {:ok, _} = Supervisor.restart_child(Sexy.Supervisor, Sexy.Bot.Registry)
    :ok
  end

  # Until its supervisor gives up.
  defp break(name) do
    bot = Sexy.Bot.whereis(name)

    wait_until(fn ->
      for {pid, _} <- Registry.lookup(Sexy.Bot.Registry, {name, Config}),
          do: Process.exit(pid, :kill)

      Sexy.Bot.whereis(name) != bot
    end)
  end
end
