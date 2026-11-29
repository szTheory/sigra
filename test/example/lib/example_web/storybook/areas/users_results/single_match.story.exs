defmodule ExampleWeb.Storybook.UsersResultsSingleMatch do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :users_results,
    scenario: :single_match,
    title: "Tasklane users results · One Match"

  @impl true
  def doc, do: "Alice is the only match for an exact email search."
end
