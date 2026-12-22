# Deferred Items — Phase 278

Out-of-scope discoveries found during execution. Not fixed here.

## Pre-existing: passkey_hooks.js template/example divergence

- **File:** `test/example/assets/js/passkey_hooks.js` vs `priv/templates/sigra.install/passkeys/passkey_hooks.js`
- **Found during:** 278-01 Task 2 (asset parity suite)
- **Symptom:** `AssetParityTest` "example copy equals the installer template" fails — first differing byte at offset 536; template 5659 bytes, example 5693 bytes.
- **Pre-existing:** both files are unmodified on this branch; `HEAD` already diverges (confirmed via `git show HEAD:<path>` diff). Unrelated to the admin-hooks change.
- **Resync command (when owned):** `cp priv/templates/sigra.install/passkeys/passkey_hooks.js test/example/assets/js/passkey_hooks.js`
- **Disposition:** out of scope for 278-01; left untouched.
