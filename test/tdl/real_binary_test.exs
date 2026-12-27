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

  test "TDLib starts at the log level Sexy asks for" do
    :ok = TDL.transmit("real", %Method.GetLogVerbosityLevel{})
    assert_receive {:recv, %Object.LogVerbosityLevel{verbosity_level: 2}}, 5_000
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

      # An answer torn in the middle by a log record can't be put back together,
      # but it leaves a warning.
      torn = length(String.split(log, "invalid JSON from backend")) - 1
      lost = MapSet.size(missing)
      count = unquote(count)
      IO.puts("#{unquote(name)} answers: #{lost} of #{count} lost, #{torn} torn with a warning")
      for [_, line] <- Regex.scan(~r/invalid JSON from backend: (.*)/, log), do: IO.puts("TORN #{byte_size(line)} B: " <> String.slice(line, 0, 260) <> " ... " <> String.slice(line, -160, 160))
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
