defmodule ExampleWeb.Storybook.UserHealthEmpty do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :user_health,
    scenario: :empty,
    title: "Tasklane user health · Empty Directory"

  @impl true
  def doc,
    do: "A platform admin checks a newly created organization before its first member joins."
end
