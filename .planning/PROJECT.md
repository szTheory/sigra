# Sigra

## What This Is

Sigra is a comprehensive authentication library for Elixir/Phoenix that fills the critical gap left by Pow's incompatibility with Phoenix 1.8+. It uses a hybrid lib+generator architecture: security-critical code lives in the library (updated via `mix deps.update`), while customizable application code (schemas, routes, LiveViews) is generated into the developer's project. Sigra targets Phoenix/Ecto as the blessed path, with Plug compatibility where it does not compromise developer experience.

## Core Value

Authentication that works out of the box with great DX on the happy path and rough edges, so developers can ship SaaS apps fast and grow with confidence without wiring together multiple libraries or maintaining security-sensitive code themselves.

## Verification Default

Shift verification left: automate phase acceptance criteria with deterministic tests and durable CI evidence wherever practical. Keep human verification for genuinely irreducible judgment or manual actions. See [VERIFICATION-POLICY.md](VERIFICATION-POLICY.md).

## Latest Closed Milestone: v1.53 Generated Auth Proof

Closed 2026-12-21 with `override_closeout`. Four phases, 17 plans, 37 tasks. Fresh generated hosts now prove passkey sign-in and alternate methods, registration in LiveView and controller-only hosts, reset request and completion, reactivation, confirmation bound to the signed-in owner, invitation signup and revocation, backup-code recovery, controller MFA, and real passkey enrollment and removal — across both Core modes and all five compositions.

Phase 275 executed all five plans but could not prove its own requirement: generated-host auth browser specs are still not exercised in the owned pull-request/push CI lane (PROOF-05), and the source tree had not been reconciled into a scoped remote ref. The milestone closed with that one known gap recorded rather than dropped, and it is Phase 276 of v1.54. [Roadmap archive](milestones/v1.53-ROADMAP.md) · [Requirements](milestones/v1.53-REQUIREMENTS.md) · [Phase artifacts](milestones/v1.53-phases/)

## Current Milestone: v1.54 Operator Catalog and Authority

**Goal:** Make the operator catalog, the admin shell, and the product vocabulary agree with one curated source of truth, and close the proof gap v1.53 left open.

**Target features:**
- Reconcile the mixed source tree into a scoped remote ref, run the generated-host auth browser proof in the owned pull-request/push CI lane, and remove the duplicate archived phase directories that make the close-out audit report resolved items as open.
- Make `guides/reference/admin-glossary.md` the source of truth for domain language and `guides/reference/admin-persona-jtbd-rubric.md` the source of truth for jobs and flows; collapse the three-way flow duplication and derive the catalog from them.
- Correct the admin shell: install the hook that makes the existing Light/Dark/System switch work in generated hosts, add a UTC/local timestamp preference with a hover-to-see-the-other-zone affordance, unify the timestamp formatters behind one function, and make copy-to-clipboard consistent app-wide.
- Apply the owner's live Storybook review: drop the Outcome column, drop the Users Action column in favor of a linked name and chevron, show counts only above one, remove the nested Sessions card, restructure the audit filter hierarchy, add the audit-to-sessions path, rewrite the flow copy, and settle `end` → `revoke`.

**Scope input:** [batch 3 review feedback and its grill outcomes](notes/2026-12-21-storybook-review-batch-3-feedback.md). Several review items are compliance fixes against contracts that already exist — `admin-design-contract.md` already forbids nested generic cards and `admin-ui-principles.md` already mandates progressive reveal — so the milestone corrects the surfaces rather than inventing new rules. Two decisions are genuinely new: the timezone model and the theme-install fix.

**Deferred:** suspicious-login *reporting* — a user's "this wasn't me" assertion, a sign-in-report record, email actions, an operator queue, and a batched digest — needs backend work in Sigra and ships as its own milestone. The UI is the source of truth for it and will ship with stubbed behaviour. Broad auth restyling, localization, and CI architecture changes stay out of scope.

## Historical Milestone: v1.51 BRAND-IDENTITY-ADOPTION

**Closed:** 2026-11-21 as an internal planning closeout (`override_closeout`), not a product release. No PR was merged, package was published, or Git tag created. The milestone audit remains `tech_debt`: all 53 requirements, 10 phase verifications, 17 integration links, and 7 end-to-end flows pass, while three current TODOs were acknowledged and exact reset/magic-link timing remains unproved. See `.planning/milestones/v1.51-MILESTONE-AUDIT.md` and `.planning/MILESTONES.md`.

**Delivered locally:** Adopted brand book v2.0 across generated output, admin/auth UI, README, HexDocs, and package assets while preserving public API names; added deterministic brand, copy, installer, contrast, accessibility, fixture-safety, auth-enumeration, recovery-dispatch, and CI integrity contracts. The ExDoc review led to complete branded navigation and a single product mark in the hero. Follow-up product and contract fixes are committed locally at `e61220bdd`; they are not on the recorded GitHub head of PR [#384](https://github.com/szTheory/sigra/pull/384).

**Delivery state at closeout:** PR #384 remained open and unmerged. Its recorded head `b2af88bdb962197b8b274399355bc86284068300` had successful required CI before the local follow-up commit. The local branch and PR branch diverged. v1.52 starts from the integrated local closeout at `a0a74682c`, which contains the follow-up fixes. Prior hosted delivery and a Git tag have separate approval boundaries.

**Known debt:** The acknowledged TODOs cover the nightly UI process machinery, the shared-cache writer measurement, and broader CopyScan scope. The audit also preserves nine historical phase-deferred notes and makes no exact recovery-timing claim. Acknowledgment records deferral; it does not resolve these items. The v1.50 CI requirements remain out of scope and unresolved.

## Historical project records

Sections below retain snapshots from earlier project cycles. See `.planning/ROADMAP.md` and `.planning/STATE.md` for current status.

## Historical Milestone: v1.49 RELEASE-1.6.0

**Goal:** Ship Sigra 1.6.0 from reviewed, exactly tested source, with an accurate adopter upgrade path,
green main CI, clean worktrees, triaged open PRs, and durable package-to-source evidence.

**Target features:**
- Close the pre-committed generated confirmation defects A and D, plus the adjacent verified code-paste
  defect B from SEED-011, with deterministic generated-host regression coverage.
- Prepare the existing Release Please 1.6.0 candidate from a clean, reviewed source; curate its
  changelog and upgrade guidance; preserve inherited work and disposition every open PR.
- Harden the existing release lane so the tag, tested source SHA, package, and docs are tied together,
  with bounded permissions, publish-only credentials, and durable success/failure receipts.
- Publish 1.6.0 and verify the Hex package, versioned HexDocs, source reference, final main CI, and a
  clean set of local worktrees.

**Package version choice:** The user delegated the version decision. Use the existing protected-main
Release Please PR #224 proposing 1.6.0; the GSD milestone version remains v1.49.

</details>

## Archived Milestone Context: v1.48 CLEAN-BASELINE (opened 2026-09-15; closed 2026-10-05)

**Closeout:** Internal `override_closeout`, not a Hex release. The milestone audit records 21/27
requirements satisfied, four partial, and two unsatisfied. Live GSD readiness is 2/10 phases
complete and passed, seven stale, and Phase 245 `gaps_found`; none of those statuses was promoted
to passed during archival. No 1.5.1 release was published.

**Original goal:** Get main honestly green, the repo and release namespace unambiguous, the shipped
code free of planning artifacts, and a release cut — so Sigra sits in a quiet, ready posture
where the next milestone can start whenever we choose.

**Thesis (post-1.0, maintenance-first):** Eleven consecutive feature/UI/CI milestones left a
real baseline debt that no single phase owned. Evidence gathered 2026-09-15: `ci-gate` is
intermittently red on `main` (the `Generated admin Playwright smoke` flake), which is the exact
mechanism that silently stranded releases in v1.45; GitHub Pages fails on *every* push; Hex
still resolves `{:sigra, "~> 1.0"}` to the phantom `1.20.0`; 28 planning tags share the tag
namespace with real release tags — the literal ADR-003 footgun, still being fed (`v1.47`,
`v1.48` were cut after the convention said stop); 171 planning-bookkeeping references sit in
`lib/` and `priv/templates/`, five of them dead `.planning/` paths including one that ships
into every adopter's project; and 18 PRs, 19 local branches, 31 remote branches, 3 stale
worktrees and 6 stashes have accumulated unpruned. This milestone is explicitly NOT a feature
or UI milestone. It pays the baseline down and cuts a release, so the next thesis-driven
milestone starts from a clean, trustworthy floor.

**Target features:**
- **Green main, honestly** — root-cause the intermittent `Generated admin Playwright smoke`
  flake (not a retry-wrap), fix the always-red `pages build`, close issue #231, and prove
  `ci-gate` green across consecutive pushes with live-run evidence rather than assertion.
- **Unambiguous release namespace + cut the release** — delete the 28 `v1.NN` planning tags
  and 11 `phase-238-*` proof tags, add a CI guard that rejects any non-SemVer `v*` tag
  (structurally closing ADR-003), retire the stray Hex `1.20.0` behind a gated operator step
  with pre/post verification and a real `{:sigra, "~> 1.0"}` adopter-resolution proof, and
  land the pending release.
- **Clean shipped surface** — strip planning bookkeeping (`Phase NN`, `D-NN`, `NNN-NN`,
  `.planning/` paths) from `lib/` and `priv/templates/`, prioritizing what renders on HexDocs
  and what ships into adopter projects. Keep genuine design rationale; drop the bookkeeping.
- **Clean git working state** — prune stale branches, worktrees and stashes; gitignore `.gsd/`
  and GSD scratch; resolve the `doc/llms.txt` tracked-while-ignored conflict; drop stray
  tracked artifacts.
- **Drain the queue** — merge the 10 Dependabot bumps, close the 8 stale phase/recapture PRs,
  and triage all 41 pending todos to keep / close / defer with recorded reasons.
- **Retire v1.47's dishonest debt** — TEST-01/02 as a recorded supersession decision (delete
  the orphaned `ExUnitTimingFormatter`, rewrite the contract test that currently blesses the
  regression), repair the skip manifest's citation of a parity guard that does not exist plus
  the `MAINTAINING.md` leg that rotted behind it, and bring Phase 232's composite action inside
  the supply-chain guards.

Phases continue from **236**. **Human-gated operator step** (inherent — Hex write-auth prompts
interactively): `mix hex.retire sigra 1.20.0 invalid`, scoped as an explicit runbook step, not
automation. **Explicitly out of scope:** the W-3/W-4 generated-auth runtime-proof lane (the
intended *next* milestone), admin/operator-UI iteration, pruning `.planning/` out of the repo,
BFG/filter-repo history slimming (the 645M `.git` is acknowledged and deliberately untouched),
and any new feature work.

## Previous State (2026-10-06)

**v1.48 CLEAN-BASELINE is archived as an internal override closeout.** It advanced the generated-
admin flake fix, release-tag namespace cleanup, adopter-surface ratchets, queue triage, and
fail-closed branch-prune tooling. Its closeout record preserves unfinished work: no 1.5.1 release
receipt, REPO-04 unsatisfied, and GREEN-04, GREEN-05, REL-05, and SURF-01 partial. The archive and
milestone audit are under `.planning/milestones/`.

**Hex status:** 1.20.0 is retired and the HexDocs root serves v1.5.0 documentation, but Hex still
reports `latest_stable_version: 1.20.0`. This closeout did not publish 1.5.1 and does not claim
that dependency resolution is repaired.

**v1.49 RELEASE-1.6.0 is now being initialized.** Phase numbering continues at 246. The selected
package target is the existing Release Please PR #224, proposing 1.6.0 from protected-main source;
the existing release checks and public state must be rechecked at execution time. The milestone also
honors SEED-011's explicit fast-follow commitment to verify and close generated confirmation defects
A and D in its first phase batch, with adjacent confirmed finding B included in the same generated-host
flow and test seam.

**Carryover boundaries:** Phase 245's 11 historical PR-base rows and 30 cleanup-history pairs remain
unresolved and out of scope absent new evidence. The Hex 1.20.0 resolver-ranking issue, remaining
SEED-011 findings, and unrelated auth/UI work are also out of scope.

**Repository baseline:** On 2026-10-06 there was one local worktree, on
`phase-244-playwright-measurement` at `94051d8c`, with inherited changes and no upstream. Fourteen
open PRs were visible, including #224 and ten Dependabot updates. Phase 247 will refresh this
inventory, classify every PR, and preserve/disposition the inherited worktree before release-source
work proceeds; this snapshot is not a substitute for that live check.

**Closeout inventory:** The read-only pre-close inventory recorded 175 dirty paths across phase
evidence, planning, docs, CI, and tests. The phase directories were moved intact into the v1.48
archive and checkpointed separately from the remaining mixed product/CI worktree. The current
branch has no upstream and was not treated as a PR candidate.

## State at v1.48 Start (2026-09-15)

**Milestone v1.47 CI-EFFICIENCY shipped 2026-09-15** as an `override_closeout`. Six phases
(230-235) cut PR wall-clock p50 from **27.3 minutes to 469 seconds (7m49s)** across n=52
authenticated runs — inside the `<720s` target and roughly 3.5x faster than baseline. The
nightly went from 0-pass/9-fail to an honest mix, `ci-gate` no longer counts `skipped` as
pass, and every Playwright consumer boots through one shared composite action across five
concurrent seams.

**It closed with two requirements unsatisfied, knowingly.** TEST-01 and TEST-02 are dead
code at HEAD: `ExUnitTimingFormatter` and `SIGRA_EXUNIT_TIMING_PATH` have zero references in
`.github/`, `scripts/`, or `mix.exs`. Phase 234-01 removed the wiring; the re-wiring commits
live only on the parked 235.1 branch. The Phase 233 contract test was rewritten to *require*
the replacement single-owner `mix ci` topology, so the guard now blesses the regression
instead of catching it — which is why Phase 233 re-verified green and the close-out re-audit
had to overrule it. The performance goal was met by that replacement design, so the
requirements were accepted as debt rather than re-litigated under close-out pressure.

**Hex publishing works; Hex *resolution* is still broken.** `sigra 1.5.0` is published
and tagged `v1.5.0` — the series is contiguous through `1.0.0 → 1.5.0`, and PR #224
(`chore(main): release 1.5.1`) is open and waiting. Two release-lane defects repaired in Phase
231 hold: `gate-ci-green` has a 75-minute job ceiling with 120 polling attempts, and the
HARD-02 `release-lane-rot` notifier self-heals its missing label. **But the stray `1.20.0` is
still `latest_stable_version` on Hex and is not retired**, so `{:sigra, "~> 1.0"}` resolves to
a phantom release; documented install lines are pinned as a zero-auth workaround. v1.48 takes
the retire as a gated operator step.

The adopted experience is now coherent end to end and proven from a fresh generated host —
install → migrate → register/confirm → grant → login → `/admin` → audit filter → revoke →
deny, with deterministic evidence in CI.

**The release-tag namespace is now guarded server-side and cleaned (Phase 238, REL-01/REL-02).**
GitHub tag ruleset `tag-namespace` is live and `active` with an empty bypass list:
`include: refs/tags/v*`, `exclude: refs/tags/v*.*.*`, one `creation` rule — so a two-segment
`v1.49` is rejected at push time while release-please's three-segment tags stay out of scope.
39 planning tags (28 `v1.NN` + 11 `phase-238-*`) were deleted from a committed allowlist with
each ref's pre-deletion SHA recorded; every GitHub Release still has a backing tag on origin.
**Two bounded caveats, stated rather than smoothed over.** Tier 1 (`tag_name_pattern`, a true
RE2 validator) is enterprise-gated and was rejected live with `HTTP 422` on this Free-tier repo,
so what shipped is a **shape guard, not a SemVer validator** — `v1.2.3.4`, `v1.a.b` and `v...`
all carry two dots and fall in the exclusion. And the guard is paired: `p19` asserts the
committed snapshot offline on every PR, while the live-vs-committed drift read runs only on the
post-merge `workflow_run` observer lane. That drift job first executed on 2026-09-17 and passed.

**What the next milestone should probably weigh.** The v1.46 audit's clearest signal is
that the auth-UI lane has thin *runtime* proof: exactly one generated auth surface (login,
no-passkeys) is ever rendered in a browser, so roughly 1,100 lines of template change rest
on source-string assertions (finding W-3). Finding W-1 is the receipt — a duplicate-label
defect the owner caught by eye survives one config flag away, and the fix shipped in PR #113
covered only one branch of a two-branch conditional. W-3 + W-4 (no axe run touches any
`sigra-auth-*` surface) are the coherent core of a follow-on auth-UI proof milestone.

**Baseline debt is the reason v1.48 exists.** Evidence gathered 2026-09-15: `ci-gate` is
intermittently red on `main` via a flaky `Generated admin Playwright smoke`, which is the same
mechanism that silently stranded releases in v1.45; `pages build` fails on every push; 28
`v1.NN` planning tags share the tag namespace with real release tags (the ADR-003 footgun, and
`v1.47`/`v1.48` were cut *after* the convention said stop); 171 planning-bookkeeping references
sit in `lib/` and `priv/templates/`, five of them dead `.planning/` paths including one that
ships into every adopter's project; and 18 PRs, 19 local branches, 31 remote branches, 3 stale
worktrees and 6 stashes are unpruned. The W-3/W-4 auth-UI runtime-proof lane remains the
intended milestone *after* this one.

<details>
<summary>v1.46 ADOPTER-EXPERIENCE — original milestone brief</summary>

**Goal:** Close the gap between “installed” and “confidently usable” with a secure first-admin path, a coherent neutral generated auth experience, correct and obvious audit filtering, and fresh-host proof backed by bounded human UI review.

**Thesis (post-1.0, adoption-first):** This is not another open-ended admin polish milestone. Repository evidence shows three concrete adopter-facing gaps: fresh hosts cannot complete first-admin setup without inventing a policy mechanism; generated auth markup still exposes DaisyUI-shaped/inferred styling semantics despite the existing `sigra-auth` brand layer; and the admin audit quick filters submit duplicate keys and can silently fail. Fixing those together turns the demo and generated-host harness into a trustworthy first-hour adoption path while preserving Sigra's hybrid ownership model.

**Target features:**
- **Secure first-admin closure** — a generated, host-owned persisted grant seam and explicit `mix sigra.admin.*` workflow, with no first-user inference, browser bootstrap, password-on-CLI, or customized-policy overwrite.
- **Neutral generated auth contract** — semantic `sigra-auth-*` markup for auth, recovery, invitation acceptance, and account-security flows; Light/Dark/System; host identity first; Tasklane `vt-*` and admin `sg-*` kept in their existing ownership lanes.
- **Audit truth and security parity** — one source of URL truth per audit filter, visible applied state, and generated-host impersonation denial parity for all sensitive operations.
- **Human-guided generated-host proof** — representative direction, coherence, and fresh-adopter review gates over the existing deterministic v1.44 evidence/Playwright substrate rather than a second harness.

Phases continue from **224**. Explicitly deferred: wholesale admin redesign, host product/organization reskin, generic UI component library, automatic adopter-file rewrites, SCIM, runtime auth-prefix/schema helpers, Playwright sharding, email-theme expansion, and the operator-deferred Hex `1.20.0` retirement.

</details>

## Latest Shipped Milestone: v1.47 CI-EFFICIENCY (shipped 2026-09-15 — override_closeout)

Delivered across 6 phases (230-235): the design-gallery snapshot split that took the sole PR
critical-path job off its heaviest step while keeping a11y assertions on every PR;
`admin_eval_render` demoted off PR and given back a hard non-PR signal; a revived, honest
nightly; a fail-closed honest-skip verdict that refuses to count an unmanifested `skipped`
as a pass; one shared `example-playwright-boot` composite action behind five concurrent
matrix seams converging on the unchanged protected context; SHA-pinned release workflows with
mutation coverage and weekly Dependabot; `mix ci` as the executable local/PR parity path; and
a sealed, signed, source-complete 52-run population closing FAST-01 alongside a fail-closed
93-row GATE-05 ownership ledger.

**21/24 requirements satisfied.** TEST-01/TEST-02 unsatisfied and TEST-03 partial (see
Current State); 46 open artifacts acknowledged and deferred at close. Five audit-surfaced
findings were filed as todos rather than fixed at close: the orphaned timing machinery, a
skip-manifest citation of a parity guard that does not exist (plus the `MAINTAINING.md` leg
that rotted behind it), the GATE-05 ledger's Playwright-only scope and its disagreement with
the skip manifest, Phase 232's composite action sitting outside both supply-chain guards, and
an isolated `admin_eval_render` red that notifies nobody.

Full detail in `milestones/v1.47-ROADMAP.md`; findings in `milestones/v1.47-MILESTONE-AUDIT.md`.

<details>
<summary>v1.47 CI-EFFICIENCY — original milestone brief</summary>

**Goal:** Cut PR wall-clock from ~29.5m to under 12m and make every remaining gate honest — by *executing* the already-written SEED-005 audit rather than re-running it.

**Status:** Phase work complete — 6/6 phases and 67/67 plans finished. Phase 235 verified the authenticated source-complete FAST-01 result at n=52 / p50=469 seconds and preserved the independent 93-row GATE-05 ownership proof. Ready for milestone closeout.

**Target features:**
- **Reclaim the critical path** — design-gallery snapshots off the PR gate (a11y assertions stay), `admin_eval_render` demoted to non-PR, a `concurrency:` block, path filters, cached Playwright browsers, and `timeout-minutes` on every job.
- **Make red mean something again** — revive the nightly (0 pass / 9 fail for weeks) and fix the two checks that report green while verifying nothing: `generated_admin_playwright_smoke` skipped on every PR behind a long-merged branch name, and `ci-gate` counting `skipped` as pass.
- **Execute the orphaned audit phases** — `storageState` for the design boards (−6 to −7.5 min, zero coverage loss), Playwright per-shard DB parallelization, library shard economics, and the hygiene/DX tail (`mix ci` completeness, action SHA pinning, Dependabot mix+npm, deduplicated boot prelude).
- **Prove no coverage was lost** — an explicit before/after inventory of which specs run on PR vs main vs nightly, verified by running CI rather than reading YAML.

**Key context:** `.planning/research/SEED-005-CICD-AUDIT-2026-06-20.md` is a finished audit with a prioritized Phase 198→203 sequence; only 198 partially ran because v1.41 reused phase numbers 199–204. It was re-verified accurate on 2026-07-28 (it named `design_gallery` at ~700s; measured 734s). SEED-005's verbatim scope guardrails bind: keep high-value gates, cut only lowest-signal/flaky with evidence, never trade trust for speed, cache correctly, keep it simple. Target is the `<12m` bar v1.40 set (38.6m → 22.1m, −43%), missed, and disclosed honestly.

Phases continue from **230**. Explicitly deferred: credo, dialyzer and mix_audit as new gates; the `async: false` posture (contract-locked by `phase_153_infra_stability_contract_test.exs`); larger or self-hosted runners; and the Hex `1.20.0` retire.

</details>

## Previous Shipped Milestone: v1.46 ADOPTER-EXPERIENCE (shipped 2026-07-27 — override_closeout)

Delivered across 6 phases (224–229): a host-owned persisted platform-admin grant with an
explicit `mix sigra.admin.*` workflow replacing all first-user/email-domain inference;
generated-host impersonation denial parity across 10 sensitive operations; a bounded
semantic `sigra-auth-*` vocabulary propagated through every auth entry, recovery, and
account-security surface; audit filters repaired to submit one effective value each with
shareable presets and a labeled Active-filters region; and a fresh-host acceptance smoke
that proves the whole journey in CI.

Full detail in `milestones/v1.46-ROADMAP.md`; findings in `milestones/v1.46-MILESTONE-AUDIT.md`.

## Previous Shipped Milestone: v1.45 RELEASE-CURRENCY (shipped 2026-07-11 — override_closeout)

**Shipped 9/11 requirements.** The substantive release IS live: Sigra is current on Hex — `v1.2.0` then `v1.3.0` published (contiguous after `v1.1.0`), so adopters now receive three milestones (v1.42/43/44) of shipped work. The publish gate was unblocked (PUB-01), the release lane hardened against silent rot (HARD-01/02: PR-visible/loud-red signal + shared find-or-create issue notifier + verified auto-publish path + runbook), and the ship-honest generated-host debt paid down (SHIP-01/02/03). Archived: `milestones/v1.45-{ROADMAP,REQUIREMENTS}.md`. No `v1.45` git tag (Hex-collision convention — a `v1.45` tag is the exact ADR-003 footgun).

**Deferred at close (override_closeout):** Phase 223 (PUB-04 retire stray Hex `1.20.0` + PUB-05 adopter-resolution proof + PROOF-01 currency trust bundle) — all blocked on the operator/interactive Hex retire, which the owner deferred indefinitely (near-zero adoption; Hex 2.5.0 blocks programmatic retire). Non-blocking: the CI gate is green regardless via the `1.3.0` pin. Resume `/gsd-execute-phase 223` after the retire lands. **Root cause of the phantom `1.20.0`** captured in ADR 003 (`.planning/decisions/003-hex-release-versioning-no-tag-derived-publish.md`) — an early publish pipeline derived the Hex version from any `v*` git tag; already structurally closed.

**Original goal (as set):** Get Sigra current and trustworthy on Hex — fix the upgrade-smoke blocker, publish v1.2.0 + v1.3.0, retire the stray 1.20.0, and harden the release lane so a red gate can't silently strand a release again — so adopters can `mix deps.update` and actually receive three milestones (v1.42/43/44) of shipped work.

**Thesis (post-1.0, maintenance-first):** After ten consecutive admin-UI/brand/DS/stabilization milestones (v1.34–v1.44), the operator UI is the most-iterated surface in the repo and the v1.44 ratchet harness makes further polish cheap — so more UI is not the highest-value work. The highest-leverage move is a short maintenance/trust lane that fixes a concrete adopter-facing gap: **Hex is stuck at v1.1.0.** v1.2.0 + v1.3.0 are git-tagged and GitHub-released but were never published because release-please's auto-publish is gated on `ci-gate`, which has been red on every push to `main` since 2026-07-03 due to a **push/schedule-only (PR-invisible)** `Upgrade smoke` `<.button type>` warning-as-error. Two structural weaknesses this exposed: a merge-blocking-quality gate that's invisible on PRs rotted unnoticed, and release-please's auto-publish fails silently when that gate is red. This milestone unblocks the publish, gets the Hex series contiguous, and hardens the lane against silent rot — explicitly NOT a feature or UI milestone.

**Target features:**
- **Unblock the publish gate** — resolve the `<.button type>` upgrade-smoke warning-as-error (lib + installer template + example in parity, golden fixture re-blessed) so the `Upgrade smoke` job and thus `ci-gate` go green on push-to-`main`.
- **Get current on Hex** — publish v1.2.0 then v1.3.0 (contiguous v1.1.0 → v1.2.0 → v1.3.0), retire the stray `1.20.0` so `latest_stable_version` resolves to the real GA, and verify a clean adopter `{:sigra, "~> 1.0"}` / `mix deps.update` resolution.
- **Release-lane hardening (no-silent-rot)** — make the `Upgrade smoke` gate PR-visible (or red-`main` alerting) so it can't rot unnoticed, and verify release-please auto-publish fires end-to-end — or fails *loudly* — when a release is cut on a green gate.
- **Ship-honest generated-host debt** — fold in the security-adjacent installer `scope:` fix on `save_passkey_name` (WR-01, defense-in-depth loss in generated hosts) + golden re-bless, and the small nits (WR-02 passkey-confirm copy drift, `app.css` corruption-guard false-negative, `up.sh --help` truncation), since this code ships to every adopter.

Phases continue from **221**. **Human-gated operator steps** (inherent — Hex write-auth prompts interactively, cannot be agent-run): `mix hex.retire 1.20.0` and the final publish dispatch — scoped as explicit runbook steps, not automation. **Deferred / out of scope:** FEAT-01/02/03 (config/installer features — a later feature milestone), CI-perf sub-12m stretch (SEED-005), further admin/auth UI work, generic GA re-attestation.

## North Star (milestones)

Milestone scoping for GSD (`/gsd-new-milestone`, `/gsd-plan-phase`) should prefer work that advances these outcomes; defer open-ended polish unless it is tied to adoption, operator trust, or concrete risk.

- **Production-viable by default** — Optional integrations and limitations stay honest in package metadata and docs; merge-blocking CI and documented evidence (README production readiness, `MAINTAINING.md`, GA / audit artifacts) are the trust surface, not marketing claims.
- **Clear integration path** — `mix sigra.install`, generator output, introductory guides, upgrade stubs, and companion seams (with explicit non-goals where Sigra stops) so teams can adopt without reverse-engineering the library.
- **Great DX on happy path and rough edges** — First-run success, predictable errors, migrations, audit expectations, and maintainer operations are first-class, not afterthoughts.

**GSD use:** When a phase or milestone proposal does not clearly move one of the bullets above, treat it as lower priority unless it closes a documented adoption gap or security/audit risk.

**GSD preference:** When the user delegates architecture or product tradeoffs, default to researched decisive recommendations and only escalate choices that materially alter the security model, the public/semver contract, or the generated-host contract. Implementation-level forks should usually be resolved by the agent without reopening broad decision loops. Repo default: discuss-phase should run assumption-first, do codebase, prompt, and relevant primary-source prior-art research before questioning, synthesize one cohesive recommendation set, and ask only when no clear winner remains after narrowing. Treat this as the default for future discuss/research/planning work unless the user explicitly asks to stay in brainstorming mode.

## Post-1.0 Operating Posture

After `v1.32 RELEASE-ADOPTION` closes and Sigra's real Hex `1.32.0` release is cut, treat the library as broadly feature-complete for the expected Phoenix authentication-library surface. The default future posture is maintenance, release support, adopter feedback, and selective strategic building — not another open-ended feature treadmill.

Future milestones should begin from this assumption:

- **Release-grade until evidence says otherwise** — do not re-litigate "are we done?" at every milestone. Ask what concrete risk, adopter pain, or strategic opportunity justifies new work.
- **Maintenance first** — prioritize regressions, security/trust findings, upgrade issues, docs corrections, CI/release failures, and adopter-reported friction.
- **Strategic bets only by thesis** — new capability work should have a clear product thesis, ecosystem signal, or contract gap. Good examples: a real adopter integration need, a security model improvement, or a narrowly scoped ecosystem wedge.
- **Polish is not default roadmap** — super-polish, broad UI redesign, compliance theater, hosted-control-plane imitation, SCIM/directory sync, generic authorization policy, and new auth primitives stay deferred unless explicitly promoted by evidence.
- **Quieter future planning** — agents should make decisive recommendations from repo evidence and ask fewer broad questions. Escalate only decisions that materially alter the security model, public/semver contract, generated-host contract, or post-1.0 strategic direction.

## Latest Shipped Milestone: v1.43 STABILIZE (shipped 2026-07-03)

**Shipped via PR #67** (merge commit to origin/main). 3 phases (213-215), 11 plans, 18 tasks. Phase 215 terminal-ratification served as the milestone audit — 9/9 must-haves verified, deferred-items ledger reconciled (RATIFY-01), all 5 required CI checks green on the merged PR. Outcome: latest-Phoenix compatibility restored (phx.new ≥1.8.8, 1.8.7 pin dropped), real-bug/robustness/review debt cleared (Oban guard, IDOR guard, app.css corruption + CI guard, Chimeway.Repo + `:upgrade` skip, panel-schema-check retired, stray v1.20.0 tag deleted), and the foundation proven green (library 2404/0, example 323/0). Also completed the overdue v1.42 phase-dir archive-move (205-212 → milestones/v1.42-phases/). No git tag (internal milestone). Deferred beyond v1.43 (→ next admin/operator-UI + feature milestone): UI-01/02 demo nits, FEAT-01/02/03 config/installer features, SEED-005/006 CI-perf — see STATE.md "Acknowledged at v1.43 close". Hex `1.20.0` retire still owner-manual.

**Goal (as set):** Prove the foundation is green and trustworthy, unblock adopters on the latest Phoenix, and clear accumulated real-bug / robustness / review debt — no new features, no UI redesign — so the next milestone can be a clean-base admin/operator UI cleanup & feedback pass.

**Thesis (post-1.0 posture):** After nine consecutive admin-UI / brand / design-system milestones (v1.34–v1.42), the operator UI is the most-iterated surface in the repo and locked at award-grade Tier-2. Before pouring more effort into UI on top, take one short maintenance/hardening lane to prove health and pay down the real debt sitting in the deferred-items ledger. This is explicitly a stabilization lane — not a feature or design milestone. UI-adjacent nits and new config/installer features are deferred by design: the UI-adjacent ones roll into the following UI cleanup milestone (done with fresh eyes there); the features wait for a thesis-driven feature milestone.

**Target features:**
- **Health proof + clean local signal** — full library + example suite and CI green end-to-end; resolve the `Chimeway.Repo` missing-DB startup noise so local `mix test` is a trustworthy release signal.
- **Latest-Phoenix forward-compat (SEED-004)** — fix the generated-host `<.button type=…>` compile failure against phx.new ≥1.8.8 across generated templates and drop the 1.8.7 CI pin.
- **Real-bug / robustness / review debt clear** — Oban-enqueue-when-compiled-but-unsupervised guard; the deferred phase-200 + phase-209 code-review items (incl. the unwired `panel-schema-check.sh`); the stray Hex `1.20.0` version-ranking wart; the demo `app.css` orphaned-comment corruption (silently drops the next CSS rule — would bite the UI work if left).

Phases continue from **213**. **Deferred to the next (UI) milestone or later:** config/installer features (runtime auth-prefix override, `mix sigra.migrate` schema helper, white-label auth/email theming); UI-adjacent demo nits (demo-DX polish, Tasklane rebrand residuals); CI-perf (Playwright per-shard DB / SEED-005); future-bet seeds (SEED-001 GA human-UAT, SEED-002 audit atomicity, SEED-003 auth copy/locale, SEED-007 secret_key_base compile-env).

## Latest Shipped Milestone: v1.42 ADMIN-DS-ELEVATION

**Shipped:** 2026-07-02 (Phases 205-212, 36 plans, 52 tasks) · 15/15 requirements satisfied · milestone audit `tech_debt` (0 critical blockers, 4 Low-severity debt items) · merged via PR #63 (fast-forward to origin/main) · no git tag (D-09).

Elevated the whole generated admin/operator design-system fractal (L0 tokens → L1 components → L2 groups → L3 pages → L4 flows) to award-grade Tier-2 — all 36 quality-ledger cells read bare `2`, locked forward-only by the monotonic guard — and shipped a reusable adversarial persona/JTBD judge instrument (rubric + 8 per-surface scored review docs + roll-up panel + IA diagnostic). Two inserted phases closed the ship honestly: **208.1** fixed ~15 never-CI-validated admin Playwright behavioral failures, and **212** reconciled the origin/main `impersonation-banner` canary (WCAG-fix preserved), gated the 3 persona-flow specs in an executing CI job (FLOW-01), and un-skipped the generated-host runtime smoke (GATE-02) before the merge.

Archives:
- [`.planning/milestones/v1.42-ROADMAP.md`](milestones/v1.42-ROADMAP.md)
- [`.planning/milestones/v1.42-REQUIREMENTS.md`](milestones/v1.42-REQUIREMENTS.md)
- [`.planning/milestones/v1.42-MILESTONE-AUDIT.md`](milestones/v1.42-MILESTONE-AUDIT.md)

**Original milestone goal:** Drive the *building blocks* of the generated admin/operator design system to award-grade (Tier-2) — every L1 component and every L2 meta-component group — then run an adversarial persona/JTBD judgment pass over all pages to kill info-dump and reach deliberate, internally-coherent, Apple-like IA; ratchet every remaining ledger cell (token layer, `user-sessions` page, 3 persona flows) to Tier-2, forward-only via the existing monotonic guard.

**Thesis (post-1.0 posture):** v1.41 ADMIN-UX-ELEVATION elevated the heavy *page compositions* (L3) — 7/8 pages are Tier-2 — but the components (L1, all 13) and meta-component groups (L2, MG-1..MG-11) the brief is explicitly about are still Tier-1, as are the L0 token layer and the 3 L4 flows. This milestone is the **building-blocks-up complement**: systematically elevate components → groups, then judge pages from the user's lens, so the whole fractal reaches Tier-2. The new durable deliverable is a **reusable adversarial persona/JTBD judge instrument** (rubric + per-surface scored review docs cited in the ledger) that formalizes judgment-level review without becoming a flaky CI gate.

**Target features:**
- A committed, re-runnable **adversarial persona/JTBD judge instrument** (3 lenses: platform admin / support investigator / org admin; fixed questions: "is each element earning its place / is the IA muddy / is this redundant-coherent-least-surprising"), plus a deepened `/admin/_design` gallery rendering groups in real page configurations and an up-front IA diagnostic.
- **Component + group elevation**: all 13 L1 components and all 11 L2 meta-component groups to Tier-2 — on-brand color/type/spacing/radius/shadow/motion in light/dark/system, full interaction states, mobile-first, accessible, on-brand microcopy; evaluated on their own merit and in real configurations.
- **Judgment page pass + remaining cells**: kill info-dump/redundancy/verbosity across all 8 pages under the monotonic guard, elevate the `user-sessions` page and the 3 persona flows to Tier-2, then terminal ratification (every cell `2`, baselines recaptured, allowlists empty, generated-host parity proven).

Phases continue from **205** (205 foundation → 206/207 components → 208 groups → 209 page judgment → 210 user-sessions + flows → 211 ratification). Plan: `~/.claude/plans/design-system-stress-test-steady-kazoo.md`.

## Previous Shipped Milestone: v1.41 ADMIN-UX-ELEVATION (shipped 2026-06-27)

**Goal:** Streamline the highest-impact generated admin/operator pages to award-grade (Tier-2) quality — deliberate, JTBD-first, internally coherent, mobile-first, accessible (WCAG 2.2 AA), on-brand in light/dark/system — and ratchet them forward-only via the existing quality-ledger monotonic guard so quality can only ever increase.

**Thesis (post-1.0 posture):** v1.39 DS-COHERENCE built the grading machinery (component gallery, quality ledger, monotonic guard, Playwright baselines) and *audited* every surface, but deliberately did not refactor the real page compositions — so the assembled admin pages still read like info-dumps (e.g. `user_show_live.ex` stacks 9 panels; `users_index_live.ex` splits its filter UI across 3 blocks). The quality ledger already defines **Tier 2 = "Award-grade"** and v1.39 explicitly left it undeclared "for a future milestone." This is that milestone: a page-by-page streamlining pass that ratchets the heaviest surfaces Tier 1 → Tier 2. Treats the distributed admin `sg-*` design system and generated-host admin contract as the surface under improvement.

**Target features:**
- Make **Tier-2 "Award-grade" objectively earnable** — extend the quality ledger + monotonic guard + fractal scorecard with measurable proxies (motion-token conformance, overlay-open axe-clean, desktop↔mobile content-equivalence, focus-trap/restore APG gates, glossary-clean microcopy, density rhythm) — plus **stress-fixtured demo seed data** (a ≥25-event persona that unblocks pagination, list-scale users, long-string/UUID overflow, multi-session/multi-org breadth).
- **Deep page elevation** of User Detail (`user_show_live.ex`), Users Index (`users_index_live.ex`), and the Audit surfaces (`audit_index_live.ex` + `audit_user_live.ex`): real IA/interaction restructuring within host extension seams, purposeful micro-interactions, on-brand microcopy, proven across the full viewport/theme/state matrix.
- **Consistency propagation** to the lean Overviews, the Branding workbench, and the `/admin/_design` gallery (no net-new surfaces; "same job → same component"), followed by terminal ratification with zero regressions (recaptured baselines, monotonic guard green, generated-host parity proven).

Phases continue from **199** (intended shape: 199 foundation → 200 User Detail → 201 Users Index → 202 Audit → 203 propagation → 204 ratification). Plan: `~/.claude/plans/design-system-stress-test-nifty-spring.md`.

## Latest Shipped Milestone: v1.40 CI-PERF

**Shipped:** 2026-06-21 (Phases 193-198, 20 plans) · 18/18 requirements satisfied · milestone audit `tech_debt` (no critical blockers; deferred items acknowledged in STATE.md)

A maintenance/trust (CI/DX) lane: cut PR CI wall-clock by attacking the three long poles (`example_playwright_smoke`, `library_tests`, `library_tests_dep_off`) without weakening coverage, determinism, or trust. **Result: PR wall-clock 38.6m → 22.1m avg (−43%, n=3), 0 flakes introduced, 5 required-check names byte-stable.** Banked the gratuitous-`needs`-edge drop + rgb de-flake (193), corrected caching + folded micro-guard jobs into `fast_checks` (194), 2-shard `library_tests` + slim dep-off subset (195), a PR-fast vs nightly-broad trigger split under one stable `ci-gate` (196), deterministic Playwright readiness + a hard-re-gated design-gallery with self-hosted webfont + in-CI recapture job (197), and a documented `mix ci` PR-gate mirror + before/after acceptance evidence (198). The aspirational `<12m` fast-path stretch was **not** reached (binding floor is `example_playwright_smoke` ~22m; Playwright job sharding deferred) — disclosed honestly in `198-ACCEPTANCE.md`.

Archives:
- [`.planning/milestones/v1.40-ROADMAP.md`](milestones/v1.40-ROADMAP.md)
- [`.planning/milestones/v1.40-REQUIREMENTS.md`](milestones/v1.40-REQUIREMENTS.md)
- [`.planning/milestones/v1.40-MILESTONE-AUDIT.md`](milestones/v1.40-MILESTONE-AUDIT.md)

## Previous Shipped Milestone: v1.39 DS-COHERENCE

**Shipped:** 2026-06-19 (Phases 184-192) · 42/42 requirements satisfied · Phase 192 terminal ratification gate green (no separate milestone audit needed)

Turned the strengthened v1.38 brand into a systematically audited, award-grade admin/operator design system — graded *fractally* (tokens L0 → components L1 → meta-component groups L2 → page compositions L3 → operator flows L4) — and shipped it to real adopters by closing the admin-CSS distribution gap (the `sg-*` system now ships from the installer to generated hosts as `sigra_admin.css`, with merge-blocking byte-parity and a styled generated-host proof). The whole sweep is governed by a re-runnable quality-tier ledger + merge-blocking monotonic guard, so a re-run starts from "current = ratified" and quality only moves forward.

Archives:
- [`.planning/milestones/v1.39-ROADMAP.md`](milestones/v1.39-ROADMAP.md)
- [`.planning/milestones/v1.39-REQUIREMENTS.md`](milestones/v1.39-REQUIREMENTS.md)

## Previous Shipped Milestone: v1.38 BRAND-V2

**Shipped:** 2026-06-13 (Phases 178-183) · published `v1.1.0` to hex.pm · milestone audit passed

Pressure-tested the v1.35 brand system with a fresh 14-section audit v2 and elevated the Sigra identity to the ratified **D4 Linked Rail** logo system (Space Grotesk 700, ember rail-block tittle + linked g-tail), propagated coherently across `brandbook/`, installer templates, and the example app under unchanged filenames — with sg-* token sync, Playwright baseline recapture, and a clean hygiene gate.

Archives:
- [`.planning/milestones/v1.38-ROADMAP.md`](milestones/v1.38-ROADMAP.md)
- [`.planning/milestones/v1.38-REQUIREMENTS.md`](milestones/v1.38-REQUIREMENTS.md)
- [`.planning/milestones/v1.38-phases/`](milestones/v1.38-phases/)

## Previous Shipped Milestone: v1.37 AUTH-BRANDING-WHITELABEL

**Shipped:** 2026-06-07 (Phases 173-177) · 16/16 requirements satisfied · milestone audit passed

Sigra's generated authentication forms and emails now carry a production-ready default brand treatment, support Light/Dark/System modes, and expose a structured white-label path for teams that want polish without becoming designers. Adopters can configure branding through code/config, persist a global profile from the generated admin UI, or take full control by editing the generated auth component and scoped CSS.

Archives:
- [`.planning/milestones/v1.37-ROADMAP.md`](milestones/v1.37-ROADMAP.md)
- [`.planning/milestones/v1.37-REQUIREMENTS.md`](milestones/v1.37-REQUIREMENTS.md)
- [`.planning/milestones/v1.37-MILESTONE-AUDIT.md`](milestones/v1.37-MILESTONE-AUDIT.md)
- [`.planning/milestones/v1.37-phases/`](milestones/v1.37-phases/)

### Just shipped: v1.37 AUTH-BRANDING-WHITELABEL

- added `Sigra.Branding.Profile` and `Sigra.Branding` as the canonical auth/email branding contract
- generated `sigra_brand_profiles` persistence with configured auth-schema prefix support and missing-table fallback
- generated `SigraAuthComponents` plus scoped `sigra_auth.css` for branded Light/Dark/System auth defaults
- wrapped generated login, registration, reset, confirmation, MFA, sudo, settings, OAuth settings, and invitation auth surfaces
- added `/admin/auth-branding` with `sg-*` admin UI controls, auth preview, email preview, save, and reset flows
- updated generated transactional emails to use profile-driven sender, reply-to, logo/product name, CTA, and footer links
- documented default, white-label, code-config, admin-config, and full-custom paths in README, installation guide, ExDoc, and recipe docs
- proved generated-host behavior through focused tests, docs warnings-as-errors, diff hygiene, and browser smoke

## Previous Shipped Milestone: v1.36 ADMIN-BRAND-THEME-POLISH

**Shipped:** 2026-06-06 (Phases 168-172) · 14/14 requirements satisfied · milestone audit passed

Sigra's generated admin UI now carries the ratified Rail Accent brand treatment in the shell and supports explicit Light, Dark, and System modes without leaking admin theme state into global DaisyUI theming. The milestone also captured durable admin UI principles for future agents, tightened the admin design contract, refreshed intentional browser baselines, and proved generated-host parity through the acceptance smoke.

Archives:
- [`.planning/milestones/v1.36-ROADMAP.md`](milestones/v1.36-ROADMAP.md)
- [`.planning/milestones/v1.36-REQUIREMENTS.md`](milestones/v1.36-REQUIREMENTS.md)
- [`.planning/milestones/v1.36-MILESTONE-AUDIT.md`](milestones/v1.36-MILESTONE-AUDIT.md)

### Just shipped: v1.36 ADMIN-BRAND-THEME-POLISH

- promoted the Rail Accent mark into generated/example/golden admin shell chrome and removed placeholder-brand treatment
- exposed Light, Dark, and System modes in admin chrome with local persistence, early boot, system fallback, radiogroup keyboard behavior, and no global DaisyUI `data-theme`
- added logo and selected-control tokens that keep brand contrast correct across light/dark/forced modes
- tightened mobile safe-area spacing, long-title wrapping, filter accenting, and command palette job copy
- added `guides/reference/admin-ui-principles.md` and linked it from `CLAUDE.md`, root `AGENTS.md`, and `test/example/AGENTS.md`
- added focused browser coverage for theme behavior and refreshed four intentional admin checkpoint baselines under the snapshot canary guard

## Previous Shipped Milestone: v1.35 BRAND-SYSTEM-PRESSURE-TEST

**Shipped:** 2026-06-05 (Phases 161-167) · 20/20 requirements satisfied · milestone audit passed · Option A Core Rails ratified

Sigra has source-controlled brand collateral that makes its existing OSS/devtools posture buildable without redesign churn. The first pass extracted the repo's strongest inherited brand truth — production-minded Phoenix auth, library-owned security-sensitive behavior, generated host-owned code, and explicit boundaries — into a self-contained `brandbook/`. Phase 167 repaired the missing human logo review by presenting five directions and ratifying Option A: Core Rails.

Archives:
- [`.planning/milestones/v1.35-ROADMAP.md`](milestones/v1.35-ROADMAP.md)
- [`.planning/milestones/v1.35-REQUIREMENTS.md`](milestones/v1.35-REQUIREMENTS.md)
- [`.planning/milestones/v1.35-MILESTONE-AUDIT.md`](milestones/v1.35-MILESTONE-AUDIT.md)
- [`.planning/milestones/v1.35-phases/`](milestones/v1.35-phases/)

### v1.35 status

- committed `brandbook/pressure-test-audit.md` with the requested 14-section critical audit and KEEP/TIGHTEN/REWORK/ADD/REMOVE judgment
- committed `brandbook/brand-book.md` with brand DNA, positioning, voice system, microcopy, landing/docs blueprint, accessibility rules, and artifact policy
- added `brandbook/tokens.json` and `brandbook/tokens.css` for raw palette, semantic roles, typography, spacing, radius, borders, focus, code, callouts, and states
- ratified Option A Core Rails across SVG logo collateral, favicon, social card, HTML brandbook, and brand guidance
- retained `brandbook/logo-options/` with five distinct SVG logo directions and review notes as history
- added `brandbook/index.html`, a directly openable static HTML brandbook with no build step, CDN, web font, runtime dependency, or raster-heavy payload
- completed final JSON/SVG/HTML/browser/axe/file-size/git hygiene verification after logo ratification

## Previous Shipped Milestone: v1.34 ADMIN-UI-COHERENCE

**Shipped:** 2026-06-05 (Phases 154-160) · 25/25 requirements satisfied · milestone audit passed

Sigra's generated admin UI is now a coherent, needs-led operator journey instead of a set of individually polished screens. The milestone established a shared `Sigra.Admin.Components` contract, migrated all 6 admin screens to same-job -> same-component conventions, hardened the Overview and Audit evaluator paths, enriched deterministic demo data, and ratified the surface through Playwright/axe/admin-generated parity gates.

Archives:
- [`.planning/milestones/v1.34-ROADMAP.md`](milestones/v1.34-ROADMAP.md)
- [`.planning/milestones/v1.34-REQUIREMENTS.md`](milestones/v1.34-REQUIREMENTS.md)
- [`.planning/milestones/v1.34-MILESTONE-AUDIT.md`](milestones/v1.34-MILESTONE-AUDIT.md)
- [`.planning/milestones/v1.34-phases/`](milestones/v1.34-phases/)

### Just shipped: v1.34 ADMIN-UI-COHERENCE

- published the admin design contract and canonical component jobs/archetypes
- built `Sigra.Admin.Components` and migrated all 6 admin screens away from private duplicate UI fragments
- reworked Global/Org Overview into needs-led front doors with skeleton loading, a single prominent risk alarm, verb-first task cards, and demoted posture/capability strips
- reconciled audit surfaces with mobile layouts, shared audit rows, consistent filters, and new `user-audit` checkpoint coverage
- enriched deterministic demo seeds so previously empty/risk states render for evaluators
- ratified the milestone with 3-project Playwright compare mode, dark WCAG-AA baseline updates, snapshot canary guard, ExUnit component goldens, and admin-generated parity

## Previous Shipped Milestone: v1.33 POST-1.0-MAINTENANCE-AND-STRATEGIC-BETS

**Shipped:** 2026-06-02 (Phases 150–153) · 10/10 requirements satisfied · milestone audit passed

Sigra has shifted into a post-1.0 stewardship posture: maintainer triage and template-update communication are documented, the toolchain and Hex dependencies are synced, strategic bets are gated by concrete adopter demand, and the live Postgres test harness is stabilized through a shared SQL Sandbox owner-per-test pattern.

Archives:
- [`.planning/milestones/v1.33-ROADMAP.md`](milestones/v1.33-ROADMAP.md)
- [`.planning/milestones/v1.33-REQUIREMENTS.md`](milestones/v1.33-REQUIREMENTS.md)
- [`.planning/milestones/v1.33-MILESTONE-AUDIT.md`](milestones/v1.33-MILESTONE-AUDIT.md)
- [`.planning/milestones/v1.33-phases/`](milestones/v1.33-phases/)

### Just shipped: v1.33 POST-1.0-MAINTENANCE-AND-STRATEGIC-BETS

- formalized maintainer issue triage, bug prioritization, and generated-host template-update communication in maintainer/release surfaces
- updated the Erlang/OTP toolchain target and Hex dependency lockfile while preserving the existing compatibility proof surface
- created the v1.33 strategic-bet evaluation gate so SCIM, `sigra_lockspire`, and Threadline correlation stay deferred unless concrete adopter demand overrides maintenance-first defaults
- stabilized the library live-DB test harness with `Sigra.Test.PostgresCase`, SQL Sandbox manual mode, owner-per-test rollback cleanup, and isolated query-index scratch storage
- closed the stale audit blocker from the earlier connection-exhaustion finding; focused Phase 153 proof passes with 107 tests and 0 failures

## Previous Shipped Milestone: v1.30 TRUST-HARDENING

**Shipped:** 2026-05-29 (Phases 137–140)

Sigra carries legible operator trust: a single canonical answer to optional-dependency availability, a one-command operator diagnostic, and companion-recipe contracts that cannot silently drift.

Archives:
- [`.planning/milestones/v1.30-ROADMAP.md`](milestones/v1.30-ROADMAP.md)
- [`.planning/milestones/v1.30-REQUIREMENTS.md`](milestones/v1.30-REQUIREMENTS.md)
- [`.planning/milestones/v1.30-MILESTONE-AUDIT.md`](milestones/v1.30-MILESTONE-AUDIT.md)

### Just shipped: v1.30 TRUST-HARDENING

- shipped `Sigra.OptionalDeps` SOT (OD-01/OD-02): 9 `*_available?/0` predicates + config-driven `encryption_active?/1`; ~29 scattered `Code.ensure_loaded?` guards consolidated across 17 delegation sites with zero runtime behavior change
- shipped `mix sigra.doctor` (DR-01/DR-02): nine-feature optional-dep matrix with actionable hints, four boot-wiring hard-fail checks, and a non-zero CI gate
- shipped the merge-blocking companion-lib recipe-contract fixture (RCT-01), plus Lockspire/Rulestead sister-repo contract verification (RCV-01/RCV-02)
- shipped deprecation hygiene (DEPR-01/DEPR-02): Hex-SemVer removal targets and migration notes for both live `@deprecated` functions
- landed the PROOF-01 eight-gate proof bundle and DOC-01 docs alignment

## Previous Shipped Milestone: v1.29 SUITE-INTEGRATION

**Shipped:** 2026-05-29 (Phases 131–136)

Sigra now composes cleanly with the rest of the szTheory OSS suite: a first-class, optional-dep-safe Threadline audit forwarder (the milestone's only new library code), recipe coverage for the five other companion libraries, and a coherent suite-narrative entry point — without owning any sister library's roadmap and without re-landing the orphaned Phase 111/114 Mailglass adapter.

Archives:
- [`.planning/milestones/v1.29-ROADMAP.md`](milestones/v1.29-ROADMAP.md)
- [`.planning/milestones/v1.29-REQUIREMENTS.md`](milestones/v1.29-REQUIREMENTS.md)
- [`.planning/milestones/v1.29-MILESTONE-AUDIT.md`](milestones/v1.29-MILESTONE-AUDIT.md)

### Just shipped: v1.29 SUITE-INTEGRATION

- shipped `Sigra.Audit.Forwarder` behaviour + `Sigra.Audit.Forwarders.Threadline` telemetry-tap impl + `Noop` fallback + optional `Sigra.Workers.AuditForward` Oban worker — `:auto`/`:async`/`:sync` dispatch, `[:sigra,:audit,:forward,:ok|:error]` telemetry, Sigra audit row stays source-of-truth, optional-dep safe (no Threadline runtime dep when unused)
- published six companion-library recipes under `guides/recipes/companion-libs/` (Threadline, Mailglass, Accrue, Lockspire, Relyra, Rulestead) on a uniform template with the "Sigra works fully standalone" banner, under a new ExDoc "Companion Libraries" group
- published `guides/introduction/suite-integration.md` suite narrative (ASCII ecosystem diagram, fan-out matrix, Diminishing Returns Wall framing) + README pointer
- extended `test/example/` with a runnable end-to-end Threadline forwarder demo proven by a real DB round-trip test on existing CI lanes (no new top-level `examples/`)
- landed the PROOF-01 proof bundle (full suite + dep-off lane + example app + `mix docs --warnings-as-errors` exit 0) and the v1.25 EMAIL-RAILS Mailglass-narrative corrigendum (DOC-01)

## Previous Shipped Milestone: v1.28 DATA-LIFECYCLE

**Shipped:** 2026-05-27

Sigra now ships a bounded, truthful auth/account data lifecycle: a versioned Sigra-owned export payload with explicit omission truth, schedule/cancel/execute deletion semantics that match operator-facing docs, generated-host parity for templates and docs, and a release-readiness proof package — all without expanding into generic compliance, SCIM, BI exports, or hosted-control-plane behavior.

Archives:
- [`.planning/milestones/v1.28-ROADMAP.md`](milestones/v1.28-ROADMAP.md)
- [`.planning/milestones/v1.28-REQUIREMENTS.md`](milestones/v1.28-REQUIREMENTS.md)
- [`.planning/milestones/v1.28-MILESTONE-AUDIT.md`](milestones/v1.28-MILESTONE-AUDIT.md)

## Earlier Shipped Milestone: v1.27 ENT-SSO

**Shipped:** 2026-05-26

Sigra now ships a bounded enterprise login contract for organization-based B2B adopters: truthful enterprise connection setup and activation, canonical org-aware routing and bounded discovery, safe JIT membership reconciliation, SSO-only enforcement with explicit break-glass recovery, and a generated-host/operator proof package that stays honest about non-goals.

Archives:
- [`.planning/milestones/v1.27-ROADMAP.md`](milestones/v1.27-ROADMAP.md)
- [`.planning/milestones/v1.27-REQUIREMENTS.md`](milestones/v1.27-REQUIREMENTS.md)
- [`.planning/milestones/v1.27-MILESTONE-AUDIT.md`](milestones/v1.27-MILESTONE-AUDIT.md)

## Historical State Snapshot

**v1.45 RELEASE-CURRENCY: CLOSED 2026-07-11 (override_closeout) — 9/11 requirements shipped.** Sigra is current on Hex: `v1.2.0` + `v1.3.0` published (contiguous after `v1.1.0`), publish gate unblocked (PUB-01), release lane hardened against silent rot (HARD-01/02), generated-host debt paid (SHIP-01/02/03). **Phase 223 deferred:** the stray Hex `1.20.0` retire (PUB-04) is an operator/interactive Hex write step the owner deferred indefinitely (no adopters; Hex 2.5.0 blocks programmatic retire), so PUB-05 (adopter-resolution proof) + PROOF-01 (currency trust bundle) are carried/unproven (unsatisfiable while `latest_stable_version=1.20.0` outranks `1.3.0`). Non-blocking (CI gate green via the `1.3.0` pin). Root cause of the phantom `1.20.0`: **ADR 003** (early tag-derived publish; already structurally closed). Milestone archived (`milestones/v1.45-{ROADMAP,REQUIREMENTS}.md`); phase dirs 221–223 kept in place so 223 can resume. No `v1.45` git tag (ADR-003 collision convention). Local `main` carries the work + close-out commits **unpushed** — a close-out PR is the operator's next step (ruleset blocks direct push to `main`). **Sigra is between milestones — start the next via `/gsd-new-milestone` (phases continue from 224); or run the ~5-min operator retire to let `/gsd-execute-phase 223` finish PROOF-01.**

**v1.44 ADMIN-UX-RATCHET: SHIPPED 2026-07-10 — MERGED to origin/main via terminal PR #73 (`c0595e09`)** (5 phases 216-220 / 36 plans). Sigra now has an **automated, forward-only ratcheting harness** for admin/operator UI/UX quality: a single command renders every admin surface into tamper-proof evidence bundles; deterministic visual probes + a monotonic findings/award-ledger guard lock quality forward; an adversarial 4-lens LLM panel (persona/JTBD + graphic-design, k=3 consensus) finds issues and an auto-fix loop applies only provably-safe classes with per-fix `git revert` — **the panel never gates CI and never flips a ledger cell** (JUDGE-CI-01 held). The harness was applied in one broad wave to elevate all 8 admin surfaces + the L1/L2 component fractal, ~115 baselines were recaptured amd64-native in-CI, and the milestone shipped via a caveat-free terminal PR gated on all 5 required checks (quarantine-first canary reconciliation → v1.2.0 → rebase → terminal PR → v1.3.0). Milestone archived (`milestones/v1.44-{ROADMAP,REQUIREMENTS}.md`, phases → `milestones/v1.44-phases/`); ~20 open-artifact items acknowledged-deferred (override_closeout). No `v1.44` git tag (Hex-collision convention). **Deferred:** v1.2.0 + v1.3.0 are git-tagged + GitHub-released but NOT on Hex (stays v1.1.0) — blocked by a pre-existing upgrade-smoke `<.button type>` failure (tracked TODO). **Sigra is between milestones — start the next via `/gsd-new-milestone`.**

**v1.42 ADMIN-DS-ELEVATION: SHIPPED 2026-07-02 — MERGED to origin/main via PR #63** (Phases 205-212, incl. inserted 208.1 + 212). The admin design-system elevation is complete and merged: the L0 token layer and all 13 L1 components were elevated, all 11 L2 meta-component groups + the judgment-level page pass + remaining-cell elevation landed, and every quality-ledger cell (36) was ratcheted to Tier-2 `2` and locked forward-only via the monotonic guard. Terminal ratification (Phase 211) proved GATE-01 (all-`2` ledger + snapshot/canary idempotency + checkpoint compare-mode zero PNG drift) and GATE-02 (generated-host parity two ways: install-golden byte-diff on the phx_new 1.8.7 pin + acceptance-smoke runtime render). The v1.42 milestone audit found 3 integration gaps (origin/main canary red, persona-flow specs gated by no CI job, generated-host smoke CI-skipped); inserted **Phase 212** closed all three and merged PR #63 to origin/main as a clean fast-forward — the ROADMAP status was flipped to shipped only *after* the required gates went green (honest close, D-16). Milestone archived (`milestones/v1.42-{ROADMAP,REQUIREMENTS,MILESTONE-AUDIT}.md`); 9 open-artifact items acknowledged/deferred (STATE.md `## Deferred Items`). No `v1.42` git tag (D-09). **Sigra is now between milestones in the post-1.0 maintenance-first posture — start the next milestone via `/gsd-new-milestone`.**

**v1.41 ADMIN-UX-ELEVATION: SHIPPED 2026-06-27** (6 phases / 26 plans / 56 tasks, Phases 199-204). The highest-impact generated admin pages (User Detail, Users Index, Audit surfaces) were elevated to award-grade Tier-2 quality — JTBD-first composition, mobile-first, WCAG 2.2 AA, on-brand light/dark/system — and ratcheted forward-only via the quality-ledger monotonic guard (7 Tier-2 cells locked). Terminal ratification (Phase 204) recaptured all baselines with empty allowlists, proved generated-host parity (install-golden + acceptance-smoke), and recorded an adversarial milestone audit (`milestones/v1.41-MILESTONE-AUDIT.md`, verdict `tech_debt`: 18/18 requirements satisfied, 0 critical blockers — 9 forward/dormant items deferred, see STATE.md). Next milestone TBD via `/gsd-new-milestone`. (The prose below predates v1.40/v1.41 and is refreshed when the next milestone defines fresh requirements.)

`v1.39 DS-COHERENCE` is shipped and archived (Phases 184-192, 42/42 requirements). Sigra is between milestones in a maintenance-first posture. The admin/operator design system is now systematically audited and *distributed*: the canonical admin `sg-*` CSS ships from the installer to generated hosts as `sigra_admin.css` (closing the prior example-trapped gap), every fractal level (tokens → components → groups → pages → flows) is graded against a committed scorecard, and a re-runnable quality ledger + merge-blocking monotonic guard keep quality forward-only. Preserve the released authentication surface, keep the shared `Sigra.Admin.Components` + `sg-*` design-system contract coherent (treat the distributed admin CSS and auth/email branding as part of the generated-host contract), respect the quality ledger as the re-evaluation instrument, respond to adopter friction, keep release and dependency lanes healthy, and promote new feature work only when a concrete adopter/security/product signal justifies it.

Next focus: planning the next milestone via `/gsd-new-milestone`; phases continue from Phase 193. Deferred carry-forwards: SEED-004 (phx_new ≥1.8.8 `<.button>` forward-compat + drop the 1.8.7 pin), SEED-005 (CI/CD performance audit), SEED-006 (admin-design gallery CI baseline recapture), and the stray hex `1.20.0` version-ranking wart.

## Historical Next Milestone Goals

- Treat regressions, security/trust findings, release failures, dependency drift, and adopter-reported friction as the default highest-value work.
- Keep strategic bets gated by the v1.33 decision: enterprise features such as SCIM, `sigra_lockspire`, and Threadline correlation need explicit demand before implementation.
- Resolve the non-blocking `Chimeway.Repo` missing database configuration startup noise before using local full-suite `mix test` output as a clean release signal.
- Preserve the v1.34 admin design contract: future generated-admin work should use `Sigra.Admin.Components` and add/re-record Playwright checkpoints deliberately.
- Preserve the v1.35 brandbook boundary: future brand/public-site adoption should start from `brandbook/` and should not mutate README, HexDocs, generated templates, or runtime UI without a focused scope.
- Preserve the v1.37 auth-branding contract: defaults should remain polished and scoped, white-label tokens should stay structured and validated, admin changes should use `sg-*` components, and full custom styling should remain host-owned generated code/CSS.
- Avoid broad feature expansion, generated-host UI redesign, hosted-control-plane behavior, or generic authorization/compliance work unless the next milestone explicitly promotes it.

### Just shipped: v1.28 DATA-LIFECYCLE

- added versioned Sigra-owned auth/account export with `schema_version: 1`, lifecycle status, and configured-schema safe serializers
- added explicit structured omission notes for optional export schemas (truthful instead of silent)
- added account deletion enqueue that builds `Sigra.Workers.AccountDeletion` jobs when generated-host context exists and degrades safely when absent
- added active-scheduled gating on cancel/execute paths and stale worker no-op behavior via `Sigra.Account.Deletion.scheduled?/1`
- added row-preserving soft-delete finalization that clears scheduled-deletion and pending/original email fields without claiming hard deletion
- aligned generated host templates, example app, install golden fixture, and public docs with the bounded library contract
- locked targeted release-readiness proof through 56+66 lifecycle/install-lane tests, 2211 full-suite tests, and `mix docs --warnings-as-errors` exit 0

### Previously shipped: v1.27 ENT-SSO

- added truthful organization-bound enterprise connection setup and activation refusal
- added canonical org-aware enterprise routing with bounded exact-match discovery
- added safe JIT enterprise reconciliation and first-session org/audit truth
- added SSO-only enforcement with explicit break-glass recovery
- closed generated-host/operator proof, installer parity, and bounded enterprise docs
- backfilled authoritative verification artifacts for Phases 123, 124, and 125

Archives: [`.planning/milestones/v1.27-ROADMAP.md`](milestones/v1.27-ROADMAP.md), [`v1.27-REQUIREMENTS.md`](milestones/v1.27-REQUIREMENTS.md), [`v1.27-MILESTONE-AUDIT.md`](milestones/v1.27-MILESTONE-AUDIT.md).

### Previously shipped: v1.26 PK-LIFECYCLE

- strengthened last-passkey deletion truth
- backfilled `PK-02` through `115-VERIFICATION.md` and `115-VALIDATION.md`
- kept passkey-primary and enrollment flows recovery-first
- clarified cross-device and RP-ID migration posture
- closed `PK-05` with generated-host/browser proof and repaired-form verification
- closed `PK-03` through the repaired Phase 116 backfill artifacts and current-head browser proof
- completed the remaining Nyquist cleanup and milestone re-audit reconciliation through Phase 121
- locked the repaired-form rule: Phases 119 and 120 are completed backfill/reconciliation phases, while proof authority remains on Phases 115 and 116
- did not claim Sigra-owned sync, restore, migration, escrow, or cross-platform portability

### Previously shipped: v1.25 EMAIL-RAILS

- generated-host override seam for auth emails (override rails and failure handler seams)
- provider-agnostic async-delivery telemetry verified as a zero-code closure
- canonical bounce/complaint normalizer, host-owned handler seam, and runnable provider recipes

**Corrigendum (v1.29 DOC-01, 2026-05-28):** The original v1.25 narrative claimed an optional Mailglass adapter plus `--with-mailglass` installer path and a Mailglass preview catalog for auth emails. These did not land on the release branch. The library-resident `Sigra.Mailers.Adapters.Mailglass` module and the `--with-mailglass` flag from Phase 111/114 were never merged to `main` and are not part of the supported surface. The supported Mailglass posture is recipe-only host-owned wiring via the `Sigra.Mailer` behaviour — no library-resident adapter, no `--with-mailglass` flag. See `guides/recipes/companion-libs/mailglass.md`.

### Previously shipped: v1.24 Session Control Plane

- preserve-current revoke semantics via a library-owned `revoke_other_sessions` seam
- truthful current-session labeling across user and admin surfaces
- recent security activity over persisted audit rows
- repaired-form verification artifacts for Phases 108-109 and a passing live milestone audit

### Previously closed milestones

**v1.22 — Webhooks / outbound event pipeline** — **Phases 97–102** (shipped **2026-05-06**). Phase **97** established the public event catalog, durable subscription registry, stable payload envelope, and signing contract. Phase **98** made delivery reliable with persisted attempts, bounded retries, and dead-letter state. Phase **99** turned that capability into a usable adopter feature through generated admin LiveViews, routing, and host guidance. Gap-closure Phase **100** restored the production enqueue handoff from persisted delivery rows into the async worker path, Phase **101** made retrying/dead-lettered operator views truthful, and Phase **102** proved the generated-host flow end to end while reconciling `ROADMAP.md`, `REQUIREMENTS.md`, `STATE.md`, and verification artifacts. Archives: [`.planning/milestones/v1.22-ROADMAP.md`](milestones/v1.22-ROADMAP.md), [`v1.22-REQUIREMENTS.md`](milestones/v1.22-REQUIREMENTS.md), [`v1.22-MILESTONE-AUDIT.md`](milestones/v1.22-MILESTONE-AUDIT.md).

**v1.21 — B2B-ready & production-honest** — **Phases 91–96** (shipped **2026-05-06**). Three legs converged: **B2B trust** — Phase **91** org-level MFA enforcement (**B2B-01**) with `Sigra.Plug.RequireOrgMfa` + atomic `organization.mfa_policy_change` audit row, Phase **92** RBAC seams (**B2B-02**) shipping `Sigra.Authz` behaviour + nullable `role` on memberships + scope-struct `:role` propagation + role-based-access-control recipe (zero opinionated roles), Phase **93** M2M / service-account tokens (**B2B-03**) with `client_credentials` grant on existing JWT path + `current_scope.actor_type: :service_account` discriminator + 5 SA-mutation rollback proofs (re-verified 22/22 after gap-closure plans 06–10 + critical fixes in commit `bf5a8a8`). **Production hardening** — Phase **94** Postgres-only declaration (**HARD-01**) refusing non-Postgres at `mix sigra.install` pre-flight + removed MySQL/SQLite placeholder branches + aligned `mix.exs` description / README / getting-started (env Oban-test caveat closed 2026-05-06), Phase **95** optional-dep boot validation (**HARD-02**) via `Sigra.OptionalDeps` SOT + raise-on-missing for Oban/Bcrypt/EQRCode + `mix sigra.doctor` per-feature dep matrix + 3 dep-off CI lanes (only v1.21 phase with `nyquist_compliant: true`). **OAuth + API polish** — Phase **96** OAuth refresh dispatch (**HARD-03**) for GitHub/Apple/Facebook/Generic via Assent + atomic `oauth.token_refreshed` audit + rate-limit headers (**API-01**) emitting `X-RateLimit-Limit/Remaining/Reset` + `Retry-After` from Hammer state in single-pass plug (122 passing tests across 4 evidence sections). Audit: tech_debt → reconciled (substantive 7/7; bookkeeping reconciled 2026-05-06). Open at close (non-blocking): 2 install-smoke todos from 2026-04-30, `DEF-92-02-01` pre-existing audit Multi step-name collision (predates Phase 92), Nyquist VALIDATION.md gaps for 91/92/93/94/96. Archives: [`.planning/milestones/v1.21-ROADMAP.md`](milestones/v1.21-ROADMAP.md), [`v1.21-REQUIREMENTS.md`](milestones/v1.21-REQUIREMENTS.md), [`v1.21-MILESTONE-AUDIT.md`](milestones/v1.21-MILESTONE-AUDIT.md).

**v1.20 — GA Launch (SEED closure + public release)** — **Phases 85–90** (shipped **2026-04-28**). Closed **SEED-002** OAuth audit atomicity remainder (Phase **45 T2** clusters **052–056**, **058**, **063** to atomic **`Multi` + `log_multi_safe`**; Phase 9 **C-1 PASS-WITH-CAVEATS → PASS**). Closed **SEED-001** GA UAT — all 8 rows machine-substituted via Playwright + Premailex (**GAUAT-01..09**) with evidence under **`.planning/uat-evidence/v1.20/`**. Public launch via **`mix hex.publish`** v1.20.0 + README "use this in production" promotion + CHANGELOG alignment (**LAUNCH-01..07**). **Phase 90** publicity / monitoring waived. Archives: [`.planning/milestones/v1.20-ROADMAP.md`](milestones/v1.20-ROADMAP.md), [`v1.20-REQUIREMENTS.md`](milestones/v1.20-REQUIREMENTS.md), [`v1.20-MILESTONE-AUDIT.md`](milestones/v1.20-MILESTONE-AUDIT.md).

**v1.19 — JWT refresh persistence + audit co-fate & MFA enrollment failure (SEED-002)** — **Phases 82–83** (shipped **2026-04-24**). Closed the **v1.18** footnote deferral: **JWT `user_tokens` rotation** (`Sigra.JWT.RefreshToken` / **`Sigra.JWT.refresh/3`**) shares a **single transactional boundary** with **`api.jwt_refresh`** / **`api.jwt_refresh_reuse`** audit rows when `:audit_schema` is set. Second tranche: **`AUD-04-022`** / **`EX-44-02`** — invalid pre-DB TOTP on **`Sigra.MFA.confirm_enrollment/5`** promoted to the same **`Multi` + `log_multi_safe`** discipline where semantics allow. Plus **Phase 84** routing-honesty reconciliation (**2026-04-25**).

**Previously closed:** **v1.18 — JWT refresh / reuse audit atomicity (SEED-002 / AUD-04-048..049 / AUD-18)** (**Phase 81**, **AUD-18-01**..**AUD-18-04**, **2026-04-24**). **`Sigra.APIToken.audit_jwt_refresh/2`** / **`audit_jwt_refresh_reuse/2`** use **`Repo.transaction/1`** + audit-only **`Multi` + `log_multi_safe`** when `:audit_schema` is set; **`api_token_audit_atomic_test.exs`**; **44** / **45** / **09** / **`CHANGELOG` [Unreleased]**; **JWT persistence co-fate** explicitly deferred to **v1.19**. Verification: **`.planning/phases/81-jwt-refresh-audit-atomicity/81-VERIFICATION.md`**.

**Previously closed:** **v1.17 — Forced password change audit atomicity (SEED-002 / AUD-04-043)** (**Phase 80**, **AUD-17-01**..**AUD-17-04**, **2026-04-24**). **`Sigra.Account.clear_password_change_requirement/3`** **`Multi` + `log_multi_safe`**; **`audit_forced_password_change/2`** **`@deprecated`**; **`account_audit_atomicity_test.exs`**; **44** / **09** / **09-03-SUMMARY** / **`CHANGELOG` [Unreleased]**; **EX-44-05** closed. Archives: [`.planning/milestones/v1.17-ROADMAP.md`](milestones/v1.17-ROADMAP.md), [`.planning/milestones/v1.17-REQUIREMENTS.md`](milestones/v1.17-REQUIREMENTS.md). Verification: **`.planning/phases/80-forced-password-change-audit/80-VERIFICATION.md`**.

**Previously closed:** **v1.16 — API verify failure audit atomicity (SEED-002 slice)** (**Phase 79**, **AUD-16-01**..**AUD-16-04**, **2026-04-24**). **`Sigra.APIToken.verify/2`** failure **`api.token_verify.failure`** via **`Repo.transaction/1`** + **`Multi` + `log_multi_safe`**; **`api_token_audit_atomic_test.exs`**; **44** / **09** / **09-03-SUMMARY** / **`CHANGELOG` [Unreleased]**; **D-27** preserved. Archives: [`.planning/milestones/v1.16-ROADMAP.md`](milestones/v1.16-ROADMAP.md), [`.planning/milestones/v1.16-REQUIREMENTS.md`](milestones/v1.16-REQUIREMENTS.md). Verification: **`.planning/phases/79-api-token-verify-failure-audit/79-VERIFICATION.md`**.

**Previously closed:** **v1.15 — Account + API C-1 planning truth (SEED-002 slice)** (**Phase 78**, **AUD-14**..**AUD-14-05**, **2026-04-24**). **44** + **09** C-1 planning truth for **035–042**, **047**; **`09-03-SUMMARY`** + **`CHANGELOG` [Unreleased]**; **`account_audit_atomicity_test.exs`** **`change_password`**. Archives: [`.planning/milestones/v1.15-ROADMAP.md`](milestones/v1.15-ROADMAP.md), [`.planning/milestones/v1.15-REQUIREMENTS.md`](milestones/v1.15-REQUIREMENTS.md). Verification: **`.planning/phases/78-account-api-c1-planning-truth/78-VERIFICATION.md`**.

**Previously closed:** **v1.14 — Bounded audit trust closure (SEED-002 slice)** (**Phase 77**, **AUD-13**..**AUD-13-04**, **2026-04-24**). **`audit_backup_codes_regenerate/3`** and **`audit_trust_browser/2`** use **`commit_ad_hoc_mfa_audit/5`**; **`mfa_audit_atomicity_test.exs`**; planning truth on **09** / **44** / **CHANGELOG**. Archives: [`.planning/milestones/v1.14-ROADMAP.md`](milestones/v1.14-ROADMAP.md), [`.planning/milestones/v1.14-REQUIREMENTS.md`](milestones/v1.14-REQUIREMENTS.md). Verification: **`.planning/phases/77-mfa-adhoc-audit-multi/77-VERIFICATION.md`**.

**Previously closed:** **v1.13 — Post–v1.12 operational cadence** (planning **2026-04-24**, **Phase 76**, **CAD-01**..**CAD-03**). Archives: [`.planning/milestones/v1.13-ROADMAP.md`](milestones/v1.13-ROADMAP.md), [`.planning/milestones/v1.13-REQUIREMENTS.md`](milestones/v1.13-REQUIREMENTS.md). Attestation: **`.planning/phases/76-post-v1-12-cadence-lock-in/76-VERIFICATION.md`**.

**Last shipped code milestone:** **v1.18 — JWT refresh / reuse audit atomicity** (**Phase 81**, **2026-04-24**; **`AUD-18`**). Verification: **`.planning/phases/81-jwt-refresh-audit-atomicity/81-VERIFICATION.md`**. _(Prior: **v1.17** — **Phase 80** / **`AUD-17`**.)_

**Previously closed:** **v1.11 Adoption stabilization** — shipped **2026-04-23** (**phases 71–72**; **`STAB-01`**..**`STAB-04`**). Archives: [`.planning/milestones/v1.11-ROADMAP.md`](milestones/v1.11-ROADMAP.md), [`v1.11-REQUIREMENTS.md`](milestones/v1.11-REQUIREMENTS.md); triage [`.planning/v1.11-TRIAGE.md`](v1.11-TRIAGE.md).

**Previously closed:** **v1.10 Adopter confidence for solo production** — shipped **2026-04-23** (**phases 68–70**; **`ACF-01`**..**`ACF-06`**). Archives: [`.planning/milestones/v1.10-ROADMAP.md`](milestones/v1.10-ROADMAP.md), [`v1.10-REQUIREMENTS.md`](milestones/v1.10-REQUIREMENTS.md), [`v1.10-MILESTONE-AUDIT.md`](milestones/v1.10-MILESTONE-AUDIT.md); summary in [`.planning/MILESTONES.md`](MILESTONES.md).

**Reader bundle (v1.10 planning label):** [`.planning/v1.10-ADOPTER-SCOPE.md`](v1.10-ADOPTER-SCOPE.md).

**Previously closed:** **v1.9 Audit atomicity (bounded SEED-002)** — shipped **2026-04-23** (**phases 66–67**; **`AUD-09`** + **`AUD-10`**). Archives: [`.planning/milestones/v1.9-ROADMAP.md`](milestones/v1.9-ROADMAP.md), [`v1.9-REQUIREMENTS.md`](milestones/v1.9-REQUIREMENTS.md), [`v1.9-MILESTONE-AUDIT.md`](milestones/v1.9-MILESTONE-AUDIT.md).

**Reference (continuing work):** **`.planning/seeds/SEED-002-phase-9-log-safe-atomicity-followup.md`** for further **SEED-002** batches when scheduled.

## Historical State Snapshot

**v1.23 (shipped 2026-05-08):** Phases **103–107** closed the webhook operator-trust follow-ons to v1.22. Phase **103** shipped overlap-safe secret rotation with a dual-slot lifecycle and overlap-window signatures (**WH-04**). Phase **104** implemented replay recovery as new delivery lineage, and Phase **106** authoritatively verified that recovery path through `104-VERIFICATION.md` (**WH-05**). Phase **105** implemented webhook egress policy enforcement, and Phase **107** closed the remaining operator-truth and evidence gap for `WH-06` through `105-VERIFICATION.md`, `105-VALIDATION.md`, and the blocked-policy proof bundle under `.planning/uat-evidence/v1.23/webhook-policy-operator-truth/`.

**v1.22 (shipped 2026-05-06):** Phases **97–102** delivered the outbound event pipeline: signed event contract, durable subscription registry, bounded retries, dead-letter state, generated admin UX, production enqueue repair, operator-truth queries, and generated-host proof.

**v1.21 (shipped 2026-05-06):** Phases **91–96** — B2B trust + production hardening + API polish. Org-level MFA enforcement (**B2B-01**, Phase 91), RBAC seams (**B2B-02**, Phase 92), M2M service-account tokens (**B2B-03**, Phase 93, re-verified 22/22), Postgres-only declaration (**HARD-01**, Phase 94), optional-dep boot validation + `mix sigra.doctor` (**HARD-02**, Phase 95), OAuth refresh + rate-limit headers (**HARD-03 + API-01**, Phase 96). Audit: tech_debt → reconciled. Phase numbering continues from **Phase 96**. Archives: [`.planning/milestones/v1.21-ROADMAP.md`](milestones/v1.21-ROADMAP.md), [`v1.21-REQUIREMENTS.md`](milestones/v1.21-REQUIREMENTS.md), [`v1.21-MILESTONE-AUDIT.md`](milestones/v1.21-MILESTONE-AUDIT.md).

**v1.20 (shipped 2026-04-28):** Phases **85–90** — **AUD-21** (OAuth audit atomicity closure: Phase 45 T2 clusters 052–056 / 058 / 063 → atomic `Multi`; Phase 9 **C-1 PASS-WITH-CAVEATS → PASS**), **GAUAT-01..09** (machine substitutes for all 8 SEED-001 rows via Playwright + Premailex; evidence at `.planning/uat-evidence/v1.20/`), **LAUNCH-01..07** (Hex v1.20.0 push + README promotion + CHANGELOG alignment). Phase 90 publicity / monitoring waived. Verification: `.planning/phases/89-pre-launch-hex-publish/`, milestone audit `.planning/milestones/v1.20-MILESTONE-AUDIT.md`.

**v1.19 (shipped 2026-04-24):** Phases **82–83** — **AUD-19** (JWT **`user_tokens`** persistence + **`api.jwt_refresh*`** co-fate) + **AUD-20** (**`AUD-04-022`** invalid-code → **`commit_ad_hoc_mfa_audit/5`**). **`83-VERIFICATION.md`** / **`82-VERIFICATION.md`** merge gates. **Phase 84** routing-honesty reconciliation closed **2026-04-25** (`84-VERIFICATION.md`).

**v1.18 (shipped 2026-04-24):** Phase **81** — **AUD-18-01**..**AUD-18-04** — **`audit_jwt_refresh/2`** / **`audit_jwt_refresh_reuse/2`** transactional **`log_multi_safe`** (audit-only txn); **`api_token_audit_atomic_test.exs`**; **44** / **45** / **09** / **`CHANGELOG` [Unreleased]**; **persistence co-fate** → **v1.19**. Verification: **`.planning/phases/81-jwt-refresh-audit-atomicity/81-VERIFICATION.md`**.

**v1.17 (archived 2026-04-24):** Phase **80** — **AUD-17-01**..**AUD-17-04** — **`clear_password_change_requirement/3`** + **`account_audit_atomicity_test.exs`**; **44** / **09** / **09-03-SUMMARY** / **`CHANGELOG` [Unreleased]**; **EX-44-05** closed. Archives **`milestones/v1.17-ROADMAP.md`**, **`milestones/v1.17-REQUIREMENTS.md`**; verification **`.planning/phases/80-forced-password-change-audit/80-VERIFICATION.md`**.

**v1.16 (archived 2026-04-24):** Phase **79** — **AUD-16-01**..**AUD-16-04** — **`Sigra.APIToken.verify/2`** **`api.token_verify.failure`** transactional **`log_multi_safe`** (**AUD-04-044..046**); **`api_token_audit_atomic_test.exs`**; archives **`milestones/v1.16-ROADMAP.md`**, **`milestones/v1.16-REQUIREMENTS.md`**; verification **`.planning/phases/79-api-token-verify-failure-audit/79-VERIFICATION.md`**.

**v1.15 (archived 2026-04-24):** Phase **78** — **AUD-14**..**AUD-14-05** — **SEED-002** planning truth for **Account** + **`APIToken.revoke`** C-1 rows (**AUD-04-035..042**, **047**) aligned to **`lib/`**; **`account_audit_atomicity_test.exs`** **`change_password`**. Archives: **`milestones/v1.15-ROADMAP.md`**, **`milestones/v1.15-REQUIREMENTS.md`**; verification **`.planning/phases/78-account-api-c1-planning-truth/78-VERIFICATION.md`**.

**v1.14 (archived 2026-04-24):** Phase **77** — **AUD-13**..**AUD-13-04** MFA ad-hoc audit **`Multi`** closure. Archives: **`milestones/v1.14-ROADMAP.md`**, **`milestones/v1.14-REQUIREMENTS.md`**; verification **`.planning/phases/77-mfa-adhoc-audit-multi/77-VERIFICATION.md`**.

**v1.13 (planning shipped 2026-04-24):** Phase **76** — **CAD-01**..**CAD-03** cadence lock-in. Archives: **`milestones/v1.13-ROADMAP.md`**, **`milestones/v1.13-REQUIREMENTS.md`**; verification **`.planning/phases/76-post-v1-12-cadence-lock-in/76-VERIFICATION.md`**.

**v1.12 (shipped 2026-04-24):** Phases **73–75** complete — bounded **SEED-002** batch + **09-03** truth (**73**), launch evidence + **`docs/uat-ci-coverage.md`** alignment (**74**), and upgrade continuity + triage reconciliation (**75**). Planning archives: **`milestones/v1.12-ROADMAP.md`**, **`milestones/v1.12-REQUIREMENTS.md`**; verification **`.planning/phases/75-upgrade-continuity-triage-polish/75-VERIFICATION.md`**.

**v1.11 (shipped 2026-04-23):** Phases **71–72** — **`STAB-01`**..**`STAB-04`** adoption stabilization (triage log, **`MAINTAINING.md`** pause guidance, **`upgrading-to-v1.11.md`** + ExDoc, intro cross-links). Archives: [`.planning/milestones/v1.11-ROADMAP.md`](milestones/v1.11-ROADMAP.md), [`v1.11-REQUIREMENTS.md`](milestones/v1.11-REQUIREMENTS.md).

**v1.10 (shipped 2026-04-23):** Phases **68–70** — **`ACF-01`**..**`ACF-06`** adopter-confidence documentation (deployment + mail hub, intermediate path + **`generator-options`** index, **`upgrading-to-v1.10.md`** + **ADR 001** / **SEED-002** non-goal attestation). Archives: [`.planning/milestones/v1.10-ROADMAP.md`](milestones/v1.10-ROADMAP.md), [`v1.10-REQUIREMENTS.md`](milestones/v1.10-REQUIREMENTS.md).

**v1.9 (shipped 2026-04-23):** Phases **66–67** — **`confirm_enrollment/5`** **AUD-04-020..021** **`Multi`** + **`mfa_audit_atomicity_test.exs`** (**AUD-09**); **`09-03-SUMMARY.md`** + **D-06** attestation (**AUD-10**). Archives: [`.planning/milestones/v1.9-ROADMAP.md`](milestones/v1.9-ROADMAP.md), [`v1.9-REQUIREMENTS.md`](milestones/v1.9-REQUIREMENTS.md), [`v1.9-MILESTONE-AUDIT.md`](milestones/v1.9-MILESTONE-AUDIT.md).

**v1.8 (shipped 2026-04-23):** Phases **63–65** — **ADOPT-04** / **ADOPT-05** / **INTG-02** doc polish (archives: [`.planning/milestones/v1.8-ROADMAP.md`](milestones/v1.8-ROADMAP.md), [`v1.8-REQUIREMENTS.md`](milestones/v1.8-REQUIREMENTS.md)).

**v1.7 (shipped 2026-04-23):** **Phases 60–62** — archives: [`.planning/milestones/v1.7-ROADMAP.md`](milestones/v1.7-ROADMAP.md), [`v1.7-REQUIREMENTS.md`](milestones/v1.7-REQUIREMENTS.md), [`v1.7-MILESTONE-AUDIT.md`](milestones/v1.7-MILESTONE-AUDIT.md). **Phase 61:** **`AUD-01`** — `verify_backup/4` wrong-code failures are **`Ecto.Multi`** + **`log_multi_safe`** with **`mfa_audit_atomicity_test.exs`**; **AUD-04-067** + C-1 matrix refreshed. **Phase 62:** **`AUD-02`** — **`09-03-SUMMARY.md`** carries **v1.7** document status + Phase **61** bounded-batch narrative keyed to **`AUD-04-067`**; **D-06** left **`09-VERIFICATION.md`** unchanged. **Phase 60:** adoption + companion recipe guides under **`guides/introduction/`** and **`guides/recipes/companion-oauth-provider.md`** (no discrete **`060-*`** phase directory — see milestone audit).

**v1.6 (shipped):** **Phases 57–59** — **NYQ-01** / **NYQ-02** Nyquist posture matrix for **41–44**, **OA-01** merge-blocking OAuth ceremony audit coverage (**`Sigra.OAuthCeremonyAuditTest`**, **`phase_58_oauth_oa01_ci_contract_test`**), and **OA-02** documentation alignment across **`docs/uat-ci-coverage.md`**, **GA-03** planning surfaces, and maintainer routers. Archives: `.planning/milestones/v1.6-ROADMAP.md`, `v1.6-REQUIREMENTS.md`, `v1.6-MILESTONE-AUDIT.md` (audit filed retroactively on 2026-04-23).

**v1.5 (narrative + maintainer readiness):** Shipped **2026-04-22** — **`mix.exs`** Hex metadata (**PUB-01**), **`CHANGELOG.md`** milestone anchors (**PUB-02**), README / ExDoc GA entry paths (**DOC-01**, **DOC-02**), and maintainer **First public launch** checklist in **`MAINTAINING.md`** (**MAINT-01**). Archives: `.planning/milestones/v1.5-ROADMAP.md`, `v1.5-REQUIREMENTS.md`.

**Shipped:** **v1.4 GA readiness & audit trail completeness** (2026-04-22) — Phases **41–52**: backup-code rotation (**GA-01**), GA matrix with executed/waived rows and evidence (**GA-02..GA-05**), audit inventory + prioritized **`log_safe/3` → `Ecto.Multi`** batches through **OAuth/ops** (**AUD-04..AUD-08**) with formal **43/44/45 `*-VERIFICATION.md`** gates, **Nyquist + install-golden CI** policy (**50–51**), and **ROADMAP / milestone honesty** guardrails (**52**). Archives: `.planning/milestones/v1.4-ROADMAP.md`, `v1.4-REQUIREMENTS.md`, `v1.4-MILESTONE-AUDIT.md`.

**Previously shipped:** v1.3 Cleanup & Hardening (2026-04-19); v1.2 Admin Dashboard (2026-04-17); v1.1 Foundations (2026-04-16); v1.0 Phoenix Auth Library (2026-04-11).

Sigra is a Phoenix 1.8+ authentication platform spanning the v1.0 auth stack, v1.1 organizations and passkeys, v1.2 admin (default-on installer admin surface, impersonation, audit exploration, automation-first verification, generator parity), v1.3 hardening (validation/CI/UAT/audit-testability/maintainer tooling), and **v1.4 GA + audit-trail closure** (defensible GA substitutes where waived, broader atomic audit writes with merge-gated verification, CI truth for installer golden).

**Verification:** v1.4 requirements **10/10** satisfied in archive (Complete or Waived with documented substitutes); v1.3 milestone audit **passed** at close (2026-04-19); v1.2 audit **passed** (2026-04-17) with **23/23** in archive; v1.1 remains **79/79** in its archive.

## Historical Next Milestone Goals

**Current ranking source:** [`.planning/MILESTONE-ARC.md`](MILESTONE-ARC.md)

**Immediate next action:** v1.32 RELEASE-ADOPTION is active — plan Phase 148 with `/gsd-plan-phase 148`.

**Recent between-milestones closeouts:** **`REL-01 Release Truth Reset`** (v1.20-era release/version truth reset)

**Last shipped milestone:**
- `v1.31 DEMO-SHOWCASE` (shipped 2026-05-31, Phases 141–144.2) — Seed-rich Evaluator Demo Showcase. The named milestone arc was exhausted through v1.29; v1.30 deepened shipped substrate per the arc's own ranking rules (diagnostics/trust > greenfield), shipping the previously trigger-gated `Sigra.OptionalDeps` SOT + `mix sigra.doctor`. v1.32 is now active as the real Hex `1.32.0` release and adoption push.

**Ranked follow-on (next candidates after v1.30):**
- **"Demo Showcase"** — seed-rich, persona-driven, one-command spin-up extending `test/example/` (not a new repo). Ranked highest-value near-term build by the mid-v1.30 boundary assessment; closes the one genuine adoption gap (no evaluator-facing demo). See `.planning/threads/adoption-evidence-and-demo-showcase.md`.
- **1.0 Hex cut + adoption push** — the honest bottleneck is absence of real adopters, not features.
- `SCIM / Directory Sync` — newly ripe (ENT-SSO proved the login+JIT wedge the arc required); large; compliant with the Wall. Strongest greenfield candidate.
- Threadline correlation-ID propagation (CORR-01) — blocked on a stable Threadline injection seam.
- `sigra_lockspire` glue package (ADR 001) — blocked until both libraries stabilize + a real companion-app trigger fires.
- The "Diminishing Returns Wall" still excludes opinionated authz, billing, and frontend component libraries.

**Deferred after `v1.29` shipment:**
- `sigra_lockspire` glue package per **ADR 001** once a real companion-app trigger fires.
- full SCIM / directory sync and generic directory lifecycle automation until an enterprise SSO milestone proves the narrower login + JIT wedge first
- Any theme that primarily expands generic admin CRUD, hosted-control-plane behavior, or authz policy rather than the auth control plane itself.
- Any newly identified validation or assurance work should use newly numbered phases; do not reuse **999.x**.

**Backlog / hygiene:** **`999.1`** / **999.x** remain archaeology only; see **`.planning/ROADMAP.md`** and **`999.1-*`** tombstone files. **`STATE.md`** is session handoff only. **Planning precedence:** **`ROADMAP.md`** + phase **`*-VERIFICATION.md`** / **`*-VALIDATION.md`** over conflicting **`STATE.md`** notes.

<details>
<summary>Archived v1.2 milestone framing (Admin Dashboard)</summary>

**Goal:** Ship a default-on admin surface that feels excellent to use: mobile-responsive LiveView user management, secure impersonation, and rich audit exploration on top of the v1.1 organizations and passkeys foundation.

**Target features (shipped in v1.2):**
- Admin user-management UI in LiveView, default on with `--no-admin` opt-out, mobile-friendly, light/dark, and basic branding hooks
- Admin impersonation with strict guardrails, visible session state, dual-actor audit trail, and blocked sensitive mutations while impersonating
- Expanded audit views across user, organization, and global admin workflows with scope-respecting CSV export
- Automation-first verification: Playwright, screenshots/video where useful, HTML reports, browser and curl-style smoke, CI jobs including generated-host parity and shift-left gates (Phases 31-35)

</details>

<details>
<summary>Archived v1.1 milestone framing</summary>

**Goal:** Ship the architectural foundation that unlocks v1.2's admin dashboard — logical multi-tenancy (organizations + memberships, single DB, no PG schema-per-tenant) and passkey/WebAuthn authentication. No admin UI in this milestone; only the user-facing surface each feature needs to be usable end-to-end.

**Target features:**
- Organizations (logical multi-tenancy, default-on with `--no-organizations` opt-out): `Organization` / `OrganizationMembership` / `OrganizationInvitation` schemas, `Sigra.Organizations` context, `Sigra.Plug.RequireMembership`, Scope struct extension (`:active_organization`, `:membership`), sessions `active_organization_id` column, automatic `organization_id` in audit metadata, HMAC-protected invite flow with email acceptance, `OrganizationSwitcherLive` / `OrganizationSettingsLive` / `OrganizationMembersLive` / `InvitationAcceptLive`, generator conditional template pattern (first in codebase, load-bearing for v1.2 `--no-admin`)
- Passkeys (WebAuthn via `wax_`, default-on with `--no-passkeys` opt-out): `UserPasskey` schema with `cloak_ecto`-encrypted public keys, `Sigra.Passkeys` / `Sigra.Passkeys.Registration` / `Sigra.Passkeys.Authentication` contexts, `Sigra.Plug.PasskeyChallenge`, passkey-as-2FA AND passkey-as-primary modes, `PasskeyEnrollmentLive` / `PasskeyAuthenticationLive`, `MfaSettingsLive` updates to list passkeys alongside TOTP, runtime RP ID / origin config, JS hooks for credential ceremonies

**Deferred to v1.2 "Admin Dashboard"** (full direction captured in `.planning/v1.2-DIRECTION.md`): admin user-management LiveView UI (Django-admin-loved, mobile-first, light+dark mode, basic branding, default-on opt-out), admin impersonation (time-limited, audited, sudo-gated, locked-down sensitive ops, org-scoped for org admins), expanded audit views (per-user, per-org, global, impersonation feed, CSV export).

</details>

## Requirements

### Active — v1.54 Operator Catalog and Authority

- [ ] `admin-glossary.md` owns domain language and `admin-persona-jtbd-rubric.md` owns jobs and flows; the catalog derives from both, and the three-way flow duplication is collapsed.
- [ ] The Light/Dark/System switch works in a generated host, timestamps follow a single UTC/local preference with one formatter, and copy-to-clipboard behaves identically everywhere.
- [ ] The owner's eleven Storybook review items are applied, with the audit filter bar surfacing applied filters and the audit-to-sessions path discoverable.

### Validated — v1.54 Phase 276 Reconcile and Close the Proof Gap

- ✓ **PROOF-06:** The mixed source tree is published as one reviewable scoped ref — `origin/milestone/v1.54-reconcile-and-proof`, draft PR #393 against `main`, base `8ab038970`. No phase work exists only in a local branch.
- ✓ **PROOF-07:** Generated-host auth browser specs run and pass in the owned pull-request lane (hosted run `50960886529`, five compositions green, artifact retained). Closed v1.53's unproved PROOF-05.
- ✓ **PROOF-08:** The duplicate archived phase trees are gone and the close-out audit reports zero phantom open items. The two `261-03`/`261-04` findings that lived only in a duplicate were rescued into the maintained original.
- ✓ **Root-cause fix:** `scripts/ci/generated-public-auth-smoke.sh` and `scripts/ci/install-smoke.sh` no longer depend on `rg`, which is absent on the hosted `ubuntu-24.04` runner. That missing binary — not a browser defect — is why the generated-host proof had never passed.

### Validated — v1.53 Generated Auth Proof

- ✓ **Generated auth proof:** Passkey sign-in, registration, reset, reactivation, confirmation, invitations, MFA recovery, and account settings are proven in fresh generated hosts across both Core modes.
- ✓ **PROOF-05 closed:** Proved in v1.54 Phase 276 — the specs now run and pass in the owned pull-request lane.

### Validated — v1.51 BRAND-IDENTITY-ADOPTION

- ✓ **BPOL-01..BPOL-07, BCOPY-01..BCOPY-07:** Compatibility rules, brand-source pin, copy inventories/contracts, bounded enumeration claims, and migration documentation verified.
- ✓ **BGEN-01..BGEN-08:** Deterministic installer output, before-catalog evidence, CSS guard wiring, and generated-host parity verified.
- ✓ **BTOK-01..BTOK-08:** Kiln token values, contrast, typography, lockups, favicon, and font-hosting constraints verified.
- ✓ **BOPS-01..BOPS-08, BAUTH-01..BAUTH-07:** Admin support surfaces and generated authentication/email copy verified.
- ✓ **BPUB-01..BPUB-06, BREL-01..BREL-02:** README, ExDoc/package assets, adopter guidance, and draft-only release narrative verified.

The milestone audit remains `tech_debt` because three project TODOs and nine historical phase-deferred notes remain acknowledged; the requirements themselves are satisfied. See `.planning/milestones/v1.51-REQUIREMENTS.md`, `.planning/milestones/v1.51-ROADMAP.md`, and `.planning/milestones/v1.51-MILESTONE-AUDIT.md`.

### Validated — v1.52 Operator Storybook

- ✓ **STORY-01–03:** Example-only review runtime, access isolation and production styling.
- ✓ **TASK-01–03:** Tasklane investigation, consistent cases and mounted behavior.
- ✓ **REVIEW-01–02:** Focused evidence and owner Storybook review.

### Validated — v1.50 partial closeout

- ✓ **CIMEAS-02:** Ranked runtime-cost evidence from Phase252; verification passed.
- ✓ **CIMEAS-03:** Saved comparison replay works and faithfully reports `insufficient_data`; no performance outcome is claimed.
- ✓ **CIREL-02:** Required-check names and failure/cancellation/missing-job behavior are retained.
- ✓ **CIDX-01:** Documented local contributor commands and the `mix ci` entry point are verified by Phase255.

### Adjusted — v1.50

- **CIMEAS-01:** Accept the accurate dated 2026-10-12 baseline; a fresh November snapshot is deferred.

### Deferred — v1.50 (still open)

- **CISPEED-01 / CISPEED-02:** No successful comparable pairs; median and p95 are unavailable.
- **CIREL-01:** Selected registration failure remains unreproduced; Phase253 verification is `gaps_found`.
- **CIDX-02:** Current diagnostics changes lack proof on the exact source covered by main CI.

See `.planning/milestones/v1.50-MILESTONE-AUDIT.md` and the approved rescope decision for the complete evidence and boundaries.

### Validated — v1.49 RELEASE-1.6.0 (closed with known gaps)

- ✓ **CONF-01, CONF-02, CONF-03:** Generated confirmation, pasted spaced codes, and visible feedback proved by the archived owner/CI records.
- ✓ **READY-02:** Complete captured PR and inherited-work decisions with readable preserved copies.
- ✓ **AUTO-01, AUTO-02:** Exact tested release source and retained success/failure/cancellation records proved by the archived owner reports.
- ✓ **REL-01, REL-02:** Published 1.6.0 source/package/docs proof and recorded final CI/repository closeout.

### Outstanding at v1.49 close

- [ ] **READY-01:** Original approval and matching readiness/test records remain missing; the published source also lacks the upgrade guide/link. This remains a failed original requirement and does not block the next planning cycle. Follow up on the guide through `.planning/todos/pending/2026-10-12-add-missing-v16-upgrade-guidance.md`.

### Validated — Phase 235
- ✓ **FAST-01** — authenticated source-complete protected evidence verifies 52 eligible PR runs at a 469-second wall-clock p50, below the strict 720-second threshold, with literal terminal conclusions and immutable miss history.
- ✓ **GATE-05** — the protected 93-row ownership ledger, receipts, contributor topology, and independent offline verifier remain exact while FAST-01 is reconciled.

### Validated — Phase 233
- ✓ **TEST-01, TEST-02, TEST-03** — same-run ExUnit timing, measured deterministic two-shard balancing, unconditional scaffold-heavy receiver routing, retry-free PR evidence, and fail-closed live manifest reconciliation verified 16/16 in Phase 233.

### Validated — v1.43 STABILIZE (shipped 2026-07-03)
- ✓ **COMPAT-01, COMPAT-02, COMPAT-03** — generated host compiles clean against phx.new ≥1.8.8 under `--warnings-as-errors`; install golden fixture reblessed; all 11 archive pins → 1.8.8 + `--check` drift-detector; acceptance smoke green (Phase 213, 2/2).
- ✓ **DEBT-01, DEBT-02, DEBT-03, DEBT-04, DEBT-05** — Oban enqueue guard (`OptionalDeps.oban_running?/0`) + regression test; `delete_session/3` IDOR ownership guard + deny-path test; deferred phase-209/phase-200 code-review items resolved/re-triaged; stray Hex `1.20.0` wart corrected (tag deleted, contract.md → 1.1.0, panel-schema-check retired); app.css orphaned-comment corruption cleaned + CI guard (Phase 214, 5/5).
- ✓ **HEALTH-01, HEALTH-02, HEALTH-03, HEALTH-04** — library suite green (2404/0) recorded as release signal; example suite green (323/0) in CI-parity; `Chimeway.Repo` noise + `:upgrade` env-DB gated (HEALTH-03, Phase 214); all 5 required CI checks green on merged PR #67 (Phases 214/215).
- ✓ **RATIFY-01** — deferred-items ledger reconciled; every v1.43-pulled entry resolved; out-of-scope items correctly deferred; app.css-guard follow-up accepted low-severity → no new blocking debt; close-readiness recorded (Phase 215, 4/4).

_13/13 requirements satisfied across Phases 213–215. Phase 215 terminal-ratification served as the milestone audit (no separate `/gsd-audit-milestone` run). See [`.planning/milestones/v1.43-REQUIREMENTS.md`](milestones/v1.43-REQUIREMENTS.md) and [`.planning/milestones/v1.43-ROADMAP.md`](milestones/v1.43-ROADMAP.md) for the archived contract._

### Validated — v1.41 ADMIN-UX-ELEVATION (shipped 2026-06-27)
- ✓ **LEDGER-01..02, FIXT-01..02, DETAIL-01..04, INDEX-01..04, AUDIT-01..03, PROP-01..02, RATIFY-01..02** — 18/18 satisfied across Phases 199–204 (milestone audit `tech_debt`: 0 unsatisfied, 0 critical blockers; 9 forward/dormant items deferred). Headline: User Detail, Users Index, and both Audit surfaces elevated to award-grade Tier-2 with JTBD-first composition + a new `UserSessionsLive`; 7 ledger cells locked at Tier 2 behind the forward-only monotonic guard; full-surface axe-clean (overlays-open) + APG focus-trap gates; generated-host parity proven (install-golden byte-diff vs phx_new 1.8.7 + admin-acceptance-smoke). The 3 `Sigra.UpgradeIntegrationTest` env-DB failures remain accepted (D-09), not regressions.

_See [`.planning/milestones/v1.41-REQUIREMENTS.md`](milestones/v1.41-REQUIREMENTS.md), [`.planning/milestones/v1.41-ROADMAP.md`](milestones/v1.41-ROADMAP.md), and [`.planning/milestones/v1.41-MILESTONE-AUDIT.md`](milestones/v1.41-MILESTONE-AUDIT.md) for the archived contract + audit._

### Validated — v1.39 DS-COHERENCE (shipped 2026-06-19)

- ✓ **DIST-01..06, INFRA-01..06, TOKEN-01..04, THEME-01, COMP-01..06, GROUP-01..04, PAGE-01..05, FLOW-01..03, DATA-01, COPY-01..03, GATE-01..03** — 42/42 satisfied across Phases 184–192.

_See [`.planning/milestones/v1.39-REQUIREMENTS.md`](milestones/v1.39-REQUIREMENTS.md) and [`.planning/milestones/v1.39-ROADMAP.md`](milestones/v1.39-ROADMAP.md) for the archived contract. Phase 192 served as the terminal ratification gate in lieu of a separate milestone audit._

### Validated — v1.40 CI-PERF (shipped 2026-06-21)
- ✓ **BASE-01..03, CRIT-01..03, TEST-01..03, PW-01..03, CACHE-01..03, DX-01, FLAKE-01, GATE-01..02** — 18/18 satisfied across Phases 193–198 (milestone audit `tech_debt`: 0 unsatisfied, 7/7 cross-phase integration wired, both E2E flows wired). Headline: PR wall-clock 38.6m → 22.1m avg (−43%, n=3), 0 flakes introduced, 5 required-check names byte-stable. GATE-01 hard bar met; aspirational `<12m` fast-path **not** reached (binding floor `example_playwright_smoke` ~22m; Playwright sharding deferred — disclosed in `198-ACCEPTANCE.md`). Deferred items (incl. the Phase 197 CI-observed runtime proof for the re-gated design-gallery) acknowledged in STATE.md.

_See [`.planning/milestones/v1.40-REQUIREMENTS.md`](milestones/v1.40-REQUIREMENTS.md), [`.planning/milestones/v1.40-ROADMAP.md`](milestones/v1.40-ROADMAP.md), and [`.planning/milestones/v1.40-MILESTONE-AUDIT.md`](milestones/v1.40-MILESTONE-AUDIT.md) for the archived contract + audit._

### Validated — Phase 151
- ✓ **ECO-01, ECO-02, ECO-03** — Validated in Phase 151: ecosystem-sync-hex-dependency-management

### Validated — v1.31 DEMO-SHOWCASE (shipped 2026-05-31)

_See [`.planning/milestones/v1.31-REQUIREMENTS.md`](milestones/v1.31-REQUIREMENTS.md), [`.planning/milestones/v1.31-ROADMAP.md`](milestones/v1.31-ROADMAP.md), and [`.planning/milestones/v1.31-MILESTONE-AUDIT.md`](milestones/v1.31-MILESTONE-AUDIT.md) for the archived bounded contract (14/14 satisfied)._

- ✓ **SEED-01..SEED-06** — deterministic six-persona demo seed layer with idempotency, test-env guard, audit variety, and security posture — **Phase 141**
- ✓ **DEMO-01, DEMO-02** — dev credentials page, stdout summary, and realistic app framing — **Phase 142**
- ✓ **PW-01..PW-03** — isolated demo-showcase Playwright partition, screenshots, and seeds-smoke coverage — **Phase 143**
- ✓ **DOC-01..DOC-03** — evaluator README lane, guide, ExDoc wiring, screenshots, and proof bundle — **Phase 144**

### Validated — v1.30 TRUST-HARDENING (shipped 2026-05-29)

_See [`.planning/milestones/v1.30-REQUIREMENTS.md`](milestones/v1.30-REQUIREMENTS.md), [`.planning/milestones/v1.30-ROADMAP.md`](milestones/v1.30-ROADMAP.md), and [`.planning/milestones/v1.30-MILESTONE-AUDIT.md`](milestones/v1.30-MILESTONE-AUDIT.md) for the archived bounded contract (11/11 satisfied)._

- ✓ **OD-01, OD-02** — `Sigra.OptionalDeps` single-source-of-truth (9 `*_available?/0` predicates + `encryption_active?/1`); ~29 scattered `Code.ensure_loaded?` guards consolidated across 17 delegation sites with zero runtime behavior change — **Phase 137**
- ✓ **DR-01, DR-02** — `mix sigra.doctor`: per-feature optional-dep matrix with remediation hints + four boot-wiring hard-fail checks + non-zero CI exit gate — **Phase 138**
- ✓ **RCT-01** — merge-blocking ExUnit fixture asserting all 6 companion-lib recipes carry the five required contract markers — **Phase 139**
- ✓ **RCV-01, RCV-02** — Lockspire `resolve_account/2` return shape + Rulestead `@behaviour` contract verified against sister repos (`def616d`/`0a18360`) and recipes corrected — **Phase 139**
- ✓ **DEPR-01, DEPR-02** — Hex-SemVer removal targets + migration notes for `audit_forced_password_change/2` (→ 0.5.0) and `cookie_opts/0` (→ 0.4.0) — **Phase 140**
- ✓ **PROOF-01, DOC-01** — eight-gate proof bundle (full suite + dep-off lane + `mix docs --warnings-as-errors` + `test/example/` doctor run + per-phase verification) + docs alignment — **Phase 140**

### Validated — v1.29 SUITE-INTEGRATION (shipped 2026-05-29)

_See [`.planning/milestones/v1.29-REQUIREMENTS.md`](milestones/v1.29-REQUIREMENTS.md), [`.planning/milestones/v1.29-ROADMAP.md`](milestones/v1.29-ROADMAP.md), and [`.planning/milestones/v1.29-MILESTONE-AUDIT.md`](milestones/v1.29-MILESTONE-AUDIT.md) for the archived bounded contract (16/16 satisfied)._

- ✓ **TL-01..TL-05, FB-01** — `Sigra.Audit.Forwarder` behaviour + `Sigra.Audit.Forwarders.Threadline`/`Noop` + optional `Sigra.Workers.AuditForward` worker; `:auto`/`:async`/`:sync` dispatch; `[:sigra,:audit,:forward,:ok|:error]` telemetry; optional-dep safe; Sigra audit row stays source-of-truth — **Phase 131**
- ✓ **RC-01, RC-02** — Threadline canary recipe + Mailglass host-owned-wiring recipe under `guides/recipes/companion-libs/` — **Phase 132**
- ✓ **NX-01** — `guides/introduction/suite-integration.md` suite narrative + ecosystem diagram + fan-out matrix + README pointer — **Phase 133**
- ✓ **RC-03..RC-06** — Accrue, Lockspire, Relyra, Rulestead recipe-only companion-lib docs — **Phase 134**
- ✓ **EX-01** — runnable end-to-end Threadline forwarder demo in `test/example/` proven on existing CI lanes — **Phase 135**
- ✓ **PROOF-01, DOC-01** — six-gate proof bundle (full suite + dep-off lane + example app + `mix docs --warnings-as-errors` exit 0) + v1.25 EMAIL-RAILS Mailglass-narrative corrigendum — **Phase 136**

### Validated — v1.28 DATA-LIFECYCLE (shipped 2026-05-27)

_See [`.planning/milestones/v1.28-REQUIREMENTS.md`](milestones/v1.28-REQUIREMENTS.md), [`.planning/milestones/v1.28-ROADMAP.md`](milestones/v1.28-ROADMAP.md), and [`.planning/milestones/v1.28-MILESTONE-AUDIT.md`](milestones/v1.28-MILESTONE-AUDIT.md) for the archived bounded contract._

- ✓ **EXP-01** — Versioned Sigra-owned auth/account export with lifecycle fields, sessions, identities, audit rows, MFA, passkeys, backup-code summary, and org memberships — **Phase 127**
- ✓ **EXP-02** — Explicit structured omission notes for missing optional export schemas (truthful, not silent) — **Phase 127**
- ✓ **LIFE-01** — Deletion scheduling enqueues `Sigra.Workers.AccountDeletion` when Oban + generated-host context are available, with safe missing-context degradation — **Phase 128**
- ✓ **LIFE-02** — Cancel/execute paths gated to actively scheduled deletions; finalized users return `{:error, :not_scheduled}` — **Phase 128**
- ✓ **LIFE-03** — Soft-delete finalization clears scheduled deletion state and pending/original email fields without claiming hard deletion — **Phase 128**
- ✓ **HOST-01** — Generated host templates, example app, and install golden fixture preserve library export/lifecycle semantics — **Phase 129**
- ✓ **DOC-01** — Account lifecycle, audit export, and testing docs explain Sigra-owned vs host-owned data boundaries, omission behavior, and deletion strategy consequences — **Phase 129**
- ✓ **PROOF-01** — Targeted lifecycle/export tests + 2211 full-suite tests + `mix docs --warnings-as-errors` exit 0 (release docs gate unblocked by commit `110a560`) — **Phase 130**

### Archived — v1.27 ENT-SSO (shipped 2026-05-26)

_See [`.planning/milestones/v1.27-REQUIREMENTS.md`](milestones/v1.27-REQUIREMENTS.md), [`.planning/milestones/v1.27-ROADMAP.md`](milestones/v1.27-ROADMAP.md), and [`.planning/milestones/v1.27-MILESTONE-AUDIT.md`](milestones/v1.27-MILESTONE-AUDIT.md) for the archived enterprise SSO contract._

- **SSO-01 / SSO-02** — Organization-bound enterprise OIDC connection setup, validation, and truthful activation refusal — Phase 122
- **SSO-03** — Org-aware enterprise routing with bounded exact-match email-domain discovery, signed authorize context, callback revalidation — Phase 123
- **SSO-04 / JIT-01 / JIT-02** — Safe JIT enterprise reconciliation, exact invite reuse, first-session org/audit truth — Phase 124
- **ENF-01** — SSO-only enforcement with explicit break-glass recovery — Phase 125
- **PROOF-01 / OPS-01 / DOC-01** — Generated-host/operator proof, installer parity, bounded enterprise docs — Phase 126

### Archived — v1.26 PK-LIFECYCLE (shipped 2026-05-25)

_See [`.planning/milestones/v1.26-REQUIREMENTS.md`](milestones/v1.26-REQUIREMENTS.md), [`.planning/milestones/v1.26-ROADMAP.md`](milestones/v1.26-ROADMAP.md), and [`.planning/milestones/v1.26-MILESTONE-AUDIT.md`](milestones/v1.26-MILESTONE-AUDIT.md) for the archived bounded contract._

- **PK-02** — Last-passkey safety and truthful deletion consequences, backfilled through the authoritative Phase 115 verification and validation artifacts.
- **PK-03** — Recovery-first passkey-primary posture, backfilled through the authoritative Phase 116 verification and validation artifacts.
- **PK-04** — Cross-device, bootstrap, and RP-ID/origin migration truth, closed with current-head verification and validation.
- **PK-05** — Thin-host lifecycle contract plus generated-host/browser proof, closed with current-head verification and validation.

### Validated — v1.22 Webhooks / outbound event pipeline (shipped 2026-05-06)

_See [`.planning/milestones/v1.22-REQUIREMENTS.md`](milestones/v1.22-REQUIREMENTS.md) for the archived requirement contract and outcomes._

- ✓ **WH-01** — Host app can register outbound webhook subscriptions for Sigra-owned auth and identity events, and Sigra emits signed payloads with stable event IDs, timestamps, and a documented verification contract.
- ✓ **WH-02** — Each subscription can filter event types, failed deliveries retry automatically with bounded policy, and exhausted deliveries land in a dead-letter state with durable attempt history.
- ✓ **WH-03** — Generated admin LiveView lets adopters create, enable/disable, rotate, and inspect webhook subscriptions and delivery history without hand-editing Sigra internals.

### Validated — v1.20 GA Launch (shipped 2026-04-28)

- ✓ **LAUNCH-01, LAUNCH-02, LAUNCH-07** — Pre-launch Hex publish and README promotion — **Phase 89**
- ✓ **AUD-21** — OAuth audit atomicity closure (Phase 45 T2 cluster: 052–056, 058, 063 → atomic) — **Phase 85** (2026-04-25)
- ✓ **GAUAT-01** — Phase 04 lockout + suspicious-login email visual regression: 8 baselines, evidence under `.planning/uat-evidence/v1.20/email-phase-04/`, 0-human-MUA — **Phase 86** (2026-04-26)
- ✓ **GAUAT-02** — Phase 08 lifecycle email visual regression: 28 baselines, evidence under `.planning/uat-evidence/v1.20/email-phase-08/`, same residual policy as GAUAT-01 — **Phase 86** (2026-04-26)
- ✓ **GAUAT-03..09** — OAuth real-credential cycles + MFA backup-code rotation E2E + clean-machine getting-started — **Phases 87–88** (2026-04-26..28)
- ✓ **LAUNCH-03..06** — CHANGELOG alignment + maintainer monitoring lane (Phase 90 publicity / HN / community soft-launch waived per user direction)

### Validated — v1.19 JWT persistence + audit co-fate & MFA invalid-code audit (shipped in-repo 2026-04-24)

- ✓ **AUD-19-01** — **`Sigra.JWT` / `RefreshToken.rotate`** success path co-fates **`user_tokens`** + **`api.jwt_refresh`** when `:audit_schema` is set — **Phase 82**
- ✓ **AUD-19-02** — Reuse-detected path co-fates family revocation + **`api.jwt_refresh_reuse`** — **Phase 82**
- ✓ **AUD-19-03** — **`jwt_refresh_audit_cofate_test.exs`** (+ related) proves co-fate, audit-off, fault injection — **Phase 82**
- ✓ **AUD-19-04** — **09-VERIFICATION** / **44** / **45** / **09-03-SUMMARY** / **`CHANGELOG` [Unreleased]** + **`82-VERIFICATION.md`** — **Phase 82**
- ✓ **AUD-20-01** — **`Sigra.MFA.confirm_enrollment/5`** invalid-TOTP path → **`commit_ad_hoc_mfa_audit/5`** — **Phase 83**
- ✓ **AUD-20-02** — **`mfa_audit_atomicity_test.exs`** invalid-code matrix — **Phase 83**
- ✓ **AUD-20-03** — **44** inventory **022** + **EX-44-02**, **09** C-1 **022**, **09-03-SUMMARY**, **`CHANGELOG` [Unreleased]**, **`83-VERIFICATION.md`** — **Phase 83**

### Validated — v1.18 JWT refresh / reuse audit atomicity (shipped in-repo 2026-04-24)

- ✓ **AUD-18-01** — **`Sigra.APIToken.audit_jwt_refresh/2`** — **`Repo.transaction/1`** + audit-only **`Multi` + `log_multi_safe`** when `:audit_schema` set — **Phase 81**
- ✓ **AUD-18-02** — **`Sigra.APIToken.audit_jwt_refresh_reuse/2`** — same pattern — **Phase 81**
- ✓ **AUD-18-03** — **`api_token_audit_atomic_test.exs`** — happy path + audit insert **`CHECK`** rollback / audit-off — **Phase 81**
- ✓ **AUD-18-04** — **44** + **45** inventories, **09-VERIFICATION** C-1 **048–049**, **09-03-SUMMARY**, **`CHANGELOG` [Unreleased]** — **Phase 81**

### Validated — v1.17 Forced password change audit atomicity (shipped in-repo 2026-04-24)

- ✓ **AUD-17-01** — **`Sigra.Account.clear_password_change_requirement/3`** — **`Repo.transaction/1`** + **`Ecto.Multi`** + **`log_multi_safe`** when `:audit_schema` is set — **Phase 80**
- ✓ **AUD-17-02** — **`audit_forced_password_change/2`** **`@deprecated`** for that completion path — **Phase 80**
- ✓ **AUD-17-03** — **`account_audit_atomicity_test.exs`** forced-clear + **`CHECK`** rollback — **Phase 80**
- ✓ **AUD-17-04** — **44** / **09** / **09-03-SUMMARY** / **`CHANGELOG` [Unreleased]** — **Phase 80**

### Validated — v1.16 API verify failure audit atomicity (shipped in-repo 2026-04-24)

- ✓ **AUD-16-01** — **`verify/2`** invalid-token **`api.token_verify.failure`** — **`Repo.transaction/1`** + **`Multi` + `log_multi_safe`** — **Phase 79**
- ✓ **AUD-16-02** — **`verify/2`** revoked + expired failure branches — same pattern — **Phase 79**
- ✓ **AUD-16-03** — **44** + **09** + **09-03-SUMMARY** + **`CHANGELOG` [Unreleased]** — **044–046** **T1** — **Phase 79**
- ✓ **AUD-16-04** — **D-27** — no success-path **`api.token_verify`** audit — **Phase 79**

### Validated — v1.15 Account + API C-1 planning truth (shipped 2026-04-24)

- ✓ **AUD-14-01** — **44-AUD-04-INVENTORY** — **AUD-04-035..042** **`Multi` + `log_multi_safe`** + **Phase 78**; **043** was **`log_safe`** (**EX-44-05** open) at **v1.15** close — superseded by **v1.17** / **phase 80** (**AUD-17**) — **Phase 78**
- ✓ **AUD-14-02** — Same file — **AUD-04-047** **`Multi` + `log_multi_safe`**; **044–046** were **`log_safe`** (**EX-44-01**) at **v1.15** close — superseded by **v1.16** / **phase 79** (**AUD-16**) — **Phase 78**
- ✓ **AUD-14-03** — **`09-VERIFICATION.md`** C-1 rows **035–042**, **047** → **T1**; **043** / **044–046** / **048–049** honest **T2** / deferral — **Phase 78**
- ✓ **AUD-14-04** — **`09-03-SUMMARY.md`** phase **78** bounded-batch note + document status — **Phase 78**
- ✓ **AUD-14-05** — **`CHANGELOG.md` [Unreleased]** + **`account_audit_atomicity_test.exs`** **`change_password`** CHECK rollback — **Phase 78**

### Validated — v1.14 Bounded audit trust closure (shipped 2026-04-24)

- ✓ **AUD-13-01** — **`audit_backup_codes_regenerate/3`** **`Multi` + `log_multi_safe`** — **Phase 77**
- ✓ **AUD-13-02** — **`audit_trust_browser/2`** same pattern — **Phase 77**
- ✓ **AUD-13-03** — **`mfa_audit_atomicity_test.exs`** coverage — **Phase 77**
- ✓ **AUD-13-04** — C-1 matrix + inventory + summary + **CHANGELOG** — **Phase 77**

### Validated — v1.13 Post–v1.12 operational cadence (planning shipped 2026-04-24)

- ✓ **CAD-01** — **`.planning/PROJECT.md`** + archive **[`milestones/v1.13-REQUIREMENTS.md`](milestones/v1.13-REQUIREMENTS.md)** — default ops lane and event lanes — **Phase 76**
- ✓ **CAD-02** — **`.planning/STATE.md`** (at close) reflected **v1.13** / Phase **76** — **Phase 76**
- ✓ **CAD-03** — **`.planning/ROADMAP.md`** + **[`milestones/v1.13-REQUIREMENTS.md`](milestones/v1.13-REQUIREMENTS.md)** traceability — **Phase 76**

### Validated — v1.12 Trust, evidence, and adoption polish (shipped 2026-04-24)

- ✓ **AUD-11** — Bounded **SEED-002** **`Multi`** + **`log_multi_safe`** batch + audit-aware tests — **Phase 73**
- ✓ **AUD-12** — **09-03-SUMMARY** (+ **09-VERIFICATION** rationale) — **Phase 74**
- ✓ **UAT-01** — **`.planning/v1.12-UAT-EVIDENCE.md`** (eight SEED-001 rows) — **Phase 74**
- ✓ **UAT-02** — **`docs/uat-ci-coverage.md`** aligned with **v1.12** evidence — **Phase 74**
- ✓ **TRN-01** — **`upgrading-to-v1.12.md`** + **`mix.exs`** ExDoc extras — **Phase 75**
- ✓ **TRN-02** — Intro + **MAINTAINING** or **CHANGELOG** pointers — **Phase 75**
- ✓ **TRN-03** — Triage/issue-derived polish or explicit “no triage deltas” — **Phase 75**

### Validated — v1.11 Adoption stabilization (shipped 2026-04-23)

- ✓ **STAB-01** — **`.planning/v1.11-TRIAGE.md`** records triage + week-one path notes — **Phase 71**
- ✓ **STAB-03** — **`MAINTAINING.md`** *Milestone cadence and pause* section — **Phase 71**
- ✓ **STAB-02** — **`guides/introduction/upgrading-to-v1.11.md`** + **`mix.exs`** ExDoc extras — **Phase 72**
- ✓ **STAB-04** — **getting-started** + **upgrading-to-v1.10** cross-links — **Phase 72**

### Validated — v1.0

**Core authentication:**
- ✓ `mix sigra.install` generator (migrations, schemas, context, routes, optional LiveView pages) — v1.0
- ✓ Phoenix context pattern (`MyApp.Auth`) — v1.0
- ✓ Headless mode (all logic works without UI) — v1.0
- ✓ Behaviour + callback architecture for extensibility (no hidden macros) — v1.0
- ✓ Smart defaults with easy overrides via NimbleOptions — v1.0
- ✓ Email/password registration with Argon2id hashing — v1.0
- ✓ Magic link / passwordless email authentication — v1.0
- ✓ Login / logout with server-side database-backed sessions — v1.0
- ✓ Password hash migration (bcrypt → Argon2id transparent upgrade on login) — v1.0
- ✓ Email confirmation (link + 6-digit code verification) — v1.0
- ✓ Password reset via HMAC-protected single-use time-limited email tokens — v1.0
- ✓ Remember-me persistent sessions — v1.0
- ✓ Sudo/re-authentication mode for sensitive operations — v1.0

**OAuth / Social login:**
- ✓ OAuth integration via Assent (Google, GitHub, Apple, Facebook, Generic) — v1.0
- ✓ Account linking (existing user adds OAuth provider, email-match handling) — v1.0
- ✓ Multiple OAuth providers per user — v1.0
- ✓ PKCE and OIDC support via Assent — v1.0

**MFA:**
- ✓ TOTP enrollment, verification, and recovery (full lifecycle) — v1.0
- ✓ Backup codes (SHA-256 hashed, single-use, regeneration) — v1.0
- ✓ "Trust this browser" cookie to skip MFA on trusted devices — v1.0
- ✓ MFA enforcement policies via plug — v1.0

**Session management:**
- ✓ Active session tracking (IP, user agent, last active, device) — v1.0
- ✓ Session revocation (individual and log-out-everywhere) — v1.0
- ✓ Session invalidation on password change — v1.0
- ✓ Idle and absolute timeout (configurable) — v1.0
- ✓ Secure cookie defaults (SameSite=Lax, HttpOnly, Secure) — v1.0
- ✓ Account lockout after N failed attempts — v1.0
- ✓ Email enumeration prevention — v1.0

**API authentication:**
- ✓ Bearer token authentication with human-readable prefix (`myapp_sk_*`) — v1.0
- ✓ Personal access tokens (user-scoped, scopes + expiration) — v1.0
- ✓ JWT support for stateless API use cases (opt-in, family-based refresh rotation) — v1.0
- ✓ Dual-mode auth plug (session for browser, bearer for API, identical `current_scope`) — v1.0

**Security:**
- ✓ IP-based and account-based rate limiting via Hammer 7.x — v1.0
- ✓ HMAC-protected tokens for all email flows — v1.0
- ✓ Suspicious login detection with email notification — v1.0

**Transactional email:**
- ✓ Confirmation, password reset, lockout, suspicious-login, MFA, account lifecycle emails — v1.0
- ✓ Swoosh integration with pluggable mailer — v1.0
- ✓ HTML + text multipart with inline CSS — v1.0
- ✓ Async delivery via Oban with inline fallback — v1.0

**Account lifecycle:**
- ✓ Email change with re-verification — v1.0
- ✓ Password change with current password verification — v1.0
- ✓ Account deletion (soft, hard, anonymize) with grace period — v1.0
- ✓ Profile hooks engine with Ecto.Multi abort support — v1.0

**Developer experience:**
- ✓ Testing helpers (`log_in_user/2`, `register_user/1`, `setup_totp/1`, `create_api_key/2`, browser trust helpers) — v1.0
- ✓ Telemetry events for all auth operations (24+ events across phases) — v1.0
- ✓ Audit logging (security events with user, IP, user agent, action, metadata) — v1.0 (with C-1 caveat)
- ✓ `getting-started.md` guide + 15 additional guides + `llms.txt` — v1.0

### Validated — v1.5 Public release narrative & community readiness

- ✓ **PUB-01** — `mix.exs` package description and links aligned with shipped **v1.0–v1.4** capabilities; optional deps called out honestly — **Phase 53** (2026-04-22)
- ✓ **PUB-02** — `CHANGELOG.md` milestone anchors, roadmap traceability (**v1.2–v1.4**), compare links — **Phase 54** (2026-04-22)
- ✓ **DOC-01** — README GA / production-readiness paragraph with pointers to **v1.4** evidence — **Phase 55** (2026-04-22)
- ✓ **DOC-02** — ExDoc landing path to maintainer GA / audit narrative — **Phase 55** (2026-04-22)
- ✓ **MAINT-01** — `MAINTAINING.md` **First public launch** checklist with owners and evidence links — **Phase 56** (2026-04-22)

### Validated — v1.8 Adopter polish (shipped 2026-04-23)

- ✓ **ADOPT-04** — **`guides/introduction/upgrading-to-v1.8.md`**, **`mix.exs`** ExDoc extras ordering, **planning v1.8** vs **Hex SemVer** framing, pointers to **v1.7** upgrade context — **Phase 63**
- ✓ **ADOPT-05** — Cross-links across **`getting-started`**, **`first-hour`**, **`troubleshooting-install`**, **`CHANGELOG`**, and both upgrade guides — **Phase 64**
- ✓ **INTG-02** — **`companion-oauth-provider.md`** prerequisites, **B2C-only / no third-party clients** anti-pattern clarity, **See also** → **`upgrading-to-v1.8.html`** — **Phase 65**

### Validated — v1.9 Audit atomicity (bounded SEED-002) (shipped 2026-04-23)

- ✓ **AUD-09** — **`Sigra.MFA.confirm_enrollment/5`** **AUD-04-020..021** **`Multi`** + **`log_multi_safe`** with **`mfa_audit_atomicity_test.exs`**; **022** remains **T2** / **`EX-44-02`** — **Phase 66**
- ✓ **AUD-10** — **`09-03-SUMMARY.md`** post–**phase-66** trace + bounded-batch narrative; **D-06** reconciliation **AUD-04-020..022** vs **44** inventory with explicit **no `09-VERIFICATION.md` edit`** attestation — **Phase 67**

### Validated — v1.10 Adopter confidence for solo production (shipped 2026-04-23)

- ✓ **ACF-01** — Production **HTTPS / proxy / session cookie** checklist hub in **`guides/recipes/deployment.md`** with maintainer + intro discovery links — **Phase 68**
- ✓ **ACF-04** — **Oban-backed vs inline** Swoosh delivery TL;DR + install flags + example pointers — **Phase 68**
- ✓ **ACF-02** — **`guides/introduction/intermediate-production-path.md`** intermediate dogfood spine + **`.planning/v1.10-ADOPTER-SCOPE.md`** link — **Phase 69**
- ✓ **ACF-03** — **`guides/reference/generator-options.md`** optional-feature index + intro cross-links — **Phase 69**
- ✓ **ACF-05** — **`guides/introduction/upgrading-to-v1.10.md`** + **`mix.exs`** ExDoc extras — **Phase 70**
- ✓ **ACF-06** — Archived **v1.10** requirements + **`PROJECT.md`** explicit deferrals for **`sigra_lockspire`** and full **SEED-002** with **ADR 001** + seed pointers — **Phase 70**

### Validated — v1.7 Adoption readiness & audit durability (shipped 2026-04-23)

- ✓ **ADOPT-01** / **ADOPT-02** / **ADOPT-03** — First-hour guide, **v1.7** upgrade stub, install troubleshooting wired into ExDoc — **Phase 60**
- ✓ **INTG-01** — Companion embedded OAuth/OIDC provider recipe (non-coupled seam) — **Phase 60**
- ✓ **AUD-01** — Bounded **`verify_backup/4`** failure-path **`Multi`** + audit-aware tests + honest **AUD-04** / **C-1** rows — **Phase 61** (2026-04-23)
- ✓ **AUD-02** — **`09-03-SUMMARY.md`** aligned to post–**phase-61** **C-1** truth with explicit planning trace; **D-06** required no **`09-VERIFICATION.md`** edit — **Phase 62** (2026-04-23)

### Validated — v1.6 Nyquist closure + OAuth audit depth

- ✓ **NYQ-01** / **NYQ-02** — Maintainer-facing **41–44** posture matrix under **`.planning/`** with **`MAINTAINING.md`** entry point + precedence rule; optional **D-11** contract test — **Phase 57** (2026-04-23)
- ✓ **OA-01** — Postgres-backed **`Sigra.OAuthCeremonyAuditTest`** (registration + **`authorize_url`** audit rows) and **`phase_58_oauth_oa01_ci_contract_test`** CI honesty for **`library_tests`** — **Phase 58** (2026-04-22)
- ✓ **OA-02** — **`docs/uat-ci-coverage.md`** machine vs human hub plus **GA-03** matrix / waiver / evidence **INDEX** / **`docs/ga-evidence.md`** alignment — **Phase 59** (2026-04-23)

### Validated — v1.4 GA readiness & audit trail completeness

- ✓ **GA-01** — Backup-code rotation: `Sigra.MFA.regenerate_backup_codes/4`, example `Accounts` + `MFASettingsLive`, install templates, regression in `test/example/.../backup_code_rotation_test.exs` — **Phase 41** (2026-04-20)
- ✓ **GA-02** — Email visual QA row **Waived** with machine baseline + evidence pointers — **Phase 46** (2026-04-21)
- ✓ **GA-03** — Live Google OAuth row **Waived** with `Sigra.OAuthTest` substitute — **Phase 46** (2026-04-21)
- ✓ **GA-04** — Clean-machine getting-started row **Waived** with CI contract substitute — **Phase 46** (2026-04-21)
- ✓ **GA-05** — Consolidated matrix `.planning/v1.4-GA-UAT.md` + cross-links — **Phase 46** (2026-04-21)
- ✓ **AUD-04** / **AUD-05** — Inventory + Auth `Ecto.Multi` batch + `43-VERIFICATION.md` — **Phase 47** (2026-04-21)
- ✓ **AUD-06** / **AUD-07** — MFA + Account/API batch + `44-VERIFICATION.md` — **Phase 48** (2026-04-21)
- ✓ **AUD-08** — OAuth/ops batch + `45-VERIFICATION.md` + `mix ci.audit_45`; Phase 9 **C-1** matrices refreshed — **Phase 49** (2026-04-21)
- ✓ **Process closure** — Nyquist policy + **`mix ci.install_golden`** + **`install_golden_contract`** (**50**), CI path coupling + GA↔installer attestation tests (**51**), ROADMAP honesty + contract tests (**52**) — **2026-04-21–22**

### Validated — v1.3 Cleanup & Hardening

**Planning, CI, UAT, audit, tooling:**
- ✓ Nyquist retro inventory + waivers for historical validation debt (**999.1**) — v1.3
- ✓ SHA-pinned first-party Actions upgrades with Dependabot triage notes (**999.2**) — v1.3
- ✓ GA UAT gate evidence + shift-left automation map for **SEED-001** posture — v1.3
- ✓ `Sigra.Audit.Assertions` + atomic audited `api.token_create` + example login/MFA audit smoke — v1.3
- ✓ Maintainer release checklist + planning hygiene supersession (`MAINTAINING.md`, optional Hex publish job pattern) — v1.3

### Validated — v1.2 Admin Dashboard

**Admin user management UI:**
- ✓ LiveView admin dashboard enabled by default with `--no-admin` opt-out — v1.2
- ✓ Mobile-responsive user list and user detail flows for core operator jobs — v1.2
- ✓ Light/dark mode plus basic branding controls suitable for internal tooling — v1.2
- ✓ Org-aware admin scopes so platform admins and org admins see the right surface by construction — v1.2

**Impersonation + audit:**
- ✓ Secure admin impersonation with visible banner state, time bounds, dual-actor audit trail, and forbidden sensitive actions — v1.2
- ✓ Rich audit views for per-user, per-organization, and global exploration, including impersonation-aware filtering — v1.2 (Phase 30; polish Phase 33)
- ✓ Admin-side user detail views for sessions, security state, identities, organizations, memberships, and danger-zone actions — v1.2

**Verification + review ergonomics:**
- ✓ Browser and system automation for critical admin flows using Playwright and CI — v1.2 (Phases 31, 34-35)
- ✓ Review artifacts (Playwright HTML, screenshots/traces/video where configured, curated PNG baselines) — v1.2
- ✓ Route, controller, and curl-style smoke coverage outside the browser happy path — v1.2

### Other deferred items

_SEED-001 and SEED-002 were promoted and **closed in v1.4** (see `.planning/milestones/v1.4-REQUIREMENTS.md`). Use this list for ideas **not** selected for the next milestone._

- (none captured — add here when `/gsd-new-milestone` promotes new seeds)

### Out of Scope

- SAML support — enterprise SSO protocol, high maintenance burden, low SaaS builder need. Leave architecture extensible for future plugin.
- Acting as OAuth/OIDC identity provider — enterprise/B2B concern, dramatically expands scope. Architecture should not prevent future addition.
- Rebuilding organizations or passkeys as standalone milestones — v1.1 shipped the foundation; v1.2 builds on top of it.
- Authorization (RBAC, permissions, policies) — separate concern. Sigra provides identity context; authorization builds on top.
- SCIM directory sync — enterprise feature, out of scope for v1.
- Full theming engine or runtime UI builder — only basic branding hooks are in scope for the admin surface.

## Context

**Ecosystem gap:** Elixir's auth ecosystem is fragmented. phx.gen.auth is a minimal generator (no OAuth, MFA, API tokens, rate limiting). Pow is dead on Phoenix 1.8+. Ueberauth/NimbleTOTP/Guardian each handle one slice — no integrated solution exists. State of Elixir surveys (2023-2025) rank missing libraries as the #1-2 challenge.

**Prior art studied extensively:**
- **Devise** (Ruby) — cautionary tale of hidden magic, but defined the "batteries-included" category
- **Rodauth** (Ruby) — architectural gold standard (encapsulated auth object, per-feature tables, HMAC tokens, uniform DSL), but integration ergonomics suffer from Rack middleware approach
- **Better Auth** (JS) — modern benchmark for plugin architecture and composable features
- **Django Allauth** — feature completeness standard (100+ providers, MFA, headless API, identity provider)
- **Laravel** — progressive complexity with clear layers (Breeze → Jetstream → Fortify → Sanctum → Passport)
- **phx.gen.auth** — respects José's "own your code" philosophy, but security patches don't propagate

**Hybrid architecture chosen because:** Pure generators have a fatal flaw (no security patch propagation). Pure libraries fight the Elixir philosophy of visible code. The hybrid — security in the dep, UX in generated code — threads the needle.

**Database design:** Hybrid user/identity pattern — `users` table as stable identity anchor, `user_identities` table for credentials (password, OAuth providers). Separate tables per concern (tokens, passkeys, MFA credentials, API keys, audit log). This is the pattern Better Auth, Django Allauth, and PowAssent all converge on.

**Key dependencies (minimal, high-quality):**
- Assent — OAuth/OIDC (framework-agnostic, PKCE, 20+ providers in one package)
- Comeonin + Argon2 — password hashing
- NimbleTOTP — TOTP primitives (or copy-paste if simple enough)
- Wax — WebAuthn/FIDO2 ceremonies
- Swoosh — transactional email (pluggable mailer interface)
- Prefer copy-paste over deps where the code is small and stable

**Code philosophy:**
- Idiomatic Elixir/Plug/Phoenix
- DDD with clean layered architecture (domain → application services → infrastructure)
- Command/query separation at application layer
- Behaviours + callbacks for extensibility (no hidden macros)
- Dependency injection via module attributes/config for testability
- Principle of least surprise — API should be a joy to use
- Flat, self-contained AAA-style specs with scenario-based fixtures

**Target users:**
- Solo SaaS builders wanting auth done in an afternoon (Persona A)
- Mid-market engineering teams needing MFA/SSO for enterprise customers (Persona B)
- API builders needing bearer tokens and JWT (Persona C)
- Developers migrating from Pow or hand-rolled auth (Persona D)

## Constraints

- **Framework:** Phoenix 1.8+ / Ecto 3.x as blessed path. Plug compatibility where DX is not compromised.
- **Database:** PostgreSQL only (citext, JSONB).
- **Security:** OWASP standards throughout. Argon2id default. All tokens HMAC-protected. Enumeration prevention by default.
- **Dependencies:** Minimal transitive deps. Copy-paste over deps when code is small and stable.
- **LiveView:** Supported but optional. Core works with standard controllers. Login/logout via HTTP POST (not LiveView events).
- **Testing:** Comprehensive spec coverage — happy path, main error cases, boundary conditions. AAA style, flat, self-contained.

## Key Decisions

**v1.49 closeout decision:** The user explicitly instructed us to move on when original records could not be recovered. Preserve the failed requirement and strict audit; close the planning cycle with the failure disclosed. Require original approval/test records at the time of future release preparation so this situation does not recur. No release safety gate is weakened.

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Freeze public names and ownership boundaries; change only approved copy and visual values (v1.51) | Existing tokens, routes, helpers, classes, and generated-host ownership are compatibility contracts | ✓ 53/53 v1.51 requirements passed; the migration guide documents which copied assets hosts must refresh |
| Use discoverable passkeys and generic registration responses with manual sign-in | Credential options and account-specific registration outcomes can reveal identity existence | ✓ New enrollments require resident credentials; generated registration responses converge without automatic sign-in |
| Require durable dispatch before public recovery lookup; fail closed if unavailable | Synchronous delivery can create account-dependent work and unstable request timing | ✓ Oban remains optional; the host dispatcher contract is durable, queue admission precedes lookup, and no synchronous fallback is used |
| Keep recovery timing claims bounded to proven behavior | Dispatch ordering does not establish exact response-time equivalence | ✓ Tests and docs claim durable admission and generic responses, not exact timing |
| Put cheap, deterministic CI checks before longer suites; preserve required checks absent repeatable evidence | Fast feedback helps iteration, while noisy measurements do not justify weakening coverage | ✓ Phase 267 added early privacy/archive/upgrade checks and reused admin-eval setup; the one-pair CI comparison showed no savings, so cache and gate policy stayed unchanged |
| Use hosted CI when it exercises workflow expressions and runner/service routing that `act` cannot reproduce | A local duplicate of already-passing full checks would add work without stronger evidence | ✓ Phase 267 used the full local gate plus hosted PR run; `act` was not needed |
| Keep CopyScan limited to reviewed semantic positions until broader scope has a separate contract | Broad literal matching risks false positives and overstates copy coverage | ✓ Phase 268 closed the approved entity/input/direct-message gaps; remaining JS-hook, some HEEx-attribute, and raw-literal boundaries stay documented |
| Do not archive historical quick tasks without milestone provenance | The old quick-task folders cannot be attributed safely to v1.51 | ✓ Quick-task archival skipped at the v1.51 closeout |
| Do not create a v1.51 Git tag without separate owner approval | Internal milestone identifiers are not product releases and may collide with release conventions | Pending — no tag was created in this closeout |
| Preserve `--sg-*` names while adopting the Kiln values (Phase 261) | Existing adopter stylesheets depend on the public token names | ✓ BTOK-01..08 verified; one migration table governs the four stylesheet blocks |
| Default Sigra admin typography to the host and keep installer assets binary-free (Phase 261) | The installer cannot vend font binaries, and adopters own their typeface | ✓ Licensed Kiln fonts are an opt-in on Sigra-owned example surfaces; host type remains the default |
| Keep the approved light/dark lockups and admin-scoped favicon under frozen filenames (Phase 261) | Preserve generated-host compatibility and avoid Sigra identity on host-owned pages | ✓ Owner approved the contact sheet; geometry and 16/32px favicon checks pass |
| Keep the saved comparison terminal insufficient_data (Phase 255) | Failed baseline and zero successful comparable pairs cannot establish a speed improvement | Replayed independently from 191 unchanged inputs; CISPEED-01/02 stay open |
| Retain original failures and separately verified sanitized diagnostics (Phase 255) | Contributors need exact commands, signals and seeds without publishing auth storage | Native Mix/browser and real hosted terminal outcomes verified; missing cancellation files stay missing |
| Close hosted and distribution allowances after their bounded proof (Phase 255) | Ordinary local repairs must not silently renew external or acceptance budgets | Later repairs tested locally; original hosted/distribution source identities retained |
| CI values tied to saved GitHub job/check/artifact/source identities | Prevent wrong-run timing, overwritten reports and unverified metadata claims | ✓ Verified Phase 252; archive replays identically |
| Fixed later 20-pair comparison and disclosed unknowns | Prevent favorable replacements and distinguish one observation from a population estimate | ✓ Contract verified Phase 252; comparison not yet run |
| Hybrid lib+generator architecture | Security patches propagate via dep updates; devs own customizable code. Respects José's philosophy while solving the patch propagation problem. | ✓ Validated v1.0 — no regret |
| Phoenix context pattern for generated code | `MyApp.Auth` context follows DDD boundaries, is idiomatic Phoenix, and keeps the public API clean. | ✓ Validated v1.0 — no regret |
| Assent over Ueberauth for OAuth | Framework-agnostic, PKCE/OIDC built-in, single package vs N strategy deps, actively maintained. | ✓ Validated v1.0 — shipped 5 strategy wrappers (Google/GitHub/Apple/Facebook/Generic); Assent's PKCE + OIDC + single-package design paid off |
| Hybrid user/identity table pattern | `users` + `user_identities` — clean multi-provider support, natural Ecto idiom, matches Better Auth/Django Allauth/PowAssent. | ✓ Validated v1.0 — pattern held through registration/login/linking/unlink |
| Argon2id default with bcrypt migration path | OWASP gold standard; memory-hard; transparent upgrade on login keeps migration invisible to users. | ✓ Validated v1.0 — `verify_with_upgrade/3` pattern works cleanly |
| Database-backed session tokens (no JWT for browser) | Revocation requires server-side state; JWT-only for browser is an anti-pattern for session auth. | ✓ Validated v1.0 — JWT remains opt-in for stateless API paths only |
| D-01 universal atomic `Ecto.Multi` for audit writes | Audit rows must be as durable as the business op that produced them; no dropped rows on partial failure. | ✓ Advanced through **v1.16** — **`APIToken.verify/2`** failure audits (**AUD-04-044..046**) use transactional **`log_multi_safe`**; **Account** + **`APIToken.revoke`** (**v1.15**) + prior batches; remaining deferrals explicit in **44** / **09** matrices |
| D-10 installer default PK type = `binary_id` (uuid) | UUIDs are idiomatic for modern Phoenix; avoids enumeration of integer IDs; matches phx.gen.auth 1.8 convention. | ✓ Validated v1.0 (flipped in phase 10.1.1) — no integer-PK regressions downstream |
| IN-03 SHA-pin all GitHub Actions | Supply-chain security: tag-based references allow the tag to be moved post-publish; SHA pins lock the exact code. | ✓ Validated v1.0 (phase 10.1 + 10.1.1) — Dependabot `github-actions` ecosystem handles upgrade churn |
| D-15 no `continue-on-error` on any required CI check | Flakes must be fixed at root cause; masking them defeats the gate's purpose. | ✓ Validated v1.0 — all 5 CI jobs are strict-pass; no `continue-on-error` anywhere in `.github/workflows/ci.yml` |
| Playwright over Cypress/WebdriverIO for browser smoke | Only runner with first-class frameLocator support for Swoosh dev-mailbox iframe; lowest-friction TypeScript setup. | ✓ Validated v1.0 (phase 10.1.1) — golden-path spec runs in ~90s on CI, zero flakes to date |
| Organizations as first-class multi-tenancy | Logical tenants without schema-per-tenant; scope + membership + invitations. | ✓ Shipped v1.1 — org switcher, plugs, audit columns; superseded the old “defer to v2” note |
| SAML / OAuth IdP out of scope | Enterprise concern with high maintenance burden. Architecture should not prevent future plugin/extension. | — Pending (still out of scope) |
| Optional `sigra_lockspire` glue package | Keeps Sigra core deps minimal; companion OAuth servers integrate via **host-generated** seams (`AccountResolver`); glue only after both APIs stable. | — Deferred — see `.planning/decisions/001-defer-sigra-lockspire-glue-package.md` |
| WebAuthn / passkeys deferred from v1.0 MFA | TOTP covers the broader developer use case; WebAuthn adds meaningful complexity; `wax_` dep was evaluated but not integrated. | ✓ Shipped v1.1 — passkeys + orgs foundations |
| v1.2 admin is default-on installer feature with library-owned enforcement | Keeps security semantics in the dep while host owns policy module + shell chrome; matches hybrid architecture. | ✓ Validated v1.2 — plugs, `Sigra.Admin.*`, generator parity phases 32-33 |
| Shift-left gates for installer + verification docs | Prevents INT-01..04 recurrence: emission audit, drift dead-text nav guard, milestone VERIFICATION.md gate, installer-scoped milestone audit CI, artifact bundle contract. | ✓ Validated v1.2 — Phase 35 |
| v1.3 audit assertions + partial Multi conversion | Give hosts test-grade audit helpers and prove one high-risk API path can commit business + audit rows atomically without inventing audit macros. | ✓ Validated v1.3 — Assertions module + `api.token_create` Multi; OAuth smoke out of scope |
| Library owns versioned export payload via `Sigra.DataExport.export_auth_data/3` | Keep the auth/account export contract bounded and testable inside the library so generated hosts can call a thin wrapper instead of reimplementing payload shape, lifecycle status, or omission semantics. | ✓ Validated v1.28 — schema_version 1 + structured omission notes + curated safe serializers ship in Phase 127; generated host parity in Phase 129 |
| Backup codes summary-only and enterprise connections excluded from user export | Honor security model: never round-trip raw backup codes or enterprise-org secrets through a user-initiated data export; expose counts and presence only. | ✓ Validated v1.28 (Phase 127) — backup codes export as summary; enterprise connections explicitly excluded |
| Account deletion enqueue ownership stays in `Sigra.Account.Deletion.schedule/3` | Schedule/cancel/execute semantics belong in the library; the generated host wires the worker but does not re-implement gating. Safe degradation when Oban or generated-host context is missing prevents silent loss. | ✓ Validated v1.28 (Phase 128) — `Sigra.Workers.AccountDeletion` enqueue + `scheduled?/1` gating + stale-job no-ops |
| Soft-delete finalization is row-preserving | Soft-delete must clear scheduled-deletion + pending/original email fields without claiming hard deletion or destroying the row, so audit and recovery stay possible. | ✓ Validated v1.28 (Phase 128) — `deleted_at` preserved; row not destroyed |
| Adoption is the bottleneck, not features (assessment 2026-05-29) | Repo-grounded done-band is 90–95% for scope; adoption-evidence automation (E2E/install-smoke/golden-path/dep-off CI) is already strong. The honest constraint on "done" is absence of real adopters. | → Next build wedge = `DEMO-SHOWCASE` (seed-rich evaluator demo, extend `test/example/`); then 1.0 Hex cut + adoption push over further feature wedges. See MILESTONE-ARC.md Candidates + `.planning/threads/adoption-evidence-and-demo-showcase.md`. Working branch name `v1.28-data-lifecycle` is stale vs active v1.30. |
| v1.39 admin `sg-*` CSS ships as a distributed installer asset (`sigra_admin.css`) | The admin design system was example-trapped — generated hosts mounted the library admin LiveViews effectively unstyled. Ship it like `sigra_auth.css`, with merge-blocking example≡template byte-parity and a styled generated-host smoke. | ✓ Validated v1.39 (Phase 184) — DIST-01..06; closes the production-readiness distribution gap |
| v1.39 idempotent fractal quality system (ledger + monotonic guard + scorecard) | A re-runnable design-system audit needs a forward-only ratchet: a quality-tier ledger per fractal-level item, a merge-blocking monotonic guard vs base ref, and a deterministic D1–D11 scorecard, so re-runs start from "current = ratified" and never regress. | ✓ Validated v1.39 (Phases 185–192) — ~35 ledger cells locked Tier 1; Phase 192 terminal gate proved forward-only vs origin/main |
| v1.39 hand-rolled example-only `/admin/_design` gallery (no `phx_storybook` dep) | Auditing every component/group in every state/theme/width needs an isolated harness, but a storybook dependency would violate the minimal-deps constraint and isn't host-shippable. Build it in `test/example/` only, contract-guarded against ever being templated to the installer. | ✓ Validated v1.39 (Phase 185, INFRA-01) — gallery + `admin-design-{chromium,mobile,dark}` snapshot+axe lane |
| A green gate must prove a lane actually ran | Phase 231 found stale conditions and skip-tolerant aggregation could report green without executing required work; live run evidence is the acceptance boundary. | ✓ Validated Phase 231 — honest-skip verdict wired into `ci-gate`; scheduled run `30607570671` closed the nightly on a real `schedule` event |
| Source-complete signed evidence is the FAST-01 authority | Derived statistics cannot prove membership, chronology, pagination exhaustion, or preserved terminal outcomes; the signed raw source must replay exactly against the metrics instrument. | ✓ Validated Phase 235 — protected run `34350618761`, n=52, p50=469 seconds, exact offline replay |
| FAST-01 reconciliation cannot reopen GATE-05 | Performance evidence and ownership evidence have separate protected receipts and verifiers, preventing a favorable performance result from weakening coverage ownership. | ✓ Validated Phase 235 — independent 93-row GATE-05 proof remained byte-stable and green |
| Internal milestone closeout does not create a release tag | Planning IDs such as v1.48 are not Hex releases; two-component `v*` tags collide with the release namespace. | ✓ Recorded for v1.48 — `git.create_tag` is false and `init.complete-milestone` excludes `git-tag` |
| Current GSD readiness takes precedence over historical pass reports | Stale verification and gaps must remain visible through closeout; archiving plans does not make their evidence current. | ✓ Applied at v1.48 close — 2/10 phases current, seven stale, Phase 245 gaps_found |
| Shift verification left and minimize human handoffs | Prefer deterministic checks, browser automation, CI evidence, and durable machine-readable receipts; reserve human review for irreducible judgment or external actions. | ✓ Recorded as the default in `VERIFICATION-POLICY.md` and this project's Verification Default |

| Close v1.50 as a partial internal milestone with explicit deferred requirements | Stale routes and consumed source-bound attempts made further execution unavailable within the approved scope | ✓ Approved 2026-11-10; four satisfied, one adjusted, four deferred; no release/tag |
| Keep performance claims tied to measured comparable samples | Replay wiring cannot establish speed when the population is empty | ✓ Zero comparable pairs; median and p95 remain null |
| Treat green main CI separately from dirty local changes | CI on one exact SHA does not validate edits outside that SHA | ✓ Run 42756400672 is green on 970055abcf1ee4e8b5d8ebcf79de0eeecf4f223d; diagnostics edits remain unproved |

## Evolution

This document evolves at phase transitions and milestone boundaries.

**After each phase transition** (via `/gsd-transition`):
1. Requirements invalidated? → Move to Out of Scope with reason
2. Requirements validated? → Move to Validated with phase reference
3. New requirements emerged? → Add to Active
4. Decisions to log? → Add to Key Decisions
5. "What This Is" still accurate? → Update if drifted

**After each milestone** (via `/gsd-complete-milestone`):
1. Full review of all sections
2. Core Value check — still the right priority?
3. Audit Out of Scope — reasons still valid?
4. Update Context with current state

---

<details>
<summary>Archived milestone “Last updated” footers (v1.0–v1.17 execution log)</summary>

- **2026-05-27** — **`/gsd-complete-milestone` v1.28**: archived **`v1.28-REQUIREMENTS.md`**, **`v1.28-ROADMAP.md`**, **`v1.28-MILESTONE-AUDIT.md`**; archived phase directories **127–130** under `milestones/v1.28-phases/`; live **`REQUIREMENTS.md`** removed; tag **`v1.28`**.
- **2026-04-24** — **`/gsd-complete-milestone` v1.17**: **`MILESTONES.md`** + **`RETROSPECTIVE.md`**; live **`REQUIREMENTS.md`** removed; tag **`v1.17`**; **`ROADMAP`** link → **`milestones/v1.17-REQUIREMENTS.md`**.
- **2026-04-24** — **`/gsd-complete-milestone` v1.16**: archived **`v1.16-REQUIREMENTS.md`**, **`v1.16-ROADMAP.md`**; live **`REQUIREMENTS.md`** removed; tag **`v1.16`**.
- **2026-04-24** — **`/gsd-complete-milestone` v1.15**: archived **`v1.15-REQUIREMENTS.md`**, **`v1.15-ROADMAP.md`**; live **`REQUIREMENTS.md`** removed; tag **`v1.15`**.
- **2026-04-24** — **`/gsd-complete-milestone` v1.14**: archived **`v1.14-REQUIREMENTS.md`**, **`v1.14-ROADMAP.md`**; live **`REQUIREMENTS.md`** removed; tag **`v1.14`**.
- **2026-04-24** — **`/gsd-complete-milestone` v1.13** (planning-only): archived **`v1.13-REQUIREMENTS.md`**, **`v1.13-ROADMAP.md`**; live **`REQUIREMENTS.md`** removed; no Hex tag (no library version bump).
- **2026-04-24** — **`/gsd-complete-milestone` v1.12**: archived **`v1.12-REQUIREMENTS.md`**, **`v1.12-ROADMAP.md`**; live **`REQUIREMENTS.md`** removed; tag **`v1.12`**.
- **2026-04-23** — **v1.11** phases **71–72** complete; archived **`v1.11-REQUIREMENTS.md`** + **`v1.11-ROADMAP.md`**; live **`REQUIREMENTS.md`** removed.
- **2026-04-23** — **v1.10** phases **68–70** complete; `/gsd-complete-milestone` archived planning + tag **`v1.10`**; live **`REQUIREMENTS.md`** removed.
- **2026-04-23** — **v1.9** phases **66–67** complete; `/gsd-complete-milestone` archived planning + tag **`v1.9`**; live **`REQUIREMENTS.md`** removed.
- **2026-04-23** — **v1.8** phases **63–65** complete; `/gsd-complete-milestone` archived planning + tag **`v1.8`**; live **`REQUIREMENTS.md`** removed.
- **2026-04-23** — **v1.7** phases **60–62** complete; `/gsd-complete-milestone` archived planning + tag **`v1.7`**; live **`REQUIREMENTS.md`** removed.
- **2026-04-23** — **v1.6** phases **57–59** complete; `/gsd-complete-milestone` archived planning + tag **`v1.6`**; live **`REQUIREMENTS.md`** removed.
- **2026-04-22** — **v1.5** phases **53–56** complete; `/gsd-complete-milestone` archived planning + tag **`v1.5`**.
- **2026-04-22** — v1.4 phases **41–52** complete on ROADMAP; milestone wrap via `/gsd-complete-milestone`.
- **2026-04-21** — Phases **50** (Nyquist + `install_golden_contract`), **49** (`45-VERIFICATION.md`, **AUD-08**), **48** / **47** (44/43 verification), **46** (GA matrix gap closure).
- **2026-04-20** — Phase **41** (**GA-01**); `/gsd-new-milestone` opened v1.4.
- **2026-04-19** — v1.3 shipped; live `REQUIREMENTS.md` removed for next milestone.
- **2026-04-17** — v1.2 shipped.
- **2026-04-11** — v1.0 shipped + v1.1 milestone start notes.
- **2026-04-09** — Phase 8 account lifecycle completion notes.

</details>

*Last updated: 2026-07-31 — Phase 233 LIBRARY-SUITE-ECONOMICS complete (6/6 plans; verification passed 16/16). Phase 234 is next.*

*Last updated: 2026-05-28 — Phase 136 (Verification Proof Bundle + Narrative-Honesty Corrigendum) shipped (PROOF-01, DOC-01). PROOF-01 proof bundle run on release-branch HEAD — five hard test/docs gates green (full `mix test` 2252/0, `test/sigra/audit/` 60/0, dep-off lane 2246/0, `test/example/` 236/0, `mix docs --warnings-as-errors` exit 0); `mix credo --strict` recorded as a non-CI-enforced local advisory (506 pre-existing library style/design issues disclosed, non-blocking — the 2 enforced custom Sigra checks pass). Per-phase `131–136-VERIFICATION.md` all filed with canonical dash-prefix names (132 history-preserving rename, 133 backfilled). DOC-01 v1.25 EMAIL-RAILS Mailglass corrigendum landed across MILESTONES.md/PROJECT.md/CHANGELOG.md (the library-resident adapter + `--with-mailglass` flag did not land; recipe-only host-owned `Sigra.Mailer` posture). PROOF-01 + DOC-01 reconciled in-place. **v1.29 SUITE-INTEGRATION shipped and archived on 2026-05-29 via `/gsd-complete-milestone` — milestone audit passed (16/16 requirements, 6/6 phases, 5/5 integration, 2/2 flows); ROADMAP/REQUIREMENTS/audit archived to `milestones/v1.29-*`, live `REQUIREMENTS.md` removed for the next milestone, tagged `v1.29`.***

*Last updated: 2026-05-28 — `/gsd-new-milestone` opened **v1.30 TRUST-HARDENING** (Operator Confidence & Debt Closure). The named milestone arc was exhausted through v1.29; v1.30 deepens shipped substrate per the arc's ranking rules. Scope: `mix sigra.doctor`, `Sigra.OptionalDeps` SOT, recipe-contract test fixtures, deprecation-removal timelines, sister-repo recipe-contract verification, proof/docs at close. Phases continue from **137**. Note: 88 stale phase directories (pre-v1.29 + un-archived v1.29 `131–136`) remain in `.planning/phases/` — destructive `phases.clear` was deliberately skipped (no number collision at 137+); recommend a `/gsd-cleanup` archive pass.*

*Last updated: 2026-05-29 — Phase 140 (Deprecation Hygiene + Verification & Docs Close) shipped (DEPR-01, DEPR-02, PROOF-01, DOC-01) — the final phase of **v1.30 TRUST-HARDENING**. The 2 live `@deprecated` functions now carry concrete Hex-SemVer removal targets (`Sigra.MFA.Trust.cookie_opts/0` → 0.4.0, `Sigra.Account.audit_forced_password_change/2` → 0.5.0) with migration notes, rendered into published docs (Gate 8 proof). DOC-01 closed: `mix sigra.doctor` operator section in `guides/recipes/deployment.md` + 3 maintainer sections in `MAINTAINING.md` (OptionalDeps SOT, recipe-contract fixture, deprecation timeline); ROADMAP Phase 137 reconciled to 3/3 Complete (D-12). PROOF-01 eight-gate bundle filed at `140-VERIFICATION.md` (status: passed): 6/8 hard gates green; 2 non-green results are pre-existing/environmental and recorded verbatim — Gates 1/3 install-test failures are the local Xcode-license/argon2-NIF compile block (CI unaffected), Gate 7 doctor exit-1 is the `test/example/` passkeys-on-plaintext-stub wiring gap. Code review: 1 Warning (WR-01 deprecation since-vs-removal version-axis inversion) + 2 Info deferred to tracked todos. **All v1.30 phases (137–140) complete — milestone ready to close via `/gsd-complete-milestone`.** Carry-forward to milestone close: WR-01 version-axis reconciliation; deferred phase-138 doctor Info findings (IN-01/02/03, untagged from 140 — not folded in); REQUIREMENTS.md traceability gaps (SCIM-01/CORR-01/GLUE-01); 88 stale phase dirs pending `/gsd-cleanup`.*

*Last updated: 2026-05-29 after v1.30 TRUST-HARDENING milestone — **shipped and archived via `/gsd-complete-milestone`**. Milestone audit re-run (post-137-closeout) found **11/11 requirements satisfied, 4/4 integration seams WIRED, 3/3 flows intact** — `gaps_found` reflected process/hygiene only, and all four were closed retroactively at this close: filed `137-VERIFICATION.md` from existing UAT/VALIDATION/SECURITY evidence; reconstructed `138-VALIDATION.md` (State B) and signed off `139-VALIDATION.md` (State A) → all 4 phases now Nyquist-compliant; ticked OD-01/OD-02 in REQUIREMENTS.md. WR-01 dual-version-axis deprecation wart resolved to "accept + document" (dual-axis note added to MAINTAINING.md; library-wide `@doc since:` re-keying kept as an open tracked todo). ROADMAP/REQUIREMENTS/audit archived to `milestones/v1.30-*`, ROADMAP collapsed in place, live `REQUIREMENTS.md` removed for the next milestone, tagged `v1.30` (not pushed). 3 deferred tech-debt todos acknowledged in STATE.md (phase-135 cross-milestone, WR-01 version-axis, phase-138 doctor IN-01/02/03). Phases continue from **141**; re-rank `MILESTONE-ARC.md` before `/gsd-new-milestone`. Still pending: 88 stale phase dirs await a `/gsd-cleanup` archive pass.*

*Last updated: 2026-05-29 — `/gsd-new-milestone` opened **v1.31 DEMO-SHOWCASE** (Seed-rich Evaluator Demo Showcase). `MILESTONE-ARC.md` re-ranked first: DATA-LIFECYCLE/SUITE-INTEGRATION/TRUST-HARDENING marked shipped, DEMO-SHOWCASE promoted to SELECTED-next, greenfield SCIM explicitly deprioritized below it and the subsequent 1.0 Hex cut + adoption push. Goal: turn `test/example/` into double-duty adopter proof + click-around evaluator showcase (seed-rich personas, deterministic `seeds.exs`, one-command spin-up, README "try it locally" lane, Playwright over seeded data). The unbuilt remainder of v1.29's deferred "reference starter app"; extends `test/example/` (no new repo). Research-first chosen. Phases continue from **141**.*

*Last updated: 2026-05-31 after v1.31 DEMO-SHOWCASE milestone — shipped and archived via `$gsd-complete-milestone`. ROADMAP/REQUIREMENTS/audit archived to `milestones/v1.31-*`; live `REQUIREMENTS.md` removed for the next milestone; phases continue from **145**.*
*Last updated: 2026-06-01 — Phase 150 (Issue Triage & Bugfix Cadence) shipped. Requirements MAINT-01..MAINT-03 validated.*
*Last updated: 2026-06-01 — Phase 151 (Ecosystem Sync & Hex Dependency Management) complete.*
*Last updated: 2026-06-02 after v1.33 POST-1.0-MAINTENANCE-AND-STRATEGIC-BETS milestone — shipped and archived via `$gsd-complete-milestone`. ROADMAP/REQUIREMENTS/audit archived to `milestones/v1.33-*`, phase artifacts moved to `milestones/v1.33-phases/`, live `REQUIREMENTS.md` removed for the next milestone, and the close audit passed with 10/10 requirements satisfied. Phases continue after **153**.*
*Last updated: 2026-06-03 — `/gsd-new-milestone` opened **v1.34 ADMIN-UI-COHERENCE** (admin UI coherence & needs-led journey pass). Explicit user-promoted exception to the Post-1.0 "polish is not default roadmap" posture, justified by the admin UI being the evaluator-facing showcase + generated-host adoption surface (Clear integration path / Great DX North Star). Scope locked: polish the 6 existing admin screens + enrich seed data, consolidate duplicated components into a shared `Sigra.Admin.Components` module, harden the needs-led landing, heaviest effort on under-iterated areas (two Overview landings, org overview, per-user audit, audit mobile). No net-new surfaces, no nav restructure, no token-layer work. Verification automated-only (playwright admin-checkpoints {chromium,mobile,dark} + axe + admin-generated parity; coverage closed by ADDING checkpoints). Research-first chosen. Kickoff brief: `~/.claude/plans/recap-sigra-v1-0-0-ga-cached-puppy.md`. Phases continue from **154**.*

*Last updated: 2026-06-05 after v1.34 ADMIN-UI-COHERENCE milestone — shipped and archived via `$gsd-complete-milestone`. ROADMAP/REQUIREMENTS/audit archived to `milestones/v1.34-*`, phase artifacts moved to `milestones/v1.34-phases/`, live `REQUIREMENTS.md` removed for the next milestone, and the close audit passed with 25/25 requirements satisfied. Phases continue after **160**.*

*Last updated: 2026-06-05 after v1.35 BRAND-SYSTEM-PRESSURE-TEST milestone — shipped and archived via `$gsd-complete-milestone`. ROADMAP/REQUIREMENTS/audit are archived to `milestones/v1.35-*`, phase artifacts live under `milestones/v1.35-phases/`, live `REQUIREMENTS.md` was removed for the next milestone, and the close audit passed with 20/20 requirements satisfied. Phases continue after **167**.*

*Last updated: 2026-06-03 — Phase 154 (Design Contract + sg-notice) complete — COMP-03, COMP-04 validated. Committed `guides/reference/admin-design-contract.md` (the governance contract: 10 canonical component jobs with winning CSS/ARIA/motion-incl-explicit-"not-animated"/when-NOT-to-use, plus 3 page archetypes — Overview/List/Detail — as explicit component compositions) and registered it in the mix.exs ExDoc extras. Added the `.sg-notice` style (base + 4 tone variants) inside `@layer sg-components` in `test/example/.../app.css` — a behavior-preserving selector-rename of `.sg-list-row[data-tone]` (same tokens/color-mix/ring-opacity asymmetry, no new `!important`). No LiveView or Playwright-baseline changes (verifier 4/4, status passed). Code review: 1 Warning fixed in-phase (WR-01 — the doc's `app.css` line citations were shifted by this changeset's own CSS insertion; corrected to 1421–1443 / 1463–1473); WR-02 (sg-notice/sg-list-row tone-rule duplication has no drift guard) deferred to a tracked pending todo for the 154→156 migration window. Phases continue from **155** (KEYSTONE: build `Sigra.Admin.Components`).*

*Last updated: 2026-06-04 — Phase 155 (Shared Component Foundation, KEYSTONE) complete — COMP-01, COMP-02 validated (verifier 9/9, status passed). Built `lib/sigra/admin/components.ex` — the lib-owned `Sigra.Admin.Components` module with all 10 canonical admin function components in contract order (`stat_link`, `stat`, `task_card`, `summary_chip`, `applied_chip`, `empty_state`, `page_back`, `scope_ribbon`, `notice`, `skeleton`), each declaring explicit `attr`/`slot` contracts, `attr :class, :any, default: nil` merged as `class={["sg-…", @class]}`, and `attr :rest, :global`. The `notice` component ships its target `sg-notice`/`data-tone` form with no default live-region role (D-07/D-08). Module is intentionally UNWIRED this phase — no LiveView consumes it (that is Phase 156); original `defp`/inline markup stays in place. COMP-02 proof: `test/sigra/admin/components_test.exs` — 10 DB-free `render_component/2` tests (7 strict byte-equal goldens from original markup, 1 target golden for `notice`, 2 structural asserts for `stat`/`skeleton`), all green, each carrying a drift message citing the design contract and forbidding Playwright baseline re-records (D-13). Also wired the CI gate so `example_playwright_smoke` `needs: [release_ref_guard, library_tests]` (D-14) and corrected the design contract's notice ARIA entry to the no-role form (D-09). Full suite green (2333 tests, 0 failures). Code review: 1 Warning fixed in-phase (WR-01/WR-02 — `notice/1` was the only component missing the `attr :class` merge mandated by D-02, a latent duplicate-`class` hazard for Phase 156; commit 5ad22cda added the attr + merge and updated `@notice_golden`); 3 Info deferred (IN-03 orphaned `<dt>/<dd>` in `summary_chip` is verbatim behavior-preservation — a Phase 156 `<dl>`-wrapper note, not a defect). Phases continue from **156** (adopt shared components on baselined screens).*

*Last updated: 2026-06-12 — `/gsd-new-milestone` opened **v1.38 BRAND-V2** (brand pressure-test v2 + integrated logo redesign). Strategic-bet lane; user-promoted exception to the polish posture (brand = evaluator-facing adoption surface, same class as v1.34). Scope: 14-section audit v2 of `brandbook/` (KEEP/TIGHTEN/REWORK/ADD/REMOVE + szTheory suite architecture), committed opentype.js OFL outlining toolchain, 5–7 logo candidates incl. ≥2–3 integrated typemarks via Playwright render-critique loop, human ratification gate, full ratified asset system (incl. subtitle variant + dark social card), brand book HTML v2 + version-bumped tokens, propagation to installer/example under unchanged filenames with sg-* sync + baseline recapture + hygiene gate. Constraints: no rectangular logomark container, tight logotype proximity, subtitle-free main lockup, ember-anchored tunable palette, SVG-only commits, no font binaries. Deferred: README/social adoption (fast-follow), HexDocs theming, landing page, PNG pipeline, sibling brandbooks. Kickoff plan: `~/.claude/plans/brand-book-pressure-test-squishy-eich.md`. Phases continue from **178**.*

*Last updated: 2026-06-04 — Phase 157 (Overview Landings, Highest Effort) complete — LAND-01..04 validated (verifier 15/15, status passed). Both Overview LiveViews (`lib/sigra/admin/live/index_live.ex` Global, `organization_live.ex` Org) redesigned into the shared "front-door" archetype: `mount/3` split with a `connected?(socket)` gate (disconnected path assigns loading state with zero DB queries; connected path runs queries inline) (LAND-04); needs-review alarm `<.notice role="status">` promoted as the first element above the task grid (LAND-01); canonical archetype order header → alarm → task grid → demoted posture strip → capability/tail (LAND-02/03); `<.skeleton>` shapes matched to replaced content during load (`aria-busy`); Org view also dropped the old "Scoped attention" card + nested-`<p>` notice (D-07) while preserving the Members + Pending-invitations demoted tail (D-05); `sg-posture-strip__risk` anchor deleted from both. Coverage closed by ADDING (not re-recording): 4 new ExUnit two-mount-proof tests in `admin_shell_test.exs` (10/10 green; skeleton-on-GET vs data-on-live + archetype-order asserts) and 2 new Playwright checkpoint slugs `global-overview`/`org-overview` with a `.sg-metric-link__value` wait guard (6 new baselines ×3 projects, axe WCAG A/AA green ×3). `admin-design-contract.md` Overview Archetype updated with the Org-variant note. Code review: 1 Warning fixed in-phase (WR-02 — org skeletons were unclassed vs the global view's `sg-metric-link`/`sg-list-row`, causing layout shift + breaking the byte-coherent items-1-4 claim; commit 58068721); WR-01 (pre-existing alarm count/link mismatch — sums locked+deleted but deep-links locked-only), WR-03 (pre-existing `format_date` swallows `NaiveDateTime`), WR-05 (debatable `role="status"` on the connected?-gated notice), and WR-04 + IN-01..04 deferred to 4 tracked pending todos. SC5 axe gate shifted left from human_needed to automation (orchestrator booted a dev server + ran the checkpoint spec ×3 → 3 passed). Phases continue from **158** (Audit Mobile + Per-User Audit).*

*Last updated: 2026-06-13 — `/gsd-new-milestone` opened **v1.39 DS-COHERENCE** (admin/operator design-system fractal audit + hardening). Strategic-bet lane; user-promoted polish exception (admin UI = evaluator-facing + generated-host adoption surface) that also closes a real production-readiness gap — the admin `sg-*` CSS (~3,849 lines) is example-trapped today, so generated hosts mount the library admin LiveViews effectively unstyled. Locked decisions: (1) ship admin CSS to hosts as a distributed installer asset with merge-blocking example≡template parity (mirrors `sigra_auth.css`); (2) hand-rolled example-only `/admin/_design` gallery + `admin-design-{chromium,mobile,dark}` snapshot lane (no `phx_storybook` dep); (3) full fractal sweep in one milestone with a quality-tier ledger + merge-blocking monotonic guard so re-runs only move forward. Scope: tokens (L0) → components (L1) → meta-component groups (L2) → pages (L3) → flows (L4) + microcopy/IA sweep, judged against a fractal scorecard (D1–D11 + level add-ons) covering brand fidelity, Light/Dark/System, emilkowal.ski-aligned motion, interaction-state completeness, mobile-first responsive, GOV.UK IA, a11y (WCAG AA), and on-brand microcopy across happy/error/boundary. Methodology: subagent research + adversarial judge + synthesis per decision. Out of scope: auth-UI audit (token coherence only), re-litigating v1.34 component winners, brand/logo rework (v1.38), Tailwind, per-org branding, new surfaces. Kickoff plan: `~/.claude/plans/design-system-stress-test-serialized-candy.md`. Phases continue from **184**.*

*Last updated: 2026-06-20 — Phase 193 (Baseline, Observability & One-Line Wins) complete — BASE-01/02/03, CRIT-01, FLAKE-01 validated (verifier 6/6, status passed). First phase of v1.40 CI-PERF: committed the before-state CI baseline (`193-BASELINE.md`) every later phase diffs against; added `$GITHUB_STEP_SUMMARY` observability; banked the two cheapest wall-clock wins (decoupled `example_playwright_smoke` from `library_tests`; de-flaked the demo-showcase rgb assertion). Code review 0 blocker/2 warning/2 info; both warnings fixed in-phase (WR-01 caught a real self-inflicted regression — the new timing step was running the suite a second time). Phases continue from **194** (caching correctness & micro-job consolidation).*

*Last updated: 2026-06-19 after v1.39 DS-COHERENCE milestone — shipped and archived via `/gsd-complete-milestone`. All 9 phases (184–192, 39 plans, 63 tasks) complete; 42/42 requirements satisfied; no separate `/gsd-audit-milestone` run because Phase 192 was itself the terminal ratification gate (re-ran every scorecard, recaptured all baselines, reset both allowlists to empty, proved generated-host parity `RUN_PARITY=1`, monotonic guard green vs `origin/main`). ROADMAP/REQUIREMENTS archived to `milestones/v1.39-*`, ROADMAP collapsed in place to a shipped `<details>` block + stale 178–192 Phase Details pruned, live `REQUIREMENTS.md` removed for the next milestone. **No git tag** — v1.39 is an internal GSD planning milestone, not a Hex release (hex ships `v1.1.0`; v1.36–v1.38 were likewise untagged). 19 open artifact items acknowledged + deferred to STATE.md (1 stale-resolved debug session moved to `debug/resolved/`, 10 superseded pre-v1.39 admin-UI quick-tasks, 5 tracked todos, 3 dormant seeds SEED-004/005/006). Phase dirs 184–192 left in place (skip archival — `/gsd-cleanup` later). Phases continue from **193**; run `/gsd-new-milestone` for the next cycle.*

*Last updated: 2026-06-21 after v1.40 CI-PERF milestone — shipped and archived via `/gsd-complete-milestone`. All 6 phases (193–198, 20 plans, 40 tasks) complete; 18/18 requirements satisfied; milestone audit `tech_debt` (no critical blockers — 7/7 cross-phase integration wired, both E2E flows wired). **Headline: PR CI wall-clock 38.6m → 22.1m avg (−43%, n=3), 0 flakes introduced, 5 required-check names byte-stable.** The aspirational `<12m` fast-path stretch was NOT reached (binding floor is `example_playwright_smoke` ~22m; Playwright job sharding deferred) — disclosed honestly in `198-ACCEPTANCE.md`. ROADMAP/REQUIREMENTS/AUDIT archived to `milestones/v1.40-*`, ROADMAP collapsed in place to a shipped `<details>` block, live `REQUIREMENTS.md` removed for the next milestone. **No git tag** — v1.40 is an internal GSD planning milestone, not a Hex release (hex ships `v1.1.0`; v1.36–v1.39 were likewise untagged). 20 open artifact items acknowledged + deferred to STATE.md (the only v1.40-relevant pair is the Phase 197 CI-observed runtime proof for the re-gated design-gallery + recapture job — verified statically, closes on the next non-PR CI run; the rest are carried backlog/dormant seeds). Phase dirs 193–198 left in place (skip archival — `/gsd-cleanup` later). Phases continue from **199**; run `/gsd-new-milestone` for the next cycle.*

*Last updated: 2026-06-25 — `/gsd-new-milestone` opened **v1.41 ADMIN-UX-ELEVATION** (page-by-page admin/operator UI streamlining to award-grade). User-promoted polish-exception lane consistent with post-1.0 posture: the distributed admin `sg-*` design system + generated-host admin contract is the improvement surface. Thesis: v1.39 DS-COHERENCE built the grading machinery + audited surfaces but did NOT refactor real page compositions, so assembled pages still info-dump; the quality ledger already defines Tier 2 "Award-grade" and v1.39 left it undeclared for a future milestone — this is that milestone. Locked decisions: (1) scope = top-3 deep (User Detail, Users Index, Audit index+per-user) + consistency propagation to Overviews/Branding/gallery; (2) forward-only via the existing quality-ledger monotonic guard extended with objective Tier-2 proxies (ratchet cells 1→2, never regress); (3) real IA/interaction restructuring allowed within documented generated-host extension seams + Detail/List/Overview archetypes. Methodology per page: JTBD map → subagent-researched + adversarially-judged decision briefs → implement in shared `sg-*` components → stress across viewport/theme/state matrix → ratchet ledger. Foundation phase also stress-fixtures the demo seed data (≥25-event persona unblocks pagination, list-scale, long-string overflow). Out of scope: net-new surfaces, token-value/brand rework, PhoenixStorybook dep, non-admin screen redesign. Kickoff plan: `~/.claude/plans/design-system-stress-test-nifty-spring.md`. Phases continue from **199** (intended 199–204).*

*Last updated: 2026-06-26 — Phase 201 USERS-INDEX-ELEVATION complete (4/4 plans, 11 tasks; INDEX-01..04 validated). `users_index_live.ex` recomposed in place to an award-grade, search-first operator list: applied-filter chips consolidated inside the filter `<form>` as GET-contract navigation links (D-01/D-02), user-health metric strip demoted below search + slimmed to 3 chips (D-03), per-row status pills reduced to decision-bearing signals via `no_security?/1` (D-04), desktop-table + mobile-card DRYed behind shared `user_name_stack/1` + `user_status_cluster/1` field-slices with the frozen 5-column order preserved (D-05/D-06), `extra_badges`/`extra_columns` host seam exercised from the example app (D-07), unstyled `sg-chevron` removed across the CSS triple-copy (D-11). Honest pagination proven at list-scale (2500-user dev DB → `Next page` nav, D-08); `users-index-live` ledger cell ratcheted to bare Tier 2 with proxy evidence (D-09); affected baselines recaptured through the gate with canaries byte-stable and both allowlists empty (D-10); design-contract List Archetype block rewritten (D-12). Verification passed 12/12 must-haves; targeted admin suite 48/0 + monotonic guard PASS. Executed sequentially on `main` (worktree isolation auto-degraded — Claude Code forks worktrees from `origin/main`, which lacked the unpushed plan files, the #683 divergence). Regression gate: 5 pre-existing/env failures, all proven external to Phase 201 (2 stale known-failure contract tests + 3 env-DB `UpgradeIntegrationTest`) — tracked in `.planning/todos/pending/2026-06-26-stale-known-failure-contract-tests.md`. Next: Phase **202** Audit Surfaces Elevation.*

*Last updated: 2026-06-26 — Phase 202 AUDIT-SURFACES-ELEVATION complete (5/5 plans, 12 tasks; AUDIT-01/02/03 validated). Both audit LiveViews elevated to a single, byte-coherent composition: extracted shared `audit_table_row/1` + `audit_pagination_nav/1` + `audit_empty_state/1` into `components.ex` (single `audit_tone/1`), collapsed `audit_user_live.ex` from 3 forms → 1 `sg-filter-panel` GET form with folded-in quick-toggle chips + native `<details>` advanced-disclosure (`from`/`to` → `type=date`), and rewired `audit_index_live.ex` to the matching disclosure + shared components — both deleting their duplicate `audit_tone`/`multi_page?`/`format_timestamp` helpers. Event codes deferred to a per-row `<details>` (desktop 4-column density cut). Test seams: strict 2-code-per-row Playwright content-equivalence guard (D-06) + deterministic ExUnit pagination boundary test (≥26→nav, ≤25→absent; D-10) — both audit suites 8/0, full example admin suite green. Both ledger cells ratcheted to Tier 2 with honest proxy evidence; monotonic guard PASS (36 cells, 2 increased); Audit Explorer archetype added to the design contract. Executed sequentially on `main` (worktree auto-degrade, #683). Code review: no blockers, 2 warnings (WR-01 desktop codes-in-`<details>` = ratified design; WR-02 per-user pagination ExUnit coverage gap) filed as a `resolves_phase:203` follow-up. Verification 8/9: the SC-3 **mobile** visual leg was deferred to **Phase 204** by decision — the audit mobile checkpoint captures sit downstream of the `impersonation-banner` axe gate (pre-existing `.vt-status-pill` contrast failure in Tasklane demo styling, unrelated to the audit pages) in a single linear Playwright test, and unblocking it is Phase 204's chartered job; chromium + dark baselines recaptured clean. Tracked in `.planning/todos/pending/2026-06-26-audit-mobile-baseline-recapture-phase204.md` + `202-UAT.md` G1. Next: Phase **203** Consistency Propagation.*

*Last updated: 2026-06-26 — Phase 203 CONSISTENCY-PROPAGATION complete (5/5 plans, 10 tasks; PROP-01/PROP-02 validated). The elevated Tier-2 bar propagated to the lean surfaces without recomposition: dropped the org roster's always-on "Confirmed" pill (D-02) and demoted the global overview's Authentication-coverage chip (D-03) so the reduced-pill vocabulary from Phase 201 now renders identically across org/global overviews + Users Index; promoted branding's three private preview components (`color_field`/`preview_pair`/`detail_input`) into `Sigra.Admin.Components` with explicit `attr` decls and no `raw/1`, call-sites rewired, CSS triple-copy byte-stable (D-05); added the branding `#restore-defaults-overlay` ConfirmDialog Playwright case proving the same 7 APG gates + axe-while-open as user-sessions (D-06); documented the new Branding/Workbench archetype in the design contract + UI principles (PROP-02, D-07/D-11); ratcheted the index/organization/branding ledger cells 1→2 with honest Tier-2 proxy evidence and folded the PAGE-04 todo (D-08/D-09); proved global+org overview recapture idempotent with empty allowlists (D-10). Verification passed 18/18 must-haves (verifier independently re-ran the branding modal Playwright case + monotonic guard). Executed sequentially on `main` (worktree auto-degrade, #683 origin/HEAD unresolved). Two in-scope post-execution regression fixes the executors missed, both committed and re-verified: extended the glossary auth-replica carve-out to `components.ex` after the `preview_pair` promotion relocated the "Log in" replica copy (`dcf17259`), and updated `IndexLiveTest` for the D-03 demoted coverage chip (`52e61339`). Code review: no blockers, 3 warnings + 4 info (advisory) — WR-01 (glossary carve-out exempts only the login replica, not the email replica; clean today, latent drift trap) carried forward. The 202-filed `per-user-audit-pagination-test-coverage` follow-up was re-tagged `resolves_phase: 203 → 204` (203 never touched it; the global-index leg was already closed by 202's D-10, the per-user leg remains genuinely open). Next: Phase **204** Terminal Ratification.*

*Last updated: 2026-06-27 — v1.41 ADMIN-UX-ELEVATION SHIPPED (6 phases / 26 plans / 56 tasks; LEDGER/FIXT/DETAIL/INDEX/AUDIT/PROP/RATIFY 18/18 validated). Milestone audit `tech_debt` (0 critical blockers); 9 forward/dormant items acknowledged-deferred in STATE.md. ROADMAP collapsed, REQUIREMENTS archived to milestones/v1.41-REQUIREMENTS.md. Next milestone TBD via /gsd-new-milestone.*

*Last updated: 2026-06-28 — Phase 206 L1-COMPONENT-ELEVATION-WAVE-A complete (v1.42 ADMIN-DS-ELEVATION; 4/4 plans, 8 tasks; COMP-01 validated, verifier 4/4 passed). Delivered: (1) `scripts/ci/admin-css-conformance.sh` + hermetic self-test (10/10) — a merge-blocking guard asserting zero `transition: all` and no raw hex outside `:root` token blocks, sibling-shaped to `quality-ledger-monotonic.sh` and reusable across Phases 207–211; (2) code-level audit of all 8 L1 components (notice, notice_link, stat, stat_link, summary_chip, task_card, applied_chip, audit_row) across interaction-state / target-size / light-dark, plus the one raw-hex fix (`.sg-btn--danger.is-armed` `#fff` → `var(--sg-color-on-brand)`) propagated byte-coherent to both real generated copies under `priv/static/assets/` (components_test 35/0); (3) `admin-fractal-scorecard.md` motion-token prose corrected to cite real `--sg-motion-*` / `--sg-ease` families (zero `--sg-duration-*`); (4) all 8 L1 ledger rows flipped 1→bare `2` with accurate evidence (real target-size values — `applied_chip` remove cited honestly at ~22×22px near-threshold, not falsely ≥24×24), monotonic guard PASS (36 cells vs origin/main). The phase CSS change renders on **zero** design-gallery boards → zero baseline recapture was the correct outcome; an executor's out-of-scope darwin `--update-snapshots=all` (57 baselines + 12 darwin board-cfg-*) was caught and reverted (`43f5a3e4`) because committed baselines are ubuntu/CI-native by design (SEED-006 + the `admin_design_recapture` CI job; hard-gating `design_gallery` on ubuntu). Executed sequentially on `main` (Playwright/example-boot is impractical under worktree isolation). Deferred Phase-205 debt (missing ubuntu board-cfg-* baselines, local-main-behind-origin #58–#60 mg-1/2/5 divergence, ~12 Phase-205 behavioral failures) tracked in `.planning/todos/pending/2026-06-28-phase205-debt-ci-native-board-baselines.md`. Next: Phase **207** L1 Wave B + L0 Token Layer.*

*Last updated: 2026-07-01 — Phase 209 JUDGMENT-LEVEL-PAGE-PASS complete (v1.42 ADMIN-DS-ELEVATION; 6/6 plans, re-verification PASSED 7/7; PAGE-01/PAGE-02 validated). Ran the adversarial persona/JTBD rubric fresh against current source for all 8 admin pages (all scored `actionable`, roll-up index + `panel-schema-check.sh` validator), then remediated every actionable verdict under the monotonic guard: Overviews (killed bare "All clear" → "No flagged accounts", de-duped Total-users, org empty-states → `<.empty_state>`); User Detail/Sessions/Branding (de-duped sessions count, "Manage sessions" → primary, entity-name H1, security-preserving revoke copy, new `scope_copy/1` helper); cross-page composition (audit scope_ribbon moved above header, chips-post-form ratified as the Audit-Explorer archetype, users-index confirmed no-regression, ledger evidence refreshed — no tier decreases). Added the CI-native ubuntu `admin_checkpoint_recapture` job (checkpoint analog of `admin_design_recapture`). Compile clean (warnings-as-errors); admin ExUnit 97/0; monotonic guard PASS (36 cells). Executed sequentially on `main` (worktree auto-degrade, #683 origin/HEAD unresolved). Code review 0 blocker / 2 warning / 4 info: IN-01 (dead `@summary_posture` assign) fixed in-phase; **WR-01 was a real bug** — the recapture job self-gated via `snapshot-canary-guard.sh --base HEAD`, which classifies a tracked-at-HEAD canary's recapture as `modified` (forbidden), so it would fail its own gate; user-approved fix (`eb066b49`) removed the circular in-job guard + delete-before-recapture step, making the job recapture → open a human-reviewed PR (canary tripwire stays armed on `fast_checks`). WR-02 (unwired `panel-schema-check.sh`) + Info nits + the post-merge recapture-PR/`PR #63`-green validation deferred to `.planning/todos/pending/2026-07-01-phase209-code-review-deferred.md`. Next: Phase **210** Remaining Cell Elevation (user-sessions + 3 persona flows → Tier-2).*

*Last updated: 2026-07-02 — **v1.42 ADMIN-DS-ELEVATION SHIPPED + MILESTONE CLOSED** (9 phases 205-212 incl. inserted 208.1 + 212 / 36 plans / 52 tasks; 15/15 requirements validated; milestone audit `tech_debt`, 0 critical blockers). Whole admin design-system fractal (L0→L4) at Tier-2, all 36 ledger cells bare `2` locked forward-only; reusable persona/JTBD judge instrument shipped. Merged via PR #63 (fast-forward to origin/main) — status flipped to shipped only after required gates went green (D-16). ROADMAP collapsed, REQUIREMENTS archived to milestones/v1.42-REQUIREMENTS.md; 13 open items acknowledged-deferred + 2 Phase-212-resolved items closed to `resolved/` (STATE.md Deferred Items). No git tag (D-09). Next milestone TBD via `/gsd-new-milestone`.*

*Last updated: 2026-07-02 — `/gsd-new-milestone` opened **v1.43 STABILIZE** (short maintenance/hardening lane; phases continue from **213**). Deliberate pause after nine consecutive admin-UI/brand/DS milestones (v1.34–v1.42) to prove foundation health and pay down real debt before refocusing on admin/operator UI cleanup in the *next* milestone. Locked scope: (1) health proof + clean local `mix test` signal (resolve `Chimeway.Repo` startup noise); (2) SEED-004 latest-Phoenix forward-compat (`<.button type>` vs phx.new ≥1.8.8 + drop 1.8.7 pin); (3) real-bug/robustness/review debt clear (Oban-enqueue-when-unsupervised guard, deferred phase-200 + phase-209 code-review items incl. unwired `panel-schema-check.sh`, stray Hex `1.20.0` version-ranking wart, demo `app.css` comment corruption). Explicitly NOT this milestone: new config/installer features (runtime auth-prefix override, `mix sigra.migrate`, white-label auth/email theming), UI-adjacent demo nits (fold into next UI milestone), CI-perf/SEED-005, future-bet seeds (001/002/003/007). Next: define REQUIREMENTS.md → roadmap.*

*Last updated: 2026-07-02 — Phase **213 Latest-Phoenix Compatibility** complete (v1.43 STABILIZE; 2/2 plans, verification PASSED 9/9; COMPAT-01/02/03 validated). SEED-004 latest-Phoenix forward-compat closed: reblessed the install golden fixture under `phx.new 1.8.8` (single expected `config :phoenix_live_view, root_tag_attribute: "phx-r"` delta; two extra files carried only phx.new 1.8.8's cosmetic HexDocs-URL reformatting in moduledoc comments — adjudicated benign, D-05 guard correctly not tripped), proved COMPAT-01 fresh-host compile-clean under `--warnings-as-errors` with **zero** source change (the `<.button type>` concern was verified a non-issue — `type` is a built-in LiveView global), then flipped all 11 `phx_new 1.8.7` archive pins → concrete `1.8.8` across the 3 workflow files + refreshed CLAUDE.md/CONTRIBUTING.md/mix.exs/local-development.md + the phase-198 DX-contract test (same commit, Pitfall 2), added a `rebless_golden --check` hard-gate drift-detector (D-06) and D-11 resolved-version asserts to both smoke scripts, and proved COMPAT-03 via the generated-host acceptance chrome smoke. D-09 load-bearing ordering honored (fixture committed before pins flipped). Executed sequentially on `main` (worktree auto-degrade — the `#683` guard couldn't self-fire because `worktree.base-check` is absent from this gsd-tools build; forks default to stale `origin/main`, 11 commits behind local `main`, so single-plan-per-wave worktrees were correctly dropped for the main-tree path). Commits `d5797e91` / `654a183a` / `6cab0c5a`. Next: Phase **214** Debt & Robustness Clear.*

*Last updated: 2026-07-03 — **v1.43 STABILIZE SHIPPED + MILESTONE CLOSED** (3 phases 213-215 / 11 plans / 18 tasks; 13/13 requirements validated). Phases 214 (debt clear: Oban guard, `delete_session/3` IDOR guard, app.css corruption + CI guard, Chimeway.Repo + conditional `:upgrade` skip, panel-schema-check retired + stray `v1.20.0` tag deleted) and 215 (terminal ratification: library 2404/0 + example 323/0 recorded as release signals, deferred-items ledger reconciled, HEALTH-04 gated on all 5 required CI checks) executed via `/gsd-execute-phase` — worktrees force-degraded to sequential on `main` (this gsd build lacks `worktree.base-check`/`verification.status`/`git.base-branch` verbs). Surfaced the never-CI'd 51-commit body as ship **PR #67** (`ship/v1.43-stabilize`), all 5 required checks green, then **merged via merge-commit `85d85ca1`** (`/gsd-ship`; no admin bypass — `required_approving_review_count=0` so CLEAN/mergeable). Phase 215 served as the milestone audit (no `/gsd-audit-milestone` run). Milestone close: archived ROADMAP/REQUIREMENTS to `milestones/v1.43-*`, hand-curated the MILESTONES entry (CLI globbed noisy `one_liner`s), moved v1.43 phase dirs → `milestones/v1.43-phases/`, and completed the **overdue v1.42 phase-dir archive-move** (205-212 → `milestones/v1.42-phases/`, missed at v1.42 close). No git tag (internal milestone; avoids Hex-version collision). 19 `audit-open` items acknowledged-deferred (10 completed quick-tasks are the known false-flag; the rest reconciled/deferred by 215-03). Close-out commits ride a follow-up PR (ruleset blocks direct push to main). Hex `1.20.0` retire still owner-manual. Next: `/gsd-new-milestone` — the owner's direction is admin/operator-UI cleanup + feedback.*

*Last updated: 2026-07-03 — `/gsd-new-milestone` opened **v1.44 ADMIN-UX-RATCHET** (Phases 216–220). Meta milestone: AUTOMATE award-grade admin UI/UX evaluation + forward-only ratcheting (adversarial LLM persona/JTBD + graphic-design panels, deterministic-first with LLM-residual) so the owner escapes the tedious manual hunt-and-fix loop — then apply it in one broad elevation wave. Deep research done in plan mode (3 Explore + 3 Plan agents; design at `~/.claude/plans/a-pure-ui-ux-cleanup-peaceful-star.md`): ~70% of scaffolding already exists (quality-ledger monotonic guard, persona/JTBD rubric, fractal scorecard, `/admin/_design` gallery + ~115 baselines, machine-readable tokens). Locked decisions: verify-then-climb gradient (re-verify existing Tier-2 vs rendered output, then a finer award sub-score above the ceiling — all 36 cells already read Tier-2 from the manual era); lean ~5-phase shape; auto-apply safe-class fixes with per-fix auto-revert + review-PR sign-off. Invariant: LLM never gates CI / never flips a ledger cell (durable signal stays 100% deterministic). Designed around cite-and-flip (evaluate rendered output, never code) + LLM-nondeterminism (judge off the merge path). Next: define REQUIREMENTS.md (HARNESS/PANEL/RATCHET/AUTOFIX/ELEVATE/RECAP/RATIFY) → roadmap.*

*Last updated: 2026-07-04 — Phase **217 Adversarial Panel + Auto-Fix Safety Rails** complete (v1.44 ADMIN-UX-RATCHET; 8/8 plans incl. gap-closure 217-08; re-verification PASSED 7/7; PANEL-01/02 + AUTOFIX-01/02 validated). The 4-lens LLM panel (3 persona/JTBD + 1 graphic-design, k=3 consensus, settled-findings suppression) evaluates deterministically-clean surfaces under a forced-finding floor, dedupes into a stable fix queue (`fix-queue-build.mjs` the sole `open_findings` writer), and auto-applies only provably-safe copy/token fix classes with per-fix `git revert` on regression — the whole chain proven by an injected-regression test. Gap-closure **217-08** (the deferred live-check debt from the first UAT pass) closed three items: (1) aligned `admin-panel.sh` PILOT_SURFACES with the `admin-render-sha.json` render matrix on the same board-mg-5/9 surfaces (LOCKED Option 2 — repoint the panel, never render pilot surfaces), so a live run enumerates cells with real on-disk bundles; (2) hardened `judge.mjs` so the empty-DOM refuse guard runs BEFORE any Anthropic SDK import/construction and added a deterministic KEY-FREE `judge-cli.test.mjs` (4/4, no skip — 0 calls on cache hit, k=3 on miss via injected SDK double against a real board-mg bundle); (3) seeded one appliable in-band SPACE-token finding and made the SC-4 apply→rail-trip→`git revert`→waive chain run AUTONOMOUSLY and API-free inside a throwaway git clone of committed HEAD — asserted by an automated `<verify>` (git log/reflog/ledger-diff/settled-findings.tsv), turning the previously human-blocked SC-4 into an automated check. Invariant held: LLM never gates CI and never flips a ledger cell — JUDGE-CI-01 preserved (`admin-panel.sh`/`admin-autofix-loop.sh` wired into NO CI lane; only `judge-cli.test.mjs` joins `fast_checks`), new board-mg cells introduced at `open_findings: 0` (monotonic guard PASS vs merge-base), no seed render cell, no committed key. One sound deviation: `fix-queue-lint.sh` exempts exactly-0 sentinel cells from the cross-surface open_findings-agreement check (nonzero-cell consistency + null/negative checks stay enforced). Executed sequentially on `main` (worktree auto-degrade — `worktree.base-check` reports origin/HEAD unresolved, #683). Verifier independently reproduced the throwaway-clone SC-4 chain. 217-UAT.md reconciled (SC-2/SC-4 → resolved; residual TRUE-live SC-2 paid run documented as OPTIONAL/post-merge/non-gating). Todos: `panel-pilot-surface-render-mismatch` closed; `admin-eval-first-nav-flake` + `probe-ids-single-source-d12` re-pointed to Phase 218 (genuinely open follow-ups 217-08 did not touch). Commits `ca1c03a9` / `665a304c` / `d8b571c2`. Next: Phase **218** Elevation Wave + Nit Cleanup.*

*Last updated: 2026-07-09 — Phase **220 Terminal Ratification** complete (v1.44 ADMIN-UX-RATCHET; **final phase**, 4/4 plans / 6 tasks; verification PASSED 4/4 must-haves, independently re-verified; RATIFY-01 validated). Milestone now 5/5 phases + 36/36 plans (100%). Landed four on-branch ratification artifacts and DOCUMENTED (did not execute) the deferred ship per D-13/215 precedent: (220-01, SC-4) relocated the `_require('cheerio')` call in `scripts/ci/evidence-anchor-check.mjs` below the no-bundles exit-0 guard (line 107 > guard 99, D-10 lazy-require — NOT npm-ci-reorder, NOT root-package.json) so `fast_checks` exits 0 on a bundle-free checkout without weakening the D-09 deterministic cite-and-flip gate (still armed: 132 bundles/3808 findings PASS locally), + closed the folded cheerio TODO to `done/`; (220-02, SC-2) added three ADDITIVE D-04 freshness notes to `guides/reference/admin-eval-runbook.md` (33/+0, no rewrite per D-03) — you-are-here preamble (local gitignored `eval/` loop vs CI-native ubuntu/amd64-ONLY committed-baseline recapture, never darwin), the EXPECTED merge-boundary `impersonation-banner` canary-red (never allowlisted), and a `recapture_branch`/`release_ref_guard` cross-ref; (220-03, SC-1) ran the two monotonic ratchet guards + self-tests LIVE against the real `origin/main` merge-base (`f2e54612`) and recorded `220-LIVE-GUARD-CONFIRMATION.md` — `quality-ledger-monotonic.sh` PASS (36 cells) is the SUBSTANTIVE forward-lock; `award-guard.mjs` exit-0 is a skip-path (main predates the award ledger, PI-1) with its substantive lock intra-branch + 14/14 self-test; framed on-branch as PREVIEW vs the authoritative on-PR committed-HEAD proof (216 SC-5 trap); (220-04, SC-3/D-13) drafted `220-QUARANTINE-PR-BODY.md` (baselines-only 3-PNG `impersonation-banner` canary-rebirth PR — required Example Playwright smoke green = positive amd64 byte-proof, non-required `fast_checks` red = expected-by-design on the never-allowlistable canary, D-08 GITHUB_TOKEN-no-retrigger footgun → push via PAT) + `220-CLOSE-READINESS.md` (four landed commits, exact ordered deferred ship sequence: quarantine PR merge-FIRST → release-please #66 v1.2.0 → terminal full-branch merge-commit PR with `.planning/` (D-11: NOT squash, NOT `/gsd-pr-branch` filtered) → `/gsd-ship` → v1.3.0 → `/gsd-complete-milestone`; SC-1..SC-4 signal map; affirmative SC-4 panel-absence proof: `panel-ci-isolation.test.sh` PASS 3/3 + zero-match `ci.yml` `run:` grep for panel/loop orchestrators). Invariant held: LLM panel advisory + off every required-check lane; no guard weakened/allowlisted; `snapshot-canary-guard.sh` untouched (only Phase-219 change). Executed sequentially on the unmerged `gsd/phase-219…` branch (194 ahead of origin/main) — worktrees force-degraded because this gsd build lacks the `worktree.base-check`/`verification.status` verbs (#683). Per D-13 Phase 220 did NOT self-merge any PR (none opened — `gh pr list` clean; PR #66 still OPEN) and did NOT archive the milestone; `220-VALIDATION.md` intentionally stays `draft`/`nyquist_compliant` not-yet-true until the live CI proof lands on the terminal PR. Next (operator, OUTSIDE the phase): execute the `220-CLOSE-READINESS.md` deferred ship sequence, then `/gsd-complete-milestone` for v1.44.*

*Last updated: 2026-07-10 — `/gsd-new-milestone` opened **v1.45 RELEASE-CURRENCY** (phases continue from 221). Maintenance-first/post-1.0 lane chosen over an 11th UI milestone: **get Sigra current and trustworthy on Hex.** Root cause mapped: Hex is stuck at v1.1.0 because release-please auto-publish (`release-please.yml` → `hex-publish` job, gated on `gate-ci-green`) has been blocked since 2026-07-03 — `ci-gate` is red on every push to `main` from a **push/schedule-only, PR-invisible** `Upgrade smoke` `<.button type>` warning-as-error; v1.2.0 (#66) + v1.3.0 (#74) were cut + tagged + GitHub-released but silently never published. Four target features: (1) fix the `<.button type>` upgrade-smoke blocker (lib + installer template + example parity, golden re-bless) → `ci-gate` green; (2) publish v1.2.0 + v1.3.0 contiguous + retire stray `1.20.0` so `latest_stable` resolves to GA; (3) release-lane hardening so a red gate can't silently strand a release (Upgrade-smoke PR-visible/alerting + auto-publish fails loudly); (4) ship-honest generated-host debt (security-adjacent WR-01 installer `scope:` fix + golden re-bless, WR-02 copy, app.css corruption-guard false-negative, up.sh --help). Human-gated: `mix hex.retire` + publish dispatch (interactive Hex write-auth). Deferred: FEAT-01/02/03, SEED-005 CI-perf, further UI. Next: define REQUIREMENTS.md → roadmap.*

*Last updated: 2026-08-02 — Phase **234 Hygiene, Supply Chain, and Contributor DX** complete (21/21 plans; verifier 7/7, status passed). `mix ci` is the executable contributor/PR parity path, release-critical actions and Dependabot coverage are fail-closed, every Playwright spec has an exact executable owner, SEED-006 evidence is ratified, and completion now admits exactly the six named evidence slots. The final gap also reblessed the generated `config/dev.exs` golden from stale Phoenix 1.8.7 scaffold bytes to the pinned `phx_new` 1.8.8 output. Phase 235 terminal ratification is next.*

*Last updated: 2026-09-09 after Phase **235 Terminal Ratification — Measured, Not Read** completed (13/13 plans; verifier 11/11, UAT 2/2, Nyquist compliant, security threats open 0). Authenticated source-complete evidence closes FAST-01 at n=52 and p50=469 seconds; GATE-05 remains independently complete with its protected 93-row ownership proof. v1.47 is 6/6 phases and 67/67 plans complete, ready for `$gsd-complete-milestone v1.47`.*

*Last updated: 2026-09-15 — `/gsd-new-milestone` opened **v1.48 CLEAN-BASELINE** (phases continue from 236). Housekeeping/release-readiness lane chosen over the W-3/W-4 auth-UI proof milestone, which is deliberately queued next. Evidence gathered this session: `ci-gate` intermittently red on `main` via a flaky `Generated admin Playwright smoke` (the v1.45 silent-strand mechanism recurring); `pages build` red on every push; Hex `latest_stable_version` still the phantom `1.20.0`, unretired, so `{:sigra, "~> 1.0"}` misresolves; 28 `v1.NN` planning tags + 11 `phase-238-*` proof tags polluting the release-tag namespace (ADR-003 footgun, still being fed); 171 planning-bookkeeping references in `lib/`+`priv/templates/`, 5 of them dead `.planning/` paths incl. one shipping to adopters; 18 open PRs, 19 local / 31 remote branches, 3 stale worktrees, 6 stashes, 41 pending todos. Six target features: (1) green main honestly; (2) unambiguous release namespace + cut the release, incl. gated Hex `1.20.0` retire; (3) clean shipped surface; (4) clean git working state; (5) drain the PR/todo queue; (6) retire v1.47's dishonest debt (TEST-01/02 supersession, fictional parity guard, composite-action supply-chain gap). Also corrected a stale Current State claim that `1.4.0` was latest — `v1.5.0` is live. Human-gated: `mix hex.retire sigra 1.20.0 invalid`. Out of scope: W-3/W-4 auth-UI runtime proof, admin/operator-UI iteration, `.planning/` pruning, BFG history slimming, all new features. Next: define REQUIREMENTS.md → roadmap.*


*Last updated: 2026-09-17 after Phase **238 Tag Guard, Then Tag Deletion** completed (6/6 plans; verification passed, UAT 1/1, security threats_open 0 across a 35-entry register). REL-01 satisfied as a **supersession** — its "server-side ruleset + paired contract test, demonstrated RED, before any deletion" holds, but its implied SemVer-validator mechanism does not: Tier 1 `tag_name_pattern` is enterprise-gated and was rejected live (`HTTP 422`) on this Free-tier repo, so the landed Tier 2 `creation` rule with `exclude: refs/tags/v*.*.*` is a shape guard. REL-02 satisfied: 39 tags deleted from a committed allowlist (never a glob), one literal name per invocation, `pre_delete_sha` captured for every ref, release surface unchanged and zero untagged drafts. The last UAT item — whether the `tag_ruleset_drift` observer actually executes post-merge — was closed by evidence, not by eye: observe run `35249205910` ran the job green (`live tag-namespace ruleset (id 23574716) matches the committed snapshot`). Recorded trap: two earlier observe runs at the same head SHA reported the RUN green while the job was `skipped` (its guard is `workflow_run.event != 'pull_request'`), so a green run is not proof — only the job's own conclusion and stdout are. Carry-forward: `.planning/todos/pending/2026-09-17-tag-ruleset-drift-observer-*` now tracks three items — the unreachable `ABSENT` branch, the unpaginated ruleset list, and the absent assertion that the job ran; all three fail closed. **Never run `git gc`, `reflog expire` or `prune`** — the allowlist's `pre_delete_sha` column is Phase 245's forward-feed and the deleted objects must stay reachable by SHA. Phase 239 (`priv/templates/` sweep + one batched re-bless) is next.*

*Last updated: 2026-10-06 — Opened milestone v1.49 RELEASE-1.6.0; phases continue at 246. Package version 1.6.0 was selected from existing Release Please PR #224 by user delegation. Four bounded phases cover the committed generated-confirmation fast-follow, release-source readiness, exact-source automation, and publication. Shift-left verification is the default per VERIFICATION-POLICY.md.*

---
*Last updated: 2026-10-12 after starting v1.50 CI-SPEED-AND-RELIABILITY with user-confirmed scope.*

*Last updated: 2026-10-12 after Phase 252 implementation and verification; Phase 253 discussion is next.*

*Last updated: 2026-10-23 after Phase 253 implementation and final verification; Phase 254 discussion is next.*

*Last updated: 2026-10-24 after Phase 255 passed verification; v1.50 milestone audit remains next.*

*Last updated: 2026-11-07 after reconciling Phase258’s six readiness GETs and fixing the exact candidate-commit route allowlist. The one-use claim is consumed; CISPEED-01/02 remain open and no measurement claim is made.*

*Last updated: 2026-11-07T15:17:27Z after recording Phase258 Plan03’s consumed preparation halt, reconciling spend, and routing to local readiness repair.*

*Last updated: 2026-11-07 — Phase258 recovery05 proposal `8fe0e938b8afc3d1d992b03019df9ae00a8e24fd434b2b00fc2c85e64fb9a3db` passed local checks and the production verifier. The exact-approval checkpoint is active; the prior attempt stays consumed, CISPEED-01/02 remain open, and this route refresh did not authorize hosted work.*


*Last updated: 2026-11-08T10:58:30Z — Phase258 local recovery completed. Root cause and route: `.planning/recovery/opengsd-health-20261106/phase258-local-repair-01/LOCAL-REPAIR.json` (SHA-256 `11c7bb793849117b5ba6731f94512f3ae4f7b273896b92909f3993d3762c313f`). Next: `$gsd-plan-phase 258 --skip-research` to add a distinct continuation plan while preserving halted Plan03. Any hosted action waits for approval of its exact new source-bound scope.*

*Last updated: 2026-11-09 — Plan05 was added after the Gen09 publication-schema halt. The current helper accepts Phase258 reservations; Gen09's archived helper did not. Plan05 is ready in Wave1 and covers a local production-path regression, complete fresh budget/source binding, run-history estimates, then one exact proposal decision before any new external action. See `.planning/recovery/opengsd-health-20261106/phase258-plan-route-02/POST-PLAN-PHASE-PLAN-INDEX.json` and `.planning/phases/258-re-anchor-cispeed-proof-under-fresh-source-scope/258-05-PLAN.md`.*

*Last updated: 2026-11-09T17:02:51Z — Phase258 Plan05 Task1 prepared a locally verified Gen10 proposal (SHA-256 `5d0bf89efa4bf86fefc8317b35c71de66b6e5144b1a50ccdcf7cd1b6e7d7ca09`); source, publisher and persisted-reader checks passed, with zero new external activity. The proposal waits at one exact-scope decision; if approved, Plan05 Task3 continues under its fixed caps/deadline. CISPEED-01/02 remain unproved. See `.planning/execution/258/generations/phase258-recovery-10/PREP-PROPOSAL.json` and `.planning/recovery/opengsd-health-20261106/phase258-continuation-10/LOCAL-PROPOSAL-VERIFICATION.json`.*

*Last updated: 2026-11-09T22:34:42Z — The exact Gen12 proposal was approved and production-authorized. Its one-use claim is prepared but unconsumed; the bounded preparation attempt has not started. No external spend or performance sample exists. See `.planning/execution/258/generations/phase258-recovery-12/PREP-APPROVAL.json` and `.planning/recovery/opengsd-health-20261106/phase258-execution-wave-01/POST-APPROVAL-ROUTE.json`.


*Last updated: 2026-11-09T23:07:22Z — Gen12’s one approved preparation invocation halted and is recorded in `258-05-SUMMARY.md`; its one-use claim is consumed. Phase258 has no ready plans. Continue the two offline verifier repairs; no new GitHub action is covered by Gen12. See `.planning/recovery/opengsd-health-20261106/phase258-continuation-12/ATTEMPT-RECONCILIATION.json`, `.planning/recovery/opengsd-health-20261106/phase258-continuation-12/INDEPENDENT-VERIFICATION.json`, and `.planning/recovery/opengsd-health-20261106/phase258-execution-wave-01/POST-SUMMARY-READINESS.json`. CISPEED-01/02 remain open.*


*Last updated: 2026-11-10T04:37:01Z — Restored the active route to Phase253 Plan185, the only live ready plan; it still awaits exact approval for PR372. Phase258 Plan05 remains halted after its consumed Gen12 attempt. The two offline verifier repairs pass, but there is no workflow or performance sample and the old proposal source binding is stale. See `.planning/recovery/opengsd-health-20261106/phase258-continuation-12/LOCAL-REPAIR-VERIFICATION-01.json` and `.planning/recovery/opengsd-health-20261106/phase258-continuation-12/ROUTE-REFRESH-03.json`.*


*Route update 2026-11-10T04:57:39Z: Phase258 budget review found no preparation headroom under current limits after reserving the unchanged comparison. See `.planning/recovery/opengsd-health-20261106/phase258-budget-review-01/CAPACITY-REVIEW.json` and `.planning/recovery/opengsd-health-20261106/phase258-budget-review-01/ROUTE-REFRESH-04.json`.*

*Last updated: 2026-11-10 after the approved v1.50 partial internal closeout; see the archived audit for deferred outcomes.*
*Last updated: 2026-11-16 after Phase 261 — verified on the corrected PR #382 head; awaiting owner approval to merge before Phase 262 execution.*

---
*Last updated 2026-12-21 after Phase 276 (v1.54).*
