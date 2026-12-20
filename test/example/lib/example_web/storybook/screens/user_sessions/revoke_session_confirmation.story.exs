defmodule ExampleWeb.Storybook.UserSessionsRevokeSessionConfirmation do
  @moduledoc false

  use ExampleWeb.Storybook.SessionsScreenPreview,
    scenario: :revoke_session,
    title: "Tasklane revoke one session confirmation preview"

  @impl true
  def doc,
    do:
      "The production single-session confirmation dialog for the unrecognized device. This preview is local: the mounted /admin/users/:id/sessions route performs real revocation."
end
