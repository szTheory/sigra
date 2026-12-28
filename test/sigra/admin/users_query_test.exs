defmodule Sigra.Admin.UsersQueryTest do
  use Sigra.Test.PostgresCase, async: false

  alias Ecto.Adapters.SQL
  alias Sigra.Admin.Scope
  alias Sigra.Admin.Users.Query

  @repo Sigra.Test.PostgresRepo
  @now ~U[2026-04-16 12:00:00Z]

  defmodule Accounts do
    def admin_user_hooks, do: Sigra.Admin.UsersQueryTest.Hooks
  end

  defmodule Hooks do
    @behaviour Sigra.Admin.Users.Hooks

    @impl true
    def display_name_field, do: :display_name

    @impl true
    def display_name(user), do: user.display_name || user.email

    @impl true
    def extra_search_fields, do: [:support_name]

    @impl true
    def extra_list_badges(_user), do: []

    @impl true
    def extra_list_columns, do: []

    @impl true
    def extra_detail_sections(_user), do: []

    @impl true
    def copy_overrides, do: %{}
  end

  defmodule User do
    use Ecto.Schema

    @primary_key {:id, :binary_id, autogenerate: false}
    schema "admin_query_users" do
      field :email, :string
      field :display_name, :string
      field :support_name, :string
      field :confirmed_at, :utc_datetime
      field :locked_at, :utc_datetime
      field :failed_login_attempts, :integer, default: 0
      field :deleted_at, :utc_datetime

      timestamps(type: :utc_datetime)
    end
  end

  defmodule UserWithScheduledDeletion do
    use Ecto.Schema

    @primary_key {:id, :binary_id, autogenerate: false}
    schema "admin_query_users" do
      field :email, :string
      field :display_name, :string
      field :support_name, :string
      field :confirmed_at, :utc_datetime
      field :locked_at, :utc_datetime
      field :failed_login_attempts, :integer, default: 0
      field :deleted_at, :utc_datetime
      field :scheduled_deletion_at, :utc_datetime

      timestamps(type: :utc_datetime)
    end
  end

  defmodule Organization do
    use Ecto.Schema

    @primary_key {:id, :binary_id, autogenerate: false}
    schema "admin_query_organizations" do
      field :name, :string
      field :slug, :string

      timestamps(type: :utc_datetime)
    end
  end

  defmodule OrganizationMembership do
    use Ecto.Schema

    @primary_key {:id, :binary_id, autogenerate: false}
    schema "admin_query_organization_memberships" do
      field :role, :string
      belongs_to :organization, Organization, type: :binary_id
      belongs_to :user, User, type: :binary_id

      timestamps(type: :utc_datetime)
    end
  end

  defmodule UserSession do
    use Ecto.Schema

    @primary_key {:id, :binary_id, autogenerate: false}
    schema "admin_query_user_sessions" do
      field :last_active_at, :utc_datetime
      belongs_to :user, User, type: :binary_id

      timestamps(type: :utc_datetime)
    end
  end

  defmodule UserMFACredential do
    use Ecto.Schema

    @primary_key {:id, :binary_id, autogenerate: false}
    schema "admin_query_user_mfa_credentials" do
      field :enabled_at, :utc_datetime
      belongs_to :user, User, type: :binary_id

      timestamps(type: :utc_datetime)
    end
  end

  defmodule UserPasskey do
    use Ecto.Schema

    @primary_key {:id, :binary_id, autogenerate: false}
    schema "admin_query_user_passkeys" do
      field :credential_id, :binary
      belongs_to :user, User, type: :binary_id

      timestamps(type: :utc_datetime)
    end
  end

  defmodule UserIdentity do
    use Ecto.Schema

    @primary_key {:id, :binary_id, autogenerate: false}
    schema "admin_query_user_identities" do
      field :provider, :string
      belongs_to :user, User, type: :binary_id

      timestamps(type: :utc_datetime)
    end
  end

  setup_all do
    Sigra.Test.PostgresCase.checkout_repo!(fn repo ->
      ddl = [
        """
        CREATE TABLE IF NOT EXISTS admin_query_users (
          id uuid PRIMARY KEY,
          email text NOT NULL,
          display_name text,
          support_name text,
          confirmed_at timestamp,
          locked_at timestamp,
          failed_login_attempts integer NOT NULL DEFAULT 0,
          deleted_at timestamp,
          scheduled_deletion_at timestamp,
          inserted_at timestamp NOT NULL,
          updated_at timestamp NOT NULL
        )
        """,
        "ALTER TABLE admin_query_users ADD COLUMN IF NOT EXISTS scheduled_deletion_at timestamp",
        "ALTER TABLE admin_query_users ADD COLUMN IF NOT EXISTS failed_login_attempts integer NOT NULL DEFAULT 0",
        """
        CREATE TABLE IF NOT EXISTS admin_query_organizations (
          id uuid PRIMARY KEY,
          name text NOT NULL,
          slug text NOT NULL,
          inserted_at timestamp NOT NULL,
          updated_at timestamp NOT NULL
        )
        """,
        """
        CREATE TABLE IF NOT EXISTS admin_query_organization_memberships (
          id uuid PRIMARY KEY,
          user_id uuid NOT NULL,
          organization_id uuid NOT NULL,
          role text NOT NULL,
          inserted_at timestamp NOT NULL,
          updated_at timestamp NOT NULL
        )
        """,
        """
        CREATE TABLE IF NOT EXISTS admin_query_user_sessions (
          id uuid PRIMARY KEY,
          user_id uuid NOT NULL,
          last_active_at timestamp,
          inserted_at timestamp NOT NULL,
          updated_at timestamp NOT NULL
        )
        """,
        """
        CREATE TABLE IF NOT EXISTS admin_query_user_mfa_credentials (
          id uuid PRIMARY KEY,
          user_id uuid NOT NULL,
          enabled_at timestamp,
          inserted_at timestamp NOT NULL,
          updated_at timestamp NOT NULL
        )
        """,
        """
        CREATE TABLE IF NOT EXISTS admin_query_user_passkeys (
          id uuid PRIMARY KEY,
          user_id uuid NOT NULL,
          credential_id bytea NOT NULL,
          inserted_at timestamp NOT NULL,
          updated_at timestamp NOT NULL
        )
        """,
        """
        CREATE TABLE IF NOT EXISTS admin_query_user_identities (
          id uuid PRIMARY KEY,
          user_id uuid NOT NULL,
          provider text NOT NULL,
          inserted_at timestamp NOT NULL,
          updated_at timestamp NOT NULL
        )
        """
      ]

      Enum.each(ddl, &SQL.query!(repo, &1, []))
    end)

    :ok
  end

  setup do
    org1 = insert_org("Acme Support", "acme")
    org2 = insert_org("Beta Industries", "beta")

    alice =
      insert_user(%{
        email: "alice@example.com",
        display_name: "Alice Example",
        support_name: "Ace",
        confirmed_at: ~U[2026-01-05 10:00:00Z],
        inserted_at: ~U[2026-01-01 00:00:00Z]
      })

    bob =
      insert_user(%{
        email: "bob@example.com",
        display_name: "Bobby Tables",
        support_name: "Support Bob",
        failed_login_attempts: 5,
        locked_at: ~U[2026-04-16 11:55:00Z],
        inserted_at: ~U[2026-02-01 00:00:00Z]
      })

    carol =
      insert_user(%{
        email: "carol@example.com",
        display_name: "Carol Admin",
        support_name: "Carry",
        confirmed_at: ~U[2026-03-05 09:00:00Z],
        deleted_at: ~U[2026-04-01 08:00:00Z],
        inserted_at: ~U[2026-03-01 00:00:00Z]
      })

    insert_membership(alice, org1)
    insert_membership(bob, org2)
    insert_membership(carol, org1)
    insert_membership(carol, org2)

    insert_session(alice, ~U[2026-04-15 00:00:00Z])
    insert_session(carol, ~U[2026-04-14 00:00:00Z])
    insert_mfa(alice)
    insert_passkey(alice)
    insert_identity(alice, "google")
    insert_identity(bob, "github")

    config = %{
      repo: @repo,
      user_schema: User,
      lockout: [threshold: 5, duration: 900],
      accounts_module: Accounts,
      membership_schema: OrganizationMembership,
      organization_schema: Organization,
      session: [session_schema: UserSession],
      mfa: [mfa_credential_schema: UserMFACredential],
      passkeys: [user_passkey_schema: UserPasskey],
      oauth: [user_identity_schema: UserIdentity]
    }

    org_scope =
      %Scope{
        mode: :organization,
        scope: %{user: %{id: Ecto.UUID.generate()}},
        organization: %{id: org1.id, slug: org1.slug, name: org1.name},
        organization_id: org1.id,
        organization_slug: org1.slug,
        platform_admin?: false,
        admin_org_ids: [org1.id]
      }

    global_scope =
      %Scope{
        mode: :global,
        scope: %{user: %{id: Ecto.UUID.generate()}},
        organization: nil,
        organization_id: nil,
        organization_slug: nil,
        platform_admin?: true,
        admin_org_ids: [org1.id, org2.id]
      }

    {:ok,
     %{
       config: config,
       org1: org1,
       org2: org2,
       alice: alice,
       bob: bob,
       carol: carol,
       global_scope: global_scope,
       org_scope: org_scope
     }}
  end

  describe "Phase 28 query contracts" do
    test "search supports email, id, display name, and organization membership lookups", ctx do
      assert {:ok, {[row], _meta, _params}} =
               Query.list_users(ctx.config, ctx.global_scope, %{"q" => "alice@example.com"})

      assert row.user.id == ctx.alice.id

      assert {:ok, {[row], _meta, _params}} =
               Query.list_users(ctx.config, ctx.global_scope, %{"q" => ctx.bob.id})

      assert row.user.id == ctx.bob.id

      assert {:ok, {[row], _meta, _params}} =
               Query.list_users(ctx.config, ctx.global_scope, %{"q" => "Carry"})

      assert row.user.id == ctx.carol.id

      assert {:ok, {rows, _meta, _params}} =
               Query.list_users(ctx.config, ctx.global_scope, %{"organization" => "Acme"})

      assert Enum.map(rows, & &1.user.id) |> Enum.sort() ==
               Enum.sort([ctx.alice.id, ctx.carol.id])
    end

    test "filters include confirmed, mfa, passkeys, locked, deleted, provider, registered_from, and registered_to",
         ctx do
      assert_ids(ctx, %{"confirmed" => "true"}, [ctx.alice.id, ctx.carol.id])
      assert_ids(ctx, %{"confirmed" => "false"}, [ctx.bob.id])
      assert_ids(ctx, %{"mfa" => "true"}, [ctx.alice.id])
      assert_ids(ctx, %{"passkeys" => "true"}, [ctx.alice.id])
      assert_ids(ctx, %{"locked" => "true"}, [ctx.bob.id])
      assert_ids(ctx, %{"deleted" => "true"}, [ctx.carol.id])
      # needs_review is the locked OR deleted union (D-07): bob (locked) + carol (deleted)
      assert_ids(ctx, %{"needs_review" => "true"}, [ctx.bob.id, ctx.carol.id])
      assert_ids(ctx, %{"provider" => "google"}, [ctx.alice.id])
      assert_ids(ctx, %{"provider" => "local"}, [ctx.carol.id])
      assert_ids(ctx, %{"registered_from" => "2026-02-01"}, [ctx.bob.id, ctx.carol.id])
      assert_ids(ctx, %{"registered_to" => "2026-01-15"}, [ctx.alice.id])

      local_only_config = Map.delete(ctx.config, :oauth)

      assert {:ok, {rows, _meta, _params}} =
               Query.list_users(local_only_config, ctx.global_scope, %{"provider" => "local"})

      assert Enum.map(rows, & &1.user.id) |> Enum.sort() ==
               Enum.sort([ctx.alice.id, ctx.bob.id, ctx.carol.id])

      assert {:ok, {[], _meta, _params}} =
               Query.list_users(local_only_config, ctx.global_scope, %{"provider" => "github"})
    end

    test "expired lockouts are excluded from active counts and filters without escaping scope",
         ctx do
      expired =
        insert_user(%{
          email: "expired@example.com",
          confirmed_at: @now,
          failed_login_attempts: 5,
          locked_at: DateTime.add(@now, -901, :second),
          inserted_at: ~U[2026-03-15 00:00:00Z]
        })

      insert_membership(expired, ctx.org1)

      assert_ids(ctx, %{"locked" => "true"}, [ctx.bob.id])
      assert_ids(ctx, %{"locked" => "false"}, [ctx.alice.id, ctx.carol.id, expired.id])
      assert_ids(ctx, %{"needs_review" => "true"}, [ctx.bob.id, ctx.carol.id])

      stats = Query.summary_stats(ctx.config, ctx.global_scope, now: @now)
      assert stats.posture.locked_out == 1

      org_stats = Query.summary_stats(ctx.config, ctx.org_scope, now: @now)
      assert org_stats.posture.locked_out == 0

      assert {:ok, {org_review_rows, _meta, _params}} =
               Query.list_users(ctx.config, ctx.org_scope, %{"needs_review" => "true"}, now: @now)

      assert Enum.map(org_review_rows, & &1.user.id) == [ctx.carol.id]

      assert {:ok, {org_unlocked_rows, _meta, _params}} =
               Query.list_users(ctx.config, ctx.org_scope, %{"locked" => "false"}, now: @now)

      assert Enum.map(org_unlocked_rows, & &1.user.id) |> Enum.sort() ==
               Enum.sort([ctx.alice.id, ctx.carol.id, expired.id])
    end

    test "summary_stats reports scoped posture, growth, and session activity from fixed UTC windows",
         ctx do
      stats = Query.summary_stats(ctx.config, ctx.global_scope, now: @now)

      assert stats.posture == %{
               total: 3,
               confirmed: 2,
               mfa_enabled: 1,
               passkey_users: 1,
               locked_out: 1,
               deletion_scheduled: 1
             }

      assert stats.growth == %{new_this_week: 0, new_this_month: 0}
      assert stats.activity == %{available?: true, active_this_week: 2, active_this_month: 2}
      assert stats.windows.week_start == ~U[2026-04-13 00:00:00Z]
      assert stats.windows.month_start == ~U[2026-04-01 00:00:00Z]

      org_stats = Query.summary_stats(ctx.config, ctx.org_scope, now: @now)

      assert org_stats.posture.total == 2
      assert org_stats.posture.confirmed == 2
      assert org_stats.posture.locked_out == 0
      assert org_stats.posture.deletion_scheduled == 1
      assert org_stats.activity.active_this_week == 2
    end

    test "summary_stats handles optional auth schemas without inventing activity", ctx do
      config =
        ctx.config
        |> Map.delete(:session)
        |> Map.delete(:mfa)
        |> Map.delete(:passkeys)

      stats = Query.summary_stats(config, ctx.global_scope, now: @now)

      assert stats.posture.total == 3
      assert stats.posture.mfa_enabled == 0
      assert stats.posture.passkey_users == 0
      assert stats.activity == %{available?: false, active_this_week: nil, active_this_month: nil}
    end

    test "summary_stats prefers scheduled_deletion_at when the user schema exposes it", ctx do
      SQL.query!(
        @repo,
        "UPDATE admin_query_users SET scheduled_deletion_at = $1 WHERE id = $2",
        [@now, Ecto.UUID.dump!(ctx.bob.id)]
      )

      config = %{ctx.config | user_schema: UserWithScheduledDeletion}
      stats = Query.summary_stats(config, ctx.global_scope, now: @now)

      assert stats.posture.deletion_scheduled == 1
    end

    test "URL-addressable filtering and pagination remain scope-safe for global and organization admins",
         ctx do
      assert {:ok, normalized} = Query.normalize_params(%{})
      assert is_map(normalized)

      assert {:ok, {_rows, meta, _params}} =
               Query.list_users(ctx.config, ctx.global_scope, %{})

      assert meta.current_page == 1

      assert {:ok, normalized} =
               Query.normalize_params(%{
                 "page" => "2",
                 "page_size" => "1",
                 "order_by" => "inserted_at",
                 "order_direction" => "asc",
                 "confirmed" => "true"
               })

      assert normalized["page"] == "2"
      assert normalized["page_size"] == "1"
      assert normalized["order_by"] == "inserted_at"
      assert normalized["order_direction"] == "asc"

      assert {:ok, {rows, meta, _params}} =
               Query.list_users(ctx.config, ctx.org_scope, %{
                 "page_size" => "10",
                 "organization" => "beta"
               })

      assert meta.total_count == 0
      assert rows == []

      assert {:ok, {rows, meta, _params}} =
               Query.list_users(ctx.config, ctx.org_scope, %{
                 "page_size" => "1",
                 "order_by" => "inserted_at",
                 "order_direction" => "asc"
               })

      assert meta.total_count == 2
      assert length(rows) == 1
      assert Enum.all?(rows, &(&1.user.id in [ctx.alice.id, ctx.carol.id]))

      counts = Query.summary_counts(ctx.config, ctx.org_scope)
      assert counts.total == 2
      assert counts.confirmed == 2
      assert counts.deleted == 1

      # needs_review must stay org-scoped: org1 admin sees carol (deleted, in org1) but
      # NOT bob (locked, in org2). Guards against the or_where regression that would OR
      # the locked/deleted disjunction against the base authorization scope (WR-01).
      assert {:ok, {rows, _meta, _params}} =
               Query.list_users(ctx.config, ctx.org_scope, %{"needs_review" => "true"})

      assert Enum.map(rows, & &1.user.id) == [ctx.carol.id]
    end
  end

  defp assert_ids(ctx, params, expected_ids) do
    assert {:ok, {rows, _meta, _params}} =
             Query.list_users(ctx.config, ctx.global_scope, params, now: @now)

    assert Enum.map(rows, & &1.user.id) |> Enum.sort() == Enum.sort(expected_ids)
  end

  defp insert_user(attrs) do
    id = Ecto.UUID.generate()

    struct!(User, %{
      id: id,
      email: attrs.email,
      display_name: Map.get(attrs, :display_name),
      support_name: Map.get(attrs, :support_name),
      confirmed_at: Map.get(attrs, :confirmed_at),
      locked_at: Map.get(attrs, :locked_at),
      failed_login_attempts: Map.get(attrs, :failed_login_attempts, 0),
      deleted_at: Map.get(attrs, :deleted_at),
      inserted_at: attrs.inserted_at,
      updated_at: attrs.inserted_at
    })
    |> @repo.insert!()
  end

  defp insert_org(name, slug) do
    struct!(Organization, %{
      id: Ecto.UUID.generate(),
      name: name,
      slug: slug,
      inserted_at: @now,
      updated_at: @now
    })
    |> @repo.insert!()
  end

  defp insert_membership(user, org) do
    struct!(OrganizationMembership, %{
      id: Ecto.UUID.generate(),
      user_id: user.id,
      organization_id: org.id,
      role: "member",
      inserted_at: @now,
      updated_at: @now
    })
    |> @repo.insert!()
  end

  defp insert_session(user, last_active_at) do
    struct!(UserSession, %{
      id: Ecto.UUID.generate(),
      user_id: user.id,
      last_active_at: last_active_at,
      inserted_at: @now,
      updated_at: @now
    })
    |> @repo.insert!()
  end

  defp insert_mfa(user) do
    struct!(UserMFACredential, %{
      id: Ecto.UUID.generate(),
      user_id: user.id,
      enabled_at: @now,
      inserted_at: @now,
      updated_at: @now
    })
    |> @repo.insert!()
  end

  defp insert_passkey(user) do
    struct!(UserPasskey, %{
      id: Ecto.UUID.generate(),
      user_id: user.id,
      credential_id: "passkey-" <> user.id,
      inserted_at: @now,
      updated_at: @now
    })
    |> @repo.insert!()
  end

  defp insert_identity(user, provider) do
    struct!(UserIdentity, %{
      id: Ecto.UUID.generate(),
      user_id: user.id,
      provider: provider,
      inserted_at: @now,
      updated_at: @now
    })
    |> @repo.insert!()
  end
end
