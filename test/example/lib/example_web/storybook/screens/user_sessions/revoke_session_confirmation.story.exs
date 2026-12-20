defmodule ExampleWeb.Storybook.UserSessionsRevokeSessionConfirmation do
  @moduledoc false

  use ExampleWeb.Storybook.SessionsScreenPreview,
    scenario: :revoke_session,
    title: "Tasklane revoke one session confirmation preview"

  @impl true
  def doc,
    do:
      "The confirmation for ending one session: the device Alice doesn't recognize. Trying it here changes only this preview."
end
