defmodule ExampleWeb.Storybook.TextField do
  @moduledoc false

  use PhoenixStorybook.Story, :component

  alias ExampleWeb.Storybook.PrimitiveFrame
  alias PhoenixStorybook.Stories.Variation
  alias Sigra.Admin.Components

  @impl true
  def function, do: &Components.filter_input/1

  @impl true
  def container, do: {:iframe, title: "Tasklane text field preview"}

  @impl true
  def template, do: PrimitiveFrame.template()

  @impl true
  def variations do
    [
      %Variation{
        id: :empty,
        note:
          "Search by email, user ID, or name. See the Users screen for search results and invalid links.",
        attributes: %{label: "Search", name: "q", placeholder: "Email, user id, or name"}
      },
      %Variation{
        id: :search,
        description: "Filled",
        attributes: %{
          label: "Search",
          name: "q",
          placeholder: "Email, user id, or name",
          value: "alice@demo.tasklane.test"
        }
      },
      %Variation{
        id: :long_query,
        description: "Long query",
        attributes: %{
          label: "Search",
          name: "q",
          value: "alexandra.hamilton+access-review@northwind-logistics.example.com"
        }
      },
      %Variation{
        id: :pasted_whitespace,
        description: "Pasted with spaces",
        note: "The Users search trims leading and trailing spaces when submitted.",
        attributes: %{label: "Search", name: "q", value: "  alice@demo.tasklane.test  "}
      }
    ]
  end
end
