defmodule ExampleWeb.Storybook.DatePicker do
  @moduledoc false

  use PhoenixStorybook.Story, :component

  alias ExampleWeb.Storybook.PrimitiveFrame
  alias PhoenixStorybook.Stories.Variation
  alias Sigra.Admin.Components

  @impl true
  def function, do: &Components.filter_input/1

  @impl true
  def container, do: {:iframe, title: "Tasklane date picker preview"}

  @impl true
  def template, do: PrimitiveFrame.template()

  @impl true
  def variations do
    field = %{label: "Registered from", name: "registered_from", type: "date"}

    [
      %Variation{
        id: :empty,
        note: "The native date control used for registration and audit filters.",
        attributes: field
      },
      %Variation{
        id: :date,
        description: "Selected date",
        attributes: Map.put(field, :value, "2026-11-20")
      },
      %Variation{
        id: :leap_day,
        description: "Leap day",
        attributes: Map.put(field, :value, "2024-02-29")
      },
      %Variation{
        id: :invalid_date,
        description: "Invalid calendar date",
        note:
          "The browser clears a supplied date that does not exist. An invalid date in a saved link is handled by the Users screen.",
        attributes: Map.put(field, :value, "2026-02-29")
      }
    ]
  end
end
