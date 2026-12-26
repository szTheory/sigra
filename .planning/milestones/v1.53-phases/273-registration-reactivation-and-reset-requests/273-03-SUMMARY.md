---
phase: 273-registration-reactivation-and-reset-requests
plan: "03"
subsystem: auth
tags: [phoenix, liveview, controller, playwright, accessibility, generated-host]
requires:
  - phase: 273-02
    provides: Generated password-reset request journey and the local recovery fixture
provides:
  - Generated LiveView account reactivation with current browser proof
  - Current four-mode public-auth receipts for registration, reset requests, and reactivation where emitted
  - Source-verified controller-mode boundary with no reactivation route
affects: [AUTHUI-06, 274-token-completion]
actuals:
  tokens: 15096
  tasks: 3
  commits: 6
commits: 6
plan_head_before: 978053419a35609b69b4b022eab03373a7373536
plan_head_after: 9e96969309373e095c8b59ce91aa9350b5225b32
tech-stack:
  added: []
  patterns:
    - Run-unique scheduled and active account fixtures in disposable generated hosts
    - Separate generated-host browser receipts from installer source-contract claims
key-files:
  created:
    - .planning/phases/273-registration-reactivation-and-reset-requests/273-AUTH-EVIDENCE.json
    - .planning/phases/273-registration-reactivation-and-reset-requests/deferred-items.md
  modified:
    - lib/sigra/auth.ex
    - lib/sigra/install/features/core.ex
    - priv/templates/sigra.install/core/reactivation_live.ex
    - priv/templates/sigra.install/core/settings_live.ex
    - scripts/ci/generated-public-auth-reactivation-seed.exs
    - scripts/ci/generated-public-auth-smoke.sh
    - test/example/priv/playwright/tests/generated-public-auth.spec.ts
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/reactivation_live.ex
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/settings_live.ex
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/router.ex
    - test/sigra/install/features/core_test.exs
key-decisions:
  - "Keep ReactivationLive in LiveView installs only, under the generated authenticated lifecycle session and active-account guard."
  - "Preserve the current auth design and copy; add only accurate inapplicable-state guidance and visible action feedback."
  - "Use real browser sign-out semantics, including Phoenix's POST with _method=delete transport."
  - "Keep the Phase 272 admin diagnostic distinct from this completed public-auth proof."
patterns-established:
  - "Generated-host lifecycle tests sign in through the ordinary form, enter through the gated settings route, and verify state through normal navigation."
  - "Fresh-host receipts record browser results and source-boundary evidence as separate claim types."
requirements-completed: [AUTHUI-06]
coverage:
  - id: D1
    description: "Generated registration and password-reset request journeys pass in LiveView and controller-only installs with passkeys enabled and disabled."
    requirement: AUTHUI-06
    verification:
      - kind: automated_ui
        ref: ".planning/phases/273-registration-reactivation-and-reset-requests/273-AUTH-EVIDENCE.json"
        status: pass
    human_judgment: false
  - id: D2
    description: "Scheduled users can reactivate with visible success, sign out without changing the schedule, and active users see safe recovery guidance in both LiveView host configurations."
    requirement: AUTHUI-06
    verification:
      - kind: automated_ui
        ref: "test/example/priv/playwright/tests/generated-public-auth.spec.ts#@reactivation"
        status: pass
    human_judgment: false
  - id: D3
    description: "The installer emits the authenticated lifecycle route and account guard only for LiveView mode."
    requirement: AUTHUI-06
    verification:
      - kind: unit
        ref: "test/sigra/install/features/core_test.exs"
        status: pass
      - kind: integration
        ref: "test/sigra/install/golden_diff_test.exs"
        status: pass
    human_judgment: false
duration: 88min
started: 2026-11-23T07:31:04-05:00
completed: 2026-11-23
status: complete
---

# Phase 273 Plan 03: Reactivation Summary

**The generated reactivation journey now restores scheduled accounts, preserves sign-out behavior, and passes the current public-auth browser matrix.**

## Performance

- **Duration:** About 88 minutes from the first Plan 03 task commit; the exact initial start time was not recorded.
- **Started:** 2026-11-23T07:31:04-05:00 (first Plan 03 task commit).
- **Completed:** 2026-11-23.
- **Tasks:** 3.
- **Files modified:** 14, including the machine receipt, deferred-item note, and summary.
- **Measured commit span:** 6 commits from `plan_head_before` to `plan_head_after`. It includes five Plan 03 task commits and one independent root-owned docs commit, `4834f4a29`; that unrelated commit remains unchanged.

## Accomplishments

- Exercised registration, reset requests, and reactivation on fresh generated hosts. Both LiveView configurations passed five scenarios each, including connected-session revocation; both controller configurations passed the two applicable scenarios with no skips.
- Fixed the reproduced reactivation path defects: the generated authenticated lifecycle routes lacked the proper LiveView scope and scheduled-account guard, and the cancel event crashed because `Sigra.Auth.cancel_deletion/3` accessed a config struct as an Access container.
- Verified keep-account success and restored settings access, keyboard sign-out with the schedule intact, and accurate guidance for an active account. The tests retain visible-label, unique-ID, focus, targeted axe, theme, and reflow checks.
- Wrote the typed four-mode receipts to `273-AUTH-EVIDENCE.json`. Controller-only route absence is recorded as a source-contract result rather than a browser claim.

## Task Commits

1. **Task 1: Seed the generated reactivation journey** — `1dbdc77db` (test).
2. **Task 1: Target the isolated generated-host database** — `e7ba20de7` (fix).
3. **Task 2: Add reactivation recovery browser contracts (TDD RED)** — `68a63e894` (test).
4. **Task 2: Complete generated account reactivation** — `2d3416910` (fix).
5. **Task 3: Report generated-host stage timings** — `9e9696930` (chore).

The measured commit span also contains `4834f4a29`, a separate root-owned documentation commit. The final plan metadata commit is recorded by the parent executor after this summary self-check.

## Files Created or Modified

- `scripts/ci/generated-public-auth-smoke.sh` — Records dependency fetch/install, generated compile, assets, migration, fixture, host-ready, and browser timings.
- `scripts/ci/generated-public-auth-reactivation-seed.exs` — Seeds isolated scheduled and active accounts; removed an unused alias reported during host setup.
- `test/example/priv/playwright/tests/generated-public-auth.spec.ts` — Real login, keep-account, sign-out, active-account guidance, and feedback assertions.
- `lib/sigra/install/features/core.ex` and `priv/templates/sigra.install/core/reactivation_live.ex` — Scope lifecycle LiveViews and account-active checks correctly, then render scheduled, active, and inactive states.
- `priv/templates/sigra.install/core/settings_live.ex` — Renders the existing flash feedback after reactivation.
- `lib/sigra/auth.ex` — Reads the audit schema from `config.audit` in `cancel_deletion/3`.
- `test/sigra/install/features/core_test.exs` and the three owned install golden files — Cover LiveView/session/guard output and preserve controller-mode route absence.
- `.planning/phases/273-registration-reactivation-and-reset-requests/273-AUTH-EVIDENCE.json` — Four sanitized browser receipts, mode boundaries, timings, and prior-diagnostic separation.
- `.planning/phases/273-registration-reactivation-and-reset-requests/deferred-items.md` — Records the adjacent final-deletion config access for its owning work.

## Verification

- `mix test test/sigra/auth_test.exs test/sigra/account/deletion_test.exs` — 99 tests, 0 failures.
- Final focused source-contract suite, including phase inventory, core injection, generated confirmation, auth UI contracts, passkey primary-login contracts, and golden parity — 69 tests, 0 failures. After the last CSS wrapping adjustment, the focused golden parity check passed again — 2 tests, 0 failures.
- Playwright `--list` selected exactly five named cases: one registration, one reset, and three reactivation scenarios.
- Focused fresh-host reactivation, LiveView/passkeys-off — 3 scenarios passed.
- Final fresh-host matrix — all applicable cases passed with no failures or skips:
  - LiveView, passkeys off — 5 cases; browser stage 6 seconds.
  - LiveView, passkeys on — 5 cases; browser stage 5 seconds.
  - Controller-only, passkeys off — 2 cases; browser stage 3 seconds.
  - Controller-only, passkeys on — 2 cases; browser stage 3 seconds.
- LiveView hosts compiled with warnings as errors. Controller-only compilation reported 11 warnings with passkeys off and 19 with passkeys on for intentionally omitted later-phase LiveView routes; both builds and browser selections passed under the established controller-mode policy.
- The latest matrix covered 14 browser cases total. The LiveView reactivation case schedules deletion from an already-connected settings page, checks sign-out, requires fresh sign-in to reach reactivation, then verifies cancellation. The passkeys-on registration path also passed the 320px/200% reflow checkpoint after its helper text was allowed to wrap.
- Cross-phase regression checks passed: the prior Phase 272 focused auth set completed 38 ExUnit tests with 0 failures, and all 6 generated passkeys-on browser cases passed. The GSD regression runner had no configured Mix command, so these suites were run directly.
- The final four-mode matrix was rerun after the action-link review fix and passed 14/14 browser cases. Its first attempt errored before browser tests because the sandbox denied Chromium's macOS Mach port rendezvous; the same matrix passed after rerunning with browser launch permission. The failed launch attempt and exact run IDs are retained in `273-VALIDATION.md`.
- Resource cleanup: all four run-owned databases are absent, all four ports are closed, all four temporary host roots were removed, and no generated-host container remains. The pre-existing named shared Postgres container remains healthy.
- `.planning/state.json` remained byte-for-byte unchanged at SHA-256 `73dc187c7b9169ce0a26e0568099382aa15f6c4f7ecae8577b03edf35ede1f0c`.
- No hosted CI was run by this plan.

## TDD Gate Compliance

- **RED:** `68a63e894` adds the named browser recovery scenarios. `.gsd/tdd-evidence/273-03/reactivation-keep-red.json` passed `gsd_run check tdd-red-evidence` with `RED_EVIDENCE_OK`; the keep-account case reached the event handler and failed on missing success feedback because the handler crashed on the config struct access.
- **GREEN:** `2d3416910` fixes that config access and the generated route/template behavior. The final LiveView/off JUnit receipt and focused reactivation receipt pass the keep-account, sign-out, and active-account cases.
- **REFACTOR:** No separate refactor was needed.

## Decisions Made

- Keep reactivation absent in `--no-live` output; the route, `live_session`, and account-active guard are emitted only with Core LiveView.
- Validate sign-out through the generated link's normal Phoenix method override: the browser sends POST with `_method=delete`, then the signed-out session is denied at the gated settings route.
- Preserve Phase 272's unrelated partial admin diagnostic as a separate finding; this matrix proves only public auth.
- Add timing output to the existing isolated runner after the parent requested measured stage costs. Fresh-run measurements did not justify a persistent cache, so no cache or coverage reduction was added.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Added the missing generated lifecycle guard and LiveView scope**
- **Found during:** Task 1 and Task 2.
- **Issue:** Normal navigation from authenticated settings did not reliably enter the scheduled-account route, and the LiveView lacked the generated current scope.
- **Fix:** Put settings and reactivation in a shared authenticated `live_session`, add the account-active plug only to LiveView installations, and synchronize the generated route golden and contract.
- **Verification:** Core injection tests, golden parity, and both LiveView matrix modes passed.
- **Committed in:** `2d3416910`.

**2. [Rule 1 - Bug] Fixed the reactivation event crash**
- **Found during:** Task 2 browser verification.
- **Issue:** The event was received, but `cancel_deletion/3` called `get_in/2` on `%Sigra.Config{}`, raising `UndefinedFunctionError` before account state changed.
- **Fix:** Read `audit_schema` from the config's keyword field, matching `schedule_deletion/3`.
- **Verification:** Auth/deletion tests, the focused browser journey, and the final four-mode matrix passed.
- **Committed in:** `2d3416910`.

**3. [Rule 1 - Feedback] Exposed existing flash feedback on the generated lifecycle pages**
- **Found during:** Task 2.
- **Issue:** The successful event navigates to settings, so both the outcome page and destination must pass the existing flash into the shared auth page.
- **Fix:** Passed `@flash` through the reactivation and settings templates without changing the existing message copy.
- **Verification:** The final browser test observes the exact success status after keyboard activation.
- **Committed in:** `2d3416910`.

**4. [Parent-requested measurement] Added per-stage fresh-host timing output**
- **Found during:** Task 3 matrix preparation.
- **Issue:** The runner exposed fixture and browser durations but not dependency, asset, or migration costs needed to compare repeated runs.
- **Fix:** Added elapsed-second markers for fetch/install, compile, assets, migration, fixture, host readiness, and browser execution. Removed an unused alias that produced a fixture setup warning.
- **Verification:** `bash -n` and the final four-mode matrix passed. Dependency fetch/install and asset work dominated the measured setup; a persistent cache was not adopted because no safe improvement was established.
- **Committed in:** `9e9696930`.

The sign-out assertion was corrected to expect Phoenix's normal POST plus `_method=delete`; this was a test transport correction, not a product behavior change.

**5. [Code review] Close the active settings session after deletion is scheduled and restore feedback tones**
- **Found during:** Phase-end code review.
- **Issue:** A connected settings LiveView could still cancel deletion after its session rows had been revoked, and generic paragraph styles muted the shared success and danger feedback colors.
- **Fix:** Redirect the scheduling socket to sign-in with a clear status message, require a fresh session before reactivation, and raise the auth notice selector specificity for direct and nested notice paragraphs. Updated generated golden copies and added source and browser assertions.
- **Additional review fix:** The generic auth-link underline also affected button-like reactivation links. Excluded `.sigra-auth-action` anchors from the ordinary-link and hover selectors, kept the golden stylesheet synchronized, and asserted no underline at rest or on hover.
- **Verification:** The session-revocation regression failed before its fix and passed in the final four-mode matrix; after all source changes, the full focused source-contract suite passed 69 tests with 0 failures and the auth UI/golden recheck passed 21 tests with 0 failures. All three review findings are recorded as fixed in `273-REVIEW-DISPOSITION.md`.

**6. [UI review] Match the auth type and spacing contract and preserve reflow**
- **Found during:** Final visual review.
- **Issue:** Header support copy and field-label weight missed the declared type scale, and several small auth elements used fractional spacing. Applying the larger label type also exposed a 3px overflow in the optional passkey helper at 320px/200% zoom.
- **Fix:** Set the auth header subtitle to 16px/400/1.5, use 700-weight labels, align badge and host-mark spacing to the existing tokens, and let the passkey text shrink and wrap inside its flex row. Updated the generated stylesheet and golden copy together.
- **Verification:** Focused golden parity passed; the targeted passkeys-on controller registration test passed; the final four-mode matrix passed all 14 applicable browser cases. Current desktop, rejected-registration, and narrow/dark screenshots are linked from `273-UI-REVIEW.md`.

**Total deviations:** Plan 03 has 3 reproduced behavior fixes and 1 parent-requested measurement update. Phase closeout added 3 code-review fixes and 1 UI-contract refinement with its reflow correction; all stay within the approved auth journey.
**Impact on plan:** Changes stay within the approved reactivation path and evidence runner; no new auth capability, broad restyling, localization, or unrelated email work was added.

## Issues Encountered

- The first browser attempt was blocked by macOS Chromium MachPort permission 1100 before browser execution. The authorized elevated local run succeeded; no browser assertion was waived.
- `mix format` cannot parse raw EEx source files directly, so formatting was checked on Elixir sources and generated rendered output was validated with the golden parity test.
- Controller-only route-reference warnings remain visible under the existing no-live policy; the strict LiveView compile passed with warnings as errors.

## Deferred Issues

- A similar config-struct `get_in/2` remains in `Sigra.Auth.execute_deletion/3`. Final deletion execution is explicitly outside this reactivation plan and was not exercised or changed; see `deferred-items.md`.
- Phase 272's prior admin acceptance partial failure remains separate from the completed public-auth evidence.

## User Setup Required

None. The proof uses synthetic accounts, a local recovery fixture, and run-owned databases.

## Next Phase Readiness

Phase 273's public registration, reset-request, and reactivation evidence is ready for Phase 274 to add token-completion journeys. Phase 274 was not started here.

---
*Phase: 273-registration-reactivation-and-reset-requests, Plan: 03*
*Completed: 2026-11-23*

## Self-Check: PASSED

- Summary, four-mode evidence receipt, deferred-item ledger, code-review report, and disposition ledger exist.
- All five Plan03 task commits are ancestors of HEAD; the measured plan ledger also contains one separate parent-owned documentation commit.
- Evidence JSON parses and records four passing receipts with no failures or skips.
- `git diff --check` passed; added-source stub scan found no TODO, FIXME, placeholder, or uninitialized UI data patterns.
- `.planning/state.json` remains byte-identical to the parent-rebuilt snapshot at SHA-256 `73dc187c7b9169ce0a26e0568099382aa15f6c4f7ecae8577b03edf35ede1f0c`.
