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
      class="tasklane-review-guide tasklane-review-guide--flow"
    >
      <div class="tasklane-flow-intro">
        <p>
          Follow Alice from the Users search to her account and audit history, then return to the same search. Each screen below uses the same seeded account and production renderer.
        </p>
        <p :if={@preview}>
          Alice is a confirmed {role_name(@preview.projection.organization.role)} of {@preview.projection.organization.name}, with three events from Apr 25–27, 2026 at 12:00 UTC. Links into mounted Tasklane require a signed-in admin.
        </p>
      </div>

      <ol :if={@preview} class="tasklane-flow-steps" aria-label="Support investigation steps">
        <li id="tasklane-step-find-user" class="tasklane-flow-step">
          <h2>1. Find Alice in Users</h2>
          <p>
            Search for {@preview.projection.subject.email}. Confirm the matching account and its Acme membership before opening the record.
          </p>
          <iframe
            src={Tasklane.story_iframe_path(:users)}
            title="Step 1: Alice's filtered Users screen"
            class="tasklane-flow-preview"
            data-tasklane-flow-preview="users-search"
            data-testid="tasklane-flow-preview-users-search"
            height="1200"
            loading="lazy"
          />
        </li>

        <li id="tasklane-step-account-detail" class="tasklane-flow-step">
          <h2>2. Inspect Alice's account</h2>
          <p>
            Open the matching user record. Review Alice's identity, confirmation status, security, sessions, and organization membership.
          </p>
          <iframe
            src={Tasklane.story_iframe_path(:detail_screen)}
            title="Step 2: Alice's User Detail screen"
            class="tasklane-flow-preview"
            data-tasklane-flow-preview="user-detail"
            data-testid="tasklane-flow-preview-user-detail"
            height="2040"
            loading="lazy"
          />
        </li>

        <li id="tasklane-step-audit" class="tasklane-flow-step">
          <h2>3. Review the audit history</h2>
          <p>
            Open the user's audit screen. The seeded feed shows login, impersonation start, and stop, ordered newest first by ingestion time.
          </p>
          <iframe
            src={Tasklane.story_iframe_path(:audit)}
            title="Step 3: Alice's User Audit screen"
            class="tasklane-flow-preview"
            data-tasklane-flow-preview="user-audit"
            data-testid="tasklane-flow-preview-user-audit"
            height="1150"
            loading="lazy"
          />
        </li>

        <li id="tasklane-step-return-search" class="tasklane-flow-step">
          <h2>4. Return to the same Users search</h2>
          <p>
            Return from detail or audit. The original {@preview.projection.search_query} filter stays in the URL so support can continue from the same result.
          </p>
          <iframe
            src={Tasklane.story_iframe_path(:users)}
            title="Step 4: Alice's restored Users search"
            class="tasklane-flow-preview"
            data-tasklane-flow-preview="users-return"
            data-testid="tasklane-flow-preview-users-return"
            height="1200"
            loading="lazy"
          />
        </li>
      </ol>

      <section
        :if={!@preview}
        data-testid="tasklane-fixture-unavailable"
      >
        <h2>Tasklane investigation data unavailable</h2>
        <p>
          The known Alice seed could not be loaded. This is a preview data issue, not an empty search or an authorization result.
        </p>
        <a href="/storybook" target="_top">Return to Storybook</a>
      </section>

      <section aria-labelledby="tasklane-review-levels-heading">
        <h2 id="tasklane-review-levels-heading">Related library examples</h2>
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
              data-testid="tasklane-level-user-detail-screen"
              href={Tasklane.story_path(:detail_screen)}
              target="_top"
            >
              User Detail
            </a>, <a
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
        <h2 id="tasklane-scope-contrast-heading">Authorization boundary</h2>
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
