defmodule Userbot.Application do
  @moduledoc false
  use Application

  @impl true
  def start(_type, _args) do
    children = account(Application.fetch_env!(:userbot, :start_account))
    Supervisor.start_link(children, strategy: :one_for_one, name: Userbot.Supervisor)
  end

  defp account(true) do
    [Sexy.TDL, {Userbot.Account, Application.fetch_env!(:userbot, :account)}]
  end

  defp account(false), do: []
end
