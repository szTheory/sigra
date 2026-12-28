---
phase: 278-admin-shell-correctness
plan: "12"
subsystem: admin-browser-verification
tags: [playwright, admin, responsive, accessibility]
status: complete
requires: [278-11]
provides: [demo-journey-local-gate, gallery-behavior-local-gate]
affects: [278-13]
tech-stack:
  added: []
  patterns: [isolated-postgres, scoped-selectors, event-specific-snapshot-policy]
key-files:
  modified: [test/example/priv/playwright/tests/demo-showcase.spec.ts, test/example/priv/playwright/tests/admin-design.spec.ts, priv/templates/sigra.install/admin/sigra_admin.css, test/example/priv/static/assets/sigra_admin.css, test/fixtures/install_golden/tree/priv/static/assets/sigra_admin.css]
decisions:
  - Keep the selected navigation contrast and theme transition checks against the current ink and selected tokens.
  - Keep full axe coverage and verify the mobile color control is reachable before scanning from a stable scroll position.
metrics:
  completed: 2026-12-25
  duration: approximately 15 minutes
actuals:
  tasks: 2
  commits: 2
plan_head_before: 6c0ce0b4130697da195b5e1643cb26aa1c512d0c
plan_head_after: 703da57abfd0b3cce5f12c6bd6c260326ffd5a51
---

# Phase 278 Plan 12: Demo and Gallery Browser Coverage Summary

The evaluator journey and the complete local gallery behavior lane pass with their existing assertions and project coverage. The approved image tree and both allowlists remain byte-identical to the reviewed reference; local push-policy runs deliberately park PNG comparisons, so hosted visual evidence remains open.

## Before and after

The recorded demo journey failed at the retired `.sg-detail-panel` selector. The actual named operator displayed MFA enabled and one passkey. The journey now verifies the operator heading and each labeled security value, while preserving the persona inventory and all four screenshot calls. The full four-case journey passed twice with zero retries.

The four recorded gallery cases reproduced: desktop and dark expected old brand-fill navigation tokens, mobile's axe scan found color inputs partially obscured by sticky navigation at the scan's scroll position, and the mobile users board overflowed at 320px. The selected navigation assertions now follow the existing ink/selected token contract; its transition retains focus shadow without animating palette colors. The mobile check proves a color input is reachable and scans the full editor from a stable scroll position. The compact metric retained flex wrapping after switching to a column, creating a second column; the layout now keeps a single column and wraps its caption within the available width. All original contrast, axe, theme, responsive-width and selection checks remain active.

## Verification

- Discovery selected 4 demo cases, 87 snapshot inventory cases and 66 gallery behavior cases before services started. The demo passed twice in 12.8s and 13.1s; focused gallery checks passed for each recorded cause.
- Push-policy snapshot inventory: 3 setup cases passed and all 84 PNG comparisons were intentionally parked. Gallery behavior: 64 passed, with the two existing project-specific keyboard traversal skips, in 2.3 minutes. The desktop project exercises keyboard traversal at mobile width.
- Root asset parity passed 36 tests; all three admin CSS copies matched. `git diff --check` passed. All PNGs and both allowlists matched the approved `7b82230` tree independently. No local snapshot was written or recaptured; dispatch comparison requires the authorized CI runner.
- The example ran on loopback 4389 with isolated PostgreSQL on 55482; the effective repository target was verified as `task_owned` before setup. The task-owned server and database were stopped after checking process identity. The pre-existing service on 4011 remained running.

## Deviations from Plan

- [Rule 1 - Bug] Synchronized the installer golden CSS in addition to the two listed stylesheet copies to preserve asset parity.
- [Rule 1 - Bug] The current selected navigation colors exposed a retained transition that could compromise theme-change contrast; restricted it to the focus shadow.
- No new dependencies, endpoints, stubs, image changes or trust boundaries were introduced. The existing `.planning/config.json` edit was preserved.

## Remaining verification

Plan 13 must reconcile the complete local and hosted phase gates, including CI-only visual comparison. Local parked comparisons are not pixel-parity evidence and do not close the deferred phase verification.

## Self-Check: PASSED

All changed files and both task commits exist; tests and cleanup were verified as described above.
