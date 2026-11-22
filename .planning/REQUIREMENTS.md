# Requirements: Sigra v1.52 Operator Storybook

**Defined:** 2026-11-21

**Core value:** Authentication that works out of the box with a clear path for Phoenix adopters.

**Approved scope:** [Operator Storybook brief](research/2026-11-21-v1.52-operator-storybook-proposal.md)

## v1.52 Requirements

### Review runtime

- [x] **STORY-01**: An example-only Phoenix Storybook starts on an opt-in, loopback development endpoint. It shows a production primitive, a full production Users screen, and a working link into the mounted product. The resolved dependency, native compilation and asset cost are recorded from the actual build.
- [x] **STORY-02**: The HTTP and connected preview preserve the example admin access boundary. A disabled review launch, including the Docker bind mode, exposes no catalog route, assets or live connection. The library package, production example and fresh generated host work without Storybook.
- [x] **STORY-03**: The preview loads the shipped admin CSS, Kiln fonts and marks, and preserves public `--sg-*` names. A real browser verifies Light, Dark and System behavior plus focus and reflow on the full Users preview. The Storybook shell retains its native styling.

### Tasklane support investigation

- [x] **TASK-01**: A reviewer can follow one platform-admin investigation from filtered Users through detail and per-user audit to the same search, with stable links to the underlying primitives, control groups, screen areas, screens and named cases. Each specimen renders a production component or screen excerpt, with direct links into mounted screens for routing and actions.
- [x] **TASK-02**: Alice's ordinary investigation uses consistent identities, role, organization and ordered audit facts throughout. Named variations show Dave locked and unconfirmed, Frank scheduled for deletion, Zoe's empty detail, and a separate no-match search. Fixed story timestamps and targeted layout stress cases make the states repeatable.
- [x] **TASK-03**: Mounted verification follows the audit breadcrumb back to the same filter without impersonation and establishes that Morgan can access the permitted organization and receives a generic denial without restricted fields on the global route.

### Verification and review

- [x] **REVIEW-01**: Focused checks verify fixture relationships, current CSS and browser assets, keyboard and accessibility basics, and the marked environment and behavior boundaries. Existing login, installs and product checks keep their ownership. Closeout identifies the exact integrated candidate and separates local checks from any hosted result.
- [x] **REVIEW-02**: A repeatable background launcher leaves the verified seeded catalog running for owner feedback. Open the ordinary experience in the owner's browser at closeout and provide direct links to the journey and high-value alternatives. Capture subsequent feedback by story, case, viewport, theme and source.

## Future Requirements

- **v1.53:** Prove prioritized generated authentication behavior and accessibility from a fresh host. [Generated-auth coverage](todos/pending/2026-07-28-w3-generated-auth-runtime-coverage-is-login-only.md)
- **v1.54:** Expand the operator catalog from feedback and retire redundant checks after the covered behavior has a verified owner. [UI process follow-up](todos/pending/2026-11-13-cut-ui-process-machinery-on-main.md)

## Out of Scope

| Item | Reason |
|------|--------|
| Additional adopters and broad state coverage | Use the first review to inform catalog expansion. |
| Legacy gallery removal, new screenshot matrix and parallel inventory | Preserve existing evidence owners while the pilot earns its place. |
| Public API changes, global dependency changes, production Storybook and copied host UI | Preserve the current Sigra contract and package boundary. |
| Release, tag and prior PR disposition | The v1.51 local closeout and hosted delivery have separate provenance and authority. |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| STORY-01 | Phase 269 | Complete |
| STORY-02 | Phase 269 | Complete |
| STORY-03 | Phase 269 | Complete |
| TASK-01 | Phase 270 | Complete |
| TASK-02 | Phase 270 | Complete |
| TASK-03 | Phase 270 | Complete |
| REVIEW-01 | Phase 271 | Complete |
| REVIEW-02 | Phase 271 | Complete |

Previous v1.51 records remain in the [closeout requirements](milestones/v1.51-REQUIREMENTS.md). The exact former live requirements file is retained in commit `6fa1c22b9` at `.planning/REQUIREMENTS.md`.
