# Phase 264: Admin Accessibility and Fixture Tool Safety - Discussion Log (Assumptions Mode)

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the analysis.

**Date:** 2026-11-18
**Phase:** 264-Admin Accessibility and Fixture Tool Safety
**Mode:** assumptions (autonomous)

---

## Admin Interaction Affordances

| Assumption | Confidence | Evidence |
|------------|------------|----------|
| Reuse existing focus-ring and control-edge tokens and selectors; keep CSS copies in parity. | Confident | `guides/reference/admin-ui-principles.md`, `guides/reference/admin-design-contract.md`, `guides/reference/admin-token-reference.md`, `priv/templates/sigra.install/admin/sigra_admin.css`, `test/sigra/install/asset_parity_test.exs` |

## Axe Incomplete Results

| Assumption | Confidence | Evidence |
|------------|------------|----------|
| Fix deterministic reachable causes where practical; machine-report remaining rule/target/reason details separately from violations and never count them as passes. | Likely | `test/example/priv/playwright/tests/admin-design.spec.ts`, `.planning/phases/261-tokens-type-logo-favicon-and-contrast/261-CONTEXT.md`, `.planning/ROADMAP.md` |

## Fixture Rebless CLI Safety

| Assumption | Confidence | Evidence |
|------------|------------|----------|
| `--help` and strict argument validation run before compile, temporary app setup, or file writes; preserve normal and `--check` modes. | Confident | `lib/mix/tasks/sigra.fixture.rebless_golden.ex` |

## Preflight and Rendered Evidence

| Assumption | Confidence | Evidence |
|------------|------------|----------|
| Run CSS/token/parity/CLI and focused contract checks before browser setup and full suites; save state/theme-specific renders without claiming unmeasured pixel parity. | Likely | `scripts/ci/admin-css-conformance.sh`, `scripts/ci/admin-token-completeness.sh`, `test/sigra/install/asset_parity_test.exs`, `.github/workflows/ci.yml`, `.planning/ROADMAP.md` |

## Corrections Made

No corrections — autonomous mode proceeded with the recommended repo-consistent assumptions.

## the agent's Discretion

Implementation details that stay within the existing selectors, tokens, argument contract, and evidence truth rules.

## Deferred Ideas

Broader CI runtime changes and unrelated todo matches remain outside this cleanup phase.

## Scope Amendment — 2026-11-20

The owner chose to expand the cleanup and test the 20 UI-SPEC backstops before milestone closeout. This approval authorizes focused state characterization and automated coverage; it does not authorize a broader admin redesign.

| Assumption | Confidence | Evidence |
|------------|------------|----------|
| Navigation and scope changes use existing shell-level route loading/error behavior; the real boundary risk is long organization text overflowing compact controls. | Likely | `test/example/lib/example_web/components/admin_shell.ex`, `test/example/priv/static/assets/js/app.js`, `priv/templates/sigra.install/admin/sigra_admin.css`, `test/example/lib/example/accounts/organization.ex` |
| The branding palette is fixed and complete, with validation failures surfaced through the existing alert; empty/loading/partial/long-label cases should be explicit N/A invariants unless implementation evidence contradicts this. | Confident | `lib/sigra/admin/live/branding_live.ex`, `lib/sigra/admin/components.ex`, `lib/sigra/branding/profile.ex`, `test/example/test/example_web/live/admin_branding_live_test.exs` |
| The command palette is local and synchronous; cover zero, one, and three results plus its organization-derived long label, and classify loading/error/partial states as N/A. | Confident | `test/example/priv/static/assets/js/app.js`, `priv/templates/sigra.install/admin/sigra_admin.css` |
| Cheap source/LiveView invariants should run before only the focused browser checks needed for observable keyboard and overflow behavior. | Confident | Phase 264 D-04 and existing Playwright readiness/geometry patterns |

### Scope Amendment — 2026-11-20: Long-Label Overflow CSS

The owner authorized amending D-01 for one assertion-driven CSS fix. The focused browser run measured document overflow at 4,466px on desktop and 4,917px on mobile with a 255-character organization label. Constrain and wrap only the existing scope summary/menu and command-palette option text; preserve full rendered/accessibility text and all selectors, routes, typography, tokens, theme behavior, and hierarchy. Synchronize the installer, example, and golden CSS copies and deliberately rebless the golden. The failed route-menu count and mobile click target are test assumptions to correct, not product changes.
