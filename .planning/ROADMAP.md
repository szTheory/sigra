# Roadmap: Sigra

## Milestones

- 🚧 **v1.54 Operator Catalog and CI Simplification** — Phases 276–279 (in progress). [Scope input](notes/2026-12-21-storybook-review-batch-3-feedback.md)
- ⚠️ **v1.53 Generated Auth Proof** — Phases 272–275 (closed 2026-12-21, `override_closeout`; PROOF-05 deferred to v1.54 Phase 276). [Roadmap archive](milestones/v1.53-ROADMAP.md) · [requirements](milestones/v1.53-REQUIREMENTS.md)
- ✅ **v1.52 Operator Storybook** — Phases 269–271 completed locally. [Approved scope](research/2026-11-21-v1.52-operator-storybook-proposal.md) · [Roadmap archive](milestones/v1.52-ROADMAP.md) · [Requirements](milestones/v1.52-REQUIREMENTS.md) · [Audit](milestones/v1.52-MILESTONE-AUDIT.md)
- ⚠️ **v1.51 BRAND-IDENTITY-ADOPTION** — Phases 259–268 (internal closeout 2026-11-21; audit `tech_debt`, 53/53 requirements, three TODOs acknowledged; PR #384 remains open and unmerged). [Roadmap archive](milestones/v1.51-ROADMAP.md) · [requirements](milestones/v1.51-REQUIREMENTS.md) · [audit](milestones/v1.51-MILESTONE-AUDIT.md)
- ⚠️ **v1.50 CI-SPEED-AND-RELIABILITY** — closed 2026-11-10 as a partial internal closeout (`override_closeout`); 4 requirements satisfied, 1 adjusted, 4 deferred; 2/8 phases verified. [Full closeout and roadmap](milestones/v1.50-ROADMAP.md) · [requirements](milestones/v1.50-REQUIREMENTS.md) · [audit](milestones/v1.50-MILESTONE-AUDIT.md)
- ⚠️ **v1.49 RELEASE-1.6.0** — Phases 246–251 (closed 2026-10-12 with one known failed readiness check; 8/9 requirements proved). [Full record](milestones/v1.49-ROADMAP.md)
- ⚠️ **v1.48 CLEAN-BASELINE** — Phases 236–245 (21/27 requirements satisfied, four partial, two unsatisfied). [Full roadmap](milestones/v1.48-ROADMAP.md) · [requirements](milestones/v1.48-REQUIREMENTS.md) · [audit](milestones/v1.48-MILESTONE-AUDIT.md)
- ⚠️ **v1.47 CI-EFFICIENCY** — Phases 230–235 (shipped 2026-09-15; `override_closeout`, 21/24 requirements; TEST-01/02 unsatisfied).
- ✅ **v1.46 ADOPTER-EXPERIENCE** — Phases 224–229 (shipped 2026-07-27; `override_closeout`, 15/15 requirements).
- ⚠️ **v1.45 RELEASE-CURRENCY** — Phases 221–223 (shipped 2026-07-11; `override_closeout`, Phase 223 deferred).
- ✅ **v1.44 ADMIN-UX-RATCHET** — Phases 216–220 (shipped 2026-07-10).
- ✅ **v1.43 STABILIZE** — Phases 213–215 (shipped 2026-07-03).
- ✅ **v1.42 ADMIN-DS-ELEVATION** — Phases 205–212 (shipped 2026-07-02).
- ✅ **v1.41 ADMIN-UX-ELEVATION** — Phases 199–204 (shipped 2026-06-27).
- ✅ **v1.40 CI-PERF** — Phases 193–198 (shipped 2026-06-21).
- ✅ **v1.39 DS-COHERENCE** — Phases 184–192 (shipped 2026-06-19).
- ✅ **v1.38 BRAND-V2** — Phases 178–183 (shipped 2026-06-13).
- ✅ **v1.37 AUTH-BRANDING-WHITELABEL** — Phases 173–177 (shipped 2026-06-07).
- ✅ **v1.36 ADMIN-BRAND-THEME-POLISH** — Phases 168–172 (shipped 2026-06-06).
- ✅ **v1.35 BRAND-SYSTEM-PRESSURE-TEST** — Phases 161–167 (shipped 2026-06-05).
- ✅ **v1.34 ADMIN-UI-COHERENCE** — Phases 154–160 (shipped 2026-06-05).
- ✅ **v1.33 POST-1.0-MAINTENANCE-AND-STRATEGIC-BETS** — Phases 150–153 (shipped 2026-06-02).

## v1.54 — Operator Catalog and CI Simplification

The catalog, the admin shell, and the product vocabulary should agree with one source of truth, and the close-out audit should stop reporting stale duplicates. This milestone carries the owner's live Storybook review: eleven concrete corrections, a domain-language and flows authority that the catalog derives from, the shell features those corrections depend on, and the reconciliation that v1.53 left open. Scope input: [batch 3 review feedback and grill outcomes](notes/2026-12-21-storybook-review-batch-3-feedback.md).

## Phases

- [ ] **Phase 276: Reconcile and Close the Proof Gap** - Triage the mixed source tree into a scoped remote ref, run PROOF-05, and remove the stale duplicate archived phase directories that make the close-out audit report resolved items as open.
- [ ] **Phase 277: Authority Consolidation** - Make `admin-glossary.md` the domain-language source of truth and the persona JTBD rubric the source of truth for jobs and flows; collapse the three-way flow duplication and make the catalog derive from them.
- [ ] **Phase 278: Admin Shell Correctness** - Install the theme hook that makes the Light/Dark/System switch work in generated hosts, add the UTC/local timestamp preference, unify the timestamp formatters behind one function, and make copy-to-clipboard consistent app-wide.
- [ ] **Phase 279: Catalog and Table Corrections** - Apply the eleven review items: Outcome column, Users action column, redundant organization counts, the nested Sessions card, audit filter hierarchy, the audit-to-sessions path, the flow copy, and revoke terminology.

## Phase Details

Phase detail is authored per phase at plan time. The settled decisions each phase implements are recorded in the [scope input note](notes/2026-12-21-storybook-review-batch-3-feedback.md#grill-outcomes-2026-12-21--resolved-decisions).

## Verification and Scope

Fix the source of truth first, then sweep every surface that is now inconsistent. Every vocabulary or flow correction updates `guides/reference/admin-glossary.md` or `guides/reference/admin-persona-jtbd-rubric.md` in the same change, so the authorities compound in accuracy instead of drifting per screen. Browser and Storybook contract coverage carries the review: catalog previews default to UTC and the local-time rendering is proven by automated checks rather than manual flipping.

Out of scope are the suspicious-login reporting feature (its own milestone: it needs a new record type, email actions, and an operator queue in the backend), broad auth restyling, localization, and CI architecture changes.

## Progress

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 276. Reconcile and Close the Proof Gap | 0/0 | Not started | - |
| 277. Authority Consolidation | 0/0 | Not started | - |
| 278. Admin Shell Correctness | 0/0 | Not started | - |
| 279. Catalog and Table Corrections | 0/0 | Not started | - |

## v1.53 — Generated Auth Proof (closed)

<details>
<summary>⚠️ v1.53 Generated Auth Proof — closed 2026-12-21 (`override_closeout`); PROOF-05 deferred</summary>

Three of four phases were verified. Phase 275 executed all five plans but halted on source reconciliation and the hosted PROOF-05 lane, so the milestone closed with one known gap: generated-host auth browser specs are not yet proven in the owned pull-request/push CI lane. That gap and the branch reconciliation it depends on are Phase 276 of v1.54.

- [x] Phase 272: Generated Auth Inventory and Sign-In — completed 2026-11-22
- [x] Phase 273: Registration, Reactivation, and Reset Requests — completed 2026-11-23
- [x] Phase 274: Confirmation, Reset Completion, and Invitations — completed 2026-11-26
- [ ] Phase 275: Signed-In Security and Browser Evidence — 5/5 plans executed, halted pending reconciliation / PROOF-05

Full plans, summaries, verification, review, and validation artifacts are in [`milestones/v1.53-phases/`](milestones/v1.53-phases/).

</details>

## Previous Milestone

<details>
<summary>⚠️ v1.51 BRAND-IDENTITY-ADOPTION — closed 2026-11-21 (`override_closeout`)</summary>

All ten phases are complete and verified. The audit remains `tech_debt`; three current TODOs were acknowledged, and nine historical phase-deferred notes remain recorded. The closeout does not merge PR #384, publish a package, or create a tag.

- [x] Phase 259: Compatibility Policy, Pinned Source and Copy Contract — completed 2026-11-15
- [x] Phase 260: Deterministic Output, Before Catalog and PNG Park — completed 2026-11-15
- [x] Phase 261: Tokens, Type, Logo, Favicon and Contrast — completed 2026-11-16
- [x] Phase 262: Words and Layout — completed 2026-11-21
- [x] Phase 263: Public Surfaces and Release Narrative — completed 2026-11-21
- [x] Phase 264: Admin Accessibility and Fixture Tool Safety — completed 2026-11-20
- [x] Phase 265: Equalize Locked-Account Sign-In Verification Work — completed 2026-11-20
- [x] Phase 266: Queued Recovery Requests and Delivery — completed 2026-11-20
- [x] Phase 267: CI Integrity and Iteration Efficiency — completed 2026-11-20
- [x] Phase 268: Close Stale Brand References and Copy Scanner Gaps — completed 2026-11-21

Full plans, summaries, verification, review, and validation artifacts are in [`milestones/v1.51-phases/`](milestones/v1.51-phases/).

</details>

v1.51 hosted delivery and PR #384 reconciliation remain a separate source and review task. The v1.52 local baseline and any hosted evidence have distinct provenance. [Activation record](research/2026-11-21-v1.52-operator-storybook-proposal.md#starting-source-and-handoff)

## Owner review

The Tasklane fixture catalog now opens without sign-in after the v1.52 review follow-up. [Local Storybook](http://127.0.0.1:4389/storybook/user_flows/support_investigation) · [Review record](milestones/v1.52-phases/271-focused-verification-and-owner-review/271-OWNER-REVIEW.json)
