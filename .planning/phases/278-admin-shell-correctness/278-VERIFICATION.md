---
phase: 278-admin-shell-correctness
verified: 2026-12-25T15:00:46Z
status: gaps_found
score: 30/30 must-haves verified
covered_files: [".github/workflows/ci.yml",".planning/phases/278-admin-shell-correctness/278-01-PLAN.md",".planning/phases/278-admin-shell-correctness/278-01-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-02-PLAN.md",".planning/phases/278-admin-shell-correctness/278-02-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-03-PLAN.md",".planning/phases/278-admin-shell-correctness/278-03-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-04-PLAN.md",".planning/phases/278-admin-shell-correctness/278-04-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-05-PLAN.md",".planning/phases/278-admin-shell-correctness/278-05-RECAPTURE.md",".planning/phases/278-admin-shell-correctness/278-05-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-06-EVIDENCE.json",".planning/phases/278-admin-shell-correctness/278-06-PLAN.md",".planning/phases/278-admin-shell-correctness/278-06-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-07-PLAN.md",".planning/phases/278-admin-shell-correctness/278-07-PROVENANCE.json",".planning/phases/278-admin-shell-correctness/278-07-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-08-PLAN.md",".planning/phases/278-admin-shell-correctness/278-09-PLAN.md",".planning/phases/278-admin-shell-correctness/278-10-PLAN.md",".planning/phases/278-admin-shell-correctness/278-11-PLAN.md",".planning/phases/278-admin-shell-correctness/278-12-PLAN.md",".planning/phases/278-admin-shell-correctness/278-13-PLAN.md",".planning/phases/278-admin-shell-correctness/278-UI-SPEC.md",".planning/phases/278-admin-shell-correctness/278-VALIDATION.md",".planning/phases/278-admin-shell-correctness/deferred-items.md","CHANGELOG.md","guides/reference/admin-design-contract.md","guides/reference/admin-glossary.md","lib/sigra/admin/audit/presenter.ex","lib/sigra/admin/components.ex","lib/sigra/admin/live/audit_user_live.ex","lib/sigra/admin/live/user_sessions_live.ex","lib/sigra/admin/live/user_show_live.ex","lib/sigra/admin/live/users_index_live.ex","lib/sigra/install/features/admin.ex","lib/sigra/install/injector.ex","mix.exs","priv/templates/sigra.install/admin/admin_hooks.js","priv/templates/sigra.install/admin/app_js_admin_hooks_injection.js","priv/templates/sigra.install/admin/components/admin_shell.ex","priv/templates/sigra.install/admin/sigra_admin.css","priv/templates/sigra.install/core/audit_event.ex","priv/templates/sigra.install/core/user_session.ex","scripts/ci/admin-acceptance-smoke.sh","scripts/ci/tracked-privacy-guard.pl","scripts/ci/tracked-privacy-guard.test.sh","test/example/assets/js/admin_hooks.js","test/example/lib/example_web/components/admin_shell.ex","test/example/lib/example_web/components/demo_bar.ex","test/example/lib/example_web/components/layouts/root.html.heex","test/example/priv/playwright/snapshot-allowlist","test/example/priv/playwright/snapshot-allowlist-design","test/example/priv/playwright/storybook/review.spec.ts","test/example/priv/playwright/tests/admin-design.spec.ts","test/example/priv/playwright/tests/admin-generated.spec.ts","test/example/priv/playwright/tests/admin-theme.spec.ts","test/example/priv/static/assets/js/app.js","test/example/priv/static/assets/sigra_admin.css","test/example/test/example_web/admin_shell_test.exs","test/example/test/example_web/catalog_test.exs","test/example/test/example_web/components/demo_bar_test.exs","test/example/test/example_web/live/admin_user_sessions_live_test.exs","test/fixtures/brand/copy-inventory/generated.tsv","test/fixtures/brand/copy-inventory/library.tsv","test/fixtures/install_golden/STDOUT.txt","test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/components/admin_shell.ex","test/fixtures/install_golden/tree/priv/static/assets/sigra_admin.css","test/sigra/admin/components_test.exs","test/sigra/brand/catalog_test.exs","test/sigra/install/asset_parity_test.exs","test/sigra/install/features/admin_hooks_js_test.exs","test/sigra/install/features/admin_js_test.exs","test/sigra/install/features/admin_test.exs","test/sigra/install/features/passkeys_js_test.exs","test/sigra/install/injector_test.exs","test/support/brand/catalog.ex"]
covered_digest: "v4:sha256:36fd09d5829d861ccd9823b5adf45cbe5c9cca47bbcda4888d03ecc5f06c856e"
behavior_unverified: 0
overrides_applied: 0
re_verification:
  previous_status: gaps_found
  previous_score: 25/30
  gaps_closed:
    - "Connected previews restore complementary titles after attribute-only patches."
    - "UTC clipboard payloads preserve fractional precision."
    - "Five live ID and IP copy targets now use native buttons."
  gaps_remaining:
    - "Required local and hosted delivery gates remain red. Plans 07 through 13 assign the repairs."
  regressions: []
gaps:
  - truth: "The full local and hosted delivery gates pass as required by 278-05 Task 2 and the approved repair plans."
    status: failed
    reason: "The root, golden installer and browser gates have outstanding failures. The local privacy and catalog checks passed. All three upgrade checks passed on targeted retests. Generated-host smoke still fails on two header selectors and the collapsed Actor filter."
    artifacts:
      - path: ".planning/phases/278-admin-shell-correctness/278-06-EVIDENCE.json"
        issue: "Focused behavior passed. The complete gate remains open."
      - path: "test/example/priv/playwright/tests/admin-generated.spec.ts"
        issue: "The header helper expects literal Admin text and the Actor input is filled before the filter panel is expanded."
    missing:
      - "Resolve the recorded root, installation and generated-host failures and repeat the required gates."
---

# Phase 278 Admin Shell Correctness

The goal is working generated-host controls and consistent timestamp and clipboard behavior across admin surfaces. Re-verification at c08dc6684 closed all three product gaps. The full gate required by Plan 05 remains blocked. The installed theme switch and UTC/Local choice have focused evidence. The 30 observable product truths pass. The separate execution gate controls phase completion.

## Observable truths

The five roadmap criteria come first. The remaining rows cover plan-specific assertions. The generated-host execution and reload assertion repeats the first criterion. The 01 install tuple is covered by the same criterion. The 05 formatter assertion is tracked separately for its screen inventory. Plan 06 rechecks rows 3, 4, 5, 20 and 27.

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | A generated host changes theme and retains it after reload | Verified | The named test in admin-generated.spec.ts:1126 checks mounted hooks, the delegate marker, both rendered themes, persisted preference and reload. The prior focused test passed on a scaffolded host. |
| 2 | UTC defaults and Local persists | Verified | TimeSwitch writes localStorage and restores it on mount. admin-theme.spec.ts:525,615 tests fresh context and reload. |
| 3 | All timestamps share a zone-free display and complementary hover | Verified | The connected preview checks every title and UTC display after the patch. |
| 4 | Clipboard receives ISO UTC with Z | Verified | The delegate copies data-copy. The browser test checks actual clipboard contents against the attribute. The fractional instant survives both display modes. |
| 5 | All copyables confirm consistently and previews stay UTC with app theme controls retained | Verified | All live chips and the demo chip use the delegate. The preview remains UTC and ordinary screens retain the theme switch. |
| 6 | Both hook spreads coexist under one key | Verified | Injector merges existing entries. admin_js_test.exs:72 checks the default install. |
| 7 | Reinstallation is idempotent | Verified | Marker check in injector.ex:185 and admin_js_test.exs:57. |
| 8 | Nonstandard JS remains intact with manual instructions | Verified | Injector fallback and admin_js_test.exs:106. |
| 9 | Later passkeys install preserves admin hooks | Verified | admin_js_test.exs:86 and merge_hooks_line in injector.ex:153. |
| 10 | Plan 01 adds only the STDOUT fixture entry | Verified | The entry is present at line 168. The 01 completion commit has no golden tree diff. |
| 11 | A single input supplies ISO attributes and display | Verified | components.ex:788–808 assigns one ISO string to all three attributes. |
| 12 | Nil renders an em dash without metadata | Verified | components_test.exs:942 checks the absence of button, time, title and attributes. |
| 13 | Unsupported inputs raise | Verified | components.ex:1349 and components_test.exs:963. |
| 14 | Datetime display uses 24-hour time without inline zones | Verified | utc_render and the client formatter emit the same shape. components_test.exs:828 checks both audit layouts. |
| 15 | Date-only fields remain dates | Verified | users_index_live.ex:713 and organization_live.ex:158 use date-only formatting. |
| 16 | Capture clock scrubs ISO attributes | Verified | catalog_test.exs:594 covers fractional capture stamps and leaves seeded values intact. |
| 17 | UTC/Local radiogroup precedes Theme with roving focus | Verified | Both shells and admin-theme.spec.ts:675 exercise selection and focus. |
| 18 | Pre-paint preference and bounded suppression | Verified | The shell sets a timestamp-only flag and clears it after 1500 ms. CSS scopes suppression to unformatted Local timestamps. |
| 19 | One client formatter applies on load, LiveView navigation and toggle | Verified | admin_hooks.js:199–290,1396–1409 and the five-screen browser assertions. |
| 20 | Both modes retain complementary titles | Verified | The filtered observer restores the title and marker without repeated writes. |
| 21 | Missing bundle leaves readable UTC and visible theme | Verified | The fallback is scoped to timestamps. admin-theme.spec.ts:750 blocks the bundle and asserts both outcomes. |
| 22 | Formatter failure retains server text and sets marker | Verified | The element-level catch leaves server text untouched on initial formatting failure. Finally sets the marker. |
| 23 | One document delegate handles data-copy | Verified | The installed guard prevents duplicate listeners. The Node harness exercises repeat loading. |
| 24 | Trimmed payload and empty/missing no-op | Verified | admin_hooks_js_test.exs:13–38 exercises the positive and negative paths. |
| 25 | Success and clipboard failure produce the specified messages | Verified | The delegate handles resolved, rejected, absent and synchronously throwing writes. Browser checks at lines 785,862,887. |
| 26 | A second copy replaces the toast | Verified | showToast removes existing toasts and the browser checks the count at line 833. |
| 27 | All existing code chips and the demo chip migrate | Verified | The five live sites use copy_code. The browser exercises keyboard and pointer activation, confirmation and inert missing IP. |
| 28 | Preview forces UTC and hides both switches | Verified | root.html.heex:38, admin_shell.ex:199,229 and the New York browser test with stored Local at review.spec.ts:543. The ordinary shell keeps its controls. |
| 29 | Five timestamp-bearing app screens display all values in 19 characters | Verified | admin-theme.spec.ts:554–610 checks each screen, rejects empty coverage and inspects every timestamp. This app check excludes nested Storybook frames. |
| 30 | CI-only recapture protects canaries and resets both allowlists | Verified | The approved baseline at 0c79c574b differs from HEAD by exactly 39 PNGs. No protected image or allowlist differs. Both lists contain comments only. See 278-05-RECAPTURE.md for source runs and reviewed samples. |

## Requirements coverage

| Requirement | Plans | Status | Evidence |
|---|---|---|---|
| SHELL-01 | 01, 05 | Satisfied | Installer chain and generated-host theme interaction |
| SHELL-02 | 03 | Satisfied | UTC default, Local persistence and keyboard interaction |
| SHELL-03 | 02, 03, 05 | Satisfied | Shared display and zone-free text |
| SHELL-04 | 02, 03, 06 | Satisfied | Connected previews retain their complementary title |
| SHELL-05 | 02, 06 | Satisfied | Full ISO precision in all attributes and clipboard in both modes |
| SHELL-06 | 04, 06 | Satisfied | All five live copy targets and the shared toast |
| SHELL-07 | 05 | Satisfied | Preview UTC and app control independence |

All seven roadmap requirements are claimed. Phase 279 covers catalog and table corrections but has no explicit assignment for these defects.

### Decision Coverage

No trackable decisions in CONTEXT.md. The decision gate returned this message. The explicit owner choice of a UTC ISO payload ending in Z remains in force. The example whole-second string does not distinguish fractional inputs. Plan 06 preserves the full input precision while retaining second-only display. The installed audit and session schemas use utc_datetime_usec.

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

Plan 07 passed the current privacy scan, scanner controls and all 69 catalog tests. The 65 example tests and 116 focused library tests passed after the approved redaction. The hosted results below are historical. See [the repair summary](278-07-SUMMARY.md).

The focused runs are recorded in 278-06-EVIDENCE.json. The only change between the focused browser source at 1e898dabe and c08dc6684 is that evidence file. No services or CI were started during this review.

| Check | Result |
|---|---|
| Component and formatter regressions | components_test.exs:881 verifies fractional values. admin_hooks_js_test.exs:61 exercises metadata recovery and zero settled writes. The focused root run had one unrelated passkey asset failure. |
| Example app including example-only tests | 497 passed, including fractional capture scrubbing and known and missing IP controls. |
| Chromium timestamps and clipboard | 13 passed, including storage denial, both display modes, keyboard and pointer copy, missing IP and replacement toasts. |
| Storybook | Three selected cases passed. review.spec.ts:548 checks every UTC text and Local title with a stored Local preference in New York. |
| Generated host | The dedicated hooks and reload case passed. The separate auth navigation failure passed on isolated retry. Three smoke failures remain. |
| Gallery and snapshots | Both selected desktop/mobile equivalence checks passed. The approved baseline comparison still shows 39 changes and no canary or allowlist delta. |

### Probe execution

No phase-specific shell probe was declared. The previous direct fractional rendering and attribute removal probes are now covered by committed regression tests.

### Test quality audit

The installer tests inspect generated files and hook spreads. The browser tests assert rendered state and persisted preferences, actual clipboard values and confirmations. The preview derives the expected UTC and Local text independently from each instant. There is no sole disabled requirement test or circular expected-value fixture. The unrelated revoked-admin case remains skipped. The original whole-second test now has fractional coverage. The previously missing preview title and live chip assertions are present.

### Anti-patterns and outstanding gates

No unreferenced TBD, FIXME or XXX marker was found in the inspected implementation and test surfaces. The compatibility hook invokes the guarded delegate and has no dead explicit registration. The per-element exception branch has no dedicated throwing formatter control. The blocked-bundle test exercises a different failure mode.

The approved 39-image refresh completes the scoped capture only. The full design lane reported Branding selected-token expectations, mobile color-input target size, 320px users-list overflow and unrelated board changes. Its subsequent runs used the pre-merge PNGs. The generated-host suite still fails two header checks using literal Admin text and the Actor filter check on a collapsed panel. The dedicated theme test bypasses those selectors. The complete theme lane also reported locked-user subvalue, breadcrumb and topbar height failures. A pre-existing classification for one test does not establish a green lane.

[Hosted run 51667023552](https://github.com/szTheory/sigra/actions/runs/51667023552) failed on c08dc6684. All 13 timestamp and clipboard checks passed. User ID equivalence passed in all three gallery projects. Public auth passed. The library shard reported 30 failures matching the local baseline. The hosted golden job reported two failures. The generated admin lane retained the two header failures and the collapsed Actor filter failure. Fast checks and example browser jobs also failed. See 278-06-EVIDENCE.json under latest_hosted for job timings and failed cases.

The retained 278-06-EVIDENCE.json records the final local root suite with 32 failures. Temporary logs were cleaned up. Thirty matched the hosted baseline by exact test name. The two offline checks failed under the nested macOS sandbox and passed separately outside it. The local installer suite had four fixture and passkey failures and three upgrade failures at database setup. Two upgrade cases passed after configuring the isolated PostgreSQL port. The zero-organization case passed after setting the port before compilation.

The generated-host job took 12m47s and determined the critical path. Public auth took 7m29s and passed after the admin failure. The admin behavior shard took 10m55s and the gallery took 9m22s. Both booted a separate example app. Next, surface the admin failure as soon as that step finishes while keeping the independent public auth check.

### Approved delivery repairs

The 30 verified product truths cover the roadmap and Plans 01 through 06. The seven new plans define outstanding delivery checks. Their inclusion in the fingerprint records the approved scope. Each requires fresh execution evidence.

| Plan | Open work and required proof |
|---|---|
| 278-07 | Privacy scan, planted controls and 69 catalog tests passed locally. |
| 278-08 | Restore installer ownership and scope, inventory, vocabulary, banned-term, frozen-surface and CSS contracts. |
| 278-09 | Reconcile the historical proof, filter submission, asset parity, passkey opt-outs and golden fixtures. Retain idempotency and upgrade checks. |
| 278-10 | Pass the complete generated-admin suite on a fresh host. Surface admin failure immediately while preserving independent public auth and the final gate. |
| 278-11 | Repair six journey and coherence failures and five theme and operations failures. Retain the timestamp and copy checks. |
| 278-12 | Pass the evaluator journey and four gallery checks across projects without unapproved image changes. |
| 278-13 | Reconcile every failed case against the complete local gates and required hosted jobs on the tested revision. Record the measured results and refresh verification. |

### Human verification

Automated evidence covers the three repairs. The outstanding gates require technical reconciliation.

### Gaps summary

All seven shell requirements have focused evidence. The required full local and generated-host gates remain open. The exact-head hosted outcome confirms the baseline failures. The required gates need green results before advancing.
