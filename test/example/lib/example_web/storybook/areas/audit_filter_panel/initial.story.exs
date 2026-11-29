defmodule ExampleWeb.Storybook.AuditFilterPanelInitial do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :audit_filter_panel,
    scenario: :initial,
    title: "Tasklane audit filter panel preview"

  @impl true
  def doc, do: "The filter controls as they appear when opening Alice’s audit history."
end
