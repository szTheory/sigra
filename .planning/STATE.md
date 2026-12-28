---
gsd_state_version: "1.0"
milestone: v1.54
milestone_name: Operator Catalog and Authority
current_phase: 278
current_phase_name: Admin Shell Correctness
status: executing
stopped_at: "Phase 278 verified passed (30/30) at 43df51cec; Phase 279 Catalog and Table Corrections is the next phase and has no plan yet."
last_updated: "2026-12-28T21:30:00.000Z"
last_activity: 2026-12-28
last_activity_desc: Phase 278 verified passed 30/30 on hosted run 52382400305 at 43df51cec
state_head: 43df51cec6c2e74537cf773f3a39ac8ae255bf8e
progress:
  total_phases: 4
  completed_phases: 3
  total_plans: 21
  completed_plans: 21
  percent: 75
---

# Project State

## Project Reference

See: .planning/PROJECT.md (updated 2026-12-21)

**Core value:** Authentication that works out of the box with a clear path for Phoenix adopters.
**Current focus:** Phase 279 — Catalog and Table Corrections

## Current Position

Phase: 279 (Catalog and Table Corrections) — READY TO PLAN
Plan: 0 of 0 complete
Status: Phase 278 verified passed 30/30; Phase 279 has no plan yet
Last activity: 2026-12-28 - Completed quick task 261228-l8j: Three CI defects (verify_only dispatch, fast_checks runs every guard, recapture declares its delta in-commit)


## v1.54 Planning Context

- Scope input is the owner's live Storybook review and its grill outcomes: [batch 3 feedback](notes/2026-12-21-storybook-review-batch-3-feedback.md). Eleven concrete corrections, two authority documents, the shell features those corrections depend on, and the reconciliation v1.53 left open.
- Phase 276 carries two things v1.53 could not close: PROOF-05 (generated-host auth browser specs in the owned pull-request/push CI lane) and the triage of the mixed source tree into a scoped remote ref. The branch `reconcile/v1.52-v1.53-local` holds the work; the available route would publish roughly 667 commits.
- Phase 276 also removes the stale duplicate archived phase directories (`259-…`, `260-….1`, `261-…`) that make the close-out audit report resolved items as open.
- `guides/reference/admin-glossary.md` owns domain language and `guides/reference/admin-persona-jtbd-rubric.md` owns jobs and flows. Every vocabulary or flow correction updates one of them in the same change, then sweeps the surfaces that are now inconsistent.
- Suspicious-login reporting is deliberately out of scope: it needs a new record type, email actions, and an operator queue in the backend, so it gets its own milestone.


## Deferred Requirements

| Requirement | Status | Closeout decision |
|---|---|---|
| CISPEED-01 | Deferred/open | No successful comparable pairs; median is null. |
| CISPEED-02 | Deferred/open | No valid population; p95 and runner cost are unproved. |
| CIREL-01 | Deferred/open | Selected registration failure was not reproduced. |
| CIDX-02 | Deferred/open | Current diagnostics source lacks matching main/hosted proof. |
| CIMEAS-01 | Adjusted | Accept the dated 2026-10-12 baseline; defer a fresh snapshot. |

## Deferred Items

Items acknowledged by the production audit writer at prior closeouts and at v1.51. Acknowledgment suppresses the audit until an item changes; it does not resolve the underlying work. At v1.51 close, three records were newly acknowledged and 96 were already acknowledged by earlier closes.

| Category | Item | Status | Deferred At | Milestone |
|---|---|---|---|---|
| debug_sessions | `253-r2-native-controls-all-fail` | diagnosed | 2026-11-10 | v1.50 |
| debug_sessions | `phase253-registration-timeout` | verifying | 2026-11-10 | v1.50 |
| debug_sessions | `phase256-prep-readiness` | investigating | 2026-11-10 | v1.50 |
| debug_sessions | `phase256-source-lineage` | resolved_offline | 2026-11-10 | v1.50 |
| quick_tasks | `260923-uqh-add-deterministic-offline-regression-cov` | missing | 2026-11-10 | v1.50 |
| todos | `2026-09-15-admin-eval-render-isolated-red-has-no-consumer.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-15-composite-action-outside-supply-chain-guards.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-15-gate-05-ledger-scope-and-manifest-contradiction.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-15-generated-confirm-routes-unreachable-both-session-states.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-15-get-form-in-liveview-race-on-users-index-and-user-audit.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-15-honest-skip-parity-guard-does-not-exist.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-15-p12-evidence-guard-is-pinned-to-phase-230.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-15-test-01-02-timing-machinery-orphaned.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-16-dep-off-restore-leaves-threadline-forwarder-a-noop-until-forced-recompile.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-16-docs-index-goes-stale-on-every-version-bump.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-16-installer-template-ships-a-dead-planning-link-to-every-adopter.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-16-phase-239-sc5-names-a-comment-marker-that-does-not-exist.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-16-phase-241-ratchet-baseline-scans-lib-only-but-guides-render-on-hexdocs-too.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-16-repo-03-requirement-text-still-asserts-the-stash-push-that-d-09-abandoned.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-16-upgrade-guide-link-removal-was-lossy-where-a-lossless-fix-existed.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-16-upgrade-test-never-runs-anywhere-wrong-mix-task-name.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-16-walkthrough-excerpt-diverges-from-the-template-it-quotes.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-17-home-directory-paths-are-already-public-in-ten-committed-planning-files.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-17-p19-bypass-actors-literal-is-constructed-at-runtime-to-route-around-its-own-grep-gate.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-17-p19-known-bad-fixture-short-circuits-before-its-second-declared-violation.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-17-tag-ruleset-drift-observer-has-never-run-and-has-two-latent-defects.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-19-example-playwright-smoke-manifest-step-gate-inaccuracy.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-25-fut-02-dependabot-groups-policy.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-09-25-fut-04-launch-pack-contract-caller.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-10-01-investigate-node-git-stdin-stall.md` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-10-28-fix-org-config-test-async-capture-log-race.md` | acknowledged | 2026-11-10 | v1.50 |
| seeds | `SEED-261023-9t1` | dormant | 2026-11-10 | v1.50 |
| seeds | `SEED-261023-opm` | dormant | 2026-11-10 | v1.50 |
| uat_gaps | `253/253-UAT.md` | acknowledged | 2026-11-10 | v1.50 |
| verification_gaps | `253/253-VERIFICATION.md` | gaps_found | 2026-11-10 | v1.50 |
| verification_gaps | `245/245-VERIFICATION.md` | gaps_found | 2026-11-10 | v1.50 |
| deferred_items | `252/d4e1f1c5e5f3` | acknowledged | 2026-11-10 | v1.50 |
| deferred_items | `252/3b881400f79b` | acknowledged | 2026-11-10 | v1.50 |
| deferred_items | `252/2a488b4a872d` | acknowledged | 2026-11-10 | v1.50 |
| deferred_items | `255.1/fd966a49e076` | acknowledged | 2026-11-10 | v1.50 |
| deferred_items | `240/8b4e48b719b8` | acknowledged | 2026-11-10 | v1.50 |
| deferred_items | `244/534052033cf9` | acknowledged | 2026-11-10 | v1.50 |
| todos | `2026-11-13-cut-ui-process-machinery-on-main.md` | (presence-only) | 2026-11-21 | v1.51 |
| todos | `2026-11-13-decide-shared-cache-writer-363.md` | (presence-only) | 2026-11-21 | v1.51 |
| todos | `2026-11-14-brand-harness-review-deferred-findings.md` | (presence-only) | 2026-11-21 | v1.51 |
| seeds | `SEED-261125-dnc` | dormant | 2026-12-21 | v1.53 |
| quick_tasks | `261127-ktz-fix-the-serious-color-contrast-violation` | halted | 2026-12-21 | v1.53 |
| verification_gaps | `261/261-VERIFICATION.md` | human_needed | 2026-12-21 | v1.53 |
| todos | `2026-11-13-example-agents-md-retired-brand-pointer.md` | (presence-only) | 2026-12-21 | v1.53 |
| todos | `2026-11-13-lib-moduledoc-enumeration-overclaims.md` | (presence-only) | 2026-12-21 | v1.53 |
| todos | `2026-11-13-lockout-and-rate-limit-enumeration-channels.md` | (presence-only) | 2026-12-21 | v1.53 |
| todos | `2026-11-13-residual-brandbook-pointers.md` | (presence-only) | 2026-12-21 | v1.53 |
| todos | `2026-11-14-generated-reset-request-page-mount-and-user-struct-call.md` | (presence-only) | 2026-12-21 | v1.53 |
| todos | `2026-11-18-resolve-ecto-plug-advisory-locks.md` | (presence-only) | 2026-12-21 | v1.53 |
| todos | `2026-11-18-review-cloak-crypto-advisories.md` | (presence-only) | 2026-12-21 | v1.53 |
| deferred_items | `272/deferred-items.md` | acknowledged | 2026-12-21 | v1.53 |
| deferred_items | `273/deferred-items.md` | acknowledged | 2026-12-21 | v1.53 |
| deferred_items | `275/deferred-items.md` | acknowledged | 2026-12-21 | v1.53 |

**Reconciled at v1.54 Phase 276.** The 11 items left unacknowledged at v1.53 close (5 deferred items under phase 259, 5 under phase 261, and the `261-VERIFICATION.md` verification gap) resolved without an acknowledgment call, because the three duplicate archived directories were removed and the scanner now reads the maintained originals, which already record a resolved status and a passed verification.

## Durable Evidence

- Approved partial-closeout proposal: `.planning/recovery/opengsd-health-20261106/phase253-milestone-rescope-20261110-01/RESCOPE-PROPOSAL.md` (SHA-256 `f2b29ccbae3b8c89f0e5b55942f076e154944986bf8e81aff3fb0c1ecbfc3700`).
- User decision receipt: `.planning/recovery/opengsd-health-20261106/phase253-milestone-rescope-20261110-01/RESCOPE-DECISION-01.json` (SHA-256 `b9d5e34fa7af98323051a7fa9964ccaf4fe0c9419ac9ee09293bbee27d2e43b8`).
- Final audit: `.planning/milestones/v1.50-MILESTONE-AUDIT.md`; requirements: `.planning/milestones/v1.50-REQUIREMENTS.md`; full roadmap: `.planning/milestones/v1.50-ROADMAP.md`.
- v1.51 closeout: `.planning/milestones/v1.51-MILESTONE-AUDIT.md`, `.planning/milestones/v1.51-REQUIREMENTS.md`, `.planning/milestones/v1.51-ROADMAP.md`, and `.planning/milestones/v1.51-phases/`. The audit remains `tech_debt`; the three newly acknowledged TODOs are listed above.
- PR #384 is still open/unmerged; its green CI was on `b2af88bdb962197b8b274399355bc86284068300`. Local follow-up `e61220bdd` is not on that PR head. No tag or release was created.
- Phase trees: `.planning/milestones/v1.50-phases/`; exact recovery archive and status manifest: `.planning/recovery/opengsd-health-20261106/phase253-milestone-rescope-20261110-01/write-ahead/phase-archive-01/`.
- Newly acknowledged item ledger: `.planning/recovery/opengsd-health-20261106/phase253-milestone-closeout-20261110-01/write-ahead/reconcile-06/ACKNOWLEDGMENT-LEDGER.json`.
- Cross-phase integration audit: `.planning/execution/v1.50-audit/INTEGRATION.md` (17/17 connections wired; performance flow has no passing sample).
- Final route write-ahead copy: `.planning/recovery/opengsd-health-20261106/phase253-milestone-rescope-20261110-01/write-ahead/reconcile-08/PRESERVATION.json`.

## Session Continuity

Last session: 2026-12-28T21:30:00.000Z
Stopped at: Phase 278 verified passed 30/30 at 43df51cec. Phase 279 Catalog and Table Corrections is next and has no plan.
Resume file: none — the Phase 278 pause checkpoint and both 278 handoffs were consumed on 2026-12-28.

## Accumulated Context

- Current Plan: 12
- Total Plans in Phase: 13

### Roadmap Evolution

- Phase 264 added after the milestone audit, with owner direction to close the remaining admin keyboard/control and fixture-tool safety gaps before milestone closeout.
- Phase 265 added after the audit surfaced a deterministic locked-sign-in work difference; the owner directed continued gap closure rather than silent debt acceptance.
- Phase 266 added for the remaining reset and magic-link account-specific request work; the owner selected durable dispatch with no synchronous fallback when dispatch is unavailable.
- Phase 267 added to correct upgrade-test discovery, guard public tracked files against private names/home paths and oversized one-use evidence, and reduce admin-eval registration without reducing test coverage.


### Quick Tasks Completed

| # | Description | Date | Commit | Directory |
|---|-------------|------|--------|-----------|
| 261115-nnd | Add GSD Workflow Preferences (standing discuss/verify boilerplates) to CLAUDE.md, with a CI efficiency sweep pointer in MAINTAINING.md | 2026-11-15 | 4dd223ffc | [261115-nnd-add-gsd-workflow-preferences-section-to-](./quick/261115-nnd-add-gsd-workflow-preferences-section-to-/) |
| 2 | Corrected stale admin guidance for the Phase 261 token and logo migration | 2026-11-21 | 48afe7d3f | — |
| 261127-ktz | Diagnose the restored-settings contrast report | 2026-11-27 | 429f1923e | [261127-ktz-fix-the-serious-color-contrast-violation](./quick/261127-ktz-fix-the-serious-color-contrast-violation/) |
| 261220-ith | Resume the v1.52 Storybook operator review: restore CI-native PNGs, land in-flight admin/storybook work, build the Suspected Compromise flow | 2026-12-20 | 588986cc1 | [261220-ith-resume-the-v1-52-storybook-operator-revi](./quick/261220-ith-resume-the-v1-52-storybook-operator-revi/) |
| 261220-nc4 | Storybook copy sweep: replace maintainer-facing machine slop with product copy and record the reviewer-copy rule | 2026-12-20 | cf7999946 | [261220-nc4-storybook-copy-sweep-remove-maintainer-f](./quick/261220-nc4-storybook-copy-sweep-remove-maintainer-f/) |
| 261220-p8i | Storybook review batch 2: story coherence, date nowrap, audit filter restyle, flow anchors, header stripe, impersonation badge | 2026-12-20 | 296fd621e | [261220-p8i-storybook-review-batch-2-story-coherence](./quick/261220-p8i-storybook-review-batch-2-story-coherence/) |
| 261228-l8j | Three CI defects: add verify_only dispatch so a branch can be verified without the recapture tax; make fast_checks run every guard instead of aborting at the first; make recapture declare its delta in-commit | 2026-12-28 | 51abb23f6 | [261228-l8j-fix-three-ci-defects-in-github-workflows](./quick/261228-l8j-fix-three-ci-defects-in-github-workflows/) |

## Performance Metrics

| Plan | Duration | Tasks | Files |
|------|----------|-------|-------|
| Phase 259 P01 | 6 min | 3 tasks | 4 files |
| Phase 259 P02 | 5 min | 2 tasks | 3 files |
| Phase 259 P03 | 4 min | 2 tasks | 8 files |
| Phase 259 P04 | 3 min | 1 tasks | 1 files |
| Phase 259 P05 | 5 min | 3 tasks | 4 files |
| Phase 259 P06 | 12 min | 3 tasks | 5 files |
| Phase 259 P07 | 16min | 3 tasks | 2 files |
| Phase 259 P08 | 14min | 2 tasks | 3 files |
| Phase 259 P09 | 11 min | 2 tasks | 7 files |
| Phase 259 P13 | 5 min | 1 tasks | 4 files |
| Phase 259 P10 | 9 min | 3 tasks | 10 files |
| Phase 259 P12 | 12 min | 3 tasks | 3 files |
| Phase 259 P11 | 11 min | 2 tasks | 2 files |
| Phase 259 P14 | 12 min | 3 tasks | 6 files |
| Phase 259 P15 | 6 min | 2 tasks | 7 files |
| Phase 259 P16 | 3 min | 2 tasks | 3 files |
| Phase 259 P17 | 8 min | 3 tasks | 4 files |
| Phase 259 P18 | 4 min | 2 tasks | 5 files |
| Phase 260 P01 | 11 min | 3 tasks | 6 files |
| Phase 260 P02 | 14 min | 3 tasks | 4 files |
| Phase 260 P03 | 35 min | 3 tasks | 3 files |
| Phase 260 P05 | 11 min | 3 tasks | 8 files |
| Phase 260 P06 | 24 min | 3 tasks | 5 files |
| Phase 260 P07 | 7 min | 2 tasks | 5 files |
| Phase 260 P08 | 13 min | 2 tasks | 5 files |
| Phase 260 P09 | 23 min | 3 tasks | 9 files |
| Phase 260 P04 | 23 min | 3 tasks | 3 files |
| Phase 260 P10 | 20 min | 2 tasks | 5 files |
| Phase 260 P11 | 12 min | 3 tasks | 1 files |
| Phase 261 P01 | 8 min | 3 tasks | 3 files |
| Phase 261 P02 | 9 min | 3 tasks | 12 files |
| Phase 261 P12 | 3 min | 2 tasks | 5 files |
| Phase 261 P03 | 8 min | 3 tasks | 8 files |
| Phase 261 P04 | 6 min | 3 tasks | 7 files |
| Phase 261 P05 | 4 min | 2 tasks | 12 files |
| Phase 261 P06 | 12 min | 3 tasks | 2 files |
| Phase 261 P07 | 7 min | 3 tasks | 8 files |
| Phase 261 P08 | 45 min | 3 tasks | 2 files |
| Phase 262 P04 | 22 | 2 tasks | 5 files |
| Phase 262 P05 | 25min | 2 tasks | 9 files |
| Phase 262 P06 | 31min | 3 tasks | 14 files |
| Phase 262 P10 | 22min | 3 tasks | 14 files |
| Phase 262 P11 | 12m | 3 tasks | 13 files |
| Phase 262 P12 | 18min | 2 tasks | 6 files |
| Phase 264 P01 | 4 min | 2 tasks | 2 files |
| Phase 264 P02 | 14min | 2 tasks | 14 files |
| Phase 264 P03 | 9 min | 2 tasks | 8 files |
| Phase 266 P02 | 48min | 3 tasks | 20 files |
| Phase 266 P04 | 81m | 3 tasks | 23 files |
| Phase 267 P01 | 6min | 2 tasks | 5 files |
| Phase 267 P03 | 9min | 2 tasks | 3 files |
| Phase 267 P04 | about 41m | 3 tasks | 15 files |
| Phase 268 P01 | 10min | 2 tasks | 4 files |
| Phase 263 P11 | 0 | 2 tasks | 2 files |
| Phase 262 P16 | 17min | 2 tasks | 2 files |
| Phase 262 P17 | 14min | 2 tasks | 2 files |
| Phase 272 P01 | ~2h | 2 tasks | 10 files |
| Phase 272 P02 | 64m | 3 tasks | 7 files |
| Phase 272 P03 | 62min | 3 tasks | 5 files |
| Phase 273 P1 | 43min | 3 tasks | 10 files |
| Phase 273 P2 | 49m | 3 tasks | 10 files |
| Phase 274 P01 | 90m | 3 tasks | 10 files |
| Phase 274 P02 | 42min | 2 tasks | 14 files |
| Phase 274 P03 | 56min | 3 tasks | 9 files |
| Phase 274 P04 | 3h 47m | 3 tasks | 14 files |
| Phase 274 P05 | 11m | 2 tasks | 11 files |
| Phase 275 P01 | 170min | 2 tasks | 8 files |
| Phase 275 P02 | 56min | 2 tasks | 12 files |
| Phase 278 P09 | 8m | 3 tasks | 22 files |
| Phase 278 P11 | 19min | 2 tasks | 8 files |
| Phase 278 P12 | 15min | 2 tasks | 5 files |

## Decisions

- [Phase 259]: ADR 005 records every brand-adoption decision except #12 as a recommended default awaiting owner confirmation; #12 confirmed 2026-11-13 — Only the pointer-fix approval was given; the rest are research defaults the owner has not yet ratified
- [Phase 259]: v1.51 ships as a minor release: feat/fix/docs only, no bang marker, no BREAKING footer, nothing hand-added under CHANGELOG Unreleased — Every frozen name stays, so no documented API is removed; release-please owns the Unreleased block
- [Phase 259]: Pin the whole tracked brand/ tree and document the consumed subset as a table; install-pin shape enforced now, value bump in Phase 263 — Pruning leaves the book's own index and manifest dangling; a two-segment requirement still resolves to the retired stray 1.20.0
- [Phase 259]: Pin the whole tracked brand/ tree with brand.sha256 and one drift module; privacy scan has no URL rule or allowlist, names are covered by the 259-11 run-time gate — Home paths, emails and SVG/PDF/PNG/JPG metadata are scanned here with planted controls; personal names cannot be written into test source, so Plan 259-11 derives the name at run time
- [Phase 259]: 259-03: login submit selector is '#login_form button:not([type="button"])' (excludes type=button, not [type=submit], because the example host button has no type attribute); exported as a string constant for the one probe call site
- [Phase 259]: 259-03: Playwright behavioral proof of the loginSubmit edits is the PR example_playwright_shard lanes only; local proof is the exactly-one-match ConnTest plus the node import (Playwright not installed locally)
- [Phase 259]: 259-04: install-snippet test asserts shape (anchored three-segment) and set size 1, never a version value, so the later pin bump needs no test edit
- [Phase 259]: 259-04: install-snippet scan has no allow-list or per-file skip; real-tree redness proven only by planted inputs and a tmp_dir tree (no doc edits)
- [Phase 259]: 259-05: Frozen-surface baseline must carry exactly the module's known categories and each needs an extractor, so a renamed source path or dropped extractor fails by name; Profile defaults are frozen as key=inspect(value) strings so a changed default is a removal
- [Phase 259]: 259-05: Msgids, preview HTML and admin copy are not frozen (only the Gettext domain); legacy Branding fixture is generated once behind SIGRA_BRAND_LEGACY=write and never overwritten; frozen baseline extends only through the guarded SIGRA_BRAND_BASELINE=extend union
- [Phase 259]: 259-06: Copy inventory rows are prose-only per lane: host excludes hex design tokens, library keeps capitalized single words and scopes error.ex to safe_message/1, and generated/library never evaluate repo content (regex or Code.string_to_quoted only)
- [Phase 259]: 259-06: Inventory lanes as specified leave raw template literals, HEEx attribute copy and browser JS copy uncovered (listed in SUMMARY Deferred Issues); extending them is a regeneration-flow follow-up, not recorded in the ship ledger
- [Phase 259]: 259-07: password-reset-request and confirmation-resend registered not_proven (example host cannot drive either); 3 of 5 named surfaces are parity
- [Phase 259]: 259-07: added a result compare dimension for library-level rows; LiveView per-mount ids normalized as request ids; known-divergence rows assert exact differing dimensions
- [Phase 259]: 259-07: passkey conditional flow is a sub-case test, not a parity registry row (no identity involved)
- [Phase 259]: 259-08: copy-baseline hits are a multiset (a repeated violating line needs a repeated entry) and carry the matched copy segment, not line numbers or whole source lines
- [Phase 259]: 259-08: admin and generated scopes share one copy-segment scanner (strings, HEEx text, six copy attrs); identifiers, routes, atoms, comments and docs never match; admin keeps the auth-replica carve-out
- [Phase 259]: 259-08: derived brand avoid-words exclude ordinary English (delete, cancel, disable, group, scope, target, subject, suspend, host, consumer) and parenthetical-qualified entries
- [Phase 259]: [259-09] Instruction-file pointer fix landed under the 2026-11-13 owner approval (BPOL-06): CLAUDE.md changed by one line, AGENTS.md and both admin guides point at brand/, and wording says token names stay while values move in a later phase (no alignment claim).
- [Phase 259]: [259-09] test/example/AGENTS.md (no brandbook path) and the orphaned lens guide, scorecard and panel lenses pointers were NOT edited; filed as two pending todos for the owner to assign or extend the approval.
- [Phase 259]: 259-13: missing_files/1 treats an absolute path or a directory as missing and de-duplicates; the three new todo paths are named in the parity test independently of @expected_todos so a dropped registry reference goes red
- [Phase 259]: 259-13: todos record what the harness compared versus what was only read in source (passkey allowCredentials disclosure, generated reset callers skipping the limiter and dummy hash for unknown emails) and never claim a surface is safe; generated reset callers pass a user struct to a binary-only head, logged in deferred-items.md
- [Phase 259]: 259-10: published enumeration claims are bounded to the three parity rows (password sign-in, magic-link request, MFA challenge); the reset request screen is not_proven so no doc says it is tested — Plan 07 registry is the only source for what may be claimed; the sweep test keeps it so
- [Phase 259]: 259-10: where plan wording disagreed with source, the source won (reset primitive returns {:ok, :sent}; throttled reset returns {:error, :rate_limited}, not :ok) — A bare :ok would have been a second inaccuracy in the sentence being fixed
- [Phase 259]: 259-10: the unbounded-claim sweep keeps indented code and uses an empty shrink-only allow-list; every hit is fixed by rewording — A reader still sees a claim in an indented example; allow-listing a hit would defeat BCOPY-07
- [Phase 259]: [259-12] Glossary reconciliation rows say Differs wherever the book and glossary disagree or the glossary has no row; 12 of 23 rows differ — Defaulting to Agrees would hide real gaps; the Banned synonyms cell carries the book avoid text and glossary-only words are named in the rule.
- [Phase 259]: [259-12] The status vocabulary (Active, Unconfirmed, Locked, Deletion scheduled) is recorded as a target, and the shipped Confirmed pill and the missing admin unlock control are stated, not claimed as aligned — Anchors user_show_live.ex:332 and :385 and index_live.ex:96 show the product has not moved; the copy phase owns the rewrite.
- [Phase 259]: [259-12] The vocabulary doc test requires every anchor to sit on a line holding a term registered for its file — The per-pair at-least-one rule let a drifted anchor pass beside a sibling; mutation-checked red.
- [Phase 259]: Clear-space authority recommended as the book's prose rule of 2 T (300 units) over brand.json logo.clearSpace (233.75 units); brand.json disagrees with itself; confirmed by owner 2026-11-15 (ADR 006)
- [Phase 259]: Logo-use wording recommended as unchanged use to refer to Sigra, no implied endorsement, modification needs maintainer approval, worded as a request that leaves the MIT grant intact; a logo carve-out is a separate owner decision (ADR 006)
- [Phase 259]: crosswake_sigra recorded as an apparent own companion (same GitHub owner as source_url), maintainer to confirm; never a third-party conflict, never support for a clearance or trademark claim; the record is a search log, not a clearance (ADR 006)
- [Phase 259]: Claims register status is tested against the surface registry state: only a parity row may read bounded, every other row reads not proven or by design (name_clearance_test.exs)
- [Phase 259]: 259-14: password-reset-request repaired and proven as parity instead of waived (router :new live action, binary email passed unconditionally to the enumeration-safe context function); example host only, the generated reset page is not compared and still carries the same two defects for 259-17 to file
- [Phase 259]: 259-14: the registry flip and the claims-register restatement must land in one plan (commits 8bf865b66 and 7341af79e leave name_clearance_test red, 5c34cd083 turns it green); BCOPY-03 and BCOPY-07 stay open because plans 259-15 to 259-18 also declare them
- [Phase 259]: 259-15: confirmation-resend repaired and proven as parity instead of waived (live_session :confirmation on :mount_current_scope outside the redirect-if-authenticated scope, nil-safe session_user/1); the row proves a visitor-supplied payload email is ignored, not an email-keyed resend form (none exists); example host only, the generated host is not claimed
- [Phase 259]: 259-15: registry flip, probe and register restatement shipped in one commit so name_clearance_test is green at every commit; pre-existing anonymous ?token= crash in the example handle_params is pinned by installer_drift_test fix #9 and logged in deferred-items.md
- [Phase 259]: 259-16: the named-surface rule judges each of the five named ids on its own in three classes (account-existence: password-signin, magic-link-request, password-reset-request; payload-ignored: confirmation-resend; code-kind: mfa-challenge); the parity-or-not_proven tolerance and the at-least-three-of-five floor are deleted, and planted controls prove each branch can fail
- [Phase 259]: 259-16: mfa-challenge is kept as a real parity probe and counted separately rather than removed or reclassified (test-only, reversible with a one-line edit, the owner may revisit); WR-08 residual closed in the brand-harness deferred-findings todo; BCOPY-03 stays open because plans 259-17 and 259-18 also declare it
- [Phase 259]: 259-17: the generated host's reset request defects (live route emitted without :new; user struct passed to the binary-only deliver_user_reset_password_instructions head) are filed as one todo with every generated-host claim labelled read in source, not executed, and wired into the password-reset-request registry row so the parity test requires the reference; no lib/ or priv/ byte changed
- [Phase 259]: 259-17: the generated-confirm todo took the primary outcome (status update, stays pending): the LiveView flavor was repaired in Phase 246 and has an install-smoke probe, the non-live controller flavor still sits in the redirect-if-authenticated scope and reads current_scope.user directly (read in source, not executed); BCOPY-03 and BCOPY-07 stay open because plan 259-18 also declares them
- [Phase 259]: 259-18: the README Enumeration row and the password-reset guide scope paragraph restate only what the parity rows prove (sign-in, magic-link and password-reset requests, single attempt, example application, generated code listed as not covered); the confirmation resend is deliberately not mentioned publicly; the false "tests do not currently run a comparison" clause is retired as a false statement in claims_docs_test, with no sweep allow-list entry
- [Phase 259]: 259-18: phase gate ran green once (example suite 391 tests 0 failures, MIX_ENV=test mix ci exit 0 with 2985 tests and 65 install-golden tests, zero shipped bytes, all six privacy legs pass) and BCOPY-03 and BCOPY-07 were marked complete via requirements.ready-ids; no owner override written; the generated reset request page and non-live confirm flavor stay open, tracked by the two Plan 259-17 todos
- [Phase 260]: [Phase 260-01]: PNG compare is parked at comparison level, not lane level. SIGRA_PNG_COMPARE_SKIP=1 skips only toHaveScreenshot on pull_request/push/schedule; unset compares, so recapture jobs, drift scripts and the Pages workflow need no edit (owner chose author-first-option-a; departs from literal ADR 005 decision 7 wording, plan 11 appends a dated ADR note) — Keeps axe, real-login and behavior specs on the PR path and leaves every if: predicate, the honest-skip manifest and the five required job names untouched; a forgotten setter fails loud (compares) rather than silently green.
- [Phase 260]: [Phase 260-01]: playwright-github-pages.yml is left unedited; it keeps comparing and will report drift after Phase 261 until baselines are recaptured — Not a required context and not in ci-gate; leaving it untouched keeps the park PR a ci.yml-only change. Cost documented in MAINTAINING.md.
- [Phase 260]: Masked the shipped branding preview placeholder address in the catalog normalizer instead of weakening the privacy rule; manifest coverage records it
- [Phase 260]: Catalog MANIFEST.json field names fixed (schema, provenance, pinned, capture_command, lanes, personas, coverage, example_files_changed_vs_main, deferred_shipped_byte_fixes, files); write!(:before) refuses when MANIFEST.json exists, raw inputs are missing, or lib/priv differ from origin/main
- [Phase 260]: Plan 03: tier-2 pin ranks ties by insertion command id (cmin), not ctid; the capture session stamp is the only exact-value replacement
- [Phase 260]: Plan 03: generated reset-password request page is a documented 500 in the catalog (marker, flips loudly when fixed); run the smoke target without tmp/db.env
- [Phase 260]: Before catalog keeps the reset-password request page as a one-line marker (shipped HTTP 500); the fix is owed and recorded in the manifest, not made in 260 — Truthful before state; lib/ and priv/ must stay byte-identical to main until the capture, and the generated lane is re-captured first if any owed shipped-byte fix lands before Phase 262
- [Phase 260]: Audit pagination cursor values are normalized to the CURSOR placeholder in the catalog normalizer (base64 of a timestamp and a random row UUID) — Two independent captures disagreed only on that value; the rule has a planted control seen red first
- [Phase 260]: Two generated email builders (email change confirmation and notification) remain outside the immutable before catalog — Adding them needs a script change and a re-capture, and the before is write-once; Phase 262 must state the gap or open a documented new capture decision
- [Phase 260]: Plan 06: the admin_hooks.js divergence guard is the installer_drift marker pairs plus a shrink-only ceiling of 5 template-only lines, because the literal line-subset guard does not hold (5 lines differ) — The plan allowed the subset guard only if it held on the real files; only-in-one-side markers keep each documented reason true so a stale reason fails
- [Phase 260]: Plan 06: a new scaffold test file must be added to three places together: its own moduletag, the ci.install_golden list in lexical order, and the scaffold path allow-list in test/support/ci/library_test_partitions.exs — The phase 233 contract test requires the three sets to be equal and compares the alias list in sorted order; the double-install proof costs about 60 s of Library tests shard time
- [Phase 260]: Plan 07: the CSS conformance guard treats explicit-theme token blocks as protected scopes by exact selector match (four strings, never a prefix) and exempts only single --sg-* or color-scheme declarations; CHECK 2 and CHECK 3 share one strip_protected_scopes awk function — Brand-mark and theme-switch rules also start with html[data-sg-admin-theme...], so a prefix match would let raw hex through; the theme-switch active rule must be tokenised by the CSS plan, the guard does not exempt it; one shared function keeps the two checks from drifting
- [Phase 260]: Plan 07: CHECK 3 of the conformance guard was a no-op on GNU grep (a backslash-d shorthand GNU grep -E lacks); fixed to [0-9]+ and the guard self-test is now proven inside ubuntu:24.04 (mawk and gawk), not only on darwin — A planted 13px passed the unfixed guard under ubuntu:24.04 and failed on darwin; the guards were not yet wired into mix ci, so the blindness was latent. Any bash guard destined for the PR gate needs one observed run under the CI userland
- [Phase 260]: Plan 07: the shipped-CSS gap baseline (test/fixtures/brand/css-undefined-classes.txt) holds 56 classes (53 defined only in example app.css, 3 nowhere), checked in both directions; RESEARCH's 59 is not reproducible by the prescribed class-attribute extraction — Growth fails (define the class in the shipped CSS, never add an entry) and a listed class that became defined fails (remove it), so the baseline can only shrink; plan 09 removes exactly the sg-brand-mark* and sg-theme-switch entries it defines
- [Phase 260]: Plan 08: the catalog diff report diffs file by file with diff -u -L before/REL -L after/REL instead of one diff -ru call, and ignores MANIFEST.json and .DS_Store — diff -ru prints the absolute input paths in every header, which the plan's own no-absolute-path rule forbids for a report that gets pasted into a public PR; counts come from sorted find lists and comm, and the script was also run under ubuntu:24.04 (GNU diff, bash 5.2) because it runs under mix ci on CI
- [Phase 260]: Plan 08: the gallery catalog auth and email previews are pinned to data-theme=light, not system, and "Suspended" is a toneless sg-status-pill with a visible catalog-only note — The shipped default dark palette draws accent text (#c2410c) on its dark surface at 3.17:1 and the page-wide axe test runs in the admin-design-dark project too, so the new markup stayed green only with the pin; the contrast fix is Phase 261 BTOK-03 (logged in 260-deferred-items.md) and the pin can move back to system once it lands
- [Phase 260]: Plan 09: theme-switch active fill and ring use --sg-logo-rail-accent (not --sg-color-brand-solid, which is #9a3412 in Light) and the text uses ink per resolved theme, so the computed colours stay rgb(253, 186, 116) on rgb(21, 21, 21) with no raw hex — A colour that must be one value in every theme but has no single token is emitted per resolved theme (explicit html attribute, explicit shell attribute, prefers-color-scheme pair) at higher specificity than the light default; the explicit token blocks go at the end of the sg-base layer so the D-11 first-match extraction lands on the dark token block
- [Phase 260]: Plan 09: the golden rebless ran exactly once (one modified file, additive diff, committed alone); mix sigra.fixture.rebless_golden treats an unknown switch such as --help as the writer, so never pass it — OptionParser is strict: [check: :boolean], so unknown switches are dropped and the task rewrites the committed fixture; logged as a follow-up in 260-deferred-items.md
- [Phase 260]: Plan 04: park PR #381 squash-merged to main as 4154a913e6c31f54f357587553c0dc7846ebc915 (single parent 4cf5829ea, six files, no PNG) through the ruleset with no admin, force or branch deletion; plan 11 syncs the milestone branch to that commit and Phase 261 is unblocked — Both owner gates were plain-chat replies recorded verbatim in 260-04-GATE-LEDGER.md; the merge reply delegated to the recommended option, so the ledger records how it was read. The live control needed a scratch narrower viewport for the board lane because the stock board test stayed inside tolerance on darwin; the checkpoint and demo lanes failed naturally with the switch unset. The park branch and worktree were left in place. The measured commit range for this plan is contaminated by plans 06 to 09 committing while it was paused (24 measured, 3 authored by plan 04).
- [Phase 260]: Plan 10: owner decision #13 is wire — admin-css-conformance.sh and admin-token-completeness.sh run in the mix ci alias between compile and test --exclude scaffold, so the PR-required Library tests shard enforces them with zero .github diff; the .test.sh twins stay outside the alias because Test G fails on a dirty tracked tree — Proven by a contract test over mix.exs, one observed failure of the real alias on a planted raw hex before any test step (restored byte-for-byte), and the guards plus self-tests (24 and 8 cases) passing in ubuntu:24.04 (GNU grep 3.11)
- [Phase 260]: Plan 10: CONTRIBUTING.md still says mix ci chains exactly seven legs (now nine) and was left unedited — The file is pinned by a live sha256 in the sealed Phase 235 source-complete test and verbatim in the Phase 235 terminal test, so a wording fix is a ratification re-baseline; logged in 260-deferred-items.md for plan 11 or a follow-up
- [Phase 260]: [260-11] Park PR #381 (squash 4154a913e) merged into the milestone branch locally; ADR 005 decision 7 carries a dated note recording the park-first authoring order and the comparison-level SIGRA_PNG_COMPARE_SKIP mechanism
- [Phase 260]: [260-11] Phase 261 should take the .sg-admin-shell surface rule (background, colour, min-height) as its first task: explicit Dark in a generated host currently renders dark text on dark panels
- [Phase 261]: Contrast helper computed/2 is a two-level cascade (root element, then shell element), not a flat merge — A var() is substituted where it is declared, so an alias declared only in :root stays at the :root value inside an explicit-Dark shell; the instrument must model that to catch the four-place footgun
- [Phase 261]: Token-parity invariant 3 treats theme-variant as the dark @media token set closed over transitive :root aliases — An alias of an alias carries the same staleness; strict superset of the UI-SPEC wording with no false positive on the current stylesheet
- [Phase 261]: Unresolved colours fail closed against an exact-match allowlist (currently empty) compared on unique selectors — A stale allowlist entry must fail as hard as a new hole, and one selector unresolved in several scopes costs one entry; extend the helper, not the allowlist
- [Phase 261]: 261-02: sigra_owned_page?/1 matches /admin exactly or any path under /admin/ (not a bare string prefix), so a host route such as /administrator never gets Sigra's favicon; the ICO link precedes the SVG link
- [Phase 261]: 261-02: the Sigra-owned example stylesheet sigra_admin_brand.css (two self-hosted font-face rules plus the opt-in font tokens on .sg-admin-shell) is linked after app.css on every page; only the favicon links are scoped to /admin pages
- [Phase 261]: [261-12] Example compile gate runs in the dev env (matches CI); the test-env build carries a pre-existing, unrelated /dev/mailbox verified-route warning in settings_live.ex that fails any warnings-as-errors compile of that env
- [Phase 261]: 261-03: the old-to-new token table is enforced by token_migration_test; light values that differ from the book only in hex case stay kept (no byte churn) and kept dark cells are compared against both dark blocks — A case-only edit would be churn in every adopter stylesheet, and an unchecked kept dark tone could be edited by accident
- [Phase 261]: 261-03: --sg-focus-ring is a two-layer ring (gap of --sg-focus-ring-offset in --sg-color-subtle, then 2px in --sg-color-brand-strong) declared in all four blocks; the sigra-admin-css stamp is not bumped — The old 35 percent halo was 1.67:1 on Paper; a var() resolves where declared so the ring must be restated in every token block; no selector or rule changed
- [Phase 261]: 261-04: --sg-font-sans defaults to inherit and .sg-admin-shell reads var(--sg-font-sans, inherit); --sg-font-mono defaults to a system mono stack; both live in the light :root only, no @font-face, book stack opt-in — inherit on a custom property is a CSS-wide keyword, so the token is unset and the usage-site fallback supplies the host typeface. The browser computed-style probe in plan 261-08 is the oracle; if it fails the one-line fallback is var(--sg-font-sans) alone, and css_contract_test.exs pins the current form.
- [Phase 261]: 261-04: control edges are split by role: interactive controls (secondary and danger buttons, filter chip, theme switch, example .sg-input and .sg-select) use --sg-color-control-edge; status pills, badges, list rows, notices, empty states and table rules keep the divider edge — The book forbids a divider-grade line as the only edge of a control. .sg-color-field__input and .sg-cmdk__trigger in app.css are controls too but were left to honour the plan's one-line app.css criterion; logged in deferred-items.md for Phase 262.
- [Phase 261]: 261-05: the logo contract test carries its own small comment-stripped rule reader rather than promoting the private reader in css_contract_test.exs; the lockup check rejects any translate in transform, not only translateY(-2px)
- [Phase 261]: 261-05: before/ catalog and MANIFEST.json retained untouched; verify_manifest re-hashes the committed directory against its own files map and pinned.css_sha256 has no live comparator
- [Phase 261]: 261-06: rule_decls/2 merges every rule for a selector (later wins) instead of returning the first, and each state pair is bound to the real rule and the token it must declare — The .sg-code class is named by a font rule and a colour rule, so first-rule would miss the chip background; reading the declared expression and asserting it equals the UI-SPEC token makes a rule that drifts off its token fail by selector and property
- [Phase 261]: 261-06: the tone and muted rows below 4.5 on sunken and selected are exactly light warn on each (4.30, 3.95), and the unresolved-colour allowlist is empty; both checks are exact in both directions — A new low pair or a new unresolved expression fails, and so does a stale entry; the allowlist is compared on selector and expression so an entry cannot cover a different colour under the same selector
- [Phase 261]: 261-06: color_expressions/2 scans every CSS colour function and returns an unbalanced call to the end of its rule — The stylesheets use only color-mix and rgba today, but an unsupported or malformed colour must be reported as unresolved, never skipped, or the proof could pass on an expression it never evaluated
- [Phase 261]: 261-07: Space Grotesk (woff2, @font-face, --font-sans override in the example app.css) is KEPT, and the three font guards assert Instrument Sans and Red Hat Mono through FontFace status — default.css feeds the --font-sans override to the html font of every Tasklane host element that is neither vt-* nor sg-*, so a grep cannot prove it dead; fonts.check is vacuously true for an undeclared face, so the guard forces the load and reads status, recording a rejected load() per face so the failure names it; the setup file only waits for fonts.ready
- [Phase 261]: 261-07: Playwright pins read their expected value from the template stylesheet or brand/tokens.json through helpers that throw when the value is absent; the active theme-switch text expectation is state-aware (ink when light is shown, on-brand-solid when dark is shown) — A pin with a literal copy goes stale and a pin that reads nothing passes vacuously; the rules apply the dark text colour whenever dark is shown, which a throwaway Chromium run over the template stylesheet confirmed in 12 preference and state combinations
- [Phase 261]: 261-08: the axe test reads its TestInfo from test.info() because the phase 230 and 260 contract tests pin the axe test declaration line verbatim — Same single analyze() result and annotation, no contract test edit
- [Phase 261]: 261-08: the dark primary hover contrast test reads colours after the element's transitions settle; the 4.5 threshold is unchanged — The Kiln label changes from white to near-black across the theme switch, so a mid-transition frame measured 1.2 to 3.5
- [Phase 262]: Per-user audit keeps its existing scoped queries, routes, and preset semantics while clarifying filtered zero states.
- [Phase 262]: Plan 04 captures only its seven audit snapshots; the complete generated-host catalog is deferred to the later catalog plan.
- [Phase 262]: Kept existing audit routes, query validation, filters, pagination, authorization scope, and actions unchanged.
- [Phase 262]: Used scoped catalog captures because the complete generated-host producer requires the forbidden dependency-install step.
- [Phase 262]: Current admin navigation uses aria-current=page in shipped and example shells.
- [Phase 262]: Selected-row and current-tab styling uses existing Phase 261 tokens in current sg-* layers.
- [Phase 262]: The example organization catalog records reachable populated state; the library catalog records pure empty state.
- [Phase 262]: Generated-auth msgid changes are restricted to exact source-surface rows in the rename table; the sigra domain and routes remain fixed.
- [Phase 262]: Generated auth copy stays in host-owned templates and Gettext catalogs rather than a runtime copy map.
- [Phase 262]: Preserve machine-facing JSON and plain response bodies while localizing generated auth UI copy.
- [Phase 262]: Remove library identity from host-owned account deletion copy using the approved neutral wording.
- [Phase 262]: Keep each text email's actionable URL in the leading action line; remove redundant second URL copies.
- [Phase 262]: Import the generated host's existing Gettext backend at the template boundary so generated auth error messages compile without a new dependency.
- [Phase 264]: Use a lifecycle callback seam to prove help and invalid arguments return before fixture setup or writes.
- [Phase 264]: Resolve the two supported execution modes as :write and :check only after strict validation.
- [Phase 264]: Create a test-owned organization before checking scope-switch focus because the control is intentionally absent for a single-scope user.
- [Phase 264]: Treat rendered PNGs as current-state captures and make no pixel-parity claim.
- [Phase 264]: Synchronize the two stale unlayered example control-edge declarations because they override the canonical stylesheet in the running example.
- [Phase 264]: Keep the existing axe test title because Phase 230 and Phase 260 contract tests pin it verbatim; focus the live check without adding a second scan.
- [Phase 266]: Public reset and magic-link endpoints use durable queue admission and a generic unavailable response without synchronous fallback.
- [Phase 266]: Magic-link consumption checks current mailbox, enablement, and host sign-in policy under a row lock before consuming the token; optional authorization preserves low-level API callers.
- [Phase 266]: Document Oban APIs against the supported minimum version; use Oban.whereis(Oban) and version-appropriate queue-health handling.
- [Phase 266]: Keep the recovery public contract about durable admission and generic outcomes; make no exact-timing or constant-time claim.
- [Phase 266]: Redeem the generated magic link before password reset, which intentionally revokes all outstanding user credentials.
- [Phase 266]: Do not change CI workflows because the measured browser failure passed its single retry and no safe coverage-preserving reduction was established.
- [Phase 267]: Use supported mix archive discovery with exact pinned phx_new version and pure policy controls.
- [Phase 267]: Required CI archive absence fails before ExUnit startup; local archive absence skips only upgrade tests.
- [Phase 267]: Share browser authentication state because eval cases only change page-local DOM fixtures and write local evidence bundles; they do not mutate server account state after setup.
- [Phase 267]: Use separate unique accounts and storage-state files for desktop, iPhone 13, and dark Desktop Chrome projects.
- [Phase 267]: Use exact hosted CI for workflow and routing evidence; act would duplicate local checks.
- [Phase 267]: Do not claim hosted savings because the measured wall-time and runner-time deltas are within noise.
- [Phase 267]: Retain all 192 admin-eval cases and zero retries while reducing setup registrations from 192 to 3.
- [Phase 268]: Normalize only the fixed non-breaking-space entity spellings before whitespace collapse.
- [Phase 268]: Admit lowercase single-word literals only in direct put_flash message and dgettext msgid positions.
- [Phase 263]: Keep claims limited to exact measured dimensions and preserve explicit exclusions.
- [Phase 262]: Catalog detail and users-index fixtures use canonical threshold 5 and duration 900 with a fixed UTC instant.
- [Phase 262]: Users-index catalog fixtures receive lockout options because that renderer requires the same policy assign.
- [Phase 262]: Locked catalog personas provide five failed attempts and a lock timestamp 600 seconds before the pinned policy time.
- [Phase 262]: Locked status regression checks bind the mark to the persona's desktop row and mobile card.
- [Phase 272]: Prefer conn.secret_key_base for passkey challenge signing and verification, with config fallback.
- [Phase 272]: Let browser fetch negotiate Accept while preserving JSON request and response semantics.
- [Phase 272]: Route the existing acceptance command through passkeys-off and passkeys-on generated-host slices while retaining admin and confirmation checks.
- [Phase 272]: Use real confirmed-password form submissions after canceled and unavailable passkey outcomes; keep email delivery and endpoint response semantics unchanged.
- [Phase 272]: Leave the three auth CSS copies unchanged when no styling defect is reproduced.
- [Phase 272]: Treat installer route emission and runtime presentation/security gates as separate claims with separate evidence.
- [Phase 272]: Close the stale pending TODO only against the committed fresh generated-host request receipt with the empty request body.
- [Phase 272]: Keep the admin all-lane failures explicit and deferred; use passing, independently selected auth slices for Phase 272 sign-in claims.
- [Phase 273]: Controller-mode registration reuses the existing route, validation, confirmation delivery, passkey enrollment decision, and generic response behavior.
- [Phase 273]: Keep LiveView generated-host builds strict and report the known no-live route-reference warnings without expanding later-phase UI scope.
- [Phase 273]: Reuse the generated durable recovery dispatcher and local Swoosh mailbox for reset delivery proof.
- [Phase 273]: Expose the existing reset request route inside the password sign-in disclosure without changing auth styling or copy.
- [Phase 274]: Generated confirmation links are render-only GETs and require an owner-scoped POST.
- [Phase 274]: Confirmation-code normalization strips only ASCII spaces and requires six ASCII digits.
- [Phase 274]: Code attempt limiting stays optional and uses the host-selected attempts and window when a limiter is configured.
- [Phase 274]: Lock the current user before checking and consuming the exact signed reset row, including when two different reset links are outstanding.
- [Phase 274]: Revoke generated Ecto sessions in the password transaction and broadcast LiveView disconnects only after commit.
- [Phase 274]: Keep reset request and credential routes separate behind the no-referrer page pipeline while preserving anonymous-only access.
- [Phase 274]: Require ordinary sign-in after reset; both generated completion modes stop creating sessions automatically.
- [Phase 274]: Preserve the existing HMAC envelope, email comparison policy, and compatible callback success values while claiming the current invitation row before writes.
- [Phase 274]: Resolve generated invitation signing at runtime through the host endpoint and use Phoenix.VerifiedRoutes for the acceptance URL.
- [Phase 274]: Serialize direct revocation with acceptance on the same invitation row and retain precise API errors.
- [Phase 274]: Use the exact delivered invitation email and generated endpoint origin as the browser journey source of truth.
- [Phase 274]: Keep invited email readonly and selectable, while preserving server-side identity binding.
- [Phase 274]: After invitation state changes, render the newly resolved branch without a duplicate generic flash.
- [Phase 274]: Refresh only the nine plan-owned golden fixture paths from an isolated renderer, preserving the shared router admin edit.
- [Phase 274]: Leave renderer drift outside Plan 274-05's allowlist for Plan 274-06 to inspect.
- [Phase 274]: Keep local generated-host results and hosted CI statuses as separate evidence classes; this plan did not require launching hosted CI.
- [Phase 274]: Add renderer-only fixture files only when source provenance and exact-byte parity support the complete installer golden check.
- [Phase 274]: Keep the two spec-less product prohibition flags unresolved; deterministic form and rendered-state assertions do not resolve their unconfigured review disposition.
- [Phase 275]: Recheck signed-in session against Sigra store before each sensitive settings event.
- [Phase 275]: Bind email-change confirmation to the current signed-in user and reject impersonation.
- [Phase 275]: Use the existing two-argument password changeset callback and atom-keyed input map.
- [Phase 275]: Use short-lived, single-use email step-up bound to the current account and browser session, followed by deliberate POST confirmation.
- [Phase 275]: Keep existing password sudo and MFA requirements intact; recheck first-password eligibility and proof at the write boundary.
- [Phase 275]: Retain sanitized browser receipts and keep local generated-host proof distinct from hosted CI evidence.
- [Phase 276]: A hosted CI job's step conclusion is not evidence when the step carries `continue-on-error: true` — GitHub reports a failed step as `success`. Read the fail-closed gate step's log and the uploaded artifact instead.
- [Phase 276]: `rg` (ripgrep) is not installed on the hosted `ubuntu-24.04` runner; a script that calls it under `|| true` silently reports zero. Prefer `grep`.
- [Phase 276]: Deleting the duplicate archived phase trees resolves the audit on its own — the maintained originals already carry resolved status, and the acknowledge writer refuses a resolved entry.
- [Phase 276]: Publishing the reconciliation branch as a scoped ref + draft PR is what finally ran the generated-host auth lane; the branch had never been pushed, so no CI lane had ever exercised it.
- [Phase 278]: Refresh the demo lock on seed and measure compact metric contrast against the painted opaque surface.

## Operator Review

The dev-only Tasklane review opens without sign-in. [Tasklane support investigation](http://127.0.0.1:4389/storybook/user_flows/support_investigation) · [Milestone audit](milestones/v1.52-MILESTONE-AUDIT.md) · [Rolling roadmap](MILESTONE-ARC.md#rolling-roadmap)

On November 22 the owner approved the latest Storybook follow-up in conversation and asked that we apply the lessons before future UI reviews. The follow-up is local. Apply those lessons during v1.53 and before milestone-end review. [UI review lessons](notes/2026-11-22-ui-review-lessons.md) · [Storybook follow-up record](notes/2026-11-22-storybook-area-scenario-review.md)

### Blockers
None

## Operator Next Steps

- Start the next milestone with /gsd-new-milestone

## Deferred Verification

| Phase | State | Resume |
|-------|-------|--------|
| — | None. Phase 278 closed 2026-12-28. | Verified `passed` 30/30 at `43df51cec` by hosted run `52382400305` (verify_only dispatch). Evidence: [VERIFICATION](phases/278-admin-shell-correctness/278-VERIFICATION.md), [SUMMARY](phases/278-admin-shell-correctness/278-13-SUMMARY.md), [hosted findings](phases/278-admin-shell-correctness/278-13-HOSTED-BLOCKER.md). |

**Known condition, not a phase gap:** the `pull_request` lane on this branch is red at
`43df51cec` (run `52382398269`) on both snapshot drift guards, because that lane compares
against the merge-base with `main`, which is far behind the approved baseline. This is the
pre-existing v1.54 branch-vs-main condition (also red at `73d40e2d8`), not a Phase 278
regression. Phase 278's evidence lane is the `verify_only` dispatch, which is green.
