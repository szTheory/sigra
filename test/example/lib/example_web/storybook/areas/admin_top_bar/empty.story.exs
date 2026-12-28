defmodule ExampleWeb.Storybook.EmptyOrganizationTopBar do
  @moduledoc false

  use ExampleWeb.Storybook.TopBarPreview, scenario: :empty, title: "No organizations top bar"

  @impl true
  def doc,
    do:
      "The platform admin checks a new Tasklane instance before onboarding its first organization."
end
