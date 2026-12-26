defmodule Sigra.Install.GeneratedConfirmationCIContractTest do
  use ExUnit.Case, async: true

  @root Path.expand("../../..", __DIR__)

  test "the required generated-host job runs the confirmation Chromium target on pull requests" do
    workflow = committed_read(".github/workflows/ci.yml")
    job = section(workflow, "  generated_admin_playwright_smoke:\n", "  ci-gate:\n")
    job_header = job |> String.split("    services:\n") |> hd()

    assert job =~ "run: scripts/ci/admin-acceptance-smoke.sh --test all"

    refute job_header =~ "if:",
           "generated-host acceptance must run on pull requests as well as other CI events"

    ci_gate = section(workflow, "  ci-gate:\n", nil)

    needs =
      ci_gate |> String.split("    needs:\n") |> Enum.at(1) |> String.split("    if:") |> hd()

    assert needs =~ "- install_smoke",
           "the persisted-state generated-host probe must stay on the required ci-gate"

    assert needs =~ "- generated_admin_playwright_smoke",
           "the browser confirmation journey must stay on the required ci-gate"
  end

  test "the all target invokes the isolated confirmation browser scenario on its live host" do
    script = read("scripts/ci/admin-acceptance-smoke.sh")
    all_target = section(script, "  all)\n", "  chrome)\n")
    confirmation_target = section(script, "  confirmation)\n", "  *)\n")

    assert all_target =~ "RUN_CONFIRMATION=true"
    assert script =~ "if [[ \"${RUN_CONFIRMATION:-false}\" == \"true\" ]]"
    assert script =~ "--project=generated-host-chromium"
    assert script =~ ~S|--output "${CONFIRMATION_OUTPUT}/test-results"|
    assert script =~ "private output directory created"
    assert script =~ "tests/generated-confirmation.spec.ts"
    assert confirmation_target =~ "RUN_CONFIRMATION=true"
    refute confirmation_target =~ "PLAYWRIGHT_OUTPUT=\"test-results/generated-confirmation\""

    install_smoke = read("scripts/ci/install-smoke.sh")
    admin_smoke = read("scripts/ci/admin-acceptance-smoke.sh")
    probe = read("scripts/ci/generated-confirmation-probe.exs")
    public_auth_spec = read("test/example/priv/playwright/tests/generated-public-auth.spec.ts")

    confirmation_browser_spec =
      read("test/example/priv/playwright/tests/generated-confirmation.spec.ts")

    playwright_config = read("test/example/priv/playwright/playwright.config.ts")
    auth_template = read("priv/templates/sigra.install/core/auth.ex")
    controller_template = read("priv/templates/sigra.install/core/confirmation_controller.ex")
    html_template = read("priv/templates/sigra.install/core/confirmation_html.ex")
    recovery_probe = read("scripts/ci/generated-reset-password-probe.exs")

    assert install_smoke =~ "generated-confirmation-probe.exs"
    assert install_smoke =~ "test/generated_confirmation_probe_test.exs"
    assert install_smoke =~ "SIGRA_INSTALL_SMOKE_CORE"
    assert install_smoke =~ "app_atom: inspect(String.to_atom(app_name))"
    assert install_smoke =~ "generated-confirmation-probe.log"
    assert install_smoke =~ "generated-auth-probes.log"
    assert install_smoke =~ "sigra-install-smoke-${TMP_APP_NAME}.XXXXXX"

    assert install_smoke =~
             ~S|MIX_ENV=test mix test test/generated_confirmation_probe_test.exs >"${probe_log}" 2>&1|

    assert install_smoke =~ "generated controller confirmation probe failed"
    assert install_smoke =~ "CI diagnostics are withheld"
    assert install_smoke =~ "SIGRA_INSTALL_SMOKE_SHOW_RAW_DIAGNOSTICS=1"
    assert install_smoke =~ "generated confirmation or reset probe failed"
    assert install_smoke =~ "generated capability, confirmation, or reset probe failed"
    assert admin_smoke =~ "--reporter=list"
    assert admin_smoke =~ "PLAYWRIGHT_NO_COPY_PROMPT=1"
    assert admin_smoke =~ "sigra-admin-confirmation-playwright.XXXXXX"
    assert admin_smoke =~ "rm -rf -- \"${CONFIRMATION_OUTPUT}\""
    assert admin_smoke =~ "SIGRA_ADMIN_SMOKE_SHOW_RAW_DIAGNOSTICS=1"
    assert admin_smoke =~ ~S|>"${confirmation_log}" 2>&1|

    {existing_app_guard, _} =
      :binary.match(install_smoke, "confirmation-only TMP_APP_DIR already exists")

    {diagnostics_trap, _} = :binary.match(install_smoke, "DIAGNOSTICS_DIR=\"$(mktemp")
    assert existing_app_guard < diagnostics_trap

    assert confirmation_browser_spec =~
             ~S|test.use({ screenshot: "off", trace: "off", video: "off" })|

    refute confirmation_browser_spec =~ "toHaveValue(confirmationCode)"
    refute confirmation_browser_spec =~ "expect(confirmationCode).toMatch"
    assert install_smoke =~ "--no-live"
    assert install_smoke =~ "generated-reset-password-probe.exs"
    assert install_smoke =~ "test/generated_reset_password_probe_test.exs"
    assert install_smoke =~ "core_mode: System.fetch_env!(\"SIGRA_INSTALL_SMOKE_CORE\")"
    assert recovery_probe =~ "if core_mode == \"live\" do"
    assert recovery_probe =~ "post(conn, \"/users/reset-password\""
    assert recovery_probe =~ "put(build_conn(), reset_path"

    assert probe =~
             "controller routes keep GET read-only and redeem only for the matching session"

    assert probe =~ "Phoenix.Router.route_info"
    assert probe =~ "anonymous_link = get(conn, link_path)"
    assert probe =~ "post(owner_link, link_path"
    assert probe =~ "visitor_post = post(visitor_link, link_path"
    assert probe =~ "controller code entry accepts mailed groups and rejects malformed values"
    assert probe =~ "controller code verifier forwards configured optional limiter settings"
    assert auth_template =~ "String.replace(code, \" \", \"\")"

    assert auth_template =~
             "max_code_attempts: Keyword.get(config.confirmation, :code_max_attempts, 5)"

    assert auth_template =~
             "code_window_ms: Keyword.get(config.confirmation, :code_window_seconds, 900) * 1_000"

    assert controller_template =~ "code = Map.get(params, \"code\")"
    refute html_template =~ "maxlength=\"6\""
    refute html_template =~ "pattern=\"[0-9]{6}\""

    assert recovery_probe =~
             "fresh generated host queues reset and magic requests without Oban or account-side effects"

    assert recovery_probe =~ "assert reset_flash[\"info\"] == @reset_flash"
    assert recovery_probe =~ "assert email_contains?(reset_email, user.email"
    assert recovery_probe =~ "assert email_contains?(magic_email, user.email"
    assert probe =~ "Repo.get!(User, owner.id).confirmed_at"

    assert public_auth_spec =~
             "test.use({ screenshot: \"off\", trace: \"off\", video: \"off\" })"

    refute public_auth_spec =~ "toHaveValue(emailedCode)"
    refute public_auth_spec =~ "expect(emailedCode).toMatch"
    assert public_auth_spec =~ "pasting the delivered confirmation code did not populate"
    assert playwright_config =~ "name: 'generated-public-auth-chromium'"
  end

  test "the confirmation project cannot drift into general example browser lanes" do
    config = read("test/example/priv/playwright/playwright.config.ts")
    spec = read("test/example/priv/playwright/tests/generated-confirmation.spec.ts")

    assert config =~ "GENERATED_CONFIRMATION_SPEC"
    assert config =~ "GENERATED_CONFIRMATION_SPEC, DEMO_SHOWCASE_SPEC"
    assert config =~ "name: 'generated-host-chromium'"
    assert config =~ "testMatch: GENERATED_CONFIRMATION_SPEC"
    assert spec =~ "[data-phx-session].phx-connected"
    assert spec =~ "expect\n    .poll"
    assert spec =~ "getByRole(\"alert\")"
    assert spec =~ "getByRole(\"status\")"
    assert spec =~ "ControlOrMeta+V"
    refute spec =~ "waitForTimeout"
  end

  test "generated auth completion paths pass the host audit schema" do
    auth_template = read("priv/templates/sigra.install/core/auth.ex")

    signed_link =
      auth_template
      |> String.split("def confirm_user(signed_token)")
      |> Enum.at(1)
      |> String.split("def confirm_user(signed_token, expected_user_id)")
      |> hd()

    owner_link =
      auth_template
      |> String.split("def confirm_user(signed_token, expected_user_id)")
      |> Enum.at(1)
      |> String.split("def confirm_user_by_code")
      |> hd()

    code_confirmation =
      auth_template
      |> String.split("def confirm_user_by_code")
      |> Enum.at(1)
      |> String.split("defp normalize_confirmation_code")
      |> hd()

    reset_completion =
      auth_template
      |> String.split("def reset_user_password(signed_token, attrs)")
      |> Enum.at(1)
      |> String.split("# Legacy API accepting a user struct")
      |> hd()

    for wrapper <- [signed_link, owner_link, code_confirmation, reset_completion] do
      assert wrapper =~ "audit_schema: <%= context_module %>.AuditEvent"
    end
  end

  test "live confirmation preserves the passkey-enrollment intent after link redemption" do
    live = read("priv/templates/sigra.install/core/confirmation_live.ex")

    assert live =~ ~S|Map.get(params, "enroll_passkey") == "1"|
    assert live =~ "enroll_passkey?: enroll_passkey?"
    assert live =~ "|> after_confirmation()"
    assert live =~ "redirect(socket, to: passkey_bootstrap_return_to())"

    assert live =~ ~S|return_to = "/users/settings/mfa?bootstrap_passkey=1#passkeys"|
    assert live =~ "URI.encode_www_form(return_to)"

    generated =
      read(
        "test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/confirmation_live.ex"
      )

    assert generated =~
             "assign(confirmation_token: nil, enroll_passkey?: false, live_action: :new)"
  end

  test "generated MFA settings mounts the authenticated scope in LiveView processes" do
    core = read("lib/sigra/install/features/core.ex")

    generated_router =
      read("test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/router.ex")

    assert core =~ "live_session :sigra_mfa_settings"
    assert core =~ ~S|on_mount: [{#{web_module}.UserAuth, :ensure_authenticated}] do|
    assert generated_router =~ "live_session :sigra_mfa_settings"

    assert generated_router =~
             "on_mount: [{SigraInstallGoldenTmpWeb.UserAuth, :ensure_authenticated}] do"
  end

  test "confirmation LiveView renders and parses with passkeys enabled and disabled" do
    template = Path.join(@root, "priv/templates/sigra.install/core/confirmation_live.ex")

    for passkeys? <- [true, false] do
      rendered =
        EEx.eval_file(template,
          web_module: "MyAppWeb",
          context_module: "MyApp.Accounts",
          passkeys?: passkeys?
        )

      assert {:ok, _ast} = Code.string_to_quoted(rendered, file: template)

      if passkeys?,
        do: assert(rendered =~ "enroll_passkey"),
        else: refute(rendered =~ "enroll_passkey")
    end
  end

  test "generated settings email changes use delivered owner-protected confirmation links" do
    auth_template = read("priv/templates/sigra.install/core/auth.ex")
    settings_template = read("priv/templates/sigra.install/core/settings_live.ex")
    email_template = read("priv/templates/sigra.install/core/emails.ex")
    core_feature = read("lib/sigra/install/features/core.ex")
    runner = read("scripts/ci/generated-public-auth-smoke.sh")
    result_gate = read("scripts/ci/generated-public-auth-results.py")
    ownership = read("test/example/priv/playwright/spec-ownership.json")
    browser_spec = read("test/example/priv/playwright/tests/generated-public-auth.spec.ts")

    assert auth_template =~ "def request_email_change(user, new_email, opts \\\\ [])"
    assert auth_template =~ "account.email_change_request"
    assert auth_template =~ "account.email_change_cancel"
    assert auth_template =~ "Sigra.Delivery.deliver("
    assert auth_template =~ ":email_change_confirmation"
    assert auth_template =~ "Emails.email_change_confirmation_email(updated_user, new_email, url)"
    assert email_template =~ "def email_change_confirmation_email(_user, new_email, url)"

    assert settings_template =~
             "Auth.request_email_change(user, new_email, scope: socket.assigns.current_scope)"

    assert settings_template =~
             "Auth.cancel_email_change(user, scope: socket.assigns.current_scope)"

    assert settings_template =~ "pending_email_change?: false"
    assert settings_template =~ "Security settings"
    assert settings_template =~ "Active sessions"
    assert settings_template =~ ~S|<.link href={~p"/users/settings/mfa"}>|
    assert settings_template =~ ~S|<.link href={~p"/users/sessions"}>|
    assert settings_template =~ "You can't change account security settings while impersonating."
    assert core_feature =~ "/settings/confirm-email"
    assert core_feature =~ "SettingsLive, :confirm_email"
    assert core_feature =~ "live_session :sigra_session_management"
    assert runner =~ "settings-email"
    assert runner =~ "signed-in settings journeys are emitted only for LiveView installs"
    assert result_gate =~ "\"settings_email\": (\"@settings-email\""
    assert browser_spec =~ "@settings-email signed-in user confirms a pending email change"
    assert ownership =~ "generated-public-auth.spec.ts"
    assert ownership =~ "generated_admin_playwright_smoke"
  end

  test "generated settings mutations recheck sessions and preserve password-change proof" do
    auth_template = read("priv/templates/sigra.install/core/auth.ex")

    change_password =
      section(
        auth_template,
        "  def change_password(user, current_password",
        "  @doc \"\"\"\n  Set a password"
      )

    session_template = read("priv/templates/sigra.install/core/session_live.ex")
    settings_template = read("priv/templates/sigra.install/core/settings_live.ex")
    runner = read("scripts/ci/generated-public-auth-smoke.sh")
    result_gate = read("scripts/ci/generated-public-auth-results.py")
    browser_spec = read("test/example/priv/playwright/tests/generated-public-auth.spec.ts")

    assert auth_template =~ "def active_session?(user_id, hashed_token)"
    assert auth_template =~ "account.email_change_confirm"
    assert auth_template =~ "Keyword.delete(opts, :expected_user_id)"
    assert change_password =~ "changeset_fn: &<%= schema_alias %>.password_changeset/2"
    refute change_password =~ "changeset_fn: &<%= schema_alias %>.password_changeset/3"
    assert session_template =~ "<.sigra_auth_page flash={@flash}>"
    assert settings_template =~ "current_session_hash = current_session_hash(session)"
    assert settings_template =~ "current_session_hash: current_session_hash,"
    assert settings_template =~ "Auth.active_session?(user_id, hashed_token)"
    assert settings_template =~ "except_token: socket.assigns.current_session_hash"
    assert settings_template =~ "password: params[\"password\"]"
    assert settings_template =~ "password_confirmation: params[\"password_confirmation\"]"
    assert settings_template =~ "{:error, :invalid_password}"
    assert settings_template =~ "Your session has ended. Sign in again."
    assert runner =~ "settings-password"
    assert result_gate =~ "\"settings_password\":"

    assert browser_spec =~
             "@settings-password signed-in user proves current-password change and session boundaries"

    assert browser_spec =~ "emailChangeDeliveryCount(page, deniedEmail)"
    assert browser_spec =~ "toBe(0)"
  end

  test "passwordless sudo email links are single-use, session-bound, and MFA-gated" do
    auth_template = read("priv/templates/sigra.install/core/auth.ex")
    settings_template = read("priv/templates/sigra.install/core/settings_live.ex")
    sudo_controller = read("priv/templates/sigra.install/core/sudo_controller.ex")
    sudo_html = read("priv/templates/sigra.install/core/sudo_html.ex")
    session_controller = read("priv/templates/sigra.install/core/session_controller.ex")
    email_template = read("priv/templates/sigra.install/core/emails.ex")
    delivery_worker = read("lib/sigra/workers/email_delivery.ex")
    core_feature = read("lib/sigra/install/features/core.ex")
    runner = read("scripts/ci/generated-public-auth-smoke.sh")
    result_gate = read("scripts/ci/generated-public-auth-results.py")
    browser_spec = read("test/example/priv/playwright/tests/generated-public-auth.spec.ts")

    assert auth_template =~ "@sudo_email_link_ttl_seconds 600"
    assert auth_template =~ "def request_sudo_email_link(user, %Sigra.Session{} = session"

    assert auth_template =~
             "def confirm_sudo_email_link(encoded_token, user, %Sigra.Session{} = session"

    assert auth_template =~ "sudo_email_link:"
    assert auth_template =~ "Base.url_encode64(hashed_token, padding: false)"
    assert auth_template =~ "token.user_id == ^user.id"
    assert auth_template =~ "token.context == ^context"
    assert auth_template =~ "token.sent_to == ^user.email"
    assert auth_template =~ "token.inserted_at > ago(@sudo_email_link_ttl_seconds, \"second\")"
    assert auth_template =~ "lock: \"FOR UPDATE\""
    assert auth_template =~ "Repo.delete!(token_record)"
    assert auth_template =~ "def sudo_session_fresh?(user_id, hashed_token)"
    assert auth_template =~ "age >= 0 and age <= window"
    assert auth_template =~ "is_nil(current_user.hashed_password)"
    assert auth_template =~ "current_owner_scope?(user, opts)"

    assert settings_template =~ "password_setup_authorized?:"
    assert settings_template =~ "Auth.sudo_session_fresh?(user.id, current_session_hash)"
    assert settings_template =~ "Verify email to set a password"
    assert sudo_controller =~ "GET remains read-only"
    assert sudo_controller =~ "<%= context_module %>.confirm_sudo_email_link"
    assert sudo_controller =~ "<%= context_module %>.request_sudo_email_link"
    assert sudo_controller =~ "safe_return_to"
    assert sudo_html =~ "Send verification link"
    assert sudo_html =~ "Confirm email and continue"
    assert core_feature =~ "post \"/sudo/email-link\", Auth.SudoController, :email_link"
    assert core_feature =~ "get \"/sudo/confirm/:token\", Auth.SudoController, :confirm"
    assert core_feature =~ "post \"/sudo/confirm\", Auth.SudoController, :confirm_email"
    assert core_feature =~ "pipe_through [:browser, :sigra_token_page, :require_authenticated]"
    assert core_feature =~ "plug :require_mfa"

    # Password and magic-link sign-in both enter an MFA-pending session, while
    # the account step-up consumes its own context instead of signing in anew.
    assert session_controller =~ "if Auth.mfa_enabled?(user) do"
    assert session_controller =~ "type: :mfa_pending"
    assert session_controller =~ "put_session(:mfa_remember_me, remember_me)"
    assert email_template =~ "def sudo_email_link_email(user, url)"
    assert email_template =~ "does not sign you in on another device"
    assert delivery_worker =~ "sudo_email_link"
    assert runner =~ "passwordless-step-up"
    assert runner =~ "SIGRA_GENERATED_AUTH_PASSWORDLESS_STEP_UP_EMAIL"
    assert runner =~ "SIGRA_GENERATED_AUTH_FIRST_PASSWORD_EMAIL"
    assert runner =~ "SIGRA_GENERATED_AUTH_DELETION_EMAIL"
    assert result_gate =~ "passwordless_step_up"

    assert browser_spec =~
             "@passwordless-step-up passwordless user proves the account and current session by email"

    assert browser_spec =~ "no longer matches this session"
    refute browser_spec =~ "waitForTimeout"
  end

  test "first-password mutations recheck eligibility and fresh session proof" do
    auth_template = read("priv/templates/sigra.install/core/auth.ex")
    settings_template = read("priv/templates/sigra.install/core/settings_live.ex")
    runner = read("scripts/ci/generated-public-auth-smoke.sh")
    result_gate = read("scripts/ci/generated-public-auth-results.py")
    browser_spec = read("test/example/priv/playwright/tests/generated-public-auth.spec.ts")

    assert auth_template =~ "not sudo_session_fresh?(user.id, hashed_token)"
    assert auth_template =~ "Repo.rollback(:ineligible)"
    assert auth_template =~ "lock: \"FOR UPDATE\""
    assert auth_template =~ "changeset_fn: &<%= schema_alias %>.password_changeset/2"
    refute auth_template =~ "changeset_fn: &<%= schema_alias %>.password_changeset/3"
    assert settings_template =~ "session_hash: socket.assigns.current_session_hash"
    assert settings_template =~ "with_active_current_session(socket, fn ->"
    assert settings_template =~ "Auth.set_password(user, attrs,"
    assert settings_template =~ "Auth.get_user!(user.id)"
    assert settings_template =~ "password_setup_authorized?: false"
    assert runner =~ "first-password"
    assert result_gate =~ "first_password"

    assert browser_spec =~
             "@first-password eligible passwordless user sets a first password after fresh proof"

    assert browser_spec =~ "Password set successfully."
    assert browser_spec =~ "Your session has ended."
    refute browser_spec =~ "waitForTimeout"
  end

  test "generated session revocation is owner-scoped and checks the initiating session" do
    auth_template = read("priv/templates/sigra.install/core/auth.ex")
    session_template = read("priv/templates/sigra.install/core/session_live.ex")
    runner = read("scripts/ci/generated-public-auth-smoke.sh")
    result_gate = read("scripts/ci/generated-public-auth-results.py")
    browser_spec = read("test/example/priv/playwright/tests/generated-public-auth.spec.ts")

    assert auth_template =~ ~S|def revoke_session(hashed_token, opts \\ [])|
    assert auth_template =~ "Sigra.Auth.revoke_session(sigra_config(), hashed_token, opts)"
    assert session_template =~ "with_active_current_session(socket, fn ->"

    assert session_template =~
             "Auth.active_session?(user.id, socket.assigns.current_hashed_token)"

    assert session_template =~ "Auth.active_session?(user.id, hashed_token)"

    assert session_template =~
             "Auth.revoke_session(hashed_token, session_audit_opts(user, socket))"

    assert session_template =~ "user_id: user.id"
    assert session_template =~ "Base.url_decode64(encoded_token, padding: false)"
    assert session_template =~ "This session is no longer active."
    assert runner =~ "settings-sessions"
    assert runner =~ "@settings-sessions"
    assert result_gate =~ "@settings-sessions"
    assert result_gate =~ "priv/templates/sigra.install/core/session_live.ex"

    assert browser_spec =~
             "@settings-sessions signed-in user revokes only the selected session"

    assert browser_spec =~ "unrelated account session remains active"

    assert browser_spec =~
             "the generated session journey requires its run-owned confirmed accounts"

    refute browser_spec =~ "waitForTimeout"
  end

  test "deletion scheduling requires fresh owner-session proof and retains recovery" do
    auth_template = read("priv/templates/sigra.install/core/auth.ex")
    settings_template = read("priv/templates/sigra.install/core/settings_live.ex")
    runner = read("scripts/ci/generated-public-auth-smoke.sh")
    result_gate = read("scripts/ci/generated-public-auth-results.py")
    browser_spec = read("test/example/priv/playwright/tests/generated-public-auth.spec.ts")
    example_accounts = read("test/example/lib/example/accounts.ex")

    golden_accounts =
      read("test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp/accounts.ex")

    schedule =
      auth_template
      |> String.split("def schedule_deletion(user, opts")
      |> Enum.at(1)
      |> String.split("def cancel_deletion(user, opts")
      |> hd()

    assert schedule =~ "current_owner_scope?(user, opts)"
    assert schedule =~ "Keyword.get(opts, :session_hash)"
    assert schedule =~ "sudo_session_fresh?(user.id, hashed_token)"
    assert schedule =~ "{:error, :reauthentication_required}"
    assert settings_template =~ "with_active_current_session(socket, fn ->"
    assert settings_template =~ "Auth.schedule_deletion(user,"
    assert settings_template =~ "session_hash: socket.assigns.current_session_hash"
    assert settings_template =~ ~S|~p"/users/sudo?#{%{return_to: "/users/settings"}}"|
    assert settings_template =~ "Review the deletion request when you return."
    assert runner =~ "settings-deletion"
    assert runner =~ "SIGRA_GENERATED_AUTH_DELETION_EMAIL"
    assert result_gate =~ "@settings-deletion"
    assert result_gate =~ "settings_deletion"

    assert browser_spec =~
             "@settings-deletion passwordless user confirms deletion and keeps the recovery path"

    assert browser_spec =~ "stale owner session requires its own proof"
    assert browser_spec =~ "canceled account deletion confirmation"
    assert browser_spec =~ "account restored through the grace-period recovery path"

    for source <- [auth_template, example_accounts, golden_accounts] do
      assert source =~ "recovery_account_eligible?(user, context)"
      assert source =~ "DateTime.compare(scheduled_at, DateTime.utc_now()) == :gt"
      assert source =~ "recovery_account_eligible?(user, \"magic_link\")"
    end

    refute browser_spec =~ "waitForTimeout"
  end

  test "generated MFA journeys use scoped authenticated paths and expose backup recovery" do
    mfa_settings = read("priv/templates/sigra.install/core/mfa_settings_live.ex")
    mfa_challenge = read("priv/templates/sigra.install/core/mfa_challenge_live.ex")
    mfa_controller = read("priv/templates/sigra.install/core/mfa_challenge_controller.ex")
    core_feature = read("lib/sigra/install/features/core.ex")
    session_controller = read("priv/templates/sigra.install/core/session_controller.ex")
    passkey_routes = read("priv/templates/sigra.install/passkeys/router_injection.ex")
    runner = read("scripts/ci/generated-public-auth-smoke.sh")
    recovery_fixtures = read("scripts/ci/generated-public-auth-recovery.exs")
    results = read("scripts/ci/generated-public-auth-results.py")
    browser_spec = read("test/example/priv/playwright/tests/generated-public-auth.spec.ts")

    assert mfa_settings =~ "def mount(_params, session, socket) do"
    assert mfa_settings =~ "current_session_hash: current_session_hash"
    assert mfa_settings =~ "<.sigra_auth_page flash={@flash}>"
    assert mfa_settings =~ "Auth.active_session?(user_id, hashed_token)"
    assert mfa_settings =~ "defp with_active_current_session(socket, fun) do"
    assert mfa_settings =~ "Auth.mfa_disable(user, code, scope: socket.assigns.current_scope)"
    assert mfa_settings =~ "Auth.mfa_regenerate_backup_codes(user, {:totp, code}"
    assert mfa_challenge =~ "action={~p\"/users/mfa\"}"
    assert mfa_challenge =~ "name=\"mfa[method]\" value=\"backup\""
    assert mfa_controller =~ "Auth.complete_mfa_verification(user, old_session"
    assert mfa_controller =~ "old_session.user_id == scope.user.id"

    assert mfa_controller =~
             "UserAuth.put_user_session_token(upgraded_session.token, remember_me: remember_me)"

    assert session_controller =~ "Auth.mfa_enabled?(user)"
    assert core_feature =~ "live_session :sigra_mfa_challenge"

    assert core_feature =~
             "pipe_through [:browser, :require_auth_settings_capability, :require_authenticated, :require_sudo]"

    assert mfa_controller =~ "!match?(%{type: :mfa_pending}, conn.private[:sigra_session])"
    assert session_controller =~ "Auth.complete_mfa_verification(user, old_session"

    assert passkey_routes =~
             "pipe_through [:browser, :require_passkeys_capability, :require_authenticated, :require_sudo]"

    assert mfa_challenge =~ "@passkey_count == 0 and @active_method == \"totp\""
    assert mfa_challenge =~ "<.sigra_auth_page flash={@flash}>"
    assert mfa_challenge =~ "phx-click=\"show_backup\""
    assert mfa_challenge =~ "id=\"mfa_backup_form\""
    assert runner =~ "settings-mfa"
    assert runner =~ "settings-passkeys"
    assert runner =~ "controller-mfa"
    assert runner =~ "SIGRA_GENERATED_AUTH_MFA_SECRET_FILE"
    assert runner =~ "summarize_generated_host_failure"
    assert runner =~ "generated_host_diagnostic:"
    assert runner =~ ~S["${journey}" == "controller-mfa"]
    assert runner =~ ~S["${core}" == "controller"]
    assert runner =~ ~S["${passkeys}" == "off"]
    assert runner =~ ~S["${organizations}" == "on"]
    assert runner =~ "SIGRA_GENERATED_AUTH_HEX_HOME:-${run_root}/.hex"
    assert runner =~ "SIGRA_GENERATED_AUTH_TOOL_CACHE:-${run_root}/.tool-cache"
    assert runner =~ "asset_tool_cache_seeded=${cached_tool_count}"
    assert runner =~ "for cached_tool in \"${app_dir}\"/_build/tailwind-*"
    assert runner =~ "passkeys_schema_tables=${passkeys_table_locations}"
    assert runner =~ "passkeys migration did not create auth.user_passkeys"
    assert runner =~ "local fixture_log=\"${run_root}/fixture.log\""
    assert runner =~ ") >\"${fixture_log}\" 2>&1; then"
    assert runner =~ ") >>\"${fixture_log}\" 2>&1; then"
    assert runner =~ "controller MFA fixture ready"
    assert runner =~ "passwordless fixture seeding failed; raw output stayed private."
    assert runner =~ "reactivation fixture seeding failed; raw output stayed private."
    assert runner =~ "SIGRA_GENERATED_AUTH_SETTINGS_EMAIL"
    assert runner =~ "SIGRA_GENERATED_AUTH_SETTINGS_MFA_EMAIL"
    assert runner =~ "SIGRA_GENERATED_AUTH_SETTINGS_PASSKEYS_EMAIL"
    assert runner =~ "SIGRA_GENERATED_AUTH_SETTINGS_SESSIONS_EMAIL"
    assert runner =~ "SIGRA_GENERATED_AUTH_SETTINGS_PASSWORD_EMAIL"
    assert recovery_fixtures =~ "confirmed_settings_users"
    assert runner =~ "local browser_host=\"127.0.0.1\""
    assert runner =~ "SIGRA_PUBLIC_AUTH_ORIGIN=\"http://localhost:${port}\""
    assert runner =~ ~S|passkeys: [origin: #{inspect(origin)}]|
    assert results =~ "settings_mfa"
    assert results =~ "settings_passkeys"
    assert results =~ "controller_mfa"
    assert results =~ "def validate_cases("
    assert results =~ "runner_invocation"
    assert results =~ "unexpected_case"
    assert results =~ "unexpected_failed_case"
    assert results =~ "unexpected_skipped_case"
    assert runner =~ "test-generated-public-auth-results.py"
    assert results =~ "def safe_failure_location(value: str)"
    assert results =~ "failure_location"
    assert results =~ "lib/sigra/install/features/passkeys.ex"
    assert results =~ "priv/templates/sigra.install/passkeys/create_user_passkeys.exs"
    assert results =~ "priv/templates/sigra.install/passkeys/passkey_hooks.js"

    assert browser_spec =~
             "@settings-mfa signed-in user enrolls MFA and recovers with a one-time backup code"

    assert browser_spec =~ "SIGRA_GENERATED_AUTH_SETTINGS_MFA_EMAIL"
    assert browser_spec =~ "SIGRA_GENERATED_AUTH_SETTINGS_EMAIL"
    assert browser_spec =~ "SIGRA_GENERATED_AUTH_SETTINGS_PASSKEYS_EMAIL"
    assert browser_spec =~ "SIGRA_GENERATED_AUTH_SETTINGS_SESSIONS_EMAIL"
    assert browser_spec =~ "SIGRA_GENERATED_AUTH_SETTINGS_PASSWORD_EMAIL"
    assert browser_spec =~ "Your password has been changed."

    assert browser_spec =~
             "@settings-passkeys signed-in user registers and removes a passkey"

    assert browser_spec =~ "@controller-mfa controller host completes an MFA challenge"
    refute browser_spec =~ "waitForTimeout"
  end

  test "no-organizations generated host retains global admin without org routes" do
    runner = read("scripts/ci/generated-public-auth-smoke.sh")
    admin_template = read("priv/templates/sigra.install/admin/router_injection.ex")
    audit_migration = read("priv/templates/sigra.install/core/create_audit_events.exs")
    browser_spec = read("test/example/priv/playwright/tests/generated-public-auth.spec.ts")
    result_gate = read("scripts/ci/generated-public-auth-results.py")

    assert runner =~ "SIGRA_GENERATED_AUTH_NO_ORG_ADMIN_EMAIL"
    assert runner =~ "SigraPublicAuth.SigraAdminAccess.grant(confirmed_user)"
    assert runner =~ "no-organizations admin fixture identity is outside this run"

    assert admin_template =~
             ~S|organizations: <%= if organizations?, do: "#{app_module}.Organizations", else: "nil" %>|

    assert admin_template =~ "<%= if organizations? do %>"
    assert audit_migration =~ "Keyword.get(binding(), :organizations?, true)"
    assert audit_migration =~ "add :effective_user_id, :binary_id"

    assert browser_spec =~ "Global admin without Organizations"
    assert browser_spec =~ "What do you need to do?"
    assert browser_spec =~ "organizationAdminResponse.status()).toBe(404)"
    assert result_gate =~ "priv/templates/sigra.install/admin/router_injection.ex"
    assert result_gate =~ "lib/sigra/install/features/admin.ex"
    assert result_gate =~ "priv/templates/sigra.install/core/create_audit_events.exs"
  end

  test "required Phase 246 evidence dispatch is limited to its exact source branch" do
    workflow = committed_read(".github/workflows/ci.yml")
    inputs = section(workflow, "  workflow_dispatch:\n", "  schedule:\n")
    release_guard = section(workflow, "  release_ref_guard:\n", "  changes:\n")

    assert inputs =~ "phase_246_ci_evidence:"
    assert inputs =~ "default: false"
    assert release_guard =~ "PHASE_246_CI_EVIDENCE: ${{ inputs.phase_246_ci_evidence }}"
    assert release_guard =~ "refs/heads/gsd/phase-246-generated-confirmation-recovery-ci"
    assert release_guard =~ "&& [ -z \"$RECAPTURE_BRANCH\" ]"
    assert release_guard =~ "&& [ \"$FORCE_FAIL_PROBE\" = \"false\" ]"
    assert release_guard =~ "&& [ \"$FORCE_ROT_PROBE\" = \"false\" ]"
    assert release_guard =~ "recapture and failure-probe jobs remain excluded"

    notify = section(workflow, "  notify_release_lane_rot:\n", "  admin_design_recapture:\n")

    design_recapture =
      section(workflow, "  admin_design_recapture:\n", "  admin_checkpoint_recapture:\n")

    checkpoint_recapture = section(workflow, "  admin_checkpoint_recapture:\n", nil)

    assert notify =~ "inputs.phase_246_ci_evidence != true"
    assert design_recapture =~ "inputs.phase_246_ci_evidence != true"
    assert checkpoint_recapture =~ "inputs.phase_246_ci_evidence != true"
  end

  defp read(path), do: File.read!(Path.join(@root, path))

  defp committed_read(path) do
    {contents, 0} =
      System.cmd("git", ["show", "HEAD:#{path}"], cd: @root, stderr_to_stdout: true)

    contents
  end

  defp section(source, start_marker, nil) do
    source |> String.split(start_marker) |> Enum.at(1)
  end

  defp section(source, start_marker, end_marker) do
    source
    |> String.split(start_marker)
    |> Enum.at(1)
    |> String.split(end_marker)
    |> hd()
  end
end
