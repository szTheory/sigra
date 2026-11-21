---
phase: 263-public-surfaces-and-release-narrative
plan: 11
subsystem: testing
tags: [claims-register, parity, name-clearance]
requires:
  - phase: 263-public-surfaces-and-release-narrative
    provides: public-surface parity registry and claims evidence
provides:
  - Bounded evidence entries for five promoted parity claims
  - Regression contract pinning exact registry states and dimensions
affects: [public-documentation, authentication-claims]
actuals:
  tokens: 3569
  tasks: 2
  commits: 2
plan_head_before: 2e6669b240715fa1738dffc1844b83222d3f42c3
plan_head_after: 9d44248e0a2c4bef49dd2f707ef75b266c24f21
tech-stack:
  added: []
  patterns: [promoted parity cohort contract]
key-files:
  created: []
  modified:
    - .planning/decisions/006-name-clearance-search-log-and-claims-register.md
    - test/sigra/brand/name_clearance_test.exs
key-decisions:
  - "Keep claims limited to the exact measured dimensions and preserve explicit exclusions."
patterns-established:
  - "Promoted parity claims are pinned independently of registry and prose agreement."
requirements-completed: [BPUB-02, BREL-02]
coverage:
  - id: D1
    description: Five promoted claims are reconciled to bounded evidence and protected against coordinated registry/register downgrade.
    requirement: BPUB-02
    verification:
      - kind: unit
        ref: test/sigra/brand/name_clearance_test.exs
        status: pass
      - kind: integration
        ref: test/example/test/example_web/enumeration_parity_test.exs
        status: pass
    human_judgment: false
duration: resumed execution; wall-clock duration not recorded
completed: 2026-11-21
status: complete
commits: 2
---

# Phase 263 Plan 11: Claims Registry Reconciliation Summary

ADR 006 now records bounded claims for the five parity rows and a regression contract detects coordinated drift between the registry and claims register.

## Accomplishments

- Reconciled registration, passkey options, repeated password sign-in, magic-link limiter, and password-reset limiter evidence to their exact measured dimensions.
- Added a cohort contract requiring each row's parity state, exact comparison dimensions, null todo/blocker fields, and one bounded claims entry.
- Added a positive control proving a downgraded claim is reported by the contract.
- Preserved exclusions for timing, delivery, allowed requests, passkey completion, generated-host behavior, and unmeasured account states.

## Task Commits

1. **Task 1: Reconcile registration parity and establish the promoted-row contract** - `896b2bba5`
2. **Task 2: Expand the bounded cohort to all five claims** - `9d44248e0`

## Files Modified

- `.planning/decisions/006-name-clearance-search-log-and-claims-register.md` - five bounded claims and matching limitations/amendment.
- `test/sigra/brand/name_clearance_test.exs` - promoted cohort contract and regression positive control.

## Verification

- Cheap preflight: formatter check and `git diff --check` passed.
- Focused root contracts: 86 tests passed.
- Example enumeration parity suite: 40 tests passed.
- Protected public/runtime/registry/lockfile diff hash remained `cabc42b071c2e4194a6bd0cd3eea707d2378fc46d7544543b3a9e789718e9225`.
- `public-surfaces.json` and `mix.lock` remained unchanged.

## Deviations from Plan

None. The change remained limited to ADR 006 and its focused contract test.

## Self-Check: PASSED

- Both task commits are ancestors of the recorded plan head.
- Summary file created at the requested phase path.

---
*Phase: 263-public-surfaces-and-release-narrative*
*Completed: 2026-11-21*
