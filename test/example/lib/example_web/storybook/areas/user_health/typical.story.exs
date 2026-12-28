defmodule ExampleWeb.Storybook.UserHealthTypical do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :user_health,
    scenario: :typical,
    title: "Tasklane user health preview"

  @impl true
  def doc, do: "Global Tasklane totals with both lockout and deletion activity."
end
