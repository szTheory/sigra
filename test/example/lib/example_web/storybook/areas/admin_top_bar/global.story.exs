defmodule ExampleWeb.Storybook.GlobalTopBar do
  @moduledoc false

  use ExampleWeb.Storybook.TopBarPreview,
    scenario: :global,
    title: "Tasklane global top bar preview"

  @impl true
  def doc, do: "A Tasklane platform admin opens Global to choose Acme Corp or Beta Labs."
end
