defmodule Sexy.DocsTest do
  # The api_url of the bot is global.
  use ExUnit.Case, async: false

  test "the reference names every public function of Sexy.Bot and Sexy.TDL" do
    for {module, page} <- [{Sexy.Bot, "guides/bot-reference.md"}, {Sexy.TDL, "README.md"}],
        text = File.read!(page),
        {name, _arity} <- module.__info__(:functions),
        name not in [:child_spec, :init, :start_link] do
      assert text =~ "`#{name}(", "#{inspect(module)}.#{name} is missing in #{page}"
    end
  end

  # What a page shows is promised until 2.0.
  test "the pages show no function without a text, and none of the processes behind the calls" do
    {:ok, modules} = :application.get_key(:sexy, :modules)
    {:ok, generated} = Regex.compile("^Sexy\\.TDL\\.(Object|Method)\\.")

    shown =
      for module <- modules,
          not Regex.match?(generated, inspect(module)),
          {:docs_v1, _, _, _, page, _, docs} <- [Code.fetch_docs(module)],
          page != :hidden,
          {{:function, name, arity}, _, _, text, _} <- docs,
          text != :hidden,
          do: {module, "#{name}/#{arity}", text}

    # The calls of Sexy.Bot, which has the texts.
    assert for({module, name, :none} <- shown, module != Sexy.Bot.Api, do: {module, name}) == []

    inside = [
      Sexy.Bot.Dispatcher,
      Sexy.Bot.Poller,
      Sexy.TDL.Backend,
      Sexy.TDL.Handler,
      Sexy.TDL.Riser
    ]

    assert for({module, name, _text} <- shown, module in inside, do: {module, name}) == []
  end

  test "the pages say that this version is not on Hex, as long as it isn't" do
    dev? = Mix.Project.config()[:version] =~ "-dev"
    [changes | _] = Regex.run(~r/^## .*$/m, File.read!("CHANGELOG.md"))

    assert File.read!("README.md") =~ "is not on Hex yet" == dev?
    assert changes =~ "not released yet" == dev?
  end

  # So nothing goes out as "Unreleased".
  test "a new version has its own place in the changelog and in the upgrade guide" do
    version = String.replace_suffix(Mix.Project.config()[:version], "-dev", "")

    for {file, place} <- [
          {"CHANGELOG.md", ~r/^## (\d+\.\d+\.\d+)/m},
          {"UPGRADING.md", ~r/^\| \*\*(\d+\.\d+\.\d+)\*\*/m}
        ] do
      [_, newest] = Regex.run(place, File.read!(file))
      assert newest == version, "#{file} ends with #{newest}, mix.exs has #{version}"
    end
  end

  # The guides, the front page and the setup task had it under /tmp, one after another.
  test "every example of a TDLib session names a folder for the login, none under /tmp" do
    code = Path.wildcard("lib/**/*.ex") -- ["lib/tdl/method.ex", "lib/tdl/object.ex"]

    pages =
      for file <- ["README.md" | Path.wildcard("guides/*.md")] ++ code,
          do: {file, File.read!(file)}

    for {file, text} <- pages,
        do: refute(text =~ ~r/(database_directory|tdlib_data_root):\s*"\/tmp/, file)

    # Whatever its form: the folder stands within the lines that follow.
    examples =
      for {file, text} <- pages, example <- tl(String.split(text, "default_config()")) do
        assert example |> String.split("\n") |> Enum.take(8) |> Enum.join() =~
                 "database_directory",
               file
      end

    assert length(examples) >= 6
  end

  test "the reference tells what raises" do
    :persistent_term.put({Sexy.Bot, :api_url}, "http://localhost:1")
    on_exit(fn -> :persistent_term.erase({Sexy.Bot, :api_url}) end)

    for {error, call} <- [
          {KeyError, fn -> Sexy.Bot.send(%{chat_id: 1, txt: "hi"}) end},
          {ArgumentError, fn -> Sexy.Bot.send(%{chat_id: 1}, silent: true) end},
          {ArgumentError, fn -> Sexy.Bot.answer_pre_checkout("q", error: "") end},
          {ArgumentError, fn -> Sexy.Bot.set_commands("start") end},
          {ArgumentError, fn -> Sexy.Bot.send(%{chat_id: 1, upload_type: :photo}) end},
          {ArgumentError, fn -> Sexy.Bot.send(%{chat_id: 1, upload_type: :voice, file: "x"}) end},
          {BadMapError, fn -> Sexy.Bot.notify(1, text: "hi") end},
          {FunctionClauseError, fn -> Sexy.Bot.request("sendMessage", chat_id: 1) end},
          {ArgumentError, fn -> Sexy.Bot.send(%{chat_id: 1, params: %{text: "hi"}}) end},
          {FunctionClauseError, fn -> Sexy.Bot.send_photo(nil) end},
          {FunctionClauseError, fn -> Sexy.Bot.send_photo(chat_id: 1, photo: "AgAC") end},
          {Jason.EncodeError, fn -> Sexy.Bot.send_message(1, <<0xD0>>) end},
          {Protocol.UndefinedError, fn -> Sexy.Bot.send_photo(%{chat_id: self()}) end}
        ],
        do: assert_raise(error, call)

    :persistent_term.erase({Sexy.Bot, :api_url})
    assert_raise ArgumentError, fn -> Sexy.Bot.get_me() end
    assert_raise ArgumentError, fn -> Sexy.Bot.delete_message(1, 2, after: 1) end

    for {error, opts} <- [
          {KeyError, [session: Sexy.Bot.Session]},
          {KeyError, [token: "x"]},
          {ArgumentError, [token: nil, session: Sexy.Bot.Session]},
          {ArgumentError, [token: "x", session: Sexy.Bot.NoSuchSession]},
          {ArgumentError, [token: "x", session: Sexy.Bot.Session, api_url: "localhost"]}
        ],
        do: assert_raise(error, fn -> Sexy.Bot.start_link(opts) end)
  end

  test "the bot of the quick start works as it is written" do
    bot = quick_start_bot()
    test = self()
    bypass = Bypass.open()

    Bypass.expect(bypass, fn conn ->
      {:ok, body, conn} = Plug.Conn.read_body(conn)
      send(test, {List.last(conn.path_info), Jason.decode!(body)})

      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(200, ~s({"ok":true,"result":{"message_id":501}}))
    end)

    :persistent_term.put({Sexy.Bot, :api_url}, "http://localhost:#{bypass.port}")
    :persistent_term.put({Sexy.Bot, :session}, bot)

    on_exit(fn ->
      for key <- [:api_url, :session], do: :persistent_term.erase({Sexy.Bot, key})
    end)

    start_supervised!(bot)

    bot.handle_command(%{message: %{chat: %{id: 7}, text: "/start"}})
    assert_received {"sendMessage", %{"chat_id" => 7, "text" => "<b>Welcome to MyBot!</b>" <> _}}
    refute_received {"deleteMessage", _}

    bot.handle_query(%{
      callback_query: %{id: "q1", message: %{chat: %{id: 7}}, data: "/about"}
    })

    assert_received {"sendMessage", %{"text" => "This bot was built with" <> _}}
    assert_received {"deleteMessage", %{"chat_id" => 7, "message_id" => 501}}
    assert_received {"answerCallbackQuery", %{"callback_query_id" => "q1"}}
  end

  test "the test of the quick start works as it is written" do
    start_supervised!(quick_start_bot())

    [setup, test] =
      Regex.run(
        ~r/```elixir\nsetup do\n(.*?)\nend\n\ntest "[^\n]*\n(.*?)\nend\n```/s,
        guide(),
        capture: :all_but_first
      )

    {context, _} = Code.eval_string(setup, [], __ENV__)
    Code.eval_string(test, [telegram: context.telegram], __ENV__)
  end

  test "the several bots of the guide work as they are written" do
    test = self()
    bypass = Bypass.open()

    Bypass.stub(bypass, :any, :any, fn conn ->
      ["bot" <> token, method] = conn.path_info
      {:ok, body, conn} = Plug.Conn.read_body(conn)
      if method == "sendMessage", do: send(test, {token, method, Jason.decode!(body)})
      answer(conn, token, method)
    end)

    [{store, _}] =
      Code.compile_string("""
      defmodule MyApp.Store do
        def shops, do: [shop(42), %{id: 7, token: "7:revoked"}]
        def shop(42), do: %{id: 42, token: "3:shop", title: "Tea", owner_chat_id: 1}
        def screen(key), do: send(:docs_test, {:screen, key}) && nil
        def save_screen(key, mid), do: send(:docs_test, {:saved, key, mid})
      end
      """)

    Process.register(self(), :docs_test)

    [children] =
      Regex.run(~r/# lib\/my_app\/application.ex\n(children = .*?)\n```/s, guide(),
        capture: :all_but_first
      )

    [shops, shop] =
      for file <- ["shops", "shop"] do
        [code] =
          Regex.run(~r/# lib\/my_app\/#{file}.ex\n(.*?)\n```/s, guide(), capture: :all_but_first)

        # The address of the stand-in, which an app takes from its configuration.
        code
        |> String.replace(
          "session: MyApp.Shop)",
          "session: MyApp.Shop, api_url: #{inspect(url(bypass))})"
        )
        |> Code.compile_string()
        |> then(fn [{module, _}] -> module end)
      end

    {children, _} =
      children
      |> String.replace("  MyApp.Repo,\n", "")
      |> String.replace(
        "session: MyApp.Admin}",
        "session: MyApp.Shop, api_url: #{inspect(url(bypass))}}"
      )
      |> String.replace(~s|System.fetch_env!("ADMIN_BOT_TOKEN")|, ~s("2:admin"))
      |> Code.eval_string()

    start_supervised!(%{
      id: :app,
      type: :supervisor,
      start: {Supervisor, :start_link, [children, [strategy: :one_for_one]]}
    })

    # Its Task has opened them.
    wait_until(fn -> Enum.sort(Sexy.Bot.list()) == [7, 42, :admin] end)

    [revoked] =
      Regex.run(~r/```elixir\n(for name <- Sexy.Bot.list\(\).*?)\n```/s, guide(),
        capture: :all_but_first
      )

    wait_until(fn -> Code.eval_string(revoked) == {[7], []} end)

    Sexy.Bot.with_bot(42, fn -> shop.handle_command(%{message: %{chat: %{id: 5}}}) end)
    assert_received {"3:shop", "sendMessage", %{"chat_id" => 5, "text" => "Welcome to Tea!"}}
    assert_received {"2:admin", "sendMessage", %{"chat_id" => 1, "text" => "Somebody has come"}}
    assert_received {:saved, {42, 5}, 1}

    for one <- store.shops(), do: assert(shops.close_bot(one) == :ok)
    assert shops.connect(store.shop(42)) == {:ok, "tea_bot"}
    assert shops.connect(%{id: 7, token: "7:revoked"}) == {:error, "Unauthorized"}
    assert Enum.sort(Sexy.Bot.list()) == [42, :admin]
  end

  # An agent looks a struct up with these commands, as they are written.
  test "the commands of the rules find the structs of TDLib" do
    [block] =
      Regex.run(~r/```sh\n(.*?)```/s, File.read!("usage-rules.md"), capture: :all_but_first)

    commands = for line <- String.split(block, "\n"), line =~ ~r/^ *\w/, do: line

    [pinning, send_message, contents, text] =
      for command <- commands do
        command = String.replace(command, "deps/sexy/", "")
        {output, 0} = System.cmd("sh", ["-c", command], stderr_to_stdout: true)
        output
      end

    assert pinning =~ "Sexy.TDL.Method.PinChatMessage\n"
    assert send_message =~ "Answer: `Sexy.TDL.Object.Message`\n"
    assert send_message =~ "| input_message_content | InputMessageContent |"
    assert send_message =~ ~r/defstruct "@type": "sendMessage".*input_message_content: nil/s
    assert contents =~ ~r/One of: `InputMessageText`, .*`InputMessagePhoto`/
    assert text =~ "| text | formattedText |"
  end

  test "the rules name what there is, and the number of the structs is right" do
    rules = File.read!("usage-rules.md")

    for [module, name] <-
          Regex.scan(~r/\b(Sexy[\w.]*)\.([a-z]\w*)/, rules, capture: :all_but_first),
        module = Module.concat([module]) do
      assert Code.ensure_loaded?(module), inspect(module)
      names = for {name, _arity} <- module.__info__(:functions), do: "#{name}"
      assert name in names, "#{inspect(module)}.#{name}"
    end

    {:ok, modules} = :application.get_key(:sexy, :modules)
    structs = Enum.count(modules, &(inspect(&1) =~ ~r/^Sexy\.TDL\.(Object|Method)\./))

    for page <- ["usage-rules.md", "README.md", "examples/telegram_client/README.md"],
        do: assert(File.read!(page) =~ "#{structs} structs", page)
  end

  # The commands run in an app, which has of Sexy what the package brings.
  test "what the pages name in deps/sexy is in the package" do
    packed = Enum.flat_map(Mix.Project.config()[:package][:files], &Path.wildcard/1)

    pages =
      Enum.flat_map(~w(README.md usage-rules.md guides/*.md examples/*/*.md), &Path.wildcard/1)

    named =
      for page <- pages,
          [path] <-
            Regex.scan(~r/deps\/sexy\/([\w\/.-]+\w)/, File.read!(page), capture: :all_but_first) do
        assert File.exists?(path), "#{page} names #{path}"
        # A file in a folder of the package, or a folder with files of it.
        assert Enum.any?(
                 packed,
                 &(String.starts_with?(path, &1) or String.starts_with?(&1, path))
               ),
               "#{page} names #{path}, and the package doesn't have it"

        path
      end

    assert "guides/tdl-quickstart.md" in named
  end

  # Sexy makes the program on the machine of the app, in the priv of each _build. With a priv in
  # the package Mix would link that one into all of them, and they would share one program.
  test "the package has the source of the program for TDLib, and no priv" do
    files = Mix.Project.config()[:package][:files]
    assert "c_src" in files
    assert for("priv" <> _ = path <- files, do: path) == []
  end

  # Context7 leaves these pages out by their names, and shows the rules next to every answer.
  test "the file for Context7 names what there is, and says what the rules say" do
    settings = "context7.json" |> File.read!() |> Jason.decode!()
    files = Path.wildcard("**/*.{md,txt}") |> Enum.map(&Path.basename/1)
    for file <- settings["excludeFiles"], do: assert(file in files, file)

    plain = fn text -> text |> String.replace("**", "") |> String.split() |> Enum.join(" ") end
    rules = plain.(File.read!("usage-rules.md"))
    for rule <- settings["rules"], do: assert(rules =~ plain.(rule), rule)
  end

  # Each example has one too, and the docs take the last of them for every such link.
  test "no page links to README.md by its file name" do
    for {page, _} <- Mix.Project.config()[:docs][:extras],
        do: refute(File.read!("#{page}") =~ ~r/\]\([^:)]*README\.md/, "#{page}")
  end

  test "the pages of the examples show the code of the examples" do
    for page <- Path.wildcard("examples/*/README.md") do
      blocks =
        Regex.scan(~r/```elixir\n# (\S+)\n(.*?)```/s, File.read!(page), capture: :all_but_first)

      assert blocks != [], page

      for [file, block] <- blocks do
        code = page |> Path.dirname() |> Path.join(file) |> File.read!()
        assert unindent(code) =~ unindent(block), "#{page}: #{file} has no\n#{block}"
      end
    end
  end

  defp unindent(code), do: String.replace(code, ~r/^ +/m, "")

  defp url(bypass), do: "http://localhost:#{bypass.port}"

  defp answer(conn, "7:revoked", _),
    do: Plug.Conn.resp(conn, 401, ~s({"ok":false,"error_code":401,"description":"Unauthorized"}))

  defp answer(conn, _, "getUpdates"), do: Plug.Conn.resp(conn, 200, ~s({"ok":true,"result":[]}))

  defp answer(conn, _, _),
    do: Plug.Conn.resp(conn, 200, ~s({"ok":true,"result":{"message_id":1,"username":"tea_bot"}}))

  defp wait_until(fun, tries \\ 100) do
    unless fun.() do
      if tries == 0, do: flunk("condition not met in time")
      Process.sleep(20)
      wait_until(fun, tries - 1)
    end
  end

  # The session, put together from its three blocks.
  defp quick_start_bot do
    code =
      for block <- [
            ~r/# lib\/my_bot\/session\.ex\n(.*?)\n```/s,
            ~r/```elixir\n(  # ── Dispatch ──.*?)\n```/s,
            ~r/```elixir\n(  # ── Screens ──.*?)\n```/s
          ],
          do: Regex.run(block, guide(), capture: :all_but_first)

    # Two tests compile it.
    :code.purge(MyBot.Session)
    :code.delete(MyBot.Session)
    [{bot, _}] = Code.compile_string(Enum.join(code))
    bot
  end

  defp guide, do: File.read!("guides/bot-quickstart.md")
end
