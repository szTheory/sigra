defmodule Sigra.Admin.UsersDetailTest do
  use Sigra.Test.PostgresCase, async: false

  alias Ecto.Adapters.SQL
  alias Sigra.Admin.Scope
  alias Sigra.Admin.Users.Detail

  @repo Sigra.Test.PostgresRepo
  @now ~U[2026-06-04 12:30:00Z]

  defmodule User do
    use Ecto.Schema

    @primary_key {:id, :binary_id, autogenerate: false}
    schema "admin_detail_users" do
      field :email, :string
      field :confirmed_at, :utc_datetime
      field :failed_login_attempts, :integer, default: 0
      field :locked_at, :utc_datetime
      field :deleted_at, :utc_datetime

      timestamps(type: :utc_datetime)
    end
  end

  defmodule SessionStore do
    def list_by_user(_user_id, _opts), do: []
  end

  setup_all do
    Sigra.Test.PostgresCase.checkout_repo!(fn repo ->
      SQL.query!(
        repo,
        """
        CREATE TABLE IF NOT EXISTS admin_detail_users (
          id uuid PRIMARY KEY,
          email text NOT NULL,
          confirmed_at timestamp,
          failed_login_attempts integer NOT NULL DEFAULT 0,
          locked_at timestamp,
          deleted_at timestamp,
          inserted_at timestamp NOT NULL,
          updated_at timestamp NOT NULL
        )
        """,
        []
      )
    end)

    :ok
  end

  test "detail lock status uses the configured canonical expiry at one instant" do
    active =
      insert_user(%{
        email: "active-lock@example.com",
        failed_login_attempts: 5,
        locked_at: DateTime.add(@now, -300, :second)
      })

    expired =
      insert_user(%{
        email: "expired-lock@example.com",
        failed_login_attempts: 5,
        locked_at: DateTime.add(@now, -901, :second),
        confirmed_at: @now
      })

    active_detail = Detail.load!(config(), global_scope(), active.id, now: @now)
    expired_detail = Detail.load!(config(), global_scope(), expired.id, now: @now)

    assert active_detail.identity.locked?
    refute expired_detail.identity.locked?
    assert expired_detail.lockout_options == [threshold: 5, duration: 900, now: @now]
  end

  defp config do
    %{
      repo: @repo,
      user_schema: User,
      lockout: [threshold: 5, duration: 900],
      session: [store: SessionStore]
    }
  end

  defp global_scope do
    %Scope{
      mode: :global,
      scope: %{user: %{id: Ecto.UUID.generate()}},
      organization: nil,
      organization_id: nil,
      organization_slug: nil,
      platform_admin?: true,
      admin_org_ids: []
    }
  end

  defp insert_user(attrs) do
    inserted_at = @now

    struct!(User, %{
      id: Ecto.UUID.generate(),
      email: attrs.email,
      confirmed_at: Map.get(attrs, :confirmed_at),
      failed_login_attempts: Map.get(attrs, :failed_login_attempts, 0),
      locked_at: Map.get(attrs, :locked_at),
      deleted_at: Map.get(attrs, :deleted_at),
      inserted_at: inserted_at,
      updated_at: inserted_at
    })
    |> @repo.insert!()
  end
end
