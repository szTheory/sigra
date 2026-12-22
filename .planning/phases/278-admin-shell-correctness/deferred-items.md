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


