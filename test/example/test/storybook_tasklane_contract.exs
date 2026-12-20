defmodule StorybookTasklaneContract do
  @tasklane Module.concat([ExampleWeb, Storybook, Tasklane])
  @ids %{
    admin: "00000000-0000-4000-8000-000000000001",
    alice: "00000000-0000-4000-8000-000000000002",
    dave: "00000000-0000-4000-8000-000000000003",
    frank: "00000000-0000-4000-8000-000000000004",
    morgan: "00000000-0000-4000-8000-000000000005",
    zoe: "00000000-0000-4000-8000-000000000006",
    bob: "00000000-0000-4000-8000-000000000007",
    carol: "00000000-0000-4000-8000-000000000008",
    grace: "00000000-0000-4000-8000-000000000009",
    pat: "00000000-0000-4000-8000-000000000010",
    ambient_account: "00000000-0000-4000-8000-000000000011"
  }

  def run! do
    IO.puts("TAP version 13")

    tests = [
      {"Tasklane case projection stays allowlisted, seeded, and deterministic",
       &case_projection/0},
      {"Alice audit order follows fixed ingestion times and preserves occurrence facts",
       &audit_projection/0},
      {"Alice mounted links retain the same encoded search and seeded subject", &return_paths/0},
      {"named personas and filtered-empty search have distinct outcomes", &named_cases/0},
      {"Users previews use only exact fixture rows and cohort statistics", &user_previews/0},
      {"detail previews use fixed allowlisted facts", &detail_previews/0}
    ]

    IO.puts("1..#{length(tests)}")

    failures =
      tests
      |> Enum.with_index(1)
      |> Enum.count(fn {{name, test}, index} -> report_test(index, name, test) end)

    if failures > 0, do: System.halt(1)
    :ok
  end

  defp case_projection do
    assert!(Code.ensure_loaded?(@tasklane), "Tasklane module is loaded")
    assert!(function_exported?(@tasklane, :mount_case, 2), "mount_case/2 is exported")

    alice = apply(@tasklane, :mount_case, [:alice, @ids])

    assert_equal("Alice", alice.subject.display_name, "the subject is the ordinary Alice persona")
    assert_equal("Admin (operator)", alice.actor.display_name, "the actor is distinct from Alice")
    assert!(alice.actor.id != alice.subject.id, "the actor and subject ids differ")

    assert_equal(
      %{name: "Acme Corp", slug: "acme-corp", role: :member},
      alice.organization,
      "Alice's seeded Acme membership is a member role"
    )
  end

  defp audit_projection do
    alice = apply(@tasklane, :mount_case, [:alice, @ids])
    events = alice.event_facts

    expected_order = [
      "auth.login.success",
      "security.suspicious_login",
      "auth.login.success",
      "admin.impersonation.stop",
      "admin.impersonation.start",
      "auth.login.success"
    ]

    assert_equal(
      expected_order,
      Enum.map(events, & &1.action),
      "events are sorted by descending inserted_at"
    )

    expected_occurred_at = [
      {"auth.login.success", ~U[2026-05-14 09:07:00Z]},
      {"security.suspicious_login", ~U[2026-05-14 07:10:13Z]},
      {"auth.login.success", ~U[2026-05-14 07:10:12Z]},
      {"admin.impersonation.stop", ~U[2026-04-27 12:00:00Z]},
      {"admin.impersonation.start", ~U[2026-04-26 12:00:00Z]},
      {"auth.login.success", ~U[2026-04-25 12:00:00Z]}
    ]

    assert_equal(
      expected_occurred_at,
      Enum.map(events, &{&1.action, &1.occurred_at}),
      "occurrence times remain independent fixed facts"
    )

    assert_equal(
      expected_order,
      Enum.map(alice.audit_rows, & &1.action),
      "the production Presenter receives ingestion-descending events"
    )

    assert_equal(
      "Admin (operator) acting as Alice",
      Enum.at(alice.audit_rows, 3).actor_summary,
      "the audit actor and effective user remain distinct"
    )

    assert!(
      Enum.all?(events, &(&1.effective_user_id == alice.subject.id)),
      "each event is attributed to Alice as the effective user"
    )
  end

  defp return_paths do
    alice = apply(@tasklane, :mount_case, [:alice, @ids])
    expected_return = "/admin/users?q=alice%40demo.tasklane.test"

    assert_equal(expected_return, alice.return_to, "the return search is stable")

    assert_equal(
      alice.subject.id,
      URI.parse(alice.detail_path).path |> String.split("/") |> List.last(),
      "detail link uses Alice's supplied UUID"
    )

    assert_equal(
      %{"return_to" => expected_return},
      URI.decode_query(URI.parse(alice.detail_path).query),
      "detail link preserves the original search"
    )

    assert_equal(
      %{"return_to" => expected_return},
      URI.decode_query(URI.parse(alice.audit_path).query),
      "audit link preserves the original search"
    )

    assert_equal(
      "alice@demo.tasklane.test",
      URI.decode_query(URI.parse(alice.users_path).query)["q"],
      "the mounted list searches for the same subject"
    )
  end

  defp named_cases do
    dave = apply(@tasklane, :mount_case, [:dave, @ids])
    frank = apply(@tasklane, :mount_case, [:frank, @ids])
    zoe = apply(@tasklane, :mount_case, [:zoe, @ids])
    empty = apply(@tasklane, :mount_case, [:no_matches, %{}])
    morgan = apply(@tasklane, :mount_case, [:morgan_scope, @ids])

    assert_equal(:locked, dave.status, "Dave is the locked case")

    assert_equal(
      ["Unconfirmed", "Locked"],
      dave.warnings,
      "Dave exposes both true account conditions"
    )

    assert_equal(:deleting, frank.status, "Frank is the scheduled-deletion case")
    assert_equal([], zoe.warnings, "Zoe is a separate empty detail, not a filtered-empty search")
    assert_equal([], empty.rows, "no matches has no result rows")

    assert_equal(
      :filtered_empty,
      empty.result,
      "no matches is labeled as a filtered empty result"
    )

    assert_equal(:admin, morgan.organization.role, "Morgan's Acme membership is the admin role")

    assert_equal(
      @ids.morgan,
      URI.parse(morgan.mounted_path).path |> String.split("/") |> List.last(),
      "the scoped Morgan link uses her supplied seed UUID"
    )
  end

  defp user_previews do
    ids = Map.put(@ids, :ambient_account, @ids.ambient_account)
    {:ok, alice} = apply(@tasklane, :preview_users_from_ids, [:alice, ids])
    {:ok, no_matches} = apply(@tasklane, :preview_users_from_ids, [:no_matches, ids])
    {:ok, dense} = apply(@tasklane, :preview_users_from_ids, [:dense, ids])

    expected_alice = [{@ids.alice, "alice@demo.tasklane.test"}]

    assert_equal(
      expected_alice,
      row_identities(alice.users_assigns.rows),
      "Alice preview contains exactly the allowlisted seeded identity"
    )

    assert_equal([], no_matches.users_assigns.rows, "the no-match case remains fixed empty")

    assert_equal(
      "no-such-user@demo.tasklane.test",
      no_matches.users_assigns.current_params["q"],
      "the empty search uses its fixed query"
    )

    expected_dense =
      for key <- [:alice, :bob, :carol, :dave, :frank, :morgan, :pat, :grace, :zoe] do
        {Map.fetch!(ids, key), "#{key}@demo.tasklane.test"}
      end

    assert_equal(
      Enum.sort(expected_dense),
      row_identities(dense.users_assigns.rows) |> Enum.sort(),
      "dense rows contain only their exact allowlisted UUID and email pairs"
    )

    assert_equal(9, dense.users_assigns.meta.total_count, "dense metadata matches rendered rows")

    assert_equal(
      false,
      @ids.ambient_account in Enum.map(dense.users_assigns.rows, & &1.user.id),
      "ambient identities are excluded"
    )

    expected_posture = %{
      total: 10,
      confirmed: 9,
      mfa_enabled: 2,
      passkey_users: 2,
      locked_out: 1,
      deletion_scheduled: 2
    }

    assert_equal(
      expected_posture,
      alice.users_assigns.summary_stats.posture,
      "health counts are derived from the fixed ten-person fixture cohort"
    )

    assert_equal(
      expected_posture,
      no_matches.users_assigns.summary_stats.posture,
      "ambient database rows cannot change no-match health counts"
    )
  end

  defp detail_previews do
    {:ok, alice} = apply(@tasklane, :preview_case_from_ids, [:alice, @ids])
    alice_detail = alice.detail

    assert_equal(
      ["Acme Corp"],
      Enum.map(alice_detail.organizations, & &1.organization_name),
      "Alice's detail includes only the expected fixed Acme membership"
    )

    assert_equal([], alice_detail.sessions, "Alice preview does not read live sessions")
    assert_equal([], alice_detail.identities, "Alice preview does not read live identities")

    assert_equal(
      [
        "auth.login.success",
        "security.suspicious_login",
        "auth.login.success",
        "admin.impersonation.stop",
        "admin.impersonation.start",
        "auth.login.success"
      ],
      Enum.map(alice_detail.recent_audit, & &1.action),
      "Alice detail reuses only the fixed seeded audit rows"
    )

    assert_equal(
      ["Admin (operator) acting as Alice", "Alice"],
      alice_detail.recent_audit
      |> Enum.map(& &1.actor_summary)
      |> Enum.uniq()
      |> Enum.sort(),
      "audit actors are limited to the fixed Alice investigation facts"
    )

    for {key, email} <- [
          {:dave, "dave@demo.tasklane.test"},
          {:frank, "frank@demo.tasklane.test"},
          {:zoe, "zoe@demo.tasklane.test"}
        ] do
      {:ok, preview} = apply(@tasklane, :preview_case_from_ids, [key, @ids])
      detail = preview.detail

      assert_equal(Map.fetch!(@ids, key), detail.user.id, "#{key} keeps its exact mounted UUID")
      assert_equal(email, detail.user.email, "#{key} keeps its exact seeded email")
      assert_equal([], detail.sessions, "#{key} has the fixed empty session list")
      assert_equal([], detail.identities, "#{key} has the fixed empty identity list")
      assert_equal([], detail.organizations, "#{key} has the fixed empty organization list")
      assert_equal([], detail.recent_audit, "#{key} has the fixed empty audit list")
    end
  end

  defp row_identities(rows), do: Enum.map(rows, &{&1.user.id, &1.user.email})

  defp report_test(index, name, test) do
    try do
      test.()
      IO.puts("ok #{index} - #{name}")
      false
    rescue
      error ->
        IO.puts(:stderr, Exception.format(:error, error, __STACKTRACE__))
        IO.puts("not ok #{index} - #{name}")
        true
    end
  end

  defp assert!(true, _message), do: :ok
  defp assert!(false, message), do: raise(ArgumentError, message)

  defp assert_equal(expected, actual, _message) when expected === actual, do: :ok

  defp assert_equal(expected, actual, message) do
    raise ArgumentError, "#{message}: expected #{inspect(expected)}, got #{inspect(actual)}"
  end
end

StorybookTasklaneContract.run!()
