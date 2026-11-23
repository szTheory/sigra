---
phase: 273-registration-reactivation-and-reset-requests
reviewed: 2026-11-23T19:19:05Z
depth: standard
files_reviewed: 31
files_reviewed_list:
  - .github/workflows/ci.yml
  - lib/sigra/auth.ex
  - lib/sigra/install/features/core.ex
  - priv/templates/sigra.install/core/login_html.ex
  - priv/templates/sigra.install/core/reactivation_live.ex
  - priv/templates/sigra.install/core/registration_controller.ex
  - priv/templates/sigra.install/core/registration_html.ex
  - priv/templates/sigra.install/core/reset_password_html.ex
  - priv/templates/sigra.install/core/settings_live.ex
  - scripts/ci/generated-public-auth-reactivation-seed.exs
  - scripts/ci/generated-public-auth-recovery.exs
  - scripts/ci/generated-public-auth-smoke.sh
  - scripts/ci/generated-recovery-dispatcher.ex.eex
  - scripts/ci/generated-reset-password-probe.exs
  - scripts/ci/install-smoke.sh
  - test/example/priv/playwright/playwright.config.ts
  - test/example/priv/playwright/spec-ownership.json
  - test/example/priv/playwright/tests/generated-public-auth.spec.ts
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/components/sigra_auth_components.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/reset_password_html.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/session_html.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/reactivation_live.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/registration_live.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/settings_live.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/router.ex
  - test/fixtures/install_golden/tree/priv/static/assets/sigra_auth.css
  - test/sigra/install/features/core_test.exs
  - priv/templates/sigra.install/core/registration_live.ex
  - priv/templates/sigra.install/core/sigra_auth.css
  - priv/templates/sigra.install/core/sigra_auth_components.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/components/sigra_auth_components.ex
  - test/fixtures/install_golden/tree/priv/static/assets/sigra_auth.css
findings:
  critical: 1
  warning: 1
  info: 0
  total: 2
  necessity: 0
status: issues_found
---

# Phase 273: Code Review Report

**Reviewed:** 2026-11-23T19:19:05Z
**Depth:** standard
**Files Reviewed:** 31
**Status:** issues_found

## Summary

Reviewed the phase's generated registration, recovery, and reactivation paths, CI runner and browser coverage, generated fixtures, and current auth UI/E2E refinements. The lifecycle guard only runs on HTTP requests, so an already-connected settings LiveView survives session revocation and can still cancel deletion. The new feedback state colors also lose to the generic paragraph selector. Tests were not run, per task instructions.

## Critical Issues

### CR-01: BLOCKER — Revoked lifecycle sessions can cancel deletion through an existing LiveView

**File:** `lib/sigra/install/features/core.ex:477-487`
**Issue:** The generated router adds `check_account_active` as a connection plug, while the new lifecycle `live_session` only runs `ensure_authenticated` on mount. A connected `SettingsLive` socket does not re-enter the connection pipeline for later LiveView events. When its `confirm_delete` event schedules deletion, `Sigra.Account.Deletion.schedule/3` revokes the session rows, but `SettingsLive` keeps that socket and updates its scope with the scheduled user (`priv/templates/sigra.install/core/settings_live.ex:278-290`; revocation at `lib/sigra/account/deletion.ex:203-207`). The same socket can then send `cancel_deletion` without authenticating again, defeating the immediate session revocation and reactivation boundary.
**Fix:** Revalidate the session and active-account state for lifecycle LiveView mounts and events, and close the current socket after scheduling deletion. Require a fresh login before cancellation; the fresh session can then reach the reactivation page.

## Warnings

### WR-01: WARNING — Feedback state text colors are overridden by the generic paragraph rule

**File:** `priv/templates/sigra.install/core/sigra_auth.css:292-301`
**Issue:** The new success and danger rules set their text colors on single-class selectors, but the later `.sigra-auth p` rule at lines 568-573 has higher specificity. Since the shared component renders both feedback states as `<p>` elements (`priv/templates/sigra.install/core/sigra_auth_components.ex:52-57`), the feedback text remains the generic muted color instead of the success or risk color.
**Fix:** Raise the feedback selectors' specificity (for example, `.sigra-auth p.sigra-auth-feedback--success` and `.sigra-auth p.sigra-auth-feedback--danger`) or move equivalent rules after the generic paragraph rule.

---

_Reviewed: 2026-11-23T19:19:05Z_
_Reviewer: the agent (gsd-code-reviewer)_
_Depth: standard_
