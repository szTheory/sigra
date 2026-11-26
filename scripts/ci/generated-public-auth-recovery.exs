unless Mix.env() == :dev do
  raise "generated recovery fixtures are restricted to the disposable dev host"
end

run_id = System.fetch_env!("SIGRA_GENERATED_AUTH_RUN_ID")
fixture_started_at = System.monotonic_time(:millisecond)
expected_db = System.fetch_env!("SIGRA_GENERATED_AUTH_DB")
fixture_email = System.fetch_env!("SIGRA_GENERATED_AUTH_EMAIL")
fixture_password = System.fetch_env!("SIGRA_GENERATED_AUTH_PASSWORD")
reset_completion_email = System.fetch_env!("SIGRA_GENERATED_AUTH_RESET_COMPLETION_EMAIL")
reset_completion_password = System.fetch_env!("SIGRA_GENERATED_AUTH_RESET_COMPLETION_PASSWORD")
run_root = Path.expand(System.fetch_env!("SIGRA_GENERATED_AUTH_RUN_ROOT"))
ready_file = Path.expand(System.fetch_env!("SIGRA_GENERATED_AUTH_READY_FILE"))
host_id = "generated-#{run_id}"

unless Regex.match?(~r/\Asigrapublicauth[a-z0-9]+\z/, run_id) and
         Regex.match?(~r/\Asigra_pa_[a-z0-9]+\z/, expected_db) and
         Regex.match?(~r/\Areset-[a-z0-9]+@example\.test\z/, fixture_email) and
         Regex.match?(~r/\Areset-completion-[a-z0-9]+@example\.test\z/, reset_completion_email) and
         Path.relative_to(ready_file, run_root) not in [".."] and
         not String.starts_with?(Path.relative_to(ready_file, run_root), "../") do
  raise "generated recovery fixture identity is outside the run-owned boundary"
end

alias SigraPublicAuth.Accounts
alias SigraPublicAuth.Accounts.User
alias SigraPublicAuth.GeneratedRecoveryDispatcher
alias SigraPublicAuth.Repo

unless Keyword.get(Repo.config(), :database) == expected_db do
  raise "generated recovery fixture database does not match the run-owned database"
end

configured_recovery = Application.fetch_env!(:sigra_public_auth, :sigra_recovery)

unless Keyword.get(configured_recovery, :host_id) == host_id and
         Keyword.get(configured_recovery, :dispatcher) == GeneratedRecoveryDispatcher do
  raise "generated recovery fixture dispatcher is not configured for this run"
end

GeneratedRecoveryDispatcher.setup_table()

{:ok, user} =
  Accounts.register_user(%{"email" => fixture_email, "password" => fixture_password}, [])

confirmed_user = Repo.update!(User.confirm_changeset(user))

{:ok, reset_completion_user} =
  Accounts.register_user(
    %{
      "email" => reset_completion_email,
      "password" => reset_completion_password
    },
    []
  )

confirmed_reset_completion_user = Repo.update!(User.confirm_changeset(reset_completion_user))

unless not is_nil(confirmed_user.confirmed_at) and
         not is_nil(confirmed_reset_completion_user.confirmed_at) do
  raise "generated recovery fixture account was not confirmed"
end

defmodule SigraPublicAuth.GeneratedPublicAuthRecoveryWorker do
  @dispatcher SigraPublicAuth.GeneratedRecoveryDispatcher
  @handler SigraPublicAuth.Accounts
  @repo SigraPublicAuth.Repo
  @host_id System.fetch_env!("SIGRA_GENERATED_AUTH_RUN_ID") |> then(&"generated-#{&1}")
  @interval_ms 250

  def start_link do
    Task.start_link(fn ->
      {:ok, _timer} = :timer.send_interval(@interval_ms, self(), :process_jobs)
      process_jobs(%{})
    end)
  end

  defp process_jobs(attempts) do
    receive do
      :process_jobs ->
        next_attempts = Enum.reduce(@dispatcher.jobs(), attempts, &process_job/2)
        process_jobs(next_attempts)
    end
  end

  defp process_job([id, @host_id, envelope], attempts) do
    case Map.get(attempts, id, 0) do
      :complete ->
        attempts

      prior_attempts ->
        result =
          Sigra.Recovery.process_request(id, @host_id, envelope,
            handler: @handler,
            dispatcher: @dispatcher,
            repo: @repo,
            secret_key_base: @handler.recovery_secret_key_base()
          )

        case result do
          {:ok, :delivered} ->
            IO.puts("generated-recovery: delivered")
            Map.put(attempts, id, :complete)

          {:ok, :no_delivery} ->
            IO.puts("generated-recovery: no-delivery")
            Map.put(attempts, id, :complete)

          {:error, _reason} when prior_attempts + 1 >= 2 ->
            IO.puts("generated-recovery: failed-after-two-attempts")
            Map.put(attempts, id, :complete)

          {:error, _reason} ->
            Map.put(attempts, id, prior_attempts + 1)
        end
    end
  end

  defp process_job(_other_job, attempts), do: attempts
end

{:ok, _worker} = SigraPublicAuth.GeneratedPublicAuthRecoveryWorker.start_link()

if System.fetch_env!("SIGRA_GENERATED_AUTH_INVITATION") == "enabled" do
  Code.require_file(Path.join(__DIR__, "generated-public-auth-invitations.exs"))
end

File.write!(ready_file, "ready\n")
fixture_seconds = div(System.monotonic_time(:millisecond) - fixture_started_at, 1_000)
IO.puts("generated-recovery: fixture ready; fixture_setup_seconds=#{fixture_seconds}")
