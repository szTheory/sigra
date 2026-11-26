unless Mix.env() == :dev do
  raise "generated invitation fixtures are restricted to the disposable dev host"
end

run_id = System.fetch_env!("SIGRA_GENERATED_AUTH_RUN_ID")
expected_db = System.fetch_env!("SIGRA_GENERATED_AUTH_DB")
invited_email = System.fetch_env!("SIGRA_GENERATED_AUTH_INVITATION_EMAIL")
expected_port = System.fetch_env!("SIGRA_PUBLIC_AUTH_PORT") |> String.to_integer()
run_root = Path.expand(System.fetch_env!("SIGRA_GENERATED_AUTH_RUN_ROOT"))
ready_file = Path.expand(System.fetch_env!("SIGRA_GENERATED_AUTH_READY_FILE"))

ready_relative = Path.relative_to(ready_file, run_root)

unless Regex.match?(~r/\Asigrapublicauth[a-z0-9]+\z/, run_id) and
         Regex.match?(~r/\Asigra_pa_[a-z0-9]+\z/, expected_db) and
         Regex.match?(~r/\Ainvitation-[a-z0-9]+-accessibility-review@example\.test\z/, invited_email) and
         expected_port in 1..65_535 and
         ready_relative not in [".."] and
         not String.starts_with?(ready_relative, "../") do
  raise "generated invitation fixture identity is outside the run-owned boundary"
end

alias SigraPublicAuth.Accounts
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

expected_host = "127.0.0.1"
expected_base_url = "http://#{expected_host}:#{expected_port}"
unless Endpoint.url() == expected_base_url do
  raise "generated invitation endpoint does not match its run-owned host and port"
end

{:ok, inviter} =
  Accounts.register_user(
    %{
      "email" => "inviter-#{run_id}@example.test",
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

{:ok, invitation} =
  Organizations.create_invitation(%{
    actor: actor,
    organization_id: organization.id,
    email: invited_email,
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

File.write!(ready_file, "ready\n")
IO.puts("generated-invitation: delivery ready for run-owned recipient")
