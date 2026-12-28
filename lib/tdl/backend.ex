defmodule Sexy.TDL.Backend do
  @moduledoc """
  GenServer managing the Erlang Port to the `tdlib_json_cli` binary.

  Handles line-buffering of port output and tells TDLib's answers from the
  proxychains log. Forwards complete JSON lines to `Sexy.TDL.Handler` and
  system/proxy events to the app process.

  Started automatically by `Sexy.TDL.Riser` — not called directly.

  ## Proxy support

  When opened with `proxy: "<path>"`, the binary is wrapped in
  `proxychains4 -f <path>`. The path must exist — a missing file fails the
  session synchronously with `{:port_failed, :proxy_conf_missing}`.

  ## Stopping

  TDLib is asked to close its database and the program to exit, and this process
  waits until it has: about a second, 10 seconds at most. A program that has not
  left by then is killed, with a warning.
  """
  # Longer than the program gets to leave (:leave_within).
  use GenServer, shutdown: 15_000

  alias Sexy.TDL.Registry

  require Logger

  # proxy_log: steps of a proxychains line whose ending hasn't arrived yet
  # leave_within: ms the program gets to close its database and exit
  defstruct [:name, :port, :buffer, proxy_log: "", leave_within: 10_000]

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
  # comes when the database is closed. Quotes inside a message are escaped in JSON,
  # so no text can pass for it.
  @close ~s({"@type":"close"}\n{"@type":"getAuthorizationState"}\n)
  @closed ~s("@type":"authorizationStateClosed")

  # How TDLib ends a log record, right before the newline.
  @color_reset "\e[0m"

  def start_link({name, proxy}) do
    GenServer.start_link(__MODULE__, {name, proxy}, [])
  end

  def init({name, proxy}) do
    # terminate/2 has to run when the session is stopped.
    Process.flag(:trap_exit, true)

    # The registry entry can be gone (session closed mid-restart) — stop
    # cleanly instead of crash-looping the whole Riser.
    case Registry.update(name, backend_pid: self()) do
      true ->
        case open_port(name, proxy) do
          {:ok, port} ->
            Port.command(port, @log_nowhere)
            # One process under both names: proxychains4 is started with exec
            # and turns into the binary itself.
            {:os_pid, os_pid} = Port.info(port, :os_pid)
            Registry.update(name, shell_pid: os_pid, tdlib_pid: os_pid)
            {:ok, %__MODULE__{name: name, buffer: "", port: port}}

          {:error, reason} ->
            # Fail fast: the error surfaces synchronously via Sexy.TDL.open/3.
            {:stop, {:port_failed, reason}}
        end

      false ->
        {:stop, :session_unregistered}
    end
  end

  def handle_call({:transmit, _msg}, _from, %{port: nil} = state) do
    {:reply, {:error, :no_port}, state}
  end

  def handle_call({:transmit, msg}, _from, state) do
    # Port.command, not raw send: writing to a dead port must fail loudly
    # (raw send is silently discarded), so the pair gets restarted.
    Port.command(state.port, msg <> "\n")
    {:reply, :ok, state}
  rescue
    ArgumentError ->
      {:stop, {:port_exited, :closed}, {:error, :no_port}, %{state | port: nil}}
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

  def handle_info({_port, {:exit_status, status}}, state) do
    Logger.warning("#{state.name}: port exited with status #{status}")
    forward_system_event(state.name, :port_exited, status)
    # Stop so the Riser's :one_for_all restarts the Backend/Handler pair with
    # a fresh port — that supervision exists exactly for this failure.
    {:stop, {:port_exited, status}, %{state | port: nil}}
  end

  # The pipe broke, and no exit status came.
  def handle_info({:EXIT, port, reason}, %{port: port} = state) do
    {:stop, {:port_exited, reason}, %{state | port: nil}}
  end

  # Cut off without a word TDLib never closes its database, and goes on holding it
  # for a second: too long for whoever moves the files or opens the session again.
  def terminate(_reason, %{port: port} = state) when is_port(port) do
    unregister(state.name)
    Process.send_after(self(), :leave_timeout, state.leave_within)

    with true <- Port.command(port, @close),
         :closed <- await_closed(port, state.buffer),
         true <- Port.command(port, "exit\n"),
         :exited <- await_exit(port) do
      :ok
    else
      :exited -> :ok
      :timeout -> kill(state)
    end
  rescue
    # The port is closed: the program had exited before us.
    ArgumentError -> :ok
  end

  def terminate(_reason, _state), do: :ok

  # Crash reports print the last message, and a {:transmit, json} carries the
  # request as plain text — 2FA passwords and login codes included. Field-level
  # log redaction can't see inside an encoded string, so the payload is
  # replaced here, before OTP formats the report. Must never raise: a crashing
  # format_status swaps the whole report for a stub.
  # For a handle_call crash OTP passes the bare request as :message (the
  # caller goes separately into the report), so redact/1 sees {:transmit, _}.
  def format_status(%{message: message} = status), do: %{status | message: redact(message)}

  def format_status(status), do: status

  @doc false
  # Placeholder for a transmit payload in anything that may reach a log.
  def redact({:transmit, json}) when is_binary(json),
    do: {:transmit, {:redacted, byte_size(json)}}

  def redact(request), do: request

  # Private

  # From here on transmit/2 answers :no_backend at once, instead of waiting for a
  # process that takes no more requests.
  defp unregister(name) do
    Registry.update_if(name, {:backend_pid, self()}, backend_pid: nil)
  catch
    # The Registry is down, and its table with it.
    :exit, _ -> false
  end

  # What TDLib says while it closes stays here. An app reads "closed" as a session
  # that Telegram has ended, and this one was stopped by the app itself.
  defp await_closed(port, buffer) do
    receive do
      {^port, {:data, {:noeol, part}}} ->
        await_closed(port, buffer <> part)

      {^port, {:data, {:eol, tail}}} ->
        if String.contains?(buffer <> tail, @closed),
          do: :closed,
          else: await_closed(port, "")

      {^port, {:exit_status, _}} ->
        :exited

      {:EXIT, ^port, _} ->
        :exited

      :leave_timeout ->
        :timeout
    end
  end

  # Whatever TDLib still says counts for nothing: it says "closed" twice, once by
  # itself and once in answer to @close.
  defp await_exit(port) do
    receive do
      {^port, {:exit_status, _}} -> :exited
      {:EXIT, ^port, _} -> :exited
      :leave_timeout -> :timeout
    end
  end

  @doc false
  # For close/1: `ref` monitors the Backend of a session that has been stopped. One that
  # had to be killed itself did not get to terminate/2: it hung in a write to a TDLib
  # that no longer reads.
  def gone(ref, name, os_pid) do
    receive do
      {:DOWN, ^ref, :process, _, :killed} when is_integer(os_pid) ->
        Logger.warning("#{name}: TDLib (OS pid #{os_pid}) takes no requests, killing it")
        kill_program(os_pid)

      {:DOWN, ^ref, :process, _, _} ->
        :ok
    end
  end

  # The shell has kill built in: no program is needed that a small image may lack.
  defp kill_program(os_pid),
    do: System.cmd("/bin/sh", ["-c", "kill -9 #{os_pid}"], stderr_to_stdout: true)

  # Closing the pipe is not enough: TDLib stuck in a connect to a silent proxy goes on
  # and holds its database. The pid is its own as long as the port is open.
  defp kill(%{port: port} = state) do
    with {:os_pid, os_pid} <- Port.info(port, :os_pid) do
      Logger.warning(
        "#{state.name}: TDLib (OS pid #{os_pid}) did not close within #{state.leave_within} ms, " <>
          "killing it"
      )

      kill_program(os_pid)
      Process.send_after(self(), :leave_timeout, 1_000)

      if await_exit(port) == :timeout,
        do: Logger.error("#{state.name}: TDLib (OS pid #{os_pid}) is still there")
    end

    :ok
  end

  defp open_port(name, proxy) do
    # Pure lookup (config → env → cache) — this runs on every Riser restart,
    # so it must never touch the network; download happens at Sexy.TDL start.
    binary = Sexy.TDL.Binary.resolve!()

    try do
      cond do
        proxy == false ->
          {:ok, Port.open({:spawn_executable, binary}, @port_opts ++ [args: [@log_level]])}

        is_binary(proxy) and File.exists?(proxy) ->
          # exec: the shell replaces itself with proxychains4, so the port's
          # os_pid is the real process (no orphaned shell left on teardown).
          # quoted: the auto-resolved cache path may contain spaces
          cmd = "exec proxychains4 -f '#{proxy}' '#{binary}' #{@log_level}"

          {:ok,
           Port.open({:spawn_executable, "/bin/sh"}, @port_opts_proxy ++ [args: ["-c", cmd]])}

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
        handle_answer(json, rest, state.name)
        # The newline came with the answer: a proxychains line is still open.
        if record == "", do: state, else: handle_line(record, state)

      # What an answer left of the record it landed in.
      line == @color_reset ->
        state

      proxy_ending?(rest) or (rest == "" and state.proxy_log != "") ->
        forward_proxy_event(state.name, state.proxy_log <> rest)
        %{state | proxy_log: ""}

      proxy_line?(rest) ->
        forward_proxy_event(state.name, rest)
        state

      true ->
        handle_tdlib_line(rest, state.name)
        state
    end
  end

  defp handle_answer(json, "", name), do: json |> strip_ansi() |> handle_tdlib_line(name)

  # An answer brings its own newline. If the line ends with the color reset of
  # the record in front, this JSON is quoted in the record's text, or torn by the
  # record, or parted by it from its newline (the program flushes them apart if
  # it reads a request at that moment). They look the same, so the reset stays
  # in. No JSON of TDLib's has a raw ESC: the Handler rejects it, aloud.
  defp handle_answer(json, record_text, name) do
    handle_tdlib_line(record_text, name)

    if String.ends_with?(json, @color_reset),
      do: handle_tdlib_line(json, name),
      else: handle_answer(json, "", name)
  end

  # Splits a raw line into {log text, JSON, log record behind the JSON}, each may
  # be empty.
  defp split_line(line) do
    case json_start(line) do
      {start, _} ->
        <<log::binary-size(start), json::binary>> = line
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

  defp handle_tdlib_line(text, name) do
    handler_pid = Registry.get(name, :handler_pid)

    cond do
      json_line?(text) and handler_pid ->
        send(handler_pid, {:backend, text})

      json_line?(text) ->
        Logger.warning("#{name}: incoming message but no handler registered")

      true ->
        Logger.debug("#{name}: TDLib: #{text}")
    end
  end

  # System/proxy events go straight to the app process: the Handler added
  # nothing for them, and during restarts its registry pid can be stale.
  defp forward_proxy_event(name, line) do
    text = line |> String.replace_prefix("[proxychains]", "") |> String.trim()
    Registry.send_to_app(name, {:proxy_event, text})
  end

  defp forward_system_event(name, type, details),
    do: Registry.send_to_app(name, {:system_event, type, details})

  defp strip_ansi(text), do: Regex.replace(~r/\e\[[0-9;]*m/, text, "")

  defp json_line?(text), do: text |> String.trim_leading() |> String.starts_with?("{")
end
