alias SigraPasskeysDefault.Accounts
alias SigraPasskeysDefault.Accounts.User
alias SigraPasskeysDefault.Repo

email = System.fetch_env!("SIGRA_GENERATED_AUTH_EMAIL")
password = System.fetch_env!("SIGRA_GENERATED_AUTH_PASSWORD")

{:ok, user} = Accounts.register_user(%{"email" => email, "password" => password})

confirmed_user =
  user
  |> User.confirm_changeset()
  |> Repo.update!()

unless confirmed_user.confirmed_at do
  raise "generated passkey recovery fixture was not confirmed"
end

IO.puts("Seeded confirmed generated auth fixture #{confirmed_user.email}")
