defmodule Sexy.Bot.NotificationTest do
  use ExUnit.Case

  import Mox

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

  defp ok_msg(mid) do
    Jason.encode!(%{"ok" => true, "result" => %{"message_id" => mid}})
  end

  defp ok_true do
    Jason.encode!(%{"ok" => true, "result" => true})
  end

  # ── Overlay mode (default) ──────────────────────────────────

  describe "notify/3 overlay mode" do
    test "sends message + adds dismiss button", %{bypass: bypass} do
      # Sender.deliver calls sendMessage (update_mid: false for overlay)
      Bypass.expect(bypass, "POST", "/sendMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_msg(500))
      end)

      # edit_reply_markup to add dismiss button
      Bypass.expect(bypass, "POST", "/editMessageReplyMarkup", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        decoded = Jason.decode!(body)
        assert decoded["chat_id"] == 123
        assert decoded["message_id"] == 500

        kb = decoded["reply_markup"]["inline_keyboard"]
        # Should have dismiss row with "OK" button
        assert kb != []

        dismiss_row = List.last(kb)
        [dismiss_btn] = dismiss_row
        assert dismiss_btn["text"] == "OK"
        assert dismiss_btn["callback_data"] =~ "/_delete mid=500"

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_true())
      end)

      # overlay mode does NOT call session (update_mid: false)

      result = Sexy.Bot.Notification.notify(123, %{text: "Notification!"})
      assert result.ok == true
    end
  end

  # ── Replace mode ────────────────────────────────────────────

  describe "notify/3 replace mode" do
    test "sends with update_mid and no dismiss button", %{bypass: bypass} do
      # Sender.deliver with update_mid: true → needs session
      Bypass.expect(bypass, "POST", "/sendMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_msg(501))
      end)

      Sexy.Bot.SessionMock
      |> expect(:get_message_id, fn 123 -> nil end)
      |> expect(:on_message_sent, fn 123, 501, "txt", %{} -> :ok end)

      # No editReplyMarkup expected (no buttons in replace mode without navigate)

      result = Sexy.Bot.Notification.notify(123, %{text: "Replaced!"}, replace: true)
      assert result.ok == true
    end
  end

  # ── Navigate option ─────────────────────────────────────────

  describe "notify/3 with navigate" do
    test "adds transit button + dismiss button", %{bypass: bypass} do
      Bypass.expect(bypass, "POST", "/sendMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_msg(502))
      end)

      Bypass.expect(bypass, "POST", "/editMessageReplyMarkup", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        decoded = Jason.decode!(body)
        kb = decoded["reply_markup"]["inline_keyboard"]

        # First row: navigate button
        [[nav_btn] | _rest] = kb
        assert nav_btn["text"] == "View Order"
        assert nav_btn["callback_data"] =~ "/_transit"
        assert nav_btn["callback_data"] =~ "cmd=order"
        assert nav_btn["callback_data"] =~ "mid=502"

        # Last row: dismiss
        dismiss_row = List.last(kb)
        [dismiss_btn] = dismiss_row
        assert dismiss_btn["text"] == "OK"

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_true())
      end)

      result =
        Sexy.Bot.Notification.notify(123, %{text: "New order"},
          navigate: {"View Order", "/order id=42"}
        )

      assert result.ok == true
    end
  end

  # ── Navigate with function ──────────────────────────────────

  describe "notify/3 with navigate function" do
    test "calls function with mid for custom callback_data", %{bypass: bypass} do
      Bypass.expect(bypass, "POST", "/sendMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_msg(503))
      end)

      Bypass.expect(bypass, "POST", "/editMessageReplyMarkup", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        decoded = Jason.decode!(body)
        kb = decoded["reply_markup"]["inline_keyboard"]
        [[nav_btn] | _] = kb
        assert nav_btn["text"] == "Details"
        assert nav_btn["callback_data"] == "/show mid=503"

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_true())
      end)

      result =
        Sexy.Bot.Notification.notify(123, %{text: "Alert"},
          navigate: {"Details", fn mid -> "/show mid=#{mid}" end}
        )

      assert result.ok == true
    end
  end

  # ── Extra buttons ───────────────────────────────────────────

  describe "notify/3 with extra_buttons" do
    test "extra buttons are appended after dismiss", %{bypass: bypass} do
      Bypass.expect(bypass, "POST", "/sendMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_msg(504))
      end)

      Bypass.expect(bypass, "POST", "/editMessageReplyMarkup", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        decoded = Jason.decode!(body)
        kb = decoded["reply_markup"]["inline_keyboard"]

        # dismiss row + extra row
        assert length(kb) == 2
        # First row: dismiss (since no navigate)
        # Second row: extra button
        extra_row = List.last(kb)
        [extra_btn] = extra_row
        assert extra_btn["text"] == "More"

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_true())
      end)

      result =
        Sexy.Bot.Notification.notify(123, %{text: "Info"},
          extra_buttons: [[%{text: "More", callback_data: "/more"}]]
        )

      assert result.ok == true
    end
  end

  # ── Custom dismiss_text ─────────────────────────────────────

  describe "notify/3 with custom dismiss_text" do
    test "uses custom text for dismiss button", %{bypass: bypass} do
      Bypass.expect(bypass, "POST", "/sendMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_msg(505))
      end)

      Bypass.expect(bypass, "POST", "/editMessageReplyMarkup", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        decoded = Jason.decode!(body)
        kb = decoded["reply_markup"]["inline_keyboard"]
        dismiss_row = List.last(kb)
        [dismiss_btn] = dismiss_row
        assert dismiss_btn["text"] == "Got it"

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_true())
      end)

      result =
        Sexy.Bot.Notification.notify(123, %{text: "Done!"}, dismiss_text: "Got it")

      assert result.ok == true
    end
  end

  # ── The buttons of the message ──────────────────────────────

  describe "notify/3 with buttons in the message" do
    setup %{bypass: bypass} do
      test = self()
      Bypass.stub(bypass, "POST", "/sendMessage", &Plug.Conn.resp(&1, 200, ok_msg(506)))

      Bypass.stub(bypass, "POST", "/editMessageReplyMarkup", fn conn ->
        {:ok, body, conn} = Plug.Conn.read_body(conn)
        rows = Jason.decode!(body)["reply_markup"]["inline_keyboard"]
        send(test, {:rows, for(row <- rows, do: Enum.map(row, & &1["text"]))})
        Plug.Conn.resp(conn, 200, ok_true())
      end)

      :ok
    end

    @site %{text: "Site", url: "https://example.org"}

    test "they stay, and those of the notification stand below" do
      for kb <- [%{inline_keyboard: [[@site]]}, %{"inline_keyboard" => [[@site]]}] do
        opts = [navigate: {"View", "/order id=1"}, extra_buttons: [[%{text: "More", url: "x"}]]]
        assert %{ok: true} = Sexy.Bot.notify(1, %{text: "Hi", kb: kb}, opts)
        assert_received {:rows, [["Site"], ["View"], ["OK"], ["More"]]}
      end
    end

    # Telegram refuses an edit that changes nothing.
    test "with nothing to add they are sent and not edited" do
      Mox.stub(Sexy.Bot.SessionMock, :get_message_id, fn 1 -> nil end)
      Mox.stub(Sexy.Bot.SessionMock, :on_message_sent, fn 1, 506, "txt", %{} -> :ok end)
      message = %{text: "Hi", kb: %{inline_keyboard: [[@site]]}}
      assert %{ok: true} = Sexy.Bot.notify(1, message, replace: true)
      refute_received {:rows, _}
    end
  end

  # ── Partial failure: buttons could not be attached ──────────

  test "a path that is too long for a button: the log says by how much", %{bypass: bypass} do
    Bypass.stub(bypass, "POST", "/sendMessage", &Plug.Conn.resp(&1, 200, ok_msg(123_456)))

    Bypass.stub(bypass, "POST", "/editMessageReplyMarkup", fn conn ->
      why = %{ok: false, error_code: 400, description: "Bad Request: BUTTON_DATA_INVALID"}
      Plug.Conn.resp(conn, 400, Jason.encode!(why))
    end)

    path = "/order id=550e8400-e29b-41d4-a716-446655440000"

    log =
      ExUnit.CaptureLog.capture_log(fn ->
        assert %{ok: false} = Sexy.Bot.notify(1, %{text: "Hi"}, navigate: {"View", path})
      end)

    assert log =~ "The callback_data has 70 bytes, Telegram takes 64"
  end

  describe "notify/3 when edit_reply_markup fails" do
    test "returns ok=false while keeping the sent message's result", %{bypass: bypass} do
      Bypass.expect(bypass, "POST", "/sendMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_msg(500))
      end)

      Bypass.expect(bypass, "POST", "/editMessageReplyMarkup", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(
          400,
          Jason.encode!(%{"ok" => false, "description" => "BUTTON_DATA_INVALID"})
        )
      end)

      result = Sexy.Bot.Notification.notify(123, %{text: "oops"})

      assert result.ok == false
      assert result.description == "BUTTON_DATA_INVALID"
      # mid of the actually-sent message stays available
      assert result.result.message_id == 500
    end

    test "429 on button attach is retried once, then buttons stick", %{bypass: bypass} do
      Bypass.expect(bypass, "POST", "/sendMessage", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, ok_msg(500))
      end)

      {:ok, counter} = Agent.start_link(fn -> 0 end)

      Bypass.expect(bypass, "POST", "/editMessageReplyMarkup", fn conn ->
        attempt = Agent.get_and_update(counter, fn n -> {n + 1, n + 1} end)

        body =
          if attempt == 1 do
            %{"ok" => false, "error_code" => 429, "parameters" => %{"retry_after" => 0}}
          else
            %{"ok" => true, "result" => %{"message_id" => 500}}
          end

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(body))
      end)

      result = Sexy.Bot.Notification.notify(123, %{text: "hi"})

      assert result.ok == true
      assert Agent.get(counter, & &1) == 2
    end
  end
end
