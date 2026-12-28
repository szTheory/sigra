---
phase: 278-admin-shell-correctness
plan: "10"
subsystem: generated-host-verification
tags: [playwright, ci, generated-host, fixtures]
status: complete
requires: [278-09]
provides: [generated-admin-tracer, immediate-admin-failure-report, public-auth-matrix-proof]
affects: [278-11, 278-13]
tech-stack:
  added: []
  patterns: [isolated-generated-host, independent-ci-outcomes]
key-files:
  created: [.planning/phases/278-admin-shell-correctness/278-10-PUBLIC-AUTH-EVIDENCE.json]
  modified: [test/example/priv/playwright/tests/admin-generated.spec.ts, scripts/ci/admin-acceptance-smoke.sh, scripts/ci/generated-public-auth-smoke.sh, .github/workflows/ci.yml, test/sigra/planning/phase_234_playwright_inventory_contract_test.exs]
decisions:
  - Disable the generated endpoint while seeding and explicitly enable it for browser hosts.
metrics:
  completed: 2026-12-25
actuals:
  tasks: 2
  commits: 5
plan_head_before: 3e05bd05a7006cd3bcdab5cecd8a2c530f03f391
plan_head_after: 1f82e01d3ec3f6e43516ca8f3bcfdd819d58b808
---

# Phase 278 Plan 10: Generated Host Verification Summary

The generated admin acceptance tracer and its repeat passed on fresh isolated hosts, and CI now reports an admin failure immediately while retaining the independent public-auth run and final failure gate. The public-auth matrix passed all five generated-host configurations.

The hosted baseline recorded two shell header failures and a collapsed Actor filter failure. The tracer exercises the actual generated shell and opens the accessible filter disclosure, preserving navigation, denial, theme and reload assertions. Asset compilation before readiness and disabling disposable development watchers stabilized the full suite and repeat. Prior partial evidence records those runs and the workflow fixture: success, admin-only failure and public-auth-only failure all behaved correctly. Unlike the previous 12m47s hosted job, which waited through 7m29s of public auth before reporting the admin outcome, the new annotation appears immediately after the admin step. Hosted timing remains to be measured in plan 13.

The first public-auth matrix had three fixture setup failures and two passes; its raw logs had been cleaned up. A private instrumented rerun reproduced the LiveView failure: seed processes started the endpoint on occupied default port 4000. Disabling the HTTP listener during seed processes and explicitly enabling it for the browser host fixed the focused LiveView and controller MFA checks. The full instrumented matrix then passed 20, 20, 11, 10 and 1 required scenarios respectively. Each generated dev and test database target was checked against task-owned PostgreSQL port 55482 before database creation. Sanitized scenario receipts and stage durations are in 278-10-PUBLIC-AUTH-EVIDENCE.json; the diagnostic copy added only target checks, private log retention and a redundant identical environment assignment. The raw logs and disposable database were removed after use.

Verification included browser test listing, shell syntax and diff checks, format checking, and the two focused CI contract suites (29 tests passed). The workflow fixture had already exercised all three outcome combinations. The matrix result and existing tracer proofs are local; no hosted CI or image recapture was performed. Phase-wide verification and its deferred row remain open for subsequent plans. The existing dirty project config was preserved.

## Deviations from Plan

- [Rule 1 - Bug] Fixed fixture seed processes starting a listener on port 4000, the reproduced cause of a public-auth setup failure. Added a contract protecting the seed and browser listener separation.
- Private diagnostic instrumentation retained raw fixture logs until diagnosis and checked both generated database configurations before creation. Initial instrumentation errors stopped before database creation. One controller browser run passed but exited nonzero because the diagnostic file was updated before its shell finished; a clean focused repeat passed.

## Self-Check: PASSED

The created evidence file exists, and task commits are ancestors of the current head. No intentional stubs or new security surfaces were introduced.
