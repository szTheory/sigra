defmodule ExampleWeb.Storybook.SuspectedCompromise do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.Tasklane

  @impl true
  def doc,
    do:
      "Alice forwards a New Sign-In Detected email for a sign-in she doesn't recognize. A platform support operator with global admin access confirms the account, compares the audit history with the report, scopes the response, and verifies the sessions that remain."

  @impl true
  def mount(_params, _session, socket) do
    steps =
      case Tasklane.preview_case(:alice) do
        {:ok, preview} -> compromise_steps(preview.projection)
        {:error, _reason} -> []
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

  defp compromise_steps(projection) do
    [
      %{
        id: "tasklane-step-confirm-account",
        title: "Find Alice and confirm the account",
        description:
          "Alice forwarded the email, so search Users for #{projection.subject.email}. Confirm the matching account and its Acme membership before opening the record.",
        story: :users,
        screen: "Alice's filtered Users screen",
        preview: "users-search",
        height: 1200
      },
      %{
        id: "tasklane-step-compare-sign-ins",
        title: "Compare recent sign-ins with the report",
        description:
          "Alice's email names 203.0.113.47 and the time it happened. Open her audit history and match the report to the recorded sign-ins: 07:10 from that device, 09:07 from the one she uses every day.",
        story: :audit,
        screen: "Alice's User Audit screen",
        preview: "user-audit",
        height: 1150
      },
      %{
        id: "tasklane-step-review-sessions",
        title: "Review the active sessions",
        description:
          "Open the sessions list. Three sessions are active; 203.0.113.47 is the address the email names and the device Alice does not recognize. Choose one device to end, or end every device if the whole account looks compromised.",
        story: :sessions,
        screen: "Alice's Sessions screen",
        preview: "sessions",
        height: 1300
      },
      %{
        id: "tasklane-step-confirm-revocation",
        title: "Confirm the sessions that will end",
        description:
          "Review the revoke-all confirmation. Every active session for Alice ends immediately and each device must sign in again. Cancel leaves every session untouched.",
        story: :sessions_revoke_all,
        screen: "Revoke all sessions confirmation",
        preview: "sessions-revoke-all",
        height: 1300
      },
      %{
        id: "tasklane-step-verify-sessions",
        title: "Verify which sessions remain",
        description:
          "Return to the sessions list. No active sessions remain, and every device Alice used must sign in again.",
        story: :sessions_after_revocation,
        screen: "Alice's sessions after revocation",
        preview: "sessions-after-revocation",
        height: 1000
      }
    ]
  end
end
