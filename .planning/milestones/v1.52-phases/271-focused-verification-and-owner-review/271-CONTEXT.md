# Phase 271: Focused Verification and Owner Review - Context

**Gathered:** 2026-11-21
**Status:** Ready for planning after Phase 270 verification

<domain>
## Phase Boundary

Verify the exact integrated local v1.52 Tasklane catalog and open the reviewed ordinary journey in the owner’s browser. This phase closes REVIEW-01 and REVIEW-02 after Phase 270 is verified.

</domain>

<decisions>
## Implementation Decisions

- **D-01:** Reconcile the measured Phase 269 and Phase 270 checks against the exact reviewed source, lock and runtime. Rerun the focused checks affected by changed product or test paths, and refresh the stale earlier OpenGSD report against the new evidence. Keep runner-equivalent and hosted evidence distinct. Use the existing example, root inventory/install boundaries and cheap gates before longer tests.
- **D-02:** Use the proven background, opt-in, loopback Tasklane launch with its task-owned seeded data. Verify identity, loaded assets and the ordinary journey in a fresh browser context. Open the same journey on the owner’s visible browser at milestone closeout, leave it open, and provide direct links to the most useful named cases.
- **D-03:** Record a short reproducible handoff with source, launcher, owned resources, key cases and evidence. Record owner feedback by story, case, theme, viewport and source as it arrives. The milestone end uses the existing archive, approval and product-review rules.

</decisions>

<code_context>
## Existing Code Insights

- Phase 269 supplies the opt-in route, dependency, preview and guard evidence. Phase 270 supplies the real Tasklane catalog, mounted scope and named-case checks. Preserve both records and reconcile only the affected source.
- The existing local runtime and scoped test DB are listed in `270-02-EVIDENCE.json`. See the [standing review procedure](../../METHODOLOGY.md#milestone-end-product-review) and [approved brief](../../research/2026-11-21-v1.52-operator-storybook-proposal.md#evidence-that-earns-its-cost).

</code_context>

<specifics>
## Specific Ideas

Start owner review at `/admin/storybook/support_investigation`; make direct links available to the Users, detail, audit and the meaningful alternatives. The browser should already be on the ordinary journey when the milestone handoff is delivered.

</specifics>
