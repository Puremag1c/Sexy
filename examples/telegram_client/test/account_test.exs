defmodule TelegramClient.AccountTest do
  use ExUnit.Case

  import ExUnit.CaptureIO

  @tag :tmp_dir
  test "asks until the login is right, then forwards what has one of the words", %{tmp_dir: dir} do
    asked = Path.join(dir, "asked")
    System.put_env("ASKED", asked)
    start_supervised!(Sexy.TDL)

    said =
      capture_io([input: "+4915112345678\n11111\n22222\n"], fn ->
        opts = [api_id: "1", api_hash: "x", words: ["Elixir"], folder: Path.join(dir, "account")]
        {:ok, _pid} = TelegramClient.Account.start_link(opts)
        assert forwarded(asked, 2) == [1, 3]
      end)

    assert said =~ "Phone number: "
    assert said =~ "Telegram says: PHONE_CODE_INVALID"
    assert said =~ "Logged in. Looking for: elixir"
  end

  # What TDLib was asked to forward, once there are as many as `count`.
  defp forwarded(asked, count, tries \\ 200) do
    requests =
      with {:ok, lines} <- File.read(asked),
           do: lines |> String.split("\n", trim: true) |> Enum.map(&Jason.decode!/1)

    ids =
      for %{"@type" => "forwardMessages", "chat_id" => 777, "message_ids" => [id]} <-
            List.wrap(requests),
          do: id

    if length(ids) >= count or tries == 0 do
      ids
    else
      Process.sleep(20)
      forwarded(asked, count, tries - 1)
    end
  end
end
