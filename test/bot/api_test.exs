defmodule Sexy.Bot.ApiTest do
  use ExUnit.Case

  import ExUnit.CaptureLog

  alias Sexy.Bot.Api

  setup do
    bypass = Bypass.open()
    :persistent_term.put({Sexy.Bot, :api_url}, "http://localhost:#{bypass.port}")
    on_exit(fn -> :persistent_term.erase({Sexy.Bot, :api_url}) end)
    %{bypass: bypass}
  end

  # ── send_message/2 ──────────────────────────────────────────

  describe "send_message/2" do
    test "sends correct POST body and decodes response", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/sendMessage", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        decoded = Jason.decode!(body)
        assert decoded["chat_id"] == 123
        assert decoded["text"] == "Hello"
        assert decoded["parse_mode"] == "HTML"

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => %{"message_id" => 1}}))
      end)

      result = Api.send_message(123, "Hello")
      assert result.ok == true
      assert result.result.message_id == 1
    end
  end

  # ── send_message/1 ──────────────────────────────────────────

  describe "send_message/1" do
    test "sends pre-encoded body", %{bypass: bypass} do
      body = Jason.encode!(%{chat_id: 456, text: "Pre-encoded"})

      Bypass.expect_once(bypass, "POST", "/sendMessage", fn conn ->
        {:ok, raw, conn} = Plug.Conn.read_body(conn)
        decoded = Jason.decode!(raw)
        assert decoded["chat_id"] == 456
        assert decoded["text"] == "Pre-encoded"

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => %{"message_id" => 2}}))
      end)

      result = Api.send_message(body)
      assert result.ok == true
    end
  end

  # ── A map or its JSON ───────────────────────────────────────

  describe "the parameters of a method" do
    for {fun, method} <- [
          send_message: "sendMessage",
          send_photo: "sendPhoto",
          send_video: "sendVideo",
          send_animation: "sendAnimation",
          send_poll: "sendPoll",
          forward_message: "forwardMessage",
          edit_text: "editMessageText",
          edit_reply_markup: "editMessageReplyMarkup",
          edit_media: "editMessageMedia",
          answer_callback: "answerCallbackQuery"
        ] do
      test "#{fun}/1 takes a map, and the JSON of it as before", %{bypass: bypass} do
        echo(bypass, unquote(method))
        params = %{chat_id: 1, text: "Привет", reply_markup: %{inline_keyboard: []}, x: nil}

        sent = apply(Sexy.Bot, unquote(fun), [params])
        # As it is given: nothing added, nothing left out.
        assert Jason.decode!(sent.result) == params |> Jason.encode!() |> Jason.decode!()
        assert apply(Sexy.Bot, unquote(fun), [Jason.encode!(params)]) == sent
        assert apply(Sexy.Bot, unquote(fun), [Jason.encode_to_iodata!(params)]) == sent
      end
    end

    test "a chat may be the @name of a channel", %{bypass: bypass} do
      echo(bypass, "sendMessage")
      sent = Sexy.Bot.send_message("@news", "hi")
      assert %{"chat_id" => "@news", "parse_mode" => "HTML"} = Jason.decode!(sent.result)
    end

    test "request/2 takes a map on either side of the method, and JSON before it",
         %{bypass: bypass} do
      echo(bypass, "getChat")
      sent = Sexy.Bot.request("getChat", %{chat_id: 1})
      assert sent.result == ~s({"chat_id":1})
      assert Sexy.Bot.request(%{chat_id: 1}, "getChat") == sent
      assert Sexy.Bot.request(~s({"chat_id":1}), "getChat") == sent
    end

    test "request/2 takes the JSON in either order", %{bypass: bypass} do
      echo(bypass, "getChat")

      for args <- [["getChat", ~s({"chat_id":1})], [~s({"chat_id":1}), "getChat"]],
          do: assert(apply(Sexy.Bot, :request, args).result == ~s({"chat_id":1}))
    end

    # No request: Bypass fails the test on one it doesn't expect.
    test "request/2 without the name of a method says so, without the message" do
      for args <- [
            [~s({"text":"my passport"}), %{}],
            [~s({"text":"my passport"}), ~s({"chat_id":1})],
            ["{}", ""],
            ["{}", "getMe\n"]
          ] do
        assert %{ok: false, description: said} = apply(Sexy.Bot, :request, args)
        assert said =~ ~s|request("sendMessage", %{|
        refute said =~ "passport"
      end
    end

    for fun <- [:send_photo, :send_video, :send_animation, :send_document] do
      test "#{fun}/5 takes the keyboard as a map, and as JSON", %{bypass: bypass} do
        method = unquote(fun) |> to_string() |> Macro.camelize()
        echo(bypass, "s" <> String.trim_leading(method, "S"))

        for kb <- [%{inline_keyboard: []}, ~s({"inline_keyboard":[]})] do
          sent = apply(Sexy.Bot, unquote(fun), [1, "content", "a.bin", "text", kb])
          assert sent.result =~ ~s(name="reply_markup"\r\n\r\n{"inline_keyboard":[]}\r\n)
        end
      end
    end

    test "Sexy.Bot.request_multipart/3 uploads a file with any method", %{bypass: bypass} do
      echo(bypass, "sendVoice")
      sent = Sexy.Bot.request_multipart("sendVoice", {"voice", "opus", "a.ogg"}, %{chat_id: 7})
      assert sent.result =~ ~s(name="voice"; filename="a.ogg"\r\n\r\nopus\r\n)
      assert sent.result =~ ~s(name="chat_id"\r\n\r\n7\r\n)
    end
  end

  # ── answer_pre_checkout/2 ───────────────────────────────────

  describe "answer_pre_checkout/2" do
    test "approves, or refuses with the words for the buyer", %{bypass: bypass} do
      echo(bypass, "answerPreCheckoutQuery")

      assert Jason.decode!(Sexy.Bot.answer_pre_checkout("q1").result) ==
               %{"pre_checkout_query_id" => "q1", "ok" => true}

      assert Jason.decode!(Sexy.Bot.answer_pre_checkout("q1", error: "Sold out").result) ==
               %{"pre_checkout_query_id" => "q1", "ok" => false, "error_message" => "Sold out"}
    end

    # No request: Bypass fails the test on one it doesn't expect.
    test "never approves when there is an error without words" do
      for opts <- [[error: nil], [error: ""], [error: :sold_out], [eror: "Sold out"]] do
        assert_raise ArgumentError, fn -> Sexy.Bot.answer_pre_checkout("q1", opts) end
      end
    end
  end

  # ── get_user_photo/1, get_updates/1 ─────────────────────────

  describe "an answer that brings nothing" do
    test "no photo is nil, and so is a failure, but the log knows", %{bypass: bypass} do
      answer = fn status, body ->
        Bypass.expect(bypass, "POST", "/getUserProfilePhotos", &Plug.Conn.resp(&1, status, body))
      end

      answer.(200, ~s({"ok":true,"result":{"total_count":0,"photos":[]}}))
      assert capture_log(fn -> assert Sexy.Bot.get_user_photo(7) == nil end) == ""

      answer.(502, "<html>")
      log = capture_log(fn -> assert Sexy.Bot.get_user_photo(7) == nil end)
      assert log =~ "[warning]" and log =~ "photo of user 7" and log =~ "HTTP 502"
    end

    test "get_updates/1 has one kind of failure", %{bypass: bypass} do
      Bypass.expect(bypass, "POST", "/getUpdates", &Plug.Conn.resp(&1, 200, ~s({"ok":true})))
      assert Sexy.Bot.get_updates(0) == {:error, :unexpected_format}
    end
  end

  # ── download/2 ──────────────────────────────────────────────

  describe "download/2" do
    setup %{bypass: bypass} do
      base = "http://localhost:#{bypass.port}"
      :persistent_term.put({Sexy.Bot, :api_url}, base <> "/bot1:secret")
      :persistent_term.put({Sexy.Bot, :file_url}, base <> "/file/bot1:secret")
      on_exit(fn -> :persistent_term.erase({Sexy.Bot, :file_url}) end)
    end

    test "gives the content of the file", %{bypass: bypass} do
      content = :crypto.strong_rand_bytes(300_000)
      test = self()

      get_file(bypass, fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        send(test, {:asked, Jason.decode!(body)})
        {conn, %{file_path: "documents/отчёт 1%.pdf", file_size: byte_size(content)}}
      end)

      # The path comes as it is and has to be escaped for the address.
      Bypass.expect_once(bypass, "GET", "/file/bot1:secret/documents/:name", fn conn ->
        send(test, {:path, conn.request_path})
        Plug.Conn.resp(conn, 200, content)
      end)

      assert Sexy.Bot.download("AgAC") == {:ok, content}
      assert_received {:asked, %{"file_id" => "AgAC"}}
      assert_received {:path, path}
      assert URI.decode(path) == "/file/bot1:secret/documents/отчёт 1%.pdf"
    end

    test "a file over the limit isn't fetched", %{bypass: bypass} do
      get_file(bypass, &{&1, %{file_path: "a/b", file_size: 11}})
      # Bypass fails the test on a request it doesn't expect.
      assert Sexy.Bot.download("AgAC", max_bytes: 10) == {:error, :too_big}
    end

    test "a file of unknown size is measured once it is here", %{bypass: bypass} do
      get_file(bypass, &{&1, %{file_path: "a/b"}})
      Bypass.expect(bypass, "GET", "/file/bot1:secret/a/b", &Plug.Conn.resp(&1, 200, "12345"))
      assert Sexy.Bot.download("AgAC", max_bytes: 4) == {:error, :too_big}
      assert Sexy.Bot.download("AgAC", max_bytes: 5) == {:ok, "12345"}
    end

    test "Telegram's own limit is :too_big as well", %{bypass: bypass} do
      Bypass.expect(bypass, "POST", "/bot1:secret/getFile", fn conn ->
        answer = %{ok: false, error_code: 400, description: "Bad Request: file is too big"}
        Plug.Conn.resp(conn, 400, Jason.encode!(answer))
      end)

      assert Sexy.Bot.download("AgAC") == {:error, :too_big}
    end

    test "a refusal is Telegram's answer", %{bypass: bypass} do
      refusal = %{
        ok: false,
        error_code: 400,
        description: "Bad Request: wrong file_id"
      }

      get_file = "/bot1:secret/getFile"
      Bypass.expect(bypass, "POST", get_file, &Plug.Conn.resp(&1, 400, Jason.encode!(refusal)))
      assert Sexy.Bot.download("AgAC") == {:error, refusal}
    end

    test "no path, a lost file, a page instead of an answer", %{bypass: bypass} do
      get_file(bypass, &{&1, %{file_id: "AgAC"}})
      assert {:error, %{ok: false, description: "no path" <> _}} = Sexy.Bot.download("x")

      get_file(bypass, &{&1, %{file_path: "a/b", file_size: 5}})
      file = "/file/bot1:secret/a/b"
      gone = ~s({"ok":false,"error_code":404,"description":"Not Found"})
      Bypass.expect(bypass, "GET", file, &Plug.Conn.resp(&1, 404, gone))
      assert {:error, %{ok: false, error_code: 404}} = Sexy.Bot.download("x")

      Bypass.expect(bypass, "GET", file, &Plug.Conn.resp(&1, 502, "<html>"))
      assert {:error, %{ok: false, description: "HTTP 502" <> _}} = Sexy.Bot.download("x")
    end

    test "one deadline for both requests, and no token in the error", %{bypass: bypass} do
      get_file(bypass, fn conn ->
        Process.sleep(250)
        {conn, %{file_path: "a/b", file_size: 5}}
      end)

      Bypass.stub(bypass, "GET", "/file/bot1:secret/a/b", fn conn ->
        Process.sleep(250)
        Plug.Conn.resp(conn, 200, "12345")
      end)

      assert Sexy.Bot.download("x", timeout: 2_000) == {:ok, "12345"}
      # Enough for each request, not for both.
      late = Sexy.Bot.download("x", timeout: 400)
      assert {:error, %{ok: false, description: "HTTP error" <> _}} = late
      refute inspect(late) =~ "secret"
      # The client has hung up on the stand-in, which Bypass takes for a crash of it.
      Bypass.pass(bypass)
    end

    # Half a file must not pass for the whole. Bypass can't break off an answer.
    test "a file cut off on the way is an error" do
      {:ok, listen} = :gen_tcp.listen(0, [:binary, active: false, ip: {127, 0, 0, 1}])
      {:ok, port} = :inet.port(listen)
      file = ~s({"ok":true,"result":{"file_path":"a/b"}})

      server =
        Task.async(fn ->
          for {length, body} <- [{byte_size(file), file}, {1000, String.duplicate("x", 500)}] do
            {:ok, socket} = :gen_tcp.accept(listen, 5_000)
            {:ok, request} = :gen_tcp.recv(socket, 0, 5_000)
            head = "HTTP/1.1 200 OK\r\nconnection: close\r\ncontent-length: #{length}\r\n\r\n"
            :ok = :gen_tcp.send(socket, [head, body])
            :ok = :gen_tcp.shutdown(socket, :write)
            _ = :gen_tcp.recv(socket, 0, 1_000)
            :gen_tcp.close(socket)
            request |> String.split(" ") |> hd()
          end
        end)

      :persistent_term.put({Sexy.Bot, :api_url}, "http://127.0.0.1:#{port}/bot1:secret")
      :persistent_term.put({Sexy.Bot, :file_url}, "http://127.0.0.1:#{port}/file/bot1:secret")
      assert {:error, %{ok: false} = cut} = Sexy.Bot.download("x", timeout: 5_000)
      refute inspect(cut) =~ "secret"
      assert Task.await(server) == ["POST", "GET"]
    end

    test "nobody answers: no token in the error either", %{bypass: bypass} do
      Bypass.down(bypass)
      assert {:error, %{ok: false} = down} = Sexy.Bot.download("x")
      refute inspect(down) =~ "secret"
      Bypass.up(bypass)
    end

    test "a limit that is no number is a mistake, not \"no limit\"" do
      for opts <- [[max_bytes: nil], [timeout: nil], [max_byte: 5]] do
        error = Exception.normalize(:error, catch_error(Sexy.Bot.download("x", opts)))
        assert error.__struct__ in [ArgumentError, FunctionClauseError]
      end
    end

    # httpc takes a negative one for no limit at all.
    test "a time that isn't one raises, here and in the other calls that take it" do
      for wrong <- [0, -5, 1.5, nil, "5"], call <- calls(timeout: wrong) do
        error = assert_raise ArgumentError, call
        assert error.message =~ ":timeout"
      end
    end

    defp calls(opts) do
      file = {"voice", "x", "a.ogg"}

      [
        fn -> Sexy.Bot.download("x", opts) end,
        fn -> Sexy.Bot.request("getChat", %{chat_id: 1}, opts) end,
        fn -> Sexy.Bot.request_multipart("sendVoice", file, %{chat_id: 1}, opts) end
      ]
    end

    # A Bot API server of one's own with --local puts the file on its disk and gives the
    # path, the token in it. It doesn't serve files.
    @tag :tmp_dir
    test "a file on the disk of a local server is read there", %{bypass: bypass, tmp_dir: dir} do
      path = Path.join(dir, "1:secret-file_1.jpg")
      File.write!(path, "12345")
      get_file(bypass, &{&1, %{file_path: path}})

      assert Sexy.Bot.download("x") == {:ok, "12345"}
      assert Sexy.Bot.download("x", max_bytes: 4) == {:error, :too_big}

      File.rm!(path)
      assert {:error, %{ok: false, description: description}} = Sexy.Bot.download("x")
      assert description =~ "enoent"
      refute description =~ "secret"
    end

    defp get_file(bypass, fun) do
      Bypass.expect(bypass, "POST", "/bot1:secret/getFile", fn conn ->
        {conn, file} = fun.(conn)
        Plug.Conn.resp(conn, 200, Jason.encode!(%{ok: true, result: file}))
      end)
    end
  end

  # Answers with what it was sent.
  defp echo(bypass, method) do
    Bypass.expect(bypass, "POST", "/" <> method, fn conn ->
      {:ok, body, conn} = Plug.Conn.read_body(conn)
      Plug.Conn.resp(conn, 200, Jason.encode!(%{ok: true, result: body}))
    end)
  end

  # ── send_document/5 ─────────────────────────────────────────

  describe "send_document/5" do
    test "sends multipart upload", %{bypass: bypass} do
      tmp = Path.join(System.tmp_dir!(), "sexy_test_doc.txt")
      File.write!(tmp, "test file content")

      on_exit(fn -> File.rm(tmp) end)

      test_pid = self()

      Bypass.expect_once(bypass, "POST", "/sendDocument", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        send(test_pid, {:body, body})

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => %{"message_id" => 3}}))
      end)

      result =
        Api.send_document(123, {:path, tmp}, "test.pdf", "caption", ~s({"inline_keyboard":[]}))

      assert result.ok == true

      assert_received {:body, body}
      # the file's content goes out, not its path
      assert body =~ "test file content"
      refute body =~ tmp
      # positional helpers keep their contract: HTML caption, reply_markup as given
      assert body =~ ~s(name="parse_mode"\r\n\r\nHTML\r\n)
      assert body =~ ~s(name="reply_markup"\r\n\r\n{"inline_keyboard":[]}\r\n)
    end
  end

  # ── send_photo/5 ────────────────────────────────────────────

  describe "send_photo/5" do
    test "sends multipart upload to sendPhoto", %{bypass: bypass} do
      tmp = Path.join(System.tmp_dir!(), "sexy_test_photo.jpg")
      File.write!(tmp, "fake-jpeg-bytes")
      on_exit(fn -> File.rm(tmp) end)

      Bypass.expect_once(bypass, "POST", "/sendPhoto", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => %{"message_id" => 11}}))
      end)

      result = Api.send_photo(123, {:path, tmp}, "pic.jpg", "caption", "{}")
      assert result.ok == true
      assert result.result.message_id == 11
    end
  end

  # ── send_video/5 ────────────────────────────────────────────

  describe "send_video/5" do
    test "sends multipart upload to sendVideo", %{bypass: bypass} do
      tmp = Path.join(System.tmp_dir!(), "sexy_test_video.mp4")
      File.write!(tmp, "fake-mp4-bytes")
      on_exit(fn -> File.rm(tmp) end)

      Bypass.expect_once(bypass, "POST", "/sendVideo", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => %{"message_id" => 12}}))
      end)

      result = Api.send_video(123, {:path, tmp}, "clip.mp4", "caption", "{}")
      assert result.ok == true
      assert result.result.message_id == 12
    end
  end

  # ── send_animation/5 ────────────────────────────────────────

  describe "send_animation/5" do
    test "sends multipart upload to sendAnimation", %{bypass: bypass} do
      tmp = Path.join(System.tmp_dir!(), "sexy_test_anim.gif")
      File.write!(tmp, "fake-gif-bytes")
      on_exit(fn -> File.rm(tmp) end)

      Bypass.expect_once(bypass, "POST", "/sendAnimation", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => %{"message_id" => 13}}))
      end)

      result = Api.send_animation(123, {:path, tmp}, "wave.gif", "caption", "{}")
      assert result.ok == true
      assert result.result.message_id == 13
    end
  end

  # ── delete_message/2 ────────────────────────────────────────

  describe "delete_message/2" do
    test "sends correct delete request", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/deleteMessage", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        decoded = Jason.decode!(body)
        assert decoded["chat_id"] == 123
        assert decoded["message_id"] == 42

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => true}))
      end)

      result = Api.delete_message(123, 42)
      assert result.ok == true
    end
  end

  # ── get_updates/1 ───────────────────────────────────────────

  describe "get_updates/1" do
    test "returns {:ok, results} on success", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/getUpdates", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        decoded = Jason.decode!(body)
        assert decoded["offset"] == 100

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(
          200,
          Jason.encode!(%{"ok" => true, "result" => [%{"update_id" => 101}]})
        )
      end)

      assert {:ok, [%{update_id: 101}]} = Api.get_updates(100)
    end

    test "returns {:error, reason} on HTTP error", %{bypass: bypass} do
      Bypass.down(bypass)
      assert {:error, _reason} = Api.get_updates(0)
    end

    test "non-200 HTML body returns error instead of crashing", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/getUpdates", fn conn ->
        Plug.Conn.resp(conn, 502, "<html><body>Bad Gateway</body></html>")
      end)

      assert {:error, {:http_status, 502}} = Api.get_updates(0)
    end

    # Left out, Telegram goes on with what the last owner of the token has asked for,
    # which may be messages only: no buttons, no payments.
    test "asks for the usual kinds of updates every time", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/getUpdates", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        assert %{"allowed_updates" => []} = Jason.decode!(body)
        Plug.Conn.resp(conn, 200, ~s({"ok":true,"result":[]}))
      end)

      assert {:ok, []} = Api.get_updates(0)
    end

    test "Telegram's own words about a refusal reach the log", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/getUpdates", fn conn ->
        error = %{ok: false, error_code: 409, description: "Conflict: webhook is active"}
        Plug.Conn.resp(conn, 409, Jason.encode!(error))
      end)

      log = capture_log(fn -> assert {:error, {:http_status, 409}} = Api.get_updates(0) end)
      assert log =~ "Conflict: webhook is active"
    end
  end

  describe "an answer" do
    test "has atoms for keys at every depth, like an update", %{bypass: bypass} do
      chat = %{id: 5, photo: %{small_file_id: "a"}, active_usernames: ["b"]}
      kb = %{inline_keyboard: [[%{text: "OK", callback_data: "/a"}]]}
      sent = %{ok: true, result: %{message_id: 7, chat: chat, reply_markup: kb}}
      Bypass.expect(bypass, &Plug.Conn.resp(&1, 200, Jason.encode!(sent)))

      assert Sexy.Bot.send_message(5, "hi") == sent
      assert Sexy.Bot.send(%{chat_id: 5, text: "hi"}, update_mid: false) == sent
      assert Sexy.Bot.request("sendMessage", %{chat_id: 5, text: "hi"}) == sent
      assert Sexy.Bot.send_document(5, "content", "a.txt", "text", kb) == sent
      assert Sexy.Bot.get_me() == sent
    end

    # UPGRADING gives this to apps that can't change every reader at once.
    test "takes its old shape back by way of JSON", %{bypass: bypass} do
      sent = ~s({"ok":true,"result":{"message_id":7,"chat":{"id":5},"entities":[{"type":"b"}]}})
      Bypass.expect(bypass, &Plug.Conn.resp(&1, 200, sent))

      guide = File.read!("UPGRADING.md")
      [wrapper] = Regex.run(~r/^def deliver.*?with_strings\(answer\).*?$/ms, guide)
      {{:module, app, _, _}, _} = Code.eval_string("defmodule Sexy.OldShape do\n#{wrapper}\nend")

      assert app.deliver(%{chat_id: 5, text: "hi"}, update_mid: false) == Jason.decode!(sent)
    end

    # A proxy in between has JSON of its own. Its keys come from a stranger, and an atom
    # is never freed.
    test "is a refusal if it isn't Telegram's, and makes no atoms", %{bypass: bypass} do
      for foreign <- [
            ~s({"a_key_of_the_proxy":"down"}),
            ~s({"ok":false,"description":{"a_key_of_the_proxy":"down"}}),
            ~s({"ok":"yes"}),
            "[]",
            "null",
            "7"
          ] do
        Bypass.expect(bypass, "POST", "/sendMessage", &Plug.Conn.resp(&1, 502, foreign))

        assert Sexy.Bot.send_message(1, "hi") ==
                 %{
                   ok: false,
                   description: "HTTP 502: not an answer of Telegram",
                   executed: :unknown
                 }
      end

      assert_raise ArgumentError, fn -> String.to_existing_atom("a_key_" <> "of_the_proxy") end
    end
  end

  describe "JSON of a stranger" do
    # The poller asks again and again: whatever raises in it ends the bot.
    test "is an error for get_updates/1, which doesn't raise", %{bypass: bypass} do
      for {status, body} <- [
            {200, ~s({"result":{"error":"maintenance"}})},
            {200, ~s({"result":"denied"})},
            {200, ~s({"ok":true,"result":null})},
            {200, ~s({"ok":true,"result":[{"a":1}]})},
            {200, ~s({"ok":true,"result":[1]})},
            {200, ~s({"ok":true})},
            {503, ~s({"description":{"text":"down"}})}
          ] do
        Bypass.expect(bypass, "POST", "/getUpdates", &Plug.Conn.resp(&1, status, body))
        assert {:error, reason} = Api.get_updates(0)
        assert reason in [:unexpected_format, {:http_status, 503}], body
      end
    end

    test "is no file and no photo", %{bypass: bypass} do
      for path <- ["null", "5"] do
        file = ~s({"ok":true,"result":{"file_path":#{path}}})
        Bypass.expect(bypass, "POST", "/getFile", &Plug.Conn.resp(&1, 200, file))
        assert {:error, %{ok: false, description: "no path" <> _}} = Sexy.Bot.download("x")
      end

      odd = ~s({"ok":false,"description":{"a":1}})
      photos = "/getUserProfilePhotos"
      Bypass.expect(bypass, "POST", photos, &Plug.Conn.resp(&1, 403, odd))
      assert capture_log(fn -> assert Sexy.Bot.get_user_photo(1) == nil end) =~ "HTTP 403"
    end
  end

  describe "with_429_retry/1" do
    @limited %{ok: false, error_code: 429, parameters: %{retry_after: 900}}

    # Other chats wait behind the handler.
    test "a handler of an update doesn't sleep for minutes" do
      {:ok, dispatcher} = Sexy.Bot.Dispatcher.start_link([])
      me = self()
      handler = fn -> send(me, {:answer, Api.with_429_retry(fn -> @limited end)}) end
      start_supervised!({Sexy.Bot.Config, token: "x", session: nil})
      GenServer.cast(dispatcher, {:dispatch, 1, handler})
      assert_receive {:answer, @limited}, 1_000
    end

    test "a process of the app's own waits as long as Telegram asks" do
      task = Task.async(fn -> Api.with_429_retry(fn -> @limited end) end)
      assert Task.yield(task, 100) == nil
      Task.shutdown(task, :brutal_kill)
    end
  end

  describe "set_commands/1" do
    for {text, commands} <- [
          {"start - Launch bot, help - Show help",
           [{"start", "Launch bot"}, {"help", "Show help"}]},
          {"start-Launch,help-Help", [{"start", "Launch"}, {"help", "Help"}]},
          {"start - Buy e-book, now - or never - ok, my_id2 - Id\n",
           [{"start", "Buy e-book"}, {"now", "or never - ok"}, {"my_id2", "Id"}]},
          {"start - Меню, заказы и помощь,\n help - Помощь",
           [{"start", "Меню, заказы и помощь"}, {"help", "Помощь"}]}
        ] do
      test "#{inspect(text)}", %{bypass: bypass} do
        Bypass.expect_once(bypass, "POST", "/setMyCommands", fn conn ->
          {:ok, body, conn} = Plug.Conn.read_body(conn)
          sent = for c <- Jason.decode!(body)["commands"], do: {c["command"], c["description"]}
          assert sent == unquote(commands)
          Plug.Conn.resp(conn, 200, ~s({"ok":true,"result":true}))
        end)

        assert %{ok: true} = Api.set_commands(unquote(text))
      end
    end

    test "a list goes to Telegram as it is", %{bypass: bypass} do
      # A comma and a dash are no trouble here.
      commands = [
        %{command: "start", description: "Menu, help - and more"},
        %{command: "help", description: "Help"}
      ]

      Bypass.expect(bypass, "POST", "/setMyCommands", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        Plug.Conn.resp(conn, 200, ~s({"ok":true,"result":#{body}}))
      end)

      assert Sexy.Bot.set_commands(commands).result == %{commands: commands}
      assert Sexy.Bot.set_commands([]).result == %{commands: []}
    end

    test "a command without a description says so" do
      assert_raise ArgumentError, ~r/start/, fn -> Api.set_commands("start") end
    end
  end

  # ── get_me/0 ────────────────────────────────────────────────

  describe "get_me/0" do
    test "sends GET request", %{bypass: bypass} do
      Bypass.expect_once(bypass, "GET", "/getMe", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(
          200,
          Jason.encode!(%{"ok" => true, "result" => %{"id" => 12_345, "is_bot" => true}})
        )
      end)

      result = Api.get_me()
      assert result.ok == true
      assert result.result.id == 12_345
    end
  end

  # ── answer_callback/3 ──────────────────────────────────────

  describe "answer_callback/3" do
    test "sends correct body", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/answerCallbackQuery", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        decoded = Jason.decode!(body)
        assert decoded["callback_query_id"] == "abc123"
        assert decoded["text"] == "Done!"
        assert decoded["show_alert"] == true

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => true}))
      end)

      result = Api.answer_callback("abc123", "Done!", true)
      assert result.ok == true
    end
  end

  # ── answer_callback/1 (map) ────────────────────────────────

  describe "answer_callback/1" do
    test "encodes map and sends", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/answerCallbackQuery", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        decoded = Jason.decode!(body)
        assert decoded["callback_query_id"] == "xyz"

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => true}))
      end)

      result = Api.answer_callback(%{callback_query_id: "xyz"})
      assert result.ok == true
    end
  end

  # ── request/2 ───────────────────────────────────────────────

  describe "request/2" do
    test "sends arbitrary method", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/sendSticker", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => %{"message_id" => 99}}))
      end)

      body = Jason.encode!(%{chat_id: 1, sticker: "sticker_id"})
      result = Api.request(body, "sendSticker")
      assert result.ok == true
    end
  end

  # ── Error handling ──────────────────────────────────────────

  describe "error handling" do
    test "HTTP failure returns error map", %{bypass: bypass} do
      Bypass.down(bypass)
      result = Api.send_message(123, "fail")
      assert result.ok == false
      assert result.description =~ "HTTP error"
    end

    test "non-JSON 502 on the send path returns error map instead of raising", %{
      bypass: bypass
    } do
      Bypass.expect_once(bypass, "POST", "/sendMessage", fn conn ->
        Plug.Conn.resp(conn, 502, "<html><body>Bad Gateway</body></html>")
      end)

      result = Api.send_message(123, "hi")
      assert result.ok == false
      assert result.description =~ "HTTP 502"
    end

    test "Telegram API error is returned as-is", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/sendMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(
          400,
          Jason.encode!(%{"ok" => false, "description" => "Bad Request: chat not found"})
        )
      end)

      result = Api.send_message(123, "test")
      assert result.ok == false
      assert result.description =~ "chat not found"
    end
  end

  # ── Was it executed? ────────────────────────────────────────

  describe "a call that has failed" do
    test "says so if nobody knows whether Telegram has executed it", %{bypass: bypass} do
      Bypass.stub(bypass, "POST", "/sendMessage", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)

        case Jason.decode!(body)["text"] do
          "late" -> Process.sleep(600) && Plug.Conn.resp(conn, 200, ~s({"ok":true}))
          "proxy" -> Plug.Conn.resp(conn, 502, "<html>Bad Gateway</html>")
          "telegram" -> Plug.Conn.resp(conn, 500, ~s({"ok":false,"error_code":500}))
        end
      end)

      for text <- ["late", "proxy", "telegram"] do
        answer = Sexy.Bot.request("sendMessage", %{chat_id: 1, text: text}, timeout: 300)
        assert %{ok: false, executed: :unknown} = answer
      end

      # The client has hung up on the stand-in, which Bypass takes for a crash of it.
      Bypass.pass(bypass)
    end

    test "says nothing of the kind if it was refused or never went out", %{bypass: bypass} do
      Bypass.stub(bypass, "POST", "/sendMessage", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        status = Jason.decode!(body)["status"]
        page = "<html>Request Entity Too Large</html>"
        json = ~s({"ok":false,"error_code":403,"description":"Forbidden: bot was blocked"})
        Plug.Conn.resp(conn, status, if(status == 413, do: page, else: json))
      end)

      refused = for s <- [403, 413], do: Sexy.Bot.request("sendMessage", %{status: s})
      file = {"document", {:path, "/no/such/file"}, "a"}
      no_file = Sexy.Bot.request_multipart("sendDocument", file, %{chat_id: 1})
      Bypass.down(bypass)
      no_connection = Sexy.Bot.request("sendMessage", %{chat_id: 1, text: "hi"})
      Bypass.up(bypass)

      for answer <- [no_file, no_connection | refused] do
        assert %{ok: false} = answer
        refute Map.has_key?(answer, :executed)
      end
    end
  end

  # ── Transport (OTP :httpc) ──────────────────────────────────

  @inets_vsn :inets
             |> Application.spec(:vsn)
             |> to_string()
             |> String.split(".")
             |> Enum.map(&String.to_integer/1)

  describe "transport" do
    test "multipart: quoted name/filename, raw UTF-8, % \" \\ CR LF percent-encoded", %{
      bypass: bypass
    } do
      test_pid = self()

      Bypass.expect_once(bypass, "POST", "/sendDocument", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        send(test_pid, {:req, Plug.Conn.get_req_header(conn, "content-type"), body})
        Plug.Conn.resp(conn, 200, ~s({"ok":true}))
      end)

      filename = "отчёт \"Q1\" 100%\\a\r\n.pdf"
      fields = %{chat_id: 1}

      assert %{ok: true} =
               Api.request_multipart("sendDocument", {"document", "x", filename}, fields)

      assert_received {:req, ["multipart/form-data; boundary=" <> boundary], body}
      assert String.starts_with?(body, "--#{boundary}\r\n")

      assert body =~
               ~s(name="document"; filename="отчёт %22Q1%22 100%25%5Ca%0D%0A.pdf"\r\n\r\n) <>
                 "x\r\n--#{boundary}--\r\n"
    end

    test "multipart: field names can't break out of their header either", %{bypass: bypass} do
      test_pid = self()

      Bypass.expect_once(bypass, "POST", "/sendDocument", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        send(test_pid, {:body, body})
        Plug.Conn.resp(conn, 200, ~s({"ok":true}))
      end)

      name = "a\"\r\nx-injected: 1"
      Api.request_multipart("sendDocument", {name, "x", "f"}, %{name => "v"})

      assert_received {:body, body}
      refute body =~ "\r\nx-injected"
      assert length(String.split(body, ~s(name="a%22%0D%0Ax-injected: 1"))) == 3
    end

    # Piece-by-piece streaming is pinned in test/http_test.exs ("what reaches :httpc").
    test "{:path, p} sends the file with an exact Content-Length on its own connection", %{
      bypass: bypass
    } do
      # unique_integer alone repeats between test runs that share a machine.
      unique = "#{System.pid()}_#{System.unique_integer([:positive])}"
      tmp = Path.join(System.tmp_dir!(), "sexy_stream_#{unique}")
      content = :crypto.strong_rand_bytes(3 * 1024 * 1024 + 7)
      File.write!(tmp, content)
      on_exit(fn -> File.rm(tmp) end)
      test_pid = self()

      Bypass.expect_once(bypass, "POST", "/sendDocument", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn, length: 16_000_000)

        headers =
          for h <- ~w(content-length transfer-encoding connection),
              do: Plug.Conn.get_req_header(conn, h)

        send(test_pid, {:req, headers, body})
        Plug.Conn.resp(conn, 200, ~s({"ok":true}))
      end)

      upload = {"document", {:path, tmp}, "big.bin"}
      assert %{ok: true} = Api.request_multipart("sendDocument", upload, %{chat_id: 1})

      assert_received {:req, [[length], [], ["close"]], body}
      assert String.to_integer(length) == byte_size(body)
      [_head, file_and_tail] = :binary.split(body, ~s(filename="big.bin"\r\n\r\n))
      assert binary_part(file_and_tail, 0, byte_size(content)) == content
    end

    test "requests carry a User-Agent (httpc sends none by default)", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/sendMessage", fn conn ->
        assert ["sexy/" <> _version] = Plug.Conn.get_req_header(conn, "user-agent")
        Plug.Conn.resp(conn, 200, ~s({"ok":true}))
      end)

      assert %{ok: true} = Api.send_message(1, "hi")
    end

    test "a redirect is returned, not followed", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/sendMessage", fn conn ->
        conn |> Plug.Conn.put_resp_header("location", "/elsewhere") |> Plug.Conn.resp(302, "")
      end)

      assert %{ok: false, description: "HTTP 302: non-JSON response"} =
               Api.send_message(1, "hi")
    end

    # httpc < 9.6 (OTP < 28.4) re-sends a 503 carrying Retry-After by itself
    # and has no switch to turn that off: the caller gets a timeout there, and
    # Sexy.HTTPTest proves that Telegram still gets the message once.
    @tag skip: @inets_vsn < [9, 6] && "httpc < 9.6 cannot disable its 503 auto-retry"
    test "a 503 with Retry-After is returned, never re-sent by the client", %{bypass: bypass} do
      {:ok, counter} = Agent.start_link(fn -> 0 end)

      Bypass.expect(bypass, "POST", "/sendMessage", fn conn ->
        Agent.update(counter, &(&1 + 1))
        conn |> Plug.Conn.put_resp_header("retry-after", "0") |> Plug.Conn.resp(503, "busy")
      end)

      assert %{ok: false, description: "HTTP 503: non-JSON response"} =
               Api.send_message(1, "hi")

      assert Agent.get(counter, & &1) == 1
    end
  end
end
