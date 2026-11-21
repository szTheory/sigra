---
phase: 265-close-authentication-enumeration-timing-gaps
verified: 2026-11-21T13:46:50Z
status: passed
score: 7/7 must-haves verified
covered_files:
  - .planning/phases/265-close-authentication-enumeration-timing-gaps/265-01-PLAN.md
  - .planning/phases/265-close-authentication-enumeration-timing-gaps/265-01-SUMMARY.md
  - .planning/phases/265-close-authentication-enumeration-timing-gaps/265-DELIVERY.json
  - .planning/phases/265-close-authentication-enumeration-timing-gaps/265-SECURITY.md
  - .planning/phases/265-close-authentication-enumeration-timing-gaps/265-VALIDATION.md
  - .planning/todos/completed/2026-11-13-lockout-and-rate-limit-enumeration-channels.md
  - guides/flows/login-and-logout.md
  - guides/introduction/code-walkthrough.md
  - lib/sigra/auth.ex
  - lib/sigra/crypto.ex
  - lib/sigra/lockout.ex
  - test/fixtures/brand/public-surfaces.json
  - test/sigra/architecture_guides_contract_test.exs
  - test/sigra/auth_test.exs
  - test/sigra/brand/claims_docs_test.exs
  - test/sigra/lockout_test.exs
covered_digest: "v4:sha256:601d75eb982d8ad0309ca9a8c6bcb2465462e597031531069f01242d17ab66fb"
behavior_unverified: 0
overrides_applied: 0
---

# Phase 265: Equalize Locked-Account Sign-In Verification Work — Verification Report

**Phase Goal:** Keep locked-account sign-in failures generic and perform the same configured dummy-password verification used for unknown email addresses before returning.
**Verified:** 2026-11-21T13:46:50Z
**Status:** passed
**Re-verification:** No — refreshed canonical report; the prior report had no `gaps:` section.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
| --- | --- | --- | --- |
| 1 | Locked and unknown addresses return `{:error, :invalid_credentials}` and each invokes the configured no-user verifier exactly once. | ✓ VERIFIED | Current `authenticate_with_config/2` passes the configured hasher through `Crypto.verify_with_upgrade/3` with a nil hash on the locked path. The synchronous `TimingHasher` assertions cover locked/unknown parity and callback counts. Current validation records the focused lockout/auth command at 24 tests, 0 failures. |
| 2 | A locked account does not verify its stored hash, alter failed-attempt or lockout state, or create a session before the generic denial. | ✓ VERIFIED | In `lib/sigra/auth.ex`, lockout is checked before `hashed_password` is read; the locked clause does dummy verification, then logs the lockout audit, then returns. Current auth tests cover stored-hash non-use and lockout variants; current focused validation passed. |
| 3 | The existing user-scoped `security.lockout` audit call and metadata remain on the locked path. | ✓ VERIFIED | The locked clause retains `Audit.log_safe("security.lockout", user_scope, ...)` with actor/target IDs, failure outcome, and `account_locked` reason after dummy work. Current full regression passed. |
| 4 | Public documentation describes bounded result/password-work behavior without promising equal timing. | ✓ VERIFIED | The walkthrough and login guide distinguish matching dummy-password work from end-to-end response timing. The claims contract requires that boundary and rejects constant-time/equal-response-time wording. |
| 5 | The password repeat-attempt registry remains result-only, and reset/magic-link timing stays outside the claim. | ✓ VERIFIED | The current registry rows retain `compare: ["result"]` and explicit exclusions. The completed security TODO records the residual timing boundary and Phase 266's later admission change without asserting timing equality. |
| 6 | Cheap checks precede focused/full validation; exact-head delivery evidence is retained accurately. | ✓ VERIFIED | Current validation records the cheap format/diff/source checks, focused 24/0 auth+lockout run, and actual full regression: 33 doctests, 3 properties, 3,626 tests, 0 failures, 12 skipped, 484.9s. Separately, the historical delivery receipt records local `mix ci`, PR #384, and required CI all at `4eef99424e8fe1ca37f281a346633f98da7c8b20`; this is original exact-head evidence, not a claim about the current checkout. |
| 7 | Configured magic-link/reset limiter denial remains pre-lookup and result-parity behavior is covered. | ✓ VERIFIED | Current library tests retain denied results for known and unknown addresses without a repository lookup. The example parity test still asserts both identities return `{:error, :rate_limited}`; its recorded 39/0 execution is historical exact-head evidence, not represented as a current rerun. |

**Score:** 7/7 truths verified (0 present, behavior-unverified)

The roadmap's five success criteria are covered by these seven plan truths. No requirement IDs are assigned to this audit-closure phase.

### Required Artifacts

| Artifact | Expected | Status | Details |
| --- | --- | --- | --- |
| `lib/sigra/auth.ex` | Configured dummy verification for locked and unknown sign-ins | ✓ VERIFIED | Substantive config-based branch performs nil-hash dummy work before audit and generic return; stored hash is read only in the unlocked branch. |
| `test/sigra/auth_test.exs` | Deterministic callback evidence without elapsed-time assertions | ✓ VERIFIED | `TimingHasher` emits synchronous messages; tests assert callback count, result parity, and no stored-hash callback. |
| `lib/sigra/lockout.ex` | Bounded public lockout documentation | ✓ VERIFIED | Documentation explicitly states the timing claim's limit. |
| `guides/introduction/code-walkthrough.md` | Source-order walkthrough | ✓ VERIFIED | Describes lockout check, dummy work, audit, and subsequent stored-hash path. |
| `test/sigra/architecture_guides_contract_test.exs` | Source-to-guide ordering contract | ✓ VERIFIED | Reads source and guide and compares the documented ordering. |
| `test/sigra/brand/claims_docs_test.exs` | Guard against overclaiming | ✓ VERIFIED | Requires dummy-work and timing-limit language; rejects constant-time claims. |
| `test/fixtures/brand/public-surfaces.json` | Result-only parity registry | ✓ VERIFIED | Password sign-in, magic-link limiter, and reset limiter rows retain their result-only comparison boundary. |
| `guides/flows/login-and-logout.md` | User-facing sign-in scope | ✓ VERIFIED | States configured dummy verification and the timing limitation. |
| Plan's absolute `/private/tmp/sigra-phase262/.../265-DELIVERY.json` | Exact local/PR/CI identity | ⚠️ PATH MISMATCH, INTENT VERIFIED | The retired staging path does not exist in this checkout and the artifact checker rejects it as outside the project. The equivalent root-relative `.planning/phases/265-close-authentication-enumeration-timing-gaps/265-DELIVERY.json` exists, is substantive, and contains identical tested/PR/CI SHA fields and successful statuses. The path defect does not remove the delivery evidence. |

All eight root-relative implementation/documentation artifacts passed `gsd_run query verify.artifacts`. The ninth plan entry is the retired absolute path described above; its root-relative equivalent was manually checked. The current delivery receipt is also wired to the historical PR record by its matching SHA values. No PR/CI state is claimed current at this verification timestamp.

### Key Link Verification

| From | To | Via | Status | Details |
| --- | --- | --- | --- | --- |
| `lib/sigra/auth.ex` | `lib/sigra/crypto.ex` | Nil-hash `verify_with_upgrade/3` uses configured password hasher | ✓ WIRED | Current source passes the configured hasher to the same nil-hash path used for no-user verification. |
| `test/sigra/auth_test.exs` | `lib/sigra/auth.ex` | Synchronous `TimingHasher` callbacks | ✓ WIRED | Current tests observe dummy work and reject stored-hash verification. |
| `test/sigra/architecture_guides_contract_test.exs` | `guides/introduction/code-walkthrough.md` | Ordering assertion | ✓ WIRED | Test reads the implementation and guide and asserts their operation ordering. |
| Root-relative `265-DELIVERY.json` | PR #384 delivery record | Matching tested, PR, and CI SHA fields | ✓ WIRED (historical) | All three fields match the original delivered SHA. The evidence is historical and is not attributed to current source. |

The automated key-link query passed 3/4 links; the remaining link used the plan's rejected absolute staging path. Its root-relative equivalent was verified manually as above.

### Data-Flow Trace (Level 4)

Not applicable. This phase changes authentication control flow, tests, documentation, and a static parity registry; it does not render dynamic data.

### Behavioral Spot-Checks

| Behavior | Command / evidence | Result | Status |
| --- | --- | --- | --- |
| Lockout and auth behavior, including expiry boundary | Current `265-VALIDATION.md` addendum: focused lockout/auth test command | 24 tests, 0 failures | ✓ PASS |
| Current full regression | Current `265-VALIDATION.md` addendum: actual one-shot `mix test` with isolated Hex cache and authorized sandbox | 33 doctests, 3 properties, 3,626 tests, 0 failures, 12 skipped; 484.9s | ✓ PASS |
| Cheap preflight | Current `265-VALIDATION.md` addendum | Diff/format and source checks reported passed before focused tests | ✓ PASS |
| Example limiter parity | Original validation at tested SHA `4eef99424e8fe1ca37f281a346633f98da7c8b20` | 39 passed, 0 failures; historical result, not a current rerun | ✓ PASS (historical) |

The full regression is the actual test run recorded in current validation. The earlier `true` fallback is explicitly not counted as evidence.

### Probe Execution

No standalone `probe-*.sh` is declared by this phase. The limiter probes are ExUnit/example tests, whose evidence is listed above.

### Requirements Coverage

No requirement IDs are assigned to Phase 265. The five roadmap success criteria and seven PLAN truths are covered in Goal Achievement.

### Decision Coverage

No trackable decisions in `265-CONTEXT.md` (0/0); `gsd_run query check.decision-coverage-verify` reports that the gate skipped for no trackable decisions.

### Test Quality Audit

| Test File | Linked Requirement | Active | Skipped | Circular | Assertion Level | Verdict |
| --- | --- | --- | --- | --- | --- | --- |
| `test/sigra/auth_test.exs` | Locked/unknown verifier behavior | Active callback-count and result assertions | 0 linked tests disabled | No | Behavioral | PASS |
| `test/sigra/lockout_test.exs` | Frozen expiry boundary | Active fixed-instant boundary assertion | 0 linked tests disabled | No | Value/behavioral | PASS |
| `test/example/test/example_web/enumeration_parity_test.exs` | Configured limiter result parity | Active known/unknown denial assertions | 0 linked tests disabled | No | Behavioral | PASS (historical execution) |

No linked disabled-only coverage or circular expected-value generation was found. The exact expiry assertion intentionally expects `{:error, :account_locked, 0}` at the Phase 262-15 boundary.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
| --- | --- | --- | --- | --- |
| `test/sigra/architecture_guides_contract_test.exs` | 177 | `PLACEHOLDER` string in a negative contract assertion | Info | Deliberately guards against an installer placeholder; it is not an empty implementation or user-visible stub. |

No unreferenced `TBD`, `FIXME`, or `XXX` debt marker was found in the phase implementation/evidence files. No disabled linked test was found.

### Security Review Context

`265-SECURITY.md` records the locked-account enumeration threats as closed and the residual low-severity watcher-control item below its blocking threshold. The review warning WR-01 is explicitly skipped in `265-REVIEW-DISPOSITION.md` because Phase 262-15 froze the exact expiry boundary. The current source and fixed-instant test preserve that behavior; WR-01 is not a Phase 265 gap.

### Human Verification Required

N/A — This is a backend/library phase with no user-facing flow requiring manual observation. Its runtime assertions are covered by current automated validation; no behavior-unverified invariant remains.

### Gaps Summary

None. The locked-account path performs the configured dummy verification before its generic denial, retains the user-scoped audit event, and does not select stored-hash verification. The exact Phase 262-15 expiry boundary remains unchanged. The one artifact-path mismatch is a stale absolute path in the plan; the corresponding root-relative receipt carries the intended historical delivery evidence. Current focused and full regression evidence is distinguished from the original exact-head CI record.

---

_Verified: 2026-11-21T13:46:50Z_  
_Verifier: the agent (gsd-verifier)_
