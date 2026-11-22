# Generated Authentication Surface Inventory

This inventory follows the current installer output. Evidence IDs resolve to
typed, source-bound records in [272-AUTH-EVIDENCE.json](272-AUTH-EVIDENCE.json).
Generated-host browser proof, source/contract proof, example-app coverage, and
HTTP-only checks are separate evidence types; one type does not stand in for
another.

## Passkey Sign-In: Options Request

| Surface | Method and generated action | Availability | Source and contract | Example-app reference | Generated-host browser proof | Gap |
|---|---|---|---|---|---|---|
| Discoverable passkey sign-in options | `POST /users/log_in/passkey/options` → `SessionController.passkey_authentication_options` | Emitted by the passkeys feature when `--passkeys` is enabled (default); absent with `--no-passkeys`. This route is independent of `--live`. | `priv/templates/sigra.install/passkeys/router_injection.ex`; rendered route and golden-router reconciliation: `AUTH-SOURCE-PASSKEY-OPTIONS`. | `EXAMPLE-PASSKEY-OPTIONS` points to the example app's retained options case; it is not generated-host proof. | `GH-PASSKEY-OPTIONS-27201` records the passing untouched-primary fresh-host request. | This request proves options issuance only. It does not prove passkey enrollment or a successful WebAuthn ceremony. The `POST /users/mfa/passkey/options` MFA route is a separate action. |

The initial generated-host receipt is from the committed Plan 01 run, whose
summary records one same-origin options request with an empty JSON object,
HTTP 200, a non-empty challenge, an empty `allowCredentials` list, and the
existing canceled-operation feedback. Plan 02's separate passkey-enabled
recovery run is recorded as `GH-PASSKEY-RECOVERY-27202`; the inventory keeps
its six recovery scenarios distinct from the untouched-primary request case.

## Evidence Type Rules

- `generated_host_browser` requires a non-skipped browser result against a
  freshly installed host and the exact install configuration.
- `source_contract` proves rendered topology or source invariants; it does not
  prove browser behavior.
- `example_app` records the existing example application's retained browser
  cases; it does not prove generated-host behavior.
- `http_only` records request-level checks without browser interaction; it
  does not prove UI behavior.

