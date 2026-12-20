defmodule ExampleWeb.Storybook.UsersResultsDense do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :users_results,
    scenario: :dense,
    title: "Tasklane users results preview"

  @impl true
  def doc,
    do: "Nine accounts in the table and mobile cards, including a long display name."
end
