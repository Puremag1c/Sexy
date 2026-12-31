defmodule Sexy.Bot.SenderTest do
  use ExUnit.Case

  import Mox

  alias Sexy.Bot.Sender
  alias Sexy.Utils.Object

  setup :verify_on_exit!

  setup do
    bypass = Bypass.open()
    :persistent_term.put({Sexy.Bot, :api_url}, "http://localhost:#{bypass.port}")
    :persistent_term.put({Sexy.Bot, :session}, Sexy.Bot.SessionMock)

    on_exit(fn ->
      :persistent_term.erase({Sexy.Bot, :api_url})
      :persistent_term.erase({Sexy.Bot, :session})
    end)

    %{bypass: bypass}
  end

  defp ok_response(mid) do
    Jason.encode!(%{"ok" => true, "result" => %{"message_id" => mid}})
  end

  # ── Text message ────────────────────────────────────────────

  describe "deliver/2 text message" do
    test "sends sendMessage and updates screen", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/sendMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_response(100))
      end)

      # delete old message
      Bypass.expect(bypass, "POST", "/deleteMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => true}))
      end)

      Sexy.Bot.SessionMock
      |> expect(:get_message_id, fn 123 -> 50 end)
      |> expect(:on_message_sent, fn 123, 100, "txt", %{} -> :ok end)

      object = %Object{chat_id: 123, text: "Hello"}
      result = Sender.deliver(object)
      assert result.ok == true
    end
  end

  # ── Photo message ───────────────────────────────────────────

  describe "deliver/2 photo message" do
    test "sends via request/sendPhoto and updates screen", %{bypass: bypass} do
      Bypass.expect(bypass, "POST", "/sendPhoto", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_response(101))
      end)

      Bypass.expect(bypass, "POST", "/deleteMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => true}))
      end)

      Sexy.Bot.SessionMock
      |> expect(:get_message_id, fn 123 -> 49 end)
      |> expect(:on_message_sent, fn 123, 101, "media", %{} -> :ok end)

      object = %Object{chat_id: 123, text: "photo caption", media: "AgACPhotoId"}
      result = Sender.deliver(object)
      assert result.ok == true
    end
  end

  # ── Document upload ─────────────────────────────────────────

  describe "deliver/2 document upload" do
    test "sends multipart via sendDocument", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/sendDocument", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_response(102))
      end)

      Bypass.expect(bypass, "POST", "/deleteMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => true}))
      end)

      Sexy.Bot.SessionMock
      |> expect(:get_message_id, fn 123 -> 48 end)
      |> expect(:on_message_sent, fn 123, 102, "media", %{} -> :ok end)

      tmp = Path.join(System.tmp_dir!(), "sexy_sender_test.txt")
      File.write!(tmp, "test file")
      on_exit(fn -> File.rm(tmp) end)

      object = %Object{
        chat_id: 123,
        text: "doc caption",
        media: "file",
        file: {:path, tmp},
        filename: "report.pdf"
      }

      result = Sender.deliver(object)
      assert result.ok == true
    end
  end

  # ── Photo upload ────────────────────────────────────────────

  describe "deliver/2 photo upload" do
    test "sends multipart via sendPhoto", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/sendPhoto", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_response(120))
      end)

      Bypass.expect(bypass, "POST", "/deleteMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => true}))
      end)

      Sexy.Bot.SessionMock
      |> expect(:get_message_id, fn 123 -> 47 end)
      |> expect(:on_message_sent, fn 123, 120, "media", %{} -> :ok end)

      tmp = Path.join(System.tmp_dir!(), "sexy_sender_photo.jpg")
      File.write!(tmp, "fake-jpeg")
      on_exit(fn -> File.rm(tmp) end)

      object = %Object{
        chat_id: 123,
        text: "photo caption",
        upload_type: :photo,
        file: {:path, tmp},
        filename: "pic.jpg"
      }

      result = Sender.deliver(object)
      assert result.ok == true
    end
  end

  # ── Video upload ────────────────────────────────────────────

  describe "deliver/2 video upload" do
    test "sends multipart via sendVideo", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/sendVideo", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_response(121))
      end)

      Bypass.expect(bypass, "POST", "/deleteMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => true}))
      end)

      Sexy.Bot.SessionMock
      |> expect(:get_message_id, fn 123 -> 46 end)
      |> expect(:on_message_sent, fn 123, 121, "media", %{} -> :ok end)

      tmp = Path.join(System.tmp_dir!(), "sexy_sender_video.mp4")
      File.write!(tmp, "fake-mp4")
      on_exit(fn -> File.rm(tmp) end)

      object = %Object{
        chat_id: 123,
        text: "video caption",
        upload_type: :video,
        file: {:path, tmp},
        filename: "clip.mp4"
      }

      result = Sender.deliver(object)
      assert result.ok == true
    end
  end

  # ── Animation upload ────────────────────────────────────────

  describe "deliver/2 animation upload" do
    test "sends multipart via sendAnimation", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/sendAnimation", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_response(122))
      end)

      Bypass.expect(bypass, "POST", "/deleteMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => true}))
      end)

      Sexy.Bot.SessionMock
      |> expect(:get_message_id, fn 123 -> 45 end)
      |> expect(:on_message_sent, fn 123, 122, "media", %{} -> :ok end)

      tmp = Path.join(System.tmp_dir!(), "sexy_sender_anim.gif")
      File.write!(tmp, "fake-gif")
      on_exit(fn -> File.rm(tmp) end)

      object = %Object{
        chat_id: 123,
        text: "anim caption",
        upload_type: :animation,
        file: {:path, tmp},
        filename: "wave.gif"
      }

      result = Sender.deliver(object)
      assert result.ok == true
    end
  end

  # ── Document upload via upload_type ─────────────────────────

  describe "deliver/2 document upload via upload_type" do
    test "upload_type: :document routes to sendDocument", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/sendDocument", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_response(123))
      end)

      Bypass.expect(bypass, "POST", "/deleteMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(%{"ok" => true, "result" => true}))
      end)

      Sexy.Bot.SessionMock
      |> expect(:get_message_id, fn 123 -> 44 end)
      |> expect(:on_message_sent, fn 123, 123, "media", %{} -> :ok end)

      tmp = Path.join(System.tmp_dir!(), "sexy_sender_doc2.txt")
      File.write!(tmp, "test file")
      on_exit(fn -> File.rm(tmp) end)

      object = %Object{
        chat_id: 123,
        text: "doc caption",
        upload_type: :document,
        file: {:path, tmp},
        filename: "report.pdf"
      }

      result = Sender.deliver(object)
      assert result.ok == true
    end
  end

  # ── params passthrough ──────────────────────────────────────

  describe "deliver/2 params" do
    defp capture_body(bypass, path) do
      test_pid = self()

      Bypass.expect_once(bypass, "POST", path, fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        send(test_pid, {:body, body})

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_response(500))
      end)
    end

    test "sendMessage carries params, nil values are omitted", %{bypass: bypass} do
      capture_body(bypass, "/sendMessage")

      %Object{
        chat_id: 123,
        text: "https://example.com",
        params: %{:link_preview_options => %{is_disabled: true}, "protect_content" => nil}
      }
      |> Sender.deliver(update_mid: false)

      assert_received {:body, body}
      decoded = Jason.decode!(body)
      assert decoded["link_preview_options"] == %{"is_disabled" => true}
      refute Map.has_key?(decoded, "protect_content")
      assert decoded["text"] == "https://example.com"
    end

    test "without params the body has only Sexy's keys", %{bypass: bypass} do
      capture_body(bypass, "/sendMessage")

      Sender.deliver(%Object{chat_id: 123, text: "hi"}, update_mid: false)

      assert_received {:body, body}

      assert body |> Jason.decode!() |> Map.keys() |> Enum.sort() ==
               ~w(chat_id entities parse_mode reply_markup text)
    end

    test "photo by file_id carries params", %{bypass: bypass} do
      capture_body(bypass, "/sendPhoto")

      %Object{chat_id: 123, media: "AgACPhotoId", params: %{has_spoiler: true}}
      |> Sender.deliver(update_mid: false)

      assert_received {:body, body}
      assert %{"photo" => "AgACPhotoId", "has_spoiler" => true} = Jason.decode!(body)
    end

    for {media, method, field} <- [
          {{:voice, "AwACVoice"}, "/sendVoice", "voice"},
          {{:video_note, "DQACNote"}, "/sendVideoNote", "video_note"},
          {{:document, "https://example.com/a.pdf"}, "/sendDocument", "document"},
          {"BQACDocument", "/sendDocument", "document"},
          {"CAACSticker", "/sendSticker", "sticker"}
        ] do
      test "media #{inspect(media)} goes to #{method}", %{bypass: bypass} do
        capture_body(bypass, unquote(method))
        object = %Object{chat_id: 123, media: unquote(media)}
        assert %{ok: true} = Sender.deliver(object, update_mid: false)

        assert_received {:body, body}
        id = with {_, id} <- unquote(media), do: id
        assert %{unquote(field) => ^id} = Jason.decode!(body)
      end
    end

    test "a plain map is as good as an Object, alone and in a list", %{bypass: bypass} do
      Bypass.expect(bypass, "POST", "/sendMessage", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        Plug.Conn.resp(conn, 200, Jason.encode!(%{ok: true, result: Jason.decode!(body)}))
      end)

      screen = %{chat_id: 123, text: "hi"}
      sent = Sexy.Bot.send(Sexy.Bot.build(screen), update_mid: false)
      assert %{ok: true, result: %{text: "hi"}} = sent
      assert Sexy.Bot.send(screen, update_mid: false) == sent
      assert Sexy.Bot.send([screen, Sexy.Bot.build(screen)], update_mid: false) == [sent, sent]
      # A misspelled field is told as build/1 tells it.
      assert_raise KeyError, ~r/:txt/, fn -> Sexy.Bot.send(%{chat_id: 123, txt: "hi"}) end
    end

    # No request: Bypass fails the test on one it doesn't expect.
    test "media of an unknown kind is refused before the request" do
      object = %Object{chat_id: 123, text: "hi", media: "https://example.com/x.jpg"}
      assert %{ok: false, description: description} = Sender.deliver(object)
      assert description =~ "{:photo, "
      # It goes to the log, and a link may open something.
      refute description =~ "example.com"
    end

    test "text that Telegram would drop is refused before the request" do
      for type <- [:sticker, :video_note] do
        object = %Object{chat_id: 123, text: "hi", media: {type, "x"}}
        assert %{ok: false, description: description} = Sender.deliver(object)
        assert description =~ "no caption"
      end
    end

    test "an upload without a file says so" do
      object = %Object{chat_id: 123, upload_type: :photo, media: "AgACPhotoId"}
      assert_raise ArgumentError, ~r/file/, fn -> Sender.deliver(object) end
    end

    test "multipart upload carries params and entities", %{bypass: bypass} do
      capture_body(bypass, "/sendPhoto")

      %Object{
        chat_id: 123,
        text: "bold",
        entity: [%{type: "bold", offset: 0, length: 4}],
        upload_type: :photo,
        file: "fake-jpeg",
        filename: "p.jpg",
        params: %{has_spoiler: true, show_caption_above_media: false}
      }
      |> Sender.deliver(update_mid: false)

      assert_received {:body, body}
      assert form_field(body, "has_spoiler") == "true"
      assert form_field(body, "show_caption_above_media") == "false"
      assert form_field(body, "chat_id") == "123"

      assert Jason.decode!(form_field(body, "caption_entities")) == [
               %{"type" => "bold", "offset" => 0, "length" => 4}
             ]

      # entities given → no HTML parse mode (was hardcoded "HTML" before 0.12.0)
      assert form_field(body, "parse_mode") == ""
      assert body =~ ~s(name="photo"; filename="p.jpg"\r\n\r\nfake-jpeg)
    end

    test "{:path, p} uploads the file's content, not the path", %{bypass: bypass} do
      capture_body(bypass, "/sendDocument")

      tmp = Path.join(System.tmp_dir!(), "sexy_sender_path.txt")
      File.write!(tmp, "REAL FILE CONTENT")
      on_exit(fn -> File.rm(tmp) end)

      %Object{chat_id: 123, upload_type: :document, file: {:path, tmp}, filename: "r.txt"}
      |> Sender.deliver(update_mid: false)

      assert_received {:body, body}
      assert body =~ ~s(name="document"; filename="r.txt")
      assert body =~ "REAL FILE CONTENT"
      refute body =~ tmp
    end

    # no Bypass expectation: the check runs before any request is sent
    test "{:path, p} to a missing file fails loudly" do
      import ExUnit.CaptureLog

      object = %Object{
        chat_id: 123,
        upload_type: :document,
        file: {:path, "/nonexistent/sexy.pdf"},
        filename: "sexy.pdf"
      }

      log =
        capture_log(fn ->
          assert %{ok: false, description: description} =
                   Sender.deliver(object, update_mid: false)

          assert description =~ "/nonexistent/sexy.pdf"
          assert description =~ "enoent"
        end)

      assert log =~ "Failed to send message"
    end

    test "params can't override what Sexy sets" do
      for {object, key} <- [
            {%Object{chat_id: 1, params: %{text: "x"}}, "text"},
            {%Object{chat_id: 1, params: %{"reply_markup" => %{}}}, "reply_markup"},
            {%Object{chat_id: 1, media: "AgAC", params: %{photo: "other"}}, "photo"},
            {%Object{
               chat_id: 1,
               upload_type: :video,
               file: "x",
               filename: "v.mp4",
               params: %{video: "y"}
             }, "video"}
          ] do
        error = assert_raise ArgumentError, fn -> Sender.deliver(object) end
        assert error.message =~ inspect([key])
      end
    end

    test "atom and string spelling of one key raises" do
      object = %Object{
        chat_id: 1,
        params: %{:protect_content => true, "protect_content" => false}
      }

      assert_raise ArgumentError, ~r/given twice/, fn -> Sender.deliver(object) end
    end

    # Value of a plain (non-file) form field in a raw multipart body.
    defp form_field(body, name) do
      [_, value] = Regex.run(~r/name="#{name}"\r\n(?:[^\r\n]+\r\n)*\r\n(.*?)\r\n--/s, body)
      value
    end
  end

  # ── update_mid: false ───────────────────────────────────────

  describe "deliver/2 with update_mid: false" do
    test "sends but does not call session", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/sendMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_response(200))
      end)

      # No session mock expectations — should not be called

      object = %Object{chat_id: 123, text: "no update"}
      result = Sender.deliver(object, update_mid: false)
      assert result.ok == true
    end
  end

  # ── nil chat_id ─────────────────────────────────────────────

  describe "deliver/2 with nil chat_id" do
    # No Bypass expectation: nothing is requested.
    test "is an error like any other, not :ok" do
      import ExUnit.CaptureLog

      log =
        capture_log(fn ->
          orphan = %Object{chat_id: nil, text: "orphan"}
          assert %{ok: false, description: description} = Sender.deliver(orphan)
          assert description =~ "chat_id"
          assert [%{ok: false}] = Sender.deliver([orphan])
          assert %{ok: false} = Sexy.Bot.notify(nil, %{text: "orphan"})
        end)

      assert log =~ "chat_id is nil"
      assert log =~ "orphan"

      log =
        capture_log([level: :info], fn ->
          Sender.deliver(%Object{chat_id: nil, text: "orphan"})
        end)

      assert log =~ "chat_id is nil"
      refute log =~ "orphan"
    end
  end

  # ── List of objects ─────────────────────────────────────────

  describe "deliver/2 with list" do
    test "delivers each object", %{bypass: bypass} do
      Bypass.expect(bypass, "POST", "/sendMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_response(300))
      end)

      Sexy.Bot.SessionMock
      |> expect(:get_message_id, 2, fn _chat_id -> nil end)
      |> expect(:on_message_sent, 2, fn _cid, 300, "txt", %{} -> :ok end)

      objects = [
        %Object{chat_id: 1, text: "first"},
        %Object{chat_id: 2, text: "second"}
      ]

      # 0.10.0: list delivery returns per-item responses instead of :ok
      assert [%{ok: true}, %{ok: true}] = Sender.deliver(objects)
    end
  end

  # ── API error ───────────────────────────────────────────────

  describe "deliver/2 on API error" do
    test "logs error and does not update screen", %{bypass: bypass} do
      import ExUnit.CaptureLog

      Bypass.expect_once(bypass, "POST", "/sendMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(
          400,
          Jason.encode!(%{"ok" => false, "description" => "Bad Request: chat not found"})
        )
      end)

      log =
        capture_log(fn ->
          object = %Object{chat_id: 999, text: "fail"}
          result = Sender.deliver(object)
          assert result.ok == false
        end)

      assert log =~ "Failed to send message"
    end
  end

  # Names, free text, links that log somebody in or pay: not for the log of a server.
  describe "a message that could not be sent" do
    setup %{bypass: bypass} do
      Bypass.expect(bypass, "POST", "/sendPhoto", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(400, ~s({"ok":false,"description":"Bad Request: chat not found"}))
      end)

      object = %Object{
        chat_id: 999,
        media: {:photo, "AgACfile"},
        text: "Olena, your order",
        kb: %{inline_keyboard: [[%{text: "Pay", url: "https://example.org/pay?key=SECRET"}]]}
      }

      %{object: object}
    end

    test "is named by chat, type and reason, without its content", %{object: object} do
      log = ExUnit.CaptureLog.capture_log([level: :info], fn -> Sender.deliver(object) end)

      assert log =~ "chat 999"
      assert log =~ "photo"
      assert log =~ "Bad Request: chat not found"
      refute log =~ "Olena"
      refute log =~ "SECRET"
    end

    test "is there in full at the level debug", %{object: object} do
      log = ExUnit.CaptureLog.capture_log(fn -> Sender.deliver(object) end)

      assert log =~ "Olena, your order"
      assert log =~ "key=SECRET"
    end
  end

  # ── No old message to delete ────────────────────────────────

  describe "deliver/2 when no old message exists" do
    test "skips delete, still saves new mid", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/sendMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_response(400))
      end)

      Sexy.Bot.SessionMock
      |> expect(:get_message_id, fn 123 -> nil end)
      |> expect(:on_message_sent, fn 123, 400, "txt", %{} -> :ok end)

      object = %Object{chat_id: 123, text: "fresh"}
      result = Sender.deliver(object)
      assert result.ok == true
    end
  end

  # ── List delivery returns per-item results ──────────────────

  describe "deliver/2 with a list" do
    test "returns per-item responses, partial failures visible", %{bypass: bypass} do
      Bypass.expect(bypass, "POST", "/sendMessage", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)

        response =
          case Jason.decode!(body) do
            %{"chat_id" => 1} -> %{"ok" => true, "result" => %{"message_id" => 1}}
            %{"chat_id" => 2} -> %{"ok" => false, "error_code" => 403, "description" => "blocked"}
          end

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(response))
      end)

      objects = [%Object{chat_id: 1, text: "a"}, %Object{chat_id: 2, text: "b"}]
      assert [ok, error] = Sender.deliver(objects, update_mid: false)
      assert ok.ok == true
      assert error.ok == false
      assert error.description == "blocked"
    end

    # What was sent before it would have lost its answer.
    test "a mistake in one of them raises before the first is sent", %{bypass: bypass} do
      test = self()
      Bypass.stub(bypass, "POST", "/sendMessage", &Plug.Conn.resp(note(&1, test), 200, ok(1)))
      half_a_letter = %{inline_keyboard: [[%{text: <<208>>, callback_data: "/a"}]]}

      for wrong <- [
            %{upload_type: :photo},
            %{upload_type: "photo", file: "x"},
            %{params: %{text: "x"}},
            %{text: <<208>>},
            %{upload_type: :photo, file: "x", kb: half_a_letter}
          ] do
        list = [%{chat_id: 1, text: "a"}, Map.put(wrong, :chat_id, 2)]
        error = catch_error(Sender.deliver(list, update_mid: false))
        assert error.__struct__ in [ArgumentError, Jason.EncodeError]
        refute_received :sent
      end
    end

    defp note(conn, test), do: conn |> tap(fn _ -> send(test, :sent) end)
    defp ok(mid), do: ok_response(mid)
  end

  # ── A file without its type ─────────────────────────────────

  test "a file without upload_type: goes out as a document", %{bypass: bypass} do
    Bypass.expect_once(bypass, "POST", "/sendDocument", fn conn ->
      {:ok, body, conn} = Plug.Conn.read_body(conn)
      assert body =~ "a;b;c"
      assert body =~ ~s(filename="r.csv")
      assert body =~ "Your report"
      Plug.Conn.resp(conn, 200, ok_response(1))
    end)

    report = %{chat_id: 1, text: "Your report", file: "a;b;c", filename: "r.csv"}
    assert %{ok: true} = Sender.deliver(report, update_mid: false)
  end

  # ── Text from people ────────────────────────────────────────

  test "a < in the text: the log says what to do", %{bypass: bypass} do
    Bypass.expect(bypass, "POST", "/sendMessage", fn conn ->
      why = "Bad Request: can't parse entities: Unsupported start tag \"3\" at byte offset 2"
      answer = Jason.encode!(%{ok: false, error_code: 400, description: why})
      Plug.Conn.resp(conn, 400, answer)
    end)

    log =
      ExUnit.CaptureLog.capture_log(fn ->
        Sender.deliver(%{chat_id: 1, text: "I <3 you"}, update_mid: false)
      end)

    assert log =~ "Sexy.Utils.Bot.escape_html/1"
  end

  # ── Two at once ─────────────────────────────────────────────

  # A handler and a job, for example.
  test "messages sent to one chat at the same time leave one screen", %{bypass: bypass} do
    {:ok, chat} = Agent.start_link(fn -> %{next: 101, shown: [100], saved: 100} end)

    Bypass.expect(bypass, "POST", "/sendMessage", fn conn ->
      mid = Agent.get_and_update(chat, &{&1.next, %{&1 | next: &1.next + 1}})
      Agent.update(chat, &%{&1 | shown: [mid | &1.shown]})
      Plug.Conn.resp(conn, 200, ok_response(mid))
    end)

    Bypass.expect(bypass, "POST", "/deleteMessage", fn conn ->
      {:ok, body, conn} = Plug.Conn.read_body(conn)
      %{"message_id" => mid} = Jason.decode!(body)
      Agent.update(chat, &%{&1 | shown: List.delete(&1.shown, mid)})
      Plug.Conn.resp(conn, 200, ~s({"ok":true,"result":true}))
    end)

    Sexy.Bot.SessionMock
    |> stub(:get_message_id, fn 5 ->
      saved = Agent.get(chat, & &1.saved)
      Process.sleep(30)
      saved
    end)
    |> stub(:on_message_sent, fn 5, mid, _, _ -> Agent.update(chat, &%{&1 | saved: mid}) end)

    1..3
    |> Enum.map(fn _ -> Task.async(fn -> Sender.deliver(%{chat_id: 5, text: "hi"}) end) end)
    |> Task.await_many(10_000)

    assert %{shown: [mid], saved: mid} = Agent.get(chat, & &1)
  end

  # A process of the app that keeps a game, or a job that holds the person's row in the database.
  test "a callback may wait for somebody who sends to the same chat", %{bypass: bypass} do
    Bypass.expect(bypass, "POST", "/sendMessage", &Plug.Conn.resp(&1, 200, ok_response(8)))

    Sexy.Bot.SessionMock
    |> stub(:get_message_id, fn 5 -> nil end)
    |> stub(:on_message_sent, fn
      5, 8, "txt", %{from: :game} ->
        :ok

      5, 8, "txt", _ ->
        game = %{chat_id: 5, text: "your turn", update_data: %{from: :game}}
        assert %{ok: true} = Task.await(Task.async(fn -> Sender.deliver(game) end), 4_000)
    end)

    log =
      ExUnit.CaptureLog.capture_log(fn ->
        assert %{ok: true} = Sender.deliver(%{chat_id: 5, text: "menu"})
      end)

    assert log =~ "chat 5"
    assert log =~ "on_message_sent/4"
  end

  # ── The old screen ──────────────────────────────────────────

  test "an old screen that could not be deleted is in the log", %{bypass: bypass} do
    Bypass.expect_once(bypass, "POST", "/sendMessage", &Plug.Conn.resp(&1, 200, ok_response(8)))

    Bypass.expect_once(bypass, "POST", "/deleteMessage", fn conn ->
      error = %{ok: false, error_code: 400, description: "message can't be deleted"}
      Plug.Conn.resp(conn, 400, Jason.encode!(error))
    end)

    Sexy.Bot.SessionMock
    |> expect(:get_message_id, fn 123 -> 7 end)
    |> expect(:on_message_sent, fn 123, 8, "txt", %{} -> :ok end)

    log =
      ExUnit.CaptureLog.capture_log(fn ->
        assert %{ok: true} = Sender.deliver(%Object{chat_id: 123, text: "hi"})
      end)

    assert log =~ "message 7 "
    assert log =~ "message can't be deleted"
  end

  # ── 429 retry ───────────────────────────────────────────────

  describe "deliver/2 rate limiting" do
    test "retries once after retry_after on 429", %{bypass: bypass} do
      {:ok, counter} = Agent.start_link(fn -> 0 end)

      Bypass.expect(bypass, "POST", "/sendMessage", fn conn ->
        attempt = Agent.get_and_update(counter, fn n -> {n + 1, n + 1} end)

        response =
          if attempt == 1 do
            %{"ok" => false, "error_code" => 429, "parameters" => %{"retry_after" => 0}}
          else
            %{"ok" => true, "result" => %{"message_id" => 7}}
          end

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(response))
      end)

      result = Sender.deliver(%Object{chat_id: 9, text: "x"}, update_mid: false)
      assert result.ok == true
      assert Agent.get(counter, & &1) == 2
    end

    test "429 without parameters is returned as-is, no retry", %{bypass: bypass} do
      {:ok, counter} = Agent.start_link(fn -> 0 end)

      Bypass.expect(bypass, "POST", "/sendMessage", fn conn ->
        Agent.update(counter, &(&1 + 1))

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(
          429,
          Jason.encode!(%{"ok" => false, "error_code" => 429, "description" => "Too Many"})
        )
      end)

      result = Sender.deliver(%Object{chat_id: 9, text: "x"}, update_mid: false)
      assert result.ok == false
      assert Agent.get(counter, & &1) == 1
    end
  end
end
