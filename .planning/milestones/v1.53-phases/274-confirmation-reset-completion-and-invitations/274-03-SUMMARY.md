---
phase: 274-confirmation-reset-completion-and-invitations
plan: "03"
subsystem: auth
tags: [invitations, phoenix, verified-routes, swoosh, ecto, postgresql]
requires:
  - phase: 274-01
    provides: Generated auth route conventions and confirmation token-page header pipeline.
  - phase: 274-02
    provides: Signed-token completion patterns and generated Core-mode contracts.
provides:
  - Atomic invitation claim, signup, membership, audit, and revocation behavior backed by PostgreSQL race tests.
  - Generated Organizations host runtime signing config, verified invitation URL, signup changeset, and mailer delivery.
  - Organizations golden mirror committed from a detached normalized render for Plan 274-06.
affects: [274-04, 274-06, generated-auth, invitations]
commits: 7
plan_head_before: 4416a6b4266c67efd43a7b9cd47e0e3a889ff6a1
plan_head_after: 2cf138a543155f8729c521ec9898877be459026c
actuals:
  tokens: 14178
  tasks: 3
  commits: 7
tech-stack:
  added: []
  patterns:
    - Claim and revalidate the exact invitation row before membership or user writes.
    - Resolve generated signing configuration at runtime and create acceptance links with host VerifiedRoutes.
key-files:
  created: []
  modified:
    - lib/sigra/organizations.ex
    - lib/sigra/organizations/invitations.ex
    - priv/templates/sigra.install/organizations/organizations.ex
    - priv/templates/sigra.install/core/emails.ex
    - priv/templates/sigra.install/organizations/organization_invitation_email.ex
    - test/sigra/organizations/invitations_test.exs
    - test/sigra/organizations/invitation_claim_atomicity_test.exs
    - test/sigra/install/features/organizations_test.exs
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp/organizations.ex
key-decisions:
  - Preserve the existing HMAC envelope, email comparison policy, and compatible legacy callback success values while claiming the current invitation row before writes.
  - Read the generated host endpoint secret at runtime and use the generated mailer, User schema, router, and verified route.
  - Serialize direct revocation with acceptance on the same invitation row and retain precise existing API errors.
patterns-established:
  - Separate-connection PostgreSQL tests use committed fixtures, explicit rendezvous, bounded waits, and scoped cleanup to prove both race orders.
  - Returned mailer errors cross the invitation dispatch boundary as sanitized failure classifications without logging credentials.
requirements-completed: [AUTHUI-07]
coverage:
  - id: D1
    description: Invitation acceptance and revocation serialize correctly; failed signup and rejected credentials leave persisted user and membership state unchanged.
    requirement: AUTHUI-07
    verification:
      - kind: integration
        ref: test/sigra/organizations/invitation_claim_atomicity_test.exs#PostgreSQL invitation claim and revocation races
        status: pass
      - kind: unit
        ref: test/sigra/organizations/invitations_test.exs#invitation API and callback contracts
        status: pass
    human_judgment: false
  - id: D2
    description: Generated Organizations hosts resolve runtime endpoint signing config, build verified invitation URLs, provide the generated signup changeset, and deliver through the host mailer in both Core modes.
    requirement: AUTHUI-07
    verification:
      - kind: unit
        ref: test/sigra/install/features/organizations_test.exs#generated invitation host wiring
        status: pass
      - kind: other
        ref: focused 124-test invitation, PostgreSQL, and generated-host mix test run
        status: pass
    human_judgment: false
  - id: D3
    description: The committed Organizations golden mirror is byte-identical to the normalized render from the detached Task 2 source commit.
    requirement: AUTHUI-07
    verification:
      - kind: other
        ref: git merge-base, exact-path commit check, git diff-tree --check, and git show | cmp for phase274_org_commit
        status: pass
    human_judgment: false
duration: 56min
completed: 2026-11-25
status: complete
---

# Phase 274 Plan 03: Confirmation, Reset Completion, and Invitations Summary

**Invitation claims now serialize acceptance and revocation in PostgreSQL, while generated hosts issue and deliver through runtime endpoint configuration.**

## Performance

- **Duration:** 56 minutes
- **Started:** 2026-11-25T23:56:04Z (first Task 1 commit)
- **Completed:** 2026-11-26T00:52:13Z
- **Tasks:** 3
- **Files modified:** 9

## Accomplishments

- Claimed and revalidated the exact invitation row before membership insertion or signup, then committed registration, confirmation, membership, accepted state, and audit together.
- Proved independent PostgreSQL acceptance and revocation ordering, one-winner acceptance, failed-signup rollback, and unchanged persisted state for rejected credentials.
- Wired generated Organizations to runtime endpoint signing configuration, Phoenix.VerifiedRoutes, the generated User registration changeset, and the generated host mailer. Returned delivery errors remain compatible with existing successful callback values and are logged without credentials.
- Refreshed and committed only the Organizations golden mirror from a detached candidate at the committed Task 2 source revision.

## Verification

- Task 1 and Task 2 RED evidence was accepted by the TDD evidence gate before implementation.
- Final focused verification passed: 124 invitation, PostgreSQL atomicity, and generated-host tests; mix format --check-formatted passed for the changed Elixir modules and contracts.
- git diff-tree --check passed for the implementation and mirror commits. The mirror commit changes exactly the Organizations wrapper path and its committed bytes match the detached normalized render.
- The detached renderer used locked dependencies and completed the full normalized golden writer. Other candidate changes were left in the disposable render and never copied to the shared checkout.

## Task Commits

1. **Task 1: Protect the invitation claim and signup on PostgreSQL** — 8b838a643 (test), e467f3f61 (test), cd3cd35bb (test), fdddaf273 (fix).
2. **Task 2: Wire the generated Organizations wrapper and mailer** — caaabc58d (test), 9c8ef06f0 (feat).
3. **Task 3: Commit the generated Organizations wrapper mirror** — 2cf138a54 (chore).

## Plan 274-06 Mirror Handoff

- phase274_org_render_revision: 080b6deb538cc74fc1fdec55d055a47a19303fb2
- phase274_org_commit: b10c5a23a93c7ee5a31463159ae448607736eec4
- phase274_org_fixture: test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp/organizations.ex
- Prior render provenance: revision 9c8ef06f0aa4203c54fb747c5baa3548f9f9511f, mirror commit 2cf138a543155f8729c521ec9898877be459026c.
- The corrected file passed the ancestry, exact-path allowlist, whitespace, and byte-parity checks against a detached render at the current source revision. The render changed 10 golden files; only the Organizations wrapper was copied here, leaving the remaining golden refresh to Plan 274-05.

## Files Created/Modified

- lib/sigra/organizations.ex — Makes the validated config accessor overridable and routes invitation operations through its runtime value.
- lib/sigra/organizations/invitations.ex — Serializes acceptance and revocation and propagates sanitized mail delivery outcomes.
- priv/templates/sigra.install/organizations/organizations.ex — Adds host runtime signing, verified URL, mailer, and registration callbacks.
- priv/templates/sigra.install/core/emails.ex and priv/templates/sigra.install/organizations/organization_invitation_email.ex — Deliver one generated invitation email and keep the reference fragment aligned.
- test/sigra/organizations/invitations_test.exs and test/sigra/organizations/invitation_claim_atomicity_test.exs — Cover API behavior, rollback, and separate-connection PostgreSQL races.
- test/sigra/install/features/organizations_test.exs — Covers both Core compositions and runtime host wrapper behavior.
- test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp/organizations.ex — Captures the normalized generated wrapper.

## Decisions Made

- Kept the current email identity comparison and HMAC envelope. The transaction uses the currently claimed row for its identity and role.
- Used the generated endpoint configuration at runtime instead of requiring a compile-time fixture secret.
- Kept successful mail callback return values compatible while exposing returned delivery errors to the dispatch boundary.

## Deviations from Plan

### Auto-fixed Issues

**1. Rule 1 — Kept audit writes distinct in the acceptance Multi**
- **Found during:** Task 1
- **Issue:** When the audit schema is enabled, the existing generic audit step name collides with the new invitation acceptance audit step in the transaction.
- **Fix:** Gave the acceptance audit its own Multi step and added coverage that both audit events remain in the transaction.
- **Files modified:** lib/sigra/organizations/invitations.ex, test/sigra/organizations/invitations_test.exs
- **Verification:** The invitation and PostgreSQL contracts passed in the 124-test focused run.
- **Committed in:** fdddaf273

**2. Rule 1 — Made the PostgreSQL race fixture safe to rerun**
- **Found during:** Task 1
- **Issue:** A deterministic fixture identity could collide with rows left by an interrupted run.
- **Fix:** Added a UUID suffix to the test identity while keeping assertions scoped to the fixture rows.
- **Files modified:** test/sigra/organizations/invitation_claim_atomicity_test.exs
- **Verification:** The separate-connection race and scoped cleanup contracts passed.
- **Committed in:** fdddaf273

**Total deviations:** 2 correctness and test-reliability fixes. **Impact:** Both preserve the planned transaction behavior and make its audit and race proofs reliable.

## Issues Encountered

- Hex initially tried to persist its registry under the user-level ~/.hex path, outside the writable project roots. Re-ran the detached render with a temporary HEX_HOME under /private/tmp; locked dependency resolution and the normalized writer then completed.
- Generated compile-contract tests continue to emit warnings for unrelated auth-policy methods absent from their test stub modules. The focused suite passed; these stub warnings were outside this plan's changes.

## Follow-up Host Contract Correction

- Full-suite execution exposed generated host contract mismatches: the generated User registration changeset takes a User struct and attributes, the reset LiveView error clause needed to match only changesets, and the passkeys-off confirmation controller/HTML needed to omit passkey-only bindings and fields.
- Corrected those contracts and updated the passkey-primary-login regression expectation for owner-bound confirmation redemption in commit `080b6deb5`.
- Re-rendered the Organizations wrapper at `080b6deb538cc74fc1fdec55d055a47a19303fb2` and committed only that exact fixture path in `b10c5a23a93c7ee5a31463159ae448607736eec4`; `git show | cmp`, ancestry, exact-path, and `git diff-tree --check` all passed.
- Follow-up verification passed formatting checks and focused generated organizations, reset, passkey-primary, passkeys-opt-out, vault-promotion, and invitation contracts (125 tests across the final combined run, plus separate opt-out and vault-promotion checks).

## User Setup Required

None - no external service configuration is required.

## Next Phase Readiness

Plan 274-04 can verify this generated wrapper in an untouched installed host, including actual host mail delivery and signup. That runtime smoke remains assigned to 274-04; no user action is needed for this plan.

---
*Phase: 274-confirmation-reset-completion-and-invitations*
*Completed: 2026-11-25*

## Self-Check: PASSED

The summary exists and all seven task commits are ancestors of HEAD. The mirror commit changes only the declared Organizations fixture path.
