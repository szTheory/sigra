# Phase 275 validation strategy

| Plan | Proof | Scope |
| --- | --- | --- |
| 275-01 | Generated account settings browser tracer, then email delivery and current-password change | Live Core |
| 275-02 | Generated passwordless step-up and first-password browser proof, plus focused host authorization checks | Live Core, with and without configured MFA |
| 275-03 | Session revocation and deletion scheduling across isolated browser contexts | Live Core |
| 275-04 | Real MFA enrollment and backup challenge, real passkey registration/removal, controller MFA challenge | Live and controller, by emitted capability |
| 275-05 | Static ownership, fixture parity, exact manifest validation, fresh-host matrix and hosted CI results | All planned compositions and retained cases |

Check changed syntax and explicit Playwright discovery before each scoped run. Run one small install through setup, evidence validation and cleanup before the full matrix. Keep separate local and hosted results. Record a requirement as verified only when its assigned result and generated host provenance are available.
