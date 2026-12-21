---
phase: 274-confirmation-reset-completion-and-invitations
reviewed: 2026-11-26T08:07:15Z
depth: standard
files_reviewed: 52
files_reviewed_list:
  - .github/workflows/ci.yml
  - guides/flows/password-reset.md
  - lib/sigra/auth.ex
  - lib/sigra/install/features/core.ex
  - lib/sigra/organizations.ex
  - lib/sigra/organizations/invitations.ex
  - priv/templates/sigra.install/core/auth.ex
  - priv/templates/sigra.install/core/confirmation_controller.ex
  - priv/templates/sigra.install/core/confirmation_html.ex
  - priv/templates/sigra.install/core/confirmation_live.ex
  - priv/templates/sigra.install/core/emails.ex
  - priv/templates/sigra.install/core/reset_password_controller.ex
  - priv/templates/sigra.install/core/reset_password_html.ex
  - priv/templates/sigra.install/core/reset_password_live.ex
  - priv/templates/sigra.install/core/sigra_auth.css
  - priv/templates/sigra.install/organizations/live/invitation_accept_live.ex
  - priv/templates/sigra.install/organizations/organization_invitation_email.ex
  - priv/templates/sigra.install/organizations/organizations.ex
  - priv/templates/sigra.install/organizations/router_injection.ex
  - scripts/ci/generated-confirmation-probe.exs
  - scripts/ci/generated-public-auth-invitations.exs
  - scripts/ci/generated-public-auth-recovery.exs
  - scripts/ci/generated-public-auth-results.py
  - scripts/ci/generated-public-auth-smoke.sh
  - scripts/ci/generated-reset-password-probe.exs
  - scripts/ci/install-smoke.sh
  - test/example/priv/playwright/tests/generated-confirmation.spec.ts
  - test/example/priv/playwright/tests/generated-public-auth.spec.ts
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp/accounts.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp/accounts/emails.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp/organizations.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/confirmation_controller.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/confirmation_html.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/reset_password_controller.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/reset_password_html.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/session_controller.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/confirmation_live.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/invitation_accept_live.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/reset_password_live.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/router.ex
  - test/fixtures/install_golden/tree/priv/static/assets/sigra_auth.css
  - test/sigra/auth/reset_completion_atomicity_test.exs
  - test/sigra/auth_test.exs
  - test/sigra/install/auth_ui_contract_test.exs
  - test/sigra/install/features/core_test.exs
  - test/sigra/install/features/organizations_test.exs
  - test/sigra/install/generated_confirmation_ci_contract_test.exs
  - test/sigra/install/generated_token_journeys_ci_contract_test.exs
  - test/sigra/install/generator_reset_test.exs
  - test/sigra/install/generator_wiring_test.exs
  - test/sigra/organizations/invitation_claim_atomicity_test.exs
  - test/sigra/organizations/invitations_test.exs
findings:
  critical: 0
  warning: 5
  info: 0
  total: 5
  necessity: 0
status: issues_found
---

# Phase 274: Code Review Report

**Reviewed:** 2026-11-26T08:07:15Z  
**Depth:** standard  
**Files Reviewed:** 52  
**Status:** issues_found

## Summary

Reviewed the 52 supplied paths, focusing on generated auth and invitation behavior, delivery and recovery probes, workflow evidence gates, and generated fixtures. The review found a residual risk when hosts leave the confirmation-code limiter unset; phase decision D-05 explicitly keeps that limiter optional and forbids adding a default or dependency here, so this is recorded as a deferred warning. Four implementation gaps (audit forwarding, passkey intent, and reset-event guards) were fixed after review. No tests were run as part of this read-only review.

## Warnings

### WR-01: Confirmation codes have no attempt cap when a host leaves the limiter unset

**Severity:** WARNING — deferred by the explicit phase decision D-05  
**File:** `priv/templates/sigra.install/core/auth.ex:607-614`; `lib/sigra/auth.ex:1237-1245`

**Issue:** The generated wrapper defaults `rate_limiting` to an empty keyword list and passes `nil` as `rate_limiter` when the host has not configured one. `verify_confirmation_code/3` treats a missing limiter as `:ok`, so every attempt reaches the six-digit code lookup without a cap. A user signed into an unconfirmed account can therefore make unlimited guesses during the code-validity window.

**Disposition:** Deferred for this phase by D-05 in `274-CONTEXT.md` and `274-RESEARCH.md`: the limiter is explicitly optional and disabled when unset; adding a dependency or promising a default is out of scope. Hosts that require an attempt bound must configure a limiter. Revisit a default or fail-closed policy in a separately scoped decision.

### WR-02: Generated confirmation and reset success paths omit audit options

**Severity:** WARNING  
**File:** `priv/templates/sigra.install/core/auth.ex:584-591,607-614,741-748`; `lib/sigra/auth.ex:1109-1110,1167-1182,1287-1302,1513-1527`

**Issue:** The generated auth config declares `AuditEvent`, but the generated wrappers for signed-link confirmation, code confirmation, and password reset do not pass `audit_schema:` to the corresponding `Sigra.Auth` functions. These library operations only append success audit rows when that direct option is present; password reset's `session_config` does not supply it. Consequently, generated apps silently omit the configured confirmation and reset audit events.

**Fix:** Pass `audit_schema: <%= context_module %>.AuditEvent` to each affected `Sigra.Auth.confirm_user/3`, `verify_confirmation_code/3`, and `reset_password/4` call.

### WR-03: Generated organization invitation operations have audit logging disabled

**Severity:** WARNING  
**File:** `priv/templates/sigra.install/organizations/organizations.ex:37-54`; `lib/sigra/organizations/invitations.ex:921-932`

**Issue:** The generated `use Sigra.Organizations` configuration supplies the repository and schemas but no `audit_schema`. Invitation operations obtain that value from the organization config in `append_audit/5`; its default is `nil`, which makes `Sigra.Audit.log_multi_safe/3` skip the audit step. This leaves generated invitation acceptance and related state changes without the audit trail even though the generated account context has an `AuditEvent` schema.

**Fix:** Configure the generated organization module with the host audit schema, either in the `use Sigra.Organizations` options or by adding `:audit_schema` to `__sigra_org_config__/0`.

### WR-04: LiveView confirmation drops the passkey-enrollment request

**Severity:** WARNING  
**File:** `priv/templates/sigra.install/core/confirmation_live.ex:173-181,233-241`; `priv/templates/sigra.install/core/registration_live.ex:116-125`

**Issue:** Registration includes `enroll_passkey=1` in the confirmation URL when the user opted into passkey setup. In LiveView mode, `handle_params/3` only reads the token and discards the remaining query params, and successful confirmation only switches to `:confirmed`. The generated controller flow preserves this flag through confirmation and redirects to the passkey setup return route, so the LiveView flow loses the requested enrollment step.

**Fix:** Read and store `params["enroll_passkey"] == "1"` in `handle_params/3`; after successful confirmation, route opted-in users to the same passkey setup return destination used by the controller flow.

### WR-05: Reset LiveView accepts events without reset-token state

**Severity:** WARNING  
**File:** `priv/templates/sigra.install/core/reset_password_live.ex:133-151,171-175,190-194`; `priv/templates/sigra.install/core/auth.ex:389,738-760`

**Issue:** The `:new` mount does not assign `:user` or `:token`, and an unusable `:edit` mount assigns both to `nil`. The module still handles `"validate"` by reading `socket.assigns.user` and `"reset"` by reading `socket.assigns.token`; a client can send either LiveView event without a corresponding rendered control, causing a missing-assign or function-clause exception and disconnecting that LiveView.

**Fix:** Guard both handlers on `live_action: :edit` and a valid assigned user/token. For all other states, return `{:noreply, socket}` or render the existing unavailable-token state without calling the password helpers.

---

_Reviewed: 2026-11-26T08:07:15Z_  
_Reviewer: the agent (gsd-code-reviewer)_  
_Depth: standard_
