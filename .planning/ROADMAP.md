# Roadmap: Sigra

## Milestones

- 🚧 **v1.53 Generated Auth Proof** — Phases 272–275. [Requirements](REQUIREMENTS.md)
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

## v1.53 — Generated Auth Proof

Phoenix adopters can see what the installer emits and rely on browser evidence for sign-in, recovery, invitations, and account security in a freshly installed host. The existing smoke installs with passkeys disabled and already covers login presentation, keyboard disclosure, theme/reflow, and axe. The generated confirmation journey already covers registration, code paste, retry and success feedback, and axe. [Project scope and baseline](PROJECT.md#current-milestone-v153-generated-auth-proof)

## Phases

- [x] **Phase 272: Generated Auth Inventory and Sign-In** - Reconcile the current install surface and verify sign-in with passkeys off and on. (completed 2026-11-22)
- [x] **Phase 273: Registration, Reactivation, and Reset Requests** - Verify how visitors create or recover an account and respond to rejection. (completed 2026-11-23)
- [x] **Phase 274: Confirmation, Reset Completion, and Invitations** - Verify host-issued token journeys and their recovery paths. (completed 2026-11-26)
- [ ] **Phase 275: Signed-In Security and Browser Evidence** - Verify account security controls and close accessibility and CI evidence across the new generated-host journeys.

## Phase Details

### Phase 272: Generated Auth Inventory and Sign-In

**Goal**: Adopters can trace the current generated auth surfaces to their evidence and use the sign-in choices their host enables.
**Depends on**: Nothing (first phase of v1.53)
**Requirements**: AUTHUI-01, AUTHUI-05
**Success Criteria** (what must be TRUE):

1. An adopter can look up every emitted auth screen, route, and supported configuration branch, follow the evidence that actually covers it, and see the remaining high-risk gaps. Each entry shows whether the proof comes from a generated-host browser run, a source or contract check, an example-app run, or an HTTP-only check.
2. In the fresh install with passkeys off, the visitor can reach the expected sign-in controls by keyboard. Existing login presentation, disclosure, theme/reflow, and axe checks continue to pass.
3. On a passkey-enabled install, a visitor can identify and try the primary action before entering credentials and reach the configured alternate sign-in methods from the untouched screen with pointer or keyboard. A cancelled or unavailable passkey attempt leaves a usable sign-in choice.
4. In both compositions, visible sign-in labels identify the right controls, and the IDs stay unique when alternate methods are revealed or dismissed.

**Plans**: 3/3 plans complete
- [x] 272-01-PLAN.md
- [x] 272-02-PLAN.md
- [x] 272-03-PLAN.md
**UI hint**: yes

### Phase 273: Registration, Reactivation, and Reset Requests

**Goal**: A visitor can start account creation or recovery from a fresh host and tell what happened and what to do next.
**Depends on**: Phase 272
**Requirements**: AUTHUI-06
**Success Criteria** (what must be TRUE):

1. A first-time visitor can find registration from sign-in, try the visible action before typing, correct an invalid submission, and submit valid details to reach the confirmation instructions.
2. A returning user in the deletion grace period can see the scheduled outcome and choose to keep the account or sign out. Keeping the account restores access with clear feedback, and a rejected action explains the next available step.
3. A visitor can find the reset request from sign-in, recover from invalid input, and see actionable next-step feedback after submitting. The response preserves the host's generic account-discovery behavior.

**Plans**: 3/3 plans complete
**Wave 1**
- [x] 273-01-PLAN.md — Prove registration and establish the generated public auth browser runner.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 273-02-PLAN.md — Prove reset requests with the generated host and local durable delivery.

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 273-03-PLAN.md — Prove reactivation and record the final browser matrix.
**UI hint**: yes

### Phase 274: Confirmation, Reset Completion, and Invitations

**Goal**: A visitor can use a valid host-issued token to finish the intended flow and recover when the credential fails.
**Depends on**: Phase 273
**Requirements**: AUTHUI-07
**Success Criteria** (what must be TRUE):

1. A new registrant can use the generated confirmation route and paste a host-issued code, see a rejection for an incorrect code, and retry to a clear success state. Existing confirmation registration, code-paste, feedback, and axe evidence continues to run.
2. A visitor can open a host-issued reset link, correct a rejected password submission, set a valid password, and sign in with it. An unusable link gives the visitor a way to request a fresh reset.
3. An invitee can open a host-issued invitation and follow the generated path appropriate to their account to join the intended organization. A signed-in account with a different email sees the account mismatch and a clear way to continue under the intended identity.
4. Invalid, expired, or mismatched tokens are rejected where applicable, with feedback that reflects the failure, preserves account privacy, and offers a usable next action.

**Plans**: 6/6 plans complete
**Wave 1**
- [x] 274-01-PLAN.md

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 274-02-PLAN.md
- [x] 274-03-PLAN.md

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 274-04-PLAN.md

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 274-05-PLAN.md

**Wave 5** *(blocked on Wave 4 completion)*
- [x] 274-06-PLAN.md
**UI hint**: yes

### Phase 275: Signed-In Security and Browser Evidence

**Goal**: Signed-in users can manage account security with clear results, and adopters can verify the milestone's generated-host journeys in the owned CI lane.
**Depends on**: Phase 274
**Requirements**: AUTHUI-08, PROOF-04, PROOF-05
**Success Criteria** (what must be TRUE):

1. A signed-in user can find and use account settings, see pending or completed changes, and recover from invalid input. Where a sensitive action requires recent sign-in, a stale session is prompted to reauthenticate and an unauthorized session cannot change account state.
2. A user can enroll or manage MFA, use backup codes, and add or remove a passkey in the supported configuration. The screen communicates the resulting security state and gives a path forward after a rejected action.
3. A user can identify the current session, revoke another session, and see the effect. The destructive-account control makes confirmation and the resulting deletion state clear, and authorization and required reauthentication are enforced.
4. With a keyboard, a user can perform the first obvious action on each newly covered surface and reach relevant errors and recovery controls. Browser checks verify accessible form relationships and unique DOM IDs, and targeted axe scans run after meaningful interaction on each surface.
5. The owned pull-request/push CI lane runs the retained and new generated-host auth browser specs, with evidence tied to the tested fresh install and configuration. Tests use deterministic host-issued tokens and a test mailbox, role-based selectors or stable hooks, and LiveView readiness without fixed sleeps.

**Plans**: 5/5 plans executed locally; Phase 275 remains halted pending source reconciliation and hosted PROOF-05 evidence
- [x] 275-01-PLAN.md
- [x] 275-02-PLAN.md
- [x] 275-03-PLAN.md
- [x] 275-04-PLAN.md
- [x] 275-05-PLAN.md

- [ ] [275-01](phases/275-signed-in-security-and-browser-evidence/275-01-PLAN.md) — Account settings, email delivery and password change
- [ ] [275-02](phases/275-signed-in-security-and-browser-evidence/275-02-PLAN.md) — Passwordless reauthentication and first password
- [ ] [275-03](phases/275-signed-in-security-and-browser-evidence/275-03-PLAN.md) — Session revocation and deletion scheduling
- [ ] [275-04](phases/275-signed-in-security-and-browser-evidence/275-04-PLAN.md) — MFA, backup codes and passkeys
- [ ] [275-05](phases/275-signed-in-security-and-browser-evidence/275-05-PLAN.md) — Browser ownership, generated parity and hosted evidence
**UI hint**: yes

## Verification and Scope

Reconcile generated routes, branch coverage, and Playwright ownership before long runs. Keep browser proof from the installed host traceable separately from example-app coverage. Rehearse each new journey with untouched inputs and the first visible action, then check its relevant error and recovery states. Limit product fixes to defects reproduced in covered generated-host flows. Add a Storybook case only when it helps review a covered state, and follow the existing milestone-end Storybook review. [UI review lessons](notes/2026-11-22-ui-review-lessons.md) · [Review method](METHODOLOGY.md#milestone-end-product-review)

Out of scope are broad auth restyling, localization, unrelated email-client rendering, live third-party identity-provider ceremonies, and CI architecture changes. [Requirements and exclusions](REQUIREMENTS.md#out-of-scope)

## Progress

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 272. Generated Auth Inventory and Sign-In | 3/3 | Complete    | 2026-11-22 |
| 273. Registration, Reactivation, and Reset Requests | 3/3 | Complete    | 2026-11-23 |
| 274. Confirmation, Reset Completion, and Invitations | 6/6 | Complete    | 2026-11-26 |
| 275. Signed-In Security and Browser Evidence | 5/5 | Halted pending reconciliation / PROOF-05 | - |

## Proposed next milestones

1. **v1.54 Operator Catalog and CI Simplification** — Expand the catalog in the order suggested by operator feedback. Review which Pattern and Area interactions need fixture-backed previews. Retire redundant legacy UI-process jobs after their coverage has a verified owner. [Storybook review findings](notes/2026-11-22-storybook-area-scenario-review.md) · [Legacy UI jobs follow-up](todos/pending/2026-11-13-cut-ui-process-machinery-on-main.md)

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

## Owner review

The Tasklane fixture catalog now opens without sign-in after the v1.52 review follow-up. [Local Storybook](http://127.0.0.1:4389/storybook/user_flows/support_investigation) · [Review record](milestones/v1.52-phases/271-focused-verification-and-owner-review/271-OWNER-REVIEW.json)
