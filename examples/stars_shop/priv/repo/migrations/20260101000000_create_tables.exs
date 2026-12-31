defmodule StarsShop.Repo.Migrations.CreateTables do
  use Ecto.Migration

  def change do
    create table(:purchases) do
      add :charge_id, :string, null: false
      add :user_id, :integer, null: false
      add :recipe_id, :integer, null: false
      add :stars, :integer, null: false
      add :refunded, :boolean, null: false, default: false
    end

    # What tells a payment that comes a second time
    create unique_index(:purchases, [:charge_id])
    create index(:purchases, [:user_id])

    create table(:screens, primary_key: false) do
      add :chat_id, :integer, primary_key: true
      add :message_id, :integer, null: false
    end
  end
end
