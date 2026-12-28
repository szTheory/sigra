---
phase: 275-signed-in-security-and-browser-evidence
plan: "05"
subsystem: auth
tags: [phoenix, installer, generated-host, playwright, ci-evidence]

requires:
  - phase: 275-04
    provides: generated MFA, passkey, session, and destructive-action browser coverage
provides:
  - source-bound sanitized receipts for all five local generated-host compositions
  - reconciled Phase 272 inventory for the no-Organizations admin boundary and Phase 275 auth coverage
  - global admin access without Organizations, with organization admin routes omitted
affects: [PROOF-05, generated-auth, installer]

actuals:
  tokens: 3600
  tasks: 1
  commits: 0

tech-stack:
  added: []
  patterns:
    - "Bind sanitized generated-host receipts to the exact source fingerprint and runner invocation."
    - "Keep global admin independent from Organizations while emitting organization routes only when that feature is enabled."

key-files:
  created:
    - .planning/phases/275-signed-in-security-and-browser-evidence/275-04-SUMMARY.md
    - .planning/phases/275-signed-in-security-and-browser-evidence/evidence/275-05/generated-public-auth-live-off-organizations-on-sigrapublicauthliveofforganizationsonnopdnu.json
    - .planning/phases/275-signed-in-security-and-browser-evidence/evidence/275-05/generated-public-auth-live-on-organizations-on-sigrapublicauthliveonorganizationsoncgj4dg.json
    - .planning/phases/275-signed-in-security-and-browser-evidence/evidence/275-05/generated-public-auth-controller-off-organizations-on-sigrapublicauthcontrollerofforganizationson0q9r2m.json
    - .planning/phases/275-signed-in-security-and-browser-evidence/evidence/275-05/generated-public-auth-controller-on-organizations-on-sigrapublicauthcontrolleronorganizationsongls8ny.json
    - .planning/phases/275-signed-in-security-and-browser-evidence/evidence/275-05/generated-public-auth-controller-off-organizations-off-sigrapublicauthcontrollerofforganizationsoffrrtyun.json
  modified:
    - .planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-INVENTORY.md
    - .planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-EVIDENCE.json
    - priv/templates/sigra.install/admin/router_injection.ex
    - priv/templates/sigra.install/core/create_audit_events.exs
    - lib/sigra/install/features/admin.ex
    - scripts/ci/generated-public-auth-results.py
    - scripts/ci/generated-public-auth-smoke.sh
    - test/example/priv/playwright/tests/generated-public-auth.spec.ts
    - test/sigra/install/features/admin_test.exs
    - test/sigra/install/generated_confirmation_ci_contract_test.exs
    - test/sigra/install/template_render_test.exs

key-decisions:
  - "Keep global /admin available in --no-organizations installs, pass organizations: nil to its LiveView scope, and omit organization-scoped admin routes."
  - "Add effective_user_id to the core audit migration only when Organizations is disabled; the Organizations migration remains its owner when enabled."
  - "Do not dispatch hosted CI from the broad dirty worktree; PROOF-05 stays open until a safe scoped delivery ref is available."

patterns-established:
  - "No-Organizations generated hosts prove the actual default-admin sign-in boundary, not only route topology."
  - "Historical failed receipts remain available while the latest passing receipts are added beside them."

requirements-completed: [AUTHUI-08, PROOF-04]

coverage:
  - id: D1
    description: "All five generated-host compositions pass with complete sanitized results bound to one source fingerprint."
    verification:
      - kind: integration
        ref: "evidence/275-05/ (five matrix receipts; 20, 20, 11, 10, and 1 passing scenarios)"
        status: pass
    human_judgment: false
  - id: D2
    description: "The generated-host matrix runs in the required hosted pull-request/push CI lane."
    requirement: PROOF-05
    verification:
      - kind: other
        ref: "Hosted CI was not dispatched because the current delivery branch contains broad mixed changes and has no safe scoped revision."
        status: unknown
    human_judgment: true
    rationale: "The owner must provide or select a safe scoped delivery ref before the required hosted gate can run; local receipts do not substitute for that gate."

duration: "~45m"
completed: 2026-11-28
status: halted
---

# Phase 275 Plan 05: Inventory and CI evidence summary

**The local generated-host matrix passes across all five compositions, and default global admin remains available when Organizations is disabled.**

## Accomplishments

- Added and validated five sanitized matrix receipts with one source fingerprint and no failed or skipped cases.
- Updated the Phase 272 inventory to distinguish global admin from organization-admin routes and to point at Phase 275 generated-host proof.
- Kept the default global `/admin` feature available without Organizations; omitted the organization pipeline and route scopes.
- Fixed the no-Organizations generated audit migration so authentication writes include `effective_user_id` even when the Organizations migration is absent.
- Added fresh-host proof that a persisted platform admin can sign in, reach `/admin`, and receives 404 for an organization-admin path.
- Preserved earlier failed receipts as historical diagnostics alongside the final passing receipts.

## Verification

- `git diff --check HEAD`, shell syntax, focused format checks, template rendering, admin-router tests, generated-auth contracts, and the generated-result parser fixture passed.
- Playwright discovery matched 20, 20, 11, 10, and 1 cases for the five configurations.
- The final sequential local matrix passed all five compositions. A first matrix run had one scheduled-deletion route timeout; the isolated reactivation slice passed and the single bounded full-matrix retry passed.
- The generated public-auth spec is already owned by the required `generated_admin_playwright_smoke` CI job in `spec-ownership.json` and `.github/workflows/ci.yml`.

## Hosted CI Gate

**Halted:** hosted PR/push CI was not dispatched. The current branch has broad mixed worktree changes, and there is no safe scoped delivery revision to send to the hosted lane. The local matrix is not represented as hosted evidence. The next action is for the owner to provide or select a safe scoped delivery ref; then run the existing required generated-host CI job and add its result without replacing these local receipts.

## Issues Encountered

- The first no-Organizations browser run exposed a missing audit column: the no-Organizations migration omitted `effective_user_id`, but a successful sign-in audit write requires it. The core migration now emits that column only when Organizations is disabled; the focused render test and fresh generated-host proof pass.
- The full admin feature test file still reports a byte-parity failure between the committed installer auth stylesheet and its example copy. That mismatch predates this work and is outside this route/migration change; the scoped router tests pass.

## Task Commits

No commits were created. The shared worktree contains broad existing changes, so this execution preserved them without staging or committing.

## Next Phase Readiness

**Local work is complete; Phase 275 remains halted at PROOF-05.** No user action is needed for local code or evidence. The owner acts next by selecting a safe scoped delivery ref for the hosted CI gate.
