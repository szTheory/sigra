defmodule ExampleWeb.Storybook.OrganizationAdminOnlyTopBar do
  @moduledoc false

  use ExampleWeb.Storybook.TopBarPreview,
    scenario: :org_admin,
    title: "Organization admin only top bar"

  @impl true
  def doc,
    do:
      "Morgan administers only Acme Corp. The header shows the current organization and excludes platform-wide navigation for this account."
end
