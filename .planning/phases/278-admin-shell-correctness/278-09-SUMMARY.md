---
phase: 278-admin-shell-correctness
plan: "09"
subsystem: installer-contracts
tags: [installer, passkeys, golden, upgrade]
status: complete
requires: [278-08]
provides: [historical-ownership-proof, disabled-feature-isolation, refreshed-installer-golden]
affects: [278-10, 278-13]
tech-stack:
  added: []
  patterns: [historical-fixture-digest, feature-gated-templates]
key-files:
  created: [test/fixtures/planning/phase_235/CONTRIBUTING.md]
  modified: [priv/templates/sigra.install/core/confirmation_live.ex, priv/templates/sigra.install/core/mfa_challenge_live.ex, priv/templates/sigra.install/admin/components/admin_shell.ex, test/example/assets/js/passkey_hooks.js, test/fixtures/install_golden/STDOUT.txt]
decisions:
  - Preserve the original contributor digest against its original revision while independently testing current workflow topology.
  - Emit passkey confirmation and MFA controls only when passkeys are enabled, and organization routes only when organizations are enabled.
metrics:
  duration: 8m
  completed: 2026-12-25
actuals:
  tasks: 3
  commits: 3
plan_head_before: d33219303d213578e50bff1c07709c207dee4e2c
plan_head_after: ff939e032c66751b0ac425efc01e9f13942dc965
---

# Phase 278 Plan 09: Installer and Ownership Contracts Summary

Historical ownership evidence, feature opt-outs, fresh-install fixtures and isolated upgrade controls now pass their focused checks.

The starting inventory included the historical contributor digest, stale filter-submit markup, mismatched passkey assets, disabled-feature residue, golden drift and database setup failures. The original contributor document was recovered from revision d22343a3ba34a8ca085f0ca8599ceedbbfd0ed16 and retains the pinned SHA-256; the separate current topology contract passed. The filter contract follows the shared submit component while retaining LiveView ownership, GET fallback, whitelisting, links and export controls. The tracer passed 26 tests on repetition; the historical topology suite also passed.

The example passkey hook now matches the proven installer copy. Fresh installs revealed that disabled organizations emitted verified routes that did not exist, and disabled passkeys retained enrollment and MFA controls. Template conditionals remove those paths only in the disabled configurations. Both complete opt-out installs passed with warnings treated as errors and all absence assertions intact. Enabled-passkey and confirmation template contracts passed as well.

The fresh golden refresh changed 14 existing files and added or removed none. Reviewed changes reflect previously implemented account security and session behavior, current router output, installer messaging, CSS compatibility and the template changes above. The stdout adds the emitted passkey migration and updates admin instructions. The independent fresh-fixture check passed. Asset parity, golden tree/stdout and idempotency passed together. All three upgrade controls passed using a task-owned PostgreSQL instance on port 55482, configured before generated applications compiled; no shared database was reset.

Verification: tracer and topology 47 tests; tracer repeat 26 tests; opt-out 3 tests; enabled-feature contracts 51 tests; parity/golden/idempotency 40 tests; upgrades 3 tests. `mix sigra.fixture.rebless_golden --check` and `git diff --check` passed. Initial opt-out run exposed the source defects; the fixed retest passed. A targeted contract needed updating to inspect rendered output after feature gating and then passed. The owner verified the required Swoosh package before the isolated retry. No snapshots were recaptured; hosted and full-phase gates remain open for later plans.

## Deviations from Plan

- [Rule 1 - Bug] Gated disabled organization route helpers and disabled passkey confirmation/MFA controls at their source templates; added rendered confirmation controls. These additional source files are the proven owners of the failed opt-out checks.
- Preserved the historical contributor file as a pinned fixture, allowing the proof to run without requiring Git history in a checkout.

## Self-Check: PASSED

The task commits and created fixture were verified. No intentional stubs or new security surfaces were introduced.
