---
created: 2026-11-13T00:00:00.000Z
status: completed
title: Add a CI guard against personal names and home-directory paths in tracked files
area: ci
severity: major
resolves_phase: 267
source: v1.50 branch triage; extends the 2026-09-17 home-directory-paths todo
files:
  - .github/workflows/ci.yml
---

The repo is public. Planning receipts leaked home-directory paths and a personal name into thousands of tracked files; a text sanitisation pass landed on 2026-11-13 for markdown/tsv, but hash-bound JSON receipts and a few binary screenshots still contain them.

Add a shrink-only baseline guard (fail on any NEW occurrence of `Users directory: <name>/` or the maintainer's name in tracked text files; known JSON/PNG exceptions listed in a baseline file that may only shrink). Include a planted-failure test so the guard is shown red once. Also forbid committing one-use evidence ledgers over a size limit.

## Phase 267 completion — 2026-11-20

The tracked-tree privacy/evidence guard now checks for new home-directory paths and the approved personal-name token, uses a shrink-only exception baseline, and enforces the one-use evidence size boundary. Its positive/negative self-tests and real-tree scan pass. Syntax, the failure-direction self-test, and the base-aware scan run in `fast_checks` before longer CI ratchets. Required PR #384 CI passed at exact source `fd809fffe464ad21831e6b100b4ccaad74335a36`; its fast-check job completed in 69 seconds. The full local `MIX_ENV=test mix ci` also passed on the same source.
