defmodule Sexy.Bot.Webhook.Keeper do
  @moduledoc false
  # Stands in the place of the Poller if the bot has a webhook: tells Telegram the address,
  # looks after it, and at the stop waits for the handlers.
  #
  # Longer than what a stop takes: see terminate/2.
  use GenServer, shutdown: 40_000

  alias Sexy.Bot.{Api, Config, Poller, Updates}

  require Logger

  # Twice in the minute after which the guide's health check takes the bot for deaf.
  @check_every 30_000
  @backoff 5_000
  @finish_within 20_000
  # Telegram comes back a second after it was put off.
  @told_within 3_000

  # Telegram repeats at once what it has no answer to.
  @remember 3_600_000

  def start_link(opts) do
    bot = opts[:bot]
    GenServer.start_link(__MODULE__, bot, name: Config.process(bot, __MODULE__))
  end

  @impl true
  def init(bot) do
    Config.work_for(bot)
    Process.flag(:trap_exit, true)
    Updates.reopen()
    Config.answer_to_secret()
    send(self(), :register)
    # seen: up to when Telegram's errors are known. Those from before the start are old.
    # broken: since when the address is known not to work.
    seen = System.system_time(:second)
    {:ok, %{seen: seen, broken: nil, timer: nil, finish_within: @finish_within}}
  end

  # At every start, whatever Telegram has: it doesn't show the secret, and a new token has
  # another. It takes the same address and secret for no change.
  @impl true
  def handle_info(:register, state), do: {:noreply, register(state)}

  def handle_info(:check, state) do
    Updates.forget_finished(@remember)
    {url, _secret} = Config.get(:webhook)

    case Api.request("getWebhookInfo", %{}) do
      %{ok: true, result: %{url: ^url} = info} ->
        {:noreply, state |> report(info) |> next(:check, @check_every)}

      %{ok: true, result: info} ->
        other = if info[:url] in [nil, ""], do: "none", else: info.url
        failed("Telegram has another webhook for this bot: #{other}. Setting #{url} again")
        {:noreply, register(state)}

      %{description: description} ->
        failed(description)
        {:noreply, next(state, :check, @check_every)}
    end
  end

  def handle_info(msg, state) do
    Logger.debug("Sexy.Bot.Webhook ignored message: #{inspect(msg)}")
    {:noreply, state}
  end

  defp register(state) do
    {url, secret} = Config.get(:webhook)

    # []: the same kinds of updates as with polling, see Api.get_updates/1.
    case Api.request("setWebhook", %{url: url, secret_token: secret, allowed_updates: []}) do
      %{ok: true} ->
        Logger.info("#{Config.tag("Sexy.Bot.Webhook")} | Telegram sends the updates to #{url}")
        Updates.answered()
        next(state, :check, @check_every)

      %{description: description} ->
        failed(description)
        next(state, :register, @backoff)
    end
  end

  # A 425 is the webhook's own "not now".
  defp report(state, %{last_error_date: at, last_error_message: message}) when at > state.seen do
    if message =~ "webhook: 425" do
      well(%{state | seen: at})
    else
      failed(message)
      %{state | seen: at, broken: DateTime.utc_now()}
    end
  end

  # Telegram tries an address that doesn't work ever more seldom, so that there is no new
  # error doesn't mean that it works.
  defp report(state, info) do
    if state.broken && Map.get(info, :pending_update_count, 0) > 0 &&
         not came_since?(state.broken),
       do: state,
       else: well(state)
  end

  defp came_since?(time) do
    %{last_ok_at: at} = Updates.health()
    at != nil and DateTime.after?(at, time)
  end

  defp well(state) do
    Updates.answered()
    %{state | broken: nil}
  end

  defp failed(reason) do
    Updates.failed(reason)
    Logger.error("#{Config.tag("Sexy.Bot.Webhook")} | #{reason}")
  end

  defp next(state, what, delay) do
    if state.timer, do: Process.cancel_timer(state.timer)
    %{state | timer: Process.send_after(self(), what, delay)}
  end

  # The Dispatchers are stopped after this process. What comes in now stays with Telegram,
  # what is here is worked off.
  @impl true
  def terminate(reason, state)
      when reason in [:normal, :shutdown] or elem(reason, 0) == :shutdown do
    Updates.refuse()
    Poller.await_handlers(state.finish_within)
    await_told(System.monotonic_time(:millisecond) + @told_within)
    Updates.close()
  end

  def terminate(_reason, _state), do: :ok

  # What is done and Telegram doesn't know of would come again at the next start.
  defp await_told(deadline) do
    if Updates.untold?() and System.monotonic_time(:millisecond) < deadline do
      Process.sleep(20)
      await_told(deadline)
    end
  end
end
