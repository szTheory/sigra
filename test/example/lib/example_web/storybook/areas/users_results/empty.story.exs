defmodule ExampleWeb.Storybook.UsersResultsEmpty do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :users_results,
    scenario: :empty,
    title: "Tasklane users results · Empty Directory"

  @impl true
  def doc, do: "An unfiltered directory with no user accounts."
end
