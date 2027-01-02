defmodule EctoSpectral.TestRepo.Migrations.AddConsentColumn do
  use Ecto.Migration

  @spec change() :: term()
  def change do
    alter table(:accounts) do
      add :consent, :map
    end
  end
end
