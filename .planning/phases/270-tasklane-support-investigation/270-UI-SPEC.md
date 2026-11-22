---
phase: "270"
slug: "tasklane-support-investigation"
status: approved
supplements: "../269-review-runtime-and-feasibility/269-UI-SPEC.md"
created: "2026-11-21"
---

# Phase 270 — UI Design Contract Supplement

This spec adds task and state contracts to the approved [Phase 269 visual fidelity contract](../269-review-runtime-and-feasibility/269-UI-SPEC.md). Keep the production UI, compiled theme, Storybook shell, assets, spacing, type, and colors unchanged; add no parallel UI system.

## Task-First Review

- Entry point is one platform admin investigating Alice in Acme. Keep the operator distinct from Alice and other people named in audit events.
- Ordinary path: filtered Users results → Alice’s production detail → per-user audit → Users breadcrumb back to the same filter, without impersonation.
- Use native Storybook navigation and stable links across the five review levels: **primitives** (search/filter, buttons, status marks), **control groups** (search/results, identity/status/actions, audit row or timeline), **screen areas** (results and identity/audit), **screens** (Users, detail, audit), and the **journey** (the ordinary investigation).
- Reuse one deterministic Tasklane fixture and production rendering. Use a production excerpt where a full detail/audit screen needs a larger seam; every excerpt includes a working link to the corresponding mounted screen for routing and actions.
- Keep identity, Acme membership, role, filters, and audit facts consistent across links. Use fixed times, correct Alice’s inverted example-event offsets, and state the displayed time basis without changing the product’s existing feed order or time semantics.

## Named Cases

- **Alice — ordinary investigation:** active account, platform-admin actor, Acme scope, relevant ordered audit facts, and return to the original search.
- **Dave — locked and unconfirmed:** show both true conditions with truthful production status labels.
- **Frank — scheduled deletion:** preserve the scheduled state and its production wording.
- **Zoe — empty detail:** a real user with no detail activity; keep distinct from a no-match search.
- **No match — filtered Users:** no records match the search; keep distinct from Zoe and from denied/unavailable access.
- **Morgan — organization boundary:** show the permitted organization route; on the global-admin route show the generic denial with restricted fields withheld.
- Name purposeful stress cases **Long identity**, **Sparse activity**, and **Dense results**; keep them repeatable and attached to the relevant production owner.

## State Clarity and Accessibility

- Status pills reflect source truth: `false` and `nil` conditions produce no pill; true conditions and valid timestamps produce the matching label. Verify both presence and absence on the real Users renderer. Never show contradictory status labels.
- Empty detail, no-match results, denied access, and unavailable content have distinct semantic headings and next-step copy; never disguise denial as empty data or expose restricted fields in a story, excerpt, or mounted denial.
- Keep visible text for status meaning, programmatic names for controls/links, semantic heading order, keyboard reachability, and Phase 269 focus behavior. Do not rely on color alone.

## Visual and Verification Contract

- Inherit Phase 269’s production CSS, public `--sg-*` tokens, Light/Dark/System behavior, native Storybook navigation, responsive layout, and typography/spacing. New spacing, type sizes/weights, colors, or component styling: **none**. The review link may use the shell’s inherited style.
- After the Storybook and LiveView ready signal, run the focused axe/naming check from Phase 269 against the journey and named cases; check case headings, search/filter controls, status labels, excerpt links, and keyboard focus.
- Confirm stable story links retain the same fixture facts, case distinctions, and original search context. Verify Alice’s audit time evidence and return through the mounted breadcrumb without impersonation.
- Verify Morgan’s permitted and denied routes in the mounted app; confirm the denied response is generic and contains no restricted fields. Reuse existing role-boundary evidence for unchanged auth paths.
