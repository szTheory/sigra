---
phase: quick-261220-p8i
plan: 01
subsystem: admin-ui
tags: [storybook, admin, audit, css, playwright, exunit]

requires:
  - phase: quick-261220-nc4
    provides: reviewer-facing Storybook copy and the reviewer-copy rule
  - phase: quick-261220-ith
    provides: the Suspected Compromise flow and Tasklane review fixtures

provides:
  - A Suspected Compromise story whose Users row, audit feed, and sessions describe the same two sign-ins
  - Date tokens that never break inside their value on admin list/detail/session surfaces
  - Copyable anchor links on every built user-flow step heading
  - Card-free audit filters using the Users visual style and a native <details> disclosure
  - A tone-row edge painted with an inset shadow so the audit header ground has no stripe
  - An impersonation badge that only appears when it adds information

affects: [admin-ui, storybook, audit-explorer]

actuals:
  tokens: 17855
  tasks: 5
  commits: 6

tech-stack:
  added: []
  patterns:
    - "Shared fixture instant: one module attribute feeds the Users row, audit feed, and current session"
    - "Tone edge as inset box-shadow instead of a collapsed table border"
    - "Native CSS-only <details> disclosure for advanced filters (no phx-click, no open-state assign)"
    - "Second audit pill exists only to add information the action label lacks"

key-files:
  created:
    - test/sigra/admin/audit/presenter_test.exs
  modified:
    - test/example/lib/example_web/storybook/tasklane.ex
    - test/example/lib/example_web/storybook/user_flows/support_investigations/suspected_compromise.story.exs
    - test/example/lib/example_web/storybook/user_flows/support_investigations/sign_in_investigation.story.exs
    - test/example/lib/example_web/storybook/screens/user_audit.story.exs
    - test/example/test/storybook_tasklane_contract.exs
    - lib/sigra/admin/audit/presenter.ex
    - lib/sigra/admin/components.ex
    - lib/sigra/admin/live/users_index_live.ex
    - lib/sigra/admin/live/user_show_live.ex
    - lib/sigra/admin/live/user_sessions_live.ex
    - lib/sigra/admin/live/organization_live.ex
    - lib/sigra/admin/live/audit_user_live.ex
    - lib/sigra/admin/live/audit_index_live.ex
    - priv/templates/sigra.install/admin/sigra_admin.css
    - test/example/priv/static/assets/sigra_admin.css
    - test/fixtures/install_golden/tree/priv/static/assets/sigra_admin.css
    - test/example/priv/static/storybook/assets/review.css
    - test/example/priv/playwright/storybook/review.spec.ts
    - test/example/priv/playwright/tests/admin-audit.spec.ts
    - test/example/priv/playwright/tests/admin-flow-org-admin.spec.ts
    - test/example/priv/playwright/tests/admin-design.spec.ts
    - test/example/priv/playwright/tests/admin-checkpoints.spec.ts
    - test/example/lib/example_web/live/admin/design_gallery_live.ex
    - test/sigra/admin/components_test.exs
    - test/sigra/brand/css_contract_test.exs
    - test/example/test/example_web/live/admin_user_index_live_test.exs
    - guides/reference/admin-design-contract.md

key-decisions:
  - "Alice's 09:07 sign-in is one module attribute feeding the Users row, the audit feed, and the current session"
  - "The suspicious sign-in is the product's own security.suspicious_login event, labelled Suspicious sign-in detected"
  - "Audit filters keep Action prefix in the always-visible primary row; the remaining fields move into a native <details>"
  - "The tone edge is an inset box-shadow so the collapsed-border layout shift (and the header stripe) disappears"
  - "The Impersonation badge is set only for cross-actor actions that are not themselves admin.impersonation.* events"

patterns-established:
  - "Fixture coherence: one shared instant, many surfaces"
  - "Native disclosure over LiveView state for advanced filters"
  - "Badge only when it carries information the label lacks"

requirements-completed: []

coverage:
  - id: D1
    description: "Suspected Compromise story is internally coherent: Users row, audit feed, and sessions describe Alice's 09:07 and 07:10 sign-ins, and the flow names the New Sign-In Detected email"
    verification:
      - kind: e2e
        ref: "playwright:storybook/review.spec.ts#review suspected compromise: scope the response and verify the sessions"
        status: pass
      - kind: unit
        ref: "test/example/test/storybook_tasklane_contract.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "No date wraps inside its value on the Users list, audit rows, detail/session tables, or invite line, with rendered text unchanged"
    verification:
      - kind: integration
        ref: "test/example/test/example_web/live/admin_user_index_live_test.exs#activity and registration dates stay on one line without changing their text"
        status: pass
      - kind: unit
        ref: "test/sigra/admin/components_test.exs#audit_row compact variant renders characterization bytes faithfully"
        status: pass
    human_judgment: false
  - id: D3
    description: "Every built-flow step heading is a copyable anchor link that underlines on hover/focus and lands on its step"
    verification:
      - kind: e2e
        ref: "playwright:storybook/review.spec.ts#review support flow: show each step with its production screen"
        status: pass
      - kind: e2e
        ref: "playwright:storybook/review.spec.ts#review suspected compromise: scope the response and verify the sessions"
        status: pass
    human_judgment: false
  - id: D4
    description: "Neither audit page paints its filters as a card; both use the Users style with a native More filters disclosure and no phx-click or open-state assign"
    verification:
      - kind: e2e
        ref: "playwright:tests/admin-audit.spec.ts#global investigation and org-scoped per-user export keep filter semantics aligned"
        status: pass
      - kind: e2e
        ref: "playwright:tests/admin-flow-org-admin.spec.ts#org audit empty state renders when date filter matches no events"
        status: pass
      - kind: integration
        ref: "test/example/test/example_web/live/admin_audit_index_live_test.exs"
        status: pass
    human_judgment: false
  - id: D5
    description: "The audit table header ground reaches the panel's left edge and tone rows still show their tone"
    verification:
      - kind: e2e
        ref: "playwright:storybook/review.spec.ts#review suspected compromise: scope the response and verify the sessions (header-ground geometry)"
        status: pass
      - kind: unit
        ref: "test/sigra/brand/css_contract_test.exs#a tone row paints its edge with an inset shadow instead of a collapsed border"
        status: pass
    human_judgment: false
  - id: D6
    description: "Each audit event renders one action pill; the Impersonation badge appears only for cross-actor actions that are not admin.impersonation.* events; no status pill renders a bare letter glyph"
    verification:
      - kind: unit
        ref: "test/sigra/admin/audit/presenter_test.exs"
        status: pass
      - kind: unit
        ref: "test/sigra/admin/components_test.exs#audit_row renders one pill and no tone for an impersonation event row"
        status: pass
      - kind: unit
        ref: "test/sigra/brand/css_contract_test.exs#the info tone carries no bare-letter glyph while the base non-colour cue stays"
        status: pass
    human_judgment: false

duration: ~3h
completed: 2026-12-20
status: complete
---

# Quick 261220-p8i: Storybook review batch 2 Summary

**The Suspected Compromise story now describes the sign-ins it claims, dates stay whole, flow steps are permalinks, audit filters read like Users, the header stripe is gone, and the impersonation badge only says something new**

## Performance

- **Duration:** ~3h (dominated by host load, not implementation)
- **Started:** 2026-12-20T18:20:00Z (approx)
- **Completed:** 2026-12-20T19:50:00Z (approx)
- **Tasks:** 5/5
- **Files modified:** 28 (559 insertions, 157 deletions)

## Accomplishments

- Alice's Users row now reports `Last activity: 2026-05-14 09:07`, the audit feed carries the 09:07 and 07:10 sign-ins plus the `security.suspicious_login` alert, and the flow names the New Sign-In Detected email as where her report came from. The shared instant is one module attribute feeding the Users row, the audit feed, and the current session.
- Date values are wrapped in the existing `sg-nowrap` utility on the Users list (desktop and mobile), audit rows, detail and sessions tables, and the invite line, with rendered text byte-identical to before.
- Every step heading in both built flows is an `<a href="#step-id">` permalink that underlines on hover/focus; `scroll-margin-block-start` keeps a jumped-to step off the viewport edge.
- Both audit forms dropped `.sg-filter-panel`: they use the card-free `sg-stack` surface with `role="search"`, an `sg-search-row` primary row holding Action prefix, and a native CSS-only `<details>` "More filters" disclosure. No `phx-click`, no new assign.
- The tone edge is now `box-shadow: inset 3px 0 0 <token>`, so the sticky header's ground reaches the panel's left edge (measured delta 0px) and tone rows still show their tone.
- The info-tone `::before` glyph was removed, and the second audit pill now appears only for cross-actor actions that are not themselves `admin.impersonation.*` events. Start/stop rows render one pill and no info tint.

## Task Commits

Each task was committed atomically:

1. **Task 1: Make the Suspected Compromise story describe sign-ins that exist** - `1575fbf82` (feat)
2. **Task 2: Keep dates on one line and link each flow step heading** - `4034d62c9` (fix)
3. **Task 3: Take the audit filters out of the card** - `881794e5e` (fix)
4. **Task 4: Header stripe, disclosure styling, and the info glyph** - `2336ca806` (fix)
5. **Task 5: Make the impersonation badge carry information** - `d974093f9` (fix)
6. **Follow-up: Open the audit filter disclosure in the storybook area checks** - `296fd621e` (test)

Plan head before: `e2dd14c8d479c86a73fed18f5ace3813ed313ad1`
Plan head after: `296fd621ec81333dedd7b98a226cc89e5f916ac8`

## Files Created/Modified

- `test/example/lib/example_web/storybook/tasklane.ex` - shared sign-in instant, last-activity fixture, recent audit events
- `test/example/lib/example_web/storybook/user_flows/support_investigations/suspected_compromise.story.exs` - coherent story copy and heading permalinks
- `test/example/lib/example_web/storybook/user_flows/support_investigations/sign_in_investigation.story.exs` - heading permalinks
- `test/example/lib/example_web/storybook/screens/user_audit.story.exs` - audit story doc
- `test/example/test/storybook_tasklane_contract.exs` - updated fixed audit facts (deviation)
- `lib/sigra/admin/audit/presenter.ex` - suspicious-login label and the refined badge rule
- `lib/sigra/admin/components.ex` - `sg-nowrap` on audit timestamps
- `lib/sigra/admin/live/users_index_live.ex` - date part helpers and nowrap markup
- `lib/sigra/admin/live/user_show_live.ex`, `user_sessions_live.ex`, `organization_live.ex` - nowrap dates
- `lib/sigra/admin/live/audit_user_live.ex`, `audit_index_live.ex` - card-free filter form with a native disclosure
- `priv/templates/sigra.install/admin/sigra_admin.css` (+ example and golden copies) - tone shadow, disclosure rules, info-glyph removal, stamp 3
- `test/example/priv/static/storybook/assets/review.css` - heading permalink styling
- `test/example/priv/playwright/storybook/review.spec.ts` - story coherence, heading links, header geometry
- `test/example/priv/playwright/tests/admin-audit.spec.ts`, `admin-flow-org-admin.spec.ts` - disclosure-aware comments/opening
- `test/example/priv/playwright/tests/admin-design.spec.ts`, `admin-checkpoints.spec.ts` - cross-actor badge expectations
- `test/example/lib/example_web/live/admin/design_gallery_live.ex` - info board is a cross-actor row
- `test/sigra/admin/components_test.exs`, `test/sigra/brand/css_contract_test.exs`, `test/example/test/example_web/live/admin_user_index_live_test.exs` - pinned behaviour
- `test/sigra/admin/audit/presenter_test.exs` - new badge-rule coverage
- `guides/reference/admin-design-contract.md` - refined badge rule note

## Decisions Made

- **One shared sign-in instant.** `@alice_current_sign_in_at` feeds `fixture_last_active_at(:alice)`, the recent audit events, and the current session offset, so the three surfaces cannot drift.
- **The product's own suspicious-login event.** `security.suspicious_login` with outcome `failure` is what `Sigra.SuspiciousLogin` emits, and the presenter now labels it "Suspicious sign-in detected".
- **Action prefix stays primary.** It is the field both audit pages already expose first and both `admin-audit.spec.ts` call sites fill directly; only the remaining fields move into the disclosure.
- **Export CSV keeps its own small action row.** The primary row mirrors the Users search row (field + submit + clear); duplicating Apply/Clear in a second row would create two submit buttons and break the strict-mode browser selectors.
- **Badge means information, not repetition.** `impersonation?` still drives `actor_summary`; a separate `badge?` flag drives the pill, so start/stop rows keep their attribution without a redundant pill or blue tint.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Updated the fixed audit-fact contract script for the new feed**
- **Found during:** Task 1
- **Issue:** `test/example/test/storybook_tasklane_contract.exs` asserted a three-event feed; the planned change makes it six events and duplicates the `auth.login.success` action, so the old `Map.new` occurrence assertion also collapsed rows.
- **Fix:** Updated the expected action order, the occurrence list (now ordered pairs), the presenter order, the actor-summary index, and the detail recent-audit list.
- **Files modified:** `test/example/test/storybook_tasklane_contract.exs`
- **Verification:** `MIX_ENV=dev SIGRA_STORYBOOK=1 mix run --no-start test/storybook_tasklane_contract.exs` → 6/6 TAP tests pass.
- **Committed in:** `1575fbf82`

**2. [Rule 1 - Bug] Updated the journey-level audit order and row count**
- **Found during:** Task 1
- **Issue:** `review.spec.ts` pinned a three-item audit order and a three-row desktop audit table; the coherent feed has six events.
- **Fix:** Extended `TASKLANE_AUDIT_ORDER` and changed the row count to 6.
- **Files modified:** `test/example/priv/playwright/storybook/review.spec.ts`
- **Verification:** `review tasklane journey levels` browser test passes.
- **Committed in:** `1575fbf82`

**3. [Rule 1 - Bug] Removed LiveView-ready waits from static storybook frames**
- **Found during:** Task 1
- **Issue:** The new step-1/step-2 assertions waited for `[data-phx-parent-id].phx-connected`, but the Users and User Audit story iframes are static renders with no LiveView session.
- **Fix:** Wait on the results container/testid instead of a LiveView connection.
- **Files modified:** `test/example/priv/playwright/storybook/review.spec.ts`
- **Verification:** Suspected Compromise browser test passes.
- **Committed in:** `1575fbf82`

**4. [Rule 1 - Bug] Asserted the inset tone edge without relying on CSSOM ordering**
- **Found during:** Task 4
- **Issue:** The plan's `boxShadow.startsWith('inset 3px')` check fails because Chromium serializes computed shadows as `rgb(...) 3px 0px 0px 0px inset`.
- **Fix:** Assert the computed shadow contains `inset` and `3px` (and `borderLeftWidth === '0px'`) on a `tbody tr[data-tone]` row; the first audit row is untoned, so the plan's "first tbody tr td" target could never carry a tone.
- **Files modified:** `test/example/priv/playwright/storybook/review.spec.ts`
- **Verification:** Browser geometry proof passes; deterministic probe recorded delta 0 and `inset` shadow.
- **Committed in:** `2336ca806`

**5. [Rule 1 - Bug] Reverted unrelated install-golden churn**
- **Found during:** Task 4
- **Issue:** `mix sigra.fixture.rebless_golden` regenerated 11 unrelated golden files because the committed fixture is already stale on this reconciliation branch; the plan expected exactly one stylesheet.
- **Fix:** Kept only the `sigra_admin.css` golden change and restored the other regenerated files, keeping this task's diff to the intended stylesheet.
- **Files modified:** (reverted) `test/fixtures/install_golden/STDOUT.txt` and ten generated tree files
- **Verification:** `git status` lists exactly the stylesheet; the three CSS copies are byte-identical at stamp 3.
- **Committed in:** `2336ca806`

**6. [Rule 1 - Bug] Opened the new disclosure in the storybook area checks**
- **Found during:** the plan's full storybook lane
- **Issue:** The `audit_filter_panel` pattern stories render `AuditUserLive.filter_panel/1`; after Task 3 the advanced Outcome/Actor fields sit in a closed `<details>`, so `getByRole('combobox', { name: 'Outcome' })` and the Actor textbox were not found. The dense Users story doc assertion also still expected the pre-copy-sweep sentence.
- **Fix:** Click "More filters" before reading advanced fields in the three area checks, and assert the current dense Users doc copy.
- **Files modified:** `test/example/priv/playwright/storybook/review.spec.ts`
- **Verification:** `review controls`, `review Users areas`, and `review filter and result scenarios` all pass.
- **Committed in:** `296fd621e`

### Plan-versus-reality adjustments (verification scope)
- The plan's Task 5 browser commands use `--project=chromium`, but `admin-design.spec.ts` and `admin-checkpoints.spec.ts` are excluded from that project. The design lane was run on `admin-design-chromium` and the checkpoint lane on `admin-checkpoints-chromium`.
- With `SIGRA_PNG_COMPARE_SKIP=1`, the design board tests skip the whole test (including their DOM assertions), so the `board-audit_row` DOM contract was proven with a targeted probe against `/admin/_design` (3 rows, 1 toneless, 1 info, 1 risk, 2 info pills, 1 risk pill, 2 codes, `session.create` visible, info glyph empty).
- The checkpoint lane fails before reaching the user-audit checkpoint on a stale header expectation (`header` first must contain "Admin"; the topbar now renders the brand as an aria-hidden image). The Task 5 user-audit behaviour was proven with a targeted probe: two impersonation rows, one pill each, `data-tone` absent.

## Issues Encountered

- **Host saturation.** The machine ran unrelated workloads at load averages of 100-150 for much of the session, causing repeated 15s Playwright navigation/readiness timeouts. All such failures were re-run when load dropped and passed; no assertion failures were hidden by this.
- **Full storybook lane.** The plan's aggregate lane (`--grep-invert 'review disabled|review access'`) ran 20 tests: 14 passed, 6 failed. Three were Task-caused and are now fixed and green (`review controls`, `review Users areas`, `review filter and result scenarios` — `296fd621e`). Two were load timeouts that passed on re-run (`review primitive canvas`, `review tasklane journey levels`). One remains outside this work: `review mounted scope switcher` shows only the "Global" link after the trigger opens; the scope switcher was not touched here.
- **Pre-existing failures left untouched (out of scope):**
  - `test/sigra/install/asset_parity_test.exs` fails on `passkey_hooks.js` (template 5659 bytes vs example 5693 bytes). Both files are unmodified in this work; the drift is committed on the branch.
  - `admin-design-chromium` test "selected command rows and current tabs use the brand tokens in every theme" fails on a branding-link colour (`rgb(31,26,23)` vs expected `rgb(255,255,255)`); it touches no file changed here.
  - `admin-checkpoints` "captures curated admin review pages..." fails on the stale `Admin` header-text expectation described above.
  - Storybook `review mounted scope switcher` fails to show the org links after the trigger opens; the scope switcher is untouched by this work.
- **Dev compile-env port invariant.** Recompiling the example at a different `PORT` aborts `mix`; the stale `_build/dev/lib/example` was wiped before compiling at 4389, following the documented up.sh self-heal pattern.

## Expected Baseline Drift (not recaptured)

Per the plan and the darwin constraint, these CI-native PNG baselines are expected to drift and were **not** recaptured locally:

- design-gallery `board-audit_row`
- design-gallery `board-cfg-audit`
- admin-checkpoints `user-audit`

The `admin_design_recapture` job owns the `board-*` PNGs.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- All five review items are implemented and pinned by ExUnit, contract-script, and browser coverage.
- Before the milestone handoff, the three PNG baselines above need the CI recapture job; the stale header expectation in `admin-checkpoints.spec.ts` and the `passkey_hooks.js` parity drift are pre-existing and should be triaged separately.
- The Storybook review server can be restarted on 4389 for the owner's next pass.

## Self-Check: PASSED

- All six task commits are ancestors of HEAD (`1575fbf82`, `4034d62c9`, `881794e5e`, `2336ca806`, `d974093f9`, `296fd621e`).
- `test/sigra/admin/audit/presenter_test.exs` exists.
- This SUMMARY exists at the expected path.
