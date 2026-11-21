---
created: 2026-11-13T00:00:00.000Z
status: completed
title: Verified canonical brand references in the admin guides and panel lenses
area: docs
severity: minor
source: Phase 259 BPOL-06
files:
  - guides/reference/admin-graphic-design-lens.md
  - guides/reference/admin-fractal-scorecard.md
  - scripts/panel/lenses.mjs
completed: 2026-11-20
---

The three live sources were confirmed current during Phase 268 and already use the canonical v2 brand references:

- `guides/reference/admin-graphic-design-lens.md`
- `guides/reference/admin-fractal-scorecard.md`
- `scripts/panel/lenses.mjs`

The cheap source check found references to both `brand/BRAND.md` and `brand/tokens.json` in all three files (3/3 for each). Focused assertions confirmed the Kiln light/dark values (`#C2410C` and `#F08A55`), Sigra-owned Instrument Sans and Red Hat Mono, and the Tasklane host-chrome Space Grotesk exception. A diff check confirmed these three sources were unchanged during verification.

Phase 268 did not retire or modify the pinned legacy `brandbook/` tree. Its retirement and any other consumers remain outside this completed record.

This record closes the stale claim that the three live references still point to the legacy brandbook.
