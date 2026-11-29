defmodule ExampleWeb.Storybook.Button do
  @moduledoc false

  use PhoenixStorybook.Story, :component

  alias ExampleWeb.Storybook.PrimitiveFrame
  alias PhoenixStorybook.Stories.Variation
  alias Sigra.Admin.Components

  @impl true
  def function, do: &Components.filter_submit/1

  @impl true
  def container, do: {:iframe, title: "Tasklane button preview"}

  @impl true
  def template, do: PrimitiveFrame.template()

  @impl true
  def variations do
    [
      %Variation{id: :search, description: "Default", slots: ["Search"]},
      state(:hover, "Hover"),
      state(:focus, "Keyboard focus"),
      state(:pressed, "Pressed"),
      %Variation{id: :disabled, attributes: %{disabled: true}, slots: ["Search"]}
    ]
  end

  defp state(id, description) do
    %Variation{
      id: id,
      description: description,
      template:
        PrimitiveFrame.template(~s(<div data-sg-button-preview="#{id}"><.psb-variation /></div>)),
      slots: ["Search"]
    }
  end
end
