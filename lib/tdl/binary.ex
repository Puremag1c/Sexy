defmodule Sexy.TDL.Binary do
  @moduledoc """
  Finds the program `tdlib_json_cli` that `Sexy.TDL` runs, or downloads it.

  The first of these counts:

  1. `config :sexy, :tdlib_binary`, the path of a program of yours.
  2. The environment variable `SEXY_TDLIB_PATH`, the same for where a config is no good place.
  3. Sexy's own, in the cache of the user:
     `<user cache>/sexy/tdlib_json_cli-<tdlib version>-<target>-<sha256, 12 digits>`.

  Is 1 or 2 given, nothing else is tried: with a path that leads to no program `Sexy.TDL`
  doesn't start. Otherwise `ensure_installed/0`, which runs at each start of `Sexy.TDL` and in
  `mix sexy.tdl.install`, compares the file in the cache with the checksum in
  `priv/tdlib/manifest.json`, and downloads it from the release named there if it is missing
  or damaged. The download goes through the proxy in `HTTPS_PROXY`, if that is set.

  There is a program for Linux with glibc 2.35 or newer (x64 and arm64) and for macOS on
  Apple silicon. For Alpine, an Intel Mac or Windows compile
  [tdlib-json-cli](https://github.com/Puremag1c/tdlib-json-cli) with the TDLib commit that the
  manifest names, and give the path.
  """

  require Logger

  # For the whole of its 50 MB: a line with 1 Mbit/s needs seven minutes.
  @download_timeout 600_000

  @bring_it_along "Bring the program along instead: put it in place with " <>
                    "`mix sexy.tdl.install --to PATH` and name PATH in SEXY_TDLIB_PATH"

  @doc "Path to the binary. Pure lookup, raises with instructions when absent."
  @spec resolve!() :: String.t()
  def resolve! do
    override() || cached() ||
      raise """
      tdlib_json_cli binary not found for this machine.

      Run `mix sexy.tdl.install` (or let Sexy.TDL download it at startup),
      or point config :sexy, :tdlib_binary at your own build.
      """
  end

  @doc """
  Is the binary there? Pure lookup like `resolve!/0`, for a status page for
  example. A configured path is checked too: `:error` if it leads to no program.
  """
  @spec find() :: {:ok, String.t()} | :error
  def find do
    path = override() || cached()
    if path && program?(path), do: {:ok, path}, else: :error
  end

  @doc """
  See to it that there is a program to run: checks the one there is, downloads the pinned one
  if there is none.
  """
  @spec ensure_installed() :: :ok | {:error, String.t()}
  def ensure_installed do
    case override() do
      nil ->
        with {:ok, _url, sha256} <- pinned(), {:ok, path} <- cache_path(sha256), do: put(path)

      path ->
        if program?(path), do: :ok, else: {:error, no_program(path)}
    end
  end

  @doc false
  # For mix sexy.tdl.install --to. The config doesn't count: it may name this very path.
  def put(path) do
    with {:ok, url, sha256} <- pinned() do
      cond do
        intact?(path, sha256) ->
          :ok

        here = Enum.find(here_already(sha256), &intact?(&1, sha256)) ->
          put(path, sha256, &File.cp(here, &1))

        true ->
          put(path, sha256, &fetch(url, &1))
      end
    end
  end

  @doc ~S(Release target for this machine, e.g. "linux-x64" or "macos-arm64".)
  @spec target() :: String.t()
  def target do
    arch_parts =
      :erlang.system_info(:system_architecture) |> List.to_string() |> String.split("-")

    arch = hd(arch_parts)
    abi = List.last(arch_parts)
    wordsize = :erlang.system_info(:wordsize) * 8

    case {:os.type(), arch, abi, wordsize} do
      {{:unix, :darwin}, a, _abi, 64} when a in ~w(arm aarch64) -> "macos-arm64"
      {{:unix, :darwin}, "x86_64", _abi, 64} -> "macos-x64"
      {{:unix, :linux}, "aarch64", "musl", 64} -> "linux-arm64-musl"
      {{:unix, :linux}, "aarch64", _abi, 64} -> "linux-arm64"
      {{:unix, :linux}, a, "musl", 64} when a in ~w(x86_64 amd64) -> "linux-x64-musl"
      {{:unix, :linux}, a, _abi, 64} when a in ~w(x86_64 amd64) -> "linux-x64"
      {{:win32, _}, _a, _abi, 64} -> "windows-x64"
      other -> raise "unsupported platform for tdlib_json_cli auto-detection: #{inspect(other)}"
    end
  end

  @doc "The pinned-release manifest shipped with the package."
  @spec manifest() :: map()
  def manifest do
    Application.app_dir(:sexy, "priv/tdlib/manifest.json")
    |> File.read!()
    |> Jason.decode!()
  end

  # Private

  defp override,
    do: Application.get_env(:sexy, :tdlib_binary) || System.get_env("SEXY_TDLIB_PATH")

  defp program?(path) do
    case File.stat(path) do
      {:ok, %{type: :regular, mode: mode}} -> Bitwise.band(mode, 0o111) != 0
      _ -> false
    end
  end

  defp no_program(path) do
    "#{path} is no program that can be run. This path comes from config :sexy, :tdlib_binary " <>
      "or from SEXY_TDLIB_PATH, and without them Sexy downloads the program itself"
  end

  defp pinned do
    manifest = manifest()

    case manifest["targets"][target()] do
      %{"asset" => asset, "sha256" => sha256} ->
        {:ok, manifest["release_url"] <> "/" <> asset, sha256}

      nil ->
        available = manifest["targets"] |> Map.keys() |> Enum.join(", ")

        {:error,
         "no prebuilt tdlib_json_cli for target #{target()} " <>
           "(available: #{available}); set config :sexy, :tdlib_binary to your own build"}
    end
  end

  defp cached do
    with {:ok, _url, sha256} <- pinned(),
         {:ok, path} <- cache_path(sha256),
         true <- File.exists?(path) do
      path
    else
      _ -> nil
    end
  end

  # The checksum is in the name because the version is not enough: TDLib goes through
  # many builds with the same one, and the types of a Sexy release fit only its own.
  defp cache_path(sha256) do
    with {:ok, path} <- name_before_0_14(),
         do: {:ok, path <> "-" <> String.slice(sha256, 0, 12)}
  end

  defp name_before_0_14 do
    dir = :filename.basedir(:user_cache, "sexy") |> to_string()
    {:ok, Path.join(dir, "tdlib_json_cli-#{manifest()["tdlib_version"]}-#{target()}")}
  rescue
    # OTP knows no other answer to a user without a home.
    MatchError ->
      {:error, "there is no HOME, so no folder for tdlib_json_cli. #{@bring_it_along}"}
  end

  # The very same file needs no network, also if an earlier Sexy has downloaded it.
  defp here_already(sha256),
    do: for({:ok, path} <- [cache_path(sha256), name_before_0_14()], do: path)

  defp put(path, sha256, bring) do
    # Two apps of one user may be at it together.
    tmp = "#{path}.#{System.pid()}.tmp"
    # Left by one that was stopped in the middle. In containers they all have the same pid.
    File.rm(tmp)

    done =
      with :ok <- File.mkdir_p(Path.dirname(path)),
           :ok <- bring.(tmp),
           :ok <- verify(tmp, sha256),
           :ok <- File.chmod(tmp, 0o755),
           :ok <- File.rename(tmp, path),
           do: Logger.info("Sexy.TDL: installed #{path}")

    File.rm(tmp)

    case done do
      {:error, reason} when is_atom(reason) ->
        {:error, "#{path} can't be written: #{:file.format_error(reason)}. #{@bring_it_along}"}

      other ->
        other
    end
  end

  defp fetch(url, path) do
    Logger.info("Sexy.TDL: downloading #{url}, about 50 MB")
    {:ok, _} = Application.ensure_all_started([:inets, :ssl])

    # A profile for this download alone, so the proxy is for nothing else either.
    case :inets.start(:httpc, profile: :sexy_download) do
      {:ok, _} -> :ok
      # Left by a start that was broken off.
      {:error, {:already_started, _}} -> :ok
    end

    {proxy, proxy_auth} = proxy()
    :ok = :httpc.set_options(proxy, :sexy_download)

    # Autoredirect is on: GitHub release assets redirect.
    http_opts = [ssl: Sexy.HTTP.ssl_opts(), timeout: @download_timeout] ++ proxy_auth
    opts = [body_format: :binary, stream: String.to_charlist(path)]
    request = {String.to_charlist(url), []}
    answer = ask(request, http_opts, opts, 3)
    :inets.stop(:httpc, :sexy_download)

    case answer do
      {:ok, :saved_to_file} ->
        :ok

      {:ok, {{_, status, _}, _headers, _body}} ->
        {:error, "download failed: HTTP #{status} for #{url}"}

      # Includes unknown_ca behind TLS inspection: trust is castore's bundle,
      # not the host's CA store (Sexy.HTTP.ssl_opts/0).
      {:error, reason} ->
        {:error,
         "download failed: #{inspect(reason)} for #{url}; set config :sexy, :tdlib_binary " <>
           "or SEXY_TDLIB_PATH to a binary you fetched yourself"}
    end
  end

  defp ask(request, http_opts, opts, tries) do
    answer = :httpc.request(:get, request, http_opts, opts, :sexy_download)

    if tries > 1 and passing?(answer) do
      Process.sleep(1_000)
      ask(request, http_opts, opts, tries - 1)
    else
      answer
    end
  end

  # GitHub answers 502 now and then, a proxy too, and a second later all is well. Without
  # another try the image that is being built, or the app that starts, would fail with it.
  defp passing?({:ok, {{_, status, _}, _headers, _body}}), do: status >= 500

  defp passing?({:error, {:could_not_establish_ssl_tunnel, {_, status, _}}}),
    do: status >= 500

  defp passing?(_answer), do: false

  # As Hex and Mix take it. The Bot API is reached without: Sexy.HTTP says so in the log.
  defp proxy do
    given = System.get_env("HTTPS_PROXY") || System.get_env("https_proxy") || ""

    case URI.parse(if given =~ "://", do: given, else: "http://" <> given) do
      %URI{host: host, port: port, userinfo: userinfo} when host not in [nil, ""] ->
        {[https_proxy: {{String.to_charlist(host), port}, []}], proxy_auth(userinfo)}

      _ ->
        {[], []}
    end
  end

  defp proxy_auth(nil), do: []

  defp proxy_auth(userinfo) do
    [user | password] = userinfo |> String.split(":", parts: 2) |> Enum.map(&URI.decode/1)
    [proxy_auth: {String.to_charlist(user), String.to_charlist(Enum.join(password))}]
  end

  defp verify(path, expected) do
    case checksum(path) do
      ^expected -> :ok
      actual -> {:error, "checksum mismatch: expected #{expected}, got #{actual}"}
    end
  end

  defp intact?(path, sha256), do: File.regular?(path) and checksum(path) == sha256

  defp checksum(path) do
    path
    |> File.stream!(1_048_576)
    |> Enum.reduce(:crypto.hash_init(:sha256), &:crypto.hash_update(&2, &1))
    |> :crypto.hash_final()
    |> Base.encode16(case: :lower)
  end
end
