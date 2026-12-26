defmodule ExampleWeb.Storybook.LongOrganizationNameTopBar do
  @moduledoc false

  use ExampleWeb.Storybook.TopBarPreview,
    scenario: :long_name,
    title: "Long organization name top bar"

  @impl true
  def doc,
    do:
      "A support operator checks the current scope for a German cold-chain freight customer. Try the long legal name on a narrow viewport and in Dark mode."
end
