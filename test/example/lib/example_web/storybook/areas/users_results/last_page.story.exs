defmodule ExampleWeb.Storybook.UsersResultsLastPage do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :users_results,
    scenario: :last_page,
    title: "Tasklane users results · Last Page · One Row"

  @impl true
  def doc, do: "Page 2 of a 26-account directory, with one remaining result and no next page."
end
