defmodule Sexy.TDL.Backend do
  @moduledoc """
  GenServer that owns the Erlang Port to the `tdlib_json_cli` binary.

  Handles line-buffering of port output and tells TDLib's answers from the
  proxychains log. All that the app is to hear goes to `Sexy.TDL.Handler`, in the order
  in which it happened: complete JSON lines, proxy events, the end of the program.

  Requests don't pass through here. `Sexy.TDL.transmit/2` writes into the port itself.

  Started automatically by `Sexy.TDL.Riser` — not called directly.

  ## Proxy support

  When opened with `proxy: "<path>"`, the binary is wrapped in
  `proxychains4 -f <path>`. The path must exist — a missing file fails the
  session synchronously with `{:port_failed, :proxy_conf_missing}`.

  ## Stopping

  TDLib is asked to close its database and the program to exit, and this process
  waits until it has: about a second, 10 seconds at most. A program that has not
  left by then is killed, with a warning.

  TDLib says each thing once. So whether the session is closed, is started again or its
  program has died: what TDLib has said until then goes to the app first.
  """
  # The wait has an end of its own: :leave_within, then the kill. A limit of the supervisor's
  # would include the time for what is still in the queue here. Past it the last lines are lost,
  # and a program that hangs stays.
  @doc false
  use GenServer, shutdown: :infinity

  alias Sexy.TDL.{Handler, Registry}

  require Logger

  # handler: of this session, by its pid. Under the name there may be another one, if this
  #   process outlives its supervisor
  # proxy_log: steps of a proxychains line whose ending hasn't arrived yet
  # status: the program has ended with it, and the port is about to
  # leave_within: ms the program gets to close its database, and then to exit
  # leaving: how far it is with that, :closing, :exiting or :killed
  # unsaid: what it is still to be told, once there is room in the pipe
  # words: what the program has said before TDLib's first answer, nil after that. If it ends so,
  #   they are the reason why it can't start: a library that is missing, for example
  defstruct [
    :name,
    :handler,
    :port,
    :status,
    :leaving,
    :unsaid,
    buffer: "",
    proxy_log: "",
    words: "",
    leave_within: 10_000
  ]

  # {:line, 512}, not bare :line: bare :line works at runtime (same 512-byte
  # chunks) but is outside OTP's open_port spec, so dialyzer concluded
  # Port.open/2 never succeeds and flagged the whole {:ok, port} branch as dead.
  # Longer lines arrive as :noeol chunks and are reassembled in handle_info/2.
  @port_opts_proxy [:binary, {:line, 512}, :exit_status, :use_stdio, :stderr_to_stdout, :hide]
  # :exit_status is essential: without it the death of the external binary is
  # completely invisible and the session silently zombies.
  @port_opts [:binary, {:line, 512}, :exit_status, :stderr_to_stdout]

  # TDLib's log level at launch, 0 = off. The log quotes strangers' texts as they
  # came, newlines included: in the pipe that TDLib's answers use, a line of such a
  # text would pass for an answer, "session closed" for one.
  @log_level "0"

  # The app may turn the level up. Until it names a file as well, the log goes
  # nowhere: TDLib's own default is the pipe. The Handler takes the answer.
  @log_nowhere ~s({"@type":"setLogStream","log_stream":{"@type":"logStreamEmpty"},"@extra":"sexy_log"}\n)

  # A TDLib that has closed by itself (after a logout) answers "close" with a mere
  # "ok". Asked for its state it says "closed" at once; otherwise the news of it
  # comes when the database is closed.
  @close ~s({"@type":"close","@extra":"sexy_close"}\n) <>
           ~s({"@type":"getAuthorizationState","@extra":"sexy_close"}\n)

  # Quotes inside a message are escaped in JSON, so no text can pass for one of these.
  @closing ~s("@type":"authorizationStateClosing")
  @closed ~s("@type":"authorizationStateClosed")
  @news ~s("@type":"updateAuthorizationState")
  @to_close ~s("@extra":"sexy_close")
  @to_login ~s("@extra":"sexy_login")

  # How TDLib ends a log record, right before the newline.
  @color_reset "\e[0m"

  # TDLib can say a lot at once, after a login for example, and with the queue on the heap
  # every garbage collection goes through all of it.
  @doc false
  def start_link({name, proxy}) do
    GenServer.start_link(__MODULE__, {name, proxy}, spawn_opt: [message_queue_data: :off_heap])
  end

  @doc false
  def init({name, proxy}) do
    # terminate/2 has to run when the session is stopped.
    Process.flag(:trap_exit, true)

    with %{closing: false} = entry <- Registry.get(name),
         {:ok, port, os_pid} <- open_port(name, proxy),
         write(port, @log_nowhere),
         # One process under both names: proxychains4 is started with exec
         # and turns into the binary itself.
         pids = [backend_pid: self(), shell_pid: os_pid, tdlib_pid: os_pid],
         true <- Registry.update(name, [port: port] ++ pids) do
      state = %__MODULE__{name: name, handler: entry.handler_pid, port: port}
      # It has had a program before. The app hears that ahead of all that this one says, and
      # before the children start: a receiver among them has its own init/1 for news.
      if entry.tdlib_pid,
        do: :ok = Handler.tell(entry.handler_pid, {:system_event, :restarted, nil})

      {:ok, state}
    else
      # Fail fast: the error surfaces synchronously via Sexy.TDL.open/3.
      {:error, reason} -> {:stop, {:port_failed, reason}}
      # Its program isn't started again: Sexy.TDL.close/1 is about to stop the session.
      %{closing: true} -> {:stop, {:shutdown, :closed}}
      # The registry entry can be gone — stop cleanly instead of crash-looping the whole Riser.
      _ -> {:stop, :session_unregistered}
    end
  end

  @doc false
  # Any process may write into a port, and the lines of two don't mix. `:full` if TDLib
  # hasn't read what it was sent before, `false` if the port is dead: then nothing was
  # written. Without :nosuspend a TDLib that reads no more would hold the writer for good.
  def write(port, line) do
    Port.command(port, line, [:nosuspend]) || :full
  rescue
    # Here and not further up: the stacktrace has the line, and that may be a password.
    ArgumentError -> false
  end

  def handle_info({_from, {:data, data}}, state) do
    case data do
      {:eol, tail} ->
        {:noreply, handle_line(state.buffer <> tail, %{state | buffer: ""})}

      {:noeol, part} ->
        {:noreply, %{state | buffer: state.buffer <> part}}

      _ ->
        Logger.warning("#{state.name}: unexpected port data: #{inspect(data)}")
        {:noreply, state}
    end
  end

  # Not the end yet: if its last line has no newline, that comes behind this.
  def handle_info({port, {:exit_status, status}}, %{port: port} = state),
    do: {:noreply, %{state | status: status}}

  # A write that fails ends the port at once, and no exit status comes.
  def handle_info({:EXIT, port, reason}, %{port: port} = state),
    do: port_exited(state.status || reason, state)

  def handle_info(msg, state) do
    Logger.debug("Sexy.TDL.Backend ignored message: #{inspect(msg)}")
    {:noreply, state}
  end

  # Cut off without a word TDLib never closes its database, and goes on holding it
  # for a second: too long for whoever moves the files or opens the session again.
  def terminate(_reason, state) do
    if state.port do
      unregister(state.name)
      last_line(leave(state, :closing, @close, state.leave_within))
    end

    # The Handler is stopped next, by another process, whose order might overtake the last
    # lines. Once it is asked whether it lives, it has them: is_process_alive/1.
    unless Process.alive?(state.handler),
      do: Logger.warning("#{state.name}: TDLib's last events are lost, their Handler is gone")
  end

  # Crash reports print the last message and the state, and both hold what people write.
  # Must never raise: a crashing format_status swaps the whole report for a stub.
  @doc false
  def format_status(status) do
    Map.new(status, fn
      {:message, {port, {:data, {ending, text}}}} when is_binary(text) ->
        {:message, {port, {:data, {ending, byte_size(text)}}}}

      {:state, %__MODULE__{} = state} ->
        {:state,
         %{state | buffer: byte_size(state.buffer), proxy_log: byte_size(state.proxy_log)}}

      other ->
        other
    end)
  end

  # Private

  # The app hears of the end behind all that the program has said.
  defp port_exited(status, state) do
    Logger.warning("#{state.name}: port exited with status #{inspect(status)}")
    unregister(state.name)
    state = last_line(state)
    if state.words, do: not_started(state.name, state.words)
    tell(state, {:system_event, :port_exited, status})
    # Stop so the Riser's :one_for_all restarts the Backend/Handler pair with
    # a fresh port — that supervision exists exactly for this failure.
    {:stop, {:port_exited, status}, %{state | port: nil}}
  end

  defp tell(state, event), do: send(state.handler, {:event, event})

  # From here on transmit/2 answers :no_backend. Who has looked up the port before may still
  # write behind "close", and TDLib answers that as well, for as long as it reads.
  defp unregister(name),
    do: Registry.update_if(name, {:backend_pid, self()}, backend_pid: nil, port: nil)

  # The next step of the way out, and the ms it may take. This process may be so far behind
  # that the limit of the step before is in its queue already: that one doesn't count any more.
  defp leave(state, leaving, unsaid, ms) do
    Process.send_after(self(), {:too_late, leaving}, ms)
    leave(%{state | leaving: leaving, unsaid: unsaid})
  end

  # Until the program is gone TDLib goes on as ever, and so does what the app gets: new
  # messages, answers to its last requests.
  defp leave(%{port: port, unsaid: unsaid, leaving: leaving} = state) do
    state = if unsaid && write(port, unsaid) != :full, do: %{state | unsaid: nil}, else: state

    receive do
      {^port, {:data, {:noeol, part}}} ->
        leave(%{state | buffer: state.buffer <> part})

      {^port, {:data, {:eol, tail}}} ->
        line = state.buffer <> tail
        state = handle_line(line, %{state | buffer: ""})

        # TDLib says so twice, by itself and in answer to @close.
        if leaving == :closing and closed?(line),
          do: leave(state, :exiting, "exit\n", state.leave_within),
          else: leave(state)

      {^port, {:exit_status, status}} ->
        leave(%{state | status: status})

      # Behind its last words, also if it was gone before.
      {:EXIT, ^port, reason} ->
        if leaving == :closing do
          Logger.warning(
            "#{state.name}: TDLib ended with status #{inspect(state.status || reason)} " <>
              "before it had closed its database"
          )
        end

        state

      {:too_late, ^leaving} ->
        kill(state)
    after
      # Nothing says when a full pipe has room again.
      if(state.unsaid, do: 5, else: :infinity) -> leave(state)
    end
  end

  # Not the answer to an app that asks for the state: others may stand behind that.
  defp closed?(line),
    do: String.contains?(line, @closed) and String.contains?(line, [@news, @to_close])

  # An app reads "closing" as a session that Telegram has ended, and this one is stopped by
  # the app itself, or is started again.
  defp not_for_the_app?(json) do
    String.contains?(json, [@to_close, @to_login]) or
      (String.contains?(json, @news) and String.contains?(json, [@closing, @closed]))
  end

  # The end of the program may have cut it, or only its newline.
  defp last_line(%{buffer: ""} = state), do: state
  defp last_line(state), do: handle_line(state.buffer, %{state | buffer: ""})

  # Closing the pipe is not enough: TDLib stuck in a connect to a silent proxy goes on
  # and holds its database. The pid is its own as long as the port is open.
  defp kill(%{name: name, port: port, leaving: leaving} = state) do
    case Port.info(port, :os_pid) do
      {:os_pid, os_pid} when leaving == :killed ->
        Logger.error("#{name}: TDLib (OS pid #{os_pid}) is still there")
        state

      {:os_pid, os_pid} ->
        Logger.warning(
          "#{name}: TDLib (OS pid #{os_pid}) did not close within #{state.leave_within} ms, " <>
            "killing it"
        )

        # The shell has kill built in: no program is needed that a small image may lack.
        System.cmd("/bin/sh", ["-c", "kill -9 #{os_pid}"], stderr_to_stdout: true)
        leave(state, :killed, nil, 1_000)

      # It has gone this moment, and the news of it is on its way.
      nil ->
        leave(state)
    end
  end

  defp open_port(name, proxy) do
    binary = Sexy.TDL.Binary.resolve!()

    try do
      cond do
        proxy == false ->
          port = Port.open({:spawn_executable, binary}, @port_opts ++ [args: [@log_level]])
          opened(port, name)

        is_binary(proxy) and File.exists?(proxy) ->
          # exec: the shell replaces itself with proxychains4, so the port's
          # os_pid is the real process (no orphaned shell left on teardown).
          # The paths are its arguments, not a part of what it runs: they may hold anything.
          args = ["-c", ~s(exec proxychains4 -f "$1" "$2" #{@log_level}), "sh", proxy, binary]
          port = Port.open({:spawn_executable, "/bin/sh"}, @port_opts_proxy ++ [args: args])
          opened(port, name)

        is_binary(proxy) ->
          Logger.error("#{name}: proxy.conf not found: #{proxy}")
          {:error, :proxy_conf_missing}

        true ->
          {:error, {:bad_proxy_option, proxy}}
      end
    rescue
      e ->
        Logger.error("#{name}: unable to start port: #{inspect(e)}")
        {:error, e}
    end
  end

  defp opened(port, name) do
    case Port.info(port, :os_pid) do
      {:os_pid, os_pid} ->
        {:ok, port, os_pid}

      # It has ended before we could look.
      nil ->
        not_started(name, all_said(port))
        {:error, :exited}
    end
  end

  defp all_said(port) do
    receive do
      {^port, {:data, {_ending, text}}} -> text <> "\n" <> all_said(port)
    after
      0 -> ""
    end
  end

  # A program that is made for another system says nothing, and neither does the system.
  defp not_started(name, words) do
    reason = with "" <- words |> strip_ansi() |> String.trim(), do: "it ended without a word"

    Logger.error(
      "#{name}: TDLib didn't start: #{reason}. The program: #{Sexy.TDL.Binary.resolve!()}. " <>
        "If Sexy has made it, the TDLib that it was made with has to be on this machine too. " <>
        "After an update of TDLib: mix deps.compile sexy --force, once for each MIX_ENV"
    )
  end

  # The port's single pipe has two writers, TDLib's answers and the proxychains
  # log, and a third one, TDLib's log, if the app sends it here (logStreamDefault).
  # Both logs print a line in pieces, so an answer printed meanwhile ends up
  # inside it:
  #
  #   * proxychains prints a connection in steps ("[proxychains] Strict chain
  #     ...  <proxy> ", " ...  <target> ", " ...  OK\n") and waits for the
  #     network in between. Cut the steps off and hold them until their own
  #     ending.
  #   * TDLib prints a log record as color, text, color reset, newline. Cut the
  #     answer and the record apart, whichever comes first.
  #
  # The rest is a line in its own right, whether JSON or a record of TDLib's log.
  defp handle_line(line, state) do
    {log, json, record} = split_line(line)
    steps = proxy_steps(log)
    rest = String.replace_prefix(log, steps, "")
    state = %{state | proxy_log: state.proxy_log <> steps}

    cond do
      json != "" ->
        state = %{state | words: nil}
        handle_answer(json, rest, state)
        # The newline came with the answer: a proxychains line is still open.
        if record == "", do: state, else: handle_line(record, state)

      # What an answer left of the record it landed in.
      line == @color_reset ->
        state

      proxy_ending?(rest) or (rest == "" and state.proxy_log != "") ->
        forward_proxy_event(state.proxy_log <> rest, state)
        %{state | proxy_log: ""}

      proxy_line?(rest) ->
        forward_proxy_event(rest, state)
        state

      true ->
        handle_tdlib_line(rest, state)
        %{state | words: with_words(state.words, rest)}
    end
  end

  # The first of them, the loader may have a line for each library.
  defp with_words(words, text) when is_binary(words) and byte_size(words) < 1_000,
    do: words <> text <> "\n"

  defp with_words(words, _text), do: words

  defp handle_answer(json, "", state), do: json |> strip_ansi() |> handle_tdlib_line(state)

  # An answer brings its own newline. If the line ends with the color reset of
  # the record in front, this JSON is quoted in the record's text, or torn by the
  # record, or parted by it from its newline (the program flushes them apart if
  # it reads a request at that moment). They look the same, so the reset stays
  # in. No JSON of TDLib's has a raw ESC: the Handler rejects it, aloud.
  defp handle_answer(json, record_text, state) do
    handle_tdlib_line(record_text, state)

    if String.ends_with?(json, @color_reset),
      do: handle_tdlib_line(json, state),
      else: handle_answer(json, "", state)
  end

  # Splits a raw line into {log text, JSON, log record behind the JSON}, each may
  # be empty.
  defp split_line(line) do
    case json_start(line) do
      {start, _} ->
        {log, json} = :erlang.split_binary(line, start)
        # A record starts with "[ 1][t 4][time][file:line]" and a tab. The tab is
        # raw, while in JSON TDLib escapes it, so a message can't fake a record.
        [json | record] = String.split(json, ~r/(?=\[ \d\]\[t[^\t"]*\t)/, parts: 2)
        {strip_ansi(log), json, Enum.join(record)}

      :nomatch ->
        {strip_ansi(line), "", ""}
    end
  end

  defp json_start("{" <> _), do: {0, 1}
  defp json_start(line), do: :binary.match(line, [~s({"@type":), ~s({"@cli":)])

  # Formats are proxychains-ng's (core.c, same in 4.11-4.17). A step always
  # carries host:port and a trailing space, an ending never does.
  defp proxy_steps(line) do
    [steps] = Regex.run(~r/^(?:(?:\[proxychains\] [\w ]+ chain )? \.\.\.  \S+:\S+ )*/, line)
    steps
  end

  defp proxy_ending?(text), do: String.starts_with?(text, [" ...  ", "<--"])

  defp proxy_line?(text),
    do:
      String.starts_with?(text, "[proxychains]") or
        text == "error: no valid proxy found in config"

  defp handle_tdlib_line(text, state) do
    cond do
      not json_line?(text) -> Logger.debug("#{state.name}: TDLib: #{text}")
      state.leaving && not_for_the_app?(text) -> :ok
      true -> send(state.handler, {:backend, text})
    end
  end

  defp forward_proxy_event(line, state) do
    text = line |> String.replace_prefix("[proxychains]", "") |> String.trim()
    tell(state, {:proxy_event, text})
  end

  defp strip_ansi(text), do: Regex.replace(~r/\e\[[0-9;]*m/, text, "")

  defp json_line?(text), do: text |> String.trim_leading() |> String.starts_with?("{")
end
