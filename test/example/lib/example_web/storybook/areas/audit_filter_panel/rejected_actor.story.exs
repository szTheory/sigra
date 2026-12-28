defmodule ExampleWeb.Storybook.AuditFilterPanelRejectedActor do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :audit_filter_panel,
    scenario: :rejected_actor,
    title: "Tasklane audit filter panel · Actor Email Rejected"

  @impl true
  def doc,
    do:
      "The Actor field accepts a user ID. An email is rejected, the page flashes an error and this panel clears the submitted filters."
end
