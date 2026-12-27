defmodule Sexy.TDL.RealBinaryTest do
  # The pinned tdlib_json_cli itself, without an account or the network: TDLib
  # answers testCallString with the string it was given. Needs the binary, so it
  # is excluded by default; CI runs it after `mix sexy.tdl.install`:
  #
  #     mix test --only tdlib
  use ExUnit.Case, async: false

  import ExUnit.CaptureLog

  alias Sexy.TDL
  alias Sexy.TDL.{Method, Object}

  @moduletag :tdlib

  setup do
    level = Logger.level()
    # TDLib's log arrives as debug lines, tens of thousands of them here.
    Logger.configure(level: :warning)
    on_exit(fn -> Logger.configure(level: level) end)

    start_supervised!(TDL)
    {:ok, _pid} = TDL.open("real", %{}, app_pid: self())
    :ok
  end

  # Warnings have to stay on: the reason of a ban is one of them.
  test "TDLib runs at the log level Sexy asks for, from the start and for good" do
    :ok = TDL.transmit("real", "verbose 0")
    :ok = TDL.transmit("real", %Method.GetLogVerbosityLevel{})
    assert_receive {:recv, %Object.LogVerbosityLevel{verbosity_level: 2}}, 5_000
  end

  # A database that says "logged in" but has no key: TDLib ends such a session by
  # itself, in the words it has for one that Telegram ended. If an update of TDLib
  # changes them, a ban will look like an ordinary logout.
  @tag :tmp_dir
  test "the reason of a lost login arrives ahead of the logout", %{tmp_dir: dir} do
    # Key-value records of a TDLib database: BinlogEvent.h, BinlogKeyValue.h.
    records =
      for {id, data} <- [
            {1, <<4, "auth", 0, 0, 0, 2, "ok", 0>>},
            {2, <<5, "my_id", 0, 0, 1, "1", 0, 0>>}
          ] do
        event = <<44::little-32, id::little-64, 0x4327::little-32, 0::96, data::binary>>
        <<event::binary, :erlang.crc32(event)::little-32>>
      end

    File.write!(Path.join(dir, "td.binlog"), records)
    open_database(dir)

    assert [%Object.Error{code: 401, message: "Authorization check failed in DcAuthManager"} | _] =
             errors_before_logout()
  end

  # TDLib logs this error and answers with it.
  test "an error reaches the app as the answer only, not from the log" do
    open_database("/dev/null/x")
    assert_receive {:recv, %Object.Error{"@extra": "open", code: 400}}, 5_000
    refute_receive {:recv, %Object.Error{}}, 100
  end

  # Backend tells a log record from an answer by this.
  test "TDLib escapes control characters in its answers" do
    text =
      "\e[1;33m[ 2][t 4][1][AuthManager.cpp:1]\tLost authorization because of X\e[0m\nnext"

    :ok = TDL.transmit("real", %Method.TestCallString{x: text})
    assert_receive {:recv, %Object.TestString{value: ^text}}, 5_000
    refute_receive {:recv, %Object.Error{}}, 100
  end

  # One pipe carries TDLib's answers and its log, so answers land inside log
  # records. The shipped level is next to silent; level 3 logs every request.
  for {name, length, count} <- [{"short", 20, 5_000}, {"long", 10_000, 500}] do
    test "no #{name} answer vanishes silently in TDLib's log" do
      :ok = TDL.transmit("real", %Method.SetLogVerbosityLevel{new_verbosity_level: 3})
      padding = String.duplicate("x", unquote(length))
      texts = MapSet.new(1..unquote(count), &"#{padding}#{&1}")

      {missing, log} =
        with_log(fn ->
          for text <- texts, do: :ok = TDL.transmit("real", %Method.TestCallString{x: text})
          await(texts)
        end)

      # An answer torn by a log record can't be put back together, but it leaves
      # a warning.
      torn = length(String.split(log, "invalid JSON from backend")) - 1
      lost = MapSet.size(missing)
      count = unquote(count)
      IO.puts("#{unquote(name)} answers: #{lost} of #{count} lost, #{torn} torn with a warning")
      assert lost <= torn
    end
  end

  defp open_database(dir) do
    :ok = TDL.transmit("real", %Method.SetNetworkType{type: %Object.NetworkTypeNone{}})

    :ok =
      TDL.transmit("real", %Method.SetTdlibParameters{
        "@extra": "open",
        database_directory: dir,
        api_id: 1,
        api_hash: "x",
        system_language_code: "en",
        device_model: "x",
        application_version: "x"
      })
  end

  defp errors_before_logout do
    receive do
      {:recv,
       %Object.UpdateAuthorizationState{
         authorization_state: %Object.AuthorizationStateLoggingOut{}
       }} ->
        []

      {:recv, %Object.Error{} = error} ->
        [error | errors_before_logout()]

      _ ->
        errors_before_logout()
    after
      5_000 -> flunk("TDLib did not log out")
    end
  end

  defp await(texts) do
    if MapSet.size(texts) == 0 do
      texts
    else
      receive do
        {:recv, %Object.TestString{value: value}} -> await(MapSet.delete(texts, value))
        _ -> await(texts)
      after
        5_000 -> texts
      end
    end
  end
end
