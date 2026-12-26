defmodule Sigra.Auth.ResetCompletionAtomicityTest do
  use Sigra.Test.PostgresCase, async: false

  import Ecto.Query

  alias Ecto.Adapters.SQL.Sandbox
  alias Sigra.Auth

  @secret String.duplicate("r", 64)
  @users_table "sigra_reset_completion_users_274_02"
  @tokens_table "sigra_reset_completion_tokens_274_02"
  @sessions_table "sigra_reset_completion_sessions_274_02"

  defmodule User do
    use Ecto.Schema

    @primary_key {:id, :binary_id, autogenerate: true}
    schema "sigra_reset_completion_users_274_02" do
      field(:email, :string)
      field(:hashed_password, :string)
      field(:account_note, :string)
      timestamps(type: :utc_datetime_usec)
    end

    def changeset(user, attrs) do
      Ecto.Changeset.cast(user, attrs, [:email, :hashed_password, :account_note])
    end
  end

  defmodule UserToken do
    use Ecto.Schema

    @primary_key {:id, :binary_id, autogenerate: true}
    schema "sigra_reset_completion_tokens_274_02" do
      field(:token, :binary)
      field(:context, :string)
      field(:sent_to, :string)
      field(:user_id, :binary_id)
      timestamps(type: :utc_datetime_usec)
    end
  end

  defmodule UserSession do
    use Ecto.Schema

    @primary_key {:id, :binary_id, autogenerate: true}
    schema "sigra_reset_completion_sessions_274_02" do
      field(:hashed_token, :binary)
      field(:type, :string, default: "standard")
      field(:ip, :string)
      field(:user_agent, :string)
      field(:geo_city, :string)
      field(:geo_country_code, :string)
      field(:active_organization_id, :binary_id)
      field(:last_active_at, :utc_datetime_usec)
      field(:sudo_at, :utc_datetime_usec)
      field(:user_id, :binary_id)
      timestamps(type: :utc_datetime_usec, updated_at: false)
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
          hashed_password text NOT NULL,
          account_note text,
          inserted_at timestamp(6) NOT NULL DEFAULT now(),
          updated_at timestamp(6) NOT NULL DEFAULT now()
        )
        """,
        []
      )

      Ecto.Adapters.SQL.query!(
        repo,
        """
        CREATE TABLE IF NOT EXISTS #{@tokens_table} (
          id uuid PRIMARY KEY,
          token bytea NOT NULL,
          context text NOT NULL,
          sent_to text NOT NULL,
          user_id uuid NOT NULL REFERENCES #{@users_table}(id) ON DELETE CASCADE,
          inserted_at timestamp(6) NOT NULL DEFAULT now(),
          updated_at timestamp(6) NOT NULL DEFAULT now()
        )
        """,
        []
      )

      Ecto.Adapters.SQL.query!(
        repo,
        """
        CREATE TABLE IF NOT EXISTS #{@sessions_table} (
          id uuid PRIMARY KEY,
          hashed_token bytea NOT NULL,
          type text NOT NULL DEFAULT 'standard',
          ip text,
          user_agent text,
          geo_city text,
          geo_country_code text,
          active_organization_id uuid,
          last_active_at timestamp(6),
          sudo_at timestamp(6),
          user_id uuid NOT NULL REFERENCES #{@users_table}(id) ON DELETE CASCADE,
          inserted_at timestamp(6) NOT NULL DEFAULT now()
        )
        """,
        []
      )
    end)

    %{repo: repo}
  end

  test "a signed reset token has one winner across distinct connections", %{repo: repo} do
    with_fixture(repo, 1, 0, fn fixture ->
      token = hd(fixture.encoded_tokens)
      assert_one_redemption_wins(repo, fixture.user_id, [token, token])
    end)
  end

  test "two outstanding reset tokens for one user serialize without deadlock", %{repo: repo} do
    with_fixture(repo, 2, 0, fn fixture ->
      assert_one_redemption_wins(repo, fixture.user_id, fixture.encoded_tokens)
    end)
  end

  test "password validation failure preserves the token and account until correction", %{
    repo: repo
  } do
    with_fixture(repo, 2, 2, fn fixture ->
      failed_changeset = fn user, _attrs ->
        user
        |> Ecto.Changeset.change(account_note: "unchanged")
        |> Ecto.Changeset.add_error(:hashed_password, "is too short", validation: :length)
      end

      assert {:error, %Ecto.Changeset{}} =
               Sandbox.unboxed_run(repo, fn ->
                 Auth.reset_password(
                   repo,
                   hd(fixture.encoded_tokens),
                   %{"password" => "short"},
                   reset_options(failed_changeset)
                 )
               end)

      assert repo.get!(User, fixture.user_id).hashed_password == "old-password"
      assert repo.get!(User, fixture.user_id).account_note == "preserve-me"

      assert repo.aggregate(
               from(session in UserSession, where: session.user_id == ^fixture.user_id),
               :count,
               :id
             ) == 2

      assert repo.aggregate(
               from(token in UserToken, where: token.user_id == ^fixture.user_id),
               :count,
               :id
             ) == 2

      assert {:ok, %User{hashed_password: "corrected-password"}} =
               Sandbox.unboxed_run(repo, fn ->
                 Auth.reset_password(
                   repo,
                   hd(fixture.encoded_tokens),
                   %{"password" => "corrected-password"},
                   reset_options(fn user, attrs ->
                     Ecto.Changeset.change(user, hashed_password: attrs["password"])
                   end)
                 )
               end)

      assert repo.aggregate(
               from(token in UserToken, where: token.user_id == ^fixture.user_id),
               :count,
               :id
             ) == 0

      assert repo.aggregate(
               from(token in UserToken, where: token.user_id == ^fixture.other_user_id),
               :count,
               :id
             ) == 1

      assert repo.get!(User, fixture.other_user_id).account_note == "other-account"
    end)
  end

  test "successful reset revokes generated sessions and disconnects after commit", %{repo: repo} do
    with_fixture(repo, 2, 2, fn fixture ->
      pubsub = :reset_completion_atomicity_pubsub
      start_supervised!({Phoenix.PubSub, name: pubsub})

      session_hashes = fixture.session_hashes
      Enum.each(session_hashes, &Phoenix.PubSub.subscribe(pubsub, session_topic(&1)))

      session_config =
        Sigra.Config.new!(
          repo: repo,
          user_schema: User,
          session: [store: Sigra.SessionStores.Ecto, session_schema: UserSession]
        )

      assert {:ok, %User{hashed_password: "reset-password"}} =
               Sandbox.unboxed_run(repo, fn ->
                 Auth.reset_password(
                   repo,
                   hd(fixture.encoded_tokens),
                   %{"password" => "reset-password"},
                   reset_options(fn user, attrs ->
                     Ecto.Changeset.change(user, hashed_password: attrs["password"])
                   end)
                   |> Keyword.merge(session_config: session_config, pubsub: pubsub)
                 )
               end)

      assert_receive :disconnect, 1_000
      assert_receive :disconnect, 1_000

      assert repo.aggregate(
               from(session in UserSession, where: session.user_id == ^fixture.user_id),
               :count,
               :id
             ) == 0

      assert repo.aggregate(
               from(session in UserSession, where: session.user_id == ^fixture.other_user_id),
               :count,
               :id
             ) == 1
    end)
  end

  defp assert_one_redemption_wins(repo, user_id, encoded_tokens) do
    parent = self()
    rendezvous = make_ref()

    tasks =
      Enum.zip(encoded_tokens, ["new-password-one", "new-password-two"])
      |> Enum.map(fn {encoded_token, password} ->
        Task.async(fn ->
          Sandbox.unboxed_run(repo, fn ->
            backend_id =
              repo.query!("SELECT pg_backend_pid()", []).rows
              |> hd()
              |> hd()

            send(parent, {:connection_ready, rendezvous, self(), backend_id})

            receive do
              {:start_redemption, ^rendezvous} -> :ok
            after
              5_000 -> raise "reset redemption did not reach the rendezvous"
            end

            changeset_fn = fn user, attrs ->
              send(parent, {:claim_ready, rendezvous, self()})

              receive do
                {:release_claim, ^rendezvous} -> :ok
              after
                5_000 -> raise "reset claim did not receive its release"
              end

              Ecto.Changeset.change(user, hashed_password: attrs["password"])
            end

            Auth.reset_password(
              repo,
              encoded_token,
              %{"password" => password},
              reset_options(changeset_fn)
            )
          end)
        end)
      end)

    connections =
      for _ <- 1..2 do
        assert_receive {:connection_ready, ^rendezvous, _pid, backend_id}, 5_000
        backend_id
      end

    assert length(Enum.uniq(connections)) == 2
    Enum.each(tasks, &send(&1.pid, {:start_redemption, rendezvous}))

    assert_receive {:claim_ready, ^rendezvous, first_claim}, 5_000

    second_claim =
      receive do
        {:claim_ready, ^rendezvous, pid} -> pid
      after
        500 -> nil
      end

    send(first_claim, {:release_claim, rendezvous})
    if second_claim, do: send(second_claim, {:release_claim, rendezvous})

    results = Enum.map(tasks, &Task.await(&1, 10_000))

    assert Enum.count(results, &match?({:ok, %User{}}, &1)) == 1
    assert Enum.count(results, &(&1 == {:error, :token_invalid})) == 1

    assert repo.get!(User, user_id).hashed_password in [
             "new-password-one",
             "new-password-two"
           ]

    assert repo.aggregate(
             from(token in UserToken, where: token.user_id == ^user_id),
             :count,
             :id
           ) == 0
  end

  defp with_fixture(repo, token_count, session_count, fun) do
    fixture =
      Sandbox.unboxed_run(repo, fn ->
        user =
          insert_user!(
            repo,
            "reset-#{System.unique_integer([:positive])}@example.test",
            "old-password",
            "preserve-me"
          )

        other_user =
          insert_user!(
            repo,
            "other-#{System.unique_integer([:positive])}@example.test",
            "other-password",
            "other-account"
          )

        credentials =
          token_count
          |> then(&List.duplicate(:token, &1))
          |> Enum.map(fn _ -> insert_reset_token!(repo, user) end)

        other_token = insert_reset_token!(repo, other_user)

        session_hashes =
          session_count
          |> then(&List.duplicate(:session, &1))
          |> Enum.map(fn _ -> insert_session!(repo, user.id) end)

        _other_session = insert_session!(repo, other_user.id)

        %{
          user_id: user.id,
          other_user_id: other_user.id,
          encoded_tokens: Enum.map(credentials, & &1.encoded),
          session_hashes: session_hashes,
          other_token_hash: other_token.hashed
        }
      end)

    try do
      fun.(fixture)
    after
      Sandbox.unboxed_run(repo, fn ->
        repo.delete_all(
          from(token in UserToken,
            where: token.user_id in ^[fixture.user_id, fixture.other_user_id]
          )
        )

        repo.delete_all(
          from(session in UserSession,
            where: session.user_id in ^[fixture.user_id, fixture.other_user_id]
          )
        )

        repo.delete_all(
          from(user in User, where: user.id in ^[fixture.user_id, fixture.other_user_id])
        )
      end)
    end
  end

  defp insert_user!(repo, email, password, account_note) do
    %User{}
    |> User.changeset(%{email: email, hashed_password: password, account_note: account_note})
    |> repo.insert!()
  end

  defp insert_reset_token!(repo, user) do
    {raw_token, _raw_bytes_hash} = Sigra.Token.generate_hashed_token()
    hashed = Sigra.Token.hash_token(raw_token)
    signed = Plug.Crypto.sign(@secret, "sigra-reset-token", raw_token)
    encoded = Base.url_encode64(signed, padding: false)

    repo.insert!(%UserToken{
      token: hashed,
      context: "reset_password",
      sent_to: user.email,
      user_id: user.id
    })

    %{encoded: encoded, hashed: hashed}
  end

  defp insert_session!(repo, user_id) do
    hashed = :crypto.strong_rand_bytes(32)
    now = DateTime.utc_now()

    repo.insert!(%UserSession{
      hashed_token: hashed,
      user_id: user_id,
      last_active_at: now,
      inserted_at: now
    })

    hashed
  end

  defp reset_options(changeset_fn) do
    [
      secret_key_base: @secret,
      user_token_schema: UserToken,
      user_schema: User,
      changeset_fn: changeset_fn
    ]
  end

  defp session_topic(hash), do: "users_sessions:#{Base.url_encode64(hash)}"
end
