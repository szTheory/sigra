defmodule Sigra.Planning.Phase272GeneratedAuthInventoryTest do
  use ExUnit.Case, async: true

  @root Path.expand("../../..", __DIR__)
  @phase Path.join(@root, ".planning/phases/272-generated-auth-inventory-and-sign-in")
  @inventory Path.join(@phase, "272-AUTH-INVENTORY.md")
  @evidence_path Path.join(@phase, "272-AUTH-EVIDENCE.json")
  @pending_todo Path.join(
                  @root,
                  ".planning/todos/pending/2026-11-13-passkey-options-email-existence-oracle.md"
                )
  @completed_todo Path.join(
                    @root,
                    ".planning/todos/completed/2026-11-13-passkey-options-email-existence-oracle.md"
                  )
  @public_surfaces Path.join(@root, "test/fixtures/brand/public-surfaces.json")
  @passkey_controller_test Path.join(
                             @root,
                             "test/example/test/example_web/controllers/passkey_session_controller_test.exs"
                           )

  @registry_contract Path.join(@root, "test/sigra/brand/name_clearance_test.exs")
  @golden_router Path.join(
                   @root,
                   "test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/router.ex"
                 )

  # Mirrors Mix.Tasks.Sigra.Install.build_binding/4 and the installer test
  # binding contract in test/sigra/install/features/core_test.exs.
  @binding [
    otp_app: :my_app,
    context_alias: "Accounts",
    context_module: "MyApp.Accounts",
    schema_module: "MyApp.Accounts.User",
    schema_alias: "User",
    table_name: "users",
    web_module: "MyAppWeb",
    app_module: "MyApp",
    app_name: "MyApp",
    from_email: "noreply@example.com",
    log_in_url: "/users/log_in",
    reset_password_url: "http://localhost:4000/users/reset-password",
    settings_url: "http://localhost:4000/users/settings",
    repo_module: "MyApp.Repo",
    binary_id: true,
    adapter: :postgres
  ]

  @installer_defaults [
    live: true,
    api: false,
    jwt: false,
    binary_id: true,
    organizations: true,
    passkeys: true,
    admin: true
  ]

  @tag :auth_inventory_topology
  test "passkey options topology matches the enabled injection and installed-host golden router" do
    evidence = evidence_for!("AUTH-SOURCE-PASSKEY-OPTIONS")
    inventory = File.read!(@inventory)
    enabled_opts = @installer_defaults

    passkey_routes = rendered_routes(enabled_opts, Sigra.Install.Features.Passkeys)
    golden_routes = @golden_router |> File.read!() |> routes_from_source()

    assert Sigra.Install.Features.Passkeys.enabled?(enabled_opts)

    assert route =
             Enum.find(
               passkey_routes,
               &(&1.method == "POST" and &1.path == "/users/log_in/passkey/options")
             )

    assert route.action == ":passkey_authentication_options"
    assert route.controller == "SessionController"
    assert route.scope_alias == "MyAppWeb"
    assert Enum.any?(golden_routes, &same_route?(&1, route))

    injection = passkeys_router_injection(enabled_opts)

    assert injection =~
             "pipe_through [:browser, :require_passkeys_capability, :redirect_if_user_is_authenticated]"

    assert evidence["type"] == "source_contract"
    assert inventory =~ "`POST /users/log_in/passkey/options`"
    assert inventory =~ "GH-PASSKEY-OPTIONS-27201"
    assert inventory =~ "EXAMPLE-PASSKEY-OPTIONS"
  end

  @tag :auth_inventory_topology
  test "all installer branches reconcile with rendered route topology and the installed golden router" do
    topology = load_topology!()
    groups = Map.new(topology["route_groups"], &{&1["id"], &1})
    branches = topology["branches"]

    group_ids = Enum.map(topology["route_groups"], & &1["id"])
    assert length(group_ids) == length(Enum.uniq(group_ids))

    Enum.each(topology["route_groups"], fn group ->
      assert is_binary(group["scope"])
      assert is_list(group["gate"])
      assert is_binary(group["mount"])
      assert is_binary(group["availability"])
      assert is_list(group["templates"]) and group["templates"] != []
      assert is_list(group["route_keys"]) and group["route_keys"] != []
      assert length(group["route_keys"]) == length(Enum.uniq(group["route_keys"]))
    end)

    expected_branch_ids =
      ~w(admin_off api_enabled controller_mode default jwt_enabled organizations_off passkeys_off)

    assert Enum.map(branches, & &1["id"]) |> Enum.sort() == expected_branch_ids

    Enum.each(branches, fn branch ->
      expected_keys =
        branch["groups"]
        |> Enum.flat_map(fn group_id ->
          assert Map.has_key?(groups, group_id), "unknown topology group #{group_id}"
          Map.fetch!(groups, group_id)["route_keys"]
        end)

      actual_keys = routes_for(branch_options(branch)) |> Enum.map(&route_key/1)

      assert length(actual_keys) == length(Enum.uniq(actual_keys)),
             "duplicate rendered route key in branch #{branch["id"]}"

      assert length(expected_keys) == length(Enum.uniq(expected_keys)),
             "duplicate topology route key in branch #{branch["id"]}"

      assert MapSet.new(actual_keys) == MapSet.new(expected_keys),
             "topology drift in branch #{branch["id"]}; missing=#{inspect(expected_keys -- actual_keys)} stale=#{inspect(actual_keys -- expected_keys)}"
    end)

    default =
      Enum.find(branches, &(&1["id"] == "default")) || flunk("default topology branch is missing")

    golden_routes =
      @golden_router
      |> File.read!()
      |> routes_from_source()

    golden_auth_keys = golden_routes |> Enum.filter(&auth_route?/1) |> Enum.map(&route_key/1)

    expected_non_auth_keys =
      topology["non_auth_golden_router_rows"] |> Enum.map(& &1["key"]) |> Enum.sort()

    actual_non_auth_keys =
      golden_routes |> Enum.reject(&auth_route?/1) |> Enum.map(&route_key/1) |> Enum.sort()

    actual_default_keys = routes_for(branch_options(default)) |> Enum.map(&route_key/1)
    assert MapSet.new(actual_default_keys) == MapSet.new(golden_auth_keys)
    assert actual_non_auth_keys == expected_non_auth_keys
  end

  @tag :auth_inventory_topology
  test "mismatched fixture, configuration, or proof type cannot qualify as generated-host evidence" do
    receipt = evidence_for!("GH-PASSKEY-OPTIONS-27201")
    example = evidence_for!("EXAMPLE-PASSKEY-OPTIONS")
    expected_config = evidence_config(@installer_defaults)

    assert qualifies_generated_host?(receipt, expected_config)
    refute qualifies_generated_host?(example, expected_config)

    wrong_config =
      Map.put(receipt, "configuration", Map.put(receipt["configuration"], "passkeys", false))

    wrong_fixture = Map.put(receipt, "fixture", %{"kind" => "example_app"})
    wrong_type = Map.put(receipt, "type", "http_only")
    refute qualifies_generated_host?(wrong_config, expected_config)
    refute qualifies_generated_host?(wrong_fixture, expected_config)
    refute qualifies_generated_host?(wrong_type, expected_config)

    topology = load_topology!()

    missing_branch = %{
      topology
      | "branches" => Enum.reject(topology["branches"], &(&1["id"] == "passkeys_off"))
    }

    refute valid_branch_ids?(missing_branch)
  end

  @tag :auth_inventory_final
  test "evidence references are well-formed and all required browser slices have passing receipts" do
    document = evidence_document!()
    evidence = document["evidence"]
    ids = Enum.map(evidence, & &1["id"])
    evidence_by_id = Map.new(evidence, &{&1["id"], &1})
    expected_types = MapSet.new(document["evidence_classes"])
    actual_types = evidence |> Enum.map(& &1["type"]) |> MapSet.new()

    assert length(ids) == length(Enum.uniq(ids)), "duplicate evidence ID"
    assert actual_types == expected_types

    Enum.each(evidence, fn entry ->
      assert is_binary(entry["id"]) and entry["id"] != ""
      assert entry["type"] in document["evidence_classes"]
      assert is_map(entry["source"])
      assert is_map(entry["result"])
      assert is_binary(entry["command"]) and entry["command"] != ""

      assert proof_location_exists?(entry["proof_location"]),
             "missing proof source for #{entry["id"]}"

      if entry["type"] == "generated_host_browser" do
        assert qualifies_generated_host?(entry, entry["configuration"]),
               "generated-host classification lacks a qualifying non-skipped result: #{entry["id"]}"
      end
    end)

    runtime_refs =
      document["runtime_branches"]
      |> Enum.flat_map(& &1["evidence"])
      |> Enum.uniq()

    assert Enum.all?(runtime_refs, &Map.has_key?(evidence_by_id, &1)),
           "runtime branch has a dangling evidence ID"

    assert valid_evidence_references?(document),
           "inventory Markdown or runtime branch has a dangling evidence ID"

    required = [
      {"GH-PASSKEY-OFF-FINAL-27203", "passkeys_off_login"},
      {"GH-CONFIRMATION-FINAL-27203", "confirmation"},
      {"GH-PASSKEY-ON-FINAL-27203", "passkeys_on_login"}
    ]

    Enum.each(required, fn {id, slice} ->
      receipt = Map.fetch!(evidence_by_id, id)
      assert qualifies_generated_host?(receipt, receipt["configuration"])
      assert receipt["slice"] == slice
      assert receipt["result"]["scenarios"] != []
      assert Enum.all?(receipt["result"]["scenarios"], &(&1["status"] == "pass"))
    end)

    example = Map.fetch!(evidence_by_id, "EXAMPLE-PASSKEY-CASES-27203")
    assert example["type"] == "example_app"
    assert example["result"]["status"] == "pass"
    assert length(example["result"]["scenarios"]) == 4
    assert Enum.all?(example["result"]["scenarios"], &(&1["status"] == "pass"))
    assert document["green_phase_claim"]["status"] == "pass"
  end

  @tag :auth_inventory_final
  test "malformed and dangling receipts are rejected by the evidence contract" do
    document = evidence_document!()
    receipt = evidence_for!("GH-PASSKEY-OPTIONS-27201")
    evidence = document["evidence"]

    refute valid_evidence_catalog?(%{document | "evidence" => evidence ++ [receipt]})

    refute valid_evidence_catalog?(%{
             document
             | "evidence" => [Map.delete(receipt, "proof_location") | evidence]
           })

    absolute_proof =
      Map.put(receipt, "proof_location", Path.join(@root, receipt["proof_location"]))

    refute valid_evidence_catalog?(%{
             document
             | "evidence" => [absolute_proof | Enum.drop(evidence, 1)]
           })

    failed_receipt = put_in(receipt, ["result", "status"], "failed")

    refute valid_evidence_catalog?(%{
             document
             | "evidence" => [failed_receipt | Enum.drop(evidence, 1)]
           })

    dangling_runtime =
      put_in(document, ["runtime_branches", Access.at(0), "evidence"], ["MISSING-RECEIPT"])

    refute valid_evidence_references?(dangling_runtime)

    dangling_inventory =
      @inventory
      |> File.read!()
      |> String.replace("GH-PASSKEY-OPTIONS-27201", "GH-MISSING-RECEIPT", global: false)

    refute valid_evidence_references?(document, dangling_inventory)
  end

  @tag :auth_inventory_todo
  test "the completed passkey-options TODO preserves its resolution and exact generated-host receipt" do
    assert File.regular?(@completed_todo)
    refute File.exists?(@pending_todo), "the stale pending duplicate must be retired"

    completed = File.read!(@completed_todo)
    assert completed =~ "resolves_phase: 272"
    assert completed =~ "completed: 2026-11-20"
    assert completed =~ "## Resolution (2026-11-20)"
    assert completed =~ "older non-discoverable credentials may need re-enrollment"
    assert completed =~ "44718390324"
    assert completed =~ "GH-PASSKEY-OPTIONS-27201"

    assert completed =~
             "../../phases/272-generated-auth-inventory-and-sign-in/272-AUTH-EVIDENCE.json"

    registry =
      @public_surfaces
      |> File.read!()
      |> Jason.decode!()
      |> Map.fetch!("surfaces")

    row = Enum.find(registry, &(&1["id"] == "passkey-signin-options"))
    assert row, "the passkey options row must remain in the surface registry"
    assert row["state"] == "parity"
    assert row["compare"] == ["status", "json_keys"]
    assert row["todo"] == nil
    assert row["blocker"] == nil
    assert row["note"] =~ "asserted by the passkey controller test"

    controller_test = File.read!(@passkey_controller_test)

    assert controller_test =~
             "POST /users/log_in/passkey/options never returns account-specific options"

    assert controller_test =~ "assert options[\"allowCredentials\"] == []"

    registry_contract = File.read!(@registry_contract)
    assert registry_contract =~ "{\"passkey-signin-options\", [\"status\", \"json_keys\"]}"

    receipt = evidence_for!("GH-PASSKEY-OPTIONS-27201")
    assert qualifies_generated_host?(receipt, receipt["configuration"])
    assert receipt["source"]["revision"] == "7c053149d1646edd4b93d9166d10e81e7cebcf1f"

    scenario =
      receipt["result"]["scenarios"]
      |> Enum.find(
        &(&1["name"] == "generated passkey sign-in tries the untouched primary action")
      )

    assert scenario, "the committed receipt must name the untouched-primary generated-host case"
    assert scenario["status"] == "pass"
    assert scenario["request_method"] == "POST"
    assert scenario["request_path"] == "/users/log_in/passkey/options"
    assert scenario["request_body"] == %{}
    assert scenario["response_status"] == 200
    assert scenario["allow_credentials"] == []
    assert scenario["outcome"] == "canceled"
  end

  defp rendered_routes(opts, feature) do
    if feature.enabled?(opts) do
      feature.injections(binding_for(opts))
      |> Enum.filter(&String.ends_with?(&1.target, "router.ex"))
      |> Enum.flat_map(&routes_from_source(&1.content))
    else
      []
    end
  end

  defp routes_for(opts) do
    [
      Sigra.Install.Features.Core,
      Sigra.Install.Features.Organizations,
      Sigra.Install.Features.Passkeys,
      Sigra.Install.Features.Admin
    ]
    |> Enum.filter(& &1.enabled?(opts))
    |> Enum.flat_map(fn feature ->
      feature.injections(binding_for(opts))
      |> Enum.filter(fn injection ->
        String.ends_with?(injection.target, "router.ex") and injection.anchor == :before_last_end
      end)
      |> Enum.flat_map(&routes_from_source(&1.content))
    end)
  end

  defp passkeys_router_injection(opts) do
    Sigra.Install.Features.Passkeys.injections(binding_for(opts))
    |> Enum.find(&(&1.marker == "# Sigra passkeys" and String.ends_with?(&1.target, "router.ex")))
    |> Map.fetch!(:content)
  end

  defp binding_for(opts) do
    opts = Keyword.merge(@installer_defaults, opts)

    @binding
    |> Keyword.put(:opts, opts)
    |> Keyword.put(:live, Keyword.fetch!(opts, :live))
    |> Keyword.put(:api, Keyword.fetch!(opts, :api) or Keyword.fetch!(opts, :jwt))
    |> Keyword.put(:jwt, Keyword.fetch!(opts, :jwt))
    |> Keyword.put(:organizations?, Keyword.fetch!(opts, :organizations))
    |> Keyword.put(:passkeys?, Keyword.fetch!(opts, :passkeys))
    |> Keyword.put(:admin?, Keyword.fetch!(opts, :admin))
  end

  defp routes_from_source(source) do
    source
    |> Code.string_to_quoted!()
    |> collect_routes(%{scopes: [], pipelines: [], live_session: nil, on_mount: nil})
  end

  defp collect_routes({:scope, _, [path, scope_alias, options]}, context) when is_binary(path) do
    body = Keyword.fetch!(options, :do)

    next_context = %{
      context
      | scopes: context.scopes ++ [{path, scope_alias_name(scope_alias)}],
        pipelines: []
    }

    collect_routes(body, next_context)
  end

  defp collect_routes({:scope, _, [path, options]}, context) when is_binary(path) do
    body = Keyword.fetch!(options, :do)
    collect_routes(body, %{context | scopes: context.scopes ++ [{path, nil}], pipelines: []})
  end

  defp collect_routes({:live_session, _, [session_name, options]}, context) do
    body = Keyword.fetch!(options, :do)
    on_mount = options |> Keyword.get(:on_mount, []) |> Macro.to_string()

    collect_routes(body, %{
      context
      | live_session: Macro.to_string(session_name),
        on_mount: on_mount
    })
  end

  defp collect_routes({:__block__, _, nodes}, context),
    do: collect_route_block(nodes, context, [])

  defp collect_routes({verb, _, [path, controller, action | _]}, context)
       when verb in [:get, :post, :put, :patch, :delete, :live] and is_binary(path) do
    [
      %{
        method: verb |> Atom.to_string() |> String.upcase(),
        path: normalize_route(context.scopes, path),
        controller: normalize_controller(Macro.to_string(controller)),
        action: Macro.to_string(action),
        scope_alias: context.scopes |> List.last() |> scope_name(),
        pipelines: context.pipelines,
        live_session: context.live_session,
        on_mount: context.on_mount
      }
    ]
  end

  defp collect_routes({:live, _, [path, component]}, context) when is_binary(path) do
    [route_row("LIVE", path, component, "", context)]
  end

  defp collect_routes({:live_dashboard, _, [path | _]}, context) when is_binary(path) do
    [route_row("LIVE_DASHBOARD", path, "Phoenix.LiveDashboard.Router", "", context)]
  end

  defp collect_routes({:forward, _, [path, plug | _]}, context) when is_binary(path) do
    [route_row("FORWARD", path, plug, "", context)]
  end

  defp collect_routes({:pipe_through, _, _}, _context), do: []

  defp collect_routes({_key, value}, context), do: collect_routes(value, context)

  defp collect_routes({_, _, args}, context) when is_list(args),
    do: Enum.flat_map(args, &collect_routes(&1, context))

  defp collect_routes(nodes, context) when is_list(nodes),
    do: Enum.flat_map(nodes, &collect_routes(&1, context))

  defp collect_routes(_, _context), do: []

  defp collect_route_block([], _context, routes), do: routes

  defp collect_route_block([{:pipe_through, _, [pipelines]} | rest], context, routes) do
    pipelines = pipelines |> List.wrap() |> List.flatten() |> Enum.map(&Atom.to_string/1)
    collect_route_block(rest, %{context | pipelines: pipelines}, routes)
  end

  defp collect_route_block([node | rest], context, routes) do
    collect_route_block(rest, context, routes ++ collect_routes(node, context))
  end

  defp normalize_route(scopes, path) do
    parts = Enum.map(scopes, &elem(&1, 0)) ++ [path]
    "/" <> (parts |> Enum.flat_map(&String.split(&1, "/", trim: true)) |> Enum.join("/"))
  end

  defp scope_alias_name({:__aliases__, _, _} = alias_ast), do: Macro.to_string(alias_ast)
  defp scope_alias_name(_alias_or_options), do: nil

  defp scope_name(nil), do: nil
  defp scope_name({_path, name}), do: name

  defp normalize_controller(controller) do
    String.replace(controller, ~r/^[A-Za-z][A-Za-z0-9_]*Web\./, "")
  end

  defp route_row(method, path, controller, action, context) do
    controller = if is_binary(controller), do: controller, else: Macro.to_string(controller)

    %{
      method: method,
      path: normalize_route(context.scopes, path),
      controller: normalize_controller(controller),
      action: action,
      scope_alias: context.scopes |> List.last() |> scope_name(),
      pipelines: context.pipelines,
      live_session: context.live_session,
      on_mount: context.on_mount
    }
  end

  defp route_key(route) do
    Enum.join([route.method, route.path, route.controller, route.action], "|")
  end

  defp auth_route?(route) do
    String.starts_with?(
      route.path,
      ["/users", "/invitations", "/organizations", "/admin", "/impersonation", "/api"]
    )
  end

  defp load_topology! do
    evidence_document!() |> Map.fetch!("topology")
  end

  defp evidence_document! do
    @evidence_path |> File.read!() |> Jason.decode!()
  end

  defp branch_options(branch) do
    branch["options"]
    |> Enum.map(fn {key, value} -> {String.to_existing_atom(key), value} end)
    |> then(&Keyword.merge(@installer_defaults, &1))
  end

  defp valid_branch_ids?(topology) do
    ids = Enum.map(topology["branches"], & &1["id"])

    Enum.sort(ids) ==
      ~w(admin_off api_enabled controller_mode default jwt_enabled organizations_off passkeys_off) and
      length(ids) == length(Enum.uniq(ids))
  end

  defp same_route?(left, right) do
    Enum.all?(
      [:method, :path, :controller, :action],
      &(Map.fetch!(left, &1) == Map.fetch!(right, &1))
    )
  end

  defp evidence_config(opts) do
    Map.new([:live, :api, :jwt, :organizations, :passkeys, :admin], fn key ->
      {Atom.to_string(key), Keyword.fetch!(opts, key)}
    end)
  end

  defp evidence_for!(id) do
    @evidence_path
    |> File.read!()
    |> Jason.decode!()
    |> Map.fetch!("evidence")
    |> Enum.find(&(&1["id"] == id))
    |> case do
      nil -> flunk("missing evidence ID #{id}")
      evidence -> evidence
    end
  end

  defp qualifies_generated_host?(evidence, expected_config) do
    evidence["type"] == "generated_host_browser" and
      evidence["configuration"] == expected_config and
      evidence["fixture"]["kind"] == "fresh_generated_host" and
      evidence["result"]["status"] == "pass" and
      is_integer(evidence["result"]["exit_code"]) and
      Regex.match?(~r/^[0-9a-f]{40}$/, evidence["source"]["revision"] || "") and
      is_binary(evidence["proof_location"]) and
      evidence["result"]["skipped_cases"] in [nil, 0]
  end

  defp proof_location_exists?(proof_location) when is_binary(proof_location) do
    proof_location
    |> String.split(";")
    |> Enum.map(fn location ->
      location
      |> String.trim()
      |> String.split("#", parts: 2)
      |> hd()
      |> then(fn path -> {Path.type(path), Path.expand(path, @root)} end)
    end)
    |> Enum.all?(fn {path_type, path} -> path_type == :relative and File.regular?(path) end)
  end

  defp proof_location_exists?(_), do: false

  defp valid_evidence_catalog?(document) do
    evidence = document["evidence"] || []
    ids = Enum.map(evidence, & &1["id"])

    length(ids) == length(Enum.uniq(ids)) and
      Enum.all?(evidence, fn entry ->
        is_binary(entry["proof_location"]) and proof_location_exists?(entry["proof_location"]) and
          is_map(entry["source"]) and is_map(entry["result"]) and
          (entry["type"] != "generated_host_browser" or
             qualifies_generated_host?(entry, entry["configuration"]))
      end)
  end

  defp valid_evidence_references?(document, inventory \\ File.read!(@inventory)) do
    ids = document["evidence"] |> Enum.map(& &1["id"]) |> MapSet.new()
    runtime_refs = document["runtime_branches"] |> Enum.flat_map(& &1["evidence"])

    inventory_refs =
      Regex.scan(~r/\b(?:GH|AUTH-SOURCE|EXAMPLE|HTTP-CAPABILITY)-[A-Z0-9-]+\b/, inventory)
      |> List.flatten()

    Enum.all?(runtime_refs ++ inventory_refs, &MapSet.member?(ids, &1))
  end
end
