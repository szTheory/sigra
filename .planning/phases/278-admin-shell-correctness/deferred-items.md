# Deferred Items — Phase 278

Out-of-scope discoveries found during execution. Not fixed here.

## Plan 10 task 2: public-auth matrix remains red

The full generated-host admin tracer and its mandatory repeat passed after the
smoke runner built assets before boot and disabled development watchers. The
prior failing repeat had lost the disclosure state; a diagnostic run also saw
two auth stylesheet resource entries while watchers were still building.
Focus and URL assertions now cover the Space-to-Enter transition, but the
original focus failure's precise cause was not independently reproduced.

The CI reporting change and three-outcome disposable `act` fixture passed, as
did the Phase 234/235 contract tests and asset parity. The public-auth matrix
failed before browser execution in live/off and live/on at reactivation fixture
seeding and in controller/off at MFA fixture seeding. Controller/on and the
no-organizations controller/off entry passed. The runner deleted the failed
lanes' private fixture logs. A subsequent bounded live/off reactivation-only
diagnostic passed, so it did not establish why the matrix failed. Do not count
that diagnostic as a matrix pass or retry without a diagnosis and retained
private evidence. Task 2 is uncommitted; hosted and phase gates remain open.

## Plan 10 tracer: passkeys-on hook assertion resolved

The isolated generated-host run passed the passkeys-off shell, audit Actor,
denial, confirmation and revocation cases, but the passkeys-on handoff failed
`scripts/ci/passkeys-default-smoke.sh:245`: it requires an exact two-entry
`colocatedHooks`/`PasskeyHooks` object. The installer also merges the admin
hooks into that object; its assertion was unchanged from revision `c08dc6684`.
The fresh generated object contains all three spreads, which the updated
assertion requires in either injection order. The complete tracer passed once. A previous run
also saw an axe evaluation interrupted by navigation; its single retry passed
that case. Both generated dev/test configurations were verified on isolated
port 55482 before database operations. The mandatory repeat failed the
`generated auth shell communicates hierarchy and survives theme and reflow
states` case at line 883: after pressing Enter to reopen the disclosure,
`details.sigra-auth-disclosure` remained without its `open` attribute for 15
seconds. The other selected shell, Actor, denial, and impersonation cases
passed. The repeat stopped before confirmation and passkey handoff. Diagnose
the disclosure focus/readiness failure before another full tracer; the earlier
transient retry was already consumed. Task 2 and all hosted and phase gates
remain open.

## Pre-existing: passkey_hooks.js template/example divergence

- **File:** `test/example/assets/js/passkey_hooks.js` vs `priv/templates/sigra.install/passkeys/passkey_hooks.js`
- **Found during:** 278-01 Task 2 (asset parity suite)
- **Symptom:** `AssetParityTest` "example copy equals the installer template" fails — first differing byte at offset 536; template 5659 bytes, example 5693 bytes.
- **Pre-existing:** both files are unmodified on this branch; `HEAD` already diverges (confirmed via `git show HEAD:<path>` diff). Unrelated to the admin-hooks change.
- **Resync command (when owned):** `cp priv/templates/sigra.install/passkeys/passkey_hooks.js test/example/assets/js/passkey_hooks.js`
- **Disposition:** out of scope for 278-01; left untouched.

## Pre-existing: golden fixture drift (reconciliation branch)

- **Found during:** 278-01 Task 3 (`mix ci.install_golden`)
- **Symptom:** `GoldenDiffTest` is red on `HEAD`-state templates independent of the admin-hooks change:
  1. `lib/sigra_install_golden_tmp/accounts.ex` tree drift (expected 48955 bytes, actual 58544 bytes; first mismatch at byte 47). The `accounts.ex` template was not touched by 278-01.
  2. `STDOUT.txt` lacks the pre-existing `* creating priv/repo/migrations/TIMESTAMP_create_user_passkeys.exs` line (Passkeys `files/1` order).
  3. `STDOUT.txt` carries an older line-wrap of the Admin post-instructions "Review the injected admin router scopes …" paragraph; the current `admin.ex` string wraps differently.
- **278-01 delta is correct:** the only line this plan adds (`* creating assets/js/admin_hooks.js`) is present and matches actual output; it does not appear in the residual diff.
- **Tree check:** `git status --porcelain test/fixtures/install_golden/tree` is empty — no new file was added under the golden tree.
- **Disposition:** not reblessed. Reblessing the `accounts.ex` tree and the two unrelated STDOUT lines is out of scope for this plan and would mask pre-existing drift. The reconciliation branch owner must rebless the golden fixture from a known-good template state.

## Pre-existing: passkeys opt-out lane failures

- **Found during:** 278-01 Task 3 (`generator_passkeys_opt_out_test.exs`, part of `ci.install_golden`)
- **Symptom (unrelated to admin hooks):**
  1. `--no-passkeys` install: "unexpected residue `enroll_passkey` in generated app" — some non-passkey template still references the passkey enrollment helper.
  2. `--no-passkeys --no-organizations` install: `mix compile --warnings-as-errors` fails because `admin_shell.ex` emits `~p"/admin/organizations/#{slug}"` links that have no route when Organizations is disabled.
- **278-01 impact:** none. Neither failure involves `admin.ex`, `injector.ex`, the new `admin_hooks.js`, or the `app.js` injection. `double_install_test` and `idempotency_test` (also in the lane) pass.
- **Disposition:** out of scope for 278-01; left untouched for the admin-shell/organizations owners.

## Pre-existing: shipped CSS misses two emitted classes

- **Found during:** 278-02 Task 1 (`css_undefined_classes_test.exs`)
- **Symptom:** `sg-admin-crumbs` and `sg-page-header--user-detail` are emitted by `admin_shell.ex` and `user_show_live.ex` / `audit_user_live.ex` but are not defined in `priv/templates/sigra.install/admin/sigra_admin.css`. `CssGap.check_coverage/2` reports both. `HEAD`'s CSS lacks them too.
- **278-02 impact:** none. The plan's `.sg-timestamp` is defined; the failure names only these two pre-existing classes.
- **Disposition:** out of scope; the admin CSS owners must define or remove them.

## Pre-existing: copy-inventory drift

- **Found during:** 278-02 Task 3 (`SIGRA_BRAND_COPY=regen`)
- **Symptom:**
  1. `raw_auth.tsv` was stale by 341 lines against the current templates (left un-regenerated — it is not part of this plan).
  2. `generated.tsv` / `library.tsv` were stale from the v1.52/v1.53 reconciliation; regenerating them for this plan's new strings also absorbed that drift (e.g. the vanished `Deletion scheduled` / `Locked` anchors, renamed admin copy).
  3. `CopyInventoryTest`'s product-truth anchor test still fails because `user_show_live.ex` no longer contains `Deletion scheduled` or `Locked`.
  4. `CopyContractTest` fails on a generated banned-term baseline that no longer matches `priv/templates/sigra.install/core/settings_live.ex`.
- **278-02 impact:** none on the new copy; the `generated` and `library` currency tests pass and `Copies the timestamp in UTC` is present.
- **Disposition:** the anchor/baseline updates belong to the copy-vocabulary owner, not this plan.

## Pre-existing: admin-theme Playwright assertions stale on this branch

- **Found during:** 278-03 Task 2 (`npx playwright test tests/admin-theme.spec.ts --project=chromium --grep "admin theme switch"`)
- **Symptom:** 23 passed, 3 failed, none caused by the timestamp toggle:
  1. `users summary metrics expose accessible help on desktop and mobile` — the locked-users metric no longer renders a `% of total users` subvalue.
  2. `user detail uses breadcrumbs for filtered list context` — the breadcrumb's `Overview` link is absent on the filtered user-detail page.
  3. `lockup keeps 2T clear space at 96px minimum in Light and Dark` — measured topbar height is 69px against a `<= 65` ceiling. Measured directly with and without the new `.sg-time-switch` in the DOM: **69px both ways**, so the toggle is not the cause.
- **278-03 impact:** none. The three assertions target metric copy, breadcrumb structure, and topbar height; none involves timestamps, `[data-utc]`, or either preference attribute.
- **Disposition:** out of scope; the branch owner must reconcile these admin-theme expectations with the current shell/markup state.

## Pre-existing: root `mix format --check-formatted` fails on a sibling plan's file

- **Found during:** 278-05 Task 2 (`MIX_ENV=test mix ci`)
- **Symptom:** `mix format --check-formatted` exits 1 on `test/sigra/admin/components_test.exs` (last touched by 278-02, commit `d9351eff8`): the `refute html =~ ~r/\b\d{1,2}:\d{2}(?::\d{2})?\s?[AP]M\b/, "..."` assertion is one long line. `mix ci` aborts at its first alias step, so none of the remaining steps run through the alias.
- **278-05 impact:** none — the file is not this plan's. Every later `mix ci` step was run individually (`deps.get --check-locked`, `deps.unlock --check-unused`, `compile --warnings-as-errors`, both CSS guards, `test --exclude scaffold`, `ci.install_golden`, `sigra.dep_off`) and recorded in the SUMMARY.
- **Disposition:** not reformatted here (another plan's file); the branch owner should run `mix format` on it so `mix ci` can run end to end.

## Observation: the formatter's marker and title are stripped inside the storybook iframe

- **Found during:** 278-05 Task 1 (storybook review spec)
- **Symptom:** in `/storybook/iframe/screens/user_audit`, the timestamp formatter runs (12/12 formatted at `phx:page-loading-stop`) and then the nested LiveView's post-connect patch removes `data-sg-time-formatted` and `title` from every `[data-utc]` within ~3 ms, because `installTimestampFormatter` observes `childList` only. The rendered text is unaffected in UTC mode (server text already matches); in Local mode the text-node replacement is a childList mutation, so the observer does re-format. Net user-visible effect: a preview's complementary-zone tooltip can disappear after the patch.
- **278-05 impact:** none on the assertion the plan asks for — the preview root pin and the server-rendered UTC text are both proven at the iframe level. The plan's marker/title assertions live in the example app lane, where the formatter's markers and titles persist (50/50 on `/admin/audit`, and on all five timestamp-bearing admin screens).
- **Disposition:** out of scope for this plan (it would change all three synced hook copies); the admin-hooks owner should add `attributes: true` (with an `attributeFilter`) to the formatter's observer.

## Pre-existing: 34 reds in the root library/planning suite on this branch

- **Found during:** 278-05 Task 2 (`MIX_ENV=test mix test --exclude scaffold` → `3701 tests, 34 failures, 12 skipped`)
- **Symptom:** all 34 are in `test/sigra/**` (install, brand, planning, templates). None is in `test/example/**`, and 278-05 changed only example Playwright specs plus one example ExUnit test, so none can be caused by this plan. The set is the reconciliation branch's accumulated drift; the copy-inventory, passkey-hooks, undefined-CSS, and golden items above are members of it.
- **Files/areas:** `AssetParityTest` (passkey hooks), `CssUndefinedClassesTest`, `CopyInventoryTest` (×3), `CopyContractTest`, `GeneratorEmissionAuditTest`, `IsolationTest` (52-template count), `TemplatesLayoutTest`, `Brand.CatalogTest` (×12, tier-1 state matrix + write!/2), `Brand.VocabularyDocsTest` (×3), `Brand.FrozenSurfaceTest` (×2), `GeneratedImpersonationParityTest`, `OldAdminCssCompatibilityTest`, and the Phase 233/235/236 planning contract tests.
- **278-05 impact:** none. The plan's own ExUnit file (`test/example/test/example_web/admin_shell_test.exs`) passes 16/16.
- **Disposition:** not touched. The branch owner must reconcile these against the current templates/markup before the phase gate can be green.

## Pre-existing: three reds in the generated-host acceptance lane

- **Found during:** 278-05 Task 2 (`scripts/ci/admin-acceptance-smoke.sh`, `--grep-invert @generated-passkeys-on` → 6 passed, 1 skipped, 3 failed)
- **Symptom:** all three are unmodified tests that fail on this branch's generated markup:
  1. `generated host admin shell renders on desktop and mobile` and
  2. `generated host admin denial responses show explicit copy` — the `adminShellHeader` helper filters `header` elements that contain the literal text `Admin`; the current topbar header renders the brand link (aria-label `Sigra admin overview`), the scope pill, and both switches, but no `Admin` text node, so the locator matches nothing.
  3. `generated audit presets expose one effective filter value and visible applied state` — the `Actor` input exists in the DOM but is not visible (the filter panel is collapsed in the current audit markup).
- **278-05 impact:** none. 278-05's own generated-host test (`generated host admin hooks execute and a theme choice survives a reload`) passes, as do the global users index, organization settings, audit CSV export, impersonation start, and the passkeys-off slices.
- **Disposition:** not touched — the helpers and audit filter markup belong to the generated-host parity owners. Re-anchor `adminShellHeader` on `.sg-admin-topbar` and expose the Actor filter (or expand the panel in the test) when reconciling.

## Pre-existing: one red in the example app suite

- **Found during:** 278-05 Task 2 (`cd test/example && MIX_ENV=test mix test --include example_app` → 490 tests, 1 failure)
- **Symptom:** `ExampleWeb.AdminAuditUserLiveTest` "204 Event-codes disclosure archetype (WR-01 / D-07) desktop Event cell wraps event id and action code in a default-collapsed `<details>`" fails at `admin_audit_user_live_test.exs:288`: the rendered audit row no longer contains `<code class="sg-code">#{event_id}</code>`. The audit-row markup drifted on this branch (the code chip now carries `data-copy`; 278-04 changed the copy selector, not the chip's class).
- **278-05 impact:** none — 278-05 changed only example Playwright specs and the storybook root layout script.
- **Disposition:** not touched. The audit-row markup owner must either restore the `sg-code` wrapper or re-anchor the test.

## Pre-existing: golden STDOUT passkeys line and wrap drift

- **Found during:** 278-03 Task 2 (`mix sigra.fixture.rebless_golden` + `golden_diff_test.exs`)
- **Symptom:** the rebless rewrote 13 golden files. Only `tree/lib/sigra_install_golden_tmp_web/components/admin_shell.ex` and `tree/priv/static/assets/sigra_admin.css` belong to this plan; the other 11 (STDOUT.txt, accounts.ex, accounts/emails.ex, sudo_controller.ex, sudo_html.ex, session_live.ex, mfa_challenge_live.ex, mfa_settings_live.ex, settings_live.ex, router.ex, TIMESTAMP_create_audit_events.exs) were reverted.
- **Post-revert state:** `GoldenDiffTest` still reports the pre-existing `accounts.ex` drift (expected 48955 bytes, actual 58544) and the STDOUT passkeys/wrap drift already recorded above by 278-01. Neither names the two files this plan reblessed.
- **Disposition:** not masked. The reconciliation branch owner must rebless the golden fixture from a known-good template state.


