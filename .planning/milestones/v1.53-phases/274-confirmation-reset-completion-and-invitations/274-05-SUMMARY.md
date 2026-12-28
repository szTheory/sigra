---
phase: 274-confirmation-reset-completion-and-invitations
plan: "05"
subsystem: auth
tags: [installer, confirmation, reset, invitation, golden-fixtures]

# Dependency graph
requires:
  - phase: 274-04
    provides: Current generated authentication output used as the golden source.
provides:
  - Nine byte-checked confirmation, reset, invitation, and shared router golden mirrors.
  - Focused installer contract assertions aligned with the current generated output.
affects: [274-06, installer-parity]

# Actuals measured from the scoped realized diff (chars / 4).
actuals:
  tokens: 10208
  tasks: 2
  commits: 4
  plan_head_before: 2ba9700bd9ef0a4bb53a26135e139802f0d26a6e
  plan_head_after: ae81f8cb0f1b791fc3f80a76c18585632e21f1d5

# Tech tracking
tech-stack:
  added: []
  patterns: [Allowlisted golden mirror updates from an isolated renderer]

key-files:
  created: []
  modified:
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp/accounts.ex
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/confirmation_controller.ex
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/confirmation_html.ex
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/confirmation_live.ex
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/router.ex
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/reset_password_controller.ex
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/reset_password_html.ex
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/reset_password_live.ex
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/invitation_accept_live.ex
    - test/sigra/install/generator_wiring_test.exs
    - test/sigra/install/auth_ui_contract_test.exs

key-decisions:
  - "Copy only the nine Plan 274-05 mirror paths and preserve the shared router's unrelated admin edit."
  - "Keep renderer drift outside this plan's allowlist for Plan 274-06 to inspect."

patterns-established:
  - "Compare exact renderer blobs and validate path allowlists before committing golden output."

requirements-completed: [AUTHUI-07]

coverage:
  - id: D1
    description: Confirmation, reset, and invitation golden files match the normalized generated output for the nine plan-owned paths.
    requirement: AUTHUI-07
    verification:
      - kind: other
        ref: "Committed blob comparison against renderer revision 32ac9a646075d28f65b7b58b3d286d1c966cc535"
        status: pass
      - kind: unit
        ref: "mix test test/sigra/install/features/core_test.exs test/sigra/install/generator_wiring_test.exs (75 tests)"
        status: pass
      - kind: unit
        ref: "mix test test/sigra/install/features/core_test.exs test/sigra/install/features/organizations_test.exs test/sigra/install/auth_ui_contract_test.exs (120 tests)"
        status: pass
    human_judgment: false

# Metrics
duration: 11min
completed: 2026-11-26
status: complete
---

# Phase 274 Plan 05: Confirmation, Reset Completion, and Invitations Summary

**Nine generated authentication golden mirrors now match an isolated render while the pre-existing shared router admin edit remains intact.**

## Performance

- **Duration:** 11 min
- **Started:** 2026-11-26T05:08:23Z
- **Completed:** 2026-11-26T05:19:36Z
- **Tasks:** 2
- **Files modified:** 11

## Accomplishments

- Refreshed five confirmation/context/shared-router fixture outputs and four reset/invitation fixture outputs from an isolated render at `32ac9a646075d28f65b7b58b3d286d1c966cc535`.
- Committed only the nine plan-owned fixture paths. The existing unstaged admin router hunk and unrelated staged entries remained unchanged.
- Aligned two focused installer assertions with the current generated PubSub and confirmation-validation behavior.

## Task Commits

Each mirror task was committed atomically; two additional commits contain focused test corrections needed after the planned checks exposed stale expectations:

1. **Task 1: Refresh confirmation and shared router golden outputs** - `fcfd4279f` (`test`)
2. **Task 1 verification correction: Align generated PubSub assertion** - `d30fe67d4` (`test`)
3. **Task 2: Refresh reset and invitation golden outputs** - `85ff4c57e` (`test`)
4. **Task 2 verification correction: Align confirmation validation assertion** - `ae81f8cb0` (`test`)

**Plan metadata:** pending final GSD metadata commit.

## Files Created/Modified

- Nine files under `test/fixtures/install_golden/tree/` - normalized generated confirmation, reset, invitation, account context, and auth router output.
- `test/sigra/install/generator_wiring_test.exs` - expects the current generated `MyApp.PubSub` name.
- `test/sigra/install/auth_ui_contract_test.exs` - expects the current confirmation validation response, which clears stale flash and code-error state.

## Decisions Made

- Used a path allowlist for renderer output and committed only the nine golden files named by this plan.
- Preserved the pre-existing admin router hunk as an unstaged edit and verified it remained unchanged after both mirror commits.
- Left two renderer changes outside this plan's declared scope for Plan 274-06 to inspect: `controllers/session_controller.ex` and `priv/static/assets/sigra_auth.css`. The renderer also emitted the Plan 274-06-owned `accounts/emails.ex`; it was not copied here.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking issue] Updated stale generated PubSub assertion**
- **Found during:** Task 1 verification
- **Issue:** A focused installer test still expected `MyAppWeb.PubSub`, while the generated output from the prerequisite plan uses `MyApp.PubSub`.
- **Fix:** Updated the assertion to match the current generated output.
- **Files modified:** `test/sigra/install/generator_wiring_test.exs`
- **Verification:** Focused suite passed (75 tests, 0 failures).
- **Committed in:** `d30fe67d4`

**2. [Rule 3 - Blocking issue] Updated stale confirmation validation assertion**
- **Found during:** Task 2 verification
- **Issue:** The contract assertion expected the prior socket reply, but the current generated validation response also clears stale flash and code-error state.
- **Fix:** Updated the assertion to match the current template contract.
- **Files modified:** `test/sigra/install/auth_ui_contract_test.exs`
- **Verification:** Focused suite passed (120 tests, 0 failures).
- **Committed in:** `ae81f8cb0`

**Total deviations:** 2 auto-fixed (2 Rule 3 blocking issues)
**Impact on plan:** Both corrections were necessary to make the planned focused contract checks reflect the already-approved generated output. No product scope was added.

## Verification

- `mix deps.get --check-locked` passed in the isolated renderer using repository-pinned dependencies.
- The pinned `phx_new` archive was available, and the golden fixture rebless task completed successfully.
- Task 1 focused installer suite passed: 75 tests, 0 failures.
- Task 2 focused installer suite passed: 120 tests, 0 failures.
- `git diff --check HEAD`, commit path allowlists, committed blob comparisons, and commit ancestry checks passed.
- The router admin hunk remained unstaged and unchanged; no full-tree parity claim is made here. Plan 274-06 owns the final complete fixture parity gate.

## Next Phase Readiness

Plan 274-06 can continue with the mailer mirror and full committed-tree parity check. Before claiming complete parity, inspect the renderer-only `session_controller.ex` and `priv/static/assets/sigra_auth.css` drift, which are outside Plan 274-05's allowlist. The renderer used for this plan was based on prerequisite completion commit `32ac9a646075d28f65b7b58b3d286d1c966cc535` and has been released after recording this provenance.

## Self-Check: PASSED

- This summary exists at the planned path.
- All four task and focused-test commits are ancestors of the current `HEAD`.
- Each mirror commit contains only its declared plan paths, and the committed fixture blobs match the isolated renderer output.

---
*Phase: 274-confirmation-reset-completion-and-invitations*
*Completed: 2026-11-26*
