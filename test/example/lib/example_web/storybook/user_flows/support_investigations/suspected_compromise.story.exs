defmodule ExampleWeb.Storybook.SuspectedCompromise do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.Flows
  alias ExampleWeb.Storybook.Tasklane

  # Presentation facts keyed by rubric step id: {story route, preview id, iframe height}.
  # The rubric owns the steps; the catalog owns how each one is shown.
  @presentation %{
    "confirm-account" => {:users, "users-search", 1200},
    "compare-sign-ins" => {:audit, "user-audit", 1150},
    "review-sessions" => {:sessions, "sessions", 1300},
    "confirm-revocation" => {:sessions_revoke_all, "sessions-revoke-all", 1300},
    "verify-sessions" => {:sessions_after_revocation, "sessions-after-revocation", 1000}
  }

  @impl true
  def doc, do: Flows.pointer(:flow_suspected_compromise)

  @impl true
  def mount(_params, _session, socket) do
    steps =
      case Tasklane.preview_case(:alice) do
        {:ok, preview} ->
          Enum.map(Flows.steps(:flow_suspected_compromise), fn step ->
            {story, preview_id, height} = Map.fetch!(@presentation, step.id)

            %{
              id: "tasklane-step-" <> step.id,
              title: step.title,
              description:
                Flows.bind(step.instruction, %{email: preview.projection.subject.email}),
              screen: step.screen,
              story: story,
              preview: preview_id,
              height: height
            }
          end)

        {:error, _reason} ->
          []
      end

    {:ok, Phoenix.Component.assign(socket, :steps, steps)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <main
      id="tasklane-suspected-compromise"
      data-testid="tasklane-suspected-compromise"
      class="tasklane-review-guide tasklane-review-guide--flow"
    >
      <ul :if={@steps != []} class="tasklane-flow-intro" aria-label="Step summary">
        <li :for={step <- @steps}>
          <a href={"#" <> step.id}>{step.title}</a>
        </li>
      </ul>

      <ol :if={@steps != []} class="tasklane-flow-steps" aria-label="Suspected compromise steps">
        <li
          :for={{step, number} <- Enum.with_index(@steps, 1)}
          id={step.id}
          class="tasklane-flow-step"
        >
          <h2><a href={"#" <> step.id}>{number}. {step.title}</a></h2>
          <p>{step.description}</p>
          <iframe
            src={Tasklane.story_iframe_path(step.story)}
            title={"Step #{number}: #{step.screen}"}
            class="tasklane-flow-preview"
            data-tasklane-flow-preview={step.preview}
            data-testid={"tasklane-flow-preview-" <> step.preview}
            height={step.height}
            loading="lazy"
          />
        </li>
      </ol>

      <section :if={@steps == []} data-testid="tasklane-fixture-unavailable">
        <h2>Preview unavailable</h2>
        <p>This preview couldn't load its sample data.</p>
        <a href="/storybook" target="_top">Return to Storybook</a>
      </section>
    </main>
    """
  end
end
