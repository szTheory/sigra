defmodule ExampleWeb.Storybook.UsersResultsDense do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :users_results,
    scenario: :dense,
    title: "Tasklane users results preview"

  @impl true
  def doc,
    do: "The production table and mobile cards with nine accounts, including a long display name."
end
