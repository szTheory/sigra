if Application.compile_env(:example, :storybook_review, false) do
  defmodule ExampleWeb.Storybook.AreaStory do
    @moduledoc false

    use ExampleWeb, :html

    alias ExampleWeb.Components.AdminShell
    alias ExampleWeb.Storybook.Tasklane
    alias Sigra.Admin.Live.{AuditUserLive, UsersIndexLive}

    defmacro __using__(opts) do
      area = Keyword.fetch!(opts, :area)
      scenario = Keyword.fetch!(opts, :scenario)
      title = Keyword.fetch!(opts, :title)

      quote do
        use PhoenixStorybook.Story, :example

        alias ExampleWeb.Storybook.AreaStory

        @impl true
        def container, do: {:iframe, title: unquote(title)}

        @impl true
        def mount(_params, _session, socket),
          do: AreaStory.mount(socket, unquote(area), unquote(scenario))

        @impl true
        defdelegate render(assigns), to: AreaStory

        if unquote(area) == :users_filter_panel do
          @impl true
          def handle_event("toggle_filters", _params, socket),
            do: AreaStory.toggle_filters(socket)
        end
      end
    end

    def mount(socket, area, scenario) do
      {:ok, assign(socket, area: area, data: fixture(area, scenario))}
    end

    def toggle_filters(socket) do
      {:noreply, update(socket, :data, &Map.update!(&1, :filters_open?, fn open? -> !open? end))}
    end

    def render(assigns) do
      ~H"""
      <main class="sg-container sg-admin-content sg-stack sg-stack--4">
        <.product_area :if={@data} area={@area} data={@data} />
        <p :if={!@data}>This preview couldn't load its sample data.</p>
      </main>
      """
    end

    defp product_area(%{area: :user_health} = assigns) do
      ~H"""
      <UsersIndexLive.user_health summary_stats={@data} />
      """
    end

    defp product_area(%{area: :users_results} = assigns) do
      ~H"""
      <UsersIndexLive.user_results {@data} />
      """
    end

    defp product_area(%{area: :users_filter_panel} = assigns) do
      ~H"""
      <UsersIndexLive.filter_panel {@data} />
      """
    end

    defp product_area(%{area: :audit_filter_panel} = assigns) do
      ~H"""
      <AuditUserLive.filter_panel {@data} />
      """
    end

    defp product_area(%{area: :admin_sidebar} = assigns) do
      ~H"""
      <div style="inline-size: min(100%, 16rem)">
        <AdminShell.admin_navigation {@data} />
      </div>
      """
    end

    defp fixture(:admin_sidebar, scenario) do
      case Tasklane.preview_case(:alice) do
        {:ok, preview} -> sidebar_fixture(preview, scenario)
        {:error, :seed_unavailable} -> nil
      end
    end

    defp fixture(:user_health, :typical) do
      case Tasklane.preview_users(:dense) do
        {:ok, %{users_assigns: %{summary_stats: stats}}} -> stats
        {:error, :seed_unavailable} -> nil
      end
    end

    defp fixture(:user_health, :empty), do: health_counts(0, 0, 0)
    defp fixture(:user_health, :one_locked), do: health_counts(1, 1, 0)
    defp fixture(:user_health, :large_directory), do: health_counts(1_284_693, 189, 2_614)

    defp fixture(:users_results, scenario) do
      preview_key =
        case scenario do
          :dense -> :dense
          :single_match -> :alice
          :last_page -> :alice
          :empty -> :no_matches
          :no_matches -> :no_matches
          :rejected_request -> :no_matches
        end

      case Tasklane.preview_users(preview_key) do
        {:ok, %{users_assigns: assigns}} ->
          assigns
          |> Map.take([:admin_scope, :rows, :current_params, :lockout_options, :meta])
          |> results_state(scenario)

        {:error, :seed_unavailable} ->
          nil
      end
    end

    defp fixture(:users_filter_panel, scenario) do
      case Tasklane.preview_users(:alice) do
        {:ok, preview} ->
          {params, expanded?} = users_filters(scenario, preview.projection.search_query)

          %{
            admin_scope: preview.admin_scope,
            organization_directory: Tasklane.organization_directory(),
            current_params: params,
            filters_open?: expanded?
          }

        {:error, :seed_unavailable} ->
          nil
      end
    end

    defp fixture(:audit_filter_panel, scenario) do
      case Tasklane.preview_case(:alice) do
        {:ok, preview} ->
          %{
            admin_scope: preview.admin_scope,
            user_id: preview.projection.subject.id,
            return_to: preview.projection.return_to,
            current_params: audit_filters(scenario, preview.projection.actor.id)
          }

        {:error, :seed_unavailable} ->
          nil
      end
    end

    defp health_counts(total, locked, deleting) do
      %{posture: %{total: total, locked_out: locked, deletion_scheduled: deleting}}
    end

    defp sidebar_fixture(preview, :global),
      do: %{admin_scope: preview.admin_scope, page_title: "Users"}

    defp sidebar_fixture(preview, scenario) do
      organization = preview.projection.organization

      scope = %{
        preview.admin_scope
        | mode: :organization,
          organization: organization,
          organization_slug: organization.slug,
          platform_admin?: scenario == :organization
      }

      %{admin_scope: scope, page_title: "Audit"}
    end

    defp results_state(assigns, :empty), do: %{assigns | current_params: %{}}

    defp results_state(assigns, :rejected_request),
      do: Map.merge(assigns, %{current_params: %{}, meta: nil, list_error: :invalid_link})

    defp results_state(assigns, :last_page) do
      %{
        assigns
        | current_params: %{"page" => "2", "page_size" => "25"},
          meta: %{
            total_count: 26,
            total_pages: 2,
            current_offset: 25,
            current_page: 2,
            previous_page: 1,
            next_page: nil
          }
      }
    end

    defp results_state(assigns, _scenario), do: assigns

    defp users_filters(:initial, _email), do: {%{}, false}

    defp users_filters(:applied, email) do
      {%{
         "q" => email,
         "confirmed" => "true",
         "organization" => "Acme Corp",
         "registered_from" => "2026-05-01",
         "registered_to" => "2026-05-31"
       }, true}
    end

    defp users_filters(:long_search, _email) do
      {%{
         "q" =>
           "aleksandra.wisniewska-kowalczyk+account-recovery@northwind-regional-distribution.example.com"
       }, false}
    end

    defp audit_filters(:applied, actor_id) do
      %{
        "outcome" => "success",
        "actor" => actor_id,
        "action_prefix" => "admin.impersonation",
        "from" => "2026-04-25",
        "to" => "2026-04-27"
      }
    end

    defp audit_filters(scenario, _actor_id) when scenario in [:initial, :rejected_actor], do: %{}
  end
end
