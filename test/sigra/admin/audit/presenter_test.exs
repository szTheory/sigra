defmodule Sigra.Admin.Audit.PresenterTest do
  use ExUnit.Case, async: true

  alias Sigra.Admin.Audit.Presenter

  @admin_id "00000000-0000-4000-8000-000000000001"
  @alice_id "00000000-0000-4000-8000-000000000002"

  @users %{
    @admin_id => %{id: @admin_id, email: "admin@example.com", display_name: "admin@example.com"},
    @alice_id => %{id: @alice_id, email: "alice@example.com", display_name: "alice@example.com"}
  }

  defp present(attrs) do
    event =
      Map.merge(
        %{
          id: "uuid-1",
          inserted_at: ~U[2026-06-04 12:30:00Z],
          action: "session.create",
          outcome: "success",
          actor_id: @admin_id,
          effective_user_id: @alice_id
        },
        Map.new(attrs)
      )

    [row] = Presenter.present([event], @users)
    row
  end

  describe "impersonation badge rule" do
    test "an impersonation start event keeps its label alone but its actor summary" do
      row = present(action: "admin.impersonation.start")

      assert row.action_label == "Impersonation started"
      assert row.action_badge == nil
      assert row.actor_summary == "admin@example.com acting as alice@example.com"
    end

    test "an ordinary cross-actor action carries the Impersonation badge" do
      row = present(action: "session.create")

      assert row.action_label == "Session Create"
      assert row.action_badge == "Impersonation"
      assert row.actor_summary == "admin@example.com acting as alice@example.com"
    end

    test "a same-actor action carries no badge" do
      row = present(action: "session.create", actor_id: @alice_id, effective_user_id: @alice_id)

      assert row.action_badge == nil
      assert row.actor_summary == "alice@example.com"
    end
  end

  describe "action labels" do
    test "the suspicious sign-in event has an operator-facing label" do
      row = present(action: "security.suspicious_login", outcome: "failure")

      assert row.action_label == "Suspicious sign-in detected"
    end
  end
end
