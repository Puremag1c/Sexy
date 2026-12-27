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

  # Errors have to stay on: the reason of a ban is read from them.
  test "TDLib runs at the log level Sexy asks for, from the start and for good" do
    :ok = TDL.transmit("real", "verbose 0")
    :ok = TDL.transmit("real", %Method.GetLogVerbosityLevel{})
    assert_receive {:recv, %Object.LogVerbosityLevel{verbosity_level: 2}}, 5_000
  end

  # A database that can't be opened: TDLib logs the error and answers with it, so
  # what Backend reads from the log can be held against the answer.
  test "an error read from TDLib's log has the text of the answer" do
    :ok =
      TDL.transmit("real", %Method.SetTdlibParameters{
        "@extra": "1",
        database_directory: "/dev/null/x",
        api_id: 1,
        api_hash: "x",
        system_language_code: "en",
        device_model: "x",
        application_version: "x"
      })

    errors =
      for _ <- 1..2 do
        assert_receive {:recv, %Object.Error{} = error}, 5_000
        error
      end

    assert {[answer], [logged]} = Enum.split_with(errors, & &1."@extra")
    assert logged.code == answer.code
    # The text has an error of the system in brackets inside: the log's copy ends
    # where they close.
    assert [logged.message, ""] == String.split(answer.message, "]")
  end

  # Only Telegram can make TDLib print this one, so all there is to check is that
  # the words Backend looks for are still in the program.
  test "TDLib names the reason of a lost authorization in the words Sexy knows" do
    program = File.read!(Sexy.TDL.Binary.resolve!())
    assert :binary.match(program, "Lost authorization because of ") != :nomatch
  end

  # Backend tells a log record from an answer by this.
  test "TDLib escapes control characters in its answers" do
    text = "\e[1;31m[ 1][t 4][1][Td.cpp:1]\t[Error : 403 : USER_BANNED]\e[0m\nnext"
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
