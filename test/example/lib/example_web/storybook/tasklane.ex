defmodule ExampleWeb.Storybook.Tasklane do
  @moduledoc false

  use ExampleWeb, :html

  alias Example.Accounts
  alias Example.Demo.Personas
  alias Example.Demo.Seeds
  alias Sigra.Admin.Audit.Presenter
  alias Sigra.Admin.Scope
  alias Sigra.Admin.Users.Detail
  alias Sigra.Admin.Users.Query

  @preview_now ~U[2026-05-14 09:10:00Z]
  @persona_keys [:admin, :alice, :dave, :frank, :morgan, :zoe]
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
      organization: %{name: "Acme Corp", slug: "acme", role: :member},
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

    %{
      key: :morgan_scope,
      subject: morgan,
      organization: %{name: "Acme Corp", slug: "acme", role: :admin},
      mounted_path: "/admin/organizations/acme/users/#{morgan.id}"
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

      {:ok,
       %{
         projection: projection,
         detail: detail,
         admin_scope: admin_scope,
         current_scope: admin_scope.scope,
         page_title: detail.display_name || detail.user.email,
         preview_now: @preview_now,
         scope_contrast: mount_case(:morgan_scope, ids)
       }}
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
  def detail_case_story(assigns) do
    ~H"""
    <div id="tasklane-detail-case" data-testid="tasklane-detail-case">
      <nav class="sg-cluster sg-cluster--end" aria-label="Tasklane investigation">
        <a class="sg-btn sg-btn--secondary sg-btn--sm" href={@projection.users_path} target="_top">
          Return to filtered Users
        </a>
        <a class="sg-btn sg-btn--secondary sg-btn--sm" href={@projection.audit_path} target="_top">
          Open audit in Tasklane
        </a>
      </nav>
      {@product_rendered}
    </div>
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
end
