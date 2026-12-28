---
id: SEED-261228-kkw
status: dormant
planted: 2026-12-28
planted_during: v1.54 / phase 278
trigger_when: "when planning milestone v1.55, or when any work touches the admin catalog, the admin glossary, or the Playwright/CI baseline lanes"
scope: milestone (four phases)
---

# SEED-261228-kkw: v1.55 — UI truth and language ratchets

## Why This Matters

A five-lens survey (feedback archaeology across 71 memories and every planning
note; mailglass / threadline / playstead / fablebook comparison; a catalog
inventory; a language/JTBD enforcement design; a CI economics measurement)
converged on one finding:

**Sigra is not short of verification. It is short of verification that can fail
on the merge path.**

- 84 design baselines exist, CI-native — but `SIGRA_PNG_COMPARE_SKIP=1` on every
  PR, push and schedule, so pixels compare only on dispatch and in the recapture
  jobs. That is why nine stale boards survived six months, one with Storybook
  chrome physically overlaying the specimen.
- 62 Storybook stories exist, 40 URL-asserted — and the Storybook review suite
  has **zero** CI wiring (`rg storybook .github/workflows/` → 0 hits). It is the
  artifact `AGENTS.md` names as the milestone-end review surface.
- 49 plain banned terms exist in the glossary — **19 are enforced**. The
  `Banned synonyms` column is never parsed.
- 176 gallery render cells demonstrate component states — while 7 of 8 real
  screens have no loading state, and **0 of 8** have a refusal state. The
  catalog is more complete than the product.
- The copy ratchet's scope stops at `lib/sigra/admin/**` and
  `priv/templates/sigra.install/**`. Every Storybook fixture string is unguarded.
- `fix-queue-build.mjs` reserves `fix_class: "copy"` with `auto_eligible: true`
  and **no finding class maps to it**. The auto-cleanup harness exists, with a
  copy slot waiting to be filled.

## The Meta-Pattern — "proxy-pass"

Every recurring mistake in this project has one shape: **a cheap, visible signal
is accepted as proof of an expensive, invisible fact, and because the proxy is
green the substitution never surfaces.**

| Layer | Proxy accepted | Fact required | Receipt |
|---|---|---|---|
| Shell | exit code of `… \| tail` | the checker's exit code | two false "formatting is clean" claims in one session; a failed CI run reported exit 0 in this very session |
| CI | the *run's* conclusion | the *job's* conclusion | two runs "proved" a lane that never executed |
| CI | `skipped` counts as pass | the lane ran with non-zero count | generated-host parity verified on no PR |
| Phase | plan has a SUMMARY | the acceptance ran | v1.50: 157/164 plans terminal, 2/8 phases verified |
| Ledger | code *reads* as Tier-2 | the spec *ran* | ~15 hidden Playwright failures |
| Fixture | golden tree has no `_test.exs` | a generated app has none | two blocking halts |
| Baseline | the PNG is committed | the PNG matches *this* source | nine six-month-old boards |
| Gallery | 176 render cells exist | the real screen has the state | 7 of 8 screens, no loading state |
| Glossary | the row says `Enforcement` | something enforces it | 30 of 49 banned terms unenforced |
| Memory | "PR p50 is 27 min" | today's measurement | quoted forward for five months; it is 7.5 min |

The compounding failure is the one v1.47 named: **a rewritten guard hides a
regression better than no guard at all.** Once a proxy exists, the next agent
adapts the proxy instead of failing against it, and a downstream record inherits
the error silently.

During the survey itself, two independent lenses quoted the stale 27-minute CI
figure — the pattern reproducing itself inside the analysis of the pattern.

The inverse is the repo's own stated thesis: *operator truth — UIs and
diagnostics don't lie about state.* Every footgun is that thesis inverted at one
more layer.

## When to Surface

**Trigger:** planning milestone v1.55, or any work touching the admin catalog,
the admin glossary, or the Playwright/CI baseline lanes.

## Settled Decisions (all explicitly accepted by the owner, 2026-12-28)

1. **Catalog authority — declared division of labour.** PhoenixStorybook
   (`/storybook`: 62 stories, real screens + flows) owns screens and flows. The
   design gallery (`/admin/_design`: 1,779-line hand-written `render/1`, 28
   boards, 176 render cells) owns component/board render cells and the PNG/a11y
   matrix. Add a check that neither can diverge silently.
2. **Scope:** admin LiveViews + installer-generated admin templates. The
   Tasklane demo app in `test/example` is deliberately EXCLUDED (different
   `vt-*` brand).
3. **"JTBD user-flow issues":** flows now (7 rubric flows, reverse link +
   step→screen resolution). Jobs deferred — no machine-readable job inventory
   exists.
4. **Glossary self-contradiction:** narrow the `revoke` ban to sessions, keys
   and invitations; name impersonation the documented exception for
   "end"/"ended".
5. **Unenforced banned terms:** 10 enforced mechanically, 20 waived with written
   reasons. The skip list IS the enforcement record.
6. **`refused` state:** no in-page refused state. Explicit checked waiver in the
   design contract; the rubric's `flow-org-admin` `boundary` step gets rewritten.
7. **Auto-fix channel:** activate the reserved `fix_class: "copy"`. The applier
   must refuse any replacement string not present in the parsed canonical set.
   Hard rail: refuse any path under `priv/templates/sigra.install/core/` for
   error copy — the enumeration boundary is security-sensitive, and an agent
   "improving specificity" there is a security regression.
8. **Location:** new milestone v1.55. Phase 278 closes first.
9. **Catalog shaping:** catalog entries become DATA so they can later be emitted
   into an adopter's host (Fablebook INST-07 says dogfood in sigra).
10. **Milestone shape — four phases, ordered by cheapness:**
    1. **Language ratchet** (zero CI cost): `GlossaryTerms.parse/1`,
       reverse-direction ratchet, voice rules 1–4, `end` resolution, 20 reasoned
       waivers, `value_suffix` blind-spot fix.
    2. **State and flows** (zero CI cost): screen-state matrix over the 19
       tier-1 fixtures, `@jtbd` both directions, step→screen resolution, refused
       waiver.
    3. **Catalog and CI:** manifest + divergence check, Storybook CI seam, pixel
       gate + recapture label, board-spec extraction, CI efficiency.
    4. **Structure and auto-fix:** rendered-DOM structure probes, copy channel +
       canonical-set guard.
11. **Catalog manifest:** `test/fixtures/catalog/manifest.json`; two assertions —
    existence both ways, and declared owner matches which catalog actually
    renders it.
12. **Pixel gate:** enable full compare on PR **plus** a label-triggered
    recapture-to-PR-branch.
13. **Storybook CI:** its own sixth matrix seam — `SIGRA_STORYBOOK=1` is
    compile-time, so folding into an existing seam forces a recompile.
14. **Canonical-set guard:** Elixir emits `test/fixtures/brand/canonical-set.json`
    from `GlossaryTerms.parse/1`; a test asserts it equals a fresh parse;
    `fix-apply.mjs` reads it. One tested parser, no JS reimplementation.

## Verified Facts (measured, 2026-12-28)

- 38 canonical rows; **49 plain banned terms**; **19 enforced** (17 distinct);
  **30 unenforced**; **10 DETERMINISTIC / 20 CONTEXTUAL**.
- The earlier "24 enforced / 25 unenforced" count was wrong: six terms are
  listed in `brand/brand.json` `avoid` cells but filtered out of enforcement by
  `copy_scan.ex:655` and `@generic_avoid` (`copy_scan.ex:138`). Reading "listed
  in brand.json" as "enforced" is proxy-pass in miniature.
- **Live violation:** `lib/sigra/admin/live/user_show_live.ex:69` renders
  `<dt>Last seen</dt>`. The glossary bans "last seen" in favour of "last
  activity"; nothing enforces it.
- **Scanner blind spot:** `@copy_attrs` (`copy_scan.ex:82-84`) omits
  `value_suffix`, so `users_index_live.ex:168`'s `value_suffix="pending
  deletion"` is invisible to both enforcement mechanisms and absent from the
  copy inventory.
- Canonical/banned collisions beyond `end`: `delete`, `remove`, `suspend`,
  `cancel` (qualified).
- Storybook review suite: zero CI wiring. 4 of 8 admin screens have no story;
  1 of 8 has a loading state; 0 of 8 have a refusal state.

## CI Findings Not Yet Fixed

Already fixed in quick task `261228-l8j` — do NOT re-file: `verify_only`
dispatch input; `fast_checks` runs every guard with `!cancelled()`; recapture
declares its delta in-commit with `--require-all`.

- **F2** `library_tests_shard` timeout 20m → 8m. Measured 1040s (87% of timeout)
  on run 52372037762; a healthy run measures ~97s. Converts a 17-minute silent
  stall into an 8-minute fast failure.
- **F3** Gate the browser fan-out on `fast_checks`. It has
  `needs: release_ref_guard` and nothing needs it. On a red-cheap-check run the
  five browser seams burned 1,366s anyway.
- **F4** Fail fast inside `generated_admin_playwright_smoke`. The admin failure
  annotated at ~226s, then the job ran the full 589s public-auth matrix and was
  cancelled at 958s — 12.2 runner-minutes after the answer was known.
- **F5** `admin_eval_render` is 1046s (17.4 min), runs on
  push/schedule/dispatch, and is **not** in `ci-gate.needs`. Either gate it or
  move it to nightly.
- **F6** `install_matrix` × 4 = 448s for flag combinations; consolidating into
  one job with a loop saves ~270s **if** all four still distinguish anything
  (needs a check, not a guess).

Guardrails for the CI work:
- Do NOT add path-filtered seam selection: `ci-gate` counts `skipped` as pass
  and `honest-skip-verdict.sh` exists because a rotted skip once reported green.
- Do NOT raise Playwright workers globally: `playwright.config.ts:70-71` sets
  `workers: 1, fullyParallel: false` because lanes share a runner-local DB. Only
  the design gallery is verifiably parallel-safe. Scale specimen count on the
  `--workers` axis, not the matrix axis — boot is fixed per shard and is the
  largest single line item (5 seams × ~90s = 450s = 18.6% of runner-seconds).

## What Not To Build (declined, with reasons)

- **An LLM UI critic loop.** Threadline built one — golden oracle, forward-only
  gate, `critic-scores/`, generated `CRITIQUE.md` with instability bands — and
  retired it in v1.47. Mailglass's METHODOLOGY: *"Do not start with a coverage
  manifest or state grid, hash-bound screenshots, a width-by-theme matrix, a
  second gallery or an LLM scorer."*
- **Verification that outgrows the product.** Mailglass: *"A second consecutive
  plan that changes only verification code or evidence stops the work."*
- **Pixel baselines as the primary oracle.** Playstead: *"A golden hash proves
  'unchanged', not 'right'."*
- **Rebuilding `CopyScan`** (1,443 lines, planted controls, deliberately
  hand-parsed because installer templates are EEx-carrying `.ex`). Extend it.
- **Adding Sourceror or Floki** — neither is a dependency and neither helps.
- **Scanning the 28 `editorial` glossary rows mechanically.** A regex cannot
  distinguish "remove a member" from "delete a user" without knowing the
  surface's scope.

## Breadcrumbs

- `test/support/brand/copy_scan.ex` — the extractor to extend (`@copy_attrs` at
  82-84, `@generic_avoid` at 138, filters at 655)
- `test/sigra/admin/glossary_test.exs` — banned-term scan over 11 hardcoded files
- `test/sigra/admin/glossary_coverage_test.exs` — parses the *Canonical* cells
- `guides/reference/admin-glossary.md` — 38 rows; contradiction at lines 21 and 42
- `guides/reference/admin-persona-jtbd-rubric.md` — 7 flows
- `test/example/test/storybook_flows_contract_test.exs` — existing flow pinning
- `scripts/ci/fix-queue-build.mjs` — reserved `copy` class at lines 86-87, 223
- `scripts/ci/fix-apply.mjs` — the deterministic applier
- `test/example/lib/example_web/live/admin/design_gallery_live.ex` — 1,779 lines
- `test/example/priv/playwright/tests/admin-design.spec.ts` — 1,609 lines
- `.planning/quick/261228-l8j-*` — the CI fixes already landed
- Sibling precedents: `mailglass/mailglass_admin/test/.../copy_contract_test.exs`
  (3-layer copy contract), `playstead/playstead-server/test/.../copy_lint_test.exs`
  (phrase linter + planted controls + shrinking allow-list),
  `fablebook/.planning/references/STORYBOOK-QUALITY-MANUAL.md`,
  `threadline/.planning/conventions/operator-ui-review-checklist.md`

## Notes

Nothing in this seed is on disk as a plan yet. It becomes a milestone only
through `/gsd-new-milestone`. The four phases were ordered by cheapness
deliberately: phases 1–2 are pure ExUnit over text files with zero CI-minute
cost, and they produce the ratchets that make phases 3–4 safe to move quickly.
