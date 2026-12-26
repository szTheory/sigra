defmodule ExampleWeb.Storybook.UserHealthLargeDirectory do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :user_health,
    scenario: :large_directory,
    title: "Tasklane user health · Large Directory"

  @impl true
  def doc,
    do: "An enterprise directory with 1,284,693 users, 189 lockouts and 2,614 pending deletions."
end
