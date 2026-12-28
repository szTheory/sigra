---
phase: 278-admin-shell-correctness
plan: "08"
subsystem: installer-contracts
tags: [installer, copy, compatibility]
status: complete
requires: [278-07]
provides: [installer-ownership-contracts, copy-inventory-reconciliation, frozen-css-compatibility]
affects: [278-09, 278-13]
tech-stack:
  added: []
  patterns: [lossless-inventory-serialization, exact-msgid-rename-ratchet]
key-files:
  modified:
    - test/sigra/templates/generator_emission_audit_test.exs
    - test/sigra/brand/frozen_surface_test.exs
    - test/support/brand/copy_inventory.ex
    - priv/templates/sigra.install/admin/sigra_admin.css
decisions:
  - Keep the previous release stylesheet fixture intact and exercise current copyable controls against it.
  - Record the Phase 274 recovery wording changes as exact source-to-destination msgid pairs.
metrics:
  duration: 5m
  completed: 2026-12-25
actuals:
  tasks: 3
  commits: 4
plan_head_before: f16e7c06dc62395b7558a5c8794346b413d51be1
plan_head_after: bfacc02496e0eb9dd54a594cd0f89bd46ee6d256
---

# Phase 278 Plan 08: Installer and Compatibility Contracts Summary

Installer ownership, copy inventories, and frozen CSS compatibility now match current generated behavior while retaining the existing safety gates.

The first installer run reproduced four failures. The core inventory contains 53 files, including the controller-mode registration template emitted by Core; the exhaustive layout manifest now includes it. Router is a host-owned Phoenix module, and scope assertions track the current session-bound arguments and typed denial. The tracer rerun passed 11 tests.

The copy run reproduced four failures: two stale inventories, relocated status-label anchors, and one banned term. The setting now says “email sign-in”; its obsolete banned-copy entry was removed without adding exceptions. Generated and raw-auth inventories were regenerated from sources. Raw tokens preserve trailing spaces and empty strings through lossless escapes, with round-trip controls. The inventory and copy contracts passed 115 tests.

The CSS and frozen-surface run reproduced four failures. The historical rename table moved to the milestone archive; seven later recovery-copy changes are checked by exact old/new source pairs. Four previously frozen selectors retain their original styling, and two emitted selectors are defined. The shipped and example stylesheets are byte-identical. The previous-release fixture remains unchanged; the browser proof now models actual copyable IP and timestamp buttons and their keyboard order. All 51 focused tests and the Chromium light/dark compatibility check passed. The initial sandboxed browser launch failed due to macOS process permissions; the isolated headless run passed outside the sandbox.

Final combined verification: 177 tests passed; format, diff whitespace, stylesheet parity, browser test listing, and browser compatibility checks passed. No image baselines were recaptured. Hosted CI and remaining phase gates stay open for later plans.

## Deviations from Plan

- [Rule 1 - Bug] Added lossless whitespace and empty-string encoding to inventory serialization because regenerated source tokens otherwise introduced trailing whitespace. The generated raw-auth fixture is an additional necessary output.
- Updated the existing browser compatibility fixture and added rendered component controls so its proof tracks the current session markup.

## Self-Check: PASSED

All task commits and changed files were verified locally. No new stubs or security surfaces were introduced.
