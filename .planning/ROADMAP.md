# Roadmap: Sigra

## Milestones

- 🚧 **v1.52 Operator Storybook** — Phases 269–271. [Approved scope](research/2026-11-21-v1.52-operator-storybook-proposal.md) · [requirements](REQUIREMENTS.md)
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

## Proposed next milestones

1. **v1.53 Generated Auth Proof** — Refresh the browser coverage inventory against current generated output and close the highest-value remaining install-and-use gaps in a fresh host, including behavior and accessibility. Carry cases into Storybook when they improve review. [Generated-auth coverage follow-up](todos/pending/2026-07-28-w3-generated-auth-runtime-coverage-is-login-only.md)
2. **v1.54 Operator Catalog and CI Simplification** — Expand the catalog in the order suggested by operator feedback. Retire redundant legacy UI-process jobs after their coverage has a verified owner. [Legacy UI jobs follow-up](todos/pending/2026-11-13-cut-ui-process-machinery-on-main.md)

The [rolling roadmap](MILESTONE-ARC.md#rolling-roadmap) records sequencing, dependencies, and later choices for these proposals.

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

## v1.52 — Operator Storybook

The owner can review one complete Tasklane support investigation in a loopback, development-only Phoenix Storybook. The catalog uses Sigra's production UI, with links into the mounted example for routing, permissions, and actions.

## Phases

- [x] **Phase 269: Review Runtime and Feasibility** - Prove the isolated review launch and a full branded Users preview. (completed 2026-11-21)
- [x] **Phase 270: Tasklane Support Investigation** - Connect the production specimens and named cases to the mounted investigation. (completed 2026-11-21)
- [x] **Phase 271: Focused Verification and Owner Review** - Verify the integrated candidate and open the seeded review at milestone closeout. (completed 2026-11-21)

## Phase Details

### Phase 269: Review Runtime and Feasibility

**Goal**: An example reviewer can opt into a local Storybook, see a faithful, branded Users screen and follow a working link into the mounted task.
**Depends on**: The integrated local v1.51 closeout baseline (first v1.52 phase).
**Requirements**: STORY-01, STORY-02, STORY-03
**Success Criteria** (what must be TRUE):

1. The opt-in, loopback-only development launch opens from a stable URL with deterministic example data, a real production primitive, a full production Users screen and a working link into the mounted app.
2. The build record identifies the exact source and resolved example dependency tree, with observed native compilation, cold and warm setup, and asset costs.
3. The example's admin access boundary applies to both HTTP and connected preview. With review disabled, including the Docker bind mode, catalog routes, assets and live connection are unavailable. The production example, library package and a fresh generated host work with the Storybook dependency absent.
4. In a browser, the full Users specimen loads the shipped `sg-*` admin CSS, public `--sg-*` tokens, and Kiln fonts and marks. Light, Dark and System behave as in the product, keyboard focus is visible, and the screen reflows at narrow widths. The Storybook shell uses its native styling.

**Plans**: 2
**UI hint**: yes

- [x] 269-01-PLAN.md — Prove the dependency, guarded route, production Users renderer and mounted link.
- [x] 269-02-PLAN.md — Verify brand fidelity, enabled and disabled access, and adopter isolation.

**Cut line**: Stop before Phase 270 and record the concrete restriction for review if dependency compatibility, route isolation, or preview fidelity would require changing Sigra's public support contract or duplicating a screen. Stop at the same point if small example-owned wiring cannot preserve the HTTP and connected admin boundary, or if the spike cannot show a full production Users screen with usable mounted links.

### Phase 270: Tasklane Support Investigation

**Goal**: A platform-admin reviewer can follow the complete Tasklane support case and inspect the production controls and states that explain each step.
**Depends on**: Phase 269
**Requirements**: TASK-01, TASK-02, TASK-03
**Success Criteria** (what must be TRUE):

1. From the catalog's ordinary investigation, the reviewer can follow filtered Users, detail, per-user audit and the return to the same search. Stable links lead to the production primitives, control groups, screen areas, screens and named cases. Each specimen renders a production component or supported excerpt, and direct mounted links support routing and actions.
2. Alice's path presents consistent identities, role and organization, with chronologically consistent audit facts and a known display time source. Repeatable, fixed-time alternatives show Dave locked and unconfirmed, Frank scheduled for deletion, Zoe's empty detail, and a separate no-match search. Targeted stress cases expose wrapping and sparse or populated layouts.
3. In the mounted example, the platform admin follows the per-user audit's Users breadcrumb back to the original filter without impersonation. Morgan reaches the permitted organization as its org admin and receives a generic denial with restricted fields withheld at the global admin route.

**Plans**: 2
**UI hint**: yes

- [x] 270-01-PLAN.md — Verify mounted audit return, accurate status pills, and Morgan’s scope.
- [x] 270-02-PLAN.md — Connect the production Storybook journey and named cases.

### Phase 271: Focused Verification and Owner Review

**Goal**: The owner can review the verified, seeded Tasklane catalog from the exact integrated candidate and give feedback tied to a reproducible case.
**Depends on**: Phase 270
**Requirements**: REVIEW-01, REVIEW-02
**Success Criteria** (what must be TRUE):

1. Focused automated evidence confirms fixture relationships, current CSS and loaded browser assets, keyboard and accessibility basics, and the review environment and mounted behavior boundaries. Existing login, golden-install and product checks retain their coverage and ownership.
2. The closeout names the exact integrated candidate and reports local verification and any hosted verification against their respective source revisions.
3. A repeatable background launcher leaves the verified seeded catalog running on loopback. At milestone closeout the ordinary investigation is open in the owner's browser, with verified direct links to the journey and key alternatives. Subsequent feedback is recorded by story, case, viewport, theme and source. [Milestone-end product review](METHODOLOGY.md#milestone-end-product-review)

**Plans**: 1
**UI hint**: yes

- [x] 271-01-PLAN.md — Verify the integrated candidate and open the seeded owner review.

## Progress

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 269. Review Runtime and Feasibility | 2/2 | Complete    | 2026-11-21 |
| 270. Tasklane Support Investigation | 2/2 | Complete    | 2026-11-21 |
| 271. Focused Verification and Owner Review | 1/1 | Complete    | 2026-11-21 |
