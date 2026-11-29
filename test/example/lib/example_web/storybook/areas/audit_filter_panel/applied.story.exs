defmodule ExampleWeb.Storybook.AuditFilterPanelApplied do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :audit_filter_panel,
    scenario: :applied,
    title: "Tasklane audit filter panel · Actor, Outcome and Dates"

  @impl true
  def doc,
    do:
      "Successful impersonation events by the seeded admin during the April 25–27 review window."
end
