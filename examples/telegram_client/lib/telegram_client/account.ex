defmodule TelegramClient.Account do
  @moduledoc """
  Reads along in the chats of an account, and forwards each message with one of your words to
  its Saved Messages. It writes to nobody else.
  """
  use GenServer

  alias Sexy.TDL
  alias Sexy.TDL.{Method, Object}

  @session "me"

  def start_link(opts), do: GenServer.start_link(__MODULE__, opts, name: __MODULE__)

  @impl true
  def init(opts) do
    folder = Path.expand(opts[:folder])

    config = %{
      TDL.default_config()
      | api_id: opts[:api_id],
        api_hash: opts[:api_hash],
        database_directory: Path.join(folder, "db"),
        files_directory: Path.join(folder, "files")
    }

    case TDL.open(@session, config, app_pid: self()) do
      {:ok, _pid} ->
        :ok

      # This process has crashed and is back, its session went on without it.
      {:error, {:already_started, _pid}} ->
        :ok = TDL.attach(@session)
        ask_for_state()
    end

    {:ok, %{words: Enum.map(opts[:words], &String.downcase/1), saved_messages: nil}}
  end

  # Everything that TDLib says comes as a message. First what the login needs.
  @impl true
  def handle_info({:recv, %Object.UpdateAuthorizationState{authorization_state: auth}}, state) do
    log_in(auth)
    {:noreply, state}
  end

  # An answer has the "@extra" of its request: this is the one to ask_for_state/0.
  def handle_info({:recv, %{"@extra": "state"} = auth}, state) do
    log_in(auth)
    {:noreply, state}
  end

  # A wrong number, code or password. TDLib still waits, so ask once more.
  def handle_info({:recv, %Object.Error{"@extra": "login", message: why}}, state) do
    IO.puts("Telegram says: #{why}")
    ask_for_state()
    {:noreply, state}
  end

  # Saved Messages is the chat of the account with itself.
  def handle_info({:recv, %Object.User{"@extra": "me", id: id}}, state) do
    TDL.transmit(@session, %Method.CreatePrivateChat{"@extra": "saved", user_id: id})
    {:noreply, state}
  end

  def handle_info({:recv, %Object.Chat{"@extra": "saved", id: id}}, state) do
    IO.puts("Logged in. Looking for: #{Enum.join(state.words, ", ")}")
    {:noreply, %{state | saved_messages: id}}
  end

  def handle_info(
        {:recv, %Object.UpdateNewMessage{message: %{is_outgoing: false} = message}},
        %{saved_messages: saved_messages} = state
      )
      when is_integer(saved_messages) do
    text = message.content |> text() |> String.downcase()

    if String.contains?(text, state.words) do
      TDL.transmit(@session, %Method.ForwardMessages{
        chat_id: saved_messages,
        from_chat_id: message.chat_id,
        message_ids: [message.id]
      })
    end

    {:noreply, state}
  end

  # Refusals must not vanish, for example of a chat that allows no forwards.
  def handle_info({:recv, %Object.Error{message: why}}, state) do
    IO.puts("TDLib refused: #{why}")
    {:noreply, state}
  end

  # TDLib says a lot more, and new versions say new things.
  def handle_info({:recv, _other}, state), do: {:noreply, state}

  # The program of TDLib has died, or runs again. Sexy sees to that.
  def handle_info({:system_event, type, details}, state) do
    IO.puts("TDLib: #{type} #{inspect(details)}")
    {:noreply, state}
  end

  def handle_info({:proxy_event, _text}, state), do: {:noreply, state}

  defp log_in(%Object.AuthorizationStateWaitPhoneNumber{}) do
    ask("Phone number: ", &%Method.SetAuthenticationPhoneNumber{phone_number: &1})
  end

  defp log_in(%Object.AuthorizationStateWaitCode{}) do
    ask("Code from Telegram: ", &%Method.CheckAuthenticationCode{code: &1})
  end

  defp log_in(%Object.AuthorizationStateWaitPassword{}) do
    ask("Password: ", &%Method.CheckAuthenticationPassword{password: &1})
  end

  defp log_in(%Object.AuthorizationStateReady{}) do
    TDL.transmit(@session, %Method.GetMe{"@extra": "me"})
  end

  # Another step, which a newer TDLib may have brought.
  defp log_in(other), do: IO.puts("TDLib: #{inspect(other)}")

  # Whoever sits at the terminal takes a while, so another process waits for the line.
  defp ask(question, request) do
    Task.start(fn ->
      case IO.gets(question) do
        line when is_binary(line) ->
          TDL.transmit(@session, %{request.(String.trim(line)) | "@extra": "login"})

        _no_terminal ->
          IO.puts("Log in from a terminal once, then this runs without one.")
      end
    end)
  end

  defp ask_for_state do
    TDL.transmit(@session, %Method.GetAuthorizationState{"@extra": "state"})
  end

  defp text(%Object.MessageText{text: %{text: text}}), do: text
  defp text(%{caption: %{text: text}}), do: text
  defp text(_content), do: ""
end
