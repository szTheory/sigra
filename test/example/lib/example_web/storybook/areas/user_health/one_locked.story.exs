defmodule ExampleWeb.Storybook.UserHealthOneLocked do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :user_health,
    scenario: :one_locked,
    title: "Tasklane user health · One Locked User"

  @impl true
  def doc, do: "The only account is locked, so the lockout rate is 100%."
end
