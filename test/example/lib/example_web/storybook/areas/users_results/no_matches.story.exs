defmodule ExampleWeb.Storybook.UsersResultsNoMatches do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :users_results,
    scenario: :no_matches,
    title: "Tasklane users results · No Matches"

  @impl true
  def doc, do: "An exact email search finds nobody in a populated directory."
end
