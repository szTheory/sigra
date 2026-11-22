defmodule ExampleWeb.Storybook.SupportInvestigation do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.Tasklane

  @impl true
  def doc, do: "Task-first entry for the read-only Alice and Acme support investigation."

  @impl true
  def mount(_params, _session, socket) do
    case Tasklane.preview_case(:alice) do
      {:ok, preview} -> {:ok, Phoenix.Component.assign(socket, :preview, preview)}
      {:error, _reason} -> {:ok, Phoenix.Component.assign(socket, :preview, nil)}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <main id="tasklane-support-investigation" data-testid="tasklane-support-investigation">
      <h1>Tasklane support investigation</h1>
      <p>
        Follow a platform admin checking Alice's Acme membership, account status, and audit history.
        The seed audit actor is Admin; Alice is the separate account being investigated.
      </p>

      <section :if={@preview} aria-labelledby="tasklane-ordinary-case-heading">
        <h2 id="tasklane-ordinary-case-heading">Ordinary case: Alice in Acme</h2>
        <p>
          {@preview.projection.subject.email} is a confirmed Acme member. Her seeded audit facts
          happened on Apr 25, 26, and 27, 2026 at 12:00 UTC. The production feed displays ingestion
          order, which is stop, start, then login.
        </p>
        <ol
          data-testid="tasklane-seeded-audit-order"
          aria-label="Seeded audit order by ingestion time"
        >
          <li :for={row <- @preview.projection.audit_rows}>{row.action}</li>
        </ol>
        <nav aria-label="Open the Alice support investigation">
          <ul>
            <li>
              <a id="tasklane-users-preview" href={Tasklane.story_path(:users)}>
                Review Alice in the production Users preview
              </a>
            </li>
            <li>
              <a id="tasklane-users-mounted" href={@preview.projection.users_path} target="_top">
                Open Alice's filtered Users result in Tasklane
              </a>
            </li>
            <li>
              <a id="tasklane-detail-mounted" href={@preview.projection.detail_path} target="_top">
                Open Alice's real user detail
              </a>
            </li>
            <li>
              <a id="tasklane-audit-mounted" href={@preview.projection.audit_path} target="_top">
                Open Alice's real audit with the same return search
              </a>
            </li>
          </ul>
        </nav>
      </section>

      <section aria-labelledby="tasklane-review-levels-heading">
        <h2 id="tasklane-review-levels-heading">Review levels</h2>
        <ul>
          <li data-review-level="primitive">
            <strong>Primitive</strong>
            — <a href={Tasklane.story_path(:status)}>production status mark</a>
          </li>
          <li data-review-level="control-group">
            <strong>Control groups</strong>
            — <a href={Tasklane.story_path(:controls)}>search, identity, and audit controls</a>
          </li>
          <li data-review-level="screen-area">
            <strong>Screen areas</strong>
            — <a href={Tasklane.story_path(:users)}>filtered results</a>
            and <a href={Tasklane.story_path(:detail)}>identity and recent audit</a>
          </li>
          <li data-review-level="screen">
            <strong>Screens</strong>
            — <a href={Tasklane.story_path(:users)}>Users</a>, <a href={Tasklane.story_path(:detail)}>user detail</a>, and
            <a href={Tasklane.story_path(:audit)}>user audit</a>
          </li>
          <li data-review-level="journey">
            <strong>Journey</strong>
            — follow the ordinary path above, then return to its filtered search.
          </li>
        </ul>
      </section>

      <section aria-labelledby="tasklane-named-cases-heading">
        <h2 id="tasklane-named-cases-heading">Named cases</h2>
        <ul>
          <li><a href={Tasklane.story_path(:dave)}>Dave: locked and unconfirmed</a></li>
          <li><a href={Tasklane.story_path(:frank)}>Frank: deletion scheduled</a></li>
          <li><a href={Tasklane.story_path(:zoe)}>Zoe: genuinely empty detail panels</a></li>
          <li>
            <a href={Tasklane.story_path(:no_matches)}>No matches: filtered-empty Users result</a>
          </li>
        </ul>
      </section>

      <section :if={@preview} aria-labelledby="tasklane-scope-contrast-heading">
        <h2 id="tasklane-scope-contrast-heading">Organization boundary</h2>
        <p>
          Morgan is an Acme organization admin. Her mounted Acme route is scoped to that organization;
          the existing org-admin browser journey verifies the generic denial on global admin routes.
        </p>
        <a id="tasklane-morgan-scope" href={@preview.scope_contrast.mounted_path} target="_top">
          Open Morgan's Acme-scoped detail in Tasklane
        </a>
      </section>

      <section :if={!@preview} data-testid="tasklane-fixture-unavailable">
        <h2>Tasklane investigation data unavailable</h2>
        <p>
          The known Alice seed could not be loaded. This is a preview data issue, not an empty search
          or an authorization result.
        </p>
        <a href="/admin/storybook">Return to Storybook</a>
      </section>
    </main>
    """
  end
end
