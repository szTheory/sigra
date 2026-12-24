---
phase: 278-admin-shell-correctness
verified: 2026-12-24T19:57:20Z
status: gaps_found
score: 25/30 must-haves verified
covered_files: [".github/workflows/ci.yml",".planning/phases/278-admin-shell-correctness/278-01-PLAN.md",".planning/phases/278-admin-shell-correctness/278-01-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-02-PLAN.md",".planning/phases/278-admin-shell-correctness/278-02-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-03-PLAN.md",".planning/phases/278-admin-shell-correctness/278-03-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-04-PLAN.md",".planning/phases/278-admin-shell-correctness/278-04-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-05-PLAN.md",".planning/phases/278-admin-shell-correctness/278-05-RECAPTURE.md",".planning/phases/278-admin-shell-correctness/278-05-SUMMARY.md",".planning/phases/278-admin-shell-correctness/278-UI-SPEC.md",".planning/phases/278-admin-shell-correctness/deferred-items.md","CHANGELOG.md","guides/reference/admin-design-contract.md","lib/sigra/admin/audit/presenter.ex","lib/sigra/admin/components.ex","lib/sigra/admin/live/audit_user_live.ex","lib/sigra/admin/live/user_sessions_live.ex","lib/sigra/admin/live/user_show_live.ex","lib/sigra/admin/live/users_index_live.ex","lib/sigra/install/features/admin.ex","lib/sigra/install/injector.ex","mix.exs","priv/templates/sigra.install/admin/admin_hooks.js","priv/templates/sigra.install/admin/app_js_admin_hooks_injection.js","priv/templates/sigra.install/admin/components/admin_shell.ex","priv/templates/sigra.install/admin/sigra_admin.css","priv/templates/sigra.install/core/audit_event.ex","priv/templates/sigra.install/core/user_session.ex","scripts/ci/admin-acceptance-smoke.sh","test/example/assets/js/admin_hooks.js","test/example/lib/example_web/components/admin_shell.ex","test/example/lib/example_web/components/demo_bar.ex","test/example/lib/example_web/components/layouts/root.html.heex","test/example/priv/playwright/snapshot-allowlist","test/example/priv/playwright/snapshot-allowlist-design","test/example/priv/playwright/storybook/review.spec.ts","test/example/priv/playwright/tests/admin-generated.spec.ts","test/example/priv/playwright/tests/admin-theme.spec.ts","test/example/priv/static/assets/js/app.js","test/example/priv/static/assets/sigra_admin.css","test/example/test/example_web/admin_shell_test.exs","test/example/test/example_web/catalog_test.exs","test/example/test/example_web/components/demo_bar_test.exs","test/fixtures/brand/copy-inventory/generated.tsv","test/fixtures/brand/copy-inventory/library.tsv","test/fixtures/install_golden/STDOUT.txt","test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/components/admin_shell.ex","test/fixtures/install_golden/tree/priv/static/assets/sigra_admin.css","test/sigra/admin/components_test.exs","test/sigra/install/asset_parity_test.exs","test/sigra/install/features/admin_hooks_js_test.exs","test/sigra/install/features/admin_js_test.exs","test/sigra/install/features/admin_test.exs","test/sigra/install/features/passkeys_js_test.exs","test/sigra/install/injector_test.exs"]
covered_digest: "v4:sha256:e7236bacae5f158a50b589aace4419463e2b1f34c27c6325173b4e491ad957e8"
behavior_unverified: 0
overrides_applied: 0
gaps:
  - truth: "Every admin timestamp reveals the complementary zone on hover, including after a preview reconnect."
    status: failed
    reason: "The nested LiveView patch removes title and the formatted marker. The observer watches only child changes, so equal UTC text leaves the title absent."
    artifacts:
      - path: "priv/templates/sigra.install/admin/admin_hooks.js"
        issue: "The observer at line 290 misses attribute-only changes."
      - path: "test/example/priv/playwright/storybook/review.spec.ts"
        issue: "The preview assertion checks UTC text but omits the post-connect title."
    missing:
      - "Restore missing formatting metadata after attribute-only patches without an observer loop. Keep the template, example and served copies synchronized. Exercise the connected UTC preview with stored Local preference."
  - truth: "Copying a timestamp preserves the full precision of the supplied instant in ISO-8601 UTC with Z."
    status: failed
    reason: "Two values differing in fractional seconds render the same data-copy, data-utc and datetime. The installed schemas supply microsecond timestamps."
    artifacts:
      - path: "lib/sigra/admin/components.ex"
        issue: "Both iso/1 clauses truncate fractions. The plan's seconds-only pattern conflicts with SHELL-05."
      - path: "test/sigra/admin/components_test.exs"
        issue: "The timestamp payload tests exercise whole seconds only."
    missing:
      - "Preserve input precision in the ISO attributes while keeping the 19-character display. Cover fractional DateTime and NaiveDateTime, clipboard equality in both modes and the catalog clock scrub."
  - truth: "Every existing copyable admin code chip migrates to the shared data-copy delegate and confirmation."
    status: failed
    reason: "The previous handler matched all admin code.sg-code elements. Five ID and IP sites still lack data-copy and the new handler ignores them."
    artifacts:
      - path: "lib/sigra/admin/live/users_index_live.ex"
        issue: "User ID at line 471 lacks a payload."
      - path: "lib/sigra/admin/live/audit_user_live.ex"
        issue: "User ID at line 78 lacks a payload."
      - path: "lib/sigra/admin/live/user_show_live.ex"
        issue: "User ID and session IP at lines 63 and 108 lack payloads."
      - path: "lib/sigra/admin/live/user_sessions_live.ex"
        issue: "Session IP at line 165 lacks a payload."
    missing:
      - "Migrate the remaining live ID and IP chips with copy hints. Test payloads, confirmation and the unknown-IP case without restoring the old selector."
---

# Phase 278 Admin Shell Correctness

The goal is working generated-host controls and consistent timestamp and clipboard behavior across admin surfaces. Initial verification found three defects. The installed theme switch and UTC/Local choice have focused evidence. The wider phase gate also remains red.

## Observable truths

The five roadmap criteria come first. The remaining rows cover plan-specific assertions. The generated-host execution and reload assertion repeats the first criterion. The 01 install tuple is covered by the same criterion. The 05 formatter assertion is tracked separately for its screen inventory.

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | A generated host changes theme and retains it after reload | Verified | The named test in admin-generated.spec.ts:1126 checks mounted hooks, the delegate marker, both rendered themes, persisted preference and reload. The prior focused test passed on a scaffolded host. |
| 2 | UTC defaults and Local persists | Verified | TimeSwitch writes localStorage and restores it on mount. admin-theme.spec.ts:525,615 tests fresh context and reload. |
| 3 | All timestamps share a zone-free display and complementary hover | Failed | The shared renderer is wired. The connected preview loses its complementary title. |
| 4 | Clipboard receives ISO UTC with Z | Verified | The delegate copies data-copy. The browser test checks actual clipboard contents against the attribute. Precision is a separate SHELL-05 failure. |
| 5 | All copyables confirm consistently and previews stay UTC with app theme controls retained | Failed | Preview pin and switch gating are present. Five previously copyable chips no longer reach the handler. |
| 6 | Both hook spreads coexist under one key | Verified | Injector merges existing entries. admin_js_test.exs:72 checks the default install. |
| 7 | Reinstallation is idempotent | Verified | Marker check in injector.ex:185 and admin_js_test.exs:57. |
| 8 | Nonstandard JS remains intact with manual instructions | Verified | Injector fallback and admin_js_test.exs:106. |
| 9 | Later passkeys install preserves admin hooks | Verified | admin_js_test.exs:86 and merge_hooks_line in injector.ex:153. |
| 10 | Plan 01 adds only the STDOUT fixture entry | Verified | The entry is present at line 168. The 01 completion commit has no golden tree diff. |
| 11 | A single input supplies ISO attributes and display | Verified | components.ex:788–808 assigns one ISO string to all three attributes. |
| 12 | Nil renders an em dash without metadata | Verified | components_test.exs:942 checks the absence of button, time, title and attributes. |
| 13 | Unsupported inputs raise | Verified | components.ex:1349 and components_test.exs:963. |
| 14 | Datetime display uses 24-hour time without inline zones | Verified | utc_render and the client formatter emit the same shape. components_test.exs:828 checks both audit layouts. |
| 15 | Date-only fields remain dates | Verified | users_index_live.ex:713 and organization_live.ex:158 use date-only formatting. |
| 16 | Capture clock scrubs ISO attributes | Verified | catalog_test.exs:594 matches the current second-only representation. |
| 17 | UTC/Local radiogroup precedes Theme with roving focus | Verified | Both shells and admin-theme.spec.ts:675 exercise selection and focus. |
| 18 | Pre-paint preference and bounded suppression | Verified | The shell sets a timestamp-only flag and clears it after 1500 ms. CSS scopes suppression to unformatted Local timestamps. |
| 19 | One client formatter applies on load, LiveView navigation and toggle | Verified | admin_hooks.js:199–290,1396–1409 and the five-screen browser assertions. |
| 20 | Both modes retain complementary titles | Failed | Attribute-only removal leaves the timestamp without its title in the preview. |
| 21 | Missing bundle leaves readable UTC and visible theme | Verified | The fallback is scoped to timestamps. admin-theme.spec.ts:750 blocks the bundle and asserts both outcomes. |
| 22 | Formatter failure retains server text and sets marker | Verified | The element-level catch leaves server text untouched on initial formatting failure. Finally sets the marker. |
| 23 | One document delegate handles data-copy | Verified | The installed guard prevents duplicate listeners. The Node harness exercises repeat loading. |
| 24 | Trimmed payload and empty/missing no-op | Verified | admin_hooks_js_test.exs:13–38 exercises the positive and negative paths. |
| 25 | Success and clipboard failure produce the specified messages | Verified | The delegate handles resolved, rejected, absent and synchronously throwing writes. Browser checks at lines 785,862,887. |
| 26 | A second copy replaces the toast | Verified | showToast removes existing toasts and the browser checks the count at line 833. |
| 27 | All existing code chips and the demo chip migrate | Failed | The four audit chips and demo email migrated. Five other ordinary live ID/IP sites did not. |
| 28 | Preview forces UTC and hides both switches | Verified | root.html.heex:38, admin_shell.ex:199,229 and the New York browser test with stored Local at review.spec.ts:543. The ordinary shell keeps its controls. |
| 29 | Five timestamp-bearing app screens display all values in 19 characters | Verified | admin-theme.spec.ts:554–610 checks each screen, rejects empty coverage and inspects every timestamp. This app check excludes nested Storybook frames. |
| 30 | CI-only recapture protects canaries and resets both allowlists | Verified | The approved baseline at 0c79c574b differs from HEAD by exactly 39 PNGs. No protected image or allowlist differs. Both lists contain comments only. See 278-05-RECAPTURE.md for source runs and reviewed samples. |

## Requirements coverage

| Requirement | Plans | Status | Evidence |
|---|---|---|---|
| SHELL-01 | 01, 05 | Satisfied | Installer chain and generated-host theme interaction |
| SHELL-02 | 03 | Satisfied | UTC default, Local persistence and keyboard interaction |
| SHELL-03 | 02, 03, 05 | Satisfied | Shared display and zone-free text |
| SHELL-04 | 02, 03 | Blocked | Lost complementary title in the connected preview |
| SHELL-05 | 02 | Blocked | Fractional seconds lost in the copied instant |
| SHELL-06 | 04 | Blocked | Existing chips lose their copy action |
| SHELL-07 | 05 | Satisfied | Preview UTC and app control independence |

All seven roadmap requirements are claimed. Phase 279 covers catalog and table corrections but has no explicit assignment for these defects.

### Decision Coverage

No trackable decisions in CONTEXT.md. The decision gate returned this message. The explicit owner choice of a UTC ISO payload ending in Z remains in force. The example whole-second string does not distinguish fractional inputs. Plan 02 explicitly specified second-only formatting, while SHELL-05 specifies full precision. The installed audit and session schemas use utc_datetime_usec.

### Required artifacts and key links

The artifact helper returned zero parsed entries because the plans combine paths and prose on each line. The link helper found a literal selector and missed generated paths, component calls and runtime selectors. Direct inspection resolved the following links.

| Plan | Artifacts and wiring | Result |
|---|---|---|
| 01 | features/admin.ex:63,78,188 supplies the hook file and injection. injector.ex:184,658 applies the anchor, imports the side-effect snippet and merges the hooks object. The installed hook exports ThemeSwitch. Both installer test files and the ci.install_golden alias are present. | Wired |
| 02 | components.ex supplies timestamp/1 to audit rows, users index, user detail and sessions. Shells provide the copy hint. The catalog scrub and component tests consume the emitted shape. | Wired with precision loss |
| 03 | The template, example and served bundle carry TimeSwitch, the formatter and storage key. The explicit hooks map registers TimeSwitch. Both shell copies and the golden shell reference it. Both stylesheet copies match the template byte for byte. | Wired with observer gap |
| 04 | The three hook copies use the guarded delegate. Audit code and demo email carry data-copy. The compatibility export remains for adopters. The served explicit map omits the obsolete registration. | Partial migration |
| 05 | The preview root sets UTC, shell gates both controls, review.spec.ts reads the frame, and the smoke script selects admin-generated.spec.ts. The example app spec checks formatting. The allowlists are reset. | Wired |

### Data flow

Audit event inserted_at reaches the presenter and both audit rows. Session last_active_at and user activity reach the timestamp helper. The UTC ISO string feeds data-copy, data-utc and time datetime. The client reads the ISO value and preference, writes display text and complementary title, and leaves the copy payload independent of mode. The display is intentionally second-resolution. The underlying ISO string loses precision before the browser sees it.

The audit row ID and action and demo persona email reach the delegate through their attributes. User IDs and session IPs in the four live modules flow only into visible text. The old selector in the parent of 3d2d10a39 matched those elements. The current selector excludes them.

### Behavioral spot-checks

The named ExUnit tests ran against the compiled test beams without starting services. The isolated copy harness cleaned its temporary files. Browser interactions require the generated host or example app. The existing scoped run evidence is recorded in 278-05-SUMMARY.md and 278-05-RECAPTURE.md. No new hosted run was dispatched.

| Check | Result |
|---|---|
| AdminHooksJsTest, exact test for trimmed attribute payload | One passed |
| ComponentsTest, exact test for shared timestamp attributes and display | One passed |
| Direct timestamp/1 rendering with fractional DateTime and NaiveDateTime | Both emitted identical second-only ISO strings |
| Node VM using the existing harness with a captured observer and an attribute-only removal | Observer options were subtree and childList only. Removing title and marker left only data-utc. A legacy chip without the new attribute produced zero writes. |
| CSS parity and approved snapshot comparison | Both CSS comparisons passed. Exactly 39 changed PNGs with no canary or allowlist delta. |

The direct reproduction uses the following read-only command.

```sh
elixir -pa '_build/test/lib/*/ebin' -e 'for v <- [~U[2026-05-14 07:10:13.123456Z], ~N[2026-05-14 07:10:13.654321]] do IO.puts(Phoenix.HTML.Safe.to_iodata(Sigra.Admin.Components.timestamp(%{__changed__: nil, value: v, class: nil}))) end'
```

Both buttons carried data-copy="2026-05-14T07:10:13Z". This is a user-visible loss of distinction. The named component test uses a whole-second input and therefore passes.

### Probe execution

No phase-specific probe shell script was declared. The Node harness was exercised directly. The recorded preview observation in deferred-items.md describes title removal after the nested LiveView patch. Inspecting the observer configuration confirms why unchanged text cannot trigger a repair.

### Test quality audit

| Test surface | Linked requirement | Active coverage | Disabled | Circular | Assertion strength |
|---|---|---|---|---|---|
| admin_js_test.exs, passkeys_js_test.exs and injector_test.exs | SHELL-01 | Five admin installer cases and passkeys merge controls | None linked | No | Generated file contents and idempotency |
| components_test.exs and catalog_test.exs | SHELL-03, 05 | Timestamp rendering, nil, wrong type, offsets and capture scrub | None linked | No | Exact ISO and display values. Fractional inputs absent. |
| admin-theme.spec.ts | SHELL-02–06 | Seven timestamp and four copy tests | None linked | No | Real clipboard, storage, fallback and titles. Only the first code chip is exercised. |
| admin_hooks_js_test.exs and demo_bar_test.exs | SHELL-06 | Four delegate tests and one demo chip case | None | No | Payload, empty and invalid targets, repeat load and email |
| admin-generated.spec.ts | SHELL-01 | One dedicated hooks/reload case | One unrelated revoked-admin case | No | Rendered theme, storage and reload |
| admin_shell_test.exs and review.spec.ts | SHELL-07 | Preview visibility and stored Local negative control | None linked | No | UTC text and root attribute. No connected hover assertion. |

No sole disabled requirement test or circular expected value was found. Three assertion gaps align with the defects above. The review asset writer produces an inventory, not the expected UTC values. The image comparisons are visual regression evidence and do not establish clipboard behavior.

### Anti-patterns and outstanding gates

No unreferenced TBD, FIXME or XXX marker was found in the inspected implementation and test surfaces. The compatibility hook invokes the guarded delegate and has no dead explicit registration. The per-element exception branch has no dedicated throwing formatter control. The blocked-bundle test exercises a different failure mode.

The approved 39-image refresh completes the scoped capture only. The full design lane reported Branding selected-token expectations, mobile color-input target size, 320px users-list overflow and unrelated board changes. Its subsequent runs used the pre-merge PNGs. The generated-host suite still fails two header checks using literal Admin text and the Actor filter check on a collapsed panel. The dedicated theme test bypasses those selectors. The earlier app lane also reported locked-user subvalue, breadcrumb and topbar height failures. A pre-existing classification for one test does not establish a green lane.

The root gate still has recorded baseline failures. The latest local root run passed formatting and stopped at the library test gate. The default example suite passed after the disclosure assertion was repaired. The earlier suite including example-only tests has no fresh complete passing result here. Golden accounts and STDOUT drift, passkeys opt-out and the archived-plan privacy scan remain outstanding in the recorded broader gates. The previous scoped evidence does not establish clean hosted verification of the current head.

### Human verification

The three defects have deterministic reproduction paths. The project requires automated verification. No manual acceptance can replace the missing regression coverage or the outstanding required gates.

### Gaps summary

Repair the attribute-only formatting path, preserve fractional ISO precision and migrate the remaining copy targets. Run the focused controls before the complete phase gate. Reconcile the broader failures separately against their actual baseline and retained CI logs.
