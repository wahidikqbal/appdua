defmodule Appdua.InventoryFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Appdua.Inventory` context.
  """

  @doc """
  Generate a unique radio code.
  """
  def unique_radio_code, do: "some code#{System.unique_integer([:positive])}"

  @doc """
  Generate a radio.
  """
  def radio_fixture(attrs \\ %{}) do
    {:ok, radio} =
      attrs
      |> Enum.into(%{
        code: unique_radio_code(),
        name: "some name"
      })
      |> Appdua.Inventory.create_radio()

    radio
  end
end
