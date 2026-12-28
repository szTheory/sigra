---
phase: 278-admin-shell-correctness
verified: 2026-12-28T21:22:50Z
status: passed
score: 30/30 must-haves verified
covered_files: [".github/ci-skip-manifest.tsv",".github/workflows/ci.yml",".planning/phases/278-admin-shell-correctness/278-01-PLAN.md",".planning/phases/278-admin-shell-correctness/278-01-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-02-PLAN.md",".planning/phases/278-admin-shell-correctness/278-02-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-03-PLAN.md",".planning/phases/278-admin-shell-correctness/278-03-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-04-PLAN.md",".planning/phases/278-admin-shell-correctness/278-04-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-05-PLAN.md",".planning/phases/278-admin-shell-correctness/278-05-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-06-PLAN.md",".planning/phases/278-admin-shell-correctness/278-06-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-07-PLAN.md",".planning/phases/278-admin-shell-correctness/278-07-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-08-PLAN.md",".planning/phases/278-admin-shell-correctness/278-08-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-09-PLAN.md",".planning/phases/278-admin-shell-correctness/278-09-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-10-PLAN.md",".planning/phases/278-admin-shell-correctness/278-10-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-11-PLAN.md",".planning/phases/278-admin-shell-correctness/278-11-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-12-PLAN.md",".planning/phases/278-admin-shell-correctness/278-12-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-13-PLAN.md",".planning/phases/278-admin-shell-correctness/278-13-SUMMARY.md","CHANGELOG.md","MAINTAINING.md","guides/reference/admin-design-contract.md","guides/reference/admin-glossary.md","lib/sigra/admin/audit/presenter.ex","lib/sigra/admin/components.ex","lib/sigra/admin/live/audit_user_live.ex","lib/sigra/admin/live/user_sessions_live.ex","lib/sigra/admin/live/user_show_live.ex","lib/sigra/admin/live/users_index_live.ex","lib/sigra/install/features/admin.ex","lib/sigra/install/injector.ex","mix.exs","priv/templates/sigra.install/admin/admin_hooks.js","priv/templates/sigra.install/admin/app_js_admin_hooks_injection.js","priv/templates/sigra.install/admin/components/admin_shell.ex","priv/templates/sigra.install/admin/sigra_admin.css","priv/templates/sigra.install/core/audit_event.ex","priv/templates/sigra.install/core/user_session.ex","scripts/ci/admin-acceptance-smoke.sh","scripts/ci/prohibitions/p21-fast-checks-all-guards-run.test.mjs","scripts/ci/snapshot-canary-guard.sh","scripts/ci/snapshot-canary-guard.test.sh","scripts/ci/tracked-privacy-guard.pl","scripts/ci/tracked-privacy-guard.test.sh","test/example/assets/js/admin_hooks.js","test/example/lib/example_web/components/admin_shell.ex","test/example/lib/example_web/components/demo_bar.ex","test/example/lib/example_web/components/layouts/root.html.heex","test/example/priv/playwright/snapshot-allowlist","test/example/priv/playwright/snapshot-allowlist-design","test/example/priv/playwright/storybook/review.spec.ts","test/example/priv/playwright/tests/admin-design.spec.ts","test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-overview-admin-design-mobile.png","test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-users-list-admin-design-chromium.png","test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-users-list-admin-design-dark.png","test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-users-list-admin-design-mobile.png","test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-mg-2-admin-design-mobile.png","test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-mg-5-admin-design-mobile.png","test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-mg-7-admin-design-mobile.png","test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-notice-link-admin-design-mobile.png","test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-task-card-admin-design-mobile.png","test/example/priv/playwright/tests/admin-generated.spec.ts","test/example/priv/playwright/tests/admin-theme.spec.ts","test/example/priv/static/assets/js/app.js","test/example/priv/static/assets/sigra_admin.css","test/example/test/example_web/admin_shell_test.exs","test/example/test/example_web/catalog_test.exs","test/example/test/example_web/components/demo_bar_test.exs","test/example/test/example_web/live/admin_user_sessions_live_test.exs","test/fixtures/brand/copy-inventory/generated.tsv","test/fixtures/brand/copy-inventory/library.tsv","test/fixtures/install_golden/STDOUT.txt","test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/components/admin_shell.ex","test/fixtures/install_golden/tree/priv/static/assets/sigra_admin.css","test/sigra/admin/components_test.exs","test/sigra/brand/catalog_test.exs","test/sigra/install/asset_parity_test.exs","test/sigra/install/features/admin_hooks_js_test.exs","test/sigra/install/features/admin_js_test.exs","test/sigra/install/features/admin_test.exs","test/sigra/install/features/passkeys_js_test.exs","test/sigra/install/injector_test.exs","test/support/brand/catalog.ex"]
covered_digest: "v5:sha256:7c480eb88b6b1ca3cfa33fca86e2b3d67d716544073bfcd24995c247bfde6a19"
behavior_unverified: 0
overrides_applied: 0
re_verification:
  previous_status: gaps_found
  previous_score: 30/30
  gaps_closed:
    - "The full local and hosted delivery gates pass as required by 278-05 Task 2 and the approved repair plans."
  gaps_remaining: []
  regressions: []
  summary_audit:
    authored_after_initial_reverification: true
    audited_against: "same recorded evidence at 43df51cec (run 52382400305, PR #399, git diffs vs 0c79c574b)"
    corrections: 5
    material_overclaim: none
    note: "Corrected actuals.commits 14->18; local-matrix revision 5b145b251->0e4f8a781; fast_checks 58 guards/step 1 -> 59 steps after Resolve base ref, the design-lane drift guard as the abort point, and 46 skipped steps (not 45); baseline dates 2026-06-30 -> 2026-06-19..2026-06-30; and the design_gallery runtime explanation. See the body note."
---

# Phase 278 Admin Shell Correctness

The goal is working generated-host controls and consistent timestamp and clipboard behavior across admin surfaces. This re-verification was run at `43df51cec6c2e74537cf773f3a39ac8ae255bf8e` on `milestone/v1.54-reconcile-and-proof` (local HEAD was `c9b368875`, which is that commit plus one `.planning/` seed-doc commit — the implementation tree is identical). All 30 observable product truths were re-derived against the current tree. The single prior gap — the full delivery gate — is now closed by executed evidence: hosted run `52382400305` (workflow_dispatch on `43df51cec`, conclusion `success`) passed every required job, including the snapshot-compare lane that actually compares all baselines and the generated-admin suite that previously failed.

## Re-verification evidence (43df51cec)

The prior verdict was `gaps_found` with exactly one open gap. It was re-derived, not flipped by assertion. Each claim below names what the green status actually observed.

| Evidence | What was checked | Result |
|---|---|---|
| Hosted run `52382400305` | `gh run view`: `event=workflow_dispatch`, `head_sha=43df51cec`, `head_branch=milestone/v1.54-reconcile-and-proof`, `conclusion=success`, 2026-12-28T20:47:25Z → 21:05:09Z | 27 jobs success, 4 skipped |
| Job-level conclusions | Read each job, not the run aggregate. `ci-gate`, `Fast checks`, `Library tests shard`, `Example Playwright shard (design_gallery)`, `Generated admin Playwright smoke`, `Admin eval render + probe`, `Install golden + idempotency contract`, `Upgrade smoke`, `Install smoke`, install matrix, example unit/HTTP smoke, dep-off, and the browser shards all `success` | All required lanes green |
| Skipped jobs | The two recapture jobs and `Review admin canaries` skipped because `verify_only=true`; `Notify on red ci-gate` skipped because the gate was green | Skips are by design, not silent passes |
| `design_gallery` actually compared | Step `Run design gallery behavior and snapshots` executed (not the PR-only behavior step). Log shows `SIGRA_PNG_COMPARE_SKIP: 0` and `87 passed` for the `@snapshot` run, then `64 passed, 2 skipped` for the behavior run. The 2 skips are the mobile-only "bottom navigation is Tab reachable" case in the chromium/dark projects | Snapshot compare genuinely ran |
| `Generated admin Playwright smoke` | Full `tests/admin-generated.spec.ts`: 9 passed (incl. "renders on desktop and mobile" and "audit presets expose one effective filter value"), the revoked-admin case skipped in the matrix and re-run separately (`1 passed`), 6 passkeys-on cases passed | The two header checks and the Actor filter check that previously failed now pass |
| `Library tests shard` | `Run contributor CI gate` = `MIX_ENV=test SIGRA_CI_REQUIRED=1 mix ci` — the local gate command — passed on the exact head | The local `mix ci` gate executed green |
| `Example unit smoke` | `mix test --include example_app` from `test/example` passed | The example gate executed green |
| `Admin eval render + probe` | Harness log: `195 passed (10.7m)`, `stale-render-guard: PASS (171 bundle(s) verified at HEAD 43df51cec…)`, `evidence-anchor-check: PASS`, `fix-queue-lint: PASS`, `quality-findings-monotonic: PASS`, `award-guard: PASS`, `settled-findings-lint: PASS`, `admin-eval-harness: PASS — all phases green`. The follow-up fail-gate (`if outcome == failure`) skipped | Harness PASSED on the exact head |
| `Fast checks` | All 59 guard steps ran and passed (the p21 all-guards ratchet held); both snapshot drift guards ran with `--require-all` | No guard silently skipped |
| PR #399 ancestry | `git merge-base --is-ancestor 44c0c6ad4 43df51cec` → yes; PR merged 2026-12-28T20:06:43Z with exactly 9 `admin-design` PNGs and no allowlist/canary file | Nine recaptured baselines are on the verified head |
| Local suite in this session | Not re-executed here (no local Postgres/browser in the verification environment). The exact-head `mix ci` and `mix test --include example_app` were executed by the hosted run above; `278-13-DIAGNOSTIC-RECHECK.json` records an independent local green run at `0e4f8a781` | Stated honestly; not counted as a separate local run |

The three CI-defect fixes are present as ancestors of the verified head: `b3e3dd629` (every `fast_checks` guard runs under `!cancelled()` and is ratcheted by `p21-fast-checks-all-guards-run.test.mjs`), `5c731fefe` (`verify_only` dispatch input; both recapture jobs carry `inputs.verify_only != true`), and `51abb23f6` (recapture declares intended-delta slugs in the same commit; drift guards run `--require-all`).

### Plan 13 SUMMARY audit

`278-13-SUMMARY.md` was authored after the initial re-verification and was audited against the same recorded evidence at `43df51cec`. Five factual errors were corrected: the plan-range commit count (18, not 14), the local-matrix revision (`0e4f8a781`, recorded in `5b145b251`), the `fast_checks` step count and abort point (59 steps after `Resolve base ref`; the earlier run aborted at the design-lane drift guard, step 15, in 74s, skipping 46 steps, not 45), the baseline dates (2026-06-19 to 2026-06-30), and the `design_gallery` runtime explanation (the earlier run completed the full 84-baseline comparison with 78 passed and 9 failed, then exited before the behavior suite). The SUMMARY's opening "delivery gates are green" is accurate for the `verify_only` dispatch lane; the `pull_request` run at the same head (`52382398269`) is red on both snapshot drift guards because it compares against the merge-base with `main` (`8ab038970`), which predates the approved canary and baseline changes. That is the pre-existing branch-vs-main condition, not a plan-13 regression, and must-have 30 remains verified by the approved-baseline comparison (48 PNGs vs `0c79c574b`, canaries unchanged) and the hosted snapshot run.

## Observable truths

The five roadmap criteria come first. The remaining rows cover plan-specific assertions. The generated-host execution and reload assertion repeats the first criterion. The 01 install tuple is covered by the same criterion. The 05 formatter assertion is tracked separately for its screen inventory. Plan 06 rechecks rows 3, 4, 5, 20 and 27. Every row was re-derived against the current tree; the T1 generated-host case and the generated-admin header/Actor-filter cases also carry executed evidence from run `52382400305`.

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | A generated host changes theme and retains it after reload | Verified | The named test in admin-generated.spec.ts:1129 checks mounted hooks, the delegate marker, both rendered themes, persisted preference and reload. It passed in the hosted `Generated admin Playwright smoke` job on 43df51cec. |
| 2 | UTC defaults and Local persists | Verified | TimeSwitch writes localStorage and restores it on mount. admin-theme.spec.ts:525,615 tests fresh context and reload. |
| 3 | All timestamps share a zone-free display and complementary hover | Verified | The connected preview checks every title and UTC display after the patch. |
| 4 | Clipboard receives ISO UTC with Z | Verified | The delegate copies data-copy. The browser test checks actual clipboard contents against the attribute. The fractional instant survives both display modes. |
| 5 | All copyables confirm consistently and previews stay UTC with app theme controls retained | Verified | All live chips and the demo chip use the delegate. The preview remains UTC and ordinary screens retain the theme switch. |
| 6 | Both hook spreads coexist under one key | Verified | Injector merges existing entries. admin_js_test.exs:72 checks the default install. |
| 7 | Reinstallation is idempotent | Verified | Marker check in injector.ex:185 and admin_js_test.exs:57. |
| 8 | Nonstandard JS remains intact with manual instructions | Verified | Injector fallback and admin_js_test.exs:106. |
| 9 | Later passkeys install preserves admin hooks | Verified | admin_js_test.exs:86 and merge_hooks_line in injector.ex:153. |
| 10 | Plan 01 adds only the STDOUT fixture entry | Verified | The entry is present at line 168. The 01 completion commit has no golden tree diff. |
| 11 | A single input supplies ISO attributes and display | Verified | components.ex:788–810 assigns one ISO string to data-copy, data-utc and time datetime. |
| 12 | Nil renders an em dash without metadata | Verified | components_test.exs:954 checks the absence of button, time, title and attributes. |
| 13 | Unsupported inputs raise | Verified | components.ex:1348 and components_test.exs (raise case). |
| 14 | Datetime display uses 24-hour time without inline zones | Verified | utc_render and the client formatter emit the same shape. components_test.exs:828 checks both audit layouts. |
| 15 | Date-only fields remain dates | Verified | users_index_live.ex:712 and organization_live.ex:158 use date-only formatting. |
| 16 | Capture clock scrubs ISO attributes | Verified | example_web/catalog_test.exs:282 covers fractional capture stamps across data-copy, data-utc and datetime and leaves seeded values intact. |
| 17 | UTC/Local radiogroup precedes Theme with roving focus | Verified | The shell renders the "Timestamps" radiogroup (admin_shell.ex:103) before the "Theme" switch (:129); admin-theme.spec.ts:623,675 exercise selection and focus. |
| 18 | Pre-paint preference and bounded suppression | Verified | The shell sets a timestamp-only flag and clears it after 1500 ms. CSS scopes suppression to unformatted Local timestamps. |
| 19 | One client formatter applies on load, LiveView navigation and toggle | Verified | admin_hooks.js:233–290,1396–1409 and the five-screen browser assertions. |
| 20 | Both modes retain complementary titles | Verified | The filtered observer restores the title and marker without repeated writes (admin_hooks.js:218–295). |
| 21 | Missing bundle leaves readable UTC and visible theme | Verified | The fallback is scoped to timestamps. admin-theme.spec.ts:761 blocks the bundle and asserts both outcomes. |
| 22 | Formatter failure retains server text and sets marker | Verified | The element-level catch leaves server text untouched on initial formatting failure; `finally` sets the marker. |
| 23 | One document delegate handles data-copy | Verified | The installed guard prevents duplicate listeners (admin_hooks.js:720). The Node harness exercises repeat loading. |
| 24 | Trimmed payload and empty/missing no-op | Verified | admin_hooks_js_test.exs:13–45 exercises the positive and negative paths. |
| 25 | Success and clipboard failure produce the specified messages | Verified | The delegate handles resolved, rejected, absent and synchronously throwing writes. Browser checks cover the fractional instant and the copy contract. |
| 26 | A second copy replaces the toast | Verified | showToast removes existing toasts (admin_hooks.js:312–320); the browser checks the count. |
| 27 | All existing code chips and the demo chip migrate | Verified | The five live sites use copy_code. The browser exercises keyboard and pointer activation, confirmation and inert missing IP. |
| 28 | Preview forces UTC and hides both switches | Verified | root.html.heex:38, admin_shell.ex:199,229 and the New York browser test with stored Local at review.spec.ts:543. The ordinary shell keeps its controls. |
| 29 | Five timestamp-bearing app screens display all values in 19 characters | Verified | admin-theme.spec.ts:554–611 checks each screen, rejects empty coverage and inspects every timestamp against `^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$`. This app check excludes nested Storybook frames. |
| 30 | CI-only recapture protects canaries and resets both allowlists | Verified | The nine design-gallery baselines were recaptured in amd64 CI (PR #399, `44c0c6ad4`) and independently compared byte-for-byte in the hosted `design_gallery` snapshot run (87 passed). The approved baseline `0c79c574b` now differs from HEAD by 48 PNGs (39 prior + the 9 recaptures). No `board-notice` or `impersonation-banner` canary differs. Both allowlists contain comments only; their diff from `0c79c574b` is header prose, no active slug. See 278-05-RECAPTURE.md for source runs and reviewed samples. |

## Requirements coverage

| Requirement | Plans | Status | Evidence |
|---|---|---|---|
| SHELL-01 | 01, 08, 09 | Satisfied | Installer chain and generated-host theme interaction (executed in hosted generated-admin smoke) |
| SHELL-02 | 03 | Satisfied | UTC default, Local persistence and keyboard interaction |
| SHELL-03 | 02, 03, 06 | Satisfied | Shared display and zone-free text |
| SHELL-04 | 02, 03, 06 | Satisfied | Connected previews retain their complementary title |
| SHELL-05 | 02, 06 | Satisfied | Full ISO precision in all attributes and clipboard in both modes |
| SHELL-06 | 04, 06, 08 | Satisfied | All five live copy targets and the shared toast |
| SHELL-07 | 05, 06, 07 | Satisfied | Preview UTC and app control independence |

All seven roadmap requirements are claimed by at least one plan; no requirement is orphaned. Phase 279 covers catalog and table corrections but has no explicit assignment for these defects.

### Decision Coverage

No trackable decisions in CONTEXT.md (the gate returned "No trackable decisions in CONTEXT.md."). The explicit owner choice of a UTC ISO payload ending in Z remains in force; the shipped `data-copy`/`data-utc`/`datetime` carry the full-precision ISO with Z. The prose decisions (localStorage preference, native `title` complementary zone, one delegated `[data-copy]` handler, fix-the-install for the theme control, UTC catalog previews) are each reflected in the current tree. The installed audit and session schemas use utc_datetime_usec.

### Required artifacts and key links

The artifact helper returned zero parsed entries because the plans combine paths and prose on each line. The link helper found a literal selector and missed generated paths, component calls and runtime selectors. Direct inspection resolved the following links.

| Plan | Artifacts and wiring | Result |
|---|---|---|
| 01 | features/admin.ex:63,78,188 supplies the hook file and injection. injector.ex:184,658 applies the anchor, imports the side-effect snippet and merges the hooks object. The installed hook exports ThemeSwitch. Both installer test files and the ci.install_golden alias are present. | Wired |
| 02 | components.ex supplies timestamp/1 to audit rows, users index, user detail and sessions. Shells provide the copy hint. The catalog scrub and component tests consume the emitted shape. | Wired |
| 03 | The template, example and served bundle carry TimeSwitch, the formatter and storage key. The explicit hooks map registers TimeSwitch. Both shell copies and the golden shell reference it. Both stylesheet copies match the template byte for byte. | Wired |
| 04 | The three hook copies use the guarded delegate. Audit code and demo email carry data-copy. The compatibility export remains for adopters. The served explicit map omits the obsolete registration. | Wired |
| 05 | The preview root sets UTC, shell gates both controls, review.spec.ts reads the frame, and the smoke script selects admin-generated.spec.ts. The example app spec checks formatting. The allowlists are reset. | Wired |

### Data flow

Audit event inserted_at reaches the presenter and both audit rows. Session last_active_at and user activity reach the timestamp helper. The UTC ISO string feeds data-copy, data-utc and time datetime. The client reads the ISO value and preference, writes display text and complementary title, and leaves the copy payload independent of mode. The display is intentionally second-resolution. The ISO string retains the original fractional precision.

The audit row ID and action and demo persona email reach the delegate through their attributes. All five ID and IP call sites use copy_code. A missing session IP remains plain text without a data-copy attribute.

### Behavioral spot-checks

Plan 07 passed the current privacy scan, scanner controls and all 69 catalog tests. The 65 example tests and 116 focused library tests passed after the approved redaction. The prior focused runs are recorded in 278-06-EVIDENCE.json; the independent local green run is recorded in 278-13-DIAGNOSTIC-RECHECK.json.

This re-verification did not start any local services. Instead, the exact-head gates were executed by hosted run `52382400305` (see the re-verification evidence table). No local suite was run in this environment; that is stated rather than counted.

| Check | Result |
|---|---|
| Root gate `mix ci` | Executed on 43df51cec in `Library tests shard` — green |
| Example gate `mix test --include example_app` | Executed on 43df51cec in `Example unit smoke` — green |
| Chromium timestamps and clipboard | Executed in hosted browser shards — green |
| Storybook / design gallery snapshots | Executed in `design_gallery` with `SIGRA_PNG_COMPARE_SKIP=0` — 87 passed |
| Generated host | Executed in `Generated admin Playwright smoke` — 9 + 1 + 6 passed, the previous header/Actor-filter failures cleared |
| Admin eval render + probe | Executed on 43df51cec — harness PASS, stale-render guard PASS at HEAD 43df51cec |

### Probe execution

No phase-specific shell probe was declared. The previous direct fractional rendering and attribute removal probes are now covered by committed regression tests.

### Test quality audit

The installer tests inspect generated files and hook spreads. The browser tests assert rendered state and persisted preferences, actual clipboard values and confirmations. The preview derives the expected UTC and Local text independently from each instant. There is no sole disabled requirement test or circular expected-value fixture. The two hosted design-gallery skips are the mobile-only bottom-navigation case in the chromium/dark projects, not a requirement's only test. The previously missing preview title and live chip assertions are present. The unrelated revoked-admin case is skipped in the generated-admin matrix by design and re-run separately as `1 passed`.

### Anti-patterns and delivery gates

No unreferenced TBD, FIXME or XXX marker was found in the inspected implementation and test surfaces. The compatibility hook invokes the guarded delegate and has no dead explicit registration. The per-element exception branch has no dedicated throwing formatter control (a residual test-coverage note, not a goal failure). The blocked-bundle test exercises a different failure mode.

The delivery gate that was open at the prior verdict is now closed by executed evidence on the exact head:

- Design gallery: the nine amd64 recaptures (PR #399) are on the head; the hosted `design_gallery` snapshot run compared all 84 baselines and passed (`87 passed`, `SIGRA_PNG_COMPARE_SKIP=0`). No canary or allowlist delta.
- Generated admin: the two header checks (literal Admin text) and the collapsed-Actor-filter check that failed at `51667023552` now pass in the full generated-admin suite.
- Library / installer: the prior hosted installer stall did not recur; `Install golden + idempotency contract`, `Install smoke`, `Install matrix` and `Upgrade smoke` all passed.
- Fast checks: every guard ran under `!cancelled()` and passed, including the p21 ratchet and the `--require-all` drift guards.

### Approved delivery repairs

The 30 verified product truths cover the roadmap and Plans 01 through 06. Plans 07 through 13 defined the delivery repairs and are now satisfied by the exact-head hosted run; `278-13-EVIDENCE.json` remains the historical evidence at its recorded revision, and this report records the fresh measured outcome at `43df51cec`.

| Plan | Outcome |
|---|---|
| 278-07 | Privacy scan, planted controls and catalog tests green. |
| 278-08 | Installer ownership/scope, inventory, vocabulary, banned-term, frozen-surface and CSS contracts green. |
| 278-09 | Historical proof, filter submission, asset parity, passkey opt-outs and golden fixtures green. |
| 278-10 | Full generated-admin suite green on a fresh host; independent public-auth green. |
| 278-11 | Journey, coherence, theme and operations browser shards green. |
| 278-12 | Evaluator journey and gallery checks green without unapproved image changes (the nine recaptures are the approved, reviewed delta). |
| 278-13 | Every failed case reconciled against the local gates and required hosted jobs on the tested revision; measured results recorded here. |

### Human verification

N/A — the delivery is proven programmatically. The exact-head hosted run executed the local gates, the browser lanes, the generated-host suite, the snapshot comparison and the admin eval harness. No item requires human testing to accept the phase.

### Gaps summary

All seven shell requirements have focused evidence. The single prior gap — the full local and hosted delivery gate — is closed by hosted run `52382400305` on `43df51cec` (27 required jobs success, 4 by-design skips), with the design-gallery snapshot comparison and the generated-admin suite executed rather than self-skipped. No gaps remain and no regressions were found.

---

_Verified: 2026-12-28T21:22:50Z_
_Verifier: Claude (gsd-verifier)_
