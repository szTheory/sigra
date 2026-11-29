defmodule ExampleWeb.Storybook.SupportInvestigation do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.Tasklane

  @impl true
  def doc, do: "Check Alice’s account and audit history, then return to the same Users search."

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
    <main
      id="tasklane-support-investigation"
      data-testid="tasklane-support-investigation"
      class="tasklane-review-guide"
    >
      <section
        :if={@preview}
        aria-labelledby="tasklane-ordinary-case-heading"
      >
        <h2 id="tasklane-ordinary-case-heading">
          Ordinary case: Alice in Acme
        </h2>
        <p>
          {@preview.projection.subject.email} is a confirmed {role_name(
            @preview.projection.organization.role
          )} of {@preview.projection.organization.name}. Her audit shows three events from Apr 25–27, 2026 at 12:00 UTC, newest first.
        </p>
        <p>Links into the Tasklane app require a signed-in admin.</p>
        <ol
          data-testid="tasklane-seeded-audit-order"
          aria-label="Seeded audit order by ingestion time"
        >
          <li :for={row <- @preview.projection.audit_rows}>
            <code>{row.action}</code>
          </li>
        </ol>
        <nav aria-label="Open the Alice support investigation">
          <ol>
            <li>
              <a
                id="tasklane-users-preview"
                href={Tasklane.story_path(:users)}
                target="_top"
              >
                Review Alice in the production Users preview
              </a>
            </li>
            <li>
              <a
                id="tasklane-users-mounted"
                href={@preview.projection.users_path}
                target="_top"
              >
                Open Alice's filtered Users result in Tasklane
              </a>
            </li>
            <li>
              <a
                id="tasklane-detail-mounted"
                href={@preview.projection.detail_path}
                target="_top"
              >
                Open Alice's real user detail
              </a>
            </li>
            <li>
              <a
                id="tasklane-audit-mounted"
                href={@preview.projection.audit_path}
                target="_top"
              >
                Open Alice's real audit with the same return search
              </a>
            </li>
          </ol>
        </nav>
      </section>

      <section aria-labelledby="tasklane-review-levels-heading">
        <h2 id="tasklane-review-levels-heading">Review levels</h2>
        <ul>
          <li data-review-level="primitive">
            <strong>Primitive</strong>
            —
            <a
              id="tasklane-level-primitive"
              data-testid="tasklane-level-primitive"
              href={Tasklane.story_path(:status)}
              target="_top"
            >
              production status mark
            </a>
          </li>
          <li data-review-level="control-group">
            <strong>Pattern</strong>
            —
            <a
              id="tasklane-level-control"
              data-testid="tasklane-level-control"
              href={Tasklane.story_path(:activity)}
              target="_top"
            >
              audit activity
            </a>
          </li>
          <li data-review-level="screen-area">
            <strong>Screen areas</strong>
            — <a href={Tasklane.story_path(:user_health)} target="_top">user health</a>, <a
              href={Tasklane.story_path(:users_filters)}
              target="_top"
            >Users filters</a>,
            <a
              id="tasklane-level-results"
              data-testid="tasklane-level-results"
              href={Tasklane.story_path(:results)}
              target="_top"
            >
              Users results
            </a>
            and
            <a
              id="tasklane-level-identity"
              data-testid="tasklane-level-detail"
              href={Tasklane.story_path(:detail)}
              target="_top"
            >
              identity and recent audit
            </a>
          </li>
          <li data-review-level="screen">
            <strong>Screens</strong>
            — <a
              id="tasklane-level-users"
              data-testid="tasklane-level-users"
              href={Tasklane.story_path(:users)}
              target="_top"
            >
              Users (filtered)
            </a>, <a
              data-testid="tasklane-level-dense-users"
              href={Tasklane.story_path(:dense_users)}
              target="_top"
            >
              Users (dense results)
            </a>,
            and
            <a
              id="tasklane-level-audit"
              data-testid="tasklane-level-audit"
              href={Tasklane.story_path(:audit)}
              target="_top"
            >
              user audit
            </a>
          </li>
        </ul>
      </section>

      <section aria-labelledby="tasklane-named-cases-heading">
        <h2 id="tasklane-named-cases-heading">Named cases</h2>
        <ul>
          <li>
            <a
              id="tasklane-case-dave"
              data-testid="tasklane-case-dave"
              href={Tasklane.story_path(:dave)}
              target="_top"
            >
              Dave: locked and unconfirmed
            </a>
          </li>
          <li>
            <a
              id="tasklane-case-frank"
              data-testid="tasklane-case-frank"
              href={Tasklane.story_path(:frank)}
              target="_top"
            >
              Frank: deletion scheduled
            </a>
          </li>
          <li>
            <a
              id="tasklane-case-zoe"
              data-testid="tasklane-case-zoe"
              href={Tasklane.story_path(:zoe)}
              target="_top"
            >
              Zoe: genuinely empty detail panels
            </a>
          </li>
          <li>
            <a
              id="tasklane-case-no-matches"
              data-testid="tasklane-case-no-matches"
              href={Tasklane.story_path(:no_matches)}
              target="_top"
            >
              No matches: filtered-empty Users result
            </a>
          </li>
        </ul>
      </section>

      <section
        :if={@preview}
        aria-labelledby="tasklane-scope-contrast-heading"
      >
        <h2 id="tasklane-scope-contrast-heading">Organization boundary</h2>
        <p>
          Morgan is an Acme organization admin. Her mounted Acme route is scoped to that organization;
          the existing org-admin browser journey verifies the generic denial on global admin routes.
        </p>
        <a
          id="tasklane-morgan-scope"
          data-testid="tasklane-morgan-scope"
          href={@preview.scope_contrast.mounted_path}
          target="_top"
        >
          Open Morgan's Acme-scoped detail in Tasklane
        </a>
      </section>

      <section :if={!@preview} data-testid="tasklane-fixture-unavailable">
        <h2>Tasklane investigation data unavailable</h2>
        <p>
          The known Alice seed could not be loaded. This is a preview data issue, not an empty search
          or an authorization result.
        </p>
        <a href="/storybook" target="_top">Return to Storybook</a>
      </section>
    </main>
    """
  end

  defp role_name(:member), do: "member"
  defp role_name(:admin), do: "admin"
  defp role_name(:owner), do: "owner"
end
