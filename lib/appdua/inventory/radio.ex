defmodule Appdua.Inventory.Radio do
  use Ecto.Schema
  import Ecto.Changeset

  schema "radios" do
    field :name, :string
    field :code, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(radio, attrs) do
    radio
    |> cast(attrs, [:name, :code])
    |> validate_required([:name, :code])
    |> unique_constraint(:code)
  end
end
