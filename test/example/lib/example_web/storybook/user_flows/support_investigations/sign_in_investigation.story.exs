defmodule ExampleWeb.Storybook.SupportInvestigation do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.Tasklane

  @impl true
  def doc,
    do:
      "Alice from Acme Corp reports she can’t sign in. A support operator with global admin access checks her account and audit history for clues, then returns to the same Users search."

  @impl true
  def mount(_params, _session, socket) do
    steps =
      case Tasklane.preview_case(:alice) do
        {:ok, preview} -> investigation_steps(preview.projection)
        {:error, _reason} -> []
      end

    {:ok, Phoenix.Component.assign(socket, :steps, steps)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <main
      id="tasklane-support-investigation"
      data-testid="tasklane-support-investigation"
      class="tasklane-review-guide tasklane-review-guide--flow"
    >
      <ul :if={@steps != []} class="tasklane-flow-intro" aria-label="Step summary">
        <li :for={step <- @steps}>
          <a href={"#" <> step.id}>{step.title}</a>
        </li>
      </ul>

      <ol :if={@steps != []} class="tasklane-flow-steps" aria-label="Support investigation steps">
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

  defp investigation_steps(projection) do
    [
      %{
        id: "tasklane-step-find-user",
        title: "Find Alice in Users",
        description:
          "Search for #{projection.subject.email}. Confirm the matching account and its Acme membership before opening the record.",
        story: :users,
        screen: "Alice's filtered Users screen",
        preview: "users-search",
        height: 1200
      },
      %{
        id: "tasklane-step-account-detail",
        title: "Inspect Alice's account",
        description:
          "Check the account status, security settings and active sessions for clues about the sign-in problem.",
        story: :detail_screen,
        screen: "Alice's User Detail screen",
        preview: "user-detail",
        height: 2040
      },
      %{
        id: "tasklane-step-audit",
        title: "Review the audit history",
        description:
          "Look for Alice’s last successful sign-in and any recent support activity on the account.",
        story: :audit,
        screen: "Alice's User Audit screen",
        preview: "user-audit",
        height: 1150
      },
      %{
        id: "tasklane-step-return-search",
        title: "Return to the same Users search",
        description: "Go back to Users. Alice’s email is still in the search field.",
        story: :users,
        screen: "Alice's restored Users search",
        preview: "users-return",
        height: 1200
      }
    ]
  end
end
