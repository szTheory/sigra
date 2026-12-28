unless Mix.env() == :dev do
  raise "generated invitation fixtures are restricted to the disposable dev host"
end

run_id = System.fetch_env!("SIGRA_GENERATED_AUTH_RUN_ID")
fixture_started_at = System.monotonic_time(:millisecond)
expected_db = System.fetch_env!("SIGRA_GENERATED_AUTH_DB")
invited_email = System.fetch_env!("SIGRA_GENERATED_AUTH_INVITATION_EMAIL")
existing_invitation_email = System.fetch_env!("SIGRA_GENERATED_AUTH_EXISTING_INVITATION_EMAIL")
accepted_invitation_email = System.fetch_env!("SIGRA_GENERATED_AUTH_ACCEPTED_INVITATION_EMAIL")
expired_invitation_email = System.fetch_env!("SIGRA_GENERATED_AUTH_EXPIRED_INVITATION_EMAIL")
revoked_invitation_email = System.fetch_env!("SIGRA_GENERATED_AUTH_REVOKED_INVITATION_EMAIL")
inviter_email = System.fetch_env!("SIGRA_GENERATED_AUTH_INVITER_EMAIL")
expected_port = System.fetch_env!("SIGRA_PUBLIC_AUTH_PORT") |> String.to_integer()
run_root = Path.expand(System.fetch_env!("SIGRA_GENERATED_AUTH_RUN_ROOT"))
ready_file = Path.expand(System.fetch_env!("SIGRA_GENERATED_AUTH_READY_FILE"))

ready_relative = Path.relative_to(ready_file, run_root)

unless Regex.match?(~r/\Asigrapublicauth[a-z0-9]+\z/, run_id) and
         Regex.match?(~r/\Asigra_pa_[a-z0-9]+\z/, expected_db) and
         Regex.match?(
           ~r/\Ainvitation-[a-z0-9]+-accessibility-review@example\.test\z/,
           invited_email
         ) and
         Regex.match?(
           ~r/\Aexisting-invitation-[a-z0-9]+@example\.test\z/,
           existing_invitation_email
         ) and
         Regex.match?(
           ~r/\Aaccepted-invitation-[a-z0-9]+@example\.test\z/,
           accepted_invitation_email
         ) and
         Regex.match?(
           ~r/\Aexpired-invitation-[a-z0-9]+@example\.test\z/,
           expired_invitation_email
         ) and
         Regex.match?(
           ~r/\Arevoked-invitation-[a-z0-9]+@example\.test\z/,
           revoked_invitation_email
         ) and
         Regex.match?(~r/\Ainviter-[a-z0-9]+@example\.test\z/, inviter_email) and
         expected_port in 1..65_535 and
         ready_relative not in [".."] and
         not String.starts_with?(ready_relative, "../") do
  raise "generated invitation fixture identity is outside the run-owned boundary"
end

alias SigraPublicAuth.Accounts
alias SigraPublicAuth.Accounts.User
alias SigraPublicAuth.Organizations
alias SigraPublicAuth.Repo
alias SigraPublicAuthWeb.Endpoint
alias SigraPublicAuth.Accounts.Scope

unless Keyword.get(Repo.config(), :database) == expected_db do
  raise "generated invitation fixture database does not match the run-owned database"
end

org_config = Organizations.__sigra_org_config__()

unless is_binary(org_config.secret_key_base) and is_function(org_config.url_builder, 1) and
         org_config.emails_module == SigraPublicAuth.Accounts.Emails do
  raise "generated invitation context is missing its signing, URL, or mailer configuration"
end

endpoint_url = Endpoint.url()
endpoint = URI.parse(endpoint_url)

unless endpoint.scheme == "http" and endpoint.host in ["127.0.0.1", "localhost"] and
         endpoint.port == expected_port do
  raise "generated invitation endpoint does not match its run-owned host and port"
end

expected_host = endpoint.host

{:ok, inviter} =
  Accounts.register_user(
    %{
      "email" => inviter_email,
      "password" => "CorrectHorseBatteryStaple123!"
    },
    []
  )

{:ok, organization} =
  Organizations.create_organization(Scope.for_user(inviter), %{
    name: "Generated invitation #{run_id}",
    slug: "invite-proof"
  })

membership = Organizations.get_membership(inviter, organization)

unless membership && membership.role in [:owner, :admin] do
  raise "generated inviter does not have an authorized organization membership"
end

inviter_scope = Scope.for_user(inviter)
actor = %Scope{inviter_scope | active_organization: organization, membership: membership}

{:ok, existing_user} =
  Accounts.register_user(
    %{
      "email" => existing_invitation_email,
      "password" => "CorrectHorseBatteryStaple123!"
    },
    []
  )

Repo.update!(User.confirm_changeset(existing_user))

{:ok, accepted_user} =
  Accounts.register_user(
    %{
      "email" => accepted_invitation_email,
      "password" => "CorrectHorseBatteryStaple123!"
    },
    []
  )

accepted_user = Repo.update!(User.confirm_changeset(accepted_user))

:ok =
  :telemetry.attach_many(
    "generated-public-auth-invitation-#{run_id}",
    [
      [:sigra, :invitation, :email_sent],
      [:sigra, :invitation, :email_delivery_failed],
      [:sigra, :invitation, :email_skipped]
    ],
    fn event, _measurements, metadata, owner ->
      send(owner, {:generated_invitation_delivery, event, metadata})
    end,
    self()
  )

create_and_confirm_delivery = fn recipient ->
  {:ok, invitation} =
    Organizations.create_invitation(%{
      actor: actor,
      organization_id: organization.id,
      email: recipient,
      role: :member,
      invited_by_id: inviter.id
    })

  encoded_token = Map.fetch!(invitation, :__encoded_token__)
  invitation_url = Organizations.invitation_url(encoded_token)
  parsed_invitation_url = URI.parse(invitation_url)

  unless parsed_invitation_url.scheme == "http" and parsed_invitation_url.host == expected_host and
           parsed_invitation_url.port == expected_port and
           String.starts_with?(parsed_invitation_url.path || "", "/invitations/") do
    raise "generated invitation URL does not match its run-owned endpoint"
  end

  receive do
    {:generated_invitation_delivery, [:sigra, :invitation, :email_sent], %{invitation_id: id}}
    when id == invitation.id ->
      :ok

    {:generated_invitation_delivery, [:sigra, :invitation, :email_delivery_failed], metadata} ->
      raise "generated invitation email delivery failed: #{inspect(Map.get(metadata, :reason))}"

    {:generated_invitation_delivery, [:sigra, :invitation, :email_skipped], metadata} ->
      raise "generated invitation email delivery was skipped: #{inspect(Map.get(metadata, :reason))}"
  after
    15_000 ->
      raise "generated invitation email delivery was not confirmed before the fixture deadline"
  end

  invitation
end

_signup_invitation = create_and_confirm_delivery.(invited_email)
_existing_invitation = create_and_confirm_delivery.(existing_invitation_email)
accepted_invitation = create_and_confirm_delivery.(accepted_invitation_email)
expired_invitation = create_and_confirm_delivery.(expired_invitation_email)
revoked_invitation = create_and_confirm_delivery.(revoked_invitation_email)

{:ok, _acceptance} =
  Organizations.accept_invitation(
    Map.fetch!(accepted_invitation, :__encoded_token__),
    accepted_user
  )

expired_at = DateTime.utc_now() |> DateTime.add(-1, :day) |> DateTime.truncate(:second)
Repo.update!(Ecto.Changeset.change(expired_invitation, expires_at: expired_at))

{:ok, _revoked_invitation} = Organizations.revoke_invitation(revoked_invitation.id, actor)

File.write!(ready_file, "ready\n")

fixture_seconds = div(System.monotonic_time(:millisecond) - fixture_started_at, 1_000)

IO.puts(
  "generated-invitation: delivered and persisted signup, existing, accepted, expired, and revoked fixtures for run #{run_id}; fixture_setup_seconds=#{fixture_seconds}"
)
