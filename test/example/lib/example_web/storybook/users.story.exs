defmodule ExampleWeb.Storybook.Users do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  import ExampleWeb.Components.AdminShell, only: [admin_shell: 1]

  alias Sigra.Admin.Live.UsersIndexLive
  alias Sigra.Admin.Scope

  @confirmed_at ~U[2026-03-02 10:05:00Z]
  @registered_at ~U[2026-03-02 10:00:00Z]
  @last_active_at ~U[2026-05-14 08:12:00Z]
  @older_active_at ~U[2026-05-12 16:40:00Z]
  @locked_at ~U[2026-05-15 11:50:00Z]
  @deleted_at ~U[2026-05-10 09:00:00Z]
  @lockout_now ~U[2026-05-15 12:00:00Z]

  @active_id "00000000-0000-4000-8000-000000000002"
  @unconfirmed_id "00000000-0000-4000-8000-000000000003"
  @locked_id "00000000-0000-4000-8000-000000000004"
  @scheduled_deletion_id "00000000-0000-4000-8000-000000000005"
  @fixture_actor_id "00000000-0000-4000-8000-000000000001"

  @impl true
  def doc, do: "A fixed, synthetic catalog rendered by the production Users LiveView."

  @impl true
  def container, do: {:iframe, title: "Tasklane Users preview"}

  @impl true
  def mount(_params, _session, socket) do
    admin_scope = fixture_admin_scope()

    {:ok,
     Phoenix.Component.assign(socket,
       review_admin_scope: admin_scope,
       fixture_assigns: fixture_assigns(admin_scope)
     )}
  end

  @impl true
  def handle_event("toggle_filters", _params, socket) do
    {:noreply,
     Phoenix.Component.update(socket, :fixture_assigns, fn fixture ->
       Map.update!(fixture, :filters_open?, &(!&1))
     end)}
  end

  @impl true
  def render(assigns) do
    users_rendered =
      assigns.fixture_assigns
      |> Map.put(:__changed__, nil)
      |> UsersIndexLive.render()

    assigns = Phoenix.Component.assign(assigns, :users_rendered, users_rendered)

    ~H"""
    <.admin_shell
      admin_scope={@review_admin_scope}
      page_title="Users"
    >
      <nav class="sg-cluster sg-cluster--end" aria-label="Tasklane navigation">
        <a
          id="storybook-open-users"
          data-testid="storybook-open-users"
          class="sg-btn sg-btn--secondary sg-btn--sm"
          href="/admin/users"
          target="_top"
        >
          Open Users in Tasklane
        </a>
      </nav>
      {@users_rendered}
    </.admin_shell>
    """
  end

  defp fixture_assigns(admin_scope) do
    %{
      admin_scope: admin_scope,
      rows: [
        index_row(
          @active_id,
          "active.user@demo.tasklane.test",
          %{
            confirmed_at: @confirmed_at
          },
          %{
            last_active_at: @last_active_at,
            has_mfa: true,
            passkey_count: 1,
            organization_count: 1,
            organization_summary: "Tasklane Demo Org"
          }
        ),
        index_row(
          @unconfirmed_id,
          "unconfirmed.user@demo.tasklane.test",
          %{confirmed_at: nil},
          %{}
        ),
        index_row(
          @locked_id,
          "locked.user@demo.tasklane.test",
          %{confirmed_at: @confirmed_at, locked_at: @locked_at, failed_login_attempts: 5},
          %{last_active_at: @older_active_at}
        ),
        index_row(
          @scheduled_deletion_id,
          "deletion.user@demo.tasklane.test",
          %{
            confirmed_at: @confirmed_at,
            deleted_at: @deleted_at,
            scheduled_deletion_at: @deleted_at
          },
          %{}
        )
      ],
      meta: %{
        total_count: 4,
        current_offset: 0,
        total_pages: 1,
        previous_page: nil,
        next_page: nil,
        current_page: 1
      },
      current_params: %{},
      lockout_options: [threshold: 5, duration: 900, now: @lockout_now],
      summary_stats: %{
        posture: %{
          total: 4,
          confirmed: 3,
          mfa_enabled: 1,
          passkey_users: 1,
          locked_out: 1,
          deletion_scheduled: 1
        },
        growth: %{new_this_week: 0, new_this_month: 1},
        activity: %{available?: false, active_this_week: nil, active_this_month: nil}
      },
      quick_filter_keys: ~w(confirmed mfa passkeys locked deleted needs_review),
      more_filter_keys: ~w(provider registered_from registered_to organization),
      filters_open?: false
    }
  end

  defp fixture_admin_scope do
    %Scope{
      mode: :global,
      scope: %{
        user: %{
          id: @fixture_actor_id,
          email: "admin@demo.tasklane.test"
        }
      },
      organization: nil,
      organization_id: nil,
      organization_slug: nil,
      platform_admin?: true,
      admin_org_ids: []
    }
  end

  defp index_row(id, email, user_overrides, row_overrides) do
    user =
      Map.merge(
        %{
          id: id,
          email: email,
          display_name: nil,
          confirmed_at: @confirmed_at,
          locked_at: nil,
          deleted_at: nil,
          scheduled_deletion_at: nil,
          failed_login_attempts: 0,
          inserted_at: @registered_at
        },
        user_overrides
      )

    Map.merge(
      %{
        user: user,
        display_name: nil,
        last_active_at: nil,
        has_mfa: false,
        passkey_count: 0,
        organization_count: 0,
        organization_summary: "No organizations",
        extra_badges: [],
        extra_columns: []
      },
      row_overrides
    )
  end
end
