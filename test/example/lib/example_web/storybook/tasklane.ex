defmodule ExampleWeb.Storybook.Tasklane do
  @moduledoc false

  use ExampleWeb, :html

  import Sigra.Admin.Components, only: [audit_row: 1, empty_state: 1, notice: 1, status_mark: 1]

  alias Example.Accounts
  alias Example.Demo.Personas
  alias Example.Demo.Seeds
  alias Sigra.Admin.Audit.Presenter
  alias Sigra.Admin.Scope
  alias Sigra.Admin.Users.Detail
  alias Sigra.Admin.Users.Query

  @preview_now ~U[2026-05-14 09:10:00Z]
  @persona_keys [:admin, :alice, :bob, :carol, :dave, :frank, :grace, :morgan, :pat, :zoe]
  @dense_persona_keys [:alice, :bob, :carol, :dave, :frank, :morgan, :pat, :grace, :zoe]
  @long_display_name "Alexandria Penelope Octavia van der Montgomery Tasklane Operations Support"
  @audit_inserted_at %{
    "auth.login.success" => ~U[2026-04-25 12:00:00Z],
    "admin.impersonation.start" => ~U[2026-04-26 12:00:00Z],
    "admin.impersonation.stop" => ~U[2026-04-27 12:00:00Z]
  }
  @story_paths %{
    status: "/admin/storybook/status_mark",
    users: "/admin/storybook/users",
    detail: "/admin/storybook/user_detail",
    audit: "/admin/storybook/user_audit",
    controls: "/admin/storybook/support_controls",
    dave: "/admin/storybook/dave_locked",
    frank: "/admin/storybook/frank_scheduled",
    zoe: "/admin/storybook/zoe_empty",
    no_matches: "/admin/storybook/no_matches"
  }
  @named_detail_copy %{
    dave:
      {"Dave: locked and unconfirmed",
       "At the fixed preview time (May 14, 2026 at 09:10 UTC), Dave's 09:00 lock is active. The mounted detail uses the live 15-minute lockout expiry, so this seeded lock has expired there; his unconfirmed state remains."},
    frank:
      {"Frank: deletion scheduled",
       "Frank's account is scheduled for deletion. Review the actual seeded deletion state before taking action."},
    zoe:
      {"Zoe: empty detail",
       "Zoe is a real confirmed user with no sessions, identities, organizations, or recent audit activity."}
  }

  @doc false
  def mount_case(:alice, ids) do
    subject = fixture_user(:alice, ids)
    actor = fixture_user(:admin, ids)
    return_to = users_path(subject.email)
    events = audit_events(ids)

    %{
      key: :alice,
      actor: actor,
      subject: subject,
      organization: seeded_organization_role(:alice, :acme),
      search_query: subject.email,
      return_to: return_to,
      users_path: return_to,
      detail_path: with_return_to("/admin/users/#{subject.id}", return_to),
      audit_path: with_return_to("/admin/users/#{subject.id}/audit", return_to),
      event_facts: events,
      audit_rows: present_events(events, ids)
    }
  end

  def mount_case(:dave, ids) do
    named_case(:dave, ids, :locked, ["Unconfirmed", "Locked"])
  end

  def mount_case(:frank, ids) do
    named_case(:frank, ids, :deleting, ["Deletion scheduled"])
  end

  def mount_case(:zoe, ids) do
    named_case(:zoe, ids, :active, [])
  end

  def mount_case(:no_matches, _ids) do
    query = "no-such-user@demo.tasklane.test"

    %{
      key: :no_matches,
      search_query: query,
      users_path: users_path(query),
      rows: [],
      result: :filtered_empty
    }
  end

  def mount_case(:morgan_scope, ids) do
    morgan = fixture_user(:morgan, ids)
    organization = seeded_organization_role(:morgan, :acme)

    %{
      key: :morgan_scope,
      subject: morgan,
      organization: organization,
      mounted_path: "/admin/organizations/#{organization.slug}/users/#{morgan.id}"
    }
  end

  def mount_case(case_key, _ids) do
    raise ArgumentError, "unsupported Tasklane review case: #{inspect(case_key)}"
  end

  @doc false
  def story_path(key), do: Map.fetch!(@story_paths, key)

  @doc false
  def preview_case(case_key) when case_key in [:alice, :dave, :frank, :zoe, :morgan_scope] do
    with {:ok, people} <- seeded_people(seeded_keys_for_case(case_key)),
         {:ok, admin_scope} <- fixture_admin_scope(Map.fetch!(people, :admin)),
         ids <- ids_from_people(people),
         projection <- mount_case(case_key, ids),
         subject_id when is_binary(subject_id) <-
           Map.get(projection, :subject, %{}) |> Map.get(:id) do
      config = config!()
      detail = Detail.load!(config, admin_scope, subject_id, now: @preview_now)

      with {:ok, projection} <- actual_case_projection(case_key, projection, detail) do
        audit_rows = Map.get(projection, :audit_rows, detail.recent_audit)
        scope_contrast = if case_key == :alice, do: mount_case(:morgan_scope, ids), else: nil

        {:ok,
         %{
           projection: Map.put(projection, :audit_rows, audit_rows),
           detail: detail,
           admin_scope: admin_scope,
           current_scope: admin_scope.scope,
           page_title: detail.display_name || detail.user.email,
           preview_now: @preview_now,
           scope_contrast: scope_contrast
         }}
      end
    else
      _ -> {:error, :seed_unavailable}
    end
  rescue
    Ecto.NoResultsError -> {:error, :seed_unavailable}
  end

  def preview_case(_case_key), do: {:error, :seed_unavailable}

  @doc false
  def preview_users(case_key) when case_key in [:alice, :no_matches] do
    with {:ok, people} <- seeded_people(seeded_keys_for_case(case_key)),
         {:ok, admin_scope} <- fixture_admin_scope(Map.fetch!(people, :admin)),
         ids <- ids_from_people(people),
         projection <- mount_case(case_key, ids),
         config <- config!(),
         {:ok, {rows, meta, current_params}} <-
           Query.list_users(config, admin_scope, %{"q" => projection.search_query},
             now: @preview_now
           ) do
      {:ok,
       %{
         projection: projection,
         admin_scope: admin_scope,
         current_scope: admin_scope.scope,
         users_assigns: %{
           admin_scope: admin_scope,
           rows: rows,
           meta: meta,
           current_params: current_params,
           summary_stats: Query.summary_stats(config, admin_scope, now: @preview_now),
           lockout_options: lockout_options(config),
           quick_filter_keys: ~w(confirmed mfa passkeys locked deleted needs_review),
           more_filter_keys: ~w(provider registered_from registered_to organization),
           filters_open?: false
         }
       }}
    else
      _ -> {:error, :seed_unavailable}
    end
  end

  def preview_users(:dense) do
    with {:ok, people} <- seeded_people([:admin | @dense_persona_keys]),
         {:ok, admin_scope} <- fixture_admin_scope(Map.fetch!(people, :admin)),
         config <- config!(),
         {:ok, rows} <- list_allowlisted_users(config, admin_scope, @dense_persona_keys),
         rows <- long_identity_override(rows) do
      projection = %{key: :dense, search_query: nil, users_path: "/admin/users"}

      {:ok,
       %{
         projection: projection,
         admin_scope: admin_scope,
         current_scope: admin_scope.scope,
         users_assigns: users_assigns(config, admin_scope, rows, %{})
       }}
    else
      _ -> {:error, :seed_unavailable}
    end
  rescue
    Ecto.NoResultsError -> {:error, :seed_unavailable}
  end

  def preview_users(_case_key), do: {:error, :seed_unavailable}

  @doc false
  def users_render(assigns) do
    assigns
    |> Map.put(:__changed__, nil)
    |> Sigra.Admin.Live.UsersIndexLive.render()
  end

  @doc false
  def audit_events(ids) do
    event_keys = [:admin, :alice]

    ids_by_email =
      Map.new(event_keys, fn key ->
        persona = persona!(key)
        {persona.email, id!(ids, key)}
      end)

    Seeds.support_investigation_audit_events()
    |> Enum.map(fn event ->
      %{
        id: audit_id(event.action),
        action: event.action,
        outcome: event.outcome,
        occurred_at: event.occurred_at,
        inserted_at: Map.fetch!(@audit_inserted_at, event.action),
        actor_id: Map.fetch!(ids_by_email, event.actor),
        effective_user_id: Map.fetch!(ids_by_email, event.email),
        target_id: Map.fetch!(ids_by_email, event.email),
        actor_email: event.actor,
        subject_email: event.email,
        organization: event.org
      }
    end)
    |> Enum.sort_by(&DateTime.to_unix(&1.inserted_at), :desc)
  end

  @doc false
  def detail_render(preview) do
    preview
    |> Map.take([:admin_scope, :current_scope, :detail])
    |> Map.put(:__changed__, nil)
    |> Sigra.Admin.Live.UserShowLive.render()
  end

  @doc false
  def detail_excerpt(assigns) do
    status =
      Sigra.Admin.Components.status_for_user(
        assigns.detail.user,
        assigns.detail.lockout_options
      )

    assigns = Phoenix.Component.assign(assigns, :preview_status, status)

    ~H"""
    <section
      id="tasklane-production-detail-excerpt"
      data-testid="tasklane-production-detail-excerpt"
      class="sg-stack sg-stack--4"
    >
      <header class="sg-page-header">
        <p class="sg-page-kicker">Production user detail excerpt</p>
        <h2 class="sg-page-title" data-testid="tasklane-subject-name">{@detail.display_name}</h2>
        <div class="sg-cluster sg-cluster--2">
          <span data-testid="tasklane-subject-email">{@detail.user.email}</span>
          <code class="sg-code">{@detail.user.id}</code>
        </div>
        <.status_mark status={@preview_status} size={:detail} />
        <div class="sg-cluster sg-cluster--2" aria-label="Additional account states">
          <span
            class="sg-status-pill"
            data-tone={if @detail.identity.confirmed?, do: "ok", else: "warn"}
          >
            {if @detail.identity.confirmed?, do: "Confirmed", else: "Unconfirmed"}
          </span>
          <span :if={@detail.identity.locked?} class="sg-status-pill" data-tone="risk">Locked</span>
          <span
            :if={@detail.identity.deleted? and not is_nil(@detail.user.scheduled_deletion_at)}
            class="sg-status-pill"
            data-tone="warn"
          >
            Deletion scheduled
          </span>
        </div>
        <.notice tone={:info}>
          This excerpt is read-only. Open the mounted detail route to review live actions.
        </.notice>
      </header>

      <section class="sg-detail-grid">
        <section
          class="sg-detail-panel sg-stack sg-stack--3"
          aria-labelledby="tasklane-sessions-heading"
        >
          <h3 id="tasklane-sessions-heading" class="sg-section-heading">Sessions</h3>
          <.empty_state :if={@detail.sessions == []} title="No active sessions">
            <p class="sg-muted sg-text-sm">This user has no active sessions in the current scope.</p>
          </.empty_state>
          <p :if={@detail.sessions != []} class="sg-section-copy">
            {length(@detail.sessions)} active session(s) are available on the mounted detail.
          </p>
        </section>

        <section
          class="sg-detail-panel sg-stack sg-stack--3"
          aria-labelledby="tasklane-identities-heading"
        >
          <h3 id="tasklane-identities-heading" class="sg-section-heading">Identities</h3>
          <.empty_state
            :if={@detail.identities_available? and @detail.identities == []}
            title="No linked identities"
          >
            <p class="sg-muted sg-text-sm">No external identities are associated with this user.</p>
          </.empty_state>
          <p :if={!@detail.identities_available?} class="sg-section-copy">
            Linked identities are not available for this app.
          </p>
          <ul :if={@detail.identities != []} class="sg-list">
            <li :for={identity <- @detail.identities} class="sg-list-row">
              <span class="sg-strong">{identity.provider}</span>
            </li>
          </ul>
        </section>
      </section>

      <section class="sg-card sg-stack sg-stack--3" aria-labelledby="tasklane-organizations-heading">
        <h3 id="tasklane-organizations-heading" class="sg-section-heading">Organizations</h3>
        <.empty_state :if={@detail.organizations == []} title="No organizations">
          <p class="sg-muted sg-text-sm">No organizations are associated with this user.</p>
        </.empty_state>
        <ul :if={@detail.organizations != []} class="sg-list">
          <li
            :for={organization <- @detail.organizations}
            class="sg-list-row sg-cluster sg-cluster--between"
          >
            <span class="sg-meta-value">{organization.organization_name}</span>
            <span class="sg-status-pill">{organization.role}</span>
          </li>
        </ul>
      </section>

      <section class="sg-card sg-stack sg-stack--3" aria-labelledby="tasklane-recent-audit-heading">
        <h3 id="tasklane-recent-audit-heading" class="sg-section-heading">Recent audit</h3>
        <.empty_state :if={@projection.audit_rows == []} title="No recent audit activity">
          <p class="sg-muted sg-text-sm">
            No audit events are associated with this user in the current scope.
          </p>
        </.empty_state>
        <p :if={@projection.key == :alice} class="sg-section-copy" data-testid="tasklane-time-basis">
          Occurred: login, start, stop on Apr 25–27, 2026. The feed below follows descending ingestion time: stop, start, login.
        </p>
        <div class="sg-list">
          <.audit_row :for={row <- @projection.audit_rows} row={row} show_detail />
        </div>
      </section>
    </section>
    """
  end

  @doc false
  def audit_excerpt(assigns) do
    ~H"""
    <section
      id="tasklane-production-audit-excerpt"
      data-testid="tasklane-production-audit-excerpt"
      class="sg-stack sg-stack--3"
    >
      <h2 class="sg-section-heading">Alice's production audit excerpt</h2>
      <p class="sg-section-copy" data-testid="tasklane-audit-time-basis">
        The event facts occurred in login → start → stop order. The production feed below sorts the fixed ingestion times newest first.
      </p>
      <ol data-testid="tasklane-story-audit-order">
        <li :for={row <- @projection.audit_rows}>{row.action}</li>
      </ol>
      <div class="sg-list">
        <.audit_row :for={row <- @projection.audit_rows} row={row} show_detail show_codes />
      </div>
    </section>
    """
  end

  @doc false
  def audit_render(preview) do
    projection = preview.projection

    %{
      __changed__: nil,
      admin_scope: preview.admin_scope,
      detail: preview.detail,
      rows: projection.audit_rows,
      meta: %{previous_page: nil, next_page: nil, current_page: 1},
      current_params: %{},
      return_to: projection.return_to
    }
    |> Sigra.Admin.Live.AuditUserLive.render()
  end

  @doc false
  def named_detail_story(assigns, case_key) when case_key in [:dave, :frank, :zoe] do
    {heading, description} = Map.fetch!(@named_detail_copy, case_key)

    excerpt =
      case assigns.preview do
        preview when is_map(preview) -> detail_excerpt(Map.put(preview, :__changed__, nil))
        _ -> nil
      end

    assigns =
      assigns
      |> Phoenix.Component.assign(:heading, heading)
      |> Phoenix.Component.assign(:description, description)
      |> Phoenix.Component.assign(:excerpt, excerpt)
      |> Phoenix.Component.assign(:case_key, case_key)

    ~H"""
    <main
      id={"tasklane-#{@case_key}-case"}
      data-testid={"tasklane-#{@case_key}-case"}
      class="sg-stack sg-stack--4"
    >
      <h1>{@heading}</h1>
      <p>{@description}</p>

      <nav :if={@preview} class="sg-cluster sg-cluster--2" aria-label="Named case destinations">
        <a href={@preview.projection.users_path} target="_top">
          Search for {@preview.projection.subject.email} in Tasklane
        </a>
        <a
          id={"tasklane-#{@case_key}-mounted-detail"}
          href={@preview.projection.detail_path}
          target="_top"
        >
          Open {@preview.projection.subject.display_name}'s mounted detail in Tasklane
        </a>
      </nav>

      <section :if={@excerpt}>
        {@excerpt}
      </section>

      <section :if={!@excerpt} data-testid="tasklane-fixture-unavailable">
        <h2>Named case data unavailable</h2>
        <p>
          The allowlisted account could not be loaded. This is a preview data issue, not a denial or empty result.
        </p>
        <a href="/admin/storybook/support_investigation">Return to the investigation</a>
      </section>
    </main>
    """
  end

  defp named_case(key, ids, status, warnings) do
    subject = fixture_user(key, ids)

    %{
      key: key,
      subject: subject,
      status: status,
      warnings: warnings,
      users_path: users_path(subject.email),
      detail_path: "/admin/users/#{subject.id}",
      search_query: subject.email
    }
  end

  defp fixture_user(key, ids) do
    persona = persona!(key)
    %{id: id!(ids, key), email: persona.email, display_name: persona.display_name, key: key}
  end

  defp persona!(key) do
    if key in @persona_keys do
      Personas.by_email(Personas.email(Atom.to_string(key))) ||
        raise ArgumentError, "missing allowlisted Tasklane persona #{inspect(key)}"
    else
      raise ArgumentError, "unallowlisted Tasklane persona #{inspect(key)}"
    end
  end

  defp id!(ids, key) when is_map(ids) do
    case Map.fetch(ids, key) do
      {:ok, id} when is_binary(id) ->
        case Ecto.UUID.cast(id) do
          {:ok, normalized} -> normalized
          :error -> raise ArgumentError, "invalid fixture UUID for #{inspect(key)}"
        end

      _ ->
        raise ArgumentError, "missing fixture UUID for #{inspect(key)}"
    end
  end

  defp audit_id("auth.login.success"), do: "storybook-support-login"
  defp audit_id("admin.impersonation.start"), do: "storybook-support-start"
  defp audit_id("admin.impersonation.stop"), do: "storybook-support-stop"

  defp present_events(events, ids) do
    user_ids = Map.new([:admin, :alice], fn key -> {id!(ids, key), persona!(key)} end)
    Presenter.present(events, user_ids)
  end

  defp users_path(query), do: "/admin/users?q=#{URI.encode_www_form(query)}"

  defp with_return_to(path, return_to) do
    path <> "?return_to=" <> URI.encode_www_form(return_to)
  end

  defp seeded_keys_for_case(:alice), do: [:admin, :alice, :morgan]
  defp seeded_keys_for_case(:dave), do: [:admin, :dave]
  defp seeded_keys_for_case(:frank), do: [:admin, :frank]
  defp seeded_keys_for_case(:zoe), do: [:admin, :zoe]
  defp seeded_keys_for_case(:morgan_scope), do: [:admin, :morgan]
  defp seeded_keys_for_case(:no_matches), do: [:admin]
  defp seeded_keys_for_case(_), do: [:admin]

  defp seeded_people(keys) do
    Enum.reduce_while(keys, {:ok, %{}}, fn key, {:ok, people} ->
      persona = persona!(key)

      case Accounts.get_user_by_email(persona.email) do
        %{id: _id} = user -> {:cont, {:ok, Map.put(people, key, user)}}
        nil -> {:halt, {:error, :seed_unavailable}}
      end
    end)
  end

  defp list_allowlisted_users(config, admin_scope, keys) do
    Enum.reduce_while(keys, {:ok, []}, fn key, {:ok, rows} ->
      email = persona!(key).email

      case Query.list_users(config, admin_scope, %{"q" => email}, now: @preview_now) do
        {:ok, {[row], _meta, _params}} -> {:cont, {:ok, [row | rows]}}
        _ -> {:halt, {:error, :seed_unavailable}}
      end
    end)
    |> case do
      {:ok, rows} -> {:ok, Enum.sort_by(rows, &DateTime.to_unix(&1.user.inserted_at), :desc)}
      error -> error
    end
  end

  defp long_identity_override(rows) do
    alice_email = persona!(:alice).email

    Enum.map(rows, fn row ->
      if row.user.email == alice_email do
        row
        |> Map.put(:user, Map.put(row.user, :display_name, @long_display_name))
        |> Map.put(:display_name, @long_display_name)
      else
        row
      end
    end)
  end

  defp users_assigns(config, admin_scope, rows, current_params) do
    %{
      admin_scope: admin_scope,
      rows: rows,
      meta: %{
        total_count: length(rows),
        current_offset: 0,
        total_pages: 1,
        previous_page: nil,
        next_page: nil,
        current_page: 1
      },
      current_params: current_params,
      summary_stats: Query.summary_stats(config, admin_scope, now: @preview_now),
      lockout_options: lockout_options(config),
      quick_filter_keys: ~w(confirmed mfa passkeys locked deleted needs_review),
      more_filter_keys: ~w(provider registered_from registered_to organization),
      filters_open?: false
    }
  end

  defp actual_case_projection(:alice, projection, detail) do
    with {:ok, organization} <- detail_organization(detail, "acme-corp") do
      {:ok, Map.put(projection, :organization, organization)}
    end
  end

  defp actual_case_projection(:morgan_scope, projection, detail) do
    with {:ok, organization} <- detail_organization(detail, "acme-corp") do
      {:ok, Map.put(projection, :organization, organization)}
    end
  end

  defp actual_case_projection(_case_key, projection, _detail), do: {:ok, projection}

  defp detail_organization(detail, slug) do
    case Enum.find(detail.organizations, &(&1.organization_slug == slug)) do
      %{organization_name: name, organization_slug: ^slug, role: role} ->
        case role_atom(role) do
          role when role in [:owner, :admin, :member] ->
            {:ok, %{name: name, slug: slug, role: role}}

          _ ->
            {:error, :seed_unavailable}
        end

      _ ->
        {:error, :seed_unavailable}
    end
  end

  defp role_atom(role) when role in [:owner, :admin, :member], do: role
  defp role_atom("owner"), do: :owner
  defp role_atom("admin"), do: :admin
  defp role_atom("member"), do: :member
  defp role_atom(_), do: nil

  defp ids_from_people(people), do: Map.new(people, fn {key, user} -> {key, user.id} end)

  defp fixture_admin_scope(admin) do
    current_scope = %{user: admin}

    if Example.SigraAdminPolicy.platform_admin?(current_scope) do
      {:ok,
       %Scope{
         mode: :global,
         scope: current_scope,
         organization: nil,
         organization_id: nil,
         organization_slug: nil,
         platform_admin?: true,
         admin_org_ids: Example.SigraAdminPolicy.admin_org_ids(current_scope)
       }}
    else
      {:error, :seed_unavailable}
    end
  end

  defp config! do
    otp_app = Application.get_env(:sigra, :otp_app, :example)

    Application.fetch_env!(:example, :sigra_config)
    |> Keyword.put_new(:otp_app, otp_app)
    |> Sigra.Config.new!()
  end

  defp lockout_options(config) do
    lockout = Map.get(config, :lockout, []) || []

    [
      threshold: Keyword.get(lockout, :threshold, 5),
      duration: Keyword.get(lockout, :duration, 900),
      now: @preview_now
    ]
  end

  defp seeded_organization_role(key, slug) do
    persona = persona!(key)

    role =
      cond do
        persona.org_owner == slug -> :owner
        persona.org_admin == slug -> :admin
        persona.org_member == slug -> :member
        true -> raise ArgumentError, "persona #{inspect(key)} has no #{slug} membership"
      end

    %{name: organization_name(slug), slug: organization_slug(slug), role: role}
  end

  defp organization_name(:acme), do: "Acme Corp"
  defp organization_name(:beta), do: "Beta Labs"
  defp organization_slug(:acme), do: "acme-corp"
  defp organization_slug(:beta), do: "beta-labs"
end
