if Application.compile_env(:example, :storybook_review, false) do
  defmodule ExampleWeb.Storybook.TopBarPreview do
    @moduledoc false

    use ExampleWeb, :html

    alias ExampleWeb.Components.AdminShell
    alias ExampleWeb.Storybook.Tasklane

    @long_name "Rhein-Main Kühlkettenlogistik & Internationale Lebensmitteldistribution GmbH"
    @large_directory [
      {"Atlas Cold Storage · Bristol", "atlas-cold-storage-bristol"},
      {"Atlas Cold Storage · Leeds", "atlas-cold-storage-leeds"},
      {"Cairn Medical Logistics", "cairn-medical-logistics"},
      {"Dorset Produce Cooperative", "dorset-produce-cooperative"},
      {"Eastport Freight Services", "eastport-freight-services"},
      {"Fenwick Distribution", "fenwick-distribution"},
      {"Granite Bay Fulfilment", "granite-bay-fulfilment"},
      {"Harbourline Transport", "harbourline-transport"},
      {"Isleway Grocers", "isleway-grocers"},
      {"Junction Rail Logistics", "junction-rail-logistics"},
      {"Kestrel Parcel Network", "kestrel-parcel-network"},
      {"Larchfield Dairy", "larchfield-dairy"},
      {"Meridian Warehouse Services", "meridian-warehouse-services"},
      {"North Quay Couriers", "north-quay-couriers"},
      {"Pinebridge Wholesale", "pinebridge-wholesale"},
      {@long_name, "rhein-main-kuehlkettenlogistik"},
      {"Westgate Packaging", "westgate-packaging"}
    ]

    defmacro __using__(opts) do
      title = Keyword.fetch!(opts, :title)
      scenario = Keyword.fetch!(opts, :scenario)

      quote do
        use PhoenixStorybook.Story, :example

        alias ExampleWeb.Storybook.TopBarPreview

        @impl true
        def container, do: {:iframe, title: unquote(title)}

        @impl true
        def mount(_params, _session, socket), do: TopBarPreview.mount(socket, unquote(scenario))

        @impl true
        defdelegate render(assigns), to: TopBarPreview
      end
    end

    def mount(socket, scenario) do
      case Tasklane.preview_case(:alice) do
        {:ok, preview} ->
          {scope, organizations} = scenario(preview, scenario)

          {:ok, assign(socket, admin_scope: scope, directory: {:preview, organizations})}

        {:error, :seed_unavailable} ->
          {:ok, assign(socket, admin_scope: nil)}
      end
    end

    def render(assigns) do
      ~H"""
      <section
        :if={@admin_scope}
        data-scope={@admin_scope.mode}
        class="sg-storybook-topbar"
      >
        <AdminShell.admin_topbar
          admin_scope={@admin_scope}
          admin_scope_directory={@directory}
          current_scope={@admin_scope.scope}
          storybook_preview
        />
      </section>
      <p :if={!@admin_scope} class="sg-container">This preview couldn't load its sample data.</p>
      """
    end

    defp scenario(preview, :global), do: {preview.admin_scope, seeded_organizations(preview)}
    defp scenario(preview, :single), do: {preview.admin_scope, [preview.projection.organization]}
    defp scenario(preview, :empty), do: {preview.admin_scope, []}
    defp scenario(preview, :outage), do: {preview.admin_scope, :unavailable}

    defp scenario(preview, :organization),
      do:
        {in_organization(preview.admin_scope, preview.projection.organization),
         seeded_organizations(preview)}

    defp scenario(preview, :org_admin) do
      organization = preview.projection.organization
      scope = in_organization(preview.admin_scope, organization)
      current_scope = %{user: preview.scope_contrast.subject}

      {%{
         scope
         | scope: current_scope,
           platform_admin?: false,
           admin_org_ids: [organization.slug]
       }, [organization]}
    end

    defp scenario(preview, :many), do: {preview.admin_scope, large_directory(preview)}

    defp scenario(preview, :recent) do
      {preview.admin_scope,
       %{
         organizations: large_directory(preview),
         recent_slugs: ["beta-labs", "acme-corp", "atlas-cold-storage-leeds"]
       }}
    end

    defp scenario(preview, :five),
      do: {preview.admin_scope, Enum.take(large_directory(preview), 5)}

    defp scenario(preview, :six),
      do: {preview.admin_scope, Enum.take(large_directory(preview), 6)}

    defp scenario(preview, :long_name) do
      organizations = large_directory(preview)
      organization = Enum.find(organizations, &(&1.name == @long_name))
      {in_organization(preview.admin_scope, organization), organizations}
    end

    defp in_organization(scope, organization) do
      %{
        scope
        | mode: :organization,
          organization: organization,
          organization_id: organization.slug,
          organization_slug: organization.slug
      }
    end

    defp seeded_organizations(preview),
      do: [preview.projection.organization, %{name: "Beta Labs", slug: "beta-labs"}]

    defp large_directory(preview) do
      seeded_organizations(preview) ++
        Enum.map(@large_directory, fn {name, slug} ->
          %{name: name, slug: slug}
        end)
    end
  end
end
