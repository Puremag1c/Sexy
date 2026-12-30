defmodule Sexy.Bot.Webhook.Keeper do
  @moduledoc false
  # Stands in the place of the Poller if the bot has a webhook: tells Telegram the address,
  # looks after it, and at the stop waits for the handlers.
  #
  # Longer than what a stop takes: see terminate/2.
  use GenServer, shutdown: 45_000

  alias Sexy.Bot.{Api, Config, Poller, Updates}

  require Logger

  # Twice in the minute after which the guide's health check takes the bot for deaf.
  @check_every 30_000
  @backoff 5_000
  @finish_within 20_000
  # Telegram comes back a second after it was put off.
  @told_within 3_000
  # How long an answer of ours may be on its way to Telegram.
  @settle 1_000

  # Telegram repeats at once what it has no answer to.
  @remember 3_600_000

  # A handler that takes longer than this is not just slow, as for the Poller. Telegram
  # holds back every chat once 80 of them wait for an answer, twice its 40 connections.
  # At half of that the bot goes on without those that wait for such a handler.
  @stuck_after 5_000
  @let_go_from 40

  # As for the Poller.
  @behind_after 120_000

  # So many are on their way to the bot at most. Of more, some wait with Telegram, of any chat.
  @on_their_way 80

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
    Process.send_after(self(), :stuck, @stuck_after)

    # seen: up to when Telegram's errors are known, by its clock and not ours. The first
    #       look sets it: what Telegram has met with before the start isn't news.
    # broken: since when the address is known not to work.
    {:ok,
     %{
       seen: nil,
       broken: nil,
       timer: nil,
       finish_within: @finish_within,
       stuck_after: @stuck_after,
       let_go_from: @let_go_from,
       behind_after: @behind_after,
       said: 0
     }}
  end

  # At every start, whatever Telegram has: it doesn't show the secret, and a new token has
  # another. It takes the same address and secret for no change.
  @impl true
  def handle_info(:register, state), do: {:noreply, register(state)}

  def handle_info(:check, state) do
    Updates.forget_finished(@remember)
    {url, _secret} = Config.get(:webhook)
    unfinished = Updates.unfinished()

    case Api.request("getWebhookInfo", %{}) do
      %{ok: true, result: %{url: ^url} = info} ->
        waiting = Map.get(info, :pending_update_count, 0)
        if waiting == 0, do: Updates.forgotten(unfinished)
        Updates.kept_back(waiting > @on_their_way)
        {:noreply, state |> report(info) |> next(:check, @check_every)}

      %{ok: true, result: info} ->
        Updates.kept_back(false)
        other = if info[:url] in [nil, ""], do: "none", else: info.url
        failed("Telegram has another webhook for this bot: #{other}. Setting #{url} again")
        {:noreply, register(state)}

      %{description: description} ->
        # Not known now, and a sign that nobody takes away would be a false one.
        Updates.kept_back(false)
        failed(description)
        {:noreply, next(state, :check, @check_every)}
    end
  end

  def handle_info(:stuck, state) do
    Updates.let_go_many(state.let_go_from, state.stuck_after)
    Process.send_after(self(), :stuck, state.stuck_after)
    {:noreply, %{state | said: Updates.say_if_behind(state.said, state.behind_after)}}
  end

  # The registry of the names has failed, and with it went the secret by which Telegram's
  # requests find this bot. The bot without a name has nothing else there, and puts it back.
  # One with a name is forgotten altogether, and ends: Sexy.Bot.Config.
  def handle_info({:EXIT, _registry, _reason}, state) do
    if Config.current() == nil do
      Config.registry()
      Config.answer_to_secret()
    end

    {:noreply, state}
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
        next(state, :check, if(state.seen, do: @check_every, else: 0))

      %{description: description} ->
        failed(description)
        next(state, :register, @backoff)
    end
  end

  defp report(%{seen: nil} = state, info),
    do: well(%{state | seen: Map.get(info, :last_error_date, 0)})

  defp report(state, %{last_error_date: at, last_error_message: message}) when at > state.seen do
    state = %{state | seen: at}

    cond do
      # The webhook's own "not now".
      message =~ "webhook: 425" ->
        well(state)

      # Its own too, for a request without the secret of a bot: somebody has set the same
      # address anew, by hand and without it.
      message =~ "webhook: 401" ->
        failed(message <> ". Setting the webhook again, with its secret")
        send(self(), :register)
        %{state | broken: DateTime.utc_now()}

      true ->
        failed(message)
        %{state | broken: DateTime.utc_now()}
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
    # No handler is started from here on: there is no time left for it.
    Updates.close()
    Updates.say_what_is_left()
    await_told(System.monotonic_time(:millisecond) + @told_within)
    if Updates.leaving?(), do: remove_webhook()
  end

  def terminate(_reason, _state), do: :ok

  # What is done and Telegram doesn't know of would come again at the next start.
  defp await_told(deadline) do
    if Updates.untold?() and System.monotonic_time(:millisecond) < deadline do
      Process.sleep(20)
      await_told(deadline)
    end
  end

  # Sexy.Bot.close/1: the bot is to be away for longer than a restart of the app. Without
  # its webhook Telegram keeps what comes for the next open/1, and doesn't knock in vain.
  defp remove_webhook do
    # The last answers are still on their way. A webhook that is deleted before they arrive
    # leaves their updates with Telegram: a bot closed by its own handler would get that
    # update with the next open/1, and be closed once more.
    Process.sleep(@settle)

    case Api.request("deleteWebhook", %{}) do
      %{ok: true} ->
        :ok

      %{description: reason} ->
        Logger.error(
          "#{Config.tag("Sexy.Bot.Webhook")} | the webhook isn't removed: #{reason}. " <>
            "Telegram goes on bringing the updates of this bot to the address"
        )
    end
  end
end
