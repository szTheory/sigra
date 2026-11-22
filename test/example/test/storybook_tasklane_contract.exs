defmodule StorybookTasklaneContract do
  @tasklane Module.concat([ExampleWeb, Storybook, Tasklane])
  @ids %{
    admin: "00000000-0000-4000-8000-000000000001",
    alice: "00000000-0000-4000-8000-000000000002",
    dave: "00000000-0000-4000-8000-000000000003",
    frank: "00000000-0000-4000-8000-000000000004",
    morgan: "00000000-0000-4000-8000-000000000005",
    zoe: "00000000-0000-4000-8000-000000000006"
  }

  def run! do
    IO.puts("TAP version 13")

    tests = [
      {"Tasklane case projection stays allowlisted, seeded, and deterministic",
       &case_projection/0},
      {"Alice audit order follows fixed ingestion times and preserves occurrence facts",
       &audit_projection/0},
      {"Alice mounted links retain the same encoded search and seeded subject", &return_paths/0},
      {"named personas and filtered-empty search have distinct outcomes", &named_cases/0}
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

    assert_equal(
      ["admin.impersonation.stop", "admin.impersonation.start", "auth.login.success"],
      Enum.map(events, & &1.action),
      "events are sorted by descending inserted_at"
    )

    expected_occurred_at = %{
      "auth.login.success" => ~U[2026-04-25 12:00:00Z],
      "admin.impersonation.start" => ~U[2026-04-26 12:00:00Z],
      "admin.impersonation.stop" => ~U[2026-04-27 12:00:00Z]
    }

    assert_equal(
      expected_occurred_at,
      Map.new(events, &{&1.action, &1.occurred_at}),
      "occurrence times remain independent fixed facts"
    )

    assert_equal(
      ["admin.impersonation.stop", "admin.impersonation.start", "auth.login.success"],
      Enum.map(alice.audit_rows, & &1.action),
      "the production Presenter receives ingestion-descending events"
    )

    assert_equal(
      "Admin (operator) acting as Alice",
      Enum.at(alice.audit_rows, 1).actor_summary,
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
