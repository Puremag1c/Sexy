defmodule Sexy.Bot.Config do
  @moduledoc false
  # Owns process-independent bot state: the persistent_term config entries and
  # the table of updates in work (Sexy.Bot.Updates). Being the supervisor's first
  # child guarantees the config exists before the Poller starts and is erased
  # when the bot stops — a stopped bot must not keep sending with a stale token.
  use GenServer

  @telegram "https://api.telegram.org"

  def start_link(opts), do: GenServer.start_link(__MODULE__, opts, name: __MODULE__)

  @impl true
  def init(opts) do
    Process.flag(:trap_exit, true)
    token = Keyword.fetch!(opts, :token)
    session = Keyword.fetch!(opts, :session)
    server = opts |> Keyword.get(:api_url, @telegram) |> String.trim_trailing("/")

    # Before the api_url: no Bot API call can run without its HTTP profile.
    :ok = Sexy.HTTP.start_profile()
    :persistent_term.put({Sexy.Bot, :api_url}, "#{server}/bot#{token}")
    :persistent_term.put({Sexy.Bot, :file_url}, "#{server}/file/bot#{token}")
    :persistent_term.put({Sexy.Bot, :session}, session)

    :ok = Sexy.Bot.Updates.init()

    {:ok, :ok}
  end

  @impl true
  def terminate(_reason, _state) do
    # Here and not in the Poller, which may have crashed: this is the last to stop.
    Sexy.Bot.Updates.rewind()
    :persistent_term.erase({Sexy.Bot, :api_url})
    :persistent_term.erase({Sexy.Bot, :file_url})
    :persistent_term.erase({Sexy.Bot, :session})
    # offset_ref stays: the offset must survive a bot restart in the same VM
  end
end
