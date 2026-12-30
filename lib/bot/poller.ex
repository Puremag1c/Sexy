defmodule Sexy.Bot.Poller do
  @moduledoc """
  GenServer that polls Telegram for updates and routes them to `Sexy.Bot.Session` callbacks.

  Started automatically as a child of `Sexy.Bot`, unless the bot has a webhook, see
  `Sexy.Bot.Webhook`. Each incoming update is dispatched
  through `Sexy.Bot.Dispatcher` partitions, so a malformed update or a crashing
  handler can never kill the polling loop.

  ## Delivery semantics

  Delivery is **at-least-once**. An update is confirmed to Telegram after its handler
  has finished. After a restart, a deploy or a crash of the server Telegram gives the
  unfinished ones again, as long as it keeps them: a message for a day, the press of a button
  or a payment that waits for an approval for 150 seconds. A handler that raises has finished
  too, its update is not repeated. One whose process is killed, by a limit of memory for
  example, is started once more.

  **Handlers with side effects (payments!) must recognize a repeated update**, by
  `update_id` or by the payment's own id. After a crash, or a stop that ran out of time,
  Telegram repeats finished updates as well: all that are newer than the oldest
  unfinished one.

  Updates of the **same chat are processed in order** (they land in the same
  dispatcher partition); different chats run concurrently. Telegram gives out no more than
  100 updates at a time, counted from the oldest unfinished one. Once so many have come, all
  chats wait for it. As long as it is unfinished, Telegram is asked twice a second.

  If the bot hasn't caught up for two minutes, an error in the log names the update that
  has waited the longest, the callback and the place where its handler stands, for each
  partition by itself. `Sexy.Bot.health/0` has the time since when.

  A stop of the bot waits up to 20 seconds for the handlers to work off what they have,
  so give the app at least 45 seconds to stop (`TimeoutStopSec` of systemd,
  `stop_grace_period` of Docker Compose, which is 10 by default). What is still
  unfinished then comes again at the next start, and a warning says how much it is.

  If all chats wait for a handler that takes more than 5 seconds, the bot goes on without
  waiting for it and its queue, and logs an error: these updates are lost if the bot stops
  before they are done. The log says so if they are.

  ## Routing rules

  | Update type | Condition | Session callback |
  |---|---|---|
  | `message` | text starts with `/`, unless it is for another bot | `handle_command/1` |
  | `message` | otherwise | `handle_message/1` |
  | `callback_query` | data starts with `/_delete` | built-in: deletes the message |
  | `callback_query` | data starts with `/_transit` | built-in: `handle_transit/3`, then deletes the message |
  | `callback_query` | otherwise | `handle_query/1` |
  | `message` | has `successful_payment` | `handle_successful_payment/1` |
  | `pre_checkout_query` | — | `handle_pre_checkout/1` |
  | `poll` / `poll_answer` | — | `handle_poll/1` |
  | `my_chat_member` | — | `handle_chat_member/1` |
  | any other: `edited_message`, `channel_post`, `inline_query`... | — | `handle_update/1` |

  In a group people have other bots too. `/start@other_bot` is for that one, so here it is a
  message like any other. What this bot is called, it asks Telegram when such a command comes.

  ## Built-in routes

    * `/_delete mid=<id>` — deletes the message with the button, answers the callback
    * `/_transit mid=<id>-cmd=<command>-...` — answers the callback, calls
      `Session.handle_transit(chat_id, command, query_params)`, and deletes the message with
      the button once that has returned. If it crashes, the message stays for another try

  `Sexy.Bot.notify/3` makes these buttons. The id is that of their own message. With the id
  of another one nothing is deleted, the log has a warning, and a transit goes on. The same
  on a message that was sent for a business account.

  Callback data is client-controlled: data that are on none of the buttons of the pressed
  message, and malformed built-in routes (missing `mid`/`cmd`), are answered with a no-op.
  A message that is deleted, or that Telegram could not fetch, comes without its buttons,
  and there is nothing to compare the data with: nothing is deleted, and a transit goes on.
  """
  # Longer than a poll, @finish_within and the last confirmation together.
  @doc false
  use GenServer, shutdown: 40_000

  alias Sexy.Bot.{Api, Config, Updates}
  alias Sexy.Utils

  require Logger

  @poll_interval 100
  @backoff 5_000

  # Asked with the same offset again within half a second, Telegram gives one update only, the
  # one it has just given, whatever else it has (process_get_updates_query in its
  # telegram-bot-api). The offset stands still while the oldest update is at work, so without
  # this pause nothing of any other chat would come meanwhile.
  @same_offset_after 500

  # The most Telegram gives out at a time.
  @batch 100

  # More than one Bot API call of a handler may take (15 s).
  @finish_within 20_000

  # A handler that takes longer than this is not just slow: Updates.let_go/2.
  @stuck_after 5_000

  # From then on the log says that the bot is behind. More than the longest wait of Sexy's own
  # calls, a minute for a file and one after a 429, except for an upload: one of more than
  # 12 MB may take longer over a slow line, and the log then says where it stands.
  @behind_after 120_000

  # Server

  @doc false
  # The options are those of Config.part_of/1.
  def start_link(opts),
    do: GenServer.start_link(__MODULE__, opts, name: Config.process(opts[:bot], __MODULE__))

  @doc false
  # asked: the last offset Telegram has been given, everything below is confirmed.
  def init(opts) do
    Config.part_of(opts)
    Logger.info(Config.tag("Started poller"))
    # terminate/2 has to run when the bot is stopped.
    Process.flag(:trap_exit, true)
    Updates.reopen()
    send(self(), :poll)

    {:ok,
     %{
       asked: nil,
       again_from: nil,
       finish_within: @finish_within,
       stuck_after: @stuck_after,
       behind_after: @behind_after,
       said: []
     }}
  end

  # The loop is driven by send_after, not GenServer timeouts — a GenServer
  # timeout is cancelled by ANY arriving message, so a single stray message
  # (e.g. a socket message leaked by the HTTP pool) would stop polling forever.
  def handle_info(:poll, state) do
    {state, delay} = poll(state)
    Process.send_after(self(), :poll, delay)
    {:noreply, %{state | said: Updates.say_if_behind(state.said, state.behind_after)}}
  end

  def handle_info(msg, state) do
    Logger.debug("Sexy.Bot.Poller ignored message: #{inspect(msg)}")
    {:noreply, state}
  end

  # One-off extra poll; the send_after loop keeps its own schedule.
  def handle_cast(:update, state) do
    {state, _delay} = poll(state)
    {:noreply, state}
  end

  # The Dispatchers are stopped after this process, so they still work: let them
  # finish, then tell Telegram, or it would give all of that again.
  def terminate(reason, state)
      when reason in [:normal, :shutdown] or elem(reason, 0) == :shutdown do
    await_handlers(state.finish_within)
    Updates.close()
    offset = Updates.offset()

    # No more than the update `offset` is in Telegram's answer.
    if offset not in [0, state.asked] and Api.confirm_updates(offset) == :ok,
      do: Updates.confirmed(offset, [offset])
  end

  # A crash. The next poller goes on where this one was.
  def terminate(_reason, _state), do: :ok

  # Client

  @doc false
  def update do
    GenServer.cast(Config.process(__MODULE__), :update)
  end

  @doc false
  # Also for a bot with a webhook, which has no Poller.
  def await_handlers(within) do
    Updates.say_whom_a_stop_waits_for(within)
    deadline = now() + within
    for pid <- dispatchers(), do: await_finish(pid, deadline)
    :ok
  end

  @doc false
  # For the webhook, which gets the updates one by one.
  def hand_out(update), do: hand_out(update, dispatcher(chat_key(update), queues()))

  # Helpers

  defp dispatchers do
    # Gone if it is their crashes that end the bot.
    if GenServer.whereis(Config.process(Sexy.Bot.Dispatchers)),
      do: for({_, pid, _, _} <- queues(), is_pid(pid), do: pid),
      else: []
  end

  # Their supervisor is asked itself. {:via, PartitionSupervisor, _} looks them up in a list, and
  # if the bot has a name, one that has died stays there for good on Elixir 1.17: its chats
  # would never be served again.
  defp queues, do: PartitionSupervisor.which_children(Config.process(Sexy.Bot.Dispatchers))

  defp await_finish(pid, deadline) do
    GenServer.call(pid, :finish, max(deadline - now(), 0))
  catch
    # Out of time, or dead: its updates are unfinished and stay with Telegram.
    :exit, _ -> :unfinished
  end

  defp now, do: System.monotonic_time(:millisecond)

  # Returns the time until the next poll, too.
  defp poll(state) do
    offset = Updates.offset()

    if offset == state.asked and now() < state.again_from,
      do: {state, @poll_interval},
      else: poll(offset, state)
  end

  # Errors keep the last offset asked and back off instead of hot-looping.
  defp poll(offset, state) do
    case Api.get_updates(offset) do
      {:ok, updates} ->
        Updates.answered()
        Updates.confirmed(offset, for(u <- updates, do: u.update_id))
        # Counted from the answer: so it is long enough for Telegram, however long each
        # request was on its way. With nothing to give Telegram has waited itself.
        pause = if updates == [], do: 0, else: @same_offset_after
        state = %{state | asked: offset, again_from: now() + pause}
        {state, dispatch(updates, state.stuck_after)}

      {:error, error} ->
        # Whether Telegram has more nobody knows now, and what is wrong is said below.
        Updates.kept_back(false)
        Updates.failed(error)

        Logger.log(
          :error,
          "#{Config.tag("Sexy.Bot.Poller")} | getUpdates failed: #{inspect(error)}"
        )

        {state, @backoff}
    end
  end

  # All routing (including reading update contents) runs inside Dispatcher
  # partitions: a poison update can never crash the polling loop itself, and
  # updates of the same chat land in the same partition — processed in order.
  defp dispatch(updates, stuck_after) do
    # Looked up once: a chat keeps its dispatcher for the whole batch, even one that has died
    # meanwhile. Its successor would get the later updates first. The next poll hands out all
    # of them again.
    queues = if updates != [], do: queues()

    new = Enum.count(updates, &hand_out(&1, dispatcher(chat_key(&1), queues)))
    if updates != [], do: Updates.seen(List.last(updates).update_id)
    full? = length(updates) >= @batch
    Updates.kept_back(full?)

    # Nothing but known ones, and no room for more. In a long queue that is as it should
    # be: the rest waits with Telegram. Behind a handler that is stuck it is not.
    if full? and new == 0 and Updates.let_go(middle(updates), stuck_after) > 0,
      do: 0,
      else: @poll_interval
  end

  defp middle(updates), do: Enum.at(updates, div(@batch, 2) - 1).update_id

  # The one of a chat, by the rule of PartitionSupervisor. Without it the poll has to end here:
  # passing over an update and taking the next would confirm it.
  defp dispatcher(key, queues) do
    n = length(queues)
    number = if is_integer(key), do: rem(abs(key), n), else: :erlang.phash2(key, n)

    case List.keyfind(queues, number, 0) do
      {_, pid, _, _} when is_pid(pid) -> pid
      _being_started_again -> exit(:no_dispatcher)
    end
  end

  # False for an update that is already in work, or done. This process may end anywhere on
  # the way, so the three steps stand in this order: Updates.hand_over/2.
  defp hand_out(%{update_id: id} = u, dispatcher) do
    new? = Updates.take?(id, kept_for(u))

    if new? do
      GenServer.cast(dispatcher, {:dispatch, id, fn -> match_update(u) end})
      Updates.hand_over(id, dispatcher)
    end

    new?
  end

  # How long Telegram keeps an update of this kind at most (add_update in its telegram-bot-api),
  # and two seconds more, as it counts in whole ones.
  @short [
    inline_query: 30,
    callback_query: 150,
    shipping_query: 150,
    pre_checkout_query: 150,
    chosen_inline_result: 600
  ]
  defp kept_for(update) do
    seconds = Enum.find_value(@short, 86_400, fn {kind, s} -> is_map_key(update, kind) and s end)
    (seconds + 2) * 1000
  end

  # What belongs together stands in one queue: by the chat, else by the person, whose chat with
  # the bot has the same id, else by the poll. Of whatever kind the update is.
  defp chat_key(%{update_id: id} = update) do
    case update |> Map.delete(:update_id) |> Map.values() do
      [content] -> whose(content) || id
      _ -> id
    end
  end

  defp whose(%{chat: %{id: id}}), do: id
  defp whose(%{message: %{chat: %{id: id}}}), do: id
  defp whose(%{from: %{id: id}}), do: id
  defp whose(%{user: %{id: id}}), do: id
  defp whose(%{id: id}), do: id
  defp whose(_), do: nil

  defp match_update(%{message: %{successful_payment: _}} = u),
    do: apply_successful_payment(u)

  defp match_update(%{message: message} = u) do
    if Map.has_key?(message, :text) and String.first(message.text) == "/" and
         not for_another_bot?(message),
       do: apply_command(u),
       else: apply_message(u)
  end

  defp match_update(%{callback_query: query} = u) do
    # :data is optional per the Bot API (e.g. game buttons) — route dataless
    # queries to the consumer handler instead of crashing.
    case Utils.Bot.get_command_name(Map.get(query, :data, "")) do
      "_delete" -> handle_builtin_delete(query)
      "_transit" -> handle_builtin_transit(query)
      _ -> apply_query(u)
    end
  end

  defp match_update(%{pre_checkout_query: _} = u),
    do: apply_pre_checkout(u)

  defp match_update(%{poll: _poll} = u),
    do: apply_poll(u)

  defp match_update(%{poll_answer: _poll_answer} = u),
    do: apply_poll(u)

  defp match_update(%{my_chat_member: _chat_member} = u),
    do: apply_chat_member(u)

  defp match_update(u) do
    if function_exported?(session(), :handle_update, 1),
      do: call(:handle_update, [u]),
      else: log_unknown(u)
  end

  # What people write is not for the log of a server.
  defp log_unknown(%{update_id: id} = u) do
    kind = u |> Map.delete(:update_id) |> Map.keys() |> Enum.join(", ")

    Logger.warning(
      "#{Config.tag("Sexy.Bot")} | Unknown update #{id}: there is no callback for #{kind}. " <>
        "handle_update/1 would get it"
    )

    Logger.debug(fn ->
      "#{Config.tag("Sexy.Bot")} | Unknown update #{inspect(u, pretty: true)}"
    end)
  end

  # "/start@other_bot". Where nobody else is, all commands are this bot's.
  defp for_another_bot?(%{chat: %{type: type}, text: text}) when type != "private" do
    case Regex.run(~r/\A\/\w+@(\w+)/, text) do
      [_, name] -> not my_name?(String.downcase(name))
      nil -> false
    end
  end

  defp for_another_bot?(_message), do: false

  # A name that isn't the one we know may be a new one of ours. As long as Telegram hasn't said
  # what we are called, the command is taken for ours.
  defp my_name?(name) do
    with false <- Updates.my_name() == name,
         %{ok: true, result: %{username: mine}} <- Api.get_me() do
      Updates.my_name(String.downcase(mine))
      Updates.my_name() == name
    else
      true -> true
      _no_answer -> Updates.my_name() == nil
    end
  end

  defp handle_builtin_delete(query) do
    with %{mid: mid} <- Utils.get_query(Map.get(query, :data, "")),
         {:delete, chat_id} <- look_at_press(query, mid),
         do: Api.clear_away(chat_id, mid)

    Api.answer_callback(query.id, "", false)
  end

  defp handle_builtin_transit(query) do
    # The app's own parameters follow ours and may have the same names: ours are the
    # first two, whatever comes after them.
    route = ~r/^\/?_transit mid=(\d+)-cmd=(.*?)(?:-(?=[A-Za-z_][A-Za-z0-9_]*=)(.*))?$/s

    with [_, mid, cmd | params] <- Regex.run(route, Map.get(query, :data, "")),
         mid = String.to_integer(mid),
         {what, chat_id} <- look_at_press(query, mid) do
      Api.answer_callback(query.id, "", false)

      if apply_transit([chat_id, cmd, Utils.split_query(List.first(params))]) and what == :delete,
        do: Api.clear_away(chat_id, mid)
    else
      _ -> Api.answer_callback(query.id, "", false)
    end
  end

  # True once it has run: only then there is something else to look at than the message.
  defp apply_transit([chat_id, _cmd, _query] = args) do
    if function_exported?(session(), :handle_transit, 3) do
      call(:handle_transit, args)
      true
    else
      log_press(
        :warning,
        "a button made with navigate: was pressed in chat #{chat_id}, and " <>
          "#{inspect(session())} has no handle_transit/3 to take it"
      )

      false
    end
  end

  # The data of a press come from the client, which can send any. Which message was pressed
  # and which buttons it has, that comes from Telegram. So data are the bot's own only if they
  # are on one of these buttons, and a button deletes no message but the one it is on.
  #
  # {:delete, chat_id}, or {:keep, chat_id} if the press is good, and its message has to stay.
  defp look_at_press(%{message: %{message_id: id, chat: %{id: chat_id}} = message} = query, mid) do
    pressed = "message #{id} in chat #{chat_id}"

    cond do
      # So Telegram sends a message that is deleted, or that it could not fetch: without its
      # content and its buttons.
      message[:date] == 0 ->
        log_press(
          :info,
          "#{pressed} was not deleted: Telegram sent it without its content. It is gone " <>
            "already, or could not be fetched"
        )

        {:keep, chat_id}

      query.data not in button_data(message) ->
        log_press(:info, "a press on #{pressed} did nothing: no button there has such data")
        :not_ours

      # Its ids are those of the business account. In the bot's own chat with the same person,
      # where deleteMessage looks, this one may be another message.
      message[:business_connection_id] ->
        log_press(
          :warning,
          "#{pressed} was sent for a business account, so it was not deleted. " <>
            "Telegram's method for that is deleteBusinessMessages"
        )

        {:keep, chat_id}

      mid != id ->
        log_press(
          :warning,
          "a button of #{pressed} has mid=#{mid}, the id of another message. " <>
            "A button deletes only the message it is on, so nothing was deleted"
        )

        {:keep, chat_id}

      true ->
        {:delete, chat_id}
    end
  end

  # See `callback_query_mode` of the Bot API. There is no chat to do anything in.
  defp look_at_press(_query, _mid) do
    log_press(
      :info,
      "a press on a built-in button came without its message or message_id and did nothing"
    )

    :no_message
  end

  # The buttons under the message, and those in the body of a rich one.
  defp button_data(message),
    do: message |> Map.take([:reply_markup, :rich_message]) |> callback_data()

  defp callback_data(%{callback_data: data}), do: [data]
  defp callback_data(%{} = map), do: map |> Map.values() |> callback_data()
  defp callback_data(list) when is_list(list), do: Enum.flat_map(list, &callback_data/1)
  defp callback_data(_), do: []

  defp log_press(level, text), do: Logger.log(level, "#{Config.tag("Sexy.Bot")} | #{text}")

  # The session module is loaded at boot by Sexy.Bot.start_link
  # (Code.ensure_loaded!), so function_exported? checks here are reliable.
  defp session, do: Config.get(:session)

  # The Dispatcher runs this. If it hangs, the log names the callback: Updates.say_if_behind/2.
  defp call(callback, args) do
    Process.put({Sexy.Bot, :callback}, {session(), callback, length(args)})
    apply(session(), callback, args)
  end

  @doc false
  def apply_command(u), do: call(:handle_command, [u])
  @doc false
  def apply_message(u), do: call(:handle_message, [u])

  @doc false
  # Telegram shows a clock on the button until the press is answered.
  def apply_query(u) do
    call(:handle_query, [u])
  catch
    kind, reason ->
      Api.answer_callback(u.callback_query.id, "", false)
      :erlang.raise(kind, reason, __STACKTRACE__)
  end

  @doc false
  def apply_chat_member(u), do: call(:handle_chat_member, [u])

  @doc false
  def apply_poll(u) do
    if function_exported?(session(), :handle_poll, 1) do
      call(:handle_poll, [u])
    else
      Logger.info("Received poll update, no handle_poll defined")
    end
  end

  @doc false
  def apply_pre_checkout(u) do
    if function_exported?(session(), :handle_pre_checkout, 1) do
      call(:handle_pre_checkout, [u])
    else
      approve(u.pre_checkout_query.id)
    end
  end

  # Nobody else looks at the answer, and the buyer can't pay without it.
  defp approve(id) do
    with %{ok: false} = refusal <- Api.answer_pre_checkout(id) do
      Logger.error(
        "#{Config.tag("Sexy.Bot")} | a payment was not approved: #{refusal[:description]}"
      )

      refusal
    end
  end

  @doc false
  def apply_successful_payment(u) do
    if function_exported?(session(), :handle_successful_payment, 1) do
      call(:handle_successful_payment, [u])
    else
      charge_id = u.message.successful_payment[:telegram_payment_charge_id]

      Logger.warning(
        "#{Config.tag("Sexy.Bot")} | payment #{inspect(charge_id)} of user #{inspect(u.message[:from][:id])} has " <>
          "arrived, and there is no handle_successful_payment/1 to take it"
      )
    end
  end
end
