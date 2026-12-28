defmodule ExampleWeb.Storybook.SingleOrganizationTopBar do
  @moduledoc false

  use ExampleWeb.Storybook.TopBarPreview, scenario: :single, title: "One organization top bar"

  @impl true
  def doc, do: "Acme Corp is the first customer on a newly launched Tasklane instance."
end
