# Milestones

## v1.53 Generated Auth Proof (Shipped: 2026-12-21)

**Phases completed:** 4 phases, 17 plans, 37 tasks

**Key accomplishments:**
- Fresh installer passkey sign-in now reaches the discoverable options route, and the existing CI command exercises both generated-host configurations.
- Fresh generated passkey sign-in keeps its alternate methods accessible, recovers through real password sessions, and displays controller feedback.
- Installer auth routes now reconcile with seven rendered option branches and typed browser evidence, with the stale passkey-options TODO closed from the exact fresh-host request.
- Generated registration now works in LiveView and controller-only hosts, with browser proof across passkey settings and narrow/theme accessibility states.
- The generated reset request is reachable from password sign-in, renders in controller and LiveView hosts, and returns equivalent acknowledgement with actual local delivery.
- The generated reactivation journey now restores scheduled accounts, preserves sign-out behavior, and passes the current public-auth browser matrix.
- Generated confirmation links now redeem only for the signed-in owner, and both generated Core modes accept emailed code groups with optional host-configured limits.
- Signed password resets now claim one exact token transactionally, revoke generated sessions on success, and return both generated UI modes to normal sign-in.
- Invitation claims now serialize acceptance and revocation in PostgreSQL, while generated hosts issue and deliver through runtime endpoint configuration.
- Fresh generated hosts now prove confirmation and reset completion across both Core modes, plus delivered invitation signup and truthful stale-link recovery.
- Nine generated authentication golden mirrors now match an isolated render while the pre-existing shared router admin edit remains intact.
- The generated auth matrix now proves six invitation branches in both Core modes, records a real controller confirmation state transition, and verifies full installer parity from a clean committed tree.
- Generated account settings now deliver email changes, bind confirmation to the signed-in owner, and verify password rotation against active sessions.
- Passwordless users now have account- and session-bound email step-up, and first-password changes revalidate fresh proof at the mutation boundary.
- Owner-scoped session revocation and deletion recovery are implemented. The current restored-settings state now passes measured contrast and axe checks across supported theme resolutions.
- Fresh generated hosts prove backup-code recovery, controller MFA, and real passkey enrollment and removal.
- The local generated-host matrix passes across all five compositions, and default global admin remains available when Organizations is disabled.

**Closeout:** `override_closeout`. Phase 275 executed all five plans but halted pending source reconciliation and the hosted PROOF-05 lane, so the milestone closed with one known gap: generated-host auth browser specs are not yet proven in the owned pull-request/push CI lane. That gap and the branch reconciliation it depends on are Phase 276 of v1.54.

**Known verification overrides:** 12 newly acknowledged, 98 carried forward from a prior close (see STATE.md Deferred Items).

**Un-acknowledged at close (11):** the acknowledge writer could not target these. Three archived v1.51 phase directories exist twice (`259-…`, `260-….1`, `261-…`); the scanner reads the stale `.1` copies while the writer resolves to the maintained originals, which already record `status: resolved`. They therefore still read as open and are carried into Phase 276 as duplicate-directory cleanup.

---

## v1.52 Operator Storybook (Shipped: 2026-11-21)

Completed and audited locally. [Milestone audit](milestones/v1.52-MILESTONE-AUDIT.md)

**Phases completed:** 3 phases, 5 plans, 8 tasks

**Key accomplishments:**
- A loopback-only Phoenix Storybook review now renders a deterministic Tasklane Users specimen and returns reviewers to the mounted admin application.
- Production-faithful Phoenix Storybook Users and status_mark specimens pass preview, access-boundary, default-off, package, and generated-host checks.
- Fixed Alice's seeded audit chronology and return path, corrected Users status pills, and verified Morgan's real global detail denial.
- A task-first Storybook catalog now follows Alice’s real Acme investigation through production-rendered Users, detail, audit, controls, and distinct seeded outcomes.

---

## v1.51 BRAND-IDENTITY-ADOPTION (Closed: 2026-11-21 — override_closeout)

**Phases completed:** 10 phases, 86 plans, 182 tasks

**Classification:** Internal planning closeout, not a product release. The audit remains `tech_debt`: 53/53 requirements, 10/10 phases, 17/17 integration links, and 7/7 end-to-end flows pass; three current TODOs were acknowledged and exact reset/magic-link timing remains unproved. **Known verification overrides:** 3 newly acknowledged, 96 carried forward from prior closes (see STATE.md Deferred Items).

**Delivery state:** PR #384 remains open and unmerged. Its recorded GitHub head `b2af88bdb962197b8b274399355bc86284068300` has successful required CI; the local follow-up commit `e61220bdd` is not on that PR head. No merge, release, tag, publication, or public issue was created by this closeout. Quick-task archives were skipped because their milestone provenance is unknown.

**Archives:** `milestones/v1.51-ROADMAP.md`, `v1.51-REQUIREMENTS.md`, `v1.51-MILESTONE-AUDIT.md`, and `v1.51-phases/`.

**Key accomplishments:**
- ADR 005, a public brand-compatibility guide and a contract.md section that state the frozen and add-only surfaces, the three ownership lanes and who owns each surface's identity, with one doc-contract test that fails when a decision or heading goes missing.
- A root brand.sha256 manifest (72 files, verifiable with stock `shasum -a 256 -c`), a `.gitattributes` byte-exact guard and one ExUnit module that fails on any added, removed or changed byte under brand/, plus a binary-aware privacy scan of every vendored file that is clean on the real tree without any allowance.
- A test-only `loginSubmit` Playwright helper (`#login_form button:not([type="button"])`) now replaces all 11 "Log in" button-text locators across 6 files, with an example-host ConnTest proving the selector matches exactly one element, so the Phase 262/263 copy changes cannot break browser tests.
- A pure-filesystem ExUnit contract that every documented `{:sigra, "<req>"}` tuple across README, guides, docs and generator templates is a three-segment `~> X.Y.Z` requirement and that all of them are identical, with planted-input controls proving it can go red.
- Three committed TSV copy inventories (host 4 rows, generated 608, library 322) kept equal to a fresh extraction by an exact-equality test, with an opt-in regeneration flag, a positive control and an independent msgid recount.
- A 13-row public-surfaces registry and an example-host harness that proves three pre-auth surfaces identical for existing versus unknown identities, asserts three known leaks (passkey options, registration, lockout) still differ, and goes red exactly once on a planted leak.
- A three-scope copy scanner (README/guides lexicon, admin chrome, generated templates) with the brand book's Do-not-say words read from the pinned brand.json, matched only against copy segments, and a shrink-only baseline of 42 reviewed hits that fails on any new violation or stale entry.
- CLAUDE.md, AGENTS.md and the two admin guides now send executors to the v1.51 brand book in brand/ instead of the retired brandbook/ source, with a line-level doc-contract test that also forbids claiming admin token values already match the book.
- The README, six guides, the demo-showcase guide and the example README now claim only what the parity registry proves (one message for an existing and an unknown address at a single attempt, on sign-in and magic-link requests), say what is not covered, and a 37-test doc contract with a repo-wide sweep keeps it that way.
- ADR 006 logs the name lookups as a search log that says in its title it is not a clearance, records crosswake_sigra as an apparent own companion pending maintainer confirmation, defaults clear space to the book's 2 T rule, and carries a 21-row claims register that an 18-test doc contract keeps in step with all 13 enumeration registry rows; the phase gate then ran green with every control passing.
- The admin glossary now reconciles every brand book voice.term (17 at the pinned v2.0) in one 23-row Agrees/Differs table with seven rulings anchored to verified file:line product truth, guarded by a doc test that reads the book at run time and turns red on a missing term, a stripped marker or a drifted anchor.
- Three fix-tracking todos (passkey options existence oracle, lockout and rate-limit channels, deferred lib moduledoc over-claims) plus a parity-test assertion that keeps every registry todo path a real file, with a planted control proving the helper can report a missing one.
- Example-host reset request page repaired (route `:new` live action, binary-email call) and `password-reset-request` flipped from not_proven to a non-vacuous parity row, with a 6-test regression suite and a bounded claims-register row.
- Example-host confirm page made reachable in both session states (`live_session :confirmation` on `:mount_current_scope` plus a nil-safe `session_user/1`), and `confirmation-resend` flipped from not_proven to a non-vacuous parity row whose probe asserts identical redirect, flash, body and zero tokens for a payload email that is an existing account versus an unknown address.
- The enumeration-parity test no longer lets any account-existence surface be not_proven, and counts mfa-challenge (code kind) and confirmation-resend (payload ignored) as separate classes through `named_surface_violations/1`, which judges every named id on its own and is proven able to fail by five planted controls.
- The generated reset request page's two defects (a live route emitted without `:new`, and a user struct passed to a binary-only function head) are filed once with file:line evidence labelled read in source, the generated-confirm todo is narrowed to the non-live controller flavor that Phase 246 left open, and the `password-reset-request` row now references the new todo with the parity test requiring that reference to stay real.
- The README Enumeration row and the password-reset guide now say what the parity rows prove (sign-in, magic-link and password-reset requests, single attempt, example application, generated code not covered), the false "tests do not currently run a comparison" sentence is retired and guarded, ADR 006 and deferred-items.md agree, and the whole phase gate ran green with no owner override.
- Comparison-level PNG park on a local branch off origin/main: an explicit `SIGRA_PNG_COMPARE_SKIP` env switch on the three Playwright shard steps (axe and behavior keep running, unset means compare), pinned by a 17-test contract test with planted controls.
- A deterministic, privacy-scanned text catalog harness: a pure normalizer, 19 literal-assign renders of the eight library admin LiveViews, a guarded opt-in writer, and a hash-protected immutable `before` manifest, each guard seen failing once.
- Tier 2 (20 example admin pages on seeded .test personas, timestamps pinned in SQL at the source) and the generated lane (5 anonymous auth pages and 18 email builders from one fresh generated host) are now dumped as raw text, with the one real adopter defect they hit recorded instead of hidden.
- The PNG-compare park (PR #381, squash `4154a913e6c31f54f357587553c0dc7846ebc915` on main) is merged through the ruleset after a live two-polarity positive control and two separate owner approvals, with no admin, force or baseline recapture; Phase 261 is unblocked by this plan.
- A 63-file normalized text catalog (19 pure renders, 20 example admin pages on seeded .test personas, 5 generated auth pages, 18 generated emails, plus a hash-pinned MANIFEST.json) captured once while lib/ and priv/ were byte-identical to origin/main, proven deterministic across two timed captures and two fresh generated hosts, and write-protected by a refuse-to-overwrite writer and a live re-hash test.
- A byte-parity table that classifies all 8 installer-template assets (caught the example `sigra_auth.css` 18,205 bytes short, red first, then refreshed) and a two-fresh-installs proof that agrees after normalization and differs raw only in migration filenames and config salts, wired into `mix ci.install_golden` at about one minute of shard cost.
- `admin-css-conformance.sh` and `admin-token-completeness.sh` now run on every `mix ci` (right after compile, before any test), so the PR-required Library tests shard enforces raw-hex, raw-px, `transition: all` and token-drift rules on the shipped admin CSS with no `.github` diff; proven by a contract test, one observed failure through the real alias, and the guards plus their self-tests on `ubuntu:24.04`.
- The merged park PR is on the milestone branch with ADR 005 recording how it was authored, the full local gate, the fresh-host smoke, the example's final-CSS browser run and the before/after catalog (no differences) are all green, and Phase 260's own commits touch lib and priv only at the one shipped admin stylesheet.
- Instrument Sans and Red Hat Mono (woff2 plus both OFL texts) and the book's favicon pair copied byte-identical into the Sigra-owned example, with a brand stylesheet linked after app.css, favicon links emitted only on /admin pages, and a sha256 parity test that fails on one planted byte.
- The Kiln values are live in both themes under unchanged token names: one reviewed 44-row old-to-new table applied by hand to all four blocks of sigra_admin.css (dark accent Kiln Bright with a Char label, weights 400/600/700/700, ten additive tokens, a two-layer focus ring), proven equal to the stylesheet row by row under test, documented against brand/tokens.json, with the two pinned admin_test assertions reading from source and one block parser left in the suite.
- The two additive font tokens (host-inherited sans, system mono) and the selectors that apply them, interactive-control edges moved to the Control Edge token and the table header to the sunken ground, all as values on existing selectors with no new class, pinned by a 20-test rule-level contract file with planted controls and an arrow-glyph guard over the admin markup.
- The brand book's v2 lockup replaces the rail logo bytes at the frozen filenames (book file plus one inserted `<title>sigra</title>`, sha256-pinned), the shell images and the lockup box move to the book's 96px minimum with the 16px clearance and a 64px topbar, and every old-logo pin now reads its expectation from `brand/`.
- All 30 brand.json contrast pairs, every hover, active, armed, notice and chip state, the four kept tones on the new grounds and the token-level 3:1 pairs are proven over the shipped stylesheet in both ways each theme is shown, with exact oklab compositing, a fail-closed scan of every colour expression, and planted controls that go red, in `mix test` with no new script or job.
- The Playwright token pins now read their expected value from the template stylesheet or brand/tokens.json (with a state-aware active theme-switch text), three small helper files carry the readers, the contrast arithmetic and a non-vacuous Instrument Sans plus Red Hat Mono font guard, and the three Space Grotesk guards are gone with no new spec file.
- The existing axe gate now records what it cannot decide, a non-text 3:1 test measures the focus ring, control edge and logo square in both themes, a six-combination theme matrix proves the shown theme drives the brand tokens, focus ring and lockup, and a computed-style probe proves the font defaults, all run whole against a booted example app with no template change needed.
- Real-browser geometry and favicon proofs, plus a scoped Tasklane table-header contrast fix.
- Generated-host admin styling now ships from the installer with a tested Light, Dark, and System theme surface.
- The demo's Rail Accent preset now points at the demo's own Tasklane mark and the three stray files (the Phoenix-glyph logo.svg and both rail-accent marks) are deleted, with a before-and-after reference grep proving nothing referenced was removed and no PNG baseline touched.
- The Users list now shows one accessible status mark per user, using persisted-field precedence, approved wording, and the existing brand tokens.
- User detail and session pages now show consistent UTC activity times, truthful revoke confirmations, and overflow-safe support cards at narrow widths.
- Fail-closed 4a evidence covers stale CSS diagnostics, pinned 1.7.1 compatibility, support catalog changes, and Light/Dark browser checks.
- Per-user audit orientation and filter-aware empty copy, with scoped preset browser coverage and seven normalized audit snapshots.
- Approved overview review copy and scoped global audit empty/error states, with focused LiveView, browser, and catalog evidence.
- Organizations, branding preview, and admin navigation now follow the approved copy and token rules, with catalog and computed-style evidence across themes.
- Generated auth source strings now have a static, explicitly bounded inventory, with tests for raw strings, HEEx/JS forms, and shrink-only exception handling.
- Generated organization screens and demo auth actions now use the neutral sigra-auth class lane, with the existing switch and organization behaviors pinned by contract tests.
- New passkey installs use the resolved product name, generated email controls have distinct labels and IDs, and example plus fresh generated-host auth surfaces pass their identity, accessibility, and reflow checks.
- Generated registration, confirmation, and reset copy now follows the approved sign-in wording under a surface-scoped msgid ratchet, with host-owned Gettext workflow guidance.
- MFA, account settings, sudo, and session feedback now use the `sigra` Gettext domain with machine responses and authentication behavior preserved.
- Expired lockouts no longer appear active across the operator support views.
- Restored deterministic catalog rendering by pinning the canonical lockout policy in shared user-detail and users-index fixtures.
- Packaged theme-aware ExDoc branding and approved Hex metadata through the existing docs boundary
- Packaged approved logos and the social card with byte-verified showcase screenshots for ExDoc.
- Approved the public README identity, aligned adopter install examples, and isolated the resolver proof to pull-request CI.
- Bounded the published Sigra library claims and removed the completed prose-only registry blocker
- Current brand consumers now resolve to `brand/`, the legacy tree is removed, and both the Hex archive and generated ExDoc theme have passed their boundary checks.
- Recorded the deferred social-preview handoff and created a locally marked v1.51 announcement draft as the final product artifact.
- Proved the published Sigra pin resolves in pull-request CI and recorded the clean, still-unmerged Phase 263 delivery.
- Moved the 11 rejected sample email addresses to `.test` and restored the Phase 263 privacy gate without changing the checker or public release copy.
- Restored the Phase 263 full-diff privacy check with one exact Phase 267 policy-header exception and regression coverage for every other scanned source.
- The fixture rebless task now handles help and rejects unsupported arguments before changing the Mix environment or entering the fixture writer lifecycle.
- Admin navigation and scope focus rings, control-edge tokens, and real-browser evidence now agree across Light, Dark, and System themes.
- The existing axe scan now reports each undecided rule and target with deterministic check details while violations still fail the test.
- Phase 264 validation now passes on the exact open PR head, with responsive focus checks and honest axe and CI evidence.
- All 20 state backstops now have deterministic evidence, and the narrow approved label-wrapping fix passes the exact-head delivery gates.
- Locked-account sign-in now performs the configured dummy password verification and retains a generic failure across lockout variants.
- Encrypted queue admission and transactional worker checkpoints now deliver redeemable reset links with stable retries while preserving account-independent responses.
- Generated and Example recovery routes now enqueue requests consistently, while magic links are redeemed once against the account's current mailbox and sign-in policy.
- Reference-host recovery parity is covered, the existing generated install smoke now carries a durable no-Oban dispatcher probe, and the installer golden matches the updated templates.
- Generated hosts can configure durable reset and magic-link delivery, operators can diagnose queue availability across the supported Oban floor, and both local and hosted gates pass on one exact source SHA.
- Upgrade tests now discover the exact Phoenix archive through a supported Mix task and cannot be silently excluded in the required library CI lane.
- Tracked files now have a fast privacy and evidence-size ratchet with a tested first-baseline path and shrink-only updates.
- Admin eval now registers one unique administrator per project and reuses that project’s state across the unchanged render/probe cases.
- CI now runs early privacy checks, requires upgrade-test archive discovery, and preserves all admin-eval cases with three registrations; local and hosted gates pass on one exact source SHA.
- CopyScan now catches non-breaking-space entity separators and direct one-word auth messages without widening generic literal matching.
- CopyScan now recognizes readable raw-input values, discovers every library admin Elixir source, and records the current canonical brand references without changing reviewed fixtures.

---

## v1.32 Roadmap: Sigra (Backfilled: 2026-11-10)

**Note:** Synthesized from archive snapshot by `$gsd-health --backfill`. Original completion date unknown.

---

## v1.50 CI-SPEED-AND-RELIABILITY (Closed: 2026-11-10 — override_closeout)

**Classification:** Partial internal planning closeout; not a product release. No merge, package release, or Git tag.
**Phases / plans / tasks:** 8 phases, 164 plan records, 196 tasks.
**Requirements:** 4 satisfied, 1 adjusted, 4 deferred/open. The audit remains `gaps_found`.
**Current verification:** 2/8 phases complete and passed (252 and 255); Phase253 is `gaps_found`; Phase254 verification is missing; Phases255.1–258 are incomplete.

**Key accomplishments:**
- Added and retained source-identifiable CI timing, cost ranking, and replay paths.
- Preserved required-check failure semantics and the `mix ci` contributor entry point.
- Kept the saved comparison replay honest: `insufficient_data`, zero valid pairs, no median/p95 result.
- Reconciled stale phase routes and archived all eight phase histories with verified byte-preserving recovery copies.

### Known Gaps

- **CISPEED-01 / CISPEED-02:** No successful comparable pairs; the 20% median, p95 wait, and runner-cost targets remain unproved.
- **CIREL-01:** The selected registration failure remains unreproduced; Phase253 verification is `gaps_found`.
- **CIDX-02:** Current diagnostics edits have no proof on the exact source covered by main CI.
- **CIMEAS-01:** Accepted as an adjusted 2026-10-12 baseline; a fresh November snapshot is deferred.

**Main CI:** GitHub Actions run `42756400672` passed on `970055abcf1ee4e8b5d8ebcf79de0eeecf4f223d`. It does not cover the current dirty diagnostics edits.
**Known verification overrides:** 42 newly acknowledged, 54 carried forward from earlier closes (see STATE.md Deferred Items). These acknowledgements do not fix the underlying records.
**Archives:** `milestones/v1.50-ROADMAP.md`, `v1.50-REQUIREMENTS.md`, `v1.50-MILESTONE-AUDIT.md`, and `v1.50-phases/`. Phase archive bytes match all 1,398 preserved source files.
**Next:** `$gsd-new-milestone`. No source-bound retry, new GitHub request, merge, release, or tag is authorized by this closeout.

---

## v1.49 RELEASE-1.6.0 (Closed: 2026-10-12 — override_closeout)

**Classification:** Planning milestone closed at the user's instruction with one known failed readiness requirement. Sigra 1.6.0 was already published; this closeout performs no new release action.
**Implementation:** Six phases (246–251), 47 active plans with matching summaries, 73 tasks; four earlier plans were explicitly superseded.
**Verification:** 8/9 requirements proved. READY-01 remains unchecked and unsatisfied; READY-02 is satisfied. Phase 251 remains `gaps_found` at 9/10; Phase 246 is stale and the manager parser cannot read Phase 247's legacy verification format. No failed or missing check is promoted to passed.

**Key accomplishments:**
- Made generated confirmation work through an explicit submit, accept pasted spaced codes for the correct account, and show accessible success/error feedback.
- Added recurring generated-host confirmation checks on the required CI path.
- Hardened the release lane to check the exact source commit, restrict publish credentials, preserve active release evaluation, and retain success/failure/cancellation records.
- Proved the published 1.6.0 package, versioned docs, tag, and tested source agree in the recorded release evidence.
- Added an automatic ExDoc-index refresh and drift check for Release Please candidates.
- Accounted for all 15 captured PRs and 2,421 inherited items with recorded decisions and readable preservation copies.

### Known Gaps

- **READY-01:** The original exact-code approval was not found, saved readiness/non-publishing test records name different code, and the old owner report could not be independently confirmed. Bounded recovery is exhausted. These failures stay recorded and do not block new planning.
- The immutable published 1.6.0 source lacks its upgrade guide and README link. A separate current-documentation fix is queued; a later fix cannot change what the original package contained.
- Historical report freshness/parser issues remain overrides. The strict audit stays `gaps_found`, 8/9, with its original bytes retained.

**Known verification overrides:** 2 current records newly acknowledged as unfinished, 52 carried forward from earlier closes. Thirty unrelated open audit items were retained; a new corrective guide task remains open. This is not an all-items-clear or fully verified closeout.

**Archives:** `milestones/v1.49-ROADMAP.md`, `v1.49-REQUIREMENTS.md`, `v1.49-MILESTONE-AUDIT.md`, and `v1.49-phases/`. Exact byte comparisons cover all 361 phase files. Previous full state and handoff snapshots remain available.
**Tags:** None; internal milestone tags remain disabled.
**Next:** `$gsd-new-milestone` for the previously queued CI speed and reliability work. No missing historical record is required from the user.

---

## v1.48 CLEAN-BASELINE (Closed: 2026-10-05 — override_closeout)

**Classification:** Internal planning milestone closeout; no Hex release was published.
**Phases / plans / tasks:** 10 phases, 109 plans, 154 tasks.
**Outcome:** 21/27 requirements satisfied; GREEN-04, GREEN-05, REL-05, and SURF-01 partial; REL-06 and REPO-04 unsatisfied.
**Current verification:** 2/10 phases complete and passed; seven historical reports stale; Phase 245 gaps_found. These remain overrides, not passes.
**Git range:** b6e889c4 (2026-09-15) → 41c1d4ab (2026-10-05), 324 commits. No v1.48 git tag; milestone tags are disabled.

**Key accomplishments:**
- Reproduced and fixed the generated-admin audit-filter navigation race without retry-wrapping; preserved repeatable RED/GREEN evidence.
- Added a server-side planning-tag shape guard and removed the allowlisted planning/proof tags while preserving release tags.
- Removed adopter-visible bookkeeping from installer templates and added fail-closed leakage guards and a monotonic documentation ratchet.
- Reconciled the Hex retirement and docs-revert steps against the live API and HexDocs root; 1.5.1 was not published and Hex still reports 1.20.0 as latest stable.
- Measured the isolated Playwright update and deferred it with nonzero visual drift recorded; no recapture was opened.
- Kept branch cleanup fail-closed where historical identities and complete signed operation history could not be proven.

**Known gaps and carried debt:**
- REL-06: no 1.5.1 release receipt; latest_stable_version remains 1.20.0.
- REPO-04: 11 historical PR-base rows and 30 cleanup-history phase/family pairs remain unresolved; the approved tracking ref remains.
- Four requirements remain partial; seven phase reports are stale and Phase 245 remains gaps_found.
- The grep-driven inventory found 69 pending todo files, one unfinished quick task, three open seeds, four deferred items, one dormant seed, and two implemented seeds. No items were suppressed or acknowledged in this closeout because the repository marks audit-open unreliable/deprecated; see the audit and STATE.md.

**Verification overrides:** 8 phase statuses (seven stale, one gaps_found); no audit-open items newly acknowledged. The milestone audit remains status gaps_found and is archived at milestones/v1.48-MILESTONE-AUDIT.md.

**Next:** Define scope through $gsd-new-milestone. No Phase 246 is on the roadmap.

---

## v1.47 CI-EFFICIENCY (Shipped: 2026-09-15)

**Phases completed:** 6 phases, 67 plans, 93 tasks

**Key accomplishments:**

- Committed `ci-run-metrics.sh` (single-run + windowed `gh`-backed CI measurement, hermetic self-test wired into `fast_checks`) and opened `230-EVIDENCE.md` with both BEFORE observed-run slots captured — the D-21 ordering constraint that every other Phase 230 plan's proof runs through.
- Split `admin-design.spec.ts` into 28 `@snapshot`-tagged pixel-diff board tests plus a single untagged full-page WCAG 2.1/2.2 AA axe test per design project, pinned by a new ExUnit static contract test — coverage-neutral per the owner-ratified D-01 collapse.
- Wired `ci.yml` so the PR lane's `design_gallery` step runs only the 39 accessibility/behaviour tests (`--grep-invert '@snapshot'`) while a new `design_gallery_snapshots` step runs the 84 pixel-diff board tests on push/schedule/dispatch, in-job so a regression still reds the ruleset-required "Example Playwright smoke (full lifecycle)" context — proven locally by Playwright `--list` reporting exactly 39 and 84, and pinned by three new ExUnit contract tests whose regression guards were manually confirmed to fire.
- Single job-level `if:` demotes `admin_eval_render` off the PR lane (17m33s/PR), and a single workflow-level `concurrency:` block makes superseded PR runs cancel while every push/schedule/dispatch run sits in a structurally-unqueueable group of one.
- Fail-open docs-only classifier consumed at step level by the four app-behaviour ruleset-required lanes, extracted into a hermetically self-tested script so FAST-05's `docs_only=true` branch (unobservable on any pre-merge PR) still has falsifiable in-phase evidence.
- SHA-pinned, browser-set-scoped Playwright browser cache on `example_playwright_smoke` with an exact-hit-branched install, plus a hermetic `scripts/ci/playwright-cache-key-guard.sh` that fails `fast_checks` loudly if the cache key's version ever drifts from the resolved lockfile version.
- Every one of ci.yml's 22 jobs now declares an explicit `timeout-minutes` sized at ~2x its live-measured duration, and a per-job-block ExUnit contract makes that completeness property enforceable so a future job cannot land without one.
- `MAINTAINING.md` now carries a durable, verified-against-shipped-`ci.yml` three-tier enumeration of every construct that legitimately skips on a pull request after Phase 230, plus the two coverage-loss disclosures this phase introduces — living where Phase 231's GATE-03 and Phase 235's GATE-05 can find it after phase directories archive at milestone close.
- Completed Phase 230's before/after evidence ledger with four real CI runs (AFTER-PR, AFTER-PR-WARM, AFTER-NONPR, AFTER-CANCEL) and two explicit post-merge obligations, proving FAST-06's cache behavior as an observed miss-then-hit pair rather than a single-run claim.
- Extracted release-please.yml's inline ci-gate poll loop into `scripts/ci/wait-for-ci-gate.sh` with a testable CLI, raised the polling ceiling from 30 to 60 minutes (D-20), and proved the extraction end-to-end with a live invocation against a real completed push-to-main run (D-21).
- Killed the "webfont race" hypothesis and the "stale viewport read" hypothesis (H1) with real instrumented CI evidence, named the actual offending selector from quoted job-log payloads, and shipped a one-line `min-width: 0` WCAG 1.4.10 containment fix that took the generated-host lane from ~38%-flaky-red to a confirmed green dispatched run.
- `scripts/ci/notify-failure-issue.sh` now self-heals a missing `release-lane-rot` label before creating its tracking issue — fail-soft, so a denied `gh label create` can never again cost the HARD-02 loud signal the way it did on nightly run `30331796188`.
- `admin_eval_render` now installs both chromium and webkit (matching its `admin-eval-mobile` iPhone-13/WebKit project), and the `probes.ts` ember-class check derives from `classList` instead of the SVG-unsafe `className`, closing the two diagnosed bugs that made every b1-b6 harness phase fail before it could even be observed.
- Built `231-EVIDENCE.md` — one BEFORE-/AFTER- slot per success criterion plus a comprehensive per-lane nightly-equivalent disposition table showing zero currently-unaccounted-for reds, filed the two remaining undiagnosed defects (Actor-filter race, recapture hex.pm mirror flake), ran the pre-squash `[skip ci]` hygiene scan clean across 55 commits, confirmed the phase's true final commit fully green (`ci-gate: success`), and made the phase's final honest call: GATE-01 stays Pending because its literal text is a claim about a `schedule`-triggered run instance that has not yet happened, held even against exhaustive proxy evidence.
- 231-02's single leaf-only `min-width: 0` fix was proven insufficient by live evidence: this task fixed the same grid-item-automatic-minimum-width mechanism at three more nested layers (fieldset/label, the DaisyUI `.label` span, and h1-h3/p), caught and fixed a self-introduced CSS-specificity regression along the way, and only declared the lane proven after the fourth round landed 8 consecutive green dispatched runs.
- Each design-gallery render context now reuses one UI-authenticated, policy-valid Playwright session while preserving deterministic LiveView and Space Grotesk readiness.
- The blocking evidence checkpoint was replaced by deterministic GitHub CLI inspection and passed without human approval.
- PW-01 now has an ordered, re-fetchable GitHub-hosted receipt before any topology edit.
- All four example-app Playwright consumers now use one composite action for toolchains, caches, compile, database lifecycle, seeds, browser installation, Phoenix boot, bounded readiness, and route warmup.
- Five independently owned Playwright seams now execute as concurrent matrix jobs and converge on the unchanged protected `Example Playwright smoke (full lifecycle)` result.
- GitHub-hosted runs prove five retry-free isolated shards overlap, converge on the exact protected context, and cover every applicable non-PR shared-boot consumer.
- The ledger now separates the authentication-reuse measurement from shard economics and ties every Phase 232 requirement to final-head observed and structural proof.
- Parallel ordinary library shards now preserve CLI output while emitting deterministic, same-run JSON timing receipts retained as CI artifacts.
- A retry-free PR run now proves both ordinary library shards executed in parallel and supplies 217 deterministic per-file costs for later D-04 balancing.
- The six expensive Phoenix scaffold tests now run in an unconditional Postgres-backed receiver, while the byte-identical `Library tests` required context rejects any non-success ordinary or scaffold result.
- Two ordinary library workers now receive deterministic cost-balanced explicit path sets derived from the retry-free timing probe.
- Release Please now executes the reviewed dereferenced v5.0.0 commit, protected by a fail-closed release-workflow action inventory with mutation coverage.
- Weekly Dependabot coverage for Actions, Mix, and Playwright npm, backed by a hermetic contract that rejects YAML and filesystem drift.
- Every live Playwright spec now has a machine-checked CI owner, and the two useful admin behavior orphans run explicitly in the retry-zero Chromium shard.
- Immutable Release Please proof, honest Dependabot residuals, and a current 126-test gallery receipt close the GitHub-managed evidence boundary without reopening UI work.
- Eight persistence-sensitive example migrations and admin LiveView tests now follow native Elixir formatting, with warnings-clean example compilation.
- Formatter-clean enterprise, installer, doctor-task, and OAuth tests with focused execution proving existing assertions and generated golden bytes remain intact.
- Phase 234 now machine-checks its exact evidence inventory and refuses a completion claim while Dependabot receipts and the golden fixture verification remain red.
- DX-03 now has authenticated, strict-contract-validated Dependabot processing receipts for Actions, Mix, and Playwright npm dependencies.
- Each live Playwright inventory spec now proves its own direct invocation or one of two exact, resolved harness mappings.
- Phase completion now requires concrete six-slot evidence plus five exact command receipts bound to one reviewed SHA and a 30-minute UTC interval.
- Completion now validates an exact six-slot evidence ledger, with the installer golden reblessed for Phoenix 1.8.8 scaffold output.
- A fail-closed, inventory-pinned terminal ledger now maps all affected CI ownership across PR, push, and schedule while reserving FAST-01 claims for measured run data.
- A sealed 19-run PR window measured a 772-second p50, honestly recording FAST-01 as a miss with re-fetchable binding-pole evidence.
- Contributor topology and planning records now reconcile to the measured 19-run, 772-second FAST-01 miss, with one binding-pole residual and GATE-05 closed.
- Terminal CI claims are now recomputed from retained runs, bound to canonical receipt bytes, closed to the exact ownership universe, and resistant to contradictory contributor prose.
- One protected candidate attests 43 derived rows and stored p50 466 seconds, but FAST-01 remains open because the signed subject cannot independently prove the source population.
- A replayable FAST-01 evidence producer is now on protected main with exact blob proof, while a scoped Hackney 4 migration restored the required security gate without dispatching a measurement.
- Exactly one protected-main evidence run produced a signed, source-complete 52-run population whose authoritative wall p50 is 469 seconds and whose offline replay agrees exactly.
- Authenticated run `34350618761` closes FAST-01 at n=52 and p50=469 seconds across every closeout record while the rejected derived candidate and GATE-05 proof remain intact.
- A shared source-first validator now preserves every literal terminal conclusion, rejects lossy outcome maps, and keeps authenticated FAST-01 and protected GATE-05 proof independently green.

---

## v1.46 ADOPTER-EXPERIENCE (Shipped: 2026-07-27 — override_closeout, 8 audit findings deferred)

**Phases completed:** 6 of 6 (224–229), 6 plans. 15/15 requirements satisfied.
**Git range:** `8acf00a4` (v1.45 close-out) → `743864c0`. Body shipped as PR #104 (`40240903`, 114 files, +5,246/−1,475), guides as PR #111, plus PR #113 (PROOF-03 label fix). No git tag (Hex-version-collision convention — ADR 003).
**Milestone audit:** `milestones/v1.46-MILESTONE-AUDIT.md` — PASS WITH WARNINGS. 9 cross-phase seams connected, 0 broken flows, 0 blockers, 8 non-blocking findings.
**Closeout:** `override_closeout` — 13 audit-open items acknowledged (8 new audit findings, 4 pre-existing demo-DX quick tasks, 3 dormant seeds). Phases 224–228 carry no per-phase VERIFICATION.md by design (Phase 229 is the terminal-ratification phase and verifies all 15 requirements), which forces the override even though coverage is complete. Known verification overrides: 5 phases (see STATE.md Deferred Items).

**Delivered:** The *adopted* experience is now coherent end to end — what a developer generates into their app, what their end users see on auth surfaces, and what an operator sees in admin audit. Proven from a fresh generated host rather than from the example app: install → migrate → register/confirm → grant → login → `/admin` → audit filter → revoke → deny-on-next-request, with deterministic role-based Playwright/ExUnit evidence and no sleeps.

### Known Gaps (deferred at close)

- **W-3 — generated auth has browser coverage on exactly one surface** (login, no-passkeys). Registration, confirmation, reset, reactivation, sudo, invitation acceptance, settings, MFA, backup codes, passkeys and sessions are proven by source-string assertion plus a warnings-as-errors compile. This is the milestone's real gap and the parent of two others.
- **W-1 — a two-branch conditional was half-fixed.** The duplicate-`Email`-label defect the owner caught during PROOF-03 review still exists in the passkey-primary branch; PR #113 fixed only the no-passkeys branch. Audit also surfaced a broader pre-existing duplicate-`id="user_email"` cluster (four inputs) since `@form` and `@magic_link_form` both use `as: "user"`. A verified fix plan exists and was deliberately not executed.
- **W-4 — no axe run touches any `sigra-auth-*` surface.** The axe gate is real but pointed at the `sg-*` admin lane.
- **W-2, W-5, W-6, W-7, W-8** — stale example stylesheet with no parity gate; unreachable data-export guard; generated policy test outside golden coverage; one dead CSS class; per-user audit presets without E2E assertion.

All eight carry full diagnosis, file:line evidence, and a recommended fix in `todos/pending/2026-07-28-w{1..8}-*` — written while context was complete rather than reduced to one-line reminders.

**Key accomplishments:**

- Committed a JTBD/surface/state contract and UI-SPEC fixing the three-lane CSS ownership boundary — `sigra-auth-*` (generated, host-owned), `sg-*` (admin, library-owned), `vt-*` (Tasklane demo) — and verified it holds in both directions: zero `sg-*` or `vt-*` tokens appear anywhere in the generated auth templates or golden output.
- Replaced first-user/email-domain admin inference with a host-owned *persisted grant* schema and context wired to `SigraAdminPolicy.platform_admin?/1`, plus repeat-safe `mix sigra.admin.{grant,revoke,list,check}` tasks with no password handling and atomic audit evidence. `--no-admin` emits no grant artifacts; customized policies are never overwritten.
- Closed generated-host impersonation parity: 10 sensitive operations (password change, MFA disable, backup-code regeneration, passkey register/rename/delete, deletion schedule/cancel, data export, API-token management) now deny during impersonation with example-equivalent scope propagation and audit behavior.
- Established a bounded semantic `sigra-auth-*` vocabulary with stable `--sigra-auth-*` tokens and propagated it through every auth entry, recovery, and account-security surface, with configuration-derived primary actions and progressively disclosed alternatives.
- Repaired the audit LiveViews' duplicate filter state (each form now submits exactly one effective value per filter), made Failures and Impersonation shareable GET presets, and added a labeled Active-filters region with removable chips and Clear all.
- Proved the whole thing from a fresh `phx.new` + `mix sigra.install` host in CI, with golden generation independently drift-checked and idempotent, and separated Playwright output directories so later proof runs cannot delete earlier artifacts.
- Recorded PROOF-03 human visual acceptance on 2026-07-27 after direct owner review of the login composition in light, system-dark, and 320px/200% reflow — four findings surfaced, one fixed (PR #113), two cleared against source evidence, one accepted with rationale.

---

## v1.45 RELEASE-CURRENCY (Shipped: 2026-07-11 — override_closeout, PROOF-01/PUB-05 deferred)

**Phases completed:** 2 of 3 shipped (221, 222); Phase 223 partial/deferred. 11 plans planned, 9 executed. 9/11 requirements satisfied.
**Git range:** phase-221 start → `e54813da` (local `main`; not yet pushed — see Housekeeping). No git tag (Hex-version-collision convention — a `v1.45` tag is the exact ADR-003 footgun).
**Closeout:** `override_closeout` — Phase 223 (PUB-05 adopter-resolution proof + PROOF-01 currency trust bundle) deferred because both are unsatisfiable until the stray Hex `1.20.0` is retired, and the retire (PUB-04) is an operator/interactive Hex write step the owner deferred indefinitely (near-zero adoption; Hex 2.5.0 blocks programmatic retire). ~19 audit-open items acknowledged (10 completed quick-tasks are the known false-flag; the rest are already-tracked TODOs/seeds/1 UAT gap).

**Delivered (the substantive release IS live):** Sigra is current on Hex — `v1.2.0` then `v1.3.0` published (contiguous after `v1.1.0`), so adopters now receive three milestones (v1.42/43/44) of shipped work. The publish gate was unblocked (PUB-01: `<.button type>` upgrade-smoke fix + `SIGRA_UPGRADE_SMOKE_START_VERSION=1.3.0` pin), the release lane hardened against silent rot (HARD-01/02: PR-visible/loud-red signal + shared find-or-create issue notifier + verified auto-publish path + runbook), and the ship-honest generated-host debt paid down (SHIP-01/02/03).

### Known Gaps (deferred at close)

- **PUB-04** — retire stray Hex `1.20.0` (operator/interactive step; deferred indefinitely, low priority; tracked `todos/pending/2026-07-03-hex-retire-stray-1-20-0.md`). Non-blocking: CI gate is green regardless via the `1.3.0` pin.
- **PUB-05** — clean adopter `~> 1.0` → `1.3.0` resolution proof. Blocked by PUB-04 (Hex still reports `latest_stable_version=1.20.0`).
- **PROOF-01** — release-currency trust bundle. Blocked by PUB-04/PUB-05. Resume `/gsd-execute-phase 223` after the retire lands.
- **Root cause of the phantom `1.20.0`** captured in **ADR 003** (`.planning/decisions/003-hex-release-versioning-no-tag-derived-publish.md`): an early publish pipeline derived the Hex version from any `v*` git tag and caught milestone tag `v1.20` — already structurally closed (Release-Please-driven publish; no tag-triggered publish; milestone `vX.Y` tags stopped after v1.35).

**Housekeeping:** Local `main` carries the v1.45 work + close-out commits **unpushed** (ruleset blocks direct push to `main`; a close-out PR is the operator's next step). Phase dirs 221–223 NOT yet archived to `milestones/v1.45-phases/` (kept in place so Phase 223 can resume cleanly).

**Key accomplishments:**

- Mirrored the example twin's `scope:` kwarg + impersonation_forbidden clause into the installer template's `save_passkey_name` handler, deduped the delete-passkey confirmation copy, and re-blessed the install golden fixture with zero drift.
- Fixed the app-css-corruption-check.sh awk state machine to reset `last_was_prop` on complete single-line declarations (closing the orphan-after-`;` false negative), proven by a net-new committed fixture + bash driver wired into CI; widened up.sh's `--help` window one line for `--print-env` headroom.
- Added `SIGRA_UPGRADE_SMOKE_START_VERSION: "1.3.0"` as a job-level `env:` on the `upgrade_smoke` job in `.github/workflows/ci.yml`, using the existing published+in-series override in `upgrade-smoke.sh` to pin the smoke's tested floor above the stray `1.20.0` Hex release — no gate-algorithm change, and gate-green is explicitly deferred to Plan 05 (push-to-main, after Plan 04 publishes v1.3.0).
- Published the already-tagged, provenance-clean releases v1.2.0 then v1.3.0 to Hex.pm via the ungated `hex-publish.yml` `workflow_dispatch` (dry-run first for v1.2.0, then real; real for v1.3.0). Both confirmed live via the Hex API. v1.3.0 — the smoke-pin target from Plan 03 — is now live, unblocking Plan 05's terminal gate-green observation.
- Both of this plan's tasks are terminally deferred rather than executed in-session: PUB-04 (retire stray Hex `1.20.0`) was DEFERRED by explicit operator decision (near-zero adoption + a Hex 2.5.0 tooling block on programmatic retire), and PUB-01's terminal gate-green proof is inherently CI-side and DEFERRED to ship (`upgrade_smoke` runs only on push-to-`main`). The gate-unblock groundwork — the `1.3.0` pin and both Hex publishes — is complete and verified; the retire is orthogonal to the gate and does not block it.
- Extracted the upgrade-smoke version resolver into a sourceable lib with an exact-line stray-exclusion (`grep -vxF`, `SIGRA_UPGRADE_SMOKE_EXCLUDE_VERSIONS`, default `1.20.0`), proved it offline with a 4-case hermetic self-test, and removed the hand-maintained `SIGRA_UPGRADE_SMOKE_START_VERSION: "1.3.0"` pin from ci.yml.
- Built scripts/ci/notify-failure-issue.sh — one shared, idempotent, secret-safe find-or-create GitHub Issue script — and wired it into two independent consumers: notify_release_lane_rot (ci.yml, red ci-gate on main) and notify-release-failure (release-please.yml, gate-ci-green/publish-hex failure), replacing two previously silent failure modes with one durable tracking issue.
- HARD-02 closed: a real hex-publish.yml dry_run=true run against the already-shipped v1.3.0 tag proved the release-please publish path green with zero Hex writes, and MAINTAINING.md now carries a copy-paste operator runbook for manual dispatch, timeout diagnosis, and red-probing the new loud-failure signal.
- Live Hex re-queried immediately before the operator retire step, confirming `latest_stable_version=1.20.0` with empty `retirements` — the exact drift condition that makes the retire necessary (PROOF-01 blocker).

---

## v1.44 ADMIN-UX-RATCHET (Shipped: 2026-07-10)

**Phases completed:** 5 phases (216–220), 36 plans
**Git range:** phase-216 start → `c0595e09` · shipped via terminal PR #73 (full-branch merge-commit to `origin/main`, `.planning/` included) · no git tag (internal milestone; avoids Hex-version collision)
**Milestone audit:** Phase 220 terminal-ratification served as the audit — verification PASSED 4/4 must-haves; all 5 required CI checks + `fast_checks` + `ci-gate` green on the merged terminal PR.
**Closeout:** override_closeout — ~20 audit-open items acknowledged-deferred (10 completed quick-tasks are the known false-flag; the rest are TODOs/seeds/1 stale debug session/1 UAT gap reconciled or carried forward; see STATE.md "Deferred Items").

**Delivered:** Automated the evaluation + forward-only ratcheting of admin/operator UI/UX quality (adversarial LLM persona/JTBD + graphic-design panels, deterministic-first with LLM-residual), then applied the harness in one broad wave to elevate every admin surface — so award-grade iteration is fast and only-moves-forward, needing a human only for a minimal final sign-off.

**Key accomplishments:**

- **Evaluation harness built (Phase 216, HARNESS-01/02/03 + RATCHET-01/02):** a single command renders every admin surface (light/dark/mobile × populated/zero/loading/error) into tamper-proof evidence bundles (screenshot + post-hydration DOM + axe JSON + computed-style facts + `app_git_sha` + `render_sha256`); a stale-render guard + evidence-anchor integrity check make cite-and-flip impossible by construction; 9 deterministic visual probes flag off-token/misalignment/budget/target-size/focus defects; the quality ledger gained a finer award sub-score with a verify-then-climb pass; a findings-count-monotonic guard locks counts forward vs merge-base.
- **Adversarial LLM panel + auto-fix rails (Phase 217, PANEL-01/02 + AUTOFIX-01/02):** a 4-lens panel (3 persona/JTBD + 1 graphic-design) evaluates only deterministically-clean surfaces under a forced-finding floor with k=3 consensus and content-hash skip; findings dedup into a stable `finding_id`-keyed fix queue with systemic collapse; only provably-safe fix classes auto-apply with per-fix `git revert` on regression — proven by a hermetic injected-regression test. **JUDGE-CI-01 invariant held: the panel is in NO required-check job and never flips a ledger cell.**
- **Broad elevation wave (Phase 218, ELEVATE-01/02/03):** all 8 admin surfaces + the L1/L2 component fractal run through the full loop and verify-then-climbed; UI-01 (demo-DX nits) + UI-02 (Tasklane rebrand residuals) folded in (incl. demo LiveView crash fixes); landed as a batched reviewable PR.
- **Baselines recaptured in-CI (Phase 219, RECAP-01):** ~115 committed PNG baselines recaptured amd64-native in the ubuntu CI job (never darwin-local); both allowlists reset to empty steady-state; a never-allowlistable snapshot-canary drift guard + generated-host parity green. Only the `impersonation-banner` canary drifted (reconciled at ship time).
- **Terminal ratification + ship (Phase 220, RATIFY-01):** award sub-score cells locked forward under `quality-ledger-monotonic.sh`, harness runbook committed, and the milestone shipped via a caveat-free terminal PR gated on all 5 required checks. The ship ran the documented deferred sequence — quarantine 3-PNG canary PR #72 (byte-proof green) merged first → v1.2.0 (#66) → rebase (zero PNG diff) → terminal PR #73 (6/6 green) → v1.3.0 (#74). A latent `fix-queue-lint` proxy-marker bug surfaced on the terminal PR's first-ever full `fast_checks` and was fixed + regression-tested.

**Known deferred:** **Hex publish** — v1.2.0 + v1.3.0 are git-tagged + GitHub-released but NOT on Hex (stays v1.1.0), blocked by a pre-existing `Upgrade smoke` `<.button type>` warning-as-error (push/schedule-only, red on every `main` push since the v1.43 ship); tracked in `2026-07-10-upgrade-smoke-button-type-hex-publish.md`. Plus the carried v2 items (FEAT-01/02/03, SEED-005/006) and the owner-manual Hex `1.20.0` retire.

**Housekeeping:** working-tree contamination from a stray stash pop cleaned; phase dirs 216–220 archived to `milestones/v1.44-phases/`.

---

## v1.43 STABILIZE (Shipped: 2026-07-03)

**Phases completed:** 3 phases (213, 214, 215), 11 plans, 18 tasks
**Git range:** phase-213 start → `85d85ca1` · shipped via PR #67 (merge commit to `origin/main`, 51-commit body) · no git tag (internal milestone; avoids Hex-version collision)
**Milestone audit:** Phase 215 terminal-ratification served as the audit — 9/9 must-haves verified; deferred-items ledger reconciled (RATIFY-01); all 5 required CI checks green on the merged PR

**Delivered:** A deliberate short maintenance/hardening lane after nine straight admin-UI/brand/DS milestones (v1.34–v1.42) — prove the foundation is demonstrably green and pay down real debt before refocusing on admin/operator-UI cleanup next.

**Key accomplishments:**

- **Latest-Phoenix compatibility restored (Phase 213, COMPAT-01/02/03):** fixed generated-host compile against phx.new ≥1.8.8, reblessed the install golden fixture, flipped all 11 archive pins from 1.8.7 → concrete 1.8.8, and added a `--check` drift-detector + version-assert smoke so the pin can't silently rot again.
- **Debt & robustness cleared (Phase 214):** `Sigra.OptionalDeps.oban_running?/0` single-source-of-truth guarding Oban enqueue across 3 call sites (DEBT-01); `Auth.delete_session/3` `user_id` ownership guard + deny-path test (IDOR hardening, DEBT-02); app.css orphaned-comment corruption cleaned + a CI corruption-guard script (DEBT-05); `Chimeway.Repo` test-config fix + conditional `:upgrade` preflight skip (HEALTH-03); retired `panel-schema-check.sh`, deleted stray git tag `v1.20.0`, corrected contract.md to 1.1.0 (DEBT-04).
- **Foundation proven green (Phase 215, HEALTH-01/02):** full library suite recorded green as the release signal — **2404 tests, 0 failures** (12 skipped / 3 excluded, all classified as legitimate gates, zero accepted-failure residue); generated-host example suite **323 tests, 0 failures** in CI-parity env.
- **Deferred-items ledger reconciled (Phase 215, RATIFY-01):** every v1.43-pulled entry confirmed resolved, out-of-scope v2/UI/SEED items correctly deferred, and the app.css-guard follow-up classified as accepted low-severity — "no new blocking debt" holds.
- **Never-CI'd body surfaced + gated (Phase 215, HEALTH-04):** the 51-commit v1.43 body was surfaced as ship PR #67 and gated on all five required checks under ruleset 14941512 (`Library tests`, `Example unit smoke`, `Install smoke`, `Example HTTP smoke`, `Example Playwright smoke`) — all green, then merged.

**Known deferred (see STATE.md "Acknowledged at v1.43 close"):** 6 out-of-scope v2/UI/FEAT todos + the accepted-low-sev app.css-guard follow-up + SEED-005/006 (dormant) carry to the next admin/operator-UI + feature milestone. Hex `1.20.0` still outranks `1.1.0` — retire remains a owner-manual `mix hex.retire` step (runbook in 214-05-SUMMARY).

**Housekeeping:** also completed the overdue v1.42 phase-directory archive-move (dirs 205–212 → `milestones/v1.42-phases/`) that the v1.42 close had missed.

---

## v1.42 ADMIN-DS-ELEVATION (Shipped: 2026-07-02)

**Phases completed:** 9 phases (205, 206, 207, 208, 208.1, 209, 210, 211, 212), 36 plans, 52 tasks
**Git range:** `f4480caa`..`49a89a18` · shipped via PR #63 (fast-forward merge to `origin/main`) · no git tag (D-09)
**Milestone audit:** `tech_debt` — 15/15 requirements satisfied, 0 critical blockers, 4 Low-severity debt items

**Key accomplishments:**

- **Whole admin design-system fractal elevated to award-grade Tier-2** — all 13 L1 components + all 11 L2 meta-component groups (MG-1…MG-11) + the L0 token layer + the `user-sessions` L3 page + the 3 persona L4 flows ratcheted to bare `2`; every one of the 36 ledger cells locked forward-only by `quality-ledger-monotonic.sh` (exits 0 vs origin/main).
- **Reusable adversarial persona/JTBD judge instrument** shipped — `admin-persona-jtbd-rubric.md` (3 lenses: platform-admin / support-investigator / org-admin; fixed keep/tighten/kill verdicts) + 8 per-surface scored review docs + the `v1.42-PERSONA-JTBD-PANEL.md` roll-up + `v1.42-IA-DIAGNOSTIC.md`, cross-referenced from the scorecard and ledger.
- **Deepened `/admin/_design` gallery + durable CI conformance guards** — real-page `board-cfg-*` composites snapshot-clean across chromium/mobile/dark; new `admin-css-conformance.sh` (no `transition:all`, no raw hex outside `:root`) and `admin-token-completeness.sh` (100/100), both with hermetic self-tests.
- **Judgment-level remediation across all 8 admin pages** — killed info-dump/redundancy (de-duped counts, unified empty-states, security-preserving revoke copy, `scope_copy/1` helper) with zero Tier-2 page regressions under the monotonic guard and baselines recaptured under allowlist→clear discipline.
- **Terminal ratification proved both gates** — GATE-01 (all-`2` ledger + both canary lanes zero-drift + checkpoint compare-mode zero PNG drift, allowlists empty) and GATE-02 (generated-host parity two ways: install-golden byte-diff on the phx_new 1.8.7 pin + acceptance-smoke runtime render); clean terminal `mix test` (2403 tests, only the accepted `UpgradeIntegrationTest` env-DB failures).
- **CI-gate remediation (208.1) + integration merge (212)** — fixed ~15 never-CI-validated admin Playwright behavioral failures, wired the 3 persona-flow specs into an executing CI job (FLOW-01), un-skipped the generated-host runtime smoke (GATE-02), reconciled the origin/main `impersonation-banner` canary (WCAG-fix preserved, re-designated not allowlisted), and merged PR #63 — flipping the milestone to shipped only after all required gates went green.

**Known deferred items:** override_closeout — 9 open-artifact items acknowledged and deferred at close (see STATE.md `## Deferred Items` → "Acknowledged at v1.42 close"); none blocking.

---

## v1.41 ADMIN-UX-ELEVATION (Shipped: 2026-06-27)

**Phases completed:** 6 phases, 26 plans, 56 tasks

**Key accomplishments:**

- Tier-2 award-grade proxies encoded in fractal scorecard with 4 automated gates (axe, APG, content-equivalence, glossary) and 3 manual proxies, plus ledger assertion convention and reconciled terminal-ratification prose.
- `scripts/ci/quality-ledger-monotonic.test.sh`
- 29 admin self-tied audit events (>=25 FIXT-01 threshold), a 36-user ugly bulk loadtest cohort inserted before personas, and explicit FIXT-02 multi-session/multi-org breadth on admin — all idempotent with Pitfall-3 persona-count invariants intact.
- MG-5/MG-6 content-equivalence test un-skipped and passing via deterministic ?q= seed-admin URL filter, proving >=25-event audit pagination renders (FIXT-01, D-13/D-15)
- Net-new `UserSessionsLive` with full session table and APG confirm dialog, wired to `/admin/users/:id/sessions` across example + installer + golden fixture in lockstep, and scoped into the glossary drift guard.
- `user_show_live.ex` restructured into a calm JTBD-first identity bar + bounded Sessions/Organizations previews with link-outs, session revoke flow fully removed, host extra-section seam preserved in correct position before Danger Zone.
- New `user-sessions` Playwright checkpoint with 3 baseline PNGs captured live, `user-show-live` ratcheted to Tier 2 with full proxy evidence, `user-sessions` L3 ledger cell added clean, and admin design contract Detail Archetype updated to document the JTBD-first composition and preserved `extra_detail_sections/1` host seam.
- Recomposed users_index_live.ex search-first with consolidated filter panel, demoted 3-chip metric strip, DRY shared field-slice components, and reduced decision-bearing pill vocabulary.
- Emit non-empty badge + column from example `SigraAdminUsers` hooks so the live `assertUserResultEquivalence` spec exercises the `extra_badges`/`extra_columns` seam in both desktop and mobile layouts (INDEX-03 / D-07).
- GET-form contract proven by real form-submit Playwright test, users-index-live ratcheted to bare Tier 2 with proxy evidence, and List Archetype block rewritten to the elevated search-first composition.
- Recaptured global-user-index at list-scale against 2500-user dev DB (100 pages), proving honest pagination via unfiltered navigation + Next page assertion; synced mg-1/mg-2/mg-5 gallery boards to elevated Plans 01-03 markup; canaries byte-stable; zero-drift idempotency proven; allowlists empty.
- Extracted three new public function components (`audit_table_row/1`, `audit_pagination_nav/1`, `audit_empty_state/1`) into `components.ex` with inline `<details>` code disclosure and honest-cursor nav guard.
- Collapsed audit_user_live.ex from three GET forms into one unified sg-filter-panel with folded-in checkbox toggles, native `<details>` advanced-disclosure, and Wave-1 shared component calls replacing all hand-written desktop table/pagination/empty-state markup.
- Added native `<details>` advanced-disclosure to the global audit filter form and rewired desktop table / pagination / empty-state to Wave-1 shared components, deleting three private duplicate helpers.
- Added strict per-row 2-code count guard to `assertAuditResultEquivalence` (closing D-06 Pitfall 1) and a deterministic ExUnit pagination boundary test at the ≥26/≤25 threshold using the existing direct-insert seam.
- Ratcheted `audit-index-live` and `audit-user-live` ledger cells from Tier 1 to bare Tier 2 with honest applicable proxy evidence (N/A overlay-axe + APG), added the Audit Explorer Archetype block to the design contract, and recaptured audit-explorer/user-audit chromium+dark checkpoint baselines through the recapture gate with zero-drift idempotency proven.
- Org roster drops always-on Confirmed pill and global overview drops Authentication coverage chip — same status signals now render identically across org overview, global overview, and Users Index (D-02/D-03, zero new CSS)
- Added branding #restore-defaults-overlay 7-APG + axe-while-open ConfirmDialog test to admin-modal-interaction.spec.ts — the hard prerequisite for D-08 branding-live Tier-2 overlay-axe/APG evidence.
- Fifth archetype block (Branding/Workbench) added to design contract, and UI principles updated with branding component routing and reduced-pill convention as evolved patterns (PROP-02).
- Three ledger cells ratcheted from bare `1` to bare `2` with honest Tier-2 proxy evidence; PAGE-04 todo resolved; global-overview + org-overview baselines proved idempotent via zero-drift compare-mode; both allowlists empty for Phase 204's terminal reset.
- Two deterministic ExUnit tests lock the per-user audit pagination boundary at 25/26 events and the desktop Event-cell inline-code disclosure archetype, closing WR-01 and WR-02.
- 1. [Rule 1 - Bug] Phase148 example README assertion used stale Vaultr phrasing
- .vt-status-pill contrast raised from ~3.33:1 to ≥4.5:1 via color-mix ratio change (62%→45% caution/primary), unblocking the admin-checkpoints-mobile axe gate and enabling same-commit canary rebase + stale org-scoped-admin baseline update
- Byte-diff green (phx_new 1.8.7) + admin-acceptance-smoke exit 0 — freshly generated host renders the elevated styled admin, closing RATIFY-01 generated-host parity
- Tier-2 lock verified (36 cells, exit 0, no new ratchet in Phase 204); v1.41 adversarial milestone audit written with four RATIFY-02 checks all passing; Phase 201 ticked and RATIFY-01/02 confirmed satisfied — milestone closes honestly.

---

## v1.40 CI-PERF (Shipped: 2026-06-21)

**Phases completed:** 6 phases (193–198), 20 plans, 40 tasks
**Requirements:** 18/18 satisfied (BASE-01..03, CRIT-01..03, TEST-01..03, PW-01..03, CACHE-01..03, DX-01, FLAKE-01, GATE-01..02)
**Milestone audit:** `tech_debt` — 0 unsatisfied requirements, 7/7 cross-phase integration WIRED, both E2E flows wired, no critical blockers. See [`milestones/v1.40-MILESTONE-AUDIT.md`](milestones/v1.40-MILESTONE-AUDIT.md).
**Headline result:** PR CI wall-clock **38.6m → 22.1m avg (−43%, n=3)**, 0 flakes introduced, 5 required-check name strings byte-stable. The aspirational `<12m` fast-path stretch was **not** reached (binding floor `example_playwright_smoke` ~22m; Playwright job sharding deferred) — disclosed honestly in `198-ACCEPTANCE.md`.

**Delivered:** A maintenance/trust (CI/DX) lane — cut PR CI wall-clock by attacking the three long poles (`example_playwright_smoke`, `library_tests`, `library_tests_dep_off`) without weakening coverage, determinism, or trust, under a measure-before-optimize discipline where the CI pipeline measures itself.

**Key accomplishments:**

- **Baseline + one-line wins (193):** Committed `193-BASELINE.md` before-state reference (per-job table + critical path + Elixir diagnostics) every later phase diffs against; added `$GITHUB_STEP_SUMMARY` observability (resolved versions, cache hit/miss, slowest tests); dropped the gratuitous `example_playwright_smoke needs: [library_tests]` edge so the two long poles run concurrently (CRIT-01, likely #1 win); de-flaked the demo-showcase rgb assertion with a ±10 per-channel tolerance, deterministic 3× at `--retries=0`.
- **Caching correctness + micro-job fold (194):** 11 precision cache keys (no stale `_build` reuse across incompatible combos, separated deps/PLT caches, documented busting); folded the trivial guard jobs into one cheap `fast_checks` job and rewired `ci-gate`; actionlint clean.
- **Test-suite performance (195):** 2-shard `library_tests` matrix worker with a name-preserving thin aggregator so the `Library tests` required check stays byte-identical; slimmed `library_tests_dep_off` to a targeted `--only threadline_guard` subset (65 tests vs full ~14m suite); audited `async: true`; a CACHE-03 measurement-gate runbook documenting the reject-by-default larger-runner posture.
- **PR-fast vs nightly-broad trigger model (196):** Event-gated 5 exhaustive jobs off the every-PR path to a `schedule:`/main cron, made `ci-gate` skip-tolerant for the two moved-and-needed jobs, added a `nightly_probe`, all under one stable `ci-gate` required check — never stranding a correctness-critical test on nightly-only (D-08 never-strand table + DIST-06 backstop for the two accepted nightly residuals).
- **Playwright lanes + design-gallery hard re-gate (197):** Replaced `waitForTimeout`-based mailbox polls with deterministic `expect.poll()`; self-hosted Space Grotesk woff2 wired into the CI dev-mode boot with a `fonts.check` hard assertion (fixing the systemic font-reflow height delta — corrected the SEED-006 false-premise root cause); added a non-PR `admin_design_recapture` job (canary re-baseline + reviewable-PR commit path + cross-lane drift check) and **removed `continue-on-error` from the design-gallery step**, restoring it to a hard gate.
- **Contributor DX + acceptance gate (198):** Added a `mix ci` four-leg PR-gate mirror (compile + test + install-golden + dep-off) documented in CONTRIBUTING and pinned by a contract-lock test; committed `198-ACCEPTANCE.md` with real before/after PR-path timings (−16.5m, −43%, n=3), byte-stable required-check names, 0 flakes.

**Known deferred items at close:** 20 open artifacts acknowledged (see STATE.md *Acknowledged at v1.40 close*). The only v1.40-relevant pair is the Phase 197 CI-observed runtime proof (re-gated design-gallery + recapture job — verified statically/mechanically, closes on the next non-PR CI run; the milestone's zero-human-UAT model). The rest are carried backlog (admin-UI pass-2 quick tasks, tracked todos incl. Playwright sharding for the sub-12m stretch) and dormant seeds SEED-004/005/006.

---

## v1.39 DS-COHERENCE (Shipped: 2026-06-19)

**Phases completed:** 9 phases (184–192), 39 plans, 63 tasks
**Requirements:** 42/42 satisfied (DIST-01..06, INFRA-01..06, TOKEN-01..04, THEME-01, COMP-01..06, GROUP-01..04, PAGE-01..05, FLOW-01..03, DATA-01, COPY-01..03, GATE-01..03)
**Milestone audit:** not separately run — Phase 192 served as the terminal ratification gate (re-ran every scorecard, recaptured all baselines, reset both allowlists to empty, proved generated-host parity, monotonic guard green vs origin/main).

**Delivered:** Turned the strengthened v1.38 brand into a systematically audited, award-grade admin/operator design system — graded *fractally* (components → groups → pages → flows) — and shipped it to real adopters by closing the admin-CSS distribution gap, all governed by a re-runnable quality ledger so re-runs only ever move quality forward.

**Key accomplishments:**

- **Distribution gap closed (DIST):** Extracted the canonical admin `sg-*` design system into a shipped installer asset (`priv/templates/sigra.install/admin/sigra_admin.css`, 368 lines, zero `vt-*` contamination), wired it through the installer pipeline + generated admin layout `<link>`, with merge-blocking byte-parity tests and a generated-host smoke proving a freshly generated host renders a styled admin UI.
- **Audit infrastructure (INFRA):** Built the example-only `/admin/_design` gallery rendering every component and MG-1..MG-11 group in every state from the real `Sigra.Admin.Components`, plus the `admin-design-{chromium,mobile,dark}` snapshot+axe lane, a machine-parseable quality-tier ledger, and a merge-blocking monotonic guard — the re-runnable instrument grading the milestone.
- **Token foundation ratified (L0):** Adversarially audited and ratified the `:root` token layer across Light/Dark/System with documented rationale + brand refs; every color pair passes WCAG AA (including alpha-composited tone-on-soft pairs); motion-budget tokens validated; three-surface ember parity preserved (auth stays coherent).
- **Components, groups, pages scored (L1–L3):** All 13 canonical components, the MG-1..MG-11 group catalog, the 3 page archetypes plus the Branding customizer and Audit explorer passed their fractal scorecards at ≥ Ratified — with an APG-conformant ConfirmDialog, content-equivalent desktop↔mobile swaps, and byte-coherent reuse across pages.
- **Flows & microcopy (L4 + COPY):** 3 persona JTBD journeys (platform admin / support investigator / org admin) pass happy + error + boundary with scope/return continuity, keyboard operability, reduced-motion calm, and theme persistence from deterministic fixtures; a committed one-term-per-concept glossary is enforced by an ExUnit drift guard.
- **Terminal ratification & baseline lock (GATE):** Re-ran every scorecard, recaptured all baselines, reset both allowlists to empty, proved generated-host parity (`RUN_PARITY=1`), full-surface axe clean, ~35 ledger cells locked at Tier 1, monotonic guard green vs `origin/main` — a re-run now starts from "current = ratified."

**Known deferred items at close:** 19 open artifact items acknowledged and deferred (see STATE.md Deferred Items) — 1 stale-resolved debug session (moved to resolved/), 10 superseded pre-v1.39 admin-UI quick-tasks, 5 tracked todos (mg5-6 data-dependent equivalence, page04 branding scoring, token-ref CI guard, demo-showcase flaky, recapture-gate single-lane), and 3 dormant seeds (SEED-004 phx_new fwd-compat, SEED-005 CI perf audit, SEED-006 gallery CI baseline recapture).

**Archive:**

- [v1.39 Roadmap](milestones/v1.39-ROADMAP.md)
- [v1.39 Requirements](milestones/v1.39-REQUIREMENTS.md)

---

---

## v1.38 BRAND-V2 (Shipped: 2026-06-13)

**Note:** Backfilled from the archived roadmap snapshot on 2026-09-23; the original shipped date is recorded in that snapshot.

## v1.37 AUTH-BRANDING-WHITELABEL (Shipped: 2026-06-07)

**Phases completed:** 5 phases, 5 plans
**Requirements:** 16/16 satisfied (AUTH-UI-01..04, BRAND-01..04, EMAIL-01, ADMIN-01..02, GEN-01..02, DOC-01, TEST-01..02)
**Milestone audit:** passed — branded auth shell, Light/Dark/System defaults, admin customizer, email branding, docs, golden parity, and generated-host smoke all verified.

**Delivered:** Made Sigra's generated authentication forms and emails look production-ready by default, with structured white-label tokens, code/config defaults, admin-saved global branding, and host-owned component/CSS escape hatches for full custom control.

**Key accomplishments:**

- Added `Sigra.Branding.Profile` and `Sigra.Branding` as the canonical branding contract for auth forms and transactional emails.
- Generated `sigra_brand_profiles` persistence with configured auth-schema prefix support, JSON-safe profile storage, and safe fallback when the repo/table is unavailable.
- Generated `SigraAuthComponents` and scoped `sigra_auth.css` so login, registration, reset, confirmation, MFA, sudo, settings, OAuth settings, and invitation flows have branded Light/Dark/System defaults.
- Added `/admin/auth-branding` with `sg-*` admin controls, auth preview, email preview, save, and reset flows.
- Updated generated emails to use branding-driven sender identity, reply-to, logo/product name, CTA, and footer links.
- Updated example app, install golden fixture, README, installation guide, ExDoc, and recipe docs; final generated-host smoke passed after fixing real generated-template/prefix issues.

**Known deferred items at close:** Per-organization branding, uploaded asset storage, arbitrary runtime CSS/HTML editing, and pixel-baselined auth visual checkpoints remain deferred until there is concrete adopter demand.

**Archive:**

- [v1.37 Roadmap](milestones/v1.37-ROADMAP.md)
- [v1.37 Requirements](milestones/v1.37-REQUIREMENTS.md)
- [v1.37 Milestone Audit](milestones/v1.37-MILESTONE-AUDIT.md)
- [v1.37 Phase Artifacts](milestones/v1.37-phases/)

---

## v1.36 ADMIN-BRAND-THEME-POLISH (Shipped: 2026-06-06)

**Phases completed:** 5 phases, 5 plans
**Requirements:** 14/14 satisfied (BRAND-01..02, THEME-01..03, UX-01..02, DS-01..02, DOC-01..02, TEST-01..03)
**Milestone audit:** passed — Rail Accent admin shell, explicit Light/Dark/System support, durable UI principles, deterministic browser coverage, and generated-host acceptance smoke all verified.

**Delivered:** Aligned the generated admin UI with the ratified Rail Accent brand system, added explicit admin Light/Dark/System theme support, and tightened design-system guidance/tests without reopening the broad v1.34 admin redesign.

**Key accomplishments:**

- Promoted the Rail Accent mark into generated/example/golden admin shell chrome and removed placeholder-brand treatment.
- Added an admin-only Light/Dark/System theme control with local persistence, system fallback, early boot behavior, radiogroup semantics, and no global DaisyUI `data-theme`.
- Extended the `sg-*` token layer for logo colors and selected-brand control contrast across light, dark, forced-light, and forced-dark modes.
- Tightened admin mobile safe-area spacing, long-title wrapping, filter control accenting, and command palette copy around user jobs.
- Added durable admin UI principles, linked agent entrypoints, refreshed four intentional admin checkpoint baselines, and proved generated-host parity.

**Known deferred items at close:** Existing `Phoenix.Ecto.SQL.Sandbox` browser-acceptance-test gap remains deferred from v1.33.

**Archive:**

- [v1.36 Roadmap](milestones/v1.36-ROADMAP.md)
- [v1.36 Requirements](milestones/v1.36-REQUIREMENTS.md)
- [v1.36 Milestone Audit](milestones/v1.36-MILESTONE-AUDIT.md)
- [v1.36 Phase Artifacts](milestones/v1.36-phases/)

---

## v1.35 BRAND-SYSTEM-PRESSURE-TEST (Shipped: 2026-06-05)

**Phases completed:** 7 phases, 8 plans
**Requirements:** 20/20 satisfied (EVID-01..03, DNA-01, VOICE-01, TOK-01..02, UI-01, A11Y-01, LOGO-01..02, VIS-01, HTML-01, REPO-01, QA-01, RAT-01..05)
**Milestone audit:** passed — 20/20 requirements, 7/7 phases complete and verified, 4/4 integration checks, 3/3 flows wired.

**Delivered:** Committed a self-contained, source-controlled Sigra brand system and repaired the logo-ratification gap by presenting five directions, selecting Option A Core Rails, and finalizing the brandbook without touching runtime code, generated templates, README, HexDocs, or guides.

**Key accomplishments:**

- Produced the 14-section brand pressure-test audit from repo truth and the supplied prompt, separating inherited OSS/devtools strengths from missing implementation-ready artifacts.
- Codified Sigra's brand DNA, positioning, voice rules, ready-to-use copy blocks, component guidance, accessibility posture, and source-control asset policy in `brandbook/brand-book.md`.
- Added `brandbook/tokens.json` and `brandbook/tokens.css` with raw palette, semantic roles, typography, spacing, radius, borders, shadows, motion, focus, code, callout, and state tokens.
- Built the SVG asset system and specimens: primary lockup, icon mark, monochrome mark, favicon, social card, palette, typography, README header, landing hero, docs page, code block, terminal, component states, and architecture diagram.
- Added `brandbook/index.html`, a directly openable static HTML brandbook with no build step, CDN, web font, runtime dependency, or raster-heavy payload.
- Repaired the premature closeout by adding Phase 167 logo options, recording human selection of Option A Core Rails, finalizing the logo set, and rerunning JSON/SVG/HTML/browser/axe/file-size/git hygiene gates.

**Known deferred items at close:** PNG/PDF exports, README/HexDocs visual adoption, and visual regression coverage for `brandbook/index.html` remain deferred until a focused distribution or adoption need exists.

**Archive:**

- [v1.35 Roadmap](milestones/v1.35-ROADMAP.md)
- [v1.35 Requirements](milestones/v1.35-REQUIREMENTS.md)
- [v1.35 Milestone Audit](milestones/v1.35-MILESTONE-AUDIT.md)
- [v1.35 Phase Artifacts](milestones/v1.35-phases/)

---

## v1.34 ADMIN-UI-COHERENCE (Shipped: 2026-06-05)

**Phases completed:** 7 phases, 29 plans, 39 tasks
**Requirements:** 25/25 satisfied (COMP-01..04, LAND-01..04, COHR-01..06, AUDX-01..03, FIXT-01..05, GATE-01..03)
**Milestone audit:** passed — 25/25 requirements, 7/7 phases complete and verified, 4/4 integration checks, 2/2 E2E flows wired.

**Delivered:** Took Sigra's generated admin UI from individually polished screens to one coherent, needs-led journey across the 6 existing admin surfaces, governed by "same job -> same component" and ratified by automated Playwright/axe/admin-generated parity gates.

**Key accomplishments:**

- Published the admin design contract: Job -> Component mapping for the canonical component set, 3 page archetypes, ARIA rules, motion constraints, and when-not-to-use guidance.
- Built `Sigra.Admin.Components` with the canonical admin components plus a byte/structural render-component proof harness, then migrated all 6 admin screens away from private duplicate UI fragments.
- Reworked Global and Org Overview as needs-led front doors: prominent needs-review alarm, verb-first task cards, demoted posture/capability strips, and skeleton loading states.
- Reconciled audit surfaces with mobile card layouts, shared audit rows, common filter chips, consistent back/scope/notice/empty-state treatment, and new `user-audit` checkpoint coverage.
- Enriched deterministic demo seed data so expired invitations, deletion-scheduled users, passkey-only users, and richer audit events all render in the evaluator experience.
- Ratified the milestone with 3-project Playwright compare mode, dark WCAG-AA fix and baseline re-record, snapshot canary guard, ExUnit component goldens, and `admin-generated` installer parity.

**Known deferred item at close:** Existing `Phoenix.Ecto.SQL.Sandbox` browser-acceptance-test gap remains deferred from v1.33. The v1.34 audit also records a non-blocking latent warning: needs-review count uses a sum while the filter is a set union if one account is both locked and deletion-scheduled; current seed personas are disjoint.

**Archive:**

- [v1.34 Roadmap](milestones/v1.34-ROADMAP.md)
- [v1.34 Requirements](milestones/v1.34-REQUIREMENTS.md)
- [v1.34 Milestone Audit](milestones/v1.34-MILESTONE-AUDIT.md)
- [v1.34 Phase Artifacts](milestones/v1.34-phases/)

---

## v1.33 POST-1.0-MAINTENANCE-AND-STRATEGIC-BETS (Shipped: 2026-06-02)

**Phases completed:** 4 phases, 4 plans, 3 tasks
**Requirements:** 10/10 satisfied (MAINT-01..03, ECO-01..03, STRAT-01..03, INFRA-01)
**Milestone audit:** passed — 10/10 requirements, 4/4 phases verified, 3/3 integration checks connected, 3/3 flows wired.

**Key accomplishments:**

- Formalized the post-1.0 maintainer triage cadence and generated-host template update communication rules.
- Synced the Erlang/OTP toolchain and Hex dependencies while preserving the existing release proof surface.
- Created the v1.33 strategic-bet evaluation gate for SCIM, `sigra_lockspire`, and Threadline correlation.
- Shared SQL Sandbox harness for library live-DB tests with isolated query-index scratch storage.

**Known deferred item at close:** Local focused Phase 153 proof passes, but full-suite local signal still includes unrelated `Chimeway.Repo` missing database configuration startup noise.

**Archive:**

- [v1.33 Roadmap](milestones/v1.33-ROADMAP.md)
- [v1.33 Requirements](milestones/v1.33-REQUIREMENTS.md)
- [v1.33 Milestone Audit](milestones/v1.33-MILESTONE-AUDIT.md)
- [v1.33 Phase Artifacts](milestones/v1.33-phases/)

---

## v1.31 DEMO-SHOWCASE (Shipped: 2026-05-31)

**Phases completed:** 6 phases (141–144.2), 14 plans, all VERIFICATION = passed, all 6 phases Nyquist-compliant
**Requirements:** 14/14 satisfied (SEED-01..06, DEMO-01..02, PW-01..03, DOC-01..03)
**Milestone audit:** passed — 14/14 requirements, 6/6 phases verified, 11/11 integration checks connected, 4/4 flows complete.

**Delivered:** Turned `test/example/` into a seed-rich evaluator showcase: one-command setup, six deterministic auth-state personas, a dev credentials cheat-sheet, realistic Vaultr framing, Playwright proof over seeded data, committed screenshots, and README/guide evaluator lanes.

**Key accomplishments:**

- **Phase 141 — Seed Data Layer:** deterministic six-persona demo seeds with idempotent upserts, `MIX_ENV=test` raise guard, audit-event variety, Argon2id dev-cost posture, and demo-only TOTP labeling.
- **Phase 142 — Dev Credentials Page & App Framing:** `/demo/credentials` dev-only LiveView, seed stdout credentials summary, and Vaultr app framing without weakening prod/test route gates.
- **Phase 143 — Playwright Demo Spec & Screenshots:** isolated `demo-showcase-chromium` project partition, structural persona assertions, seed-smoke CI coverage, and committed evaluator screenshots.
- **Phase 144 — Evaluator Docs/Proof:** `test/example/README.md` "Try it locally" lane, `guides/introduction/demo-showcase.md` with screenshots, ExDoc wiring, and six-gate proof bundle.
- **Closure phases 144.1/144.2:** finalized validation bookkeeping, corrected Dave lockout copy, fixed stale tag links, renamed `_testInfo`, restored `docs/ga-evidence.md` ExDoc warning coverage, and filed the missing 144.2 verification artifact.

**Known deferred item at close:** DEMO-03 in-app per-persona explainer banner remains a future requirement; credentials cheat-sheet covers the core evaluator need.

---

## v1.30 TRUST-HARDENING (Shipped: 2026-05-29)

**Phases completed:** 4 phases (137–140), 10 plans, all VERIFICATION = passed, all 4 phases Nyquist-compliant
**Requirements:** 11/11 satisfied (OD-01/02, DR-01/02, RCT-01, RCV-01/02, DEPR-01/02, PROOF-01, DOC-01)
**Timeline:** ~2 days (2026-05-28 → 2026-05-29) · **Changes:** 90 files, +10,991 / −63 (mostly `.planning/` docs — a deliberately low-code consolidation milestone)
**Git range:** `de3f3f8` (feat 137-01) → milestone close on `v1.28-data-lifecycle` branch
**Milestone audit:** `gaps_found` reflecting process/hygiene only — 0 unsatisfied requirements, 4/4 integration seams WIRED, 3/3 flows intact; all 4 hygiene gaps closed retroactively at this close.

**Delivered:** Turned Sigra's accumulated maturity into legible operator trust — a `Sigra.OptionalDeps` single-source-of-truth, the long-promised `mix sigra.doctor` diagnostic, merge-blocking recipe-contract fixtures, sister-repo contract verification, and deprecation-timeline hygiene — without crossing the Diminishing Returns Wall.

**Key accomplishments:**

- **Phase 137 — `Sigra.OptionalDeps` SOT (OD-01/OD-02):** one canonical module with 9 optional-dep `*_available?/0` predicates + config-driven `encryption_active?/1`; ~29 scattered `Code.ensure_loaded?` guards consolidated across 17 delegation sites with **zero runtime behavior change** (drift-catching 12-test unit suite + dep-off CI lane green; documented fences preserved).
- **Phase 138 — `mix sigra.doctor` operator diagnostic (DR-01/DR-02):** per-feature nine-feature matrix (loaded/available/configured-but-missing/missing) with actionable remediation hints, four D-09 boot-wiring hard-fail checks, and an `exit({:shutdown, 1})` CI gate; pure injectable `Sigra.Doctor` core + thin Mix-task shell, 30 tests via injection seam + CaptureIO.
- **Phase 139 — recipe-contract integrity & sister-repo verification (RCT-01/RCV-01/RCV-02):** merge-blocking ExUnit fixture asserting all six companion-lib recipes carry five required markers (+ standalone D-05 non-empty-glob guard); Lockspire `resolve_account/2` return shape and Rulestead `@behaviour Rulestead.Admin.Policy` corrected and verified against sister-repo commits (`def616d` / `0a18360`).
- **Phase 140 — deprecation hygiene + verification & docs close (DEPR-01/02, PROOF-01, DOC-01):** Hex-SemVer removal targets + migration notes for both live `@deprecated` functions (`cookie_opts/0` → 0.4.0, `audit_forced_password_change/2` → 0.5.0); eight-gate proof bundle; docs aligned (deployment operator-diagnostics + MAINTAINING `OptionalDeps`/recipe-fixture/deprecation notes).
- **Trust close:** full suite green (2296 tests, 0 failures), dep-off CI lane green, `mix docs --warnings-as-errors` clean; at milestone close all four audit hygiene gaps were closed retroactively (137-VERIFICATION filed, 138 Nyquist reconstructed, 139 Nyquist signed off, OD-01/OD-02 traceability ticked) and the WR-01 dual-version-axis deprecation wart was resolved to "accept + document".

**Known deferred items at close:** 3 (tracked tech debt — see STATE.md Deferred Items: phase-135 cross-milestone findings, the WR-01 since-vs-removal version-axis todo kept open by design, and the phase-138 IN-01/02/03 doctor findings).

---

## v1.29 SUITE-INTEGRATION (Shipped: 2026-05-29)

**Phases completed:** 6 phases (131–136), 13 plans, all VERIFICATION = passed
**Requirements:** 16/16 satisfied (TL-01..05, FB-01, RC-01..06, NX-01, EX-01, PROOF-01, DOC-01)
**Timeline:** 2 days (2026-05-27 → 2026-05-28) · **Changes:** ~110 files, +19,460 / −67 (~17k of which is recipe/narrative docs)
**Git range:** `5026262` (docs(131) context) → HEAD on `v1.28-data-lifecycle` branch

**Delivered:** Sigra now composes cleanly with the szTheory OSS suite — a first-class, optional-dep-safe Threadline audit forwarder (the milestone's only new library code), recipe coverage for the five other companion libraries, and a coherent suite-narrative entry point — without owning any sister library's roadmap.

**Key accomplishments:**

- **Threadline audit forwarder (only new library code)** — `Sigra.Audit.Forwarder` single-callback behaviour (`attach/1`) + `Sigra.Audit.Forwarders.Threadline` telemetry-tap impl + `Sigra.Audit.Forwarders.Noop` fallback + optional `Sigra.Workers.AuditForward` Oban worker. `:auto`/`:async`/`:sync` dispatch per the `Sigra.Delivery` precedent; `[:sigra,:audit,:forward,:ok|:error]` telemetry. The Sigra audit DB row stays source-of-truth; Threadline is a post-commit projection that never rolls back the originating auth transaction. Optional-dep safe (whole impl wrapped in `Code.ensure_loaded?(Threadline)`, one-shot boot `Logger.warning` when configured-but-missing). (Phase 131 — TL-01..05, FB-01)
- **Six companion-library recipes** under `guides/recipes/companion-libs/` (Threadline, Mailglass, Accrue, Lockspire, Relyra, Rulestead) on a uniform template — `validated_against:`/`last_validated:` frontmatter, `mix.exs` snippet, "Failure modes", "Non-goals", and the "Sigra works fully standalone" banner — all reachable under a new ExDoc "Companion Libraries" group. (Phases 132, 134 — RC-01..06)
- **Suite-narrative entry point** — `guides/introduction/suite-integration.md` ships the ASCII ecosystem diagram, 7-row role table, 6×5 audit fan-out matrix, and Diminishing Returns Wall framing; README Topic-map gains a pointer. No banned marketing phrases. (Phase 133 — NX-01)
- **Runnable reference demo** — `test/example/` extended with a Sigra→Threadline audit projection: dev/test dep + ordered migrations + dual `forwarders:` config + an integration test asserting a `session.create` audit event materializes as a Threadline `audit_actions` row joined on `correlation_id`, green on existing CI lanes (no new top-level `examples/`). (Phase 135 — EX-01)
- **Verification proof bundle + narrative-honesty corrigendum** — six PROOF-01 gates green on release-branch HEAD (full suite 2252 tests, audit suite, dep-off lane 2246 tests with Threadline absent, example app 236 tests, `mix docs --warnings-as-errors` exit 0); `131-VERIFICATION.md`..`136-VERIFICATION.md` filed; and the v1.25 EMAIL-RAILS Mailglass overclaim corrected across MILESTONES.md, PROJECT.md, and CHANGELOG.md (the library-resident `Sigra.Mailers.Adapters.Mailglass` module + `--with-mailglass` flag never landed; recipe-only host-owned wiring is the supported posture). (Phase 136 — PROOF-01, DOC-01)

**Post-verification fixes (quick tasks):** `260528-nwa` corrected the threadline.md `forwarders:` config drift (`endpoint:`/`api_key:` → `repo:`) and an accrue/audit-logging `log/2` API mismatch; `260528-sbn` fixed the mailglass corrigendum pointer and aligned all 7 recipe self-pins to `{:sigra, "~> 0.2"}` (IN-01).

**Known deferred items at close (non-blocking, see STATE.md Deferred Items):** 2 tracked todos (WR-02/WR-05 sister-repo contract checks; Threadline 0.6.0 migration-count deviation) + 2 standing-posture items (credo `--strict` 506 advisory issues, non-CI-enforced; retroactive Nyquist sign-off). All classified non-blocking by the passing v1.29 milestone audit.

---

## v1.28 DATA-LIFECYCLE (Shipped: 2026-05-27)

**Phases completed:** 4 phases, 6 plans, 12 tasks

**Key accomplishments:**

- Executable RED tests now pin lifecycle status, omission truth, configured-schema serialization, and credential-secret exclusion for the auth data export contract.
- Library-owned schema_version 1 auth export now derives lifecycle truth, reports optional-schema omissions, and serializes configured auth records through safe allowlists.
- Account deletion lifecycle truth is now pinned by tests for Oban enqueue shape, safe missing-context degradation, stale worker no-ops, and row-preserving soft-delete finalization.
- Generated host, example app, and install golden now expose thin Sigra-owned auth export wrappers and strategy-neutral lifecycle copy.
- Guide tests and public docs now pin Sigra-owned auth/account export boundaries, optional-schema omissions, and strategy-specific deletion outcomes.

---

## v1.27 ENT-SSO (Shipped: 2026-05-26)

**Phases completed:** 5 phases, 17 plans, 35 tasks

**Key accomplishments:**

- Added an organization-bound enterprise connection model with truthful OIDC validation and activation refusal.
- Shipped canonical org-scoped enterprise entry plus bounded exact-match domain discovery and callback revalidation.
- Landed safe JIT enterprise reconciliation on top of the existing org, membership, invitation, and identity substrate.
- Added SSO-only enforcement with explicit break-glass recovery semantics instead of hidden local-auth fallback.
- Closed the milestone with generated-host/example proof, installer parity, canonical enterprise docs, and retroactive authoritative verification for Phases 123-125.

**Stats:**

- **Requirements:** 8/8 satisfied
- **Milestone audit:** passed (`verified_and_archive_ready` on 2026-05-26)
- **Timeline:** 2026-05-25 → 2026-05-26
- **Known deferred items at close:** 6 carried forward from v1.26 (see `STATE.md` Deferred Items)

**Archive:**

- [v1.27 Roadmap](milestones/v1.27-ROADMAP.md)
- [v1.27 Requirements](milestones/v1.27-REQUIREMENTS.md)
- [v1.27 Milestone Audit](milestones/v1.27-MILESTONE-AUDIT.md)

---

## v1.26 PK-LIFECYCLE (Shipped: 2026-05-25)

**Phases completed:** 7 phases, 9 plans, 17 tasks

**Key accomplishments:**

- Introduced a library-owned final-passkey delete posture and kept generated-host copy explicit about fallback without implying Sigra-owned recovery.
- Preserved visible fallback and bootstrap guidance across passkey-primary login, signup follow-through, and passkey enrollment flows.
- Settled cross-device and RP-ID/origin migration truth across docs, runtime advisories, and generated-host copy.
- Closed the canonical generated-host/browser proof lane for the milestone's lifecycle claims.
- Backfilled authoritative `PK-02` and `PK-03` proof homes onto Phases 115 and 116, then reconciled the live truth surfaces.
- Closed the remaining Nyquist and milestone-truth debt so the v1.26 re-audit passed cleanly.

**Stats:**

- **Requirements:** 4/4 satisfied
- **Milestone audit:** passed (`verified_and_archive_ready` on 2026-05-25)
- **Timeline:** 2026-05-23 → 2026-05-25
- **Committed implementation range:** `26a5b9f` → `93d3f8d`
- **Known deferred items at close:** 6 (see `STATE.md` Deferred Items)

**Archive:**

- [v1.26 Roadmap](milestones/v1.26-ROADMAP.md)
- [v1.26 Requirements](milestones/v1.26-REQUIREMENTS.md)
- [v1.26 Milestone Audit](milestones/v1.26-MILESTONE-AUDIT.md)

---

## v1.25 EMAIL-RAILS (Shipped: 2026-05-23)

**Phases completed:** 4 phases, 8 plans, 5 tasks

**Key accomplishments:**

- Introduced an optional `Sigra.Mailers.Adapters.Mailglass` shim and `--with-mailglass` installer path without forcing Mailglass on existing adopters.
- Shipped generated-host override rails and the Mailglass preview catalog for all 18 auth email surfaces.
- Verified existing Oban-based async dispatch and provider-agnostic `[:sigra, :email, :deliver]` telemetry spans for email delivery (Zero-Code Closure).
- Added a canonical bounce/complaint normalization contract plus generated host-owned `EmailFailureHandler` seams.
- Published Postmark and SendGrid webhook recipes with example-app proof wiring.
- Mailglass adapter compilation is now optional-dependency-safe, and the nested example app can compile and prove the Phase 114 bounce/complaint recipes again.

**Corrigendum (v1.29 DOC-01, 2026-05-28):** The three bullets above that reference Mailglass are historically recorded but did not land on the release branch. Specifically: the library-resident `Sigra.Mailers.Adapters.Mailglass` module and the `--with-mailglass` installer flag described in Phase 111/114 were NOT merged to `main` and are NOT part of the supported surface. Likewise, no Mailglass preview catalog shipped in the library, and the "optional-dependency-safe" adapter compilation claim applies only to code that was never committed to `main`. The supported Mailglass posture as of v1.29 is recipe-only host-owned wiring: the host implements `Sigra.Mailer` and delegates to a Mailglass-backed module; Sigra ships no library-resident adapter and no `--with-mailglass` flag. See `guides/recipes/companion-libs/mailglass.md` for the current supported integration path.

---

## v1.0 Phoenix Auth Library — Initial Release (Shipped: 2026-04-11)

**Scope:** 12 phases (including 2 remediation phases), 60 plans, 117 tasks.

**What shipped:** A comprehensive Phoenix 1.8+ authentication library that fills the gap left by Pow's incompatibility — hybrid lib+generator architecture, Argon2id default, bcrypt→Argon2id transparent migration, magic-link passwordless, email confirmation + password reset with HMAC-protected single-use tokens, database-backed sessions with revocation + sudo re-auth + rate limiting + suspicious-login detection, OAuth/OIDC via Assent (Google/GitHub/Apple/Facebook/Generic), MFA via TOTP with backup codes and trust-this-browser, API authentication with opaque bearer tokens + PATs + optional JWT with refresh rotation, full account lifecycle (email change, password change, scheduled deletion, reactivation), audit logging with 24+ telemetry events, and a complete developer experience layer with `mix sigra.install` generator, testing helpers, docs, and UAT runbook.

### Key Accomplishments

1. **Hybrid lib+generator architecture (Phase 1)** — Security-critical code in `Sigra.*` library dep; generated schemas/routes/LiveViews in the host app. Plain Ecto schemas with no macro injection. Phoenix 1.8-compatible scaffold via `mix sigra.install`.

2. **Core auth + email flows (Phases 2–3)** — Email/password registration with Argon2id, magic-link passwordless, bcrypt→Argon2id transparent hash upgrade on login, enumeration-safe error responses, HMAC-signed confirmation (link + 6-digit code), password reset with atomic `Ecto.Multi` + all-sessions invalidation, and async email delivery via Oban with inline fallback.

3. **Session management + security baseline (Phase 4)** — Database-backed sessions with 13-field `Sigra.Session` struct, `SessionStore` behaviour, GeoIP-aware suspicious-login detection, Hammer 7.x rate limiting (account + IP), account lockout with configurable threshold/duration, sudo re-auth, and session listing LiveView with device/IP/location display and revoke actions.

4. **OAuth and MFA (Phases 5–6)** — `mix sigra.gen.oauth` generator producing 12+ files with encrypted token storage, 5 Assent strategy wrappers (Google/GitHub/Apple/Facebook/Generic), OAuth callback processor handling register/login/link-confirm/no-email/UID-conflict scenarios; TOTP MFA with NimbleTOTP primitives, backup codes with SHA-256 hashing, trust-this-browser cookies, `mfa_pending` session gate, MFA enforcement plug, and admin-facing enforcement policies.

5. **API authentication (Phase 7)** — Dual-mode auth plug producing identical `current_scope` shape for session and bearer paths, SHA-256-hashed PATs with human-readable prefix and one-time display, JWT support via Joken with HMAC-SHA256 and Auth0-style family-based refresh token rotation with reuse detection, headless mode support via `--no-live`/`--api`/`--jwt` install flags.

6. **Account lifecycle + audit logging (Phases 8–9)** — Email change with re-verification, password change with current-password verification, scheduled account deletion (soft/hard/anonymize) via Oban worker, reactivation during grace period, Hooks engine for profile update callbacks, DataExport behaviour, 24+ audit events covering all security-relevant operations, queryable audit API, and atomic `Ecto.Multi` audit writes at 3 critical sites (confirm, verify, reset) with telemetry-on-commit at all integration sites.

7. **Developer experience (Phase 10)** — `Sigra.Testing` helpers (`log_in_user`, `setup_totp`, `create_api_key`, `scenario`, browser trust helpers), `getting-started.md` guide + 15 additional guides + `llms.txt` generation, `mix docs --warnings-as-errors` clean, cookie config, and polished error messages.

8. **Library remediation (Phase 10.1)** — Fixed critical library bugs found during phase 10 review: AR-10-01/AR-10-02 plain-map-insert DoS in `request_password_reset/3` and `request_magic_link/3` (now use `struct!(user_token_schema, …)`), backported 16 installer template fixes from `test/example/` into `priv/templates/sigra.install/*` with a drift-guard test, eliminated all `mix docs --warnings-as-errors` warnings, SHA-pinned 6 GitHub Actions + Dependabot `github-actions` config, extracted release-safe `Sigra.Env.current/0`, and fixed 5 pre-existing failing tests. Full suite green: 1249 tests + 33 doctests + 3 properties, 0 failures.

9. **Example-app repair + CI smoke harness (Phase 10.1.1)** — Closed 9 DX bugs (B1–B9) found during v1.0 UAT session, flipped installer default to `binary_id` primary keys (D-10), added `--yes` non-interactive flag, and landed a 5-job CI harness gating every PR:
   - `library_tests` — full ExUnit suite + `mix docs --warnings-as-errors`
   - `example_unit_smoke` — ExUnit ConnTest against real Postgres
   - `install_smoke` — fresh `mix phx.new` + `mix sigra.install --yes` + compile clean
   - `example_http_smoke` — boot example app + `curl` critical routes (gate on 5xx)
   - `example_playwright_smoke` — full browser lifecycle spec (register → confirm → login → sessions → sudo → MFA enroll with real TOTP → logout → re-login) via Playwright + otplib
   Branch protection ruleset on `main` requires all 5 by display name (verified via `gh api`).

### Stats

- **Library:** 1249 tests + 33 doctests + 3 properties, 0 failures
- **CI:** 5 required status checks on `main`, all green
- **Requirements:** 85/85 satisfied and marked Complete
- **Timeline:** 2026-04-05 → 2026-04-11 (6 days of focused execution)

### Tech Debt Carried Forward (tracked, non-blocking)

**Seeds** (trigger-conditioned, surface during `/gsd-new-milestone`):

- `SEED-001` — 8 human-only UAT items to run before GA public announcement (email visual × 4, OAuth real-credential × 4)
- `SEED-002` — Phase 9 `log_safe/3` hybrid to atomic `Ecto.Multi` conversion (C-1 caveat followup)

**Backlog** (999.x parking lot; archaeology only):

- `Phase 999.1` — Retroactive Nyquist validation pass for 6 draft + 1 missing VALIDATION.md files; shipped in v1.3 and now retained as a tombstone/pointer only
- `Phase 999.2` — Dependabot major-version bumps (setup-node 4→6, upload-artifact 4→7, checkout 4→6) requiring per-bump CI verification; historical parking-lot label only until promoted into a newly numbered phase

**Archive:**

- [v1.0 Roadmap](milestones/v1.0-ROADMAP.md) — full phase details
- [v1.0 Requirements](milestones/v1.0-REQUIREMENTS.md) — all 85 REQ-IDs with outcomes
- [v1.0 Milestone Audit](milestones/v1.0-MILESTONE-AUDIT.md) — final audit report

---

## v1.1 Foundations (Shipped: 2026-04-16)

**Scope:** 13 phases, 68 plans, 154 plan tasks.

**What shipped:** Sigra v1.1 delivered logical multi-tenancy and passkeys end to end. The release now includes organizations, memberships, invitations, active-organization scope/session hydration, tenant-aware audit columns, passkey registration and authentication, passkey MFA and passkey-primary login modes, generator opt-outs for both organizations and passkeys, updated guide set, org/passkey testing helpers, and CI/browser smoke coverage that exercises the release-gate flows.

### Key Accomplishments

1. **Generator feature system proved out** — the `core`/feature-manifest pattern shipped two real feature consumers, validating the additive generator architecture for future milestones.
2. **Organizations shipped as the v1.1 multi-tenant foundation** — scoped queries, memberships, invites, switcher UX, org settings, member management, and upgrade/backfill paths all landed with current verification.
3. **Passkeys shipped across the full stack** — data layer, challenge handling, runtime config, JS hooks, controller boundaries, example app flows, and generator opt-out coverage all landed.
4. **Audit and scope foundations were upgraded for tenant-aware future work** — real `organization_id` and `effective_user_id` columns plus scope/session hydration now support later admin and audit views cleanly.
5. **Docs and DX moved from aspirational to exercised** — guide set, upgrade runbook, org/passkey helpers, and Playwright smoke are all backed by current tests and workflow wiring.
6. **Milestone verification debt was closed before archive** — Phase 26 wrote the missing verification artifacts for Phases 18, 19, 22, and 23, bringing v1.1 to 79/79 requirements satisfied.

### Stats

- **Requirements:** 79/79 satisfied
- **Audit:** archive-ready
- **Timeline:** 2026-04-05 -> 2026-04-16
- **Git range:** `4efb4a5` -> `3fc8a6a`

### Tech Debt Carried Forward

- **`gsd-tools audit-open --json` is deprecated** for Sigra maintainers; the **supported path** is [`MAINTAINING.md`](../MAINTAINING.md) section **Planning hygiene (without gsd-tools JSON)** plus optional [`scripts/maintainers/planning-audit-hygiene.sh`](../scripts/maintainers/planning-audit-hygiene.sh).
- `Phase 999.1` Nyquist backfill remains archaeology-only; Phase 84 owns the routing-honesty cleanup so active workflows stop pointing at the tombstone.
- `Phase 999.2` Dependabot major-version cleanup remains parked.

**Archive:**

- [v1.1 Roadmap](milestones/v1.1-ROADMAP.md)
- [v1.1 Requirements](milestones/v1.1-REQUIREMENTS.md)
- [v1.1 Milestone Audit](milestones/v1.1-MILESTONE-AUDIT.md)

---

## v1.2 Admin Dashboard (Shipped: 2026-04-17)

**Scope:** 9 phases, 32 plans (Phases 27-31 plus gap-closure 32-35).

**What shipped:** A default-on, Phoenix/LiveView-first admin surface on top of v1.1: explicit host policy for platform vs organization admins, scope-safe routing and `Sigra.Admin` enforcement, searchable and filterable user operations with session revocation, time-bounded impersonation with dual-actor audit and blocked sensitive mutations, global and organization and per-user audit exploration with CSV export, automation-first verification (Playwright, smoke scripts, CI artifacts including mobile and dark checkpoints), and generator/installer parity so freshly generated hosts mount user admin LiveViews, emit impersonation and audit export controllers, ship usable admin shell navigation, and prove flows on the generated host. Shift-left CI gates (emission audit, drift guard for dead nav labels, milestone `VERIFICATION.md` presence, installer-scoped milestone audit, artifact bundle contract) reduce recurrence of the integration defects caught in the mid-milestone audit.

### Key Accomplishments

1. **Admin access foundation (Phase 27)** — Default-on `--no-admin` opt-out, library-owned admin scope resolution, plugs and LiveView `on_mount`, example and template wiring with visible global vs organization chrome.
2. **User operations (Phase 28)** — Scope-safe user index and detail, host hooks contract, session revoke-one and revoke-all with audit, responsive operator journeys; retroactively verified in `28-VERIFICATION.md` (Phase 34).
3. **Secure impersonation (Phase 29)** — Controller-owned start/stop, preserved admin session restoration, persistent banner, shared forbid plug across controllers and LiveViews, generated API-token guards.
4. **Audit exploration and export (Phase 30)** — Normalized query contract, global/org/user explorers, impersonation-aware presentation, scope-respecting CSV export endpoints.
5. **Automation-first verification (Phases 31, 34-35)** — Partitioned Playwright harness, example and generated-host specs, direct-path smoke, HTML and visual artifacts; generated-host E2E for users, impersonation, and audit export; shift-left machine gates.
6. **Installer parity and polish (Phases 32-33)** — Router injection and template emission closing INT-01..03; admin shell Users navigation and mobile bottom nav; recent audit preview aligned with `Presenter`.

### Stats

- **Requirements:** 23/23 v1.2 IDs satisfied (archived traceability in `milestones/v1.2-REQUIREMENTS.md`)
- **Milestone audit:** passed (see `milestones/v1.2-MILESTONE-AUDIT.md` front matter; body retains morning gap narrative for archaeology)
- **Timeline:** 2026-04-16 → 2026-04-17 (core delivery and gap closure)

### Tech Debt Carried Forward

- `SEED-001` human-only GA UAT items; `SEED-002` audit atomicity hybrid; backlog **999.1** / **999.2** remain historical parking-lot labels only.
- Residual subjective reviewer items called out in phase VERIFICATION/HUMAN-UAT docs where automation cannot fully substitute judgment.

**Archive:**

- [v1.2 Roadmap](milestones/v1.2-ROADMAP.md)
- [v1.2 Requirements](milestones/v1.2-REQUIREMENTS.md)
- [v1.2 Milestone Audit](milestones/v1.2-MILESTONE-AUDIT.md)

---

## v1.3 Cleanup & Hardening (Shipped: 2026-04-19)

**Scope:** 5 phases, 11 plans (Phases 36–40).

**What shipped:** Planning and engineering hardening without new product features: retroactive Nyquist validation inventory plus explicit waivers for historical draft validation debt (**999.1**), SHA-pinned first-party GitHub Actions upgrades with Dependabot triage notes (**999.2** / CI-01–03), a defensible GA UAT posture for **SEED-001** via shift-left automation (`docs/uat-ci-coverage.md`, Playwright `ga-uat-shift-left.spec.ts`, expanded CI gates) plus consolidated human-UAT tables and evidence scaffolding, audit-testability primitives (`Sigra.Audit.Assertions`) and an atomic audited `api.token_create` path when audit schema is configured (**SEED-002** partial), and maintainer-facing release plus planning-hygiene docs (`MAINTAINING.md`, optional `hex-publish.yml`, `scripts/maintainers/planning-audit-hygiene.sh`) superseding the broken JSON `audit-open` path.

### Key accomplishments

1. **Phase 36 — Nyquist debt made legible** — `36-INVENTORY.md`, `36-WAIVERS.md`, `verify-phase36.sh`, and traceability updates closed VAL-01–VAL-03.
2. **Phase 37 — Supply-chain hygiene** — `checkout` / `setup-node` / `upload-artifact` majors landed as SHA-pinned pins across primary workflows with recorded triage vs Dependabot.
3. **Phase 38 — GA UAT gate** — `v1.3-HUMAN-UAT.md`, versioned evidence tree, and automation-first mapping so merge-blocking CI substitutes subjective “trust me” for most SEED-001 rows.
4. **Phase 39 — Audit completeness** — Plain-function audit assertions for tests, `Ecto.Multi` + audit for API token creation, example-app smoke for login and MFA enrollment audit rows.
5. **Phase 40 — Maintainer ergonomics** — Release checklist, optional isolated Hex publish workflow pattern, and bash-first planning hygiene without unsupported JSON audit tooling.

### Stats

- **Requirements:** 13/13 v1.3 REQ IDs satisfied in archived `milestones/v1.3-REQUIREMENTS.md`
- **Milestone audit:** passed at close (see `milestones/v1.3-MILESTONE-AUDIT.md`)
- **Pre-close `audit-open`:** all artifact types clear (2026-04-19)
- **Timeline:** 2026-04-17 → 2026-04-19 (planning + execution on disk)

### Tech debt carried forward

- **SEED-002 remainder:** convert remaining hybrid `log_safe/3` sites to audited `Ecto.Multi` flows beyond `api.token_create` when subsystems grow audit-aware tests.
- **SEED-001 residuals:** real mail clients, live Google OAuth UX, clean-machine wall-clock, backup-code **rotation** proof — still human- or product-dependent until explicit features land (`mfa_regenerate_backup_codes`, etc.).
- **AUD-03 boundary:** OAuth ceremony audit assertions intentionally not claimed in v1.3. **As of v1.6 (OA-01):** merge-blocking ceremony audit assertions exist; see **`docs/uat-ci-coverage.md`** for the machine vs human baseline.

**Archive:**

- [v1.3 Roadmap](milestones/v1.3-ROADMAP.md)
- [v1.3 Requirements](milestones/v1.3-REQUIREMENTS.md)
- [v1.3 Milestone Audit](milestones/v1.3-MILESTONE-AUDIT.md)

---

## v1.4 GA readiness & audit trail completeness (Shipped: 2026-04-22)

**Scope:** 12 phases (41–52), 38 plans.

**What shipped:** **SEED-001** closure with **TOTP-gated backup-code rotation** (`Sigra.MFA.regenerate_backup_codes/4`), example and install parity, and regression tests; a canonical **GA matrix** (`.planning/v1.4-GA-UAT.md`) with **Executed / Waived / Blocked** rows, dated evidence under `.planning/uat-evidence/v1.4/`, and machine substitutes where explicitly waived. **SEED-002** continuation: **AUD-04** inventory plus prioritized **`log_safe/3` → `Ecto.Multi`** conversions across **Auth**, **MFA**, **Account/API**, and **OAuth/ops** batches with **audit-aware** tests; formal **43/44/45 `*-VERIFICATION.md`** merge gates (**47–49**) including **`mix ci.audit_45`** and refreshed **Phase 9 C-1** matrices. **Phase 50** documented **Nyquist policy for 41–44** in **`MAINTAINING.md`**, **`mix ci.install_golden`**, and **`install_golden_contract`**. **Phase 51** widened CI path detection for installer-golden jobs and locked **GA waiver ↔ install-golden attestation** cross-links in contract tests. **Phase 52** aligned ROADMAP presentation (implementation vs verification phases) and added milestone-honesty contract coverage.

### Key accomplishments

1. **Phase 41 — GA-01 product fact** — Library backup-code rotation with optional audit on the same `Ecto.Multi`, generator/example wiring, and automated rotation regression.
2. **Phases 42 + 46 — defensible GA posture** — Matrix scaffold plus gap closure so **GA-02..GA-05** are not “silent Pending” at close.
3. **Phases 43–45 + 47–49 — audit atomicity + honest verification** — Inventory-driven batches, merge-gated verification docs, and **AUD-04..AUD-08** traceability reconciled with implementation reality.
4. **Phase 50 — Nyquist + expensive CI as policy** — Explicit batch posture for **41–44** and documented **install golden** / CI truth on `main`.
5. **Phase 51 — CI merge coupling** — Path filters and structural tests so **`install_golden_contract`** stays coupled to relevant PRs and waived GA rows point at attestations.
6. **Phase 52 — planning honesty** — ROADMAP reader clarity for **44/45 vs 48/49** and contract tests guarding milestone narrative drift.

### Stats

- **Requirements:** 10/10 GA + AUD IDs in archived `milestones/v1.4-REQUIREMENTS.md` (mix of **Complete** and **Waived** with documented substitutes).
- **Milestone audit:** early **`gaps_found`** snapshot preserved under `milestones/v1.4-MILESTONE-AUDIT.md` with an archive note; gaps were closed by phases **46–52** before ship.
- **Pre-close `audit-open`:** all artifact types clear (2026-04-22).
- **Timeline:** 2026-04-20 → 2026-04-22 (execution on disk + verification closure).

### Tech debt carried forward

- **Nyquist `nyquist_compliant: false` on 41–44** remains intentional unless policy elevates it (`MAINTAINING.md`).
- **Explicitly deferred `log_safe/3` rows** under **AUD-08** must stay listed with reopen triggers (see post-close **C-1** matrices).
- **`gsd-sdk query milestone.complete`** did not complete archival in this environment; maintainers used the same manual archive path as v1.3.

**Archive:**

- [v1.4 Roadmap](milestones/v1.4-ROADMAP.md)
- [v1.4 Requirements](milestones/v1.4-REQUIREMENTS.md)
- [v1.4 Milestone Audit](milestones/v1.4-MILESTONE-AUDIT.md)

---

## v1.5 Public release narrative & community readiness (Shipped: 2026-04-22)

**Scope:** 4 phases (53–56), 5 plans.

**What shipped:** **PUB-01** — `mix.exs` / Hex description and `package[:links]` aligned with shipped **v1.0–v1.4** capabilities and optional deps. **PUB-02** — `CHANGELOG.md` milestone glossary, roadmap traceability for **v1.2–v1.4**, ordered **0.1.0** sections, and Keep a Changelog compare links. **DOC-01** / **DOC-02** — README **Production readiness & GA evidence** block, new **`SECURITY.md`**, **`docs/ga-evidence.md`**, ExDoc extras, and clean `mix docs --warnings-as-errors`. **MAINT-01** — **First public launch** checklist in **`MAINTAINING.md`** with owners, tag-scoped `.planning` evidence URLs, and explicitly optional comms rows where **v1.4** waivers apply.

### Key accomplishments

1. **Phase 53 — honest Hex surface** — Core vs optional integrations reflected in public package metadata without dead claims.
2. **Phase 54 — changelog as narrative spine** — Planning milestones and SemVer releases are distinguishable; traceability blocks link roadmap archives and compare URLs.
3. **Phase 55 — OSS entry to GA evidence** — README and ExDoc give a short path to **Executed / Waived** language and **v1.4** artifacts.
4. **Phase 56 — shippable announcement runbook** — Maintainer checklist orders **tag → Hex → announce → monitor** with pointers to **install golden** and **v1.4-GA-UAT** evidence.

### Stats

- **Requirements:** 5/5 Complete in archived [`milestones/v1.5-REQUIREMENTS.md`](milestones/v1.5-REQUIREMENTS.md).
- **Milestone audit:** none filed for v1.5; closure used requirements traceability + phase summaries.
- **Pre-close `audit-open`:** all artifact types clear (2026-04-22).
- **Timeline:** 2026-04-22 (single-day milestone execution on disk).

### Tech debt carried forward

- **`gsd-sdk query milestone.complete`** returned `version required for phases archive`; archival followed the same manual path as **v1.3** / **v1.4**.

**Archive:**

- [v1.5 Roadmap](milestones/v1.5-ROADMAP.md)
- [v1.5 Requirements](milestones/v1.5-REQUIREMENTS.md)

---

## v1.6 Nyquist closure + OAuth audit depth (Shipped: 2026-04-23)

**Scope:** 3 phases (57–59), 6 plans.

**What shipped:** Maintainer-facing **41–44** Nyquist posture matrix (`.planning/nyquist-phases-41-44-matrix.md`) indexed from **`MAINTAINING.md`** with explicit per-row disposition and reopen triggers (**NYQ-01**, **NYQ-02**); **`Sigra.OAuthCeremonyAuditTest`** proving OAuth registration and `authorize_url` paths emit expected audit rows on Postgres (**OA-01**); CI contract **`phase_58_oauth_oa01_ci_contract_test`** keeping `library_tests` on plain `mix test` without OAuth-related excludes drift; **`docs/uat-ci-coverage.md`** as the OA-01/OA-02 machine-vs-human hub with GA-03 / waiver / evidence **INDEX** / **`docs/ga-evidence.md`** / **PROJECT** narrative alignment (**OA-02**). Optional **`Sigra.Planning.Phase57NyquistMatrixContractTest`** guards matrix anchors.

### Key accomplishments

1. **Phase 57 — honest Nyquist posture for 41–44** — Canonical matrix under `.planning/` plus `MAINTAINING.md` index and contract test so disposition cannot silently regress.
2. **Phase 58 — OA-01 machine proof** — Dedicated OAuth ceremony audit tests separate from rollback-only atomicity coverage; CI structure locked for merge-blocking OAuth audit work.
3. **Phase 59 — OA-02 narrative closure** — UAT coverage doc, GA evidence router, and planning surfaces consistently describe what is proven in CI vs what remains human/live-provider only.

### Stats

- **Requirements:** 4/4 Complete in archived [`milestones/v1.6-REQUIREMENTS.md`](milestones/v1.6-REQUIREMENTS.md).
- **Milestone audit:** **passed** (retroactive file: [`milestones/v1.6-MILESTONE-AUDIT.md`](milestones/v1.6-MILESTONE-AUDIT.md)); closure already used **4/4** requirements + phase summaries + pre-close **`audit-open`** all clear (2026-04-22).
- **Pre-close `audit-open`:** all artifact types clear (2026-04-22).
- **Timeline:** 2026-04-22 → 2026-04-23 (execution on disk + milestone archival).

### Tech debt carried forward

- **`gsd-sdk query milestone.complete`** returned `version required for phases archive`; archival followed the same manual path as **v1.3** / **v1.4** / **v1.5**.
- **SEED-002** breadth (`log_safe/3` → `Ecto.Multi`) remains backlog-triggered, not this milestone.

**Archive:**

- [v1.6 Roadmap](milestones/v1.6-ROADMAP.md)
- [v1.6 Requirements](milestones/v1.6-REQUIREMENTS.md)
- [v1.6 Milestone Audit](milestones/v1.6-MILESTONE-AUDIT.md)

---

## v1.7 Adoption readiness & audit durability (Shipped: 2026-04-23)

**Scope:** 3 phases (**60–62**), **3** plans with on-disk **`*-SUMMARY.md`** under **061** / **062**; **Phase 60** satisfied via shipped guides + recipe without a discrete **`060-*`** phase directory (see [`milestones/v1.7-MILESTONE-AUDIT.md`](milestones/v1.7-MILESTONE-AUDIT.md)).

**What shipped:** **ADOPT-01..03** + **INTG-01** — `guides/introduction/first-hour.md`, `upgrading-to-v1.7.md`, `troubleshooting-install.md`, and `guides/recipes/companion-oauth-provider.md` wired for ExDoc with explicit non-coupling to a companion authorization server. **AUD-01** — `verify_backup/4` wrong-code path now runs in **`Ecto.Multi`** with co-fated audit rows; **`mfa_audit_atomicity_test.exs`**; **AUD-04-067** + C-1 matrix / inventory updates (**061**). **AUD-02** — **`09-03-SUMMARY.md`** carries v1.7 document status + Phase **61** bounded-batch narrative; **D-06** required no **`09-VERIFICATION.md`** edit (**062**).

### Key accomplishments

1. **Adoption path clarity (Phase 60)** — First-hour, upgrade, troubleshooting, and companion recipe docs land without folding IdP scope into Sigra core.
2. **AUD-01 bounded SEED-002 batch (Phase 61)** — Invalid backup verification matches atomic audit semantics with merge-gated regression tests.
3. **AUD-02 C-1 honesty (Phase 62)** — Phase 9 executive summary reflects post-batch truth; requirements closed traceably.

### Stats

- **Requirements:** 6/6 Complete in archived [`milestones/v1.7-REQUIREMENTS.md`](milestones/v1.7-REQUIREMENTS.md).
- **Milestone audit:** **passed** ([`milestones/v1.7-MILESTONE-AUDIT.md`](milestones/v1.7-MILESTONE-AUDIT.md)).
- **Pre-close `audit-open`:** all artifact types clear (2026-04-23).
- **Git (since `v1.6`):** ~32 commits; **47** files touched (**1986** insertions / **82** deletions in `git diff --stat v1.6..HEAD` summary).
- **Timeline:** 2026-04-23 (single-day execution on disk for **61–62**; Phase **60** docs pre-existed the formal milestone window).

### Tech debt carried forward

- **`gsd-sdk query milestone.complete`** returned `version required for phases archive`; archival followed the same manual path as **v1.3**–**v1.6**.
- **SEED-002** remainder — further `log_safe/3` → **`Ecto.Multi`** batches remain backlog-triggered.
- **Optional:** add a retro **`060-*`** phase pack if stricter per-phase disk history is desired.

**Archive:**

- [v1.7 Roadmap](milestones/v1.7-ROADMAP.md)
- [v1.7 Requirements](milestones/v1.7-REQUIREMENTS.md)
- [v1.7 Milestone Audit](milestones/v1.7-MILESTONE-AUDIT.md)

---

## v1.8 Adopter polish (diminishing returns) (Shipped: 2026-04-23)

**Scope:** 3 phases (**63–65**), **0** on-disk plan packs — all scope satisfied via **shipped guides** + **`mix.exs`** ExDoc wiring (no discrete `.planning/phases/063-*` … `065-*` directories; see archived traceability).

**What shipped:** **ADOPT-04** — **`guides/introduction/upgrading-to-v1.8.md`** plus honest **planning v1.8** vs **Hex SemVer** framing and pointers back to **`upgrading-to-v1.7.md`**. **ADOPT-05** — cross-links among **`getting-started.md`**, **`first-hour.md`**, **`troubleshooting-install.md`**, **`CHANGELOG.md`**, and both upgrade guides. **INTG-02** — **`companion-oauth-provider.md`** prerequisite callout, explicit **B2C-only / no third-party API clients** anti-pattern line, and **See also** link to **`upgrading-to-v1.8.html`**.

### Key accomplishments

1. **Phase 63 — v1.8 upgrade spine** — Single maintainer-facing upgrade page ordered after **v1.7** in ExDoc extras.
2. **Phase 64 — navigation mesh** — First-week readers can traverse install → walkthrough → troubleshooting → upgrades without dead ends.
3. **Phase 65 — companion recipe honesty** — Prerequisites and non-goals are explicit before hosts wire **AccountResolver**.

### Stats

- **Requirements:** 3/3 Complete in archived [`milestones/v1.8-REQUIREMENTS.md`](milestones/v1.8-REQUIREMENTS.md).
- **Milestone audit:** none filed for v1.8; closure used requirements traceability + shipped docs (same posture as **v1.5**).
- **Pre-close `audit-open`:** all artifact types clear (2026-04-23).
- **Git (since `v1.7`):** ~1 commit on the measured range; **12** files touched (**147** insertions / **30** deletions in `git diff --stat v1.7..HEAD` summary).
- **Timeline:** 2026-04-23 (same-day doc closure on disk).

### Tech debt carried forward

- **`gsd-sdk query milestone.complete`** returned `version required for phases archive`; archival followed the same manual path as **v1.3**–**v1.7**.
- **No `063-*` / `064-*` / `065-*` phase directories** — optional retro packs if stricter per-phase execution history is desired.

**Archive:**

- [v1.8 Roadmap](milestones/v1.8-ROADMAP.md)
- [v1.8 Requirements](milestones/v1.8-REQUIREMENTS.md)

---

## v1.9 Audit atomicity (bounded SEED-002) (Shipped: 2026-04-23)

**Scope:** 2 phases (**66–67**), **3** on-disk plans (**066-01**, **066-02**, **067-01**) under **`.planning/phases/066-*`** / **`067-*`**.

**What shipped:** **AUD-09** — **`Sigra.MFA.confirm_enrollment/5`** **AUD-04-020..021** batch on **`Ecto.Multi`** + **`Sigra.Audit.log_multi_safe/3`** with **`mfa_audit_atomicity_test.exs`** merge-gated coverage. **AUD-10** — **`09-03-SUMMARY.md`** carries post–phase-**66** bounded-batch narrative; **D-06** reconciliation for **AUD-04-020..022** vs **44** inventory with explicit **no `09-VERIFICATION.md` edit** attestation.

### Key accomplishments

1. **Phase 66 — bounded SEED-002 batch** — Enrollment **`insert_failed`** audit path co-fated with business writes; Postgrex-aware failure handling; audit atomicity tests.
2. **Phase 67 — C-1 planning closure** — Phase **9** executive summary aligned to post-batch truth without unnecessary verification churn.

### Stats

- **Requirements:** 2/2 Complete in archived [`milestones/v1.9-REQUIREMENTS.md`](milestones/v1.9-REQUIREMENTS.md).
- **Milestone audit:** **passed** ([`milestones/v1.9-MILESTONE-AUDIT.md`](milestones/v1.9-MILESTONE-AUDIT.md)).
- **Pre-close `audit-open`:** all artifact types clear (2026-04-23).
- **Git (since `v1.8`):** ~18 commits; **27** files touched (**1616** insertions / **53** deletions in `git diff --stat v1.8..HEAD` summary).
- **Timeline:** 2026-04-23 (same-day execution on disk for **66–67**).

### Tech debt carried forward

- **`gsd-sdk query milestone.complete`** returned `version required for phases archive`; archival followed the same manual path as **v1.3**–**v1.8**.
- **SEED-002** remainder — further **`log_safe/3` → `Ecto.Multi`** batches remain backlog-triggered (see **`.planning/seeds/SEED-002-phase-9-log-safe-atomicity-followup.md`**).

**Archive:**

- [v1.9 Roadmap](milestones/v1.9-ROADMAP.md)
- [v1.9 Requirements](milestones/v1.9-REQUIREMENTS.md)
- [v1.9 Milestone Audit](milestones/v1.9-MILESTONE-AUDIT.md)

---

## v1.10 Adopter confidence for solo production (Shipped: 2026-04-23)

**Scope:** 3 phases (**68–70**), **5** on-disk plans (**068-01**, **068-02**, **069-01**, **070-01**, **070-02**) under **`.planning/phases/068-*`**, **`069-*`**, **`070-*`**.

**What shipped:** **ACF-01** / **ACF-04** — production HTTPS / proxy / session checklist hub plus **Oban vs inline** mail TL;DR in **`guides/recipes/deployment.md`** with intro + maintainer cross-links and install flag anchors. **ACF-02** / **ACF-03** — **`guides/introduction/intermediate-production-path.md`** and **`guides/reference/generator-options.md`** with ExDoc **Reference** group wiring. **ACF-05** / **ACF-06** — **`guides/introduction/upgrading-to-v1.10.md`** plus explicit **ADR 001** / **SEED-002** deferrals in planning surfaces.

### Key accomplishments

1. **Phase 68 — deploy + mail confidence** — Single deployment recipe hub for session + mail semantics hosts hit in production.
2. **Phase 69 — intermediate path + optional features** — One dogfood narrative and one canonical generator flag index linked from first-week intro docs.
3. **Phase 70 — upgrade stub + non-goals** — Planning **v1.10** vs Hex framing without pretending Lockspire or full **SEED-002** shipped.

### Stats

- **Requirements:** 6/6 **Validated** in archived [`milestones/v1.10-REQUIREMENTS.md`](milestones/v1.10-REQUIREMENTS.md) (live traceability for **ACF-01** / **ACF-04** reconciled at close to match **`068-VERIFICATION.md` passed**).
- **Milestone audit:** **passed** ([`milestones/v1.10-MILESTONE-AUDIT.md`](milestones/v1.10-MILESTONE-AUDIT.md)).
- **Pre-close `audit-open`:** all artifact types clear (2026-04-23).
- **Git (since `v1.9`):** ~28 commits; **47** files touched (**2424** insertions / **35** deletions in `git diff --stat v1.9..HEAD` summary).
- **Timeline:** 2026-04-23 (same-day execution on disk for **68–70**).

### Tech debt carried forward

- **`gsd-sdk query milestone.complete`** not used; archival followed the same manual path as **v1.3**–**v1.9**.
- **SEED-002** remainder — further **`log_safe/3` → `Ecto.Multi`** batches remain backlog-triggered (see **`.planning/seeds/SEED-002-phase-9-log-safe-atomicity-followup.md`**).

**Archive:**

- [v1.10 Roadmap](milestones/v1.10-ROADMAP.md)
- [v1.10 Requirements](milestones/v1.10-REQUIREMENTS.md)
- [v1.10 Milestone Audit](milestones/v1.10-MILESTONE-AUDIT.md)

---

## v1.11 Adoption stabilization (Shipped: 2026-04-23)

**Scope:** 2 phases (**71–72**), docs + planning only (no discrete **`071-*`** / **`072-*`** phase directories).

**What shipped:** **STAB-01** — **`.planning/v1.11-TRIAGE.md`** adoption triage log. **STAB-03** — **`MAINTAINING.md`** *Milestone cadence and pause* (Hex-only vs `/gsd-new-milestone`). **STAB-02** — **`guides/introduction/upgrading-to-v1.11.md`** + **`mix.exs`** ExDoc extras. **STAB-04** — **getting-started** + **upgrading-to-v1.10** cross-links.

### Stats

- **Requirements:** 4/4 **Validated** in archived [`milestones/v1.11-REQUIREMENTS.md`](milestones/v1.11-REQUIREMENTS.md).
- **Timeline:** 2026-04-23.

### Tech debt carried forward

- **SEED-002** / **SEED-001** / **Lockspire** — unchanged deferral posture (**ADR 001**, seed triggers).

**Archive:**

- [v1.11 Roadmap](milestones/v1.11-ROADMAP.md)
- [v1.11 Requirements](milestones/v1.11-REQUIREMENTS.md)

---

## v1.12 Trust, evidence, and adoption polish (Shipped: 2026-04-24)

**Scope:** 3 phases (**73–75**), **7** on-disk plans across **`.planning/phases/73-*`**, **`74-*`**, **`75-*`**.

**What shipped:** **AUD-11** — bounded **`lib/sigra/mfa.ex`** **`Multi`** + **`log_multi_safe`** with expanded **`mfa_audit_atomicity_test.exs`**. **AUD-12** / **UAT-01** / **UAT-02** — **`09-03-SUMMARY.md`**, **`.planning/v1.12-UAT-EVIDENCE.md`**, **`docs/uat-ci-coverage.md`** § v1.12 launch evidence. **TRN-01**..**TRN-03** — **`upgrading-to-v1.12.md`**, ExDoc extras, getting-started / **MAINTAINING** / **CHANGELOG** trust-bundle surfacing, **`v1.11-TRIAGE.md`** reconciliation + **`75-VERIFICATION.md`**.

### Key accomplishments

1. **Phase 73 — audit atomicity** — One more **C-1** hybrid site closed with merge-gated audit tests.
2. **Phase 74 — evidence legibility** — Single index for eight **SEED-001** rows + honest machine vs human boundaries.
3. **Phase 75 — adoption continuity** — Upgrade stub + maintainer-visible trust bundle + triage-driven doc truth.

### Stats

- **Requirements:** 7/7 **Validated** in archived [`milestones/v1.12-REQUIREMENTS.md`](milestones/v1.12-REQUIREMENTS.md).
- **Milestone audit:** not filed (optional).
- **Pre-close `audit-open`:** all artifact types clear (2026-04-24).
- **`gsd-sdk query milestone.complete`:** failed (`version required for phases archive`); archival manual (same pattern as **v1.10**–**v1.11**).
- **Git (since `v1.10` tag):** ~49 commits; **59** files (**3601** insertions / **111** deletions in `git diff --shortstat v1.10..HEAD` summary) — spans **v1.11** + **v1.12** tranches.

### Tech debt carried forward

- **SEED-002** remainder — further **`log_safe/3` → `Ecto.Multi`** batches remain backlog-triggered (see **`.planning/seeds/SEED-002-phase-9-log-safe-atomicity-followup.md`**).

**Archive:**

- [v1.12 Roadmap](milestones/v1.12-ROADMAP.md)
- [v1.12 Requirements](milestones/v1.12-REQUIREMENTS.md)

---

## v1.13 Post–v1.12 operational cadence (Shipped: 2026-04-24)

**Scope:** 1 phase (**76**), planning artifacts only (no library code tranche).

**What shipped:** **CAD-01**..**CAD-03** — **`.planning/PROJECT.md`**, **`.planning/STATE.md`**, **`.planning/ROADMAP.md`**, live **`.planning/REQUIREMENTS.md`** (now archived), and **`.planning/phases/76-post-v1-12-cadence-lock-in/*`** record the **default Hex patch cadence** and **trust-signal event** lanes for resuming full **`/gsd-new-milestone`** (**SEED-001**, **SEED-002**, adoption gap, **ADR 001**), per post–v1.12 production-confidence prioritization.

### Stats

- **Requirements:** 3/3 **Validated** in archived [`milestones/v1.13-REQUIREMENTS.md`](milestones/v1.13-REQUIREMENTS.md).
- **Timeline:** single session **2026-04-24**; **`/gsd-complete-milestone`** same day — live **`REQUIREMENTS.md`** removed.

### Tech debt carried forward

- Unchanged — **SEED-002** / **SEED-001** / **ADR 001** deferral posture (see **`MAINTAINING.md`** *Resume `/gsd-new-milestone`*).

**Archive:**

- [v1.13 Roadmap](milestones/v1.13-ROADMAP.md)
- [v1.13 Requirements](milestones/v1.13-REQUIREMENTS.md)

---

## v1.14 Bounded audit trust closure (Shipped: 2026-04-24)

**Scope:** 1 phase (**77**), library + tests + planning truth (**AUD-13**..**AUD-13-04**).

**What shipped:** **`Sigra.MFA.audit_backup_codes_regenerate/3`** and **`Sigra.MFA.audit_trust_browser/2`** now use **`commit_ad_hoc_mfa_audit/5`** — **`Repo.transaction/1`** on **`Ecto.Multi`** + **`Sigra.Audit.log_multi_safe/3`** when `:audit_schema` is set — closing **AUD-04-033** / **AUD-04-034** from **T2** **`log_safe`** to **T1** in **`09-VERIFICATION.md`**. **`test/sigra/mfa_audit_atomicity_test.exs`** gains success, no-op, and CHECK-guard cases. **`09-03-SUMMARY.md`**, **`44-AUD-04-INVENTORY.md`** (grep + table + **EX-44-03**/**04** appendix), and **`CHANGELOG` [Unreleased]** updated. **`regenerate_backup_codes/4`** remains the authoritative backup-code rotation audit path.

### Stats

- **Requirements:** 4/4 **Validated** in archived [`milestones/v1.14-REQUIREMENTS.md`](milestones/v1.14-REQUIREMENTS.md).
- **Timeline:** **2026-04-24**; **`/gsd-complete-milestone`** same day — live **`REQUIREMENTS.md`** removed.
- **Milestone audit:** not filed (optional); pre-close **`audit-open`**: all artifact types clear (2026-04-24).
- **`gsd-sdk query milestone.complete`:** failed (`version required for phases archive`); archival manual (same pattern as **v1.12**–**v1.13**).

### Tech debt carried forward

- **SEED-002** — **Account** / **API token** / OAuth rows in **`44-AUD-04-INVENTORY.md`** and phase **45** inventory remain backlog-triggered.
- **AUD-04-022** — **`log_safe`** invalid enrollment code path unchanged (**EX-44-02**).

**Archive:**

- [v1.14 Roadmap](milestones/v1.14-ROADMAP.md)
- [v1.14 Requirements](milestones/v1.14-REQUIREMENTS.md)

---

## v1.17 Forced password change audit atomicity (Shipped: 2026-04-24)

**Scope:** 1 phase (**80**), **`Sigra.Account.clear_password_change_requirement/3`** + planning truth (**AUD-17-01**..**AUD-17-04**).

**What shipped:** **`clear_password_change_requirement/3`** co-fates **`must_change_password: false`** with **`account.password_change`** (`metadata: %{forced: true}`) via **`Repo.transaction/1`** + **`Ecto.Multi`** + **`Sigra.Audit.log_multi_safe/3`** when `:audit_schema` is set; **`audit_forced_password_change/2`** **`@deprecated`**; **`test/sigra/account_audit_atomicity_test.exs`** forced-clear + CHECK rollback; **44** inventory + **09-VERIFICATION** C-1 **043** **T1** + **09-03-SUMMARY** + **`CHANGELOG` [Unreleased]**; **EX-44-05** closed.

### Key accomplishments

1. **AUD-17-01** — Forced-clear path matches atomic audit pattern used elsewhere on **Account**.
2. **AUD-17-02** — Standalone post-commit **`log_safe`** for that completion path retired (**deprecation**).
3. **AUD-17-03 / AUD-17-04** — Postgres-backed atomicity tests + planning truth aligned to **AUD-04-043**.

### Stats

- **Requirements:** 4/4 **Validated** in archived [`milestones/v1.17-REQUIREMENTS.md`](milestones/v1.17-REQUIREMENTS.md).
- **Timeline:** **2026-04-24**; **`/gsd-complete-milestone`** — live **`REQUIREMENTS.md`** removed.
- **Milestone audit:** not filed (optional); pre-close **`audit-open`**: all artifact types clear (2026-04-24).
- **`gsd-sdk query milestone.complete`:** failed (`version required for phases archive`); manual **`milestones/v1.17-*`** archival (same pattern as **v1.12**–**v1.16**).
- **Git (since `v1.16` tag):** 9 commits; **24** files (**1288** insertions / **50** deletions in `git diff --shortstat v1.16..HEAD` at close).

### Tech debt carried forward

- **SEED-002** — remaining **`log_safe/3`** clusters (**048–049**, OAuth phase **45**, etc.).
- **AUD-04-022** — **`log_safe`** invalid enrollment path unchanged (**EX-44-02**).

**Archive:**

- [v1.17 Roadmap](milestones/v1.17-ROADMAP.md)
- [v1.17 Requirements](milestones/v1.17-REQUIREMENTS.md)

---

## v1.16 API verify failure audit atomicity (Shipped: 2026-04-24)

**Scope:** 1 phase (**79**), **`Sigra.APIToken.verify/2`** failure audits + planning truth (**AUD-16-01**..**AUD-16-04**).

**What shipped:** **`api.token_verify.failure`** for invalid / revoked / expired branches uses **`Repo.transaction/1`** + **`Ecto.Multi`** + **`Sigra.Audit.log_multi_safe/3`** when `:audit_schema` is set; **`log_safe_error`** telemetry on audit insert failure while callers still receive **`{:error, reason}`**; **44** + **09** + **09-03-SUMMARY** + **`CHANGELOG` [Unreleased]**; **`test/sigra/api_token_audit_atomic_test.exs`** coverage + fault injection; **EX-44-01** verify slice retired (appendix row retained).

### Key accomplishments

1. **AUD-16-01 / AUD-16-02** — **`verify/2`** failure branches match atomic audit pattern without **D-27** success-path noise.
2. **AUD-16-03** — **AUD-04-044..046** **T1** in **44** inventory + **09-VERIFICATION** C-1 matrix.
3. **AUD-16-04** — Success path remains telemetry-only.

### Stats

- **Requirements:** 4/4 **Validated** in archived [`milestones/v1.16-REQUIREMENTS.md`](milestones/v1.16-REQUIREMENTS.md).
- **Timeline:** **2026-04-24**; **`/gsd-complete-milestone`** same day — live **`REQUIREMENTS.md`** removed.
- **Milestone audit:** not filed (optional); pre-close **`audit-open`**: all artifact types clear (2026-04-24).
- **`gsd-sdk query milestone.complete`:** not relied on; manual **`milestones/v1.16-*`** archival (same pattern as **v1.12**–**v1.15**).
- **Git (since `v1.15` tag):** 1 commit; **13** files (**487** insertions / **80** deletions in `git diff --shortstat 'v1.15^{}'..HEAD` at close).

### Tech debt carried forward

- **SEED-002** — remaining **`log_safe/3`** clusters (e.g. **043**, **048–049**, OAuth phase **45**).
- **AUD-04-022** — **`log_safe`** invalid enrollment path unchanged (**EX-44-02**).

**Archive:**

- [v1.16 Roadmap](milestones/v1.16-ROADMAP.md)
- [v1.16 Requirements](milestones/v1.16-REQUIREMENTS.md)

---

## v1.15 Account + API C-1 planning truth (Shipped: 2026-04-24)

**Scope:** 1 phase (**78**), library tests + planning truth (**AUD-14**..**AUD-14-05**).

**What shipped:** **`44-AUD-04-INVENTORY.md`** rows **035–042** and **047** aligned to **`Multi` + `log_multi_safe`** in **`lib/sigra/account.ex`** and **`lib/sigra/api_token.ex`**; **`09-VERIFICATION.md`** C-1 **T1**/**T2** honesty for those rows; **`09-03-SUMMARY.md`** bounded-batch note for **phase 78** / **AUD-14**; **`CHANGELOG.md` [Unreleased]** trace bullet; **`test/sigra/account_audit_atomicity_test.exs`** **`change_password`** success + CHECK-guard rollback.

### Key accomplishments

1. **AUD-14-01 / AUD-14-02** — Inventory rows match code for **Account** paths and **`APIToken.revoke/2`**, preserving **EX-44-05** and **EX-44-01** for **044–046** at **v1.15** close (**044–046** advanced in **v1.16** / **phase 79**).
2. **AUD-14-03** — **09-VERIFICATION** Phase **44** table carries defensible **T1**/**T2** labels for **035–042**, **043**, **044–046**, **047**, **048–049**.
3. **AUD-14-04 / AUD-14-05** — Summary + changelog trace; Postgres-backed atomicity tests for **`change_password`**.

### Stats

- **Requirements:** 5/5 **Validated** in archived [`milestones/v1.15-REQUIREMENTS.md`](milestones/v1.15-REQUIREMENTS.md).
- **Timeline:** **2026-04-24**; **`/gsd-complete-milestone`** same day — live **`REQUIREMENTS.md`** removed.
- **Milestone audit:** not filed (optional); pre-close **`audit-open`**: all artifact types clear (2026-04-24).
- **`gsd-sdk query milestone.complete`:** failed (`version required for phases archive`); archival manual (same pattern as **v1.12**–**v1.14**).
- **Git (since `v1.14` tag):** ~4 commits; **13** files (**282** insertions / **72** deletions in `git diff --shortstat v1.14..HEAD` at close).

### Tech debt carried forward

- **SEED-002** — remaining **`log_safe/3`** clusters per **44** / phase **45** inventory; backlog-triggered.
- **AUD-04-022** — **`log_safe`** invalid enrollment path unchanged (**EX-44-02**).

**Archive:**

- [v1.15 Roadmap](milestones/v1.15-ROADMAP.md)
- [v1.15 Requirements](milestones/v1.15-REQUIREMENTS.md)

---

## v1.20 GA Launch (SEED closure + public release) (Shipped: 2026-04-28)

**Scope:** 6 phases (**85–90**), 14 on-disk plans. (Phase 90 waived).

**What shipped:** **AUD-21** — OAuth audit atomicity closure, converting remaining `log_safe/3` clusters in Phase 45 T2 to atomic `Repo.transaction/1` + `Ecto.Multi`. **GAUAT-01..09** — Fully automated E2E harnesses for email visual QA, OAuth real-credential cycles, MFA backup-code rotation, and getting-started proof, resulting in SEED-001 closure. **LAUNCH-01..07** — Hex v1.20.0 publish, README promotion, and CHANGELOG alignment.

### Key accomplishments

1. **AUD-21 closure** — Phase 9 C-1 caveat officially downgraded to PASS.
2. **GAUAT zero-human proof** — Replaced all manual SEED-001 testing requirements with deterministic CI automation (Playwright + Premailex).
3. **v1.20.0 Public Launch** — Reached the "use this in production" inflexion point.

### Stats

- **Requirements:** 21/21 requirements satisfied/waived.
- **Milestone audit:** **passed** ([`milestones/v1.20-MILESTONE-AUDIT.md`](milestones/v1.20-MILESTONE-AUDIT.md)).
- **Timeline:** 2026-04-25 → 2026-04-28.

### Tech debt carried forward

- Lockspire glue package deferred.
- Week-one launch-feedback follow-ups deferred to patch milestone.

**Archive:**

- [v1.20 Roadmap](milestones/v1.20-ROADMAP.md)
- [v1.20 Requirements](milestones/v1.20-REQUIREMENTS.md)
- [v1.20 Milestone Audit](milestones/v1.20-MILESTONE-AUDIT.md)

---

## v1.21 B2B-ready & production-honest (Shipped: 2026-05-06)

**Scope:** 6 phases (**91–96**), 33 on-disk plan summaries (across 26 PLAN.md files; some phases inline-summarized).

**What shipped:** First milestone after v1.20 public launch. Three legs converged. **Leg 1 — B2B trust** (Phases **91**, **92**, **93**) — `Sigra.Plug.RequireOrgMfa` + `enforce_mfa_for_members` + admin LiveView toggle + atomic `organization.mfa_policy_change` audit row (**B2B-01**); `Sigra.Authz` `can?/3` behaviour + nullable `role` on `OrganizationMembership` + scope-struct `:role` propagation + role-based-access-control recipe (zero opinionated roles in `lib/sigra/`) (**B2B-02**); org-scoped service-account tokens via `client_credentials` grant on existing JWT path + `current_scope.actor_type: :service_account` discriminator + 5 SA-mutation rollback proofs (**B2B-03**, re-verified 22/22 after gap-closure plans 06–10 + critical fixes in commit `bf5a8a8`). **Leg 2 — Production hardening** (Phases **94**, **95**) — `mix sigra.install` refuses non-Postgres adapter at pre-flight + removed MySQL/SQLite placeholder branches + aligned `mix.exs` description / README / getting-started narrative; environmental Oban-test caveat closed in 2026-05-06 audit (**HARD-01**); `Sigra.OptionalDeps` SOT + raise-on-missing for Oban/Bcrypt/EQRCode + `mix sigra.doctor` per-feature dep matrix + 3 dep-off CI lanes (**HARD-02**, only v1.21 phase with `nyquist_compliant: true`). **Leg 3 — OAuth + API polish** (Phase **96**) — per-provider OAuth refresh dispatch for GitHub/Apple/Facebook/Generic via Assent + atomic `oauth.token_refreshed` audit (**HARD-03**); single-pass `Sigra.Plug.RateLimit` emitting `X-RateLimit-Limit/Remaining/Reset` + `Retry-After` from Hammer state, wired into generated host's `:auth_rate_limit` pipeline (**API-01**) — 122 passing tests across 4 evidence sections.

### Key accomplishments

1. **Org-level MFA enforcement** — Atomic policy-change audit + plug + LiveView gate; full library suite green (33 doctests, 3 properties, 2214 tests, 0 failures).
2. **RBAC seams without opinions** — `Sigra.Authz` ships as behaviour-only; library has zero `:owner / :admin / :member` constants; recipe is the only place those names appear, illustratively.
3. **M2M service-account tokens** — `client_credentials` grant on existing JWT path; scope-struct `actor_type` discriminator; SA short-circuits user-membership and org-MFA checks; 5/5 mutations co-fated with audit (D-AUD-08).
4. **Honest Postgres-only narrative** — Aligned the documented adapter support to what CI actually exercises and what migrations actually implement.
5. **Optional-dep boot validation** — `mix sigra.doctor` reports per-feature status; missing optional deps raise tagged errors at first use instead of compiling to silent `nil`; CI matrix toggles each off.
6. **OAuth refresh dispatch + rate-limit headers** — Closed the `lib/sigra/oauth.ex:174` "not yet implemented" warning across 4 providers with atomic audit; clients on rate-limited paths get standards-compliant headers for backoff.

### Stats

- **Requirements:** 7/7 requirements satisfied (B2B-01, B2B-02, B2B-03, HARD-01, HARD-02, HARD-03, API-01).
- **Milestone audit:** **tech_debt → reconciled** ([`milestones/v1.21-MILESTONE-AUDIT.md`](milestones/v1.21-MILESTONE-AUDIT.md)). Substantive 7/7 with passing test evidence; bookkeeping reconciled 2026-05-06.
- **Timeline:** 2026-04-28 → 2026-05-06 (8 days).
- **Cross-phase wires verified:** B2B-02 `:actor_type` reservation → B2B-03 `:service_account` population; B2B-02 host-supplied `:roles` → B2B-03 SA short-circuit; HARD-01 Postgres-only → HARD-02 `mix sigra.doctor`; HARD-03 OAuth refresh → API-01 rate-limit headers.

### Known deferred items at close (non-blocking)

- 2 install-smoke pending todos from 2026-04-30: JOSE.JWT.peek_payload/1 undefined warning + transient Postgres `too_many_connections` during install smoke (both surfaced during Phase 94 work).
- `DEF-92-02-01` — InvitationAcceptLive audit-Multi-step name collision (pre-existing bug from commit `5e6c026`, predates Phase 92; recommended landing point not yet assigned).
- Nyquist VALIDATION.md gaps — only Phase 95 has `nyquist_compliant: true`; 91/92/93 have draft VALIDATION.md (`nyquist_compliant: false`); 94/96 missing entirely. Optional retroactive fill via `/gsd-validate-phase`.

### Tech debt carried forward

- Webhooks (`WH-01..03`) — deferred to v1.22 as its own design-first milestone (event schema, signed delivery, retry/dead-letter, host UX).
- Tier-3 polish carried in Future Requirements: Session UX (`SESS-01..03`), Email overrides + i18n + bounce (`EMAIL-01..03`), Passkey multi-authenticator + recovery (`PK-01..03`), DataExport depth (`DATA-01..03`).
- `sigra_lockspire` glue package per **ADR 001** — still awaiting companion-app trigger.

**Archive:**

- [v1.21 Roadmap](milestones/v1.21-ROADMAP.md)
- [v1.21 Requirements](milestones/v1.21-REQUIREMENTS.md)
- [v1.21 Milestone Audit](milestones/v1.21-MILESTONE-AUDIT.md)

---

## v1.22 Webhooks / outbound event pipeline (Shipped: 2026-05-06)

**Scope:** 6 phases (**97–102**), 20 on-disk plans.

**What shipped:** Sigra now emits real outbound auth and identity webhooks as a first-party product surface. **Phase 97** established the event contract, durable subscription registry, stable payload envelope, and HMAC signing contract. **Phase 98** added persisted attempts, bounded retries, and dead-letter state so delivery reliability no longer depends on raw Oban semantics. **Phase 99** exposed the capability through generated admin LiveViews, routes, and adopter-facing guidance. After the first milestone audit found end-to-end gaps, **Phase 100** restored the production enqueue handoff from persisted delivery rows into the async worker path, **Phase 101** corrected operator-state query truth for retrying and dead-lettered views, and **Phase 102** proved the generated-host flow end to end while reconciling roadmap, requirements, state, and verification artifacts.

### Key accomplishments

1. **Stable webhook contract** — durable subscription registry, canonical event catalog, public payload serializers, and documented HMAC verification contract for Sigra-owned auth and identity events.
2. **Reliable delivery pipeline** — persisted summary rows, append-only attempt history, bounded retries, and durable dead-letter state.
3. **Generated-host operator UX** — admin LiveViews for subscription management, delivery history, failure inspection, and secret rotation.
4. **Production handoff repaired** — persisted delivery rows now enqueue the first worker job automatically from the mutation path instead of stalling before async dispatch.
5. **Operator truth restored** — retrying and dead-lettered views now match persisted delivery state before pagination.
6. **Adopter proof closed** — generated-host evidence correlates receiver-side verification with admin-visible delivery history and reconciled planning artifacts.

### Stats

- **Requirements:** 3/3 requirements satisfied (`WH-01..03`).
- **Milestone audit:** historical `gaps_found` audit preserved and superseded by [`102-VERIFICATION.md`](phases/102-generated-host-proof-and-planning-reconciliation/102-VERIFICATION.md) after Phases 100–102 closed the listed gaps.
- **Pre-close `audit-open`:** all artifact types clear on 2026-05-07 after resolving quick-task metadata drift and the two install-smoke todos.
- **Git (milestone range):** first milestone commit `6b8ef36` on 2026-05-06; current diff vs that start point is `43` files changed, `5833` insertions, `32` deletions.

### Tech debt carried forward

- Webhook follow-ons remain future work only: replay support, safer secret-rotation windows, and tighter outbound egress controls (`WH-04..06`).
- Tier-3 polish stays deferred: session UX completeness, email overrides + i18n + bounce handling, passkey multi-authenticator + recovery, and DataExport depth.
- `sigra_lockspire` glue package per **ADR 001** remains trigger-based.
- Nyquist VALIDATION.md coverage remains thin for earlier B2B phases; not part of the webhook milestone contract.

**Archive:**

- [v1.22 Roadmap](milestones/v1.22-ROADMAP.md)
- [v1.22 Requirements](milestones/v1.22-REQUIREMENTS.md)
- [v1.22 Milestone Audit](milestones/v1.22-MILESTONE-AUDIT.md)

---

## v1.23 Webhook operator trust & controls (Shipped: 2026-05-08)

**Scope:** 5 phases (**103–107**), 16 on-disk plans.

**What shipped:** v1.23 closes the three operational trust gaps left after the outbound webhook pipeline launch. **Phase 103** replaced one-shot signing-secret rotation with a dual-slot lifecycle, overlap-window signatures, truthful admin controls, and generated-host proof (**WH-04**). **Phase 104** implemented replay as a new delivery lineage with durable parent/root pointers, admin recovery actions, LiveView lineage truth, and generated-host proof; **Phase 106** then turned that evidence into authoritative milestone verification via `104-VERIFICATION.md` (**WH-05**). **Phase 105** implemented enforceable endpoint policy, generated-host policy seams, and deployment guidance; **Phase 107** finished the blocked-policy admin truth, denied-path browser proof, and repaired-form `105-VERIFICATION.md` / `105-VALIDATION.md` closeout (**WH-06**).

### Key accomplishments

1. **Overlap-safe secret rotation** — webhook subscriptions can carry current and next secrets through a bounded overlap window without delivery loss or replay-contract drift.
2. **Replay as truthful recovery** — operators can replay dead-lettered deliveries as fresh child rows with new `delivery_id` values while preserving the original failed history and attempt ledger.
3. **Enforceable outbound policy** — Sigra can deny disallowed webhook destinations locally before egress and preserve canonical `policy_reason` / `policy_detail` truth across worker, admin, and proof surfaces.
4. **Generated-host evidence is now adopter-grade** — rotation lifecycle, replay recovery, and blocked-policy operator inspection all have durable `.planning/uat-evidence/v1.23/*` bundles.
5. **Milestone audit closed cleanly** — `WH-04..06` are all satisfied, `104-VERIFICATION.md` and `105-VERIFICATION.md` exist, and the live v1.23 audit now passes.

### Stats

- **Requirements:** 3/3 requirements satisfied (`WH-04`, `WH-05`, `WH-06`).
- **Milestone audit:** passed at close ([`milestones/v1.23-MILESTONE-AUDIT.md`](milestones/v1.23-MILESTONE-AUDIT.md)).
- **Pre-close `audit-open`:** all artifact types clear (2026-05-08).
- **Timeline:** 2026-05-07 → 2026-05-08.
- **Worktree delta from milestone start commit `200e131`:** 63 tracked files changed, 6131 insertions, 557 deletions.

### Known deferred items at close

- `REL-01` release-cut work is intentionally deferred to the next milestone now that webhook operator trust is closed honestly.
- Tier-3 follow-ons remain future work only: session UX, email overrides and i18n, passkey polish, and data-export depth.
- `sigra_lockspire` glue package per **ADR 001** remains trigger-based and out of scope for this milestone.

### Technical debt carried forward

- The repository was still on a dirty worktree at milestone close, so the planning archive is complete but the git closeout commit and release tag must be cut only after the shipped code and docs land in clean commits.

**Archive:**

- [v1.23 Roadmap](milestones/v1.23-ROADMAP.md)
- [v1.23 Requirements](milestones/v1.23-REQUIREMENTS.md)
- [v1.23 Milestone Audit](milestones/v1.23-MILESTONE-AUDIT.md)

---

## v1.24 Session Control Plane (Shipped: 2026-05-08)

**Scope:** 3 phases (**108–110**), 9 on-disk plans.

**What shipped:** v1.24 turned Sigra's session and audit substrate into a coherent account-security control plane. **Phase 108** shipped preserve-current revoke semantics, truthful current-session labeling, and aligned user/admin/docs behavior for session truth (**SESS-02**, first `SESS-04/05` slice). **Phase 109** shipped the library-owned recent-security-activity seam plus explicit logout/MFA activity truth across generated-host, admin, and docs surfaces (**SESS-03**, remaining `SESS-04/05`). **Phase 110** converted the implementation summary chain into authoritative `108-VERIFICATION.md` and `109-VERIFICATION.md` artifacts, then reconciled the active milestone truth across planning files and the live audit.

### Key accomplishments

1. **Preserve-current revoke is now first-class** — users can revoke sibling sessions without losing the current device, and the operation fails closed if the preserved session cannot be proven.
2. **Current-session truth is authoritative** — user and admin surfaces derive the current session from persisted/session-token truth rather than LiveView heuristics or raw-token comparisons.
3. **Recent security activity is now Sigra-owned** — sign-in, suspicious-login, logout, revoke, and MFA verification render through a canonical library seam over persisted audit rows.
4. **Thin-host boundaries held** — generated hosts delegate session-control and activity logic to Sigra-owned seams instead of reimplementing business rules.
5. **Milestone proof is repaired and archive-ready** — `108-VERIFICATION.md`, `109-VERIFICATION.md`, and `v1.24-MILESTONE-AUDIT.md` now provide a coherent authoritative closeout surface.

### Stats

- **Requirements:** 4/4 requirements satisfied (`SESS-02`, `SESS-03`, `SESS-04`, `SESS-05`).
- **Milestone audit:** passed at close ([`milestones/v1.24-MILESTONE-AUDIT.md`](milestones/v1.24-MILESTONE-AUDIT.md)).
- **Pre-close `audit-open`:** all artifact types clear (2026-05-08).
- **Timeline:** 2026-05-08.
- **Scoped worktree delta at close:** 17 files changed, 1355 insertions, 243 deletions across the tracked session-control implementation and planning surfaces.

### Known deferred items at close

- `EMAIL-RAILS` is now the default next milestone candidate; it was intentionally not pulled into the v1.24 scope.
- `PK-LIFECYCLE` and `DATA-LIFECYCLE` remain ranked follow-ons, not hidden v1.24 gaps.
- Historical Nyquist coverage thin spots from older milestones remain non-blocking carried debt, not session-control misses.

### Technical debt carried forward

- The repository is still on a dirty worktree at milestone close. The planning archive can be committed selectively, but a release-accurate `v1.24` git tag must wait until the shipped implementation and proof changes are committed cleanly.

**Archive:**

- [v1.24 Roadmap](milestones/v1.24-ROADMAP.md)
- [v1.24 Requirements](milestones/v1.24-REQUIREMENTS.md)
- [v1.24 Milestone Audit](milestones/v1.24-MILESTONE-AUDIT.md)

---
