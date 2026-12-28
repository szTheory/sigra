---
phase: 267-ci-integrity-and-iteration-efficiency
plan: "02"
subsystem: testing
tags: [git, perl, privacy, ci, evidence]
requires: []
provides:
  - Whole-tracked-tree privacy and evidence-size ratchet
  - Synthetic controls for bootstrap, growth, shrink, binary, and ledger boundaries
affects: [phase-267-plan-04, tracked-file-preflight]
actuals:
  tokens: 7700
  tasks: 2
  commits: 1
  plan_head_before: dd1733968633d53f4a064b216e1bf8f56c00e524
  plan_head_after: 39833fbb371cbb9ca08c4a716c92a901a1361808
tech-stack:
  added: []
  patterns: [merge-base-derived-bootstrap, batched-git-blob-scan, shrink-only-exception-ratchet]
key-files:
  created:
    - scripts/ci/tracked-privacy-guard.pl
    - scripts/ci/tracked-privacy-guard.test.sh
    - test/fixtures/ci/tracked-privacy-exceptions.tsv
  modified: []
decisions:
  - "Derive the first exception set from findings scanned directly from the merge-base tree; once the fixture exists at base, require strict shrink-only updates."
  - "Read the sole approved maintainer token from the policy header and keep sample paths/tokens dynamically composed so the guard does not flag its own tests."
  - "Limit new one-use evidence JSON to 64 KiB and allow only exact-path, shrink-only ceilings for already oversized historical ledgers."
metrics:
  duration: not-recorded-executor-transport-interruption
  completed: 2026-11-20
status: complete
requirements-completed: []
coverage:
  - id: D1
    description: "New home-path and approved plain-name findings fail in tracked text and binary bytes; current legacy findings are anchored to the merge base."
    verification:
      - kind: unit
        ref: scripts/ci/tracked-privacy-guard.test.sh
        status: pass
      - kind: other
        ref: "perl scripts/ci/tracked-privacy-guard.pl --root . --base origin/main --baseline test/fixtures/ci/tracked-privacy-exceptions.tsv"
        status: pass
    human_judgment: false
  - id: D2
    description: "Privacy exceptions cannot grow after bootstrap, and oversized historical ledgers can shrink but not grow."
    verification:
      - kind: unit
        ref: scripts/ci/tracked-privacy-guard.test.sh
        status: pass
      - kind: other
        ref: "--print-base-baseline output compared byte-for-byte with the checked-in baseline"
        status: pass
    human_judgment: false
---

# Phase 267 Plan 02: Tracked Privacy Guard Summary

**Tracked files now have a fast privacy and evidence-size ratchet with a tested first-baseline path and shrink-only updates.**

## Accomplishments

- Added a raw-byte scanner for home-directory paths and the one approved plain-name token, with sanitized finding fingerprints.
- Added merge-base bootstrap controls that reject PR-only exceptions, plus steady-state shrink-only checks and exact historical ledger ceilings.
- Switched historical Git blob reads to one `git cat-file --batch` stream; the real-tree scan completes in well under a second.

## Task Commits

1. **Tasks 1–2: Build and validate the tracked-tree privacy/evidence guard** — `39833fbb3`.

## Verification

- Perl syntax and shell syntax checks passed.
- Synthetic controls passed for clean data, text and binary leaks, name boundaries, malformed/duplicate rows, merge-base bootstrap, PR-only baseline rejection, shrink-only updates, and the 64 KiB ledger boundary.
- The real tracked-tree guard passed against `origin/main`; regenerated merge-base exceptions matched the fixture byte-for-byte.
- `git diff --cached --check` passed before commit.

## Recovery Note

The executor disconnected with a service error after writing the implementation. Reconciliation found the three expected files but no commit or summary. During recovery, a cheap staged-tree scan exposed that literal sample values would make the guard flag its own implementation; the token is now read from the policy header and test values are composed dynamically. The corrected synthetic and real-tree checks passed before commit.

## Next Phase Readiness

Plan 02 is complete. Plan 03 can proceed with admin-eval Playwright storage-state reuse; Plan 04 owns CI wiring and the full exact-head validation.

---
*Phase: 267-ci-integrity-and-iteration-efficiency*
*Completed: 2026-11-20*
