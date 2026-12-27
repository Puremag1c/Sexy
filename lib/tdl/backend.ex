defmodule Sexy.TDL.Backend do
  @moduledoc """
  GenServer managing the Erlang Port to the `tdlib_json_cli` binary.

  Handles line-buffering of port output, ANSI stripping, and error parsing.
  Forwards complete JSON lines to `Sexy.TDL.Handler` and system/proxy events
  to the app process.

  Started automatically by `Sexy.TDL.Riser` — not called directly.

  ## Proxy support

  When opened with `proxy: "<path>"`, the binary is wrapped in
  `proxychains4 -f <path>`. The path must exist — a missing file fails the
  session synchronously with `{:port_failed, :proxy_conf_missing}`.
  """
  use GenServer

  alias Sexy.TDL.Registry

  require Logger

  # proxy_log: steps of a proxychains line whose ending hasn't arrived yet
  defstruct [:name, :port, :buffer, proxy_log: ""]

  # {:line, 512}, not bare :line: bare :line works at runtime (same 512-byte
  # chunks) but is outside OTP's open_port spec, so dialyzer concluded
  # Port.open/2 never succeeds and flagged the whole {:ok, port} branch as dead.
  # Longer lines arrive as :noeol chunks and are reassembled in handle_info/2.
  @port_opts_proxy [:binary, {:line, 512}, :exit_status, :use_stdio, :stderr_to_stdout, :hide]
  # :exit_status is essential: without it the death of the external binary is
  # completely invisible and the session silently zombies.
  @port_opts [:binary, {:line, 512}, :exit_status, :stderr_to_stdout]

  # TDLib's log level, 2 = warnings: the line with the reason of a ban is one of
  # them. Given at launch, not as a `verbose 2` command later on: until the
  # command arrives TDLib logs everything into the pipe its first answers share,
  # and the command's acknowledgement, printed by a second thread, can tear the
  # answer next to it.
  @log_level "2"

  # How TDLib ends a log record, right before the newline.
  @color_reset "\e[0m"

  def start_link({name, proxy}) do
    GenServer.start_link(__MODULE__, {name, proxy}, [])
  end

  def init({name, proxy}) do
    # The registry entry can be gone (session closed mid-restart) — stop
    # cleanly instead of crash-looping the whole Riser.
    case Registry.update(name, backend_pid: self()) do
      true ->
        case open_port(name, proxy) do
          {:ok, port} ->
            {:os_pid, shell_pid} = Port.info(port, :os_pid)
            Registry.update(name, shell_pid: shell_pid, tdlib_pid: tdlib_pid(shell_pid))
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

  # At level 0 TDLib logs no errors, and those that come only in its log, the
  # reason of a ban among them, would be gone without a sign.
  def handle_call({:transmit, "verbose 0"}, _from, state) do
    Logger.warning(
      "#{state.name}: `verbose 0` ignored: the reason of a ban is read from TDLib's error log"
    )

    {:reply, :ok, state}
  end

  def handle_call({:transmit, msg}, _from, state) do
    # Port.command, not raw send: writing to a dead port must fail loudly
    # (raw send is silently discarded), so the pair gets restarted.
    Port.command(state.port, msg <> "\n")
    {:reply, :ok, state}
  rescue
    ArgumentError -> {:stop, {:port_exited, :closed}, {:error, :no_port}, state}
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

  def terminate(_reason, %{port: port}) when is_port(port) do
    Port.close(port)
  rescue
    # The port may already be closed (e.g. we are stopping because it died)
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

  # With exec in the command both pids coincide; without a proxy the port
  # spawns the binary directly — also coincides. pgrep stays for the case
  # exec is ever dropped: the shell's child would then be the tdlib process.
  defp tdlib_pid(shell_pid) do
    case System.cmd("pgrep", ["-P", Integer.to_string(shell_pid)], stderr_to_stdout: true) do
      {out, 0} -> out |> String.split() |> List.first() |> String.to_integer()
      _ -> shell_pid
    end
  end

  # The port's single pipe has up to three writers: TDLib's answers, TDLib's log
  # and the proxychains log. Both logs print a line in pieces, so an answer
  # printed meanwhile ends up inside it:
  #
  #   * proxychains prints a connection in steps ("[proxychains] Strict chain
  #     ...  <proxy> ", " ...  <target> ", " ...  OK\n") and waits for the
  #     network in between. Cut the steps off and hold them until their own
  #     ending.
  #   * TDLib prints a log record as color, text, color reset, newline. Cut the
  #     answer and the record apart, whichever comes first.
  #
  # The rest is a line in its own right, whether JSON or a TDLib error.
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
    error = parse_tdlib_error(text)

    cond do
      json_line?(text) and handler_pid ->
        send(handler_pid, {:backend, text})

      json_line?(text) ->
        Logger.warning("#{name}: incoming message but no handler registered")

      internal_noise?(text, error) ->
        Logger.debug("#{name}: TDLib internal: #{text}")

      error != :no_error and handler_pid ->
        # Real API/auth errors (CHAT_WRITE_FORBIDDEN, method FLOOD_WAIT, the reason
        # of a ban…): deliver to the pipeline. The consumer logs and decides.
        send(handler_pid, {:backend, Jason.encode!(error)})
        # The whole line: the text around an error names the request that met it.
        Logger.debug("#{name}: TDLib error forwarded: #{text}")

      true ->
        Logger.debug("#{name}: TDLib: #{text}")
    end
  end

  # System/proxy events go straight to the app process: the Handler added
  # nothing for them, and during restarts its registry pid can be stale.
  defp forward_proxy_event(name, line) do
    text = line |> String.replace_prefix("[proxychains]", "") |> String.trim()
    app_pid = Registry.get(name, :app_pid)
    if is_pid(app_pid), do: send(app_pid, {:proxy_event, text})
  end

  defp forward_system_event(name, type, details) do
    app_pid = Registry.get(name, :app_pid)
    if is_pid(app_pid), do: send(app_pid, {:system_event, type, details})
  end

  defp strip_ansi(text), do: Regex.replace(~r/\e\[[0-9;]*m/, text, "")

  defp json_line?(text), do: text |> String.trim_leading() |> String.starts_with?("{")

  # tdlib retries these itself (ping timeout code 0, FLOOD_WAIT on
  # Connect::TCP → DcId) — the app can't act on them, so never forward or
  # warn. Surfacing them as errors floods the log and the pipeline when
  # the direct-connection IP is throttled by Telegram. critical_error?
  # is the escape hatch: a freeze/ban is delivered even if it somehow
  # rides a line with transport framing.
  defp internal_noise?(text, error),
    do: (match?(%{code: 0}, error) or connection_noise?(text)) and not critical_error?(text)

  # tdlib's connection/transport layer logs its own retries as "errors" (e.g.
  # FLOOD_WAIT on Connect::TCP → DcId). They carry transport framing that real
  # API/auth errors never do, so match on it to keep the noise out of the app.
  defp connection_noise?(text),
    do: String.contains?(text, "Connect::") or String.contains?(text, "DcId{")

  # Account-state errors the consumer pipeline must always act on (freeze/ban):
  # never suppressed as noise, even if the line also carries transport framing.
  defp critical_error?(text),
    do: String.contains?(text, ["FROZEN", "BANNED", "DEACTIVATED"])

  # Formats are TDLib's, down to the spaces. Whatever follows an error in the line
  # is not part of it: apps compare the text exactly. Both need the raw tab that
  # ends a record's header. In JSON it is escaped, so what is left of a torn
  # answer can't pass a stranger's message off as an error.

  # "[Error : 403 : CHAT_WRITE_FORBIDDEN]" (tdutils/td/utils/Status.h)
  defp parse_tdlib_error(text) do
    case Regex.run(~r/\t.*?\[Error : (\d+) : ([^\]]+)/, text) do
      [_, code, reason] -> tdlib_error(String.to_integer(code), reason)
      nil -> parse_lost_authorization(text)
    end
  end

  # "Lost authorization because of USER_DEACTIVATED_BAN" (AuthManager.cpp): Telegram
  # ended the session. The app sees a plain logout, and unless a request of its own
  # was refused with this 401, the reason is only here.
  defp parse_lost_authorization(text) do
    case Regex.run(~r/\tLost authorization because of ([\w ]+)/, text) do
      [_, reason] -> tdlib_error(401, reason)
      nil -> :no_error
    end
  end

  defp tdlib_error(code, reason),
    do: %{"@type": "error", code: code, message: String.trim(reason)}
end
