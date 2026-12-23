# Deferred Items — Phase 278

Out-of-scope discoveries found during execution. Not fixed here.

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

## Pre-existing: golden STDOUT passkeys line and wrap drift

- **Found during:** 278-03 Task 2 (`mix sigra.fixture.rebless_golden` + `golden_diff_test.exs`)
- **Symptom:** the rebless rewrote 13 golden files. Only `tree/lib/sigra_install_golden_tmp_web/components/admin_shell.ex` and `tree/priv/static/assets/sigra_admin.css` belong to this plan; the other 11 (STDOUT.txt, accounts.ex, accounts/emails.ex, sudo_controller.ex, sudo_html.ex, session_live.ex, mfa_challenge_live.ex, mfa_settings_live.ex, settings_live.ex, router.ex, TIMESTAMP_create_audit_events.exs) were reverted.
- **Post-revert state:** `GoldenDiffTest` still reports the pre-existing `accounts.ex` drift (expected 48955 bytes, actual 58544) and the STDOUT passkeys/wrap drift already recorded above by 278-01. Neither names the two files this plan reblessed.
- **Disposition:** not masked. The reconciliation branch owner must rebless the golden fixture from a known-good template state.


