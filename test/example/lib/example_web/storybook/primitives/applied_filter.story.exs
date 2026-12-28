defmodule ExampleWeb.Storybook.AppliedFilter do
  @moduledoc false

  use PhoenixStorybook.Story, :component

  alias ExampleWeb.Storybook.PrimitiveFrame
  alias PhoenixStorybook.Stories.Variation
  alias Sigra.Admin.Components

  @impl true
  def function, do: &Components.applied_chip/1

  @impl true
  def container, do: {:iframe, title: "Tasklane applied filter preview"}

  @impl true
  def template, do: PrimitiveFrame.template()

  @impl true
  def variations do
    [
      %Variation{
        id: :selected,
        note: "Remove the chip to preview the change. Reload to restore it.",
        attributes: %{label: "Needs review", remove_href: "#"}
      }
    ]
  end
end
