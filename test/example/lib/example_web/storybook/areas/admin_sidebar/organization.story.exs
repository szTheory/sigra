defmodule ExampleWeb.Storybook.OrganizationAdminSidebar do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :admin_sidebar,
    scenario: :organization,
    title: "Admin sidebar · Acme Audit"

  @impl true
  def doc, do: "A platform admin reviewing Acme Corp’s audit activity."
end
