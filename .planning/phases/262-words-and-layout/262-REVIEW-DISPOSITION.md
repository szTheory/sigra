---
phase: 262
review: 262-REVIEW.md
titles: json
findings:
  - id: CR-01
    severity: critical
    disposition: fixed
    title: "Finalized deleted accounts are marked Active"
  - id: WR-01
    severity: warning
    disposition: fixed
    title: "Expired lockout records are presented as currently locked"
open: 0
total: 2
recorded: 2026-11-21T12:50:33.211Z
---

# Phase 262: Code Review Disposition

| Finding | Severity | Disposition | Source |
|---------|----------|-------------|--------|
| CR-01 | critical | fixed | Finalized soft-deleted accounts now use the explicit `:deleted` state and “Deleted” label; regression coverage is in `components_test.exs` and the user-detail LiveView test. Fix commit `97d1080e1`; full required CI passed on PR head `582e28a62` in run `44352882050`. (not in the current review) |
| WR-01 | warning | fixed | Plan 262-15 now derives active lock status from `Sigra.Lockout`'s configured threshold, duration, and captured `now` across the Users list, detail, and sessions. Fixed-time tests cover expiry. Implementation commit `ace99fa4f`. (not in the current review) |

Dispositions: `open` (recorded, not yet triaged), `fixed`, `skipped`, `deferred`.
Set `deferred` by hand and put the reason in the Source cell; both are preserved. A `|` in the reason is kept as prose and escaped on the next run.
Re-running the gate keeps every row it can. A row the current review no longer reports is kept and its Source cell flagged, so a finding does not leave this record silently. ONE exception: when a finding id is REUSED by a different finding, the earlier decision cannot keep a row — the id is taken — and it is dropped. A RECORDED decision (anything but `open`) is named on the console when that happens; a row still at `open` is replaced silently, because `open` records no decision to lose.
