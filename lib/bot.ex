defmodule Sexy.Bot do
  @moduledoc """
  Telegram Bot API framework with the single-message UI pattern.

  ## Starting

  Add to your supervision tree with a bot token and a module implementing `Sexy.Bot.Session`:

      children = [
        {Sexy.Bot, token: System.get_env("BOT_TOKEN"), session: MyApp.Session}
      ]

  ## Several bots

  With more than one, each has a `:name`. Those known beforehand stand in the list, and
  `open/1` starts others while the app runs, as many as you like:

      children = [
        MyApp.Repo,
        {Sexy.Bot, name: :admin, token: admin_token, session: MyApp.Admin},
        Sexy.Bots
      ]

      {:ok, name} = Sexy.Bot.open(token: token, session: MyApp.Shop)
      Sexy.Bot.close(name)

  A callback works for the bot whose update it handles: what it sends is sent by that bot, and
  `current_bot/0` is its name. Everywhere else, a `Task` of a handler included, name the bot
  with `with_bot/2`. A call that doesn't raises, so nothing is sent by the wrong bot.

  ## Webhook

  The bots poll, unless `config :sexy, webhook: "https://example.com/telegram"` says where
  Telegram is to bring the updates. That needs a key of your app too, `webhook_secret:`. See
  `Sexy.Bot.Webhook`.

  ## Core workflow

  The typical flow inside a session callback:

      # 1. Build an Object from a plain map
      object = Sexy.Bot.build(%{
        chat_id: chat_id,
        text: "Pick an option:",
        kb: %{inline_keyboard: [[%{text: "Go", callback_data: "/go"}]]}
      })

      # 2. Send it: the old message is deleted, the new one saved automatically
      Sexy.Bot.send(object)

  ## Single-message pattern

  Each chat has **one active message** (screen). When you call `send/1`, Sexy:

  1. Detects content type (text, photo, video, voice, document, ...), see `Sexy.Utils.Object`
  2. Calls the appropriate Telegram API method
  3. Once the new message is out, asks for the previous one (`Session.get_message_id/1`) and
     saves the new one (`Session.on_message_sent/4`)
  4. Deletes the previous one

  This creates an app-like experience where the UI updates in place.

  ## Stopping

  An update is confirmed to Telegram once its handler has finished. At a stop the bot
  lets the handlers finish, up to 20 seconds: give the app at least 45 to stop. After a
  crash Telegram repeats some updates, so whatever moves money has to recognize a repeat.
  See "Delivery semantics" in `Sexy.Bot.Poller`.

  ## Sending files

  To upload a local file or binary, set `upload_type` together with `file` and `filename`.
  Supported types: `:photo`, `:video`, `:animation`, `:document`. Without one it is a document.

      Sexy.Bot.build(%{
        chat_id: chat_id,
        upload_type: :document,
        file: File.read!("report.csv"),
        filename: "report.csv",
        text: "Here is your report"
      })
      |> Sexy.Bot.send()

      Sexy.Bot.build(%{
        chat_id: chat_id,
        upload_type: :photo,
        file: File.read!("pic.jpg"),
        filename: "pic.jpg",
        text: "<b>Look</b>"
      })
      |> Sexy.Bot.send()

  The legacy `media: "file"` sentinel still works for documents and is equivalent
  to `upload_type: :document`.

  ## Notifications

  Use `notify/3` for messages that don't replace the current screen:

      # Overlay with dismiss button
      Sexy.Bot.notify(chat_id, %{text: "Saved!"})

      # Replace current screen
      Sexy.Bot.notify(chat_id, %{text: "Payment received!"}, replace: true)

      # With navigation button
      Sexy.Bot.notify(chat_id, %{text: "New order!"}, navigate: {"View", "/order id=42"})

  ## Telegram API

  All standard Telegram Bot API methods are available as delegates:
  `send_message/2`, `send_photo/1`, `edit_text/1`, `delete_message/2`,
  `answer_callback/3`, `send_invoice/6`, and more. For any method not wrapped,
  use `request/2`.
  """

  use Supervisor
  import Kernel, except: [send: 2]

  # Handlers mostly wait for the network, so the number of cores says little about how
  # many can be at work. With one queue a slow handler holds up every chat.
  @min_queues 16

  alias Sexy.Bot.{Config, Notification, Sender, Updates}
  alias Sexy.Utils.Object

  @typedoc """
  Telegram's answer, with atoms for keys at every depth, like an update:
  `%{ok: true, result: ...}`, or `%{ok: false, description: "..."}` when Telegram refuses,
  doesn't answer or wasn't asked. A refusal by Telegram also has `:error_code`. If nobody knows
  whether Telegram has done what it was asked, after a timeout for example, there is
  `executed: :unknown`: whoever repeats such a call may do it twice. Calls don't raise for any of
  these.
  """
  @type tg_response :: %{required(:ok) => boolean(), optional(atom()) => term()}

  @typedoc "The id of a chat, or the `\"@name\"` of a public channel or group."
  @type chat_id :: integer() | String.t()

  @typedoc """
  Parameters of a Telegram method: a map, sent as it is, with nothing added. A string is taken
  for the JSON of it.
  """
  @type params :: map() | String.t()

  @typedoc "Buttons under a message, `%{inline_keyboard: [...]}`, or the JSON of it."
  @type reply_markup :: map() | String.t()

  @typedoc "A file to upload: its content, or `{:path, path}` to read it from the disk."
  @type file :: binary() | {:path, String.t()}

  @typedoc """
  What a bot is called when there are several: anything but `nil`, an atom or the id of a
  customer for example.
  """
  @type name :: term()

  @type option ::
          {:token, String.t()}
          | {:session, module()}
          | {:name, name()}
          | {:webhook, String.t() | false}
          | {:api_url, String.t()}

  @doc """
  Start the bot. An unknown option raises.

    * `:token`, `:session` — required
    * `:name` — required if the app has several bots, see `with_bot/2`. A bot without a name
      is the only one
    * `:webhook` — only for a bot that is to differ from `config :sexy, webhook: url`, the
      setting for all of them: an address of its own, or `false` to poll. See
      `Sexy.Bot.Webhook`
    * `:api_url` — the address of another Bot API server, `"http://localhost:8081"`, without
      the token. For a stand-in in your tests, or for
      [a server of your own](https://github.com/tdlib/telegram-bot-api). Telegram's by default

  Answers `{:error, {:already_started, pid}}` if this bot runs already, under any name, or
  another one under this name. Two that poll with one token take the updates from each other.
  """
  @spec start_link([option()]) :: Supervisor.on_start()
  def start_link(opts) do
    opts = check!(opts)
    name = opts[:name]

    cond do
      name != nil and Process.whereis(__MODULE__) != nil ->
        raise ArgumentError,
              "Sexy.Bot | a bot without a name is running, so #{inspect(name)} can't be started. " <>
                "With several bots each needs a :name"

      name == nil and (Config.names() != [] or Process.whereis(Sexy.Bots) != nil) ->
        raise ArgumentError,
              "Sexy.Bot | with several bots, or with Sexy.Bots, each bot needs a :name, " <>
                "and this one has none"

      true ->
        start(opts)
    end
  end

  defp start(opts) do
    case Supervisor.start_link(__MODULE__, opts, name: Config.process(opts[:name], __MODULE__)) do
      # init/1 has found that the bot runs already. If it has gone meanwhile: once more.
      :ignore ->
        case Config.claimed_by(opts[:token]) do
          nil -> start(opts)
          pid -> {:error, {:already_started, pid}}
        end

      started ->
        started
    end
  end

  @doc false
  def child_spec(opts) do
    id = if options!(opts)[:name] == nil, do: __MODULE__, else: {__MODULE__, opts[:name]}
    opts = Keyword.replace_lazy(opts, :token, &Config.conceal/1)
    %{super(opts) | id: id}
  end

  # The functions of Keyword that raise show all they were given, and the token is in it. So
  # these two say what is wrong without the values.
  defp options!(opts) do
    unless Keyword.keyword?(opts),
      do: raise(ArgumentError, "Sexy.Bot | the options have to be a keyword list")

    opts
  end

  defp option!(opts, key) do
    case Keyword.fetch(opts, key) do
      {:ok, value} ->
        value

      :error ->
        raise KeyError, key: key, message: "Sexy.Bot | the option #{inspect(key)} is missing"
    end
  end

  defp check!(opts) do
    unknown = Keyword.keys(options!(opts)) -- [:token, :session, :name, :webhook, :api_url]

    if unknown != [] do
      raise ArgumentError,
            "Sexy.Bot | unknown options #{inspect(unknown)}, " <>
              "there are :token, :session, :name, :webhook and :api_url"
    end

    if Process.whereis(Sexy.Bot.Registry) == nil do
      raise ArgumentError, "Sexy.Bot | the application :sexy isn't started"
    end

    option!(opts, :token)
    token = token(opts)
    session = option!(opts, :session)

    # Fail at boot, not at runtime: a nil token (unset env var) or a typo'd
    # session module would otherwise start a silently dead bot.
    unless is_binary(token) and token != "" do
      got = if token in [nil, ""], do: inspect(token), else: "something else"

      raise ArgumentError,
            "Sexy.Bot :token must be a non-empty string, got: #{got}. " <>
              "If it comes from an environment variable, is that set?"
    end

    # nil too: a test that has lost the address of its stand-in must not reach Telegram.
    unless not Keyword.has_key?(opts, :api_url) or server?(opts[:api_url]) do
      raise ArgumentError,
            "Sexy.Bot :api_url must be the address of a Bot API server, without the token: " <>
              "\"http://localhost:8081\". Leave it out for Telegram's own"
    end

    if Keyword.get(opts, :name, :none) == nil do
      raise ArgumentError, "Sexy.Bot :name can't be nil. Leave it out if this is the only bot"
    end

    Code.ensure_loaded!(session)
    load_app_of(session)

    opts
    |> Keyword.put(:token, Config.conceal(token))
    |> Keyword.put_new_lazy(:webhook, fn -> Application.get_env(:sexy, :webhook) end)
    |> tap(&check_webhook!(&1[:webhook]))
  end

  # As it was copied: with the line break of a file, or a space from a chat.
  defp token(opts) do
    token = Config.reveal(opts[:token])
    if is_binary(token), do: String.trim(token), else: token
  end

  # The parameters of a button become atoms that the code of the app names. Outside of a release
  # a module is loaded when it is first called, so the first press of a button would go without
  # them. One that can't be loaded says so itself when it is called.
  defp load_app_of(session) do
    with app when app != nil <- Application.get_application(session),
         do: app |> Application.spec(:modules) |> Code.ensure_all_loaded()
  end

  defp check_webhook!(none) when none in [nil, false], do: :ok

  defp check_webhook!(url) do
    unless server?(url) do
      raise ArgumentError,
            "Sexy.Bot | the webhook must be an address, \"https://example.com/telegram\", got: " <>
              "#{inspect(url)}. It is in config :sexy, webhook: or in the option :webhook. " <>
              "Without one the bot polls"
    end

    unless Code.ensure_loaded?(Plug.Conn) do
      raise ArgumentError, "Sexy.Bot | a webhook needs :plug among the dependencies of your app"
    end

    Config.webhook_key!()
  end

  defp server?(url) when is_binary(url) do
    match?(
      {:ok, %URI{scheme: scheme, host: host}}
      when scheme in ["http", "https"] and host not in [nil, ""],
      URI.new(url)
    )
  end

  defp server?(_url), do: false

  @impl true
  def init(opts) do
    # The bot without a name is alone by its process' name.
    if opts[:name] == nil or match?({:ok, _}, Config.claim(opts[:token])),
      do: Supervisor.init(parts(opts), strategy: :one_for_one, auto_shutdown: :any_significant),
      else: :ignore
  end

  defp parts(opts) do
    name = opts[:name]
    # Kept by this process, so all of it is there for as long as the bot runs.
    kept = Config.keep(opts)
    config = {Config, name: name, supervisor: self(), kept: kept}
    part = [bot: name, kept: kept]

    [
      # The bot ends with this one, when it says that the registry of the names has
      # forgotten the bot. If it fails, it is started again like the others.
      Supervisor.child_spec(config, restart: :transient, significant: true),
      {Task.Supervisor, name: Config.process(name, Sexy.Bot.TaskSupervisor)},
      {PartitionSupervisor,
       child_spec: {Sexy.Bot.Dispatcher, part},
       name: Config.process(name, Sexy.Bot.Dispatchers),
       partitions: max(System.schedulers_online(), @min_queues)},
      if(opts[:webhook],
        do: {Sexy.Bot.Webhook.Keeper, part},
        else: {Sexy.Bot.Poller, part}
      )
    ]
  end

  # ── Several bots ──────────────────────────────────────────────

  @doc """
  Start a bot while the app runs. The options are those of `start_link/1`.

  Needs `Sexy.Bots` in your supervision tree. Answers with the name of the bot. Without a
  `:name` that is the number Telegram has given it, the part of the token before the colon.
  It stays the same when the token is replaced.

      {:ok, 123456789} = Sexy.Bot.open(token: "123456789:AAE...", session: MyApp.Shop)
      {:ok, 42} = Sexy.Bot.open(name: shop.id, token: shop.token, session: MyApp.Shop)

  Doesn't ask Telegram: whether the token is good, `health/1` says a moment later.

  Answers `{:error, {:already_started, pid}}` if this bot runs already, under any name, or
  another one under this name. Sexy doesn't remember the bots after a restart of the app:
  open them again when it starts.

  Answers `{:error, :no_token}` for a token that is `nil` or empty, and
  `{:error, :bad_token}` for one without a `:name` whose token doesn't begin with the number
  of the bot, as Telegram's do: there is nothing to name it by. That is a row of your data
  and not a mistake in the code, so it doesn't raise as it does in `start_link/1`, and a loop
  over your customers goes on. With a `:name` the token isn't looked into.

  A bot that keeps failing stops alone and isn't started again. The log has an error that
  names it.
  """
  @spec open([option()]) ::
          {:ok, name()}
          | {:error, :no_token | :bad_token | {:already_started, pid()} | term()}
  def open(opts) do
    opts = options!(opts)

    if Process.whereis(Sexy.Bots) == nil do
      raise ArgumentError, "Sexy.Bot.open/1 needs Sexy.Bots in your supervision tree"
    end

    if Keyword.has_key?(opts, :token) and token(opts) in [nil, ""] do
      # The other options are checked all the same: a mistake in the code raises, with or
      # without a token.
      opts |> Keyword.replace!(:token, "-") |> check!()
      {:error, :no_token}
    else
      with {:ok, opts} <- opts |> check!() |> named(), do: open_checked(opts)
    end
  end

  # Without a :name it is the number of the bot. What a customer has mistyped has none, and
  # neither has the token of a stand-in.
  defp named(opts) do
    if Keyword.has_key?(opts, :name) do
      {:ok, opts}
    else
      case Config.id(opts[:token]) do
        number when is_integer(number) -> {:ok, Keyword.put(opts, :name, number)}
        _none -> {:error, :bad_token}
      end
    end
  end

  defp open_checked(opts) do
    # :temporary, one that keeps failing must not take the others along.
    spec = Supervisor.child_spec({__MODULE__, opts}, restart: :temporary)

    with {:ok, pid, registry} <- Sexy.Bots.start(spec) do
      # Nothing else would say that such a bot is gone, or start one anew that the registry
      # of the names has forgotten.
      Sexy.Bots.Watcher.watch(opts[:name], pid, spec, registry)
      {:ok, opts[:name]}
    end
  end

  @doc """
  Stop a bot that `open/1` has started.

  Returns once its handlers have finished, 20 seconds at most, and Telegram knows what is
  done. The handler of an update may close its own bot: then `:ok` comes at once, and the bot
  stops when the handler has returned. If a handler waits for another process that is to close the
  bot, that one has to do it in a process of its own, `spawn(fn -> Sexy.Bot.close(name) end)`, or
  each waits for the other.

  The webhook of the bot is removed, so that Telegram keeps what comes until the next
  `open/1`. If Telegram refuses that, the log has an error.

  A bot from the list of your supervisor isn't closed here, the supervisor would start it
  again: `{:error, :not_found}`.
  """
  @spec close(name()) :: :ok | {:error, :not_found}
  def close(name) do
    pid = name != nil && whereis(name)

    cond do
      not (is_pid(pid) and opened?(pid)) ->
        {:error, :not_found}

      Process.get({__MODULE__, :handles_updates}) == {:bot, name} ->
        spawn(fn -> stop(pid, name) end)
        :ok

      true ->
        stop(pid, name)
    end
  end

  # A webhook goes with its bot: Sexy.Bot.Webhook.Keeper removes it when all is done.
  defp leave(name) do
    Config.work_for(name, &Updates.leave/0)
  rescue
    # Gone since we looked: Supervisor.stop/2 says so.
    ArgumentError -> :ok
  end

  defp opened?(pid) do
    Process.whereis(Sexy.Bots.Opened) != nil and
      Enum.any?(DynamicSupervisor.which_children(Sexy.Bots.Opened), &(elem(&1, 1) == pid))
  end

  # Not DynamicSupervisor.terminate_child/2: Sexy.Bots would wait for this one, and open and
  # close no other meanwhile.
  defp stop(pid, name) do
    leave(name)
    Supervisor.stop(pid, {:shutdown, :closed})
  catch
    :exit, {:noproc, _} -> {:error, :not_found}
    # It died of something else before we got to it. Gone all the same.
    :exit, _ -> :ok
  end

  @doc """
  Run `fun` for the bot `name`: every call in it is that bot's. Returns what `fun` returns.

      Sexy.Bot.with_bot(:admin, fn ->
        Sexy.Bot.notify(@admin_chat, %{text: "New order"})
      end)

  For everything outside of the callbacks: a job, a web page, and a `Task` that a handler
  starts, because the name stays with the process. Inside of a handler it is for sending by
  another bot. Raises `ArgumentError` if no such bot is running.

  To take the bot of a handler along:

      bot = Sexy.Bot.current_bot()
      Task.start(fn -> Sexy.Bot.with_bot(bot, fn -> report(chat_id) end) end)
  """
  @spec with_bot(name() | nil, (-> result)) :: result when result: var
  def with_bot(name, fun) when is_function(fun, 0) do
    if name != nil and whereis(name) == nil do
      raise ArgumentError, Config.not_running(name)
    end

    Config.work_for(name, fun)
  end

  @doc """
  The name of the bot whose update is being handled, or that of `with_bot/2`.

  `nil` elsewhere, and for a bot without a name. If one module serves several bots, keep the
  screens by bot **and** chat: a person has the same chat id with each of them.
  """
  @spec current_bot() :: name() | nil
  def current_bot, do: Config.current()

  @doc "The names of the bots that are running. A bot without a name isn't among them."
  @spec list() :: [name()]
  def list, do: Config.names()

  @doc "The process of the bot, to monitor it for example. `nil` if it isn't running."
  @spec whereis(name()) :: pid() | nil
  def whereis(name), do: Config.whereis(name)

  # ── Core API ──────────────────────────────────────────────────

  @doc """
  Convert a map (or list of maps) into `Sexy.Utils.Object` struct(s).

  Accepts any map with Object fields: `:chat_id`, `:text`, `:media`, `:kb`,
  `:entity`, `:update_data`, `:file`, `:filename`, `:upload_type`, `:params`.
  Raises `KeyError` on any other key.

  ## Example

      Sexy.Bot.build(%{chat_id: 123, text: "Hello!"})
      #=> %Sexy.Utils.Object{chat_id: 123, text: "Hello!", ...}
  """
  @spec build(map() | [map()]) :: Sexy.Utils.Object.t() | [Sexy.Utils.Object.t()]
  def build(map), do: Object.build(map)

  @doc """
  Send an Object (or list of Objects) to Telegram.

  Handles the full single-message lifecycle: detect type, call API, save new
  message id via Session, delete old message.

  Returns Telegram's response. What can't be sent at all (no `chat_id`, a link without
  its type) is an error like Telegram's own: `%{ok: false, description: ...}`.

  A plain map with the fields of an Object does as well as `build/1` of it.

  For a list, returns the list of per-item Telegram responses
  (in order), so partial failures are visible. A mistake in one of them raises before the
  first is sent.

  ## Options

    * `:update_mid` — `true` (default) to manage the active message,
      `false` to send without touching screen state. With the `"@name"` of a channel for a
      `chat_id` use `false`: the callbacks that keep the screen would get the name for an id

  ## Examples

      # Send a text screen
      %{chat_id: id, text: "Hello"}
      |> Sexy.Bot.build()
      |> Sexy.Bot.send()

      # Send without replacing the current screen
      Sexy.Bot.send(object, update_mid: false)
  """
  @spec send(Object.t() | map(), update_mid: boolean()) :: tg_response()
  @spec send([Object.t() | map()], update_mid: boolean()) :: [tg_response()]
  def send(object, opts \\ []), do: Sender.deliver(object, opts)

  @doc """
  Send a notification message with optional dismiss/navigate buttons.

  See `Sexy.Bot.Notification` for full option details.

  ## Examples

      Sexy.Bot.notify(chat_id, %{text: "Done!"})
      Sexy.Bot.notify(chat_id, %{text: "Saved!"}, after: 3)
      Sexy.Bot.notify(chat_id, %{text: "Order!"}, navigate: {"View", "/order"}, after: 10)

  """
  @spec notify(chat_id(), map(), [Notification.notify_opt()]) :: tg_response()
  def notify(chat_id, msg, opts \\ []), do: Notification.notify(chat_id, msg, opts)

  @doc """
  Does the bot hear Telegram, and does it keep up? For the health check of your app.

  A bot can be deaf while its process lives and `get_me/0` answers. The log says why, and
  this function says it to your code:

    * `:last_ok_at` — when Telegram last answered a poll. That is every second or so, with
      a webhook every 30 seconds. A bot that has just started or isn't running has `nil`
    * `:last_error_at`, `:last_error` — the last poll that failed, and why. A later success
      doesn't erase them: when two copies of a bot share a token, each gets an answer now
      and then
    * `:behind_since` — since when the bot hasn't caught up, `nil` if it has, or if it isn't
      running. That is when its oldest unfinished update came, or since when Telegram has had
      more than it gives at a time. For a bot at work it is a moment ago, so look how long.
      After two minutes the log names the update, the callback and the place where its handler
      stands. With a webhook an update comes when it is its turn in the chat: those that wait
      with Telegram for that don't show here

  | `last_error` | Meaning |
  |---|---|
  | `{:http_status, 409}` | another copy of the bot polls with this token, or a webhook is set |
  | `{:http_status, 401}` or `404` | the token is revoked or wrong |
  | anything else | the network, or Telegram itself |
  | a text | with a webhook: what Telegram has met with at the address, or why it refuses it |

  `healthy?/0` says it in one word. This function reads memory and sends nothing.

  Of several bots, name one: `health(:shop)`.
  """
  @spec health() :: %{
          last_ok_at: DateTime.t() | nil,
          last_error_at: DateTime.t() | nil,
          last_error: term(),
          behind_since: DateTime.t() | nil
        }
  defdelegate health(), to: Updates

  @doc "The same as `health/0`, for the bot of this name."
  @spec health(name()) :: %{
          last_ok_at: DateTime.t() | nil,
          last_error_at: DateTime.t() | nil,
          last_error: term(),
          behind_since: DateTime.t() | nil
        }
  def health(name), do: Config.work_for(name, &Updates.health/0)

  @doc """
  Is all well with the bot? `health/0` in one word, for the health page of your app.

  `false` if

    * Telegram hasn't answered for a minute, or the bot isn't running
    * another copy of the bot has polled with this token within the last minute. Two copies take
      turns, so this counts even if the last poll went well
    * the bot hasn't caught up for two minutes, behind a handler that hangs for example

  A bot that has just started is `false` too, until Telegram has answered for the first time.
  Reads memory and sends nothing. Of several bots, name one: `healthy?(:shop)`.

  Let it call somebody, not restart the app: after a restart Telegram brings the same update
  first, and a handler that hangs on it does so again.
  """
  @spec healthy?() :: boolean()
  defdelegate healthy?(), to: Updates

  @doc "The same as `healthy?/0`, for the bot of this name."
  @spec healthy?(name()) :: boolean()
  def healthy?(name), do: Config.work_for(name, &Updates.healthy?/0)

  # ── Telegram API ──────────────────────────────────────────────

  @doc "Poll for updates starting from the given offset. See `Sexy.Bot.Api.get_updates/1`."
  @spec get_updates(offset :: integer()) :: {:ok, [map()]} | {:error, term()}
  defdelegate get_updates(offset), to: Sexy.Bot.Api

  @doc "Send a text message with HTML parse mode."
  @spec send_message(chat_id(), text :: String.t()) :: tg_response()
  defdelegate send_message(chat_id, text), to: Sexy.Bot.Api

  @doc "Send a message with parameters of your own: `%{chat_id: 123, text: \"hi\"}`. No parse mode is added."
  @spec send_message(params()) :: tg_response()
  defdelegate send_message(params), to: Sexy.Bot.Api

  @doc "Send a photo by file_id or link: `%{chat_id: 123, photo: file_id}`."
  @spec send_photo(params()) :: tg_response()
  defdelegate send_photo(params), to: Sexy.Bot.Api

  @doc """
  Upload a photo as multipart. `file` is the content (binary) or `{:path, path}`; `kb` is the
  reply markup, `%{inline_keyboard: [...]}`.
  """
  @spec send_photo(
          chat_id(),
          file(),
          filename :: String.t(),
          caption :: String.t(),
          reply_markup()
        ) :: tg_response()
  defdelegate send_photo(chat_id, file, filename, text, kb), to: Sexy.Bot.Api

  @doc "Send a video by file_id or link: `%{chat_id: 123, video: file_id}`."
  @spec send_video(params()) :: tg_response()
  defdelegate send_video(params), to: Sexy.Bot.Api

  @doc """
  Upload a video as multipart. `file` is the content (binary) or `{:path, path}`; `kb` is the
  reply markup, `%{inline_keyboard: [...]}`.
  """
  @spec send_video(
          chat_id(),
          file(),
          filename :: String.t(),
          caption :: String.t(),
          reply_markup()
        ) :: tg_response()
  defdelegate send_video(chat_id, file, filename, text, kb), to: Sexy.Bot.Api

  @doc "Send an animation (GIF) by file_id or link: `%{chat_id: 123, animation: file_id}`."
  @spec send_animation(params()) :: tg_response()
  defdelegate send_animation(params), to: Sexy.Bot.Api

  @doc """
  Upload an animation as multipart. `file` is the content (binary) or `{:path, path}`; `kb` is the
  reply markup, `%{inline_keyboard: [...]}`.
  """
  @spec send_animation(
          chat_id(),
          file(),
          filename :: String.t(),
          caption :: String.t(),
          reply_markup()
        ) :: tg_response()
  defdelegate send_animation(chat_id, file, filename, text, kb), to: Sexy.Bot.Api

  @doc """
  Send a poll:
  `%{chat_id: 123, question: "Tea?", options: [%{text: "Yes"}, %{text: "No"}]}`.
  """
  @spec send_poll(params()) :: tg_response()
  defdelegate send_poll(params), to: Sexy.Bot.Api

  @doc """
  Send a document as multipart upload.

  ## Parameters

    * `chat_id` — Telegram chat id
    * `file` — file content (binary) or `{:path, path}`
    * `name` — filename shown to the user
    * `text` — caption (HTML)
    * `kb` — reply markup, `%{inline_keyboard: [...]}`
  """
  @spec send_document(
          chat_id(),
          file(),
          filename :: String.t(),
          caption :: String.t(),
          reply_markup()
        ) :: tg_response()
  defdelegate send_document(chat_id, file, name, text, kb), to: Sexy.Bot.Api

  @doc ~S"""
  Send a dice animation. `emoji` is one of Telegram's dice emoji:
  `"🎲"`, `"🎯"`, `"🏀"`, `"⚽"`, `"🎳"`, `"🎰"`.
  """
  @spec send_dice(chat_id(), emoji :: String.t()) :: tg_response()
  defdelegate send_dice(chat_id, emoji), to: Sexy.Bot.Api

  @doc ~S"""
  Show a chat action indicator. `action` is a Telegram action string, e.g.
  `"typing"`, `"upload_photo"`, `"upload_video"`.
  """
  @spec send_chat_action(chat_id(), action :: String.t()) :: tg_response()
  defdelegate send_chat_action(chat_id, action), to: Sexy.Bot.Api

  @doc "Edit the text of a message: `%{chat_id: 123, message_id: 5, text: \"hi\"}`."
  @spec edit_text(params()) :: tg_response()
  defdelegate edit_text(params), to: Sexy.Bot.Api

  @doc "Edit the buttons of a message: `%{chat_id: 123, message_id: 5, reply_markup: kb}`."
  @spec edit_reply_markup(params()) :: tg_response()
  defdelegate edit_reply_markup(params), to: Sexy.Bot.Api

  @doc "Edit the media of a message: `%{chat_id: 123, message_id: 5, media: %{type: \"photo\", media: file_id}}`."
  @spec edit_media(params()) :: tg_response()
  defdelegate edit_media(params), to: Sexy.Bot.Api

  @doc """
  Delete a message. Pass `after: seconds` to delay deletion.

  ## Examples

      Sexy.Bot.delete_message(chat_id, mid)
      Sexy.Bot.delete_message(chat_id, mid, after: 5)

  """
  @spec delete_message(chat_id(), message_id :: integer(), after: number() | nil) ::
          tg_response() | {:ok, pid()}
  defdelegate delete_message(chat_id, message_id, opts \\ []), to: Sexy.Bot.Api

  @doc "Answer a callback query with text and optional alert popup."
  @spec answer_callback(callback_id :: String.t(), text :: String.t(), alert :: boolean()) ::
          tg_response()
  defdelegate answer_callback(callback_id, text, alert), to: Sexy.Bot.Api

  @doc "Answer a callback query with a pre-built map."
  @spec answer_callback(params()) :: tg_response()
  defdelegate answer_callback(obj), to: Sexy.Bot.Api

  @doc "Get bot info (`getMe` API method)."
  @spec get_me() :: tg_response()
  defdelegate get_me(), to: Sexy.Bot.Api

  @doc "Get chat info by chat_id."
  @spec get_chat(chat_id()) :: tg_response()
  defdelegate get_chat(chat_id), to: Sexy.Bot.Api

  @doc "Get chat member info."
  @spec get_chat_member(chat_id(), user_id :: integer()) :: tg_response()
  defdelegate get_chat_member(chat_id, user_id), to: Sexy.Bot.Api

  @doc "Get the highest-resolution profile photo file_id for a user."
  @spec get_user_photo(user_id :: integer()) :: String.t() | nil
  defdelegate get_user_photo(user_id), to: Sexy.Bot.Api

  @doc ~S"""
  Set the menu of commands, as a comma-separated text or as Telegram's own list.

  ## Example

      Sexy.Bot.set_commands("start - Launch bot, help - Show help")
      Sexy.Bot.set_commands([%{command: "start", description: "Launch bot"}])

  For a scope or a language of their own: `request("setMyCommands", %{commands: [...], scope: ...})`.
  """
  @spec set_commands(String.t() | [map()]) :: tg_response()
  defdelegate set_commands(commands), to: Sexy.Bot.Api

  @doc "Delete all bot menu commands."
  @spec delete_commands() :: tg_response()
  defdelegate delete_commands(), to: Sexy.Bot.Api

  @doc "Forward a message: `%{chat_id: 123, from_chat_id: 456, message_id: 5}`."
  @spec forward_message(params()) :: tg_response()
  defdelegate forward_message(params), to: Sexy.Bot.Api

  @doc "Copy a message to another chat."
  @spec copy_message(chat_id(), from_chat_id :: chat_id(), message_id :: integer()) ::
          tg_response()
  defdelegate copy_message(chat_id, from_chat_id, message_id), to: Sexy.Bot.Api

  @doc """
  Call any Telegram Bot API method by name.

  ## Example

      Sexy.Bot.request("sendMessage", %{chat_id: 123, text: "hi"})

  The parameters are a map or JSON. The older order works too: `request(json, "sendMessage")`.

  `:timeout` is how long the call may take, in ms, 15 seconds by default. Telegram may hold a
  message back for 8 seconds and send it then, so with less than 10 some of those that fail
  arrive all the same.
  """
  @spec request(method :: String.t(), params(), timeout: pos_integer()) :: tg_response()
  @spec request(params(), method :: String.t(), timeout: pos_integer()) :: tg_response()
  defdelegate request(method, params, opts \\ []), to: Sexy.Bot.Api

  @doc """
  Upload a file with any method. The file is `{field, content, filename}`, where the content
  is a binary or `{:path, path}`.

  ## Example

      Sexy.Bot.request_multipart("sendVoice", {"voice", {:path, "/tmp/a.ogg"}, "a.ogg"}, %{chat_id: 123})

  `:timeout` is how long it may take, in ms, 20 seconds by default. To that comes a second for
  every 128 KB of the file. For a slower line give more.
  """
  @spec request_multipart(
          method :: String.t(),
          {field :: String.t(), file(), filename :: String.t() | nil},
          params :: map(),
          timeout: pos_integer()
        ) :: tg_response()
  defdelegate request_multipart(method, file, params, opts \\ []), to: Sexy.Bot.Api

  @doc """
  Get a file that somebody has sent, by its `file_id`: `{:ok, content}`.

  ## Options

    * `:max_bytes` — 20 MB by default, the most Telegram gives to a bot. A larger file is
      `{:error, :too_big}`, as a rule before it is fetched
    * `:timeout` — for the whole call, 60 seconds by default. A handler keeps its queue busy
      all that time: fetch large files in a process of your own

  Any other failure is `{:error, answer}` with the usual map: `%{ok: false,
  description: ...}`. The token isn't in it.

  ## Example

      %{document: %{file_id: file_id}} = update.message
      {:ok, content} = Sexy.Bot.download(file_id, max_bytes: 1_000_000)

  A Bot API server of your own (`:api_url`) has to run with `--local`. It doesn't serve files
  but leaves them on its disk, and the bot reads them there: both need the same folder.
  """
  @spec download(file_id :: String.t(), max_bytes: pos_integer(), timeout: pos_integer()) ::
          {:ok, binary()} | {:error, :too_big | tg_response()}
  defdelegate download(file_id, opts \\ []), to: Sexy.Bot.Api

  @doc "Send a Telegram Stars invoice."
  @spec send_invoice(
          chat_id(),
          title :: String.t(),
          description :: String.t(),
          payload :: String.t(),
          currency :: String.t(),
          prices :: [map()]
        ) :: tg_response()
  defdelegate send_invoice(chat_id, title, description, payload, currency, prices),
    to: Sexy.Bot.Api

  @doc """
  Answer a pre-checkout query: approve the payment, or refuse it with words for the buyer.
  Telegram waits 10 seconds.

      Sexy.Bot.answer_pre_checkout(id)
      Sexy.Bot.answer_pre_checkout(id, error: "Sold out")

  An `:error` that is `nil` or empty raises: it must not turn into an approval.
  """
  @spec answer_pre_checkout(pre_checkout_query_id :: String.t(), error: String.t()) ::
          tg_response()
  defdelegate answer_pre_checkout(pre_checkout_query_id, opts \\ []), to: Sexy.Bot.Api

  @doc "Refund a Telegram Stars payment."
  @spec refund_star_payment(user_id :: integer(), charge_id :: String.t()) :: tg_response()
  defdelegate refund_star_payment(user_id, charge_id), to: Sexy.Bot.Api
end
