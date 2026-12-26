defmodule ExampleWeb.Storybook.UserSessionsScreen do
  @moduledoc false

  use ExampleWeb.Storybook.SessionsScreenPreview,
    scenario: :sessions,
    title: "Tasklane active sessions preview"

  @impl true
  def doc,
    do:
      "Alice's three active sessions, with controls to end one session or all of them. Trying them here changes only this preview."
end
