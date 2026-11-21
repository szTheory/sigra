defmodule ExampleWeb.Storybook.StatusMark do
  @moduledoc false

  use PhoenixStorybook.Story, :component

  alias PhoenixStorybook.Stories.Variation

  @impl true
  def function, do: &Sigra.Admin.Components.status_mark/1

  @impl true
  def render_source, do: :function

  @impl true
  def variations do
    [
      %Variation{
        id: :active,
        description: "The production active status mark.",
        attributes: %{status: :active}
      }
    ]
  end
end
