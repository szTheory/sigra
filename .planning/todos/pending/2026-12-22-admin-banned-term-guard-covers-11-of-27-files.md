---
created: "2026-12-22"
source: phase-277-code-review
severity: warning
resolves_phase: ""
---

# The banned-term guard covers 11 of 27 admin files and no generated template

## What

Phase 277's drift guard (`test/sigra/admin/glossary_test.exs`) scans **11** files through
`CopyScan.copy_segments(:admin, …)`. `lib/sigra/admin/**` holds **27** files, and the
generated admin templates are not scanned at all. `CopyScan.banned_terms(:admin)` also lacks
the two terms the guard newly enforces (`account`, `Suspended`), so the two enforcement paths
do not agree.

Also unenforced despite being documented bans: `log-in`, and plural `accounts`.
`CopyScan` additionally misses lowercase single-word literals outside `put_flash`/`dgettext`,
which is what makes an `account` guard leaky.

## Why it was not widened in Phase 277

The phase's plan scoped the guard to 11 files deliberately. Widening to 27 plus templates is a
scope decision with its own violation sweep — it will surface copy the glossary has never
ruled on, and each of those needs a ruling rather than a blanket fix.

## Fix

1. Run the scan over all 27 files and the generated admin templates; triage every new hit.
2. Add `account` and `Suspended` to `CopyScan.banned_terms(:admin)` so both enforcement paths
   agree.
3. Extend `CopyScan` to catch lowercase single-word literals outside the flash/gettext paths.
4. Enforce or un-document `log-in` and plural `accounts`.

## Related

- [[2026-12-22-rubric-uses-terms-the-glossary-bans]]

## Evidence

- `.planning/phases/277-authority-consolidation/277-REVIEW.md` — WR-05, IN-03, IN-05
