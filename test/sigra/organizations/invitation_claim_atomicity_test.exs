defmodule Sigra.Organizations.InvitationClaimAtomicityTest do
  use Sigra.Test.PostgresCase, async: false

  import Ecto.Query

  alias Ecto.Adapters.SQL.Sandbox
  alias Ecto.Changeset
  alias Sigra.Organizations.Invitations

  @secret String.duplicate("i", 64)
  @users_table "sigra_invitation_claim_users_274_03"
  @orgs_table "sigra_invitation_claim_orgs_274_03"
  @memberships_table "sigra_invitation_claim_memberships_274_03"
  @invitations_table "sigra_invitation_claim_invitations_274_03"

  defmodule User do
    use Ecto.Schema
    import Ecto.Changeset

    @primary_key {:id, :binary_id, autogenerate: true}
    schema "sigra_invitation_claim_users_274_03" do
      field(:email, :string)
      field(:password, :string, virtual: true)
      field(:confirmed_at, :utc_datetime)
      timestamps(type: :utc_datetime_usec)
    end

    def registration_changeset(attrs) do
      %__MODULE__{}
      |> cast(attrs, [:email, :password])
      |> validate_required([:email, :password])
      |> validate_length(:password, min: 12)
      |> unique_constraint(:email, name: "sigra_invitation_claim_users_274_03_email_index")
    end
  end

  defmodule Organization do
    use Ecto.Schema

    @primary_key {:id, :binary_id, autogenerate: true}
    schema "sigra_invitation_claim_orgs_274_03" do
      field(:name, :string)
      field(:slug, :string)
      timestamps(type: :utc_datetime_usec)
    end
  end

  defmodule Membership do
    use Ecto.Schema

    @primary_key {:id, :binary_id, autogenerate: true}
    schema "sigra_invitation_claim_memberships_274_03" do
      field(:organization_id, :binary_id)
      field(:user_id, :binary_id)
      field(:role, Ecto.Enum, values: [:owner, :admin, :member])
      timestamps(type: :utc_datetime_usec)
    end
  end

  defmodule Invitation do
    use Ecto.Schema

    @primary_key {:id, :binary_id, autogenerate: true}
    schema "sigra_invitation_claim_invitations_274_03" do
      field(:email, :string)
      field(:role, Ecto.Enum, values: [:owner, :admin, :member])
      field(:hashed_token, :binary)
      field(:expires_at, :utc_datetime)
      field(:accepted_at, :utc_datetime)
      field(:accepted_by_id, :binary_id)
      field(:revoked_at, :utc_datetime)
      field(:revoked_by_id, :binary_id)
      field(:organization_id, :binary_id)
      field(:invited_by_id, :binary_id)
      timestamps(type: :utc_datetime)
    end
  end

  defmodule BarrierRepo do
    @moduledoc false
    @repo Sigra.Test.PostgresRepo

    def get_by(schema, clauses), do: @repo.get_by(schema, clauses)
    def get(schema, id), do: @repo.get(schema, id)
    def one(query), do: @repo.one(query)
    def all(query), do: @repo.all(query)

    def set_mode(mode), do: Process.put({__MODULE__, :mode}, mode)

    def transact(multi) do
      case Process.get({__MODULE__, :mode}) do
        {:before, parent, ref, label} ->
          send(parent, {:before_transaction, ref, label, self(), backend_pid(@repo)})
          wait_for_release!(ref, label)
          @repo.transact(multi)

        {:after_writes, parent, ref, label} ->
          barrier =
            Ecto.Multi.new()
            |> Ecto.Multi.run(:phase274_invitation_barrier, fn repo, _changes ->
              send(parent, {:after_writes, ref, label, self(), backend_pid(repo)})
              wait_for_release!(ref, label)
              {:ok, :released}
            end)

          @repo.transact(Ecto.Multi.append(multi, barrier))

        nil ->
          @repo.transact(multi)
      end
    end

    defp backend_pid(repo) do
      %{rows: [[pid]]} = repo.query!("SELECT pg_backend_pid()", [])
      pid
    end

    defp wait_for_release!(ref, label) do
      receive do
        {:release_transaction, ^ref, ^label} -> :ok
      after
        5_000 -> raise "invitation transaction rendezvous timed out"
      end
    end
  end

  setup %{repo: repo} do
    Sigra.Test.PostgresCase.checkout_repo!(fn repo ->
      Ecto.Adapters.SQL.query!(
        repo,
        """
        CREATE TABLE IF NOT EXISTS #{@users_table} (
          id uuid PRIMARY KEY,
          email text NOT NULL,
          confirmed_at timestamp(0),
          inserted_at timestamp(6) NOT NULL DEFAULT now(),
          updated_at timestamp(6) NOT NULL DEFAULT now()
        )
        """,
        []
      )

      Ecto.Adapters.SQL.query!(
        repo,
        "CREATE UNIQUE INDEX IF NOT EXISTS sigra_invitation_claim_users_274_03_email_index ON #{@users_table} (email)",
        []
      )

      Ecto.Adapters.SQL.query!(
        repo,
        """
        CREATE TABLE IF NOT EXISTS #{@orgs_table} (
          id uuid PRIMARY KEY,
          name text NOT NULL,
          slug text NOT NULL,
          inserted_at timestamp(6) NOT NULL DEFAULT now(),
          updated_at timestamp(6) NOT NULL DEFAULT now()
        )
        """,
        []
      )

      Ecto.Adapters.SQL.query!(
        repo,
        """
        CREATE TABLE IF NOT EXISTS #{@memberships_table} (
          id uuid PRIMARY KEY,
          organization_id uuid NOT NULL,
          user_id uuid NOT NULL,
          role text NOT NULL,
          inserted_at timestamp(6) NOT NULL DEFAULT now(),
          updated_at timestamp(6) NOT NULL DEFAULT now()
        )
        """,
        []
      )

      Ecto.Adapters.SQL.query!(
        repo,
        "CREATE UNIQUE INDEX IF NOT EXISTS sigra_invitation_claim_memberships_274_03_org_user_index ON #{@memberships_table} (organization_id, user_id)",
        []
      )

      Ecto.Adapters.SQL.query!(
        repo,
        """
        CREATE TABLE IF NOT EXISTS #{@invitations_table} (
          id uuid PRIMARY KEY,
          email text NOT NULL,
          role text NOT NULL,
          hashed_token bytea NOT NULL,
          expires_at timestamp(0) NOT NULL,
          accepted_at timestamp(0),
          accepted_by_id uuid,
          revoked_at timestamp(0),
          revoked_by_id uuid,
          organization_id uuid NOT NULL,
          invited_by_id uuid NOT NULL,
          inserted_at timestamp(0) NOT NULL DEFAULT now(),
          updated_at timestamp(0) NOT NULL DEFAULT now()
        )
        """,
        []
      )
    end)

    %{repo: repo}
  end

  test "concurrent signup claims use independent connections and leave one persisted user and membership",
       %{
         repo: repo
       } do
    with_fixture(repo, fn fixture ->
      config = config()
      ref = make_ref()
      first = start_signup(repo, config, fixture, :before, ref, :first)
      second = start_signup(repo, config, fixture, :before, ref, :second)

      first_wait = await_before_transaction(ref, :first)
      second_wait = await_before_transaction(ref, :second)
      assert first_wait.backend_pid != second_wait.backend_pid

      send(first_wait.pid, {:release_transaction, ref, :first})
      send(second_wait.pid, {:release_transaction, ref, :second})

      results = [Task.await(first, 10_000), Task.await(second, 10_000)]

      assert Enum.count(results, &match?({:ok, %{user: _, membership: _, invitation: _}}, &1)) ==
               1

      assert Enum.count(results, &(&1 == {:error, :already_accepted})) == 1

      user = repo.get_by!(User, email: fixture.email)
      invitation = repo.get!(Invitation, fixture.invitation_id)
      membership = repo.get_by!(Membership, organization_id: fixture.organization_id)

      assert user.confirmed_at
      assert membership.user_id == user.id
      assert membership.role == :member
      assert invitation.accepted_at
      assert invitation.accepted_by_id == user.id
      assert is_nil(invitation.revoked_at)
    end)
  end

  test "a committed revocation wins over a claimant waiting to transact", %{repo: repo} do
    with_fixture(repo, fn fixture ->
      config = config()
      ref = make_ref()
      revoker = start_revoke(repo, config, fixture, :after_writes, ref, :revoke)
      revoke_wait = await_after_writes(ref, :revoke)
      claimant = start_signup(repo, config, fixture, :before, ref, :claim)
      claim_wait = await_before_transaction(ref, :claim)
      assert revoke_wait.backend_pid != claim_wait.backend_pid

      send(revoke_wait.pid, {:release_transaction, ref, :revoke})
      assert {:ok, %Invitation{revoked_at: revoked_at}} = Task.await(revoker, 10_000)
      assert revoked_at

      send(claim_wait.pid, {:release_transaction, ref, :claim})
      assert {:error, :revoked} = Task.await(claimant, 10_000)

      invitation = repo.get!(Invitation, fixture.invitation_id)
      assert invitation.revoked_at
      assert is_nil(invitation.accepted_at)
      assert count_users(repo, fixture.email) == 0
      assert count_memberships(repo, fixture.organization_id) == 0
    end)
  end

  test "acceptance commits before a stale revocation and stays accepted", %{repo: repo} do
    with_fixture(repo, fn fixture ->
      config = config()
      ref = make_ref()
      claimant = start_signup(repo, config, fixture, :after_writes, ref, :claim)
      claim_wait = await_after_writes(ref, :claim)
      revoker = start_revoke(repo, config, fixture, :before, ref, :revoke)
      revoke_wait = await_before_transaction(ref, :revoke)
      assert claim_wait.backend_pid != revoke_wait.backend_pid

      send(claim_wait.pid, {:release_transaction, ref, :claim})
      assert {:ok, %{user: user, membership: membership}} = Task.await(claimant, 10_000)
      assert membership.user_id == user.id

      send(revoke_wait.pid, {:release_transaction, ref, :revoke})
      assert {:error, :not_pending} = Task.await(revoker, 10_000)

      invitation = repo.get!(Invitation, fixture.invitation_id)
      assert invitation.accepted_at
      assert invitation.accepted_by_id == user.id
      assert is_nil(invitation.revoked_at)
      assert count_users(repo, fixture.email) == 1
      assert count_memberships(repo, fixture.organization_id) == 1
    end)
  end

  test "failed signup rolls back its invitation claim and leaves no user or membership", %{
    repo: repo
  } do
    with_fixture(repo, fn fixture ->
      config =
        config()
        |> Map.put(:user_registration_changeset_fn, fn attrs ->
          User.registration_changeset(attrs)
          |> Changeset.add_error(:password, "is rejected", validation: :length)
        end)

      assert {:error, %Ecto.Changeset{}} =
               Sandbox.unboxed_run(repo, fn ->
                 Invitations.accept_with_signup(config, fixture.token, signup_params(fixture))
               end)

      invitation = repo.get!(Invitation, fixture.invitation_id)
      assert is_nil(invitation.accepted_at)
      assert is_nil(invitation.revoked_at)
      assert count_users(repo, fixture.email) == 0
      assert count_memberships(repo, fixture.organization_id) == 0
    end)
  end

  test "claim rereads database expiry after an invitee waits", %{repo: repo} do
    with_fixture(repo, fn fixture ->
      config = config()
      ref = make_ref()
      claimant = start_signup(repo, config, fixture, :before, ref, :claim)
      claim_wait = await_before_transaction(ref, :claim)

      Sandbox.unboxed_run(repo, fn ->
        invitation = repo.get!(Invitation, fixture.invitation_id)
        expired_at = DateTime.utc_now() |> DateTime.add(-1, :day) |> DateTime.truncate(:second)
        repo.update!(Changeset.change(invitation, expires_at: expired_at))
      end)

      send(claim_wait.pid, {:release_transaction, ref, :claim})
      assert {:error, :expired} = Task.await(claimant, 10_000)

      invitation = repo.get!(Invitation, fixture.invitation_id)
      assert is_nil(invitation.accepted_at)
      assert count_users(repo, fixture.email) == 0
      assert count_memberships(repo, fixture.organization_id) == 0
    end)
  end

  test "claim rechecks signed-envelope TTL after the claimant waits", %{repo: repo} do
    with_fixture(repo, fn fixture ->
      config = config(invitation_ttl: 3_000)
      ref = make_ref()
      claimant = start_signup(repo, config, fixture, :before, ref, :claim)
      claim_wait = await_before_transaction(ref, :claim)

      Process.send_after(claim_wait.pid, {:release_transaction, ref, :claim}, 3_200)
      assert {:error, :expired} = Task.await(claimant, 8_000)

      assert is_nil(repo.get!(Invitation, fixture.invitation_id).accepted_at)
      assert count_users(repo, fixture.email) == 0
      assert count_memberships(repo, fixture.organization_id) == 0
    end)
  end

  test "membership role comes from the locked invitation row", %{repo: repo} do
    with_fixture(repo, fn fixture ->
      config = config()
      ref = make_ref()
      claimant = start_signup(repo, config, fixture, :before, ref, :claim)
      claim_wait = await_before_transaction(ref, :claim)

      Sandbox.unboxed_run(repo, fn ->
        invitation = repo.get!(Invitation, fixture.invitation_id)
        repo.update!(Changeset.change(invitation, role: :admin))
      end)

      send(claim_wait.pid, {:release_transaction, ref, :claim})
      assert {:ok, %{membership: %Membership{role: :admin}}} = Task.await(claimant, 10_000)
    end)
  end

  defp config(overrides \\ []) do
    Map.merge(
      %{
        repo: BarrierRepo,
        schemas: %{
          user: User,
          organization: Organization,
          membership: Membership,
          invitation: Invitation
        },
        roles: [:owner, :admin, :member],
        owner_role: :owner,
        audit_schema: nil,
        hooks: [],
        invitation_ttl: :timer.hours(24 * 7),
        emails_module: nil,
        secret_key_base: @secret,
        user_registration_changeset_fn: &User.registration_changeset/1
      },
      Map.new(overrides)
    )
  end

  defp with_fixture(repo, fun) do
    fixture =
      Sandbox.unboxed_run(repo, fn ->
        suffix = System.unique_integer([:positive])
        email = "invitee-#{suffix}@example.test"
        inviter = repo.insert!(%User{email: "inviter-#{suffix}@example.test"})
        organization = repo.insert!(%Organization{name: "Org #{suffix}", slug: "org-#{suffix}"})
        {token, hashed_token} = Sigra.Token.generate_invite_envelope(@secret, email)
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        invitation =
          repo.insert!(%Invitation{
            email: email,
            role: :member,
            hashed_token: hashed_token,
            expires_at: DateTime.add(now, 7, :day),
            organization_id: organization.id,
            invited_by_id: inviter.id
          })

        %{
          email: email,
          token: token,
          invitation_id: invitation.id,
          organization_id: organization.id,
          inviter_id: inviter.id
        }
      end)

    try do
      fun.(fixture)
    after
      Sandbox.unboxed_run(repo, fn ->
        repo.delete_all(
          from(m in Membership, where: m.organization_id == ^fixture.organization_id)
        )

        repo.delete_all(from(i in Invitation, where: i.id == ^fixture.invitation_id))

        repo.delete_all(
          from(u in User, where: u.email == ^fixture.email or u.id == ^fixture.inviter_id)
        )

        repo.delete_all(from(o in Organization, where: o.id == ^fixture.organization_id))
      end)
    end
  end

  defp start_signup(repo, config, fixture, mode, ref, label) do
    parent = self()

    Task.async(fn ->
      Sandbox.unboxed_run(repo, fn ->
        BarrierRepo.set_mode({mode, parent, ref, label})
        Invitations.accept_with_signup(config, fixture.token, signup_params(fixture))
      end)
    end)
  end

  defp start_revoke(repo, config, fixture, mode, ref, label) do
    parent = self()

    Task.async(fn ->
      Sandbox.unboxed_run(repo, fn ->
        BarrierRepo.set_mode({mode, parent, ref, label})

        Invitations.revoke(
          config,
          fixture.invitation_id,
          %{
            user: %{id: fixture.inviter_id},
            active_organization: %{id: fixture.organization_id},
            membership: %{role: :owner}
          }
        )
      end)
    end)
  end

  defp await_before_transaction(ref, label) do
    assert_receive {:before_transaction, ^ref, ^label, pid, backend_pid}, 5_000
    %{pid: pid, backend_pid: backend_pid}
  end

  defp await_after_writes(ref, label) do
    assert_receive {:after_writes, ^ref, ^label, pid, backend_pid}, 5_000
    %{pid: pid, backend_pid: backend_pid}
  end

  defp signup_params(fixture) do
    %{"email" => String.upcase(fixture.email), "password" => "invite-password-123"}
  end

  defp count_users(repo, email) do
    repo.aggregate(from(u in User, where: u.email == ^email), :count, :id)
  end

  defp count_memberships(repo, organization_id) do
    repo.aggregate(
      from(m in Membership, where: m.organization_id == ^organization_id),
      :count,
      :id
    )
  end
end
