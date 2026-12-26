defmodule ExampleWeb.Storybook.GlobalAdminSidebar do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :admin_sidebar,
    scenario: :global,
    title: "Admin sidebar · Global Users"

  @impl true
  def doc, do: "A platform admin reviewing the global Users list."
end
