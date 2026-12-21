---
phase: 274-confirmation-reset-completion-and-invitations
plan: "06"
subsystem: auth
tags: [generated-host, invitations, confirmation, playwright, junit, installer-goldens, ci]

requires:
  - phase: 274
    provides: Invitation delivery and auth-flow templates from Plans 274-03 through 274-05, plus committed renderer mirrors.
  - phase: 273-registration-reactivation-and-reset-requests
    provides: The four Core/passkey generated-host configurations retained in this plan's matrix.
provides:
  - Generated invitation state and Organizations-off route proof across both Core modes.
  - A fail-closed structured result gate and sanitized generated-host evidence.
  - Full committed-tree installer parity and controller confirmation persistence proof.
affects: [auth, generated-host-ci, installer-goldens, phase-274-verification]

actuals:
  tokens: 28220
  tasks: 3
  commits: 7
  plan_head_before: 72d61406086e1f0a63c4f6ed5e55a58b34c8ebb8
  plan_head_after: ad4ee9168355330966b45bde6df81a2afaecd58a

tech-stack:
  added: []
  patterns:
    - Parse required JUnit selections before publishing a redacted CI receipt.
    - Prove generated route behavior against a disposable installed host and persisted database state.
    - Check installer goldens from a clean detached clone of the exact committed candidate.

key-files:
  created:
    - scripts/ci/generated-public-auth-results.py
    - test/sigra/install/generated_token_journeys_ci_contract_test.exs
    - .planning/phases/274-confirmation-reset-completion-and-invitations/274-AUTH-EVIDENCE.json
    - .planning/todos/completed/2026-09-15-generated-confirm-routes-unreachable-both-session-states.md
  modified:
    - scripts/ci/generated-public-auth-smoke.sh
    - scripts/ci/generated-public-auth-invitations.exs
    - scripts/ci/generated-public-auth-recovery.exs
    - scripts/ci/install-smoke.sh
    - test/example/priv/playwright/tests/generated-public-auth.spec.ts
    - .github/workflows/ci.yml
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp/accounts/emails.ex
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/session_controller.ex
    - test/fixtures/install_golden/tree/priv/static/assets/sigra_auth.css
    - .planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-EVIDENCE.json
    - .planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-INVENTORY.md

key-decisions:
  - Preserve the unresolved, spec-less product prohibition flags from Plan 274-04; automated form and rendered-state checks do not change their disposition.
  - Keep hosted CI separate from local evidence; this plan did not require a hosted run.
  - Do not add speculative caches or concurrency after reviewing measured setup time; fresh isolated hosts and generated builds protect the matrix from stale cross-configuration output.

patterns-established:
  - Sanitized receipts retain exact source revision, run identity, selected scenarios, stage times, and result status while excluding credentials and raw browser artifacts.
  - Extra renderer outputs enter shared goldens only after source provenance and exact-byte parity are established.

requirements-completed: [AUTHUI-07]

coverage:
  - id: D1
    description: Invitation signup, mismatched-session recovery, and terminal states pass in LiveView and controller Core with passkeys both off and on.
    requirement: AUTHUI-07
    verification:
      - kind: e2e
        ref: .planning/phases/274-confirmation-reset-completion-and-invitations/274-AUTH-EVIDENCE.json#invitation_matrix
        status: pass
    human_judgment: false
  - id: D2
    description: A generated host without Organizations has no invitation route and returns 404.
    requirement: AUTHUI-07
    verification:
      - kind: e2e
        ref: .planning/phases/274-confirmation-reset-completion-and-invitations/274-AUTH-EVIDENCE.json#organizations_off
        status: pass
    human_judgment: false
  - id: D3
    description: The local default auth matrix has complete non-skipped structured results, including the Organizations-off composition.
    requirement: AUTHUI-07
    verification:
      - kind: automated_ui
        ref: .planning/phases/274-confirmation-reset-completion-and-invitations/274-AUTH-EVIDENCE.json#default_matrix
        status: pass
      - kind: unit
        ref: test/sigra/install/generated_token_journeys_ci_contract_test.exs
        status: pass
    human_judgment: false
  - id: D4
    description: Generated controller requests prove rejected confirmation state is preserved and the matching owner's explicit POST persists confirmed_at.
    requirement: AUTHUI-07
    verification:
      - kind: integration
        ref: .planning/phases/274-confirmation-reset-completion-and-invitations/274-AUTH-EVIDENCE.json#controller_probe
        status: pass
    human_judgment: false
  - id: D5
    description: The committed golden tree and stdout match a clean detached candidate containing all required mirror commits.
    requirement: AUTHUI-07
    verification:
      - kind: other
        ref: .planning/phases/274-confirmation-reset-completion-and-invitations/274-AUTH-EVIDENCE.json#golden_parity
        status: pass
    human_judgment: false

duration: 65min
completed: 2026-11-26
status: complete
---

# Phase 274 Plan 06: Invitation Matrix and Committed Golden Evidence Summary

**The generated auth matrix now proves six invitation branches in both Core modes, records a real controller confirmation state transition, and verifies full installer parity from a clean committed tree.**

## Performance

- **Duration:** 65 minutes
- **Started:** 2026-11-26T06:15:32Z (plan commit-ledger creation)
- **Completed:** 2026-11-26T07:20:28Z
- **Tasks:** 3
- **Files modified:** 15 plan-owned paths, including the prior Phase 272 inventory/evidence correction.

The final five-cell local matrix took about 264 seconds across recorded build, asset, host, and browser stages: 95 seconds in dependency compile/install, 56 seconds in assets, and 63 seconds in browser execution. Repeated fresh dependency installs and asset setup dominate. No cache or concurrency change was justified because the separate generated hosts and build outputs prevent stale cross-configuration results. No hosted run was started.

## Accomplishments

- Exercised invitation signup, mismatched-account switching and reopening, accepted, invalid, expired, and revoked states in all four LiveView/controller and passkeys on/off combinations. All 24 selected cases passed; no terminal branch exposed an accept control.
- Proved an Organizations-off host does not register the invitation route and returns an uncached 404, both directly and as a full-matrix cell.
- Added structured JUnit validation and CI wiring that rejects missing, skipped, empty, and failed required scenarios and publishes only a sanitized result artifact.
- Ran the generated controller confirmation probe against an installed host. The emitted GET and explicit POST routes were observed; wrong-owner/rejected actions preserved state, the matching owner's POST persisted `confirmed_at`, and replay stayed consumed (4 tests, 0 failures).
- Checked the full golden tree and stdout from a clean detached clone of candidate `2941560341e713a53099b49bc73f17ca0df844e3` (`43e2b75c438a17981750722a9d2807130eea31b2`). All required mirror ancestors were present and both parity checks passed.
- Recorded run-level, controller, source-contract, and clone evidence in [274-AUTH-EVIDENCE.json](./274-AUTH-EVIDENCE.json), then closed the historical controller route report with the exact persistence evidence.

## Task Commits

1. **Task 1: Prove invitation states and feature absence and finish the mailer mirror** — `d5346d891` (mailer mirror), `c191e1b88` (provenanced renderer mirrors), `7a05bf14` (invitation and route-absence coverage).
2. **Task 2: Gate the owned CI matrix and capture sanitized results** — `f04eb2cbe` (result gate, workflow, and controller probe), `464bc03e0` (actionable sanitized axe targets), `294156034` (respect configured PostgreSQL port in the generated smoke host).
3. **Task 3: Verify committed golden parity and record phase evidence** — `ad4ee9168` (source-bound evidence and completed historical TODO).

## Files Created/Modified

- `scripts/ci/generated-public-auth-results.py` and `test/sigra/install/generated_token_journeys_ci_contract_test.exs` — fail-closed selected-scenario validation and contract coverage.
- `scripts/ci/generated-public-auth-smoke.sh`, the invitation/recovery fixtures, `scripts/ci/install-smoke.sh`, and the public auth Playwright spec — selectable Organizations-off runs, invitation recovery states, controller probe setup, cleanup, and sanitized receipts.
- `.github/workflows/ci.yml` — required generated auth job and sanitized artifact upload.
- Three generated fixture mirrors — Accounts mailer delivery callback, controller session fallback, and long invitation-address wrapping.
- `272-AUTH-INVENTORY.md` and `272-AUTH-EVIDENCE.json` — retained regression inventory now reflects the generated confirmation redemption route added earlier in Phase 274.
- `274-AUTH-EVIDENCE.json` and the completed TODO — exact source, results, parity and persisted-state records.

## Decisions Made

- Kept the initial LiveView/passkeys-on full-matrix axe failure in the evidence. The result gate reported one contrast violation after confirmation success (12/13); a focused diagnostic and a full-composition retry passed, with all invitation and reactivation cases retained.
- Added the two renderer-only fixture paths only after matching them to source commits and verifying exact bytes; this closed the whole-tree parity gap left by the Plan 274-05 allowlist.
- Preserved the two unresolved product prohibition flags from Plan 274-04. The invite form checks prove its current fields and consent behavior, but do not change the verifier's spec-less disposition.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking issue] Corrected the generated probe's PostgreSQL port configuration**
- **Found during:** Task 2 controller probe
- **Issue:** The generated dev/test Repo configs defaulted to port 5432 while this checkout's disposable PostgreSQL service uses configured `PGPORT`; the probe stopped during migration before reaching its assertions.
- **Fix:** Let the focused generated app honor `PGPORT` in both dev and test config, retaining 5432 as the hosted default, and assert the binding in the contract.
- **Files modified:** `scripts/ci/install-smoke.sh`, `test/sigra/install/generated_token_journeys_ci_contract_test.exs`
- **Verification:** The subsequent generated-host controller probe passed 4 tests with 0 failures.
- **Committed in:** `294156034`

**2. [Rule 3 - Blocking issue] Refreshed the Phase 272 confirmation route inventory**
- **Found during:** Task 2 retained regression run
- **Issue:** The required prior-phase inventory contract still expected the old confirmation route list after Phase 274-01 added the controller redemption POST route.
- **Fix:** Updated the retained inventory and matching evidence from the current emitted route.
- **Files modified:** `.planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-INVENTORY.md`, `.planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-EVIDENCE.json`
- **Verification:** The exact retained suite passed 38 tests with 0 failures.
- **Committed in:** `f04eb2cbe`

**3. [Rule 2 - Sanitized diagnostics] Limited axe failure context to actionable targets**
- **Found during:** Task 2 matrix retry
- **Issue:** Failure reporting needed useful targets without copying full DOM snippets into CI output.
- **Fix:** Reported violation id, impact, and affected targets only.
- **Files modified:** `test/example/priv/playwright/tests/generated-public-auth.spec.ts`
- **Verification:** The targeted confirmation diagnostic and final LiveView/passkeys-on composition passed.
- **Committed in:** `464bc03e0`

### Provenanced parity scope extension

Plan 274-05 left the generated controller session fallback and auth CSS wrapping output outside its declared allowlist. Their renderer outputs matched source commits `1e82058d138e560a5a233be4679ca835b781b979` and `32ac9a646075d28f65b7b58b3d286d1c966cc535`; both exact-path mirrors were necessary for full-tree parity. They are isolated in `c191e1b88`.

**Total deviations:** 3 auto-fixed issues plus 2 provenanced mirror paths. All changes are within generated auth verification and the plan's full-parity contract.

## Issues Encountered

- The first LiveView/passkeys-on matrix attempt failed its required post-confirmation axe check for `color-contrast`. The failure remains in the receipt; a focused confirmation run passed, then the full 13-case composition passed on retry.
- The task-owned PostgreSQL database names were checked directly after the runners ended; none remained. The isolated renderer, result folders, probe logs, parity cache, and snapshot patches were removed. No Docker resources were created, and the shared project database container was left untouched. macOS denied process-list access, so no ambiguous process was stopped.
- This is local evidence only. Hosted CI and the checked-in example app were not run by this plan; no hosted status is claimed.

## Planning State Preservation Blocker

The required GSD state progression/update handlers changed the pre-existing `.planning/state.json` despite the instruction to preserve it. Immediately before those handlers its SHA-256 was `49e4c5cf3a02b0d9fed4b44cb54dab47241d0b7198bd9534f6a9f0c16d3206dd`; its current SHA-256 is `222905ea7f804c228bffada178ad2b7973022f47fe5e878d320c9c34a2cf31ab`. Read-only recovery searches covered 406 temporary `state.json` candidates, project/editor backup names, all committed versions, and 68 unreachable Git blobs; none matched the original hash. The only verified preservation tag contains different bytes (`2fcec08c…`), so it was not used as a substitute. No further state handlers or writes to `.planning/state.json` were run after discovery. The final State.md performance-metric row is therefore not updated; the exact plan actuals remain in this summary.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

Plan 274's generated invitation and controller confirmation proof is recorded, the historical controller route report is closed, and full committed-tree installer parity is clean. Hosted CI remains a separate evidence source and was not required for this local plan execution.

---
*Phase: 274-confirmation-reset-completion-and-invitations*
*Completed: 2026-11-26*

## Self-Check: PASSED

The summary, source-bound evidence receipt, completed TODO, and all seven Task 1–3 commits exist on the current branch. The receipt parses as JSON; the historical TODO exists only under `completed/`.
