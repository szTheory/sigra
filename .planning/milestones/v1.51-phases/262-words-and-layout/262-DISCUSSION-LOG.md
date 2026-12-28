# Phase 262: Words and Layout - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log records the autonomous selections and their basis.

**Date:** 2026-11-16
**Phase:** 262-Words-and-Layout
**Areas discussed:** 4a operator support path, 4b remaining admin surfaces, 4c generated authentication and email, acceptance gates and delivery

---

This discussion ran under the user's autonomous milestone request. The recommended roadmap/brand-book defaults were selected without prompting, and no new owner decision was inferred.

## 4a — Operator support path

| Option | Description | Selected |
|--------|-------------|----------|
| Status presentation | One text-bearing status_mark per user, using existing fields and roadmap precedence | ✓ |
| Time display | Include the stored timestamp's timezone on the same line, deterministically | ✓ |
| Status implementation | Replace sg-status-pill everywhere | |
| UI state coverage | Add a Suspended runtime state even when the model cannot produce it | |

**Autonomous selection:** The first two options follow BOPS-02/03 and the roadmap. Keep sg-status-pill for its established uses and do not invent impossible states.

## 4b — Remaining admin surfaces

| Option | Description | Selected |
|--------|-------------|----------|
| Page structure | Reuse documented sg-* page archetypes and tokens | ✓ |
| Work order | Per-user audit first, then remaining screens | ✓ |
| Styling | Add selected-row/current-tab rules using additive Phase 261 tokens | ✓ |
| Styling alternative | Introduce a parallel utility or component system | |

**Autonomous selection:** Use the current admin design contract, preserve Light/Dark/System, and update the catalog per changed page.

## 4c — Generated authentication and email

| Option | Description | Selected |
|--------|-------------|----------|
| Copy | Apply the Sign in rename table and preserve frozen route/helper/function names and tier-1 strings | ✓ |
| Host identity | Neutral sigra-auth-* classes and no Sigra identity on host-user screens/email | ✓ |
| Passkey default | Resolve product name for new installs only | ✓ |
| Runtime map | Add a runtime copy map for inventory strings | |

**Autonomous selection:** Follow BAUTH-01–07; maintain the shrink-only inventory and exact msgids.

## Acceptance gates and delivery

| Option | Description | Selected |
|--------|-------------|----------|
| Slice gating | Complete and pass 4a hard gate before 4b/4c | ✓ |
| PR structure | Three ordered, separately reviewable PRs, each requiring owner approval | ✓ |
| Golden fixture | At most one golden rebless in the phase | ✓ |
| Delivery alternative | Combine 4a/4b/4c into one PR | |

**Autonomous selection:** Follow ROADMAP.md and the user's explicit merge approvals only for the PRs already named and approved.

## the agent's Discretion

Exact copy variants within the brand book and rename table; narrow implementation choices for status precedence from existing fields; responsive spacing and focus treatment within the documented design system; and the smallest deterministic test set that proves each required gate.

## Deferred Ideas

The generated reset-request route/mount defect, separate connected-LiveView GET-form race, and account-enumeration/passkey-oracle findings remain deferred as recorded in 262-CONTEXT.md. The todo matcher produced many unrelated candidates through generic keyword overlap; only the directly relevant UI and compatibility items were folded.
