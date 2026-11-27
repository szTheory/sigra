unless Mix.env() == :dev do
  raise "generated reactivation fixtures are restricted to the disposable dev host"
end

run_id = System.fetch_env!("SIGRA_GENERATED_AUTH_RUN_ID")
expected_db = System.fetch_env!("SIGRA_GENERATED_AUTH_DB")
run_root = Path.expand(System.fetch_env!("SIGRA_GENERATED_AUTH_RUN_ROOT"))
date_file = Path.expand(System.fetch_env!("SIGRA_GENERATED_AUTH_REACTIVATION_DATE_FILE"))
keep_email = System.fetch_env!("SIGRA_GENERATED_AUTH_REACTIVATION_KEEP_EMAIL")
signout_email = System.fetch_env!("SIGRA_GENERATED_AUTH_REACTIVATION_SIGNOUT_EMAIL")
active_email = System.fetch_env!("SIGRA_GENERATED_AUTH_REACTIVATION_ACTIVE_EMAIL")
password = System.fetch_env!("SIGRA_GENERATED_AUTH_REACTIVATION_PASSWORD")

relative_date_file = Path.relative_to(date_file, run_root)

unless Regex.match?(~r/\Asigrapublicauth[a-z0-9]+\z/, run_id) and
         Regex.match?(~r/\Asigra_pa_[a-z0-9]+\z/, expected_db) and
         Enum.all?([keep_email, signout_email, active_email], fn email ->
           Regex.match?(
             ~r/\A(keep|signout|active)-#{Regex.escape(run_id)}@example\.test\z/,
             email
           )
         end) and
         relative_date_file not in [".."] and
         not String.starts_with?(relative_date_file, "../") do
  raise "generated reactivation fixture identity is outside the run-owned boundary"
end

alias SigraPublicAuth.Accounts
alias SigraPublicAuth.Repo

unless Keyword.get(Repo.config(), :database) == expected_db do
  raise "generated reactivation fixture database does not match the run-owned database"
end

defmodule SigraPublicAuth.GeneratedReactivationSeed do
  def confirmed_account(email, password) do
    {:ok, user} =
      SigraPublicAuth.Accounts.register_user(%{"email" => email, "password" => password})

    confirmed =
      SigraPublicAuth.Repo.update!(SigraPublicAuth.Accounts.User.confirm_changeset(user))

    unless confirmed.confirmed_at do
      raise "generated reactivation fixture account was not confirmed"
    end

    confirmed
  end

  def schedule_deletion_with_password_proof(user, password) do
    accounts = SigraPublicAuth.Accounts
    raw_token = accounts.generate_user_session_token(user)
    {session_user, session} = accounts.get_user_and_session_by_token(raw_token)

    unless session_user.id == user.id and
             Sigra.Crypto.verify_password(password, session_user.hashed_password) do
      raise "generated reactivation fixture password proof failed"
    end

    :ok = accounts.confirm_sudo(session.hashed_token)

    accounts.schedule_deletion(user,
      scope: SigraPublicAuth.Accounts.Scope.for_user(user),
      session_hash: session.hashed_token
    )
  end
end

keep_user = SigraPublicAuth.GeneratedReactivationSeed.confirmed_account(keep_email, password)

signout_user =
  SigraPublicAuth.GeneratedReactivationSeed.confirmed_account(signout_email, password)

active_user = SigraPublicAuth.GeneratedReactivationSeed.confirmed_account(active_email, password)

{:ok, keep_scheduled, keep_date} =
  SigraPublicAuth.GeneratedReactivationSeed.schedule_deletion_with_password_proof(
    keep_user,
    password
  )

{:ok, signout_scheduled, signout_date} =
  SigraPublicAuth.GeneratedReactivationSeed.schedule_deletion_with_password_proof(
    signout_user,
    password
  )

unless Accounts.deletion_scheduled?(keep_scheduled) and
         Accounts.deletion_scheduled?(signout_scheduled) and
         not Accounts.deletion_scheduled?(active_user) do
  raise "generated reactivation fixture lifecycle state was not established"
end

now = DateTime.utc_now()

if DateTime.diff(keep_date, now, :second) < 3_600 or
     DateTime.diff(signout_date, now, :second) < 3_600 do
  raise "generated reactivation fixture grace period is too short for the bounded browser run"
end

formatted_date = Calendar.strftime(keep_date, "%B %d, %Y")

unless Calendar.strftime(signout_date, "%B %d, %Y") == formatted_date do
  raise "generated reactivation fixture dates differ"
end

File.write!(date_file, formatted_date <> "\n")

IO.puts(
  "generated reactivation: two scheduled fixtures and one active fixture ready for #{formatted_date}"
)
