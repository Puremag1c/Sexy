defmodule ManyBots.Repo.Migrations.CreateTables do
  use Ecto.Migration

  def change do
    create table(:customer_bots, primary_key: false) do
      add :id, :integer, primary_key: true
      add :token, :string, null: false
      add :username, :string
      add :owner_id, :integer, null: false
    end

    create index(:customer_bots, [:owner_id])

    create table(:letters, primary_key: false) do
      add :bot_id, references(:customer_bots, on_delete: :delete_all), primary_key: true
      add :message_id, :integer, primary_key: true
      add :chat_id, :integer, null: false
    end

    create table(:screens, primary_key: false) do
      add :bot, :string, primary_key: true
      add :chat_id, :integer, primary_key: true
      add :message_id, :integer, null: false
    end
  end
end
