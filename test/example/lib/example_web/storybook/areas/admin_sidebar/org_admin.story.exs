defmodule ExampleWeb.Storybook.RestrictedAdminSidebar do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :admin_sidebar,
    scenario: :org_admin,
    title: "Admin sidebar · Acme-only Admin"

  @impl true
  def doc, do: "Morgan can administer Acme Corp and sees the navigation available in that scope."
end
