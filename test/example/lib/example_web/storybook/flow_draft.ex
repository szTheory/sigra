defmodule ExampleWeb.Storybook.FlowDraft do
  @moduledoc false

  use Phoenix.Component

  def render(assigns, steps, preview_work) do
    assigns = assign(assigns, steps: steps, preview_work: preview_work)

    ~H"""
    <main class="tasklane-review-guide">
      <h2 id="draft-steps">Draft steps</h2>
      <ol aria-labelledby="draft-steps">
        <li :for={step <- @steps}>{step}</li>
      </ol>

      <h2>Previews to build</h2>
      <p>{@preview_work}</p>
    </main>
    """
  end
end
