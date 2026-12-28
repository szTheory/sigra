# Phase 270: Tasklane Support Investigation - Context

**Gathered:** 2026-11-21
**Status:** Ready for planning

<domain>
## Phase Boundary

Complete one platform-admin Tasklane support investigation in the verified dev Storybook and in mounted product checks. The work closes TASK-01 through TASK-03. The exact integrated-candidate closeout and opening the owner’s browser belong to Phase 271.

</domain>

<decisions>
## Implementation Decisions

- **D-01:** Use the approved Tasklane platform-admin support posture and one ordinary investigation of Alice and Acme. Connect Users search, detail, audit and return. Establish the equivalent read-only mounted route and the actual Morgan organization boundary. Keep end-user and operator identities distinct.
- **D-02:** Use one small deterministic fixture source and stable story links across primitives, groups, areas, screens and the whole job. Render production code and use the existing native Storybook shell and product preview assets. When a full detail or audit screen requires a bigger seam, render a production excerpt and provide an actual mounted link. Preserve auth, routes, assets and product/generator boundaries from Phase 269.
- **D-03:** Show Dave locked and unconfirmed, Frank scheduled for deletion, Zoe’s empty detail, and a separate no-match search. Keep normal data representative and name purposeful long, sparse or dense variants. Use consistent seed data and known audit-time evidence. Correct Alice’s inverted example-event offsets while retaining the product’s existing ingestion order and time semantics.
- **D-04:** Correct the observed production status defect at its narrow source and verify the negative and positive status labels on the real renderer. The boolean `false` is an absent pill condition, as is `nil`; timestamps and true conditions still add their pills. Preserve existing app and renderer contracts.
- **D-05:** Use mounted verification for actual audit navigation, original filter restoration, role scope and hidden fields. Static cases explain the outcome and next step. Retain existing browser ownership and test cheap source/fixture contracts before the focused browser runs. Preserve the earlier runtime security evidence on unchanged auth paths.

</decisions>

<code_context>
## Existing Code Insights

- Phase 269 verified the guarded loopback review, native shell, production iframe and stock-client behavior. Use those exact seams. [Verified runtime](../269-review-runtime-and-feasibility/269-VERIFICATION.md)
- `test/support/brand/catalog.ex` contains working literal render seams for `UsersIndexLive`, `UserShowLive` and `AuditUserLive`. Keep demo-only fixtures in the example and reuse production behavior as directly as possible.
- `test/example/lib/example/demo/seeds.ex` fixes the audit time base. Alice’s existing impersonation stop time subtracts more days than start, causing inverted chronology. The audit default sorts by `inserted_at`; preserve that product distinction when correcting seed event time.
- `lib/sigra/admin/live/users_index_live.ex` builds shared desktop/mobile status pills through `maybe_append/3`. Phase 269 observed contradictory pills in actual preview and mounted browser tests. [Product finding](../269-review-runtime-and-feasibility/269-01-SUMMARY.md#open-product-finding)
- `test/example/priv/playwright/tests/admin-flow-support-investigator.spec.ts` already covers the mounted path with impersonation. Add the direct audit breadcrumb return without impersonation. The existing `admin-flow-org-admin.spec.ts` covers the real permitted and denied organization boundary.

</code_context>

<specifics>
## Specific Ideas

See the [approved milestone brief](../../research/2026-11-21-v1.52-operator-storybook-proposal.md#first-review-scope) and the [runtime lessons](../../notes/2026-11-21-sigra-storybook-runtime-lessons.md). Keep the owner’s entry point centered on the support task and the few named cases worth examining.

</specifics>

<deferred>
## Deferred Ideas

The owner’s open Storybook review belongs at milestone closeout. Broader adoption cases, gallery retirement, new recurring evidence trees and unrelated CI changes stay in the rolling roadmap.

</deferred>
