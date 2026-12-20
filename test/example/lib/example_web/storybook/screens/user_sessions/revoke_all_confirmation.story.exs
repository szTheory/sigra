defmodule ExampleWeb.Storybook.UserSessionsRevokeAllConfirmation do
  @moduledoc false

  use ExampleWeb.Storybook.SessionsScreenPreview,
    scenario: :revoke_all,
    title: "Tasklane revoke all sessions confirmation preview"

  @impl true
  def doc,
    do:
      "The production revoke-all confirmation dialog for Alice. Cancel leaves every session untouched; confirming ends them all. This preview is local: the mounted /admin/users/:id/sessions route performs real revocation."
end
