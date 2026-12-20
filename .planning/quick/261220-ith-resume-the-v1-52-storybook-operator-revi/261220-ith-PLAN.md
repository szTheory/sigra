---
phase: quick-261220-ith
plan: "01"
type: execute
wave: 1
depends_on: []
autonomous: true
requirements: []
files_modified:
  - test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-user-detail-admin-design-chromium.png
  - test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-user-detail-admin-design-dark.png
  - test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-user-detail-admin-design-mobile.png
  - test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-users-list-admin-design-chromium.png
  - test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-users-list-admin-design-dark.png
  - test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-users-list-admin-design-mobile.png
  - lib/sigra/admin/components.ex
  - lib/sigra/admin/live/audit_user_live.ex
  - lib/sigra/admin/live/branding_live.ex
  - lib/sigra/admin/live/index_live.ex
  - lib/sigra/admin/live/user_sessions_live.ex
  - lib/sigra/admin/live/user_show_live.ex
  - lib/sigra/admin/live/users_index_live.ex
  - lib/sigra/admin/scope_switcher.ex
  - priv/templates/sigra.install/admin/components/admin_shell.ex
  - priv/templates/sigra.install/admin/sigra_admin.css
  - guides/reference/admin-design-contract.md
  - guides/reference/admin-ui-principles.md
  - test/example/lib/example_web/components/admin_shell.ex
  - test/example/lib/example_web/live/admin/design_gallery_live.ex
  - test/example/lib/example_web/storybook/flow_draft.ex
  - test/example/lib/example_web/storybook/tasklane.ex
  - test/example/lib/example_web/storybook/sessions_screen_preview.ex
  - test/example/lib/example_web/storybook/area_story.ex
  - test/example/lib/example_web/storybook/primitive_frame.ex
  - test/example/lib/example_web/storybook/review.ex
  - test/example/lib/example_web/storybook/top_bar_preview.ex
  - test/example/lib/example_web/storybook/areas/user_detail/user_detail.story.exs
  - test/example/lib/example_web/storybook/screens/user_audit.story.exs
  - test/example/lib/example_web/storybook/screens/user_detail.story.exs
  - test/example/lib/example_web/storybook/screens/user_sessions/_user_sessions.index.exs
  - test/example/lib/example_web/storybook/screens/user_sessions/sessions.story.exs
  - test/example/lib/example_web/storybook/screens/user_sessions/revoke_session_confirmation.story.exs
  - test/example/lib/example_web/storybook/screens/user_sessions/revoke_all_confirmation.story.exs
  - test/example/lib/example_web/storybook/screens/user_sessions/after_revocation.story.exs
  - test/example/lib/example_web/storybook/screens/users/filtered_results.story.exs
  - test/example/lib/example_web/storybook/screens/users/no_matches.story.exs
  - test/example/lib/example_web/storybook/user_flows/support_investigation.story.exs
  - test/example/lib/example_web/storybook/user_flows/support_investigations/_support_investigations.index.exs
  - test/example/lib/example_web/storybook/user_flows/support_investigations/sign_in_investigation.story.exs
  - test/example/lib/example_web/storybook/user_flows/support_investigations/suspected_compromise.story.exs
  - test/example/lib/example_web/storybook/user_flows/support_investigations/blocked_sign_in.story.exs
  - test/example/lib/example_web/storybook/user_flows/support_investigations/organization_access.story.exs
  - test/example/lib/example_web/storybook/user_flows/support_investigations/reproduce_user_issue.story.exs
  - test/example/lib/example_web/storybook/user_flows/support_investigations/no_matching_account.story.exs
  - test/example/lib/example_web/storybook/user_flows/support_investigations/scheduled_deletion.story.exs
  - test/example/priv/playwright/storybook/review.spec.ts
  - test/example/priv/static/assets/sigra_admin.css
  - test/example/priv/static/storybook/assets/review.css
  - test/example/priv/static/storybook/assets/review.js
  - test/example/priv/playwright/tests/admin-checkpoints.spec.ts
  - test/example/priv/playwright/tests/admin-flow-platform-admin.spec.ts
  - test/example/priv/playwright/tests/admin-generated.spec.ts
  - test/example/priv/playwright/tests/admin-theme.spec.ts
  - test/example/priv/playwright/tests/admin-user-operations.spec.ts
  - test/example/test/example_web/admin_shell_test.exs
  - test/example/test/example_web/integration/phase_27_integration_test.exs
  - test/example/test/example_web/live/admin_audit_user_live_test.exs
  - test/example/test/example_web/live/admin_user_filters_live_test.exs
  - test/example/test/example_web/live/admin_user_index_live_test.exs
  - test/example/test/example_web/live/admin_user_sessions_live_test.exs
  - test/example/test/example_web/live/admin_user_show_live_test.exs
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/components/admin_shell.ex
  - test/fixtures/install_golden/tree/priv/static/assets/sigra_admin.css
  - test/sigra/admin/index_live_test.exs
  - test/sigra/install/features/admin_test.exs
  - test/example/README.md
  - .planning/notes/2026-11-22-ui-review-lessons.md
  - .planning/notes/sigra-support-investigation-flows.md
  - .planning/config.json
estimate:
  tokens: 30000
  raw_tokens: 42000
  tasks: 3
  confidence: low
must_haves:
  truths:
    - "The six board-* admin-design PNG baselines match HEAD exactly; no darwin capture is committed."
    - "The previously dirty admin and Storybook work is preserved in coherent local commits, and the tree is clean apart from the quick-task directory."
    - "The Suspected Compromise flow presents five real production-rendered screens in order: Users, User Audit, sessions list, revoke-all confirmation, and the session list after revocation."
    - "Every session preview reads the production UserSessionsLive renderer and its real confirmation copy; preview clicks never call the real revoke actions."
    - "The Storybook review browser check proves the new flow and the resulting session state."
  artifacts:
    - path: test/example/lib/example_web/storybook/screens/user_sessions/sessions.story.exs
      provides: "Multi-session production preview with both revoke controls"
    - path: test/example/lib/example_web/storybook/screens/user_sessions/revoke_all_confirmation.story.exs
      provides: "Production revoke-all confirmation dialog state"
    - path: test/example/lib/example_web/storybook/screens/user_sessions/after_revocation.story.exs
      provides: "Production empty-session state after revocation"
    - path: test/example/lib/example_web/storybook/user_flows/support_investigations/suspected_compromise.story.exs
      provides: "Five-step operator flow with real iframe previews"
    - path: test/example/priv/playwright/storybook/review.spec.ts
      provides: "Browser proof of the flow, dialog, and resulting session list"
  key_links:
    - from: test/example/lib/example_web/storybook/user_flows/support_investigations/suspected_compromise.story.exs
      to: test/example/lib/example_web/storybook/tasklane.ex
      via: "story_iframe_path/1 and preview_case/1 fixture projections"
    - from: test/example/lib/example_web/storybook/sessions_screen_preview.ex
      to: lib/sigra/admin/live/user_sessions_live.ex
      via: "render/1 and the @doc false confirm_action/2,3 copy seam"
    - from: test/example/priv/playwright/storybook/review.spec.ts
      to: test/example/lib/example_web/storybook/screens/user_sessions/sessions.story.exs
      via: "iframe.tasklane-flow-preview with step-titled iframes"
---

<objective>
Resume the v1.52 Storybook operator-review follow-up on branch `reconcile/v1.52-v1.53-local`: restore the CI-native design baselines, land the in-flight admin and Storybook work as coherent local commits, and build the Suspected Compromise investigation flow with real production-screen previews.
</objective>

<context>
@CLAUDE.md
@.planning/STATE.md
@.planning/notes/sigra-support-investigation-flows.md
@.planning/notes/2026-11-22-storybook-area-scenario-review.md
@.planning/notes/2026-11-22-ui-review-lessons.md
@test/example/README.md
@test/example/lib/example_web/storybook/user_flows/support_investigations/sign_in_investigation.story.exs
@test/example/lib/example_web/storybook/tasklane.ex
@lib/sigra/admin/live/user_sessions_live.ex

The working tree is intentionally dirty and is the work to land. Scope every path from a live `git status --porcelain` at execution time, not from a stale list. The six `board-*` admin-design PNGs were recaptured locally on darwin; project policy makes them CI-native (ubuntu `admin_design_recapture` lane), so they must be reverted, never recaptured or committed. `.planning/config.json` carries an intentional local runtime change and is committed last, alone.

The flow backlog says to start with Suspected Compromise. Its current file is only a `FlowDraft` outline. The production sessions surface is `Sigra.Admin.Live.UserSessionsLive`; no Storybook screen story or multi-session fixture exists for it yet. Build previews from the production renderer and fixture assigns, following the existing screen-story and `TopBarPreview.__using__/1` patterns; do not fake screenshots and do not let preview interactions reach real revoke actions.
</context>

<tasks>

<task type="auto">
  <name>Task 1: Restore the six CI-native admin-design baselines</name>
  <files>test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-user-detail-admin-design-chromium.png, test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-user-detail-admin-design-dark.png, test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-user-detail-admin-design-mobile.png, test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-users-list-admin-design-chromium.png, test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-users-list-admin-design-dark.png, test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-users-list-admin-design-mobile.png</files>
  <action>
Restore exactly the six modified board-* PNGs from HEAD with `git restore --source=HEAD -- <the six paths>`. Do not run the design lane, do not run `--update-snapshots`, and do not touch the committed admin-design spec or any other snapshot. This is a revert-only task: the baselines are produced by the ubuntu `admin_design_recapture` CI lane, and a darwin capture must never be committed. Confirm before reverting that the live `git status --porcelain` shows exactly those six `board-*` PNGs under `test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/`; if any other PNG or any admin-design spec file is dirty, stop and report the extra path instead of reverting it.
  </action>
  <verify>
    <automated>test -z "$(git status --porcelain -- 'test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-*.png')" && git diff --exit-code HEAD -- test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-user-detail-admin-design-chromium.png test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-user-detail-admin-design-dark.png test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-user-detail-admin-design-mobile.png test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-users-list-admin-design-chromium.png test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-users-list-admin-design-dark.png test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-cfg-users-list-admin-design-mobile.png</automated>
  </verify>
  <done>All six board-* PNGs match HEAD byte-for-byte and no board-* PNG appears in `git status`.</done>
</task>

<task type="auto">
  <name>Task 2: Land the in-flight admin and Storybook work as coherent commits</name>
  <files>lib/sigra/admin/components.ex, lib/sigra/admin/live/audit_user_live.ex, lib/sigra/admin/live/branding_live.ex, lib/sigra/admin/live/index_live.ex, lib/sigra/admin/live/user_sessions_live.ex, lib/sigra/admin/live/user_show_live.ex, lib/sigra/admin/live/users_index_live.ex, lib/sigra/admin/scope_switcher.ex, priv/templates/sigra.install/admin/components/admin_shell.ex, priv/templates/sigra.install/admin/sigra_admin.css, guides/reference/admin-design-contract.md, guides/reference/admin-ui-principles.md, test/example/lib/example_web/components/admin_shell.ex, test/example/lib/example_web/live/admin/design_gallery_live.ex, test/example/priv/static/assets/sigra_admin.css, test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/components/admin_shell.ex, test/fixtures/install_golden/tree/priv/static/assets/sigra_admin.css, test/example/priv/playwright/tests/admin-checkpoints.spec.ts, test/example/priv/playwright/tests/admin-flow-platform-admin.spec.ts, test/example/priv/playwright/tests/admin-generated.spec.ts, test/example/priv/playwright/tests/admin-theme.spec.ts, test/example/priv/playwright/tests/admin-user-operations.spec.ts, test/example/test/example_web/admin_shell_test.exs, test/example/test/example_web/integration/phase_27_integration_test.exs, test/example/test/example_web/live/admin_audit_user_live_test.exs, test/example/test/example_web/live/admin_user_filters_live_test.exs, test/example/test/example_web/live/admin_user_index_live_test.exs, test/example/test/example_web/live/admin_user_sessions_live_test.exs, test/example/test/example_web/live/admin_user_show_live_test.exs, test/sigra/admin/index_live_test.exs, test/sigra/install/features/admin_test.exs, test/example/lib/example_web/storybook/flow_draft.ex, test/example/lib/example_web/storybook/tasklane.ex, test/example/lib/example_web/storybook/area_story.ex, test/example/lib/example_web/storybook/primitive_frame.ex, test/example/lib/example_web/storybook/review.ex, test/example/lib/example_web/storybook/top_bar_preview.ex, test/example/lib/example_web/storybook/areas/user_detail/user_detail.story.exs, test/example/lib/example_web/storybook/screens/user_audit.story.exs, test/example/lib/example_web/storybook/screens/user_detail.story.exs, test/example/lib/example_web/storybook/screens/users/filtered_results.story.exs, test/example/lib/example_web/storybook/screens/users/no_matches.story.exs, test/example/lib/example_web/storybook/user_flows/support_investigation.story.exs, test/example/lib/example_web/storybook/user_flows/support_investigations/_support_investigations.index.exs, test/example/lib/example_web/storybook/user_flows/support_investigations/sign_in_investigation.story.exs, test/example/lib/example_web/storybook/user_flows/support_investigations/suspected_compromise.story.exs, test/example/lib/example_web/storybook/user_flows/support_investigations/blocked_sign_in.story.exs, test/example/lib/example_web/storybook/user_flows/support_investigations/organization_access.story.exs, test/example/lib/example_web/storybook/user_flows/support_investigations/reproduce_user_issue.story.exs, test/example/lib/example_web/storybook/user_flows/support_investigations/no_matching_account.story.exs, test/example/lib/example_web/storybook/user_flows/support_investigations/scheduled_deletion.story.exs, test/example/priv/playwright/storybook/review.spec.ts, test/example/priv/static/storybook/assets/review.css, test/example/priv/static/storybook/assets/review.js, test/example/README.md, .planning/notes/2026-11-22-ui-review-lessons.md, .planning/notes/sigra-support-investigation-flows.md, .planning/config.json</files>
  <precondition>A Postgres is reachable for the fast gates: `scripts/db/up.sh` has written `tmp/db.env` (source it) or a local Postgres answers on localhost:5432 with postgres/postgres. Root and `test/example` dependencies are fetched.</precondition>
  <action>
Preserve the in-flight work first, then gate it. Read the live `git status --porcelain` and `git diff --stat`, and confirm Task 1 left every board-* PNG clean. Stage with explicit paths only; never use `git add -A`, `git add .`, or a root-level `git add`, so the quick-task directory and any unrelated path stay out.

Create four commits in this order:
1. `refactor(admin): simplify admin chrome and page headers` — the admin UI simplification: `lib/sigra/admin/**`, `priv/templates/sigra.install/admin/**`, the mirrored `test/example/lib/example_web/components/admin_shell.ex`, `test/example/lib/example_web/live/admin/design_gallery_live.ex`, `test/example/priv/static/assets/sigra_admin.css`, the two `test/fixtures/install_golden/tree/**` counterparts, `guides/reference/admin-design-contract.md`, `guides/reference/admin-ui-principles.md`, the five modified `test/example/priv/playwright/tests/admin-*.spec.ts` files, and the modified admin ExUnit files under `test/example/test/example_web/`, `test/sigra/admin/index_live_test.exs`, and `test/sigra/install/features/admin_test.exs`.
2. `feat(storybook): split support investigation flows and add flow drafts` — every modified and untracked Storybook path under `test/example/lib/example_web/storybook/` (including the new `flow_draft.ex` and the whole new `user_flows/support_investigations/` directory and the deletion of `user_flows/support_investigation.story.exs`), plus `test/example/priv/playwright/storybook/review.spec.ts`, `test/example/priv/static/storybook/assets/review.css`, `test/example/priv/static/storybook/assets/review.js`, and `test/example/README.md`.
3. `docs(notes): record support investigation backlog and UI review lessons` — `.planning/notes/2026-11-22-ui-review-lessons.md` and the new `.planning/notes/sigra-support-investigation-flows.md`.
4. `chore(config): record the Claude GSD runtime and effort defaults` — `.planning/config.json` alone.

Do not stage or commit the six board-* PNGs, `.planning/quick/**`, or the plan file. After the commits, run the fast gates. If a gate fails, fix the smallest reproduced defect on the surface that owns it (admin lib, template plus its golden and example mirrors, or the example/storybook surface), keeping the design-token names, `sg-*` layers, theme behavior, and mirrored-copy parity intact, then commit the fix as its own commit. If a failure is pre-existing on `origin/main`, record it in the summary instead of expanding scope.
  </action>
  <verify>
    <automated>mix compile --warnings-as-errors && mix test test/sigra/admin test/sigra/install/features/admin_test.exs</automated>
    <automated>(cd test/example && MIX_ENV=test mix test test/example_web/admin_shell_test.exs test/example_web/live/admin_user_show_live_test.exs test/example_web/live/admin_user_sessions_live_test.exs test/example_web/live/admin_user_index_live_test.exs test/example_web/live/admin_user_filters_live_test.exs test/example_web/live/admin_audit_user_live_test.exs test/example_web/integration/phase_27_integration_test.exs)</automated>
    <automated>(cd test/example && SIGRA_STORYBOOK=1 SIGRA_EXAMPLE_BIND=127.0.0.1 PORT=4392 MIX_ENV=dev mix compile --warnings-as-errors)</automated>
    <automated>git status --porcelain -- . ':(exclude).planning/quick/**' > /tmp/tasklane-landed-status.txt && test ! -s /tmp/tasklane-landed-status.txt && git log -6 --format=%s > /tmp/tasklane-landed-commits.txt && test "$(grep -c -E '^(refactor\(admin\): simplify admin chrome and page headers|feat\(storybook\): split support investigation flows and add flow drafts|docs\(notes\): record support investigation backlog and UI review lessons|chore\(config\): record the Claude GSD runtime and effort defaults)$' /tmp/tasklane-landed-commits.txt)" = "4"</automated>
  </verify>
  <done>The admin simplification, Storybook flow scaffolding, planning notes, and runtime config are preserved in four coherent commits; the tree is clean apart from `.planning/quick/**`; both project compiles and the focused admin ExUnit suites pass; no board-* PNG is committed.</done>
</task>

<task type="auto">
  <name>Task 3: Build the Suspected Compromise flow from real production screens</name>
  <files>lib/sigra/admin/live/user_sessions_live.ex, test/example/lib/example_web/storybook/tasklane.ex, test/example/lib/example_web/storybook/sessions_screen_preview.ex, test/example/lib/example_web/storybook/screens/user_sessions/_user_sessions.index.exs, test/example/lib/example_web/storybook/screens/user_sessions/sessions.story.exs, test/example/lib/example_web/storybook/screens/user_sessions/revoke_session_confirmation.story.exs, test/example/lib/example_web/storybook/screens/user_sessions/revoke_all_confirmation.story.exs, test/example/lib/example_web/storybook/screens/user_sessions/after_revocation.story.exs, test/example/lib/example_web/storybook/user_flows/support_investigations/suspected_compromise.story.exs, test/example/priv/playwright/storybook/review.spec.ts, .planning/notes/sigra-support-investigation-flows.md</files>
  <precondition>A seeded `example_dev` database is reachable (source `tmp/db.env`, then export `PGDATABASE=example_dev`) and port 4389 is free, so the storybook review server can boot for the browser gate.</precondition>
  <action>
Make the production confirmation copy a single source of truth and build fixture-backed previews around it. In `lib/sigra/admin/live/user_sessions_live.ex`, add `@doc false def confirm_action(detail, :revoke_session, token)` and `@doc false def confirm_action(detail, :revoke_all_sessions)` returning the exact maps currently assembled in `handle_event/3` (same titles, copy from `revoke_session_copy/1` and `revoke_all_sessions_copy/1`, labels), and have both `open_revoke_*` handlers call them. This is a behavior-preserving seam, not a copy change; the existing copy assertions in `test/example/test/example_web/live/admin_user_sessions_live_test.exs` must stay green.

In `test/example/lib/example_web/storybook/tasklane.ex`, add two fixture cases, `:alice_sessions` and `:alice_sessions_after_revocation`, to `preview_case/1`, `preview_case_from_ids/2`, `mount_case/2`, and `seeded_keys_for_case/1` (both seed `[:admin, :alice]`). Both start from `mount_case(:alice, ids)` and add a `:sessions` key built from three synthetic `%Sigra.Session{}` rows at the fixed `@preview_now`: a standard session at `198.51.100.24` active 180 seconds ago, a standard session at `203.0.113.47` active 7,200 seconds ago (the unrecognized device), and a `:remember_me` session at `198.51.100.24` active 86,400 seconds ago. The after-revocation case drops the `203.0.113.47` row. Change `fixture_detail/2` to read `sessions: Map.get(projection, :sessions, [])` and to resolve its persona from `projection.subject.key` rather than the case key, so the new cases reuse Alice's persona. Add story paths `sessions`, `sessions_revoke_session`, `sessions_revoke_all`, and `sessions_after_revocation` pointing at `/storybook/screens/user_sessions/{sessions,revoke_session_confirmation,revoke_all_confirmation,after_revocation}`. Add `sessions_render/2` that calls `Sigra.Admin.Live.UserSessionsLive.render/1` with `admin_scope`, `current_scope`, `detail`, and `confirm_action` (default nil), `sessions_breadcrumbs/1` returning Users → Alice's email → Sessions, and `sessions_confirm_action/2` that builds the production confirm map for `:revoke_session` (the `203.0.113.47` session) or `:revoke_all_sessions` and returns nil when no session exists. Keep the database read limited to the seeded persona IDs; session rows are synthetic.

Add `test/example/lib/example_web/storybook/sessions_screen_preview.ex` as a `__using__(scenario: ..., title: ...)` macro following `TopBarPreview`: inject `use PhoenixStorybook.Story, :example`, an iframe `container` using the supplied title, `mount/3`, `render/1`, and `handle_event/3`. `mount` loads `:alice_sessions` (or `:alice_sessions_after_revocation` for the `:after_revocation` scenario), assigns `preview` and `confirm_action` (nil for `:sessions` and `:after_revocation`, the one-session map for `:revoke_session`, the all-sessions map for `:revoke_all`), and `page_title`. `render` wraps `Tasklane.sessions_render/2` in `AdminShell.admin_shell` with `storybook_preview`, the fixture scope, page title, and `Tasklane.sessions_breadcrumbs/1`, with an unavailable-fixture fallback that links back to the flow. `handle_event/3` must be local-only: decode the token for `open_revoke_session` and set the production confirm map, set the all-sessions confirm map for `open_revoke_all_sessions`, clear on `cancel_confirm`, and on `confirm_action` remove the matching token or every session from the assigned `detail.sessions` and clear the dialog. Never call `Sigra.Admin.Users.Actions`, `Sigra.Auth`, or any repo write from a preview.

Add the folder index `_user_sessions.index.exs` (`folder_name` "User Sessions"; entries "Active Sessions", "Revoke One Session", "Revoke All Sessions", "After Revocation" in that order) and four thin story files under `screens/user_sessions/` that `use ExampleWeb.Storybook.SessionsScreenPreview, scenario: ...` with unique iframe titles and a doc line stating the preview is local and the mounted `/admin/users/:id/sessions` route performs real revocation. The sessions story shows three active sessions with both "Revoke all sessions" and per-row "Revoke session" controls; the confirmation stories show the production dialog; the after-revocation story shows the production "No active sessions" empty state.

Rewrite `user_flows/support_investigations/suspected_compromise.story.exs` from `FlowDraft` into the five-step guide, modeled on `sign_in_investigation.story.exs`: `data-testid="tasklane-suspected-compromise"`, the intro list, and an ordered steps list named "Suspected compromise steps" with iframes from `Tasklane.story_iframe_path/1` carrying `data-tasklane-flow-preview`. Steps: (1) "Find Alice and confirm the account" using the Users screen; (2) "Compare recent sign-ins with the report" using the audit screen; (3) "Review the active sessions" using the sessions screen, naming the unrecognized `203.0.113.47` session and the one-device versus all-devices choice; (4) "Confirm the sessions that will end" using the revoke-all confirmation, stating that every active session ends immediately and Cancel leaves them untouched; (5) "Verify which sessions remain" using the after-revocation screen, stating that no sessions remain and every device must sign in again. Name the operator (a platform support operator with global admin access), the trigger (Alice reports an unrecognized sign-in), and the outcome. Keep a fixture-unavailable fallback. Do not change the other draft flows or `flow_draft.ex`.

Extend `test/example/priv/playwright/storybook/review.spec.ts` with `review suspected compromise: scope the response and verify the sessions`: open `/storybook/user_flows/support_investigations/suspected_compromise`, assert the five step titles in summary and headings, assert five `iframe.tasklane-flow-preview`, and inspect the frames. In the sessions frame assert the "Alice" heading, "3 active sessions", both IP addresses, one "Revoke all sessions" button, and three "Revoke session" buttons. In the confirmation frame assert the `dialog` with "Revoke all sessions?" and the copy that all sessions for Alice end immediately; click Cancel, assert the dialog disappears, then click "Revoke all sessions" in that frame and assert it reopens. In the after-revocation frame assert "No active sessions" and zero "Revoke session" buttons. Scroll each frame into view before asserting. Update the Suspected Compromise row in `.planning/notes/sigra-support-investigation-flows.md` to link the built flow and the new Screens → User Sessions cases, leaving the remaining rows as drafts.

Commit the result as `feat(storybook): build the suspected compromise investigation flow`.
  </action>
  <verify>
    <automated>(cd test/example && SIGRA_STORYBOOK=1 SIGRA_EXAMPLE_BIND=127.0.0.1 PORT=4392 MIX_ENV=dev mix compile --warnings-as-errors)</automated>
    <automated>scripts/db/up.sh && set -a && . tmp/db.env && set +a && export PGDATABASE=example_dev && (cd test/example && MIX_ENV=dev mix setup && (MIX_ENV=dev SIGRA_STORYBOOK=1 SIGRA_EXAMPLE_BIND=127.0.0.1 PORT=4389 mix phx.server >/tmp/tasklane-storybook.log 2>&1 & echo $! > /tmp/tasklane-storybook.pid)) && for i in $(seq 1 60); do curl -fsS http://127.0.0.1:4389/storybook >/dev/null 2>&1 && break; sleep 2; done && SIGRA_EXAMPLE_URL=http://127.0.0.1:4389 SIGRA_STORYBOOK_ASSET_RECORD=/tmp/tasklane-storybook-assets.json npm --prefix test/example/priv/playwright test -- --config=storybook/playwright.config.ts --grep-invert 'review disabled|review access'; status=$?; kill "$(cat /tmp/tasklane-storybook.pid)" 2>/dev/null; scripts/db/down.sh; exit $status</automated>
    <automated>set -a && . tmp/db.env && set +a && export PGDATABASE=example_dev && (cd test/example && (MIX_ENV=dev SIGRA_STORYBOOK=1 SIGRA_EXAMPLE_BIND=127.0.0.1 PORT=4389 mix phx.server >/tmp/tasklane-storybook.log 2>&1 & echo $! > /tmp/tasklane-storybook.pid)) && for i in $(seq 1 60); do curl -fsS http://127.0.0.1:4389/storybook >/dev/null 2>&1 && break; sleep 2; done && export SIGRA_STORYBOOK_ASSET_PATHS="$(jq -c . /tmp/tasklane-storybook-assets.json)" && SIGRA_EXAMPLE_URL=http://127.0.0.1:4389 npm --prefix test/example/priv/playwright test -- --config=storybook/playwright.config.ts --grep 'review access'; status=$?; kill "$(cat /tmp/tasklane-storybook.pid)" 2>/dev/null; scripts/db/down.sh; exit $status</automated>
    <automated>git status --porcelain -- . ':(exclude).planning/quick/**' > /tmp/tasklane-final-status.txt && test ! -s /tmp/tasklane-final-status.txt && test "$(git log -1 --format=%s)" = "feat(storybook): build the suspected compromise investigation flow"</automated>
  </verify>
  <done>The Suspected Compromise flow renders five production screens in order, the sessions previews read the real UserSessionsLive renderer and confirmation copy, preview interactions stay local, the browser check proves the multi-session list, the revoke-all dialog, and the empty result, and the work is committed with a clean tree.</done>
</task>

</tasks>

<threat_model>
## Trust boundaries

| Boundary | Description |
|---|---|
| storybook preview → production admin renderer | Fixture assigns cross into shipped admin markup and copy |
| storybook preview → admin write actions | Preview buttons emit LiveView events that must never reach real revocation |
| local darwin capture → committed baseline | A local screenshot must not enter the CI-native design lane |

## STRIDE register

ASVS level 1. Blocking threshold is high.

| Threat ID | Category | Component | Severity | Disposition | Mitigation Plan |
|---|---|---|---|---|---|
| T-quick-261220-ith-01 | Tampering | Session preview event handlers | high | mitigate | The preview module owns local-only `handle_event/3` clauses that edit assigned fixture sessions and never call `Sigra.Admin.Users.Actions`, `Sigra.Auth`, or a repo write. The browser check exercises cancel and reopen locally. |
| T-quick-261220-ith-02 | Information disclosure | Session fixtures and IP addresses | medium | mitigate | Use only synthetic personas and documentation ranges `198.51.100.0/24` and `203.0.113.0/24`; no real account data or personal details enter story or spec source. |
| T-quick-261220-ith-03 | Tampering | Admin-design PNG baselines | high | mitigate | Revert exactly the six modified board-* PNGs from HEAD, forbid local recapture, and gate on `git diff --exit-code` plus an empty board-* status before any commit. |
| T-quick-261220-ith-SC | Tampering | Package installation | low | accept | No package or dependency changes are authorized; the pinned Storybook and Playwright toolchain is reused. |
</threat_model>

<verification>
Scope audit. GOAL: the three requested outcomes (revert the six CI-native PNGs; land the in-flight admin/Storybook work; build Suspected Compromise with real production previews) map one-to-one to Tasks 1, 2, and 3. REQ: this is a quick task with no ROADMAP requirement IDs, so `requirements` is empty by design. RESEARCH: none exists or is needed; the patterns come from the committed sign-in flow, screen stories, `TopBarPreview`, and `UserSessionsLive`. CONTEXT: the owner constraints are honored — no PNG commit or recapture, no fake screenshots, fixture work named explicitly, product fixes limited to reproduced defects, and the example/storybook surface otherwise. Excluded by design: the five other draft flows, `flow_draft.ex`, the generated-host/auth surfaces, and any hosted CI from this reconciliation branch.
</verification>

<success_criteria>
- The six board-* admin-design PNGs match HEAD and are absent from `git status`.
- The dirty admin and Storybook work is preserved in four coherent local commits and the tree is clean apart from the quick-task directory.
- Suspected Compromise has five real production previews (Users, Audit, sessions, revoke-all confirmation, after revocation) with local-only interactions.
- The Storybook review browser check proves the flow, the dialog behavior, and the resulting empty session list, and the access check still passes.
- Both projects compile with warnings as errors and the focused admin ExUnit suites pass.
</success_criteria>

<output>
Create `.planning/quick/261220-ith-resume-the-v1-52-storybook-operator-revi/261220-ith-SUMMARY.md` with the commit list, gate results, fixture decisions, and any deferred findings.
</output>
