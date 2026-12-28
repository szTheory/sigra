defmodule Sigra.Admin.OrganizationDirectory do
  @moduledoc false

  import Ecto.Query

  @limit 12

  def search(directory, scope, term, only_slug \\ nil)

  def search({:preview, :unavailable}, _scope, _query, _only_slug), do: :unavailable

  def search({:preview, %{organizations: fixtures}}, scope, request, only_slug),
    do: search({:preview, fixtures}, scope, request, only_slug)

  def search({:preview, fixtures}, _scope, {:recent, slugs}, nil),
    do: fixtures |> Enum.filter(&(&1.slug in slugs)) |> page()

  def search({:preview, fixtures}, _scope, term, only_slug) do
    term = String.downcase(term)

    fixtures
    |> Enum.filter(fn org ->
      (is_nil(only_slug) or org.slug == only_slug) and
        (String.contains?(String.downcase(org.name), term) or String.contains?(org.slug, term))
    end)
    |> Enum.sort_by(&{String.downcase(&1.name), &1.slug})
    |> Enum.take(@limit + 1)
    |> page()
  end

  def search({context, policy}, scope, term, only_slug) do
    config = context.__sigra_org_config__()

    # Re-read host policy on lookup so an open page cannot list a revoked scope.
    query = active_organizations(config)

    query =
      if policy.platform_admin?(scope.scope) == true do
        query
      else
        restrict_organizations(query, policy.admin_org_ids(scope.scope))
      end

    query
    |> restrict_slug(only_slug)
    |> search_organizations(term)
    |> order_by([o], [fragment("lower(?)", o.name), o.slug])
    |> select([o], %{name: o.name, slug: o.slug})
    |> limit(^(@limit + 1))
    |> config.repo.all()
    |> page()
  rescue
    DBConnection.ConnectionError -> :unavailable
  end

  def active_organizations(config),
    do: from(o in config.schemas.organization, where: is_nil(o.deleted_at))

  def restrict_organizations(query, ids) when is_list(ids), do: where(query, [o], o.id in ^ids)
  def restrict_organizations(query, _invalid_ids), do: where(query, false)

  defp restrict_slug(query, nil), do: query
  defp restrict_slug(query, slug), do: where(query, [o], o.slug == ^slug)

  defp search_organizations(query, ""), do: query

  defp search_organizations(query, {:recent, slugs}), do: where(query, [o], o.slug in ^slugs)

  defp search_organizations(query, term) do
    where(
      query,
      [o],
      fragment("strpos(lower(?), lower(?)) > 0", o.name, ^term) or
        fragment("strpos(lower(?), lower(?)) > 0", o.slug, ^term)
    )
  end

  defp page(orgs), do: {:ok, Enum.take(orgs, @limit), length(orgs) > @limit}
end
