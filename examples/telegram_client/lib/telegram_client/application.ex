defmodule TelegramClient.Application do
  @moduledoc false
  use Application

  @impl true
  def start(_type, _args) do
    children = account(Application.fetch_env!(:telegram_client, :start_account))
    Supervisor.start_link(children, strategy: :one_for_one, name: TelegramClient.Supervisor)
  end

  defp account(true) do
    [Sexy.TDL, {TelegramClient.Account, Application.fetch_env!(:telegram_client, :account)}]
  end

  defp account(false), do: []
end
