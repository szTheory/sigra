defmodule ExampleWeb.Storybook.Checkbox do
  @moduledoc false

  use PhoenixStorybook.Story, :component

  alias ExampleWeb.Storybook.PrimitiveFrame
  alias PhoenixStorybook.Stories.Variation
  alias Sigra.Admin.Components

  @impl true
  def function, do: &Components.filter_checkbox/1

  @impl true
  def container, do: {:iframe, title: "Tasklane checkbox preview"}

  @impl true
  def template, do: PrimitiveFrame.template()

  @impl true
  def variations do
    [
      %Variation{id: :unchecked, attributes: %{label: "MFA", name: "mfa"}},
      %Variation{
        id: :checked,
        attributes: %{label: "Needs review", name: "needs_review", checked: true}
      }
    ]
  end
end
