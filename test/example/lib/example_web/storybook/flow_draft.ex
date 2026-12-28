defmodule ExampleWeb.Storybook.FlowDraft do
  @moduledoc false

  use Phoenix.Component

  def render(assigns, steps) do
    assigns = assign(assigns, steps: steps)

    ~H"""
    <main class="tasklane-review-guide">
      <h2 id="draft-steps">What this flow will cover</h2>
      <ol aria-labelledby="draft-steps">
        <li :for={step <- @steps}>{step}</li>
      </ol>

      <p>Screen previews for this flow are still to come.</p>
    </main>
    """
  end
end
