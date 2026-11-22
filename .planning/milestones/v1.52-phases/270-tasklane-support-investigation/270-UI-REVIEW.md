# Phase 270 — UI Review

**Audited:** 2026-11-21
**Baseline:** [270-UI-SPEC.md](./270-UI-SPEC.md), supplementing the Phase 269 design contract
**Screenshots:** Not captured; committed focused Playwright evidence was reused.
**Interaction captures:** off

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 3/4 | Task and named-case labels are clear; the required “Sparse activity” case is missing. |
| 2. Visuals | 4/4 | Production composition and responsive reflow are covered by committed browser assertions. |
| 3. Color | 4/4 | Phase 270 leaves the production palette and native Storybook shell unchanged. |
| 4. Typography | 4/4 | The product fonts and existing type scale remain in use. |
| 5. Spacing | 4/4 | Production spacing and control dimensions remain unchanged. |
| 6. Experience Design | 3/4 | Alice’s journey and distinct outcomes work; one contracted stress case is not discoverable. |

**Overall: 22/24**

No blocker was found in the focused Tasklane journey. One non-blocking UI-SPEC gap remains: a named Sparse activity case is absent.

---

## Top 3 Priority Fixes

1. **Add a named Sparse activity review case and label the Long identity stress case** — reviewers cannot navigate to one of the contract’s repeatable stress cases, and the long-identity specimen is only described inline — add an explicit native Storybook link/case backed by the existing production owner and fixture.

No other material UI fixes were identified.

---

## Detailed Findings

### Pillar 1: Copywriting (3/4)

- **WARNING — incomplete stress-case labels:** the contract calls for named “Long identity,” “Sparse activity,” and “Dense results” cases. [support_controls.story.exs](../../../test/example/lib/example_web/storybook/support_controls.story.exs:43) names Dense results and explains that Alice’s display name is lengthened, but does not name Long identity; no Sparse activity entry exists in the catalog. The principal journey and outcome labels are otherwise specific: Alice in Acme, Dave locked and unconfirmed, Frank deletion scheduled, Zoe empty detail, and no-match filtered-empty results ([support_investigation.story.exs](../../../test/example/lib/example_web/storybook/support_investigation.story.exs:23)).
- **PASS — state labels are supported by source data:** Alice’s admin actor, Acme role, and audit times/order are described explicitly. Dave’s copy distinguishes the fixed May 14, 2026 09:10 UTC preview from the live mounted lock expiry ([tasklane.ex](../../../test/example/lib/example_web/storybook/tasklane.ex:36)). Frank’s deletion wording, Zoe’s empty detail, and the exact filtered no-match wording are also present.
- **PASS — false status labels are corrected:** the production helper now drops both `nil` and `false` conditions ([users_index_live.ex](../../../lib/sigra/admin/live/users_index_live.ex:427)); the rendered Users regression test checks expected pills on desktop and mobile, including no pills for a secured account ([admin_user_index_live_test.exs](../../../test/example/test/example_web/live/admin_user_index_live_test.exs:158)).

### Pillar 2: Visuals (4/4)

- **PASS — no parallel visual system:** Phase 270 evidence records that CSS and the native shell were unchanged. The fixtures use the production Users, User detail, audit, and status renderers; the detail excerpt uses the existing `sg-*` layout primitives ([tasklane.ex](../../../test/example/lib/example_web/storybook/tasklane.ex:241)).
- **PASS — reflow and long content:** committed Playwright assertions verify the desktop table at 1280/1024 px and mobile cards at 1023/390 px. The nine-row Dense results case retains the long identity inside the 390 px card without overflow (`review.spec.ts:349–380, 407–427`).

### Pillar 3: Color (4/4)

- **PASS — production theme preserved:** the Phase 270 dependency-boundary evidence records `css_changed: false` and `native_shell_changed: false` (`270-02-EVIDENCE.json`). The committed fidelity browser check continues to assert Light, Dark, and System token values and verifies that preview theme changes do not alter Storybook chrome (`review.spec.ts:234–279`).

### Pillar 4: Typography (4/4)

- **PASS — inherited type system:** no new font sizes, weights, or line heights are introduced by the Phase 270 contract or evidence. The existing fidelity check confirms Instrument Sans and Red Hat Mono load in the production preview (`review.spec.ts:210–220`); no typography styling change is recorded for this phase.

### Pillar 5: Spacing (4/4)

- **PASS — inherited spacing:** the phase leaves the existing `--sg-*` styles and control dimensions unchanged (`270-02-EVIDENCE.json`, `dependency_boundary`). The responsive assertions exercise both sides of the 1024 px production breakpoint, dense rows, and a narrow long-identity card without horizontal overflow (`review.spec.ts:349–380, 407–427`).

### Pillar 6: Experience Design (3/4)

- **PASS — ordinary journey is connected:** committed Playwright evidence follows Alice from the task-first entry through filtered Users, real detail, real audit, and back to the same encoded search. It checks stable seeded identity, Acme membership, separate Admin actor, audit order/time basis, and no impersonation (`review.spec.ts:384–491`; `270-02-EVIDENCE.json`, `task_2`).
- **PASS — named states remain distinct and actionable:** Dave shows the lock at the fixed preview time, while the mounted account resolves to the same ID/email as unconfirmed and has no active Locked pill. Frank retains the scheduled-deletion state; Zoe is a real user with empty panels; no-match uses the production filtered-empty renderer and opens the exact mounted search. Morgan’s organization route and generic global denial are covered by the reused Phase 270-01 browser evidence.
- **PASS — accessible controls and next steps:** role-based checks cover search, More filters, case links, excerpt links, and breadcrumbs; keyboard focus/Enter is exercised for the Users next step, focused axe scans pass for the Users surface, detail excerpt, Dave, and Zoe. Detail and audit breadcrumbs return to Alice’s original search. A separate Sparse activity case, as named in the contract, is the remaining discoverability gap.

---

## Files Audited

- `.planning/phases/270-tasklane-support-investigation/270-UI-SPEC.md`
- `.planning/phases/270-tasklane-support-investigation/270-01-EVIDENCE.json`
- `.planning/phases/270-tasklane-support-investigation/270-02-EVIDENCE.json`
- `.planning/phases/270-tasklane-support-investigation/270-01-SUMMARY.md`
- `.planning/phases/270-tasklane-support-investigation/270-02-SUMMARY.md`
- `test/example/priv/playwright/storybook/review.spec.ts`
- `test/example/priv/playwright/tests/admin-flow-org-admin.spec.ts`
- `test/example/lib/example_web/storybook/tasklane.ex`
- `test/example/lib/example_web/storybook/support_investigation.story.exs`
- `test/example/lib/example_web/storybook/support_controls.story.exs`
- `test/example/lib/example_web/storybook/dave_locked.story.exs`
- `test/example/lib/example_web/storybook/frank_scheduled.story.exs`
- `test/example/lib/example_web/storybook/zoe_empty.story.exs`
- `test/example/lib/example_web/storybook/no_matches.story.exs`
- `lib/sigra/admin/live/users_index_live.ex`
- `test/example/test/example_web/live/admin_user_index_live_test.exs`
