---
phase: quick-261220-nc4
plan: 01
subsystem: ui
tags: [storybook, copy, tasklane, playwright, ui-review]
requires:
  - quick: 261220-ith
    provides: The Storybook catalog and the focused review browser checks
provides:
  - Product-language catalog copy across screens, areas, patterns, primitives, and named cases
  - FlowDraft render API that shows steps plus one human still-to-come line
  - One consistent load-failure line for every preview-data fallback
  - Durable reviewer-copy rule in the UI review lessons
affects: [storybook, admin-ui, ui-review]
actuals:
  tokens: 9900
  tasks: 2
  commits: 2
tech-stack:
  added: []
  patterns:
  - "Visible catalog copy describes the product and scenario; maintainer context lives in code comments or planning notes"
key-files:
  created: []
  modified:
  - test/example/lib/example_web/storybook/tasklane.ex
  - test/example/lib/example_web/storybook/flow_draft.ex
  - test/example/lib/example_web/storybook/screens/user_sessions/sessions.story.exs
  - test/example/lib/example_web/storybook/areas/user_detail/user_detail.story.exs
  - test/example/priv/playwright/storybook/review.spec.ts
  - .planning/notes/2026-11-22-ui-review-lessons.md
key-decisions:
  - "Replace build-note copy with product copy in place; keep every data-testid, id, heading, and control-flow path unchanged"
  - "Keep the audit ordering fact by rewording it to 'These events are shown newest first.' and aligning the one browser assertion that quoted the old sentence"
  - "Use 'This preview couldn't load its sample data.' everywhere, adding ', not an empty result' only where an empty state could be mistaken for a load failure"
  - "Move the five draft build notes into story-file comments instead of rendering them"
requirements-completed: []
coverage:
  - id: D1
    description: "Every visible catalog doc string, named-case description, excerpt heading/kicker, order sentence, and status-mark description reads as product copy"
    verification:
      - kind: e2e
        ref: "npm --prefix test/example/priv/playwright test -- --config=storybook/playwright.config.ts --grep 'review tasklane journey levels|review tasklane named cases' (2 passed, 58.5s)"
        status: pass
      - kind: other
        ref: "Task 1 prose grep gate (no banned maintainer phrases)"
        status: pass
    human_judgment: false
  - id: D2
    description: "Draft flows show 'What this flow will cover', the steps, and one human still-to-come line; no build notes render"
    verification:
      - kind: other
        ref: "cd test/example && SIGRA_STORYBOOK=1 ... mix compile --warnings-as-errors"
        status: pass
      - kind: other
        ref: "Task 2 copy grep gate (no 'Draft steps' / 'Previews to build')"
        status: pass
    human_judgment: false
  - id: D3
    description: "Every preview-data failure reads as a load failure, not an empty or denied result"
    verification:
      - kind: other
        ref: "Task 2 copy grep gate (no 'preview data issue' / 'fixture unavailable' / 'allowlisted')"
        status: pass
    human_judgment: false
  - id: D4
    description: "The durable reviewer-copy rule is recorded in the UI review lessons"
    verification:
      - kind: other
        ref: ".planning/notes/2026-11-22-ui-review-lessons.md item 4, 'Describe the product, not the preview.'"
        status: pass
    human_judgment: false
metrics:
  duration: 29min
  completed: 2026-12-20
status: complete
---

# Quick 261220-nc4: Storybook Copy Sweep Summary

**Catalog copy now describes Tasklane and each scenario in plain language, with build notes confined to code comments and every preview failure reading as one consistent load message.**

## Performance

- **Duration:** 29 min
- **Started:** 2026-12-20T16:52:16-05:00 (plan base `4c4cab8d`)
- **Completed:** 2026-12-20T17:21:02-05:00
- **Tasks:** 2
- **Files modified:** 34 unique paths across the two commits

## Accomplishments

- Rewrote every visible doc string across screens, areas, patterns, and primitives, plus the three named-case descriptions, the detail-excerpt kicker, the audit-excerpt heading, and the audit order sentence.
- Removed the `preview_work` argument from `FlowDraft.render/2`; the five draft flows now render "What this flow will cover", the steps, and "Screen previews for this flow are still to come." The former build notes live as `# Build note:` comments in their story files.
- Unified every preview-data fallback to "This preview couldn't load its sample data." with the empty-result distinction only on no-match, filtered, audit, and session surfaces.
- Recorded the reviewer-copy rule in the "Before showing the UI" list, linking the catalog source and the browser guard.

## Task Commits

1. **Task 1: Rewrite all visible story copy to product language** - `10b958083` (docs)
2. **Task 2: Unify fallback copy, retire the FlowDraft build-note render, and record the rule** - `cf7999946` (docs)

**Plan metadata:** not committed here; the orchestrator handles the docs commit.

## Files Created/Modified

- `test/example/lib/example_web/storybook/tasklane.ex` - Named-case copy and snapshot-time comment; excerpt kicker/heading; audit order sentence; unified named-case fallback; internal persona error messages.
- `test/example/lib/example_web/storybook/flow_draft.ex` - `render/2` with steps only and one human line.
- `test/example/lib/example_web/storybook/{area_story,top_bar_preview,sessions_screen_preview}.ex` - Unified load-failure copy.
- `test/example/lib/example_web/storybook/{screens,areas,patterns,primitives,user_flows}/**/*.story.exs` - Product-language docs, fallbacks, and draft build-note comments.
- `test/example/priv/playwright/storybook/review.spec.ts` - Audit-order assertion aligned with the new sentence.
- `.planning/notes/2026-11-22-ui-review-lessons.md` - New reviewer-copy lesson.

## Decisions Made

- Product copy replaced build-note copy in place; headings, ids, `data-testid`s, mounts, handlers, and route wiring are unchanged.
- The audit ordering fact is preserved as "These events are shown newest first." rather than dropped.
- Load failures use one sentence; the empty-result clause is added only where a blank result could otherwise be read as a genuine empty state.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Aligned the audit-order browser assertion with the planned copy**
- **Found during:** Task 2 (focused browser gate)
- **Issue:** `review.spec.ts:1187` asserted `tasklane-audit-time-basis` contained `login → start → stop`; the plan's required replacement of that paragraph makes the phrase absent, so the mandated test would fail.
- **Fix:** Assert `newest first` instead, which still proves the ordering statement renders. The ordered action list assertion is unchanged.
- **Files modified:** `test/example/priv/playwright/storybook/review.spec.ts`
- **Verification:** Focused browser run passes (2 passed).
- **Committed in:** `cf7999946`

**2. [Rule 2 - Missing critical functionality] Unified the named-case fallback in `tasklane.ex`**
- **Found during:** Task 2 (copy grep gate)
- **Issue:** `named_detail_story/2` still rendered "The allowlisted account could not be loaded. This is a preview data issue…", which the Task 2 gate forbids. The file was not in Task 2's listed files.
- **Fix:** Heading "Preview unavailable" and body "This preview couldn't load its sample data."
- **Files modified:** `test/example/lib/example_web/storybook/tasklane.ex`
- **Verification:** Task 2 grep gate returns no matches.
- **Committed in:** `cf7999946`

**3. [Rule 1 - Bug] Removed "allowlisted" from internal persona error messages**
- **Found during:** Task 2 (copy grep gate)
- **Issue:** Two developer-facing `ArgumentError` messages contained "allowlisted", which the naive copy gate matches even though they never render.
- **Fix:** "missing Tasklane persona" / "unsupported Tasklane persona"; control flow unchanged.
- **Files modified:** `test/example/lib/example_web/storybook/tasklane.ex`
- **Verification:** Grep gate clean; no test references the old messages.
- **Committed in:** `cf7999946`

---

**Total deviations:** 3 auto-fixed (1 blocking, 1 missing critical, 1 bug)
**Impact on plan:** All three follow directly from the plan's copy decisions and its own gates; no product behavior changed.

## Issues Encountered

- **Browser gate flaked under host load.** The first two focused runs failed with `page.goto … waiting until "load"` timeouts while the host load average was ~110 on 18 cores; the app server answered the same requests in 6–61 ms and the iframe URLs rendered "Audit for Alice" on direct fetch. A third attempt passed the named-cases test (37.0 s) and the journey test (39.8 s) individually, and the exact combined grep passed both in 58.5 s. The previously recorded LiveView bundle version mismatch / longpoll fallback remains the known pre-existing cause of this sensitivity.
- The verification server ran on `127.0.0.1:4392` as directed; `scripts/db/up.sh` reused the existing `sigra-db-jon-milestone-v1-52-operator-storybook-…` container, and `scripts/db/down.sh` removed it at the end.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- The catalog can be reviewed without maintainer-facing copy on every listed surface.
- No identifiers or named-case headings changed, so existing browser coverage stays valid.

---
*Quick: 261220-nc4*
*Completed: 2026-12-20*

## Self-Check: PASSED
