---
phase: 272-generated-auth-inventory-and-sign-in
reviewed: 2026-11-23T00:09:16Z
depth: standard
files_reviewed: 14
files_reviewed_list:
  - lib/sigra/install/injector.ex
  - lib/sigra/plug/passkey_challenge.ex
  - priv/templates/sigra.install/core/login_html.ex
  - priv/templates/sigra.install/passkeys/passkey_browser.js
  - scripts/ci/admin-acceptance-smoke.sh
  - scripts/ci/generated-auth-passkey-seed.exs
  - scripts/ci/passkeys-default-smoke.sh
  - test/example/assets/js/passkey_browser.js
  - test/example/priv/playwright/helpers/generatedAuthSignIn.ts
  - test/example/priv/playwright/tests/admin-generated.spec.ts
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/session_html.ex
  - test/sigra/install/features/passkeys_js_test.exs
  - test/sigra/install/generated_passkey_sign_in_ci_contract_test.exs
  - test/sigra/plug/passkey_challenge_test.exs
findings:
  critical: 0
  warning: 2
  info: 0
  total: 2
  necessity: 0
status: issues_found
---

# Phase 272: Code Review Report

**Reviewed:** 2026-11-23T00:09:16Z
**Depth:** standard
**Files Reviewed:** 14
**Status:** issues_found

## Summary

Reviewed the phase-owned generated sign-in, challenge, injector, CI runner, and browser coverage. The evaluation-scope resolver returned the 13 committed source paths; the Plan 02 summary also declares `scripts/ci/generated-auth-passkey-seed.exs` phase-owned, so it was reviewed as well despite the resolver's `outsideUnion` note. The only dirty overlap was two unrelated admin selector edits in `admin-generated.spec.ts`; review used the committed phase version and did not inspect those edits. No tests were run. Two test/reporting reliability issues remain.

## Warnings

### WR-01: Passkeys-on run suppresses its HTML report

**File:** `scripts/ci/passkeys-default-smoke.sh:145-164`
**Issue:** The runner defaults `PLAYWRIGHT_REPORTER` to `list` and passes it as `--reporter`, overriding the Playwright config's `list` plus `html` reporters. The script also sets a unique `PLAYWRIGHT_HTML_OUTPUT_DIR`, but that report is never written; the generated-host CI job uploads `playwright-report/` for review. The default JUnit path is inside `TMP_ROOT`, which cleanup removes, and the JUnit reporter is not enabled either.
**Fix:** Preserve the configured reporters or use a default such as `list,html` so the passkeys-on report is generated at `html_output`. If JUnit output is required, enable the JUnit reporter and place its default output outside the temporary directory that cleanup deletes.

### WR-02: Reflow check can pass with an invisible focus ring

**File:** `test/example/priv/playwright/helpers/generatedAuthSignIn.ts:120-123`
**Issue:** `focusRingVisible` only checks whether computed `outlineStyle` or `boxShadow` differs from `none`. A zero-width or fully transparent outline/shadow still satisfies this check, so the generated-auth reflow test can pass after the visible keyboard focus indicator becomes imperceptible.
**Fix:** Assert nonzero indicator geometry and a nontransparent computed color (or compare focused and unfocused rendered pixels) in addition to `:focus-visible`.

---

_Reviewed: 2026-11-23T00:09:16Z_
_Reviewer: the agent (gsd-code-reviewer)_
_Depth: standard_
