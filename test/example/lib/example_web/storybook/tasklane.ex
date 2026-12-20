if Application.compile_env(:example, :storybook_review, false) do
  defmodule ExampleWeb.Storybook.Tasklane do
    @moduledoc false

    use ExampleWeb, :html

    import Ecto.Query, only: [from: 2]
    import Sigra.Admin.Components, only: [audit_row: 1, empty_state: 1, notice: 1, status_mark: 1]

    alias Example.Demo.Personas
    alias Example.Demo.Seeds
    alias Sigra.Admin.Audit.Presenter
    alias Sigra.Admin.Scope

    @preview_now ~U[2026-05-14 09:10:00Z]
    # The sign-in Alice made from her own device 180 seconds before the fixed
    # preview time. The Users row, the audit feed, and the current session all
    # describe this one instant so the three surfaces cannot drift apart.
    @alice_current_sign_in_at ~U[2026-05-14 09:07:00Z]
    @persona_keys [:admin, :alice, :bob, :carol, :dave, :frank, :grace, :morgan, :pat, :zoe]
    @dense_persona_keys [:alice, :bob, :carol, :dave, :frank, :morgan, :pat, :grace, :zoe]
    @long_display_name "Alexandria Penelope Octavia van der Montgomery Tasklane Operations Support"
    @audit_inserted_at %{
      "auth.login.success" => ~U[2026-04-25 12:00:00Z],
      "admin.impersonation.start" => ~U[2026-04-26 12:00:00Z],
      "admin.impersonation.stop" => ~U[2026-04-27 12:00:00Z]
    }
    @story_paths %{
      status: "/storybook/primitives/status_mark",
      activity: "/storybook/patterns/audit_activity",
      users: "/storybook/screens/users/filtered_results",
      detail_screen: "/storybook/screens/user_detail",
      detail: "/storybook/areas/user_detail/user_detail",
      audit: "/storybook/screens/user_audit",
      sessions: "/storybook/screens/user_sessions/sessions",
      sessions_revoke_session: "/storybook/screens/user_sessions/revoke_session_confirmation",
      sessions_revoke_all: "/storybook/screens/user_sessions/revoke_all_confirmation",
      sessions_after_revocation: "/storybook/screens/user_sessions/after_revocation",
      dense_users: "/storybook/screens/users/dense_results",
      user_health: "/storybook/areas/user_health/typical",
      users_filters: "/storybook/areas/users_filter_panel/initial",
      results: "/storybook/areas/users_results/dense",
      dave: "/storybook/areas/user_detail/dave_locked",
      frank: "/storybook/areas/user_detail/frank_scheduled",
      zoe: "/storybook/areas/user_detail/zoe_empty",
      no_matches: "/storybook/screens/users/no_matches"
    }
    # Snapshot time is fixed at 2026-05-14 09:10 UTC. The live detail applies a
    # 15-minute lockout expiry, so Dave's 09:00 lock has expired there while the
    # unconfirmed state remains.
    @named_detail_copy %{
      dave:
        {"Dave: locked and unconfirmed",
         "Dave is locked out after repeated failed sign-ins. His email is still unconfirmed."},
      frank:
        {"Frank: deletion scheduled", "Frank's account is scheduled for deletion."},
      zoe:
        {"Zoe: empty detail",
         "Zoe's account is confirmed, with no sessions, identities, organizations, or activity yet."}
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

    def mount_case(:alice_sessions, ids) do
      mount_case(:alice, ids)
      |> Map.put(:key, :alice_sessions)
      |> Map.put(:sessions, preview_sessions())
    end

    def mount_case(:alice_sessions_after_revocation, ids) do
      mount_case(:alice, ids)
      |> Map.put(:key, :alice_sessions_after_revocation)
      |> Map.put(:sessions, [])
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
    def story_iframe_path(key) do
      story_path(key)
      |> String.replace_prefix("/storybook/", "/storybook/iframe/")
    end

    @doc false
    def user_detail_breadcrumbs(preview) do
      [
        %{label: "Users", href: preview.projection.users_path},
        %{label: preview.projection.subject.email}
      ]
    end

    @doc false
    def user_audit_breadcrumbs(preview) do
      [
        %{label: "Users", href: preview.projection.users_path},
        %{label: preview.projection.subject.email, href: preview.projection.detail_path},
        %{label: "Audit"}
      ]
    end

    @doc false
    def sessions_breadcrumbs(preview) do
      [
        %{label: "Users", href: preview.projection.users_path},
        %{label: preview.projection.subject.email, href: preview.projection.detail_path},
        %{label: "Sessions"}
      ]
    end

    @doc false
    def sessions_render(preview, confirm_action \\ nil) do
      %{
        __changed__: nil,
        admin_scope: preview.admin_scope,
        current_scope: preview.current_scope,
        detail: preview.detail,
        confirm_action: confirm_action
      }
      |> Sigra.Admin.Live.UserSessionsLive.render()
    end

    @doc false
    def sessions_confirm_action(preview, :revoke_session) do
      case Enum.find(preview.detail.sessions, &(&1.ip == "203.0.113.47")) do
        nil ->
          nil

        session ->
          Sigra.Admin.Live.UserSessionsLive.confirm_action(
            preview.detail,
            :revoke_session,
            session.hashed_token
          )
      end
    end

    def sessions_confirm_action(%{detail: %{sessions: []}}, :revoke_all_sessions), do: nil

    def sessions_confirm_action(preview, :revoke_all_sessions) do
      Sigra.Admin.Live.UserSessionsLive.confirm_action(preview.detail, :revoke_all_sessions)
    end

    @doc false
    def preview_case(case_key)
        when case_key in [
               :alice,
               :dave,
               :frank,
               :zoe,
               :morgan_scope,
               :alice_sessions,
               :alice_sessions_after_revocation
             ] do
      config = config!()

      with {:ok, ids} <- seeded_ids(config, seeded_keys_for_case(case_key)) do
        preview_case_from_ids(case_key, ids)
      end
    end

    def preview_case(_case_key), do: {:error, :seed_unavailable}

    @doc false
    def preview_users(case_key) when case_key in [:alice, :no_matches] do
      config = config!()

      with {:ok, ids} <- seeded_ids(config, users_seeded_keys(case_key)) do
        preview_users_from_ids(case_key, ids)
      end
    rescue
      ArgumentError -> {:error, :seed_unavailable}
    end

    def preview_users(:dense) do
      config = config!()

      with {:ok, ids} <- seeded_ids(config, users_seeded_keys(:dense)) do
        preview_users_from_ids(:dense, ids)
      end
    rescue
      ArgumentError -> {:error, :seed_unavailable}
    end

    def preview_users(_case_key), do: {:error, :seed_unavailable}

    @doc false
    def organization_directory do
      {:preview,
       for(
         key <- [:acme, :beta],
         do: %{name: organization_name(key), slug: organization_slug(key)}
       )}
    end

    @doc false
    def preview_case_from_ids(case_key, ids)
        when case_key in [
               :alice,
               :dave,
               :frank,
               :zoe,
               :morgan_scope,
               :alice_sessions,
               :alice_sessions_after_revocation
             ] and is_map(ids) do
      admin = fixture_user(:admin, ids)

      with {:ok, admin_scope} <- fixture_admin_scope(admin) do
        projection = mount_case(case_key, ids)
        projection = Map.put_new(projection, :audit_rows, [])
        detail = fixture_detail(case_key, projection)
        scope_contrast = if case_key == :alice, do: mount_case(:morgan_scope, ids), else: nil

        {:ok,
         %{
           projection: projection,
           detail: detail,
           admin_scope: admin_scope,
           current_scope: admin_scope.scope,
           page_title: detail.display_name,
           preview_now: @preview_now,
           scope_contrast: scope_contrast
         }}
      end
    rescue
      ArgumentError -> {:error, :seed_unavailable}
    end

    def preview_case_from_ids(_case_key, _ids), do: {:error, :seed_unavailable}

    @doc false
    def preview_users_from_ids(case_key, ids)
        when case_key in [:alice, :no_matches, :dense] and is_map(ids) do
      admin = fixture_user(:admin, ids)

      with {:ok, admin_scope} <- fixture_admin_scope(admin) do
        projection = users_projection(case_key, ids)
        rows = users_rows(case_key, ids)
        current_params = if case_key == :dense, do: %{}, else: %{"q" => projection.search_query}

        {:ok,
         %{
           projection: projection,
           admin_scope: admin_scope,
           current_scope: admin_scope.scope,
           users_assigns: users_assigns(admin_scope, rows, current_params)
         }}
      end
    rescue
      ArgumentError -> {:error, :seed_unavailable}
    end

    def preview_users_from_ids(_case_key, _ids), do: {:error, :seed_unavailable}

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

      seeded_events =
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

      (seeded_events ++ recent_activity_events(ids))
      |> Enum.sort_by(&DateTime.to_unix(&1.inserted_at), :desc)
    end

    # The two sign-ins the Suspected Compromise story is about, plus the alert the
    # product emits for the unrecognized one. Alice's own 09:07 sign-in is the
    # current session; 203.0.113.47 signed in at 07:10 and the suspicious-login
    # email for it is what she forwarded to support.
    defp recent_activity_events(ids) do
      alice_id = id!(ids, :alice)

      [
        %{
          id: "storybook-support-signin-recognized",
          action: "auth.login.success",
          outcome: "success",
          inserted_at: @alice_current_sign_in_at,
          occurred_at: @alice_current_sign_in_at,
          actor_id: alice_id,
          effective_user_id: alice_id,
          target_id: alice_id,
          actor_email: persona!(:alice).email,
          subject_email: persona!(:alice).email,
          organization: :acme
        },
        %{
          id: "storybook-support-signin-unrecognized",
          action: "auth.login.success",
          outcome: "success",
          inserted_at: ~U[2026-05-14 07:10:12Z],
          occurred_at: ~U[2026-05-14 07:10:12Z],
          actor_id: alice_id,
          effective_user_id: alice_id,
          target_id: alice_id,
          actor_email: persona!(:alice).email,
          subject_email: persona!(:alice).email,
          organization: :acme
        },
        %{
          id: "storybook-support-suspicious",
          action: "security.suspicious_login",
          outcome: "failure",
          inserted_at: ~U[2026-05-14 07:10:13Z],
          occurred_at: ~U[2026-05-14 07:10:13Z],
          actor_id: alice_id,
          effective_user_id: alice_id,
          target_id: alice_id,
          actor_email: persona!(:alice).email,
          subject_email: persona!(:alice).email,
          organization: :acme
        }
      ]
    end

    @doc false
    def detail_render(preview) do
      preview
      |> Map.take([:admin_scope, :current_scope, :detail])
      |> Map.put(:return_to, preview.projection.return_to)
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
          <p class="sg-page-kicker">User detail excerpt</p>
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
            Newest first: Alice's 09:07 sign-in, the 07:10 sign-in from 203.0.113.47 that her email reports, then the April support activity.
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
        <h2 class="sg-section-heading">Alice's recent audit activity</h2>
        <p class="sg-section-copy" data-testid="tasklane-audit-time-basis">
          These events are shown newest first.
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
        class="sg-container sg-admin-content sg-stack sg-stack--4"
      >
        <h1 class="sg-page-title">{@heading}</h1>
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
          <h2>Preview unavailable</h2>
          <p>
            This preview couldn't load its sample data.
          </p>
          <a href="/storybook/user_flows/support_investigations/sign_in_investigation" target="_top">
            Return to the investigation
          </a>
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

      %{
        id: id!(ids, key),
        email: persona.email,
        display_name: persona.display_name,
        inserted_at: fixture_inserted_at(key),
        confirmed_at: if(persona.confirmed, do: @preview_now, else: nil),
        locked_at: if(persona.locked, do: DateTime.add(@preview_now, -600, :second), else: nil),
        failed_login_attempts: if(persona.locked, do: 5, else: 0),
        deleted_at: if(persona.scheduled_deletion, do: @preview_now, else: nil),
        scheduled_deletion_at:
          if(persona.scheduled_deletion, do: DateTime.add(@preview_now, 30 * 86_400, :second)),
        key: key
      }
    end

    defp fixture_detail(case_key, projection) do
      user = projection.subject
      persona = persona!(projection.subject.key)
      lockout_options = lockout_options()
      sessions = Map.get(projection, :sessions, [])

      organizations =
        case Map.get(projection, :organization) do
          %{name: name, slug: slug, role: role} ->
            [%{organization_name: name, organization_slug: slug, role: Atom.to_string(role)}]

          _ ->
            []
        end

      %{
        user: user,
        display_name: persona.display_name,
        identities_available?: true,
        copy_overrides: %{},
        extra_detail_sections: [],
        scope_label: "Global user operations",
        lockout_options: lockout_options,
        identity: %{
          email: user.email,
          display_name: persona.display_name,
          confirmed?: persona.confirmed,
          locked?:
            Sigra.Lockout.locked?(Map.put_new(user, :failed_login_attempts, 0), lockout_options),
          deleted?: not is_nil(user.deleted_at),
          inserted_at: user.inserted_at
        },
        sessions: sessions,
        security: %{
          mfa_status: %{enabled: persona.totp},
          passkeys: [],
          passkey_count: if(persona.passkey, do: 1, else: 0)
        },
        identities: [],
        organizations: organizations,
        recent_audit: if(case_key == :alice, do: Map.get(projection, :audit_rows, []), else: []),
        danger_zone: %{
          revoke_all_sessions?: sessions != [],
          impersonation_target_label: persona.display_name
        }
      }
    end

    defp fixture_inserted_at(key) do
      index = Enum.find_index(@persona_keys, &(&1 == key)) || 0
      DateTime.add(@preview_now, -index * 86_400, :second)
    end

    # A persona's last activity comes from that persona's own fixture data. Alice
    # is the only persona with a session fixture, so only she has one; "None
    # recorded" stays the honest answer for every other persona.
    defp fixture_last_active_at(:alice), do: @alice_current_sign_in_at
    defp fixture_last_active_at(_key), do: nil

    # Synthetic session rows for the Suspected Compromise flow. The documentation
    # ranges 198.51.100.0/24 and 203.0.113.0/24 keep the previews free of real
    # account data; 203.0.113.47 is the unrecognized device.
    defp preview_sessions do
      [
        preview_session(
          "198.51.100.24",
          :standard,
          DateTime.diff(@alice_current_sign_in_at, @preview_now, :second),
          "session-current"
        ),
        preview_session("203.0.113.47", :standard, -7_200, "session-unrecognized"),
        preview_session("198.51.100.24", :remember_me, -86_400, "session-remembered")
      ]
    end

    defp preview_session(ip, type, seconds_ago, id) do
      %Sigra.Session{
        id: id,
        user_id: nil,
        hashed_token: "storybook-" <> id,
        type: type,
        ip: ip,
        last_active_at: DateTime.add(@preview_now, seconds_ago, :second),
        inserted_at: DateTime.add(@preview_now, seconds_ago - 60, :second)
      }
    end

    defp persona!(key) do
      if key in @persona_keys do
        Personas.by_email(Personas.email(Atom.to_string(key))) ||
          raise ArgumentError, "missing Tasklane persona #{inspect(key)}"
      else
        raise ArgumentError, "unsupported Tasklane persona #{inspect(key)}"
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
    defp seeded_keys_for_case(:alice_sessions), do: [:admin, :alice]
    defp seeded_keys_for_case(:alice_sessions_after_revocation), do: [:admin, :alice]
    defp seeded_keys_for_case(:dave), do: [:admin, :dave]
    defp seeded_keys_for_case(:frank), do: [:admin, :frank]
    defp seeded_keys_for_case(:zoe), do: [:admin, :zoe]
    defp seeded_keys_for_case(:morgan_scope), do: [:admin, :morgan]
    defp seeded_keys_for_case(:no_matches), do: [:admin]
    defp seeded_keys_for_case(:dense), do: [:admin | @dense_persona_keys]
    defp seeded_keys_for_case(_), do: [:admin]

    defp users_seeded_keys(:alice), do: [:admin, :alice]
    defp users_seeded_keys(:no_matches), do: [:admin]
    defp users_seeded_keys(:dense), do: [:admin | @dense_persona_keys]

    defp seeded_ids(config, keys) do
      repo = Map.fetch!(config, :repo)

      Enum.reduce_while(keys, {:ok, %{}}, fn key, {:ok, ids} ->
        email = persona!(key).email

        query =
          from(user in Example.Accounts.User,
            where: user.email == ^email,
            select: user.id
          )

        case repo.one(query) do
          id when is_binary(id) -> {:cont, {:ok, Map.put(ids, key, id)}}
          _ -> {:halt, {:error, :seed_unavailable}}
        end
      end)
    end

    defp users_projection(:alice, ids), do: mount_case(:alice, ids)
    defp users_projection(:no_matches, ids), do: mount_case(:no_matches, ids)

    defp users_projection(:dense, _ids),
      do: %{key: :dense, search_query: nil, users_path: "/admin/users"}

    defp users_rows(:alice, ids), do: [fixture_user_row(:alice, ids)]
    defp users_rows(:no_matches, _ids), do: []

    defp users_rows(:dense, ids) do
      @dense_persona_keys
      |> Enum.map(&fixture_user_row(&1, ids))
      |> long_identity_override()
    end

    defp fixture_user_row(key, ids) do
      persona = persona!(key)
      user = fixture_user(key, ids)
      organizations = persona_organization_names(persona)

      %{
        user: user,
        display_name: persona.display_name,
        last_active_at: fixture_last_active_at(key),
        has_mfa: persona.totp,
        passkey_count: if(persona.passkey, do: 1, else: 0),
        organization_count: length(organizations),
        organization_summary:
          if(organizations == [], do: "No organizations", else: Enum.join(organizations, ", ")),
        extra_badges: [],
        extra_columns: []
      }
    end

    defp persona_organization_names(persona) do
      [:org_owner, :org_admin, :org_member]
      |> Enum.map(&Map.get(persona, &1))
      |> Enum.reject(&is_nil/1)
      |> Enum.uniq()
      |> Enum.map(&organization_name/1)
      |> Enum.sort()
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

    defp users_assigns(admin_scope, rows, current_params) do
      %{
        admin_scope: admin_scope,
        admin_scope_directory: organization_directory(),
        rows: rows,
        list_error: nil,
        meta: %{
          total_count: length(rows),
          current_offset: 0,
          total_pages: 1,
          previous_page: nil,
          next_page: nil,
          current_page: 1
        },
        current_params: current_params,
        summary_stats: fixture_summary_stats(),
        lockout_options: lockout_options(),
        more_filter_keys: ~w(provider registered_from registered_to organization),
        filters_open?: false
      }
    end

    defp fixture_summary_stats do
      personas = Enum.map(@persona_keys, &persona!/1)

      %{
        posture: %{
          total: length(personas),
          confirmed: Enum.count(personas, & &1.confirmed),
          mfa_enabled: Enum.count(personas, & &1.totp),
          passkey_users: Enum.count(personas, & &1.passkey),
          locked_out: Enum.count(personas, & &1.locked),
          deletion_scheduled: Enum.count(personas, & &1.scheduled_deletion)
        }
      }
    end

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

    defp lockout_options, do: [threshold: 5, duration: 900, now: @preview_now]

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
end
