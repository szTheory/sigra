# Phase 278: Admin Shell Correctness - Research

**Researched:** 2026-12-22
**Domain:** Sigra admin shell (build-free `sg-*` CSS + plain-JS hooks), installer feature system, Elixir HEEx formatters, Playwright/ExUnit verification
**Confidence:** HIGH on implementation mechanics; HIGH on two UI-SPEC claims refuted by the code; MEDIUM on snapshot blast radius (exact PNG count depends on render-time layout)

---

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

#### Timestamp display
- The server always renders UTC, and each timestamp carries a `data-utc` attribute holding the full-precision ISO-8601 value. A single client-side formatter reads the preference and rewrites the displayed text on load and on toggle — **Reversibility:** costly — this is the contract every admin timestamp surface is built on; changing it later means touching every render site and the copy path together.
- The preference is stored in `localStorage`, never a cookie: it is a browser-local display preference, and the server never needs to know it.
- The default is UTC. An operator switching to Local sees the browser's zone; the choice persists across sessions.
- No timestamp prints a zone inline. Hovering reveals the complementary zone via a native `title` attribute carrying the other rendering — no custom tooltip component.
- Copying any timestamp always copies the full-precision ISO-8601 **UTC** value with an explicit `Z` designator, regardless of the display preference.

#### Clipboard
- One delegated click handler serves every `[data-copy]` element, so all copyable admin elements share one code path and one toast confirmation. Adding a copyable element means adding the attribute, not wiring a handler.

#### Theme
- The in-app Light/Dark/System switch already exists and is correct; it is inert in real installs because `admin_hooks.js` is absent from `lib/sigra/install/features/admin.ex` `files/1` and from the golden tree, so `ThemeSwitch` never registers. Fix the install and the golden tree — do not rebuild the control.
- The in-app theme control stays present in Sigra's own screens independently of Storybook's picker.

#### Catalog
- Storybook's own theme picker drives every preview; there is no separate catalog timezone control, and catalog previews default to UTC.

#### Decided autonomously
- [Timestamp] Q: "Where does the display preference live?" → Selected: "localStorage" — reversible; a browser-local display preference needs no server round-trip.
- [Timestamp] Q: "How is the complementary zone revealed on hover?" → Selected: "native `title` attribute" — reversible; no new component, and it degrades correctly with no JS.
- [Clipboard] Q: "Per-element handler or one delegated handler?" → Selected: "one delegated handler on `[data-copy]`" — reversible; guarantees identical behaviour by construction.
- [Theme] Q: "Rebuild the theme control or fix its installation?" → Selected: "fix the installation" — the control is already correct; only its script is missing.

### Claude's Discretion
None — every question was answered by the owner or decided autonomously.

### Deferred Ideas (OUT OF SCOPE)
- CSV timezone conversion — CSV stays ISO-8601 UTC.
- A separate catalog timezone control — Storybook's theme picker covers previews.
</user_constraints>

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| SHELL-01 | The Light/Dark/System switch works in a freshly generated host, because `admin_hooks.js` ships in the Admin install feature and the golden tree and `ThemeSwitch` therefore registers. | §A install chain (files/1 + new `assets/js/app.js` Injection + new anchor); §E golden-fixture reality (STDOUT-only, **not** tree); §F generated-host runtime proof |
| SHELL-02 | The admin shell offers a UTC/Local timestamp preference that persists across sessions and defaults to UTC. | §C theme-switch template to mirror (markup + APG handler + storage key); §D inline bootstrap; §E browser test home |
| SHELL-03 | Every admin timestamp renders through one shared formatter that follows the preference, and none prints a zone inline. | §B complete renderer inventory (7 sites, 2 out-of-scope date-only); §G new `timestamp/1` contract |
| SHELL-04 | Hovering a timestamp reveals the complementary zone, so an operator can read the other rendering without changing the setting. | §G `title` derivation; §E deterministic-timezone Playwright |
| SHELL-05 | Copying a timestamp copies ISO-8601 UTC at full precision with an explicit `Z` designator, regardless of the display preference. | §G one-function derivation of `data-copy` / `data-utc` / `<time datetime>`; §E clipboard-read assertion |
| SHELL-06 | Copy-to-clipboard behaves identically on every copyable admin element, including the toast confirmation. | §B copy sites; §G delegated-handler migration; three synced hook copies |
| SHELL-07 | The Storybook catalog defaults previews to UTC, and the in-app theme control stays present in Sigra's own screens independently of Storybook's picker. | §D `storybook_preview` gating; example-only (the generated template has no such attr) |
</phase_requirements>

---

## Summary

This phase is a **behaviour repair of an existing design system**, not a new surface. Three mechanical threads, each with a different failure mode:

1. **Theme (SHELL-01) is a packaging bug.** `admin_hooks.js` already exists at `priv/templates/sigra.install/admin/admin_hooks.js` (36 KB) and already exports `ThemeSwitch`, but the Admin feature never lists it in `files/1` and never adds it to the generated `assets/js/app.js` bundle. The Passkeys feature solved the identical problem with an `assets/js/app.js` `Injection`, so the fix is a known-good pattern — with one wrinkle: the existing anchor `:app_js_passkeys` is *hard-coded* to the passkey template shape and cannot be reused.

2. **Timestamps (SHELL-02..05) are a four-way divergence.** Seven render sites use four different format strings; only one (`activity_value/1`) shifts zone and prints `%Z`, which is the visible `2026-05-14 9:07 AM UTC` defect on the Sessions surface. Two of those seven are **date-only** values the UI-SPEC explicitly excludes. The change is a single new `Sigra.Admin.Components.timestamp/1` plus a client formatter in the hooks bundle.

3. **Clipboard (SHELL-06) is one selector change.** The delegate exists and is already idempotent; it keys on `.sg-admin-shell code.sg-code` (plus `code.vt-code--copy` in the example only) and shows a bare `"Copied"`. The contract moves it to `[data-copy]` with `"Copied to clipboard"` and an honest failure toast.

**Two UI-SPEC claims are contradicted by the code and must not be planned as written:**

- **The golden tree must not gain `assets/js/admin_hooks.js` or `assets/js/app.js`.** The golden fixture is generated with `mix phx.new … --no-assets --no-install` and `InstallFixture.normalize_tree/2` tracks only `lib`, `priv/repo/migrations`, `priv/static`, `config`, `test/support`. Any file placed under `test/fixtures/install_golden/tree/assets/` becomes an *expected* path the generated tree never produces, and `assert_tree_equal/2` fails with "Missing from generated output". The only golden artifact this phase changes is `STDOUT.txt` (one `* creating assets/js/admin_hooks.js` line). Details and verbatim evidence in §E.
- **`storybook_preview` gating exists only in the example shell.** The generated template `priv/templates/sigra.install/admin/components/admin_shell.ex` has no `storybook_preview` attribute at all. SHELL-07 is example-only work; the generated shell needs no catalog branch.

**Primary recommendation:** Land the install fix (files + new `app.js` anchor) first and prove it end-to-end on the generated host, because it is the only requirement whose current failure is invisible to every existing green test. Then collapse the seven renderers onto one `timestamp/1` + one formatter, then migrate the copy delegate. Keep the timestamp toggle markup structurally identical to `ThemeSwitch` by grouping CSS selectors, never by copying declarations.

---

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|-----------|-------------|----------------|-----------|
| Timestamp display text (UTC vs Local) | **Browser / Client** | — | Server always renders UTC; the preference is `localStorage` only and never reaches the server (CONTEXT.md). |
| Timestamp source value + ISO-8601 derivation | **API / Backend (LiveView render)** | — | One server helper derives `data-utc`, `<time datetime>`, and `data-copy` from one input so they cannot drift. |
| Copy payload | **Browser / Client** | Backend (attribute) | Backend stamps `data-copy`; the delegated handler reads it verbatim. |
| Copy confirmation (toast) | **Browser / Client** | — | Existing `.sg-toast-region` + `.sg-toast` classes; no server round-trip. |
| UTC/Local preference persistence | **Browser / Client** | — | `localStorage["sigra.admin.timestamps"]`. |
| Pre-paint preference resolution | **Frontend Server (inline bootstrap in shell markup)** | — | Inline `<script>` in the shell renders synchronously during HTML parsing; the only place that can beat paint. |
| Theme hook registration | **CDN / Static (esbuild bundle)** | Installer | The hook only registers if the module is bundled into `assets/js/app.js`; a bare `<script src>` cannot work. |
| Installer packaging | **Installer (library feature)** | — | `files/1` + `injections/1` on `Sigra.Install.Features.Admin`. |
| Catalog preview pinning | **Example app (Storybook harness)** | — | `storybook_preview` is an example-only attribute; generated hosts never see it. |

---

## Standard Stack

**No new dependency is introduced by this phase.** Everything is existing first-party code plus browser platform APIs.

### Core (existing, reused)

| Library / API | Version | Purpose | Why Standard |
|---------------|---------|---------|--------------|
| `Sigra.Admin.Components` | in-repo | Function components for admin markup | The single owner of admin markup; `sg-*` classes must be emitted here for the CSS coverage guard to see them. |
| `Sigra.Install.Injection` + `Sigra.Install.Injector` | in-repo | Idempotent marker-based file injection | Every installer feature inherits idempotency (GEN-04) for free. |
| `sigra_admin.css` (cascade layers + BEM) | stamp `3` | All admin styling | Build-free; `--sg-*` token names frozen. |
| `window.SigraAdminHooks` (plain JS, IIFE) | in-repo | LiveView hooks + delegated behaviours | No import/export in the module body; the module is bundled by esbuild. |
| `Intl.DateTimeFormat(...).formatToParts` | browser | Deterministic `YYYY-MM-DD HH:MM:SS` in the browser zone | `hourCycle: "h23"` + explicit field assembly avoids locale punctuation. |
| `navigator.clipboard.writeText` | browser | Copy payload | With a rejection path so failure is honest, never silent. |
| `MutationObserver` | browser | Format LiveView-patched timestamps | Subtree/childList on `.sg-admin-shell`. |

### Supporting (test-only, existing)

| Tool | Purpose | When to Use |
|------|---------|-------------|
| ExUnit + `render_component/2` | Byte-level component contract | Formatter output, `timestamp/1` markup |
| `Sigra.Test.InstallFixture` | Scaffold a real `phx.new` app and run the installer | Proving the `app.js` injection |
| Node (`System.find_executable("node")`) inside ExUnit | Run the hooks bundle against a fake DOM | Formatter math, copy delegate, toast behaviour — see `test/sigra/install/features/passkeys_js_test.exs` for the established harness |
| Playwright (example `test/example/priv/playwright`) | Behaviour truth on a booted server | Toggle, formatter, hover `title`, clipboard, failsafe |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| `[data-copy]` delegate | Per-element `phx-hook="CopyToClipboard"` | Rejected by the owner: guarantees divergence by construction; the hook shell already exists and is a no-op. |
| Native `title` | Custom tooltip component | Rejected by the owner: new component, new focus/a11y surface, degrades worse. |
| `localStorage` | Cookie | Rejected by the owner: a browser-local display preference must not round-trip to the server. |
| Server-side local rendering | Pass the zone to LiveView | Rejected: the server cannot know the browser zone without a cookie/JS round-trip, and the owner locked "server always renders UTC". |
| Reusing `:app_js_passkeys` anchor | A generic "merge into hooks object" anchor | The passkey anchor is hard-coded to `PasskeyHooks` (see §A). A new anchor is required; do not generalise the passkey one in this phase. |

**Installation:** none. `mix.exs` and `assets/package.json` are untouched.

---

## Package Legitimacy Audit

**Not applicable — this phase installs no external package.** No `mix.exs` dependency, no `assets/package.json` dependency, no registry block. The only "new" shipped file (`assets/js/admin_hooks.js`) already exists in the repo as an installer template and has an established parity/divergence guard.

---

## Architecture Patterns

### A. The theme installation chain (SHELL-01)

#### A.1 What the Passkeys feature actually does

`[VERIFIED: lib/sigra/install/features/passkeys.ex:51-57]`

```elixir
      %Injection{
        target: Path.join(["assets", "js", "app.js"]),
        marker: "// Sigra passkeys:start",
        anchor: :app_js_passkeys,
        content: read_template!("passkeys/app_js_passkeys_injection.js")
      }
```

`[VERIFIED: lib/sigra/install/injection.ex:29-30]`

```elixir
  @enforce_keys [:target, :marker, :anchor, :content]
  defstruct [:target, :marker, :anchor, :content]
```

The template it reads (`[VERIFIED: priv/templates/sigra.install/passkeys/app_js_passkeys_injection.js:1-8]`) is a *hybrid*: an import block plus a `hooks:` line plus a startup block, all marker-wrapped.

#### A.2 Why `:app_js_passkeys` cannot be reused

The anchor is not generic. `[VERIFIED: lib/sigra/install/injector.ex:606-612]`

```elixir
  defp apply_anchor(:app_js_passkeys, content, payload) do
    case inject_app_js_passkeys(content, payload) do
      {:ok, new_content} -> new_content
      {:already_injected, new_content} -> new_content
      {:manual_action, message} -> {:manual_action, message}
    end
  end
```

and the merge logic is hard-coded to the passkey names — `[VERIFIED: lib/sigra/install/injector.ex:685-700]` matches the *literal* `hooks: { ...colocatedHooks, ...PasskeyHooks }` line and a `hooks as colocatedHooks` import, and `[VERIFIED: lib/sigra/install/injector.ex:643-683]` filters the payload for `PasskeyHooks`-shaped lines. Feeding it an admin payload therefore cannot produce the three parts it requires, so it falls through to `:manual_action` (a printed instruction instead of an injection) `[ASSUMED]` — inferred from the `with`-else branch at `[VERIFIED: lib/sigra/install/injector.ex:157-162]`, not executed.

**Therefore the plan needs a new anchor** (recommended name `:app_js_admin_hooks`, marker `// Sigra admin hooks:start` / `:end`) with these properties:

- Insert a marker-wrapped import block immediately after the colocated-hooks import (same anchor line the passkey injector finds).
- Merge `...AdminHooks` into **whatever** the current `hooks:` object is, so it tolerates `hooks: { ...colocatedHooks },`, `hooks: { ...colocatedHooks, ...PasskeyHooks },`, and the admin-then-passkeys order. The merge must be a rewrite of the hooks object's contents, not a second `hooks:` key (a duplicate object key silently wins in JS and drops one feature's hooks).
- Be a no-op on the second run via the marker (the runner already short-circuits on marker presence — `[VERIFIED: lib/sigra/install/runner.ex:99-106]`).
- Return `:manual_action` with an exact instruction block when the app.js shape is non-standard, mirroring `passkey_manual_instructions/0` (`[VERIFIED: lib/sigra/install/injector.ex:702-716]`).

#### A.3 Where the injection silently no-ops

`[VERIFIED: lib/sigra/install/runner.ex:93-97]`

```elixir
      case File.exists?(injection.target) do
        false ->
          # Target file absent — monolith skips silently, no output.
          r
```

This is why the golden run prints nothing for `assets/js/app.js`: the fixture app has no assets directory (see §E).

#### A.4 Every file that must change for SHELL-01

| # | File | Change |
|---|------|--------|
| 1 | `lib/sigra/install/features/admin.ex` | Add `{:eex, "admin/admin_hooks.js", Path.join(["assets", "js", "admin_hooks.js"])}` to `files/1` (`[VERIFIED: lib/sigra/install/features/admin.ex:28]`); add the `assets/js/app.js` `Injection` to `injections/1` (`[VERIFIED: lib/sigra/install/features/admin.ex:67-78]`). |
| 2 | `priv/templates/sigra.install/admin/app_js_admin_hooks_injection.js` | **New.** Mirrors `app_js_passkeys_injection.js`. |
| 3 | `lib/sigra/install/injector.ex` | New `apply_anchor(:app_js_admin_hooks, …)` clause + private merge helper + manual instructions. |
| 4 | `test/sigra/install/asset_parity_test.exs` | Register the new snippet in `@snippet_rows` **and** `@snippet_readers` — the table must classify *exactly* the `.css/.svg/.js` files on disk (`[VERIFIED: test/sigra/install/asset_parity_test.exs:162-182]`), so an unregistered new `.js` template fails the completeness test. |
| 5 | `test/sigra/install/features/admin_test.exs` | Assert the new `files/1` entry and the new injection (marker + anchor). |
| 6 | `test/sigra/install/injector_test.exs` (or a new `admin_js_test.exs`) | Anchor unit + scaffold coverage (see §Validation). |
| 7 | `test/fixtures/install_golden/STDOUT.txt` | Regenerate: one new `* creating assets/js/admin_hooks.js` line. **Nothing under `tree/`.** |
| 8 | `test/example/assets/js/admin_hooks.js` | Only if the hook body changes (it will, for timestamps/copy). |
| 9 | `test/example/priv/static/assets/js/app.js` | Only if the hook body changes — this is the hand-maintained served bundle that inlines a mirror of the example hooks (`[VERIFIED: test/example/priv/static/assets/js/app.js:7881]` comment: `// Plain JS (NO import/export) mirror of test/example/assets/js/admin_hooks.js.`). |

**Three synced copies of the hook code exist** and there is **no automated parity test between the example's `assets/js/admin_hooks.js` and the example's served `priv/static/assets/js/app.js`** — `[VERIFIED: grep for "priv/static/assets/js/app.js" across test/, scripts/ returns nothing]`. Drift is only caught by a booted-server Playwright run. Plan an explicit propagation step and a browser assertion on the new behaviour.

`asset_parity_test.exs` guards template↔example with a **shrink-only ceiling of 5 template-only lines** (`[VERIFIED: test/sigra/install/asset_parity_test.exs:115-138]`). Any hook code added to the template must be added verbatim to the example copy, or the ceiling trips.

One more guard reads the example hook file by regex: `test/sigra/planning/phase_264_state_coverage_contract_test.exs:27-34` slices the `CmdK` block out of `test/example/assets/js/admin_hooks.js` using the literal delimiters `var CmdK = {` and `// ---- ConfirmDialog hook`. New hook code must be added **after** that marker (the `ThemeSwitch` region is safe); inserting between them breaks the slice.

---

### B. The existing timestamp renderers — complete inventory

| # | Site | Current format | Shifts zone? | Prints zone? | UI-SPEC typography role | Verdict |
|---|------|----------------|--------------|--------------|-------------------------|---------|
| 1 | `components.ex:870` `audit_table_row/1` → `format_timestamp/1` | `%Y-%m-%d %H:%M:%S` (`[VERIFIED: lib/sigra/admin/components.ex:1277]`) | no | no | Table cell 14px / 400 | **Already the target shape**; migrate to `timestamp/1` for copy + hover. |
| 2 | `components.ex:817` `audit_row/1` flat variant | `%Y-%m-%d %H:%M` via `format_date/1` (`[VERIFIED: lib/sigra/admin/components.ex:1285-1286]`) | no | no | Mobile 12px / 400 | **Gains seconds.** |
| 3 | `components.ex:822` `audit_row/1` full variant | same as #2 | no | no | Mobile 12px / 400 | **Gains seconds.** |
| 4 | `components.ex:1309-1313` `activity_value/1` | `%Y-%m-%d %-I:%M %p %Z` **after** `shift_zone!("Etc/UTC")` (`[VERIFIED: lib/sigra/admin/components.ex:1309-1313]`) | yes | **yes (`UTC`)** | `sg-summary-facts__num` | **The visible defect.** Used at `user_sessions_live.ex:167` and `user_show_live.ex:110`. |
| 5 | `users_index_live.ex:712-717` `activity_date/1` | `%Y-%m-%d %H:%M` on a `%DateTime{}` (`[VERIFIED: lib/sigra/admin/live/users_index_live.ex:712-717]`) | no | no | Dense secondary 12px | **Gains seconds**; rendered at `users_index_live.ex:224,260`. |
| 6 | `users_index_live.ex:719-721` `registered_date/1` | `%Y-%m-%d` (`[VERIFIED: lib/sigra/admin/live/users_index_live.ex:719-721]`) | no | no | Dense secondary | **DATE-ONLY — out of scope.** UI-SPEC: "Date-only values are not timestamps". |
| 7 | `organization_live.ex:130` invitation expiry via private `format_date/1` | `%Y-%m-%d` (`[VERIFIED: lib/sigra/admin/live/organization_live.ex:158-161]`) | no | no | meta label | **DATE-ONLY — out of scope.** |
| — | `components.ex:1320-1332` `relative_activity/1` | coarse recency (`just now`, `221d ago`) | n/a | n/a | Dense secondary 12px | **Unchanged** — not a timestamp render; keeps its own role. |

**Two additional facts the plan must carry:**

- `format_timestamp/1` has a silent catch-all: `defp format_timestamp(_timestamp), do: ""` (`[VERIFIED: lib/sigra/admin/components.ex:1278]`). The UI-SPEC requires the replacement to **raise** on a wrong-typed non-nil value (the T-158-01 mitigation already implemented in `format_date/1` at `[VERIFIED: lib/sigra/admin/components.ex:1289-1292]`). Do not carry the silent `""` forward.
- Because `format_timestamp/1` returns `""` for `NaiveDateTime`, the design-gallery `board-cfg-audit` board currently renders **blank** Occurred cells — it passes `~N[2026-01-15 10:30:00]` (`[VERIFIED: test/example/lib/example_web/live/admin/design_gallery_live.ex:1448,1461]`). A `timestamp/1` that accepts `NaiveDateTime` (treating it as UTC) will **add visible text** to that board, on top of the seconds/button change.

**`activity_value(nil)` is `"Not available"`** (`[VERIFIED: lib/sigra/admin/components.ex:1316]`) and is used as the empty-state for the Sessions table and the user-detail "last activity" key/value (`[VERIFIED: lib/sigra/admin/live/user_show_live.ex:340-350]`). The UI-SPEC says nil renders `—`. That is a **copy change on two surfaces** — plan it explicitly rather than letting it fall out of a formatter swap.

---

### C. The theme switch, as the structural template

#### C.1 Markup (`[VERIFIED: priv/templates/sigra.install/admin/components/admin_shell.ex:96-126]`)

```heex
            <div
              id="admin-theme-switch"
              class="sg-theme-switch"
              phx-hook="ThemeSwitch"
              role="radiogroup"
              aria-label="Theme"
            >
              <button type="button" class="sg-theme-switch__button" role="radio"
                      data-theme-value="light" aria-checked="false" tabindex="-1">Light</button>
              … dark (tabindex="-1") … system (aria-checked="true" tabindex="0") …
            </div>
```

Roving `tabindex`: selected `0`, others `-1`. Default selected segment is `system`.

#### C.2 Keyboard handler (`[VERIFIED: priv/templates/sigra.install/admin/admin_hooks.js:1100-1128]`)

- `ArrowRight`/`ArrowDown` → next (wrapping), `ArrowLeft`/`ArrowUp` → previous (wrapping)
- `Home` → index 0, `End` → last
- `Space` / `Enter` → select the focused segment, `return` early (no focus move)
- Every other key → `return` untouched
- Every handled key calls `event.preventDefault()`, then `next.focus()` **and** `setTheme(...)` — arrow keys move focus *and* select.

#### C.3 Persistence + root attributes (`[VERIFIED: priv/templates/sigra.install/admin/admin_hooks.js:1081-1098]`)

- Storage key `sigra.admin.theme` (`[VERIFIED: …admin_hooks.js:25]`: `var THEME_STORAGE_KEY = "sigra.admin.theme";`)
- `system` **removes** the key; `light`/`dark` set it
- Root attributes: `data-sg-admin-theme` (resolved) and `data-sg-admin-theme-preference` (the choice)
- `setTheme` also mirrors state onto the buttons: `aria-checked`, `tabindex`, and an `is-active` class
- A `storage` listener re-applies on cross-tab change (`[VERIFIED: …admin_hooks.js:1072-1077]`)

#### C.4 CSS (`[VERIFIED: priv/templates/sigra.install/admin/sigra_admin.css:660-753]`)

`.sg-theme-switch` at line 660 (`display: none`), un-hidden by `html[data-sg-admin-js="true"] .sg-theme-switch { display: inline-flex }` at line 670. `.sg-theme-switch__button` at 673. Active-segment fill keyed on `html[data-sg-admin-theme-preference="…"]` at 696. Focus ring at 736, `:active` scale at 740, pointer-fine hover at ~745.

**The timestamp toggle must mirror this exactly**, with these substitutions only: `sg-time-switch` class, `data-time-value` (or equivalent) instead of `data-theme-value`, `html[data-sg-admin-time-preference="utc"|"local"]` for the selected-state key, `role="radiogroup"` + `aria-label="Timestamps"`, storage key `sigra.admin.timestamps`, and a `phx-hook="TimeSwitch"` registration in `window.SigraAdminHooks`.

**UI-SPEC constraint that shapes the CSS diff:** reuse the theme switch's *structural* declarations by grouping selectors (`.sg-theme-switch, .sg-time-switch { … }`), and keep active-state rules separate. Do not rename `.sg-theme-switch`, do not copy declarations.

#### C.5 Where the toggle markup must be written

Two shells exist and they have **structurally diverged**:

- `test/example/lib/example_web/components/admin_shell.ex` — has `attr :storybook_preview` (line 13), an `admin_topbar/1` sub-component (line 144), the theme switch gated `:if={!@storybook_preview}` (line 184), and the inline bootstrap gated `:if={!@storybook_preview}` (line 30).
- `priv/templates/sigra.install/admin/components/admin_shell.ex` — **no `storybook_preview` at all**; the topbar is inlined into `admin_shell/1`; the bootstrap is unconditional (`[VERIFIED: …admin_shell.ex:28-46]`).

There is **no drift fixture** for the admin shell in `test/sigra/templates/installer_drift_test.exs`. The only cross-checks are `test/example/test/example_web/admin_shell_test.exs:31-38` (example markup) and `test/sigra/install/features/admin_test.exs:261-276` (template existence). The plan must edit **both** files deliberately and add assertions to both test surfaces.

---

### D. The inline bootstrap and `admin_shell.ex`

`[VERIFIED: priv/templates/sigra.install/admin/components/admin_shell.ex:28-46]`

```heex
    <script>
      (function () {
        try {
          var value = window.localStorage && window.localStorage.getItem("sigra.admin.theme");
          var preference = value === "light" || value === "dark" ? value : "system";
          document.documentElement.setAttribute("data-sg-admin-js", "true");
          document.documentElement.setAttribute("data-sg-admin-theme-preference", preference);
          if (preference === "system") {
            document.documentElement.removeAttribute("data-sg-admin-theme");
          } else {
            document.documentElement.setAttribute("data-sg-admin-theme", preference);
          }
        } catch (err) {
          document.documentElement.setAttribute("data-sg-admin-js", "true");
          document.documentElement.setAttribute("data-sg-admin-theme-preference", "system");
          document.documentElement.removeAttribute("data-sg-admin-theme");
        }
      })();
    </script>
```

Properties the plan must preserve:

- It runs **synchronously during HTML parsing**, before paint — this is what makes the no-flash theme assertion work, and it is asserted in the test suite (`test/example/priv/playwright/helpers/adminFlows.ts:140-147` documents that the assertion targets the inline block, *not* a `<script src>`).
- `data-sg-admin-js="true"` is set in **both** the try and the catch branch — unconditionally.
- The catch branch sets `system` preference and removes the theme override.

**Where the timestamp preference fits without breaking the theme path:**

1. In the same `try` block, read `localStorage["sigra.admin.timestamps"]`, coerce to `"local"` only when the stored value is exactly `"local"` (anything else → `"utc"`), and set `data-sg-admin-time-preference` on the root.
2. Set the timestamp-scoped failsafe attribute — e.g. `data-sg-admin-time-js="true"` — so the suppression rule can be bounded without touching `data-sg-admin-js`.
3. Set a `setTimeout` (the plan must **state the deadline**; 1500 ms is a defensible value `[ASSUMED]` — a judgement call, not a measured constant) that removes `data-sg-admin-time-js` so a bundle that never executes cannot leave timestamps hidden forever.
4. In the `catch` branch, also set `data-sg-admin-time-preference="utc"` and do **not** set `data-sg-admin-time-js` (nothing will run to clear it).
5. In `storybook_preview` (example only), the bootstrap is not rendered at all — so the preview root must get `data-sg-admin-time-preference="utc"` from the example's `root.html.heex` storybook script block (`[VERIFIED: test/example/lib/example_web/components/layouts/root.html.heex:32-39]`), which already sets theme attributes on the iframe root.

**Why `data-sg-admin-js` must not be the failsafe lever:** it gates `.sg-theme-switch` visibility (`[VERIFIED: priv/templates/sigra.install/admin/sigra_admin.css:670]`), and neither hooks file re-sets it. Removing it on a slow bundle would hide a working theme switch until reload. The UI-SPEC's `data-sg-admin-time-js` split is correct and is corroborated by the CSS.

---

### E. Test surface — and two corrections

#### E.1 Where admin browser tests live

`test/example/priv/playwright/tests/` (30 specs). The admin-shell-relevant ones:

| Spec | Lane / project | Role for this phase |
|------|----------------|---------------------|
| `admin-theme.spec.ts` | `admin_behavior` / `chromium` | **The model to extend.** Owns shell controls, the no-flash theme path, the radiogroup keyboard contract, and the `page.route("**/assets/js/app.js*", route.abort())` pattern that proves the inline bootstrap works without the bundle (`[VERIFIED: test/example/priv/playwright/tests/admin-theme.spec.ts:497-524]`). |
| `admin-coherence-sweep.spec.ts` | `admin_behavior` / `chromium` | Behaviour-only across all 6 admin screens, **no `toHaveScreenshot`** — the natural home for "every timestamp on every surface is formatted" (but it needs the seeded demo DB). |
| `admin-generated.spec.ts` | `admin_generated` via `scripts/ci/admin-acceptance-smoke.sh` | **The only generated-host runtime proof.** Already asserts the shell inline script set a theme preference and the active segment's colours (`[VERIFIED: …admin-generated.spec.ts:690-703]`). This is where SHELL-01's "hooks actually executed" assertion belongs. |
| `admin-checkpoints.spec.ts` | `admin_checkpoints` / 3 projects | Baselined PNGs (see E.3). |
| `admin-design.spec.ts` | `design_gallery` / 3 projects | Baselined board PNGs (see E.4). |
| `previous-release-css-compat.spec.ts` | `admin_behavior` / `chromium` | **Unrelated.** Frozen previous-release CSS + static HTML including a literal `2026-06-04 12:30 PM UTC` (`[VERIFIED: …previous-release-css-compat.spec.ts:55,144-146]`). Do not touch. |

#### E.2 The spec-ownership gate

Adding a **new** `tests/*.spec.ts` file is not free: `test/sigra/planning/phase_234_playwright_inventory_contract_test.exs` requires `test/example/priv/playwright/spec-ownership.json` to reconcile **exactly** with the live specs, and each lane's `command_marker` must appear in the named CI job (`[VERIFIED: …phase_234_playwright_inventory_contract_test.exs:58-78]`). A new spec also needs its name added to `ADMIN_BEHAVIOR_SPECS` in `playwright.config.ts` (`[VERIFIED: test/example/priv/playwright/playwright.config.ts:27-28]`) or it runs in an unexpected project.

**Recommendation: add the timestamp/copy tests to `admin-theme.spec.ts`.** It is already owned by `admin_behavior`, already runs on retry-zero chromium, already imports `AxBuilder`/`TEST_PASSWORD`, and is the shell-controls spec by topic. Zero manifest churn, zero `ci.yml` churn, zero config-seam churn.

#### E.3 Correction #1 — the golden tree must NOT gain assets

`[VERIFIED: test/support/install_fixture.ex:50-53]`

```elixir
    {phx_out, phx_status} =
      System.cmd(
        "mix",
        ["phx.new", app_name, "--no-assets", "--no-install"],
```

`[VERIFIED: test/support/install_fixture.ex:333-341]`

```elixir
  def normalize_tree(app_dir, baseline \\ %{}) do
    tracked_dirs = [
      "lib",
      "priv/repo/migrations",
      "priv/static",
      "config",
      "test/support"
    ]
```

`[VERIFIED: test/sigra/install/golden_diff_test.exs:149-168]`

```elixir
  defp assert_tree_equal(actual, expected) do
    actual_paths = actual |> Enum.map(&elem(&1, 0)) |> Enum.sort()
    expected_paths = expected |> Enum.map(&elem(&1, 0)) |> Enum.sort()

    missing = expected_paths -- actual_paths
    extra = actual_paths -- expected_paths

    if missing != [] or extra != [] do
      flunk("""
      File set differs from golden fixture.

        Missing from generated output (in fixture but not generated):
```

`read_fixture_tree/0` reads **every regular file** under `tree/` (`[VERIFIED: test/sigra/install/golden_diff_test.exs:135-147]`). `assets/` is not a tracked directory, so:

- Adding `test/fixtures/install_golden/tree/assets/js/admin_hooks.js` puts a path in `expected_paths` that the generated tree can never produce → `missing` → **flunk**.
- The golden tree currently contains **no `assets/` directory at all** — only `priv/static/assets/{sigra_auth,sigra_admin}.css` and `priv/static/images/*.svg`. The passkey JS files appear in `STDOUT.txt` as `* creating assets/js/…` but are absent from the tree, exactly as the tracked-dirs list implies.

**What actually changes in the golden fixture:** only `test/fixtures/install_golden/STDOUT.txt`, by one line `* creating assets/js/admin_hooks.js`. Its position follows its index in `files/1` — the runner prints `Mix.Generator.create_file/2` output in list order (`[VERIFIED: lib/sigra/install/runner.ex:73-86]`), and the Admin file block currently ends with `* creating priv/static/assets/sigra_admin.css` immediately before the four `* injecting` lines (`[VERIFIED: test/fixtures/install_golden/STDOUT.txt]`). The `assets/js/app.js` injection prints **nothing** (target absent, §A.3).

**Regeneration:** `mix sigra.fixture.rebless_golden` exists (`lib/mix/tasks/sigra.fixture.rebless_golden.ex`) and is the sanctioned path; `asset_parity_test.exs` names it in its failure message (`[VERIFIED: test/sigra/install/asset_parity_test.exs:303-305]`). Note `golden_diff_test.exs` is tagged `:scaffold` and only runs via `mix ci.install_golden`, not bare `mix test`.

**Local environment hazard:** the installed `phx_new` archive here is **1.8.13**, while CLAUDE.md and CI pin **1.8.8**. A local `golden_diff_test` run will produce spurious byte diffs. Treat a local golden failure as inconclusive unless the archive is downgraded.

#### E.4 Correction #2 — `storybook_preview` is example-only

Already stated in §C.5. Consequence for SHELL-07: the work is confined to
`test/example/lib/example_web/components/admin_shell.ex` and
`test/example/lib/example_web/components/layouts/root.html.heex`. The generated shell must **not** gain a `storybook_preview` attribute.

#### E.5 Baselined snapshots that will move

**`admin-checkpoints.spec.ts-snapshots/` — 9 slugs × 3 projects = 27 PNGs.** Slugs: `audit-explorer`, `global-overview`, `global-user-index`, `impersonation-banner`, `org-overview`, `org-scoped-admin`, `user-audit`, `user-detail`, `user-sessions`.

Two independent causes of movement:
1. The **new toggle in the topbar** shifts the right cluster on **every admin page** — 8 of the 9 slugs `[ASSUMED]` — derived from which pages render the admin topbar, not from a measured diff.
2. **Timestamp text changes** on `audit-explorer`, `global-user-index`, `user-audit`, `user-detail`, `user-sessions`, `org-scoped-admin` `[ASSUMED]` — same caveat.

`impersonation-banner` is captured on `/organizations/:slug/members` (a **non-admin** page, `[VERIFIED: test/example/priv/playwright/tests/admin-checkpoints.spec.ts:320-329]`) — no admin topbar, no timestamps, so it should **not** move. It is also the **canary** and `snapshot-canary-guard.sh` hard-fails if it is ever allowlisted (`[VERIFIED: scripts/ci/snapshot-canary-guard.sh:52-59]`). If it moves, that is a signal something leaked outside the admin shell — investigate, do not allowlist.

**`admin-design.spec.ts-snapshots/` — 84 PNGs (28 boards × 3 projects).** Boards that render timestamps through the shared components:
- `board-audit_row` — uses `.audit_row` with `~N[...]` (`[VERIFIED: test/example/lib/example_web/live/admin/design_gallery_live.ex:426-470]`)
- `board-cfg-audit` — uses `.audit_table_row` with `~N[...]` (currently blank cells) **and** `.audit_row` (`[…:1445-1500]`)
- `board-cfg-user-detail` — recent-audit preview uses `.audit_row flat` (`[…:1401-1403]`)
- any MG board that embeds `audit_row`

`board-notice` is the **design canary** and must never be allowlisted (`[VERIFIED: test/example/priv/playwright/snapshot-allowlist-design]`).

**Recapture is CI-native, never local.** Both `admin_design_recapture` and `admin_checkpoint_recapture` are `workflow_dispatch`-only jobs on `ubuntu-24.04` that recapture amd64-native and open a PR (`[VERIFIED: .github/workflows/ci.yml:1843-1970, 2089+]`). The checkpoint spec's tolerances differ on CI (`maxDiffPixels: ci ? 200_000 : …`) precisely because local darwin rasterisation does not match the frozen PNGs (`[VERIFIED: test/example/priv/playwright/tests/admin-checkpoints.spec.ts:170-179]`). The intended-delta slugs must be listed in `snapshot-allowlist` / `snapshot-allowlist-design` **in the same diff**, then reset to empty after merge.

#### E.6 ExUnit surfaces

| Surface | File | What it covers |
|---------|------|----------------|
| Component contract | `test/sigra/admin/components_test.exs` | **Two byte-equal goldens will break**: `@audit_row_compact_golden` and `@audit_row_full_golden` both contain `<time class="sg-muted sg-text-xs sg-nowrap">2026-06-04 12:30</time>` (`[VERIFIED: test/sigra/admin/components_test.exs:95,98]`). Also `format_date: %DateTime formats as YYYY-MM-DD HH:MM (no seconds)` (line 781), the nil case (800), and the raise case (808) all pin the old contract; and `activity_value` pins `"2025-02-02 2:07 PM UTC"` (`[VERIFIED: …components_test.exs:846-855]`). |
| Shell markup | `test/example/test/example_web/admin_shell_test.exs` | `role="radiogroup"`, `aria-label="Theme"`, `data-theme-value="…"`, `phx-hook="ThemeSwitch"`, `data-sg-admin-js`, `data-sg-admin-theme-preference` (`[VERIFIED: …admin_shell_test.exs:31-38]`). Add the timestamp-toggle assertions here. |
| Admin feature | `test/sigra/install/features/admin_test.exs` | `files/1` contents (line 24-49), template existence (line 261-276). |
| Installer injection | `test/sigra/install/injector_test.exs`, plus a scaffold test modelled on `test/sigra/install/features/passkeys_js_test.exs` | Marker, anchor, idempotency, manual-action. |
| Asset parity | `test/sigra/install/asset_parity_test.exs` | Template↔example parity + completeness + the 5-line shrink-only ceiling. |
| CSS coverage | `test/sigra/install/css_undefined_classes_test.exs` via `Sigra.Test.Brand.CssGap` | Every `sg-*` class emitted under `lib/sigra/admin/**` and `priv/templates/sigra.install/admin/**` needs a selector in the **shipped template** CSS (`[VERIFIED: test/support/brand/css_gap.ex:22-23]`). New `sg-timestamp`, `sg-time-switch`, `sg-time-switch__button` must be defined in `priv/templates/…/sigra_admin.css` — the example CSS does not count. |
| Copy inventory | `test/sigra/brand/copy_inventory_test.exs` | `generated.tsv` and `library.tsv` must equal a fresh extraction; regenerate with `SIGRA_BRAND_COPY=regen mix test test/sigra/brand/copy_inventory_test.exs`. New visible copy (`UTC`, `Local`, `Copied to clipboard`, `Could not copy…`, the `sr-only` hint) lands here. `.js` template files are **explicitly not extracted** (`[VERIFIED: test/support/brand/copy_inventory.ex:95]`: `@unextracted_template_exts [".css", ".svg", ".json", ".js"]`). |
| Brand copy contract | `test/sigra/brand/copy_contract_test.exs` | New strings must not hit a banned term; the baseline is shrink-only. |
| Catalog clock pin | `test/example/test/example_web/catalog_test.exs` | **See Pitfall P5** — the `data-utc` attribute is a new clock token the capture does not scrub. |

#### E.7 CSS guards that gate the new rules

- `scripts/ci/admin-css-conformance.sh` — no `transition: all`, no raw hex outside token-definition scopes, no raw `px` in token-eligible properties. `rem` is fine; `--sg-*` values only.
- `scripts/ci/admin-token-completeness.sh` — the `:root` token set must equal the documented set in `guides/reference/admin-token-reference.md`. This phase adds **no token**, so it should stay green; if a token is added, the doc must be updated in the same change.
- Both run inside `mix ci` (`[VERIFIED: mix.exs:157-166]`).

All tokens the UI-SPEC names already exist in the shipped CSS: `--sg-radius-xs`, `--sg-radius-full`, `--sg-logo-rail-accent`, `--sg-color-control-edge`, `--sg-color-panel-alt`, `--sg-color-brand-soft`, `--sg-focus-ring`, `--sg-transition-press`, `--sg-text-2xs` (`[VERIFIED: grep -c '<token>:' priv/templates/sigra.install/admin/sigra_admin.css ≥ 1 for each]`).

---

### F. Risks and what proves they did not happen

| # | Risk | Why it bites | Proof it did not |
|---|------|--------------|------------------|
| F1 | **Bundle-missing blank timestamps.** The bootstrap sets `data-sg-admin-js="true"` unconditionally; if the hooks bundle never executes, the suppression rule would hide every timestamp in Local mode forever. | The exact bug this phase fixes is "the bundle is not installed" — so the failure mode is the common case, not a corner. | Browser test: `page.route("**/assets/js/app.js*", route.abort())`, seed `localStorage["sigra.admin.timestamps"]="local"`, load `/admin`, then assert (a) every `[data-utc]` is **visible** and shows UTC text after the deadline, **and** (b) `.sg-theme-switch` is still visible. Mirrors the existing no-flash test at `admin-theme.spec.ts:497-524`. |
| F2 | **`data-sg-admin-js` removed as the failsafe lever.** Would hide a working theme switch on a slow bundle. | It gates `.sg-theme-switch` display (`sigra_admin.css:670`). | The same F1 test asserts the theme switch is visible with the bundle blocked. |
| F3 | **Pre-formatter flash in Local mode.** | `visibility: hidden` on unformatted `[data-utc]` preserves the box, so there is no layout shift — but only if the rule is scoped to `local` **and** `data-sg-admin-js`. | Browser test with `timezoneId: "America/New_York"`: assert the first painted text for a known instant is already the local rendering (no intermediate UTC string). In UTC mode assert the text is never hidden. |
| F4 | **One focus stop per timestamp** in a dense table. | 25 audit rows → 25 extra tab stops. | Accepted cost per the UI-SPEC; it matches the existing per-row action buttons. Prove it is *bounded*: assert `[data-utc]` count equals the row count, and that each is a real `<button>` with a visible `:focus-visible` ring. |
| F5 | **Duplicate `hooks:` key** in the generated `app.js` if the admin injection appends a second object key. | The second key silently wins; one feature's hooks stop registering, with no error. | Scaffold test: install **with passkeys enabled** and assert the final `hooks:` line contains **both** `...PasskeyHooks` and `...AdminHooks`, and that `count_occurrences(app_js, "hooks:") == 1`. |
| F6 | **Golden fixture edited by hand** under `tree/assets/`. | Turns the byte-identity barrier red with a confusing "missing from generated output". | Regenerate `STDOUT.txt` only; `golden_diff_test` green; `git status` shows no new file under `tree/`. |
| F7 | **Snapshot recaptured on darwin.** | Baselines are CI-native; local recapture poisons the frozen PNGs. | Recapture via the `workflow_dispatch` jobs only; the diff lists only intended slugs in `snapshot-allowlist*`; `impersonation-banner` and `board-notice` never appear there. |
| F8 | **`activity_value(nil)` copy change** (`"Not available"` → `"—"`) reaching an unplanned surface. | It is the empty state for the Sessions table *and* the user-detail last-activity kv. | Grep both call sites; assert the chosen copy explicitly in `components_test.exs`. |
| F9 | **Hook drift** between `test/example/assets/js/admin_hooks.js` and the served `test/example/priv/static/assets/js/app.js`. | No automated parity test exists; only a booted server catches it. | Live Playwright on the example asserts the new behaviour (formatter + `[data-copy]` + toast text), which cannot pass unless the served bundle carries the change. |
| F10 | **The upgrade path does not deliver the fix.** `mix sigra.upgrade` re-applies only the version sentinel and the vault promotion (`[VERIFIED: lib/sigra/upgrade.ex:151-158]`) — it never re-runs `files/1` or `injections/1`. | Existing adopters upgrading to the fixed version still have no `admin_hooks.js` and no `app.js` import. | Out of SHELL-01's stated scope ("freshly generated host"), but record it: a CHANGELOG/post-install note, or an explicit Open Question resolution. |

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Merging a second hooks set into `assets/js/app.js` | Ad-hoc `String.replace` on `hooks:` | The `Injection` + `Injector` marker/anchor system, with a **new** anchor | Idempotency, `:manual_action` fallback, and the runner's silent-skip semantics come free; a bespoke replace silently corrupts non-standard files. |
| Locale-safe local time formatting | `toLocaleString()` / string slicing | `Intl.DateTimeFormat(..., { hourCycle: "h23", … }).formatToParts` assembled field-by-field | `toLocaleString` emits locale punctuation and 12-hour forms; slicing breaks on non-ASCII digits. `formatToParts` is deterministic. |
| Radiogroup keyboard behaviour | A new keyboard handler design | Copy the APG logic already implemented in `ThemeSwitch` (`admin_hooks.js:1100-1128`) | Same job → same component; the existing handler is already browser-tested. |
| Toast rendering | A new toast element/class | `showToast/1` + `.sg-toast-region` / `.sg-toast--enter` / `.sg-toast--leave` (`admin_hooks.js:85-113`) | The region already carries `aria-live="polite"` and the toast `role="status"`; new markup would duplicate an a11y contract. |
| Copy delegate | A `phx-hook` per copyable element | The single `installCopyDelegate/0` with `window.__sigraCopyDelegateInstalled` | Owner decision; per-element wiring guarantees divergence. |
| Deriving the ISO-8601 string | Separate `strftime` calls per attribute | One server helper returning `%DateTime{}`-derived `YYYY-MM-DDTHH:MM:SSZ` used for `data-utc`, `data-copy`, and `<time datetime>` | Three call sites cannot drift if there is one function. |
| A custom hover tooltip | Absolute-positioned popover | Native `title` | Owner decision; native degrades with no JS and needs no focus management. |

**Key insight:** every piece of this phase already exists in one of the three code copies. The work is *unifying* and *packaging*, not building. The single genuinely new artifact is the `app.js` injection anchor — and it must be modelled on the passkey one line for line.

---

## Runtime State Inventory

This phase is a behaviour migration with real runtime state: browser-persisted preferences, installed-host artifacts, and committed baseline PNGs.

| Category | Items Found | Action Required |
|----------|-------------|------------------|
| **Stored data (browser)** | `localStorage["sigra.admin.theme"]` — existing, values `light`\|`dark`, absent = `system`. **New:** `localStorage["sigra.admin.timestamps"]` = `utc`\|`local`, absent = `utc`. No migration needed (a new key; absence is the correct default). | Code only. Never migrate the theme key. |
| **Stored data (database)** | None. No schema, column, or seeded row changes. | None — verified: the phase touches no `priv/repo/migrations` and no query module. |
| **Live service config** | None. No external service, no dashboard, no CI secret. | None. |
| **OS-registered state** | None. No task scheduler, launchd unit, or pm2 process. | None. |
| **Secrets / env vars** | None added. Existing smoke-only env (`SIGRA_ADMIN_PASSWORD`, `CLOAK_KEY`) untouched. | None. |
| **Build artifacts / installed packages** | (a) `assets/js/admin_hooks.js` is a **new** generated file for fresh installs. (b) `assets/js/app.js` gains a marker block for fresh installs. (c) **Existing installs get neither** — `mix sigra.upgrade` does not re-run feature files/injections (`[VERIFIED: lib/sigra/upgrade.ex:151-158]`). (d) `test/example/priv/static/assets/js/app.js` is a hand-maintained bundle that must be updated by hand. (e) `priv/templates/sigra.install/admin/admin_hooks.js`, `test/example/assets/js/admin_hooks.js`, and (d) must stay in sync — three copies. | (a)(b) installer code; (c) document/decide (see Open Questions); (d)(e) manual propagation + browser proof. |
| **Committed test fixtures** | `test/fixtures/install_golden/STDOUT.txt` (+1 line). 27 checkpoint PNGs and up to 84 design-board PNGs (subset moves). `test/fixtures/brand/copy-inventory/{generated,library}.tsv`. Two byte-equal `audit_row` goldens in `components_test.exs`. | Regenerate via the sanctioned paths: `mix sigra.fixture.rebless_golden`; `workflow_dispatch` recapture jobs; `SIGRA_BRAND_COPY=regen`. |

**The canonical question — after every file in the repo is updated, what runtime systems still have the old string cached, stored, or registered?** Answer: **only the operator's browser `localStorage`** (which needs no migration because the new key is additive and absence means UTC), **plus every already-installed host's `assets/` directory**, which stays broken until re-installed or manually patched. Nothing else.

---

## Common Pitfalls

### P1 — Copying `admin_hooks.js` into `files/1` alone
**What goes wrong:** the file lands in the host but nothing imports it, so `ThemeSwitch` still never registers. A bare `<script src="/assets/js/admin_hooks.js">` also 404s because esbuild copies no unbundled files.
**Why it happens:** the generated host's `assets/js/app.js` is the esbuild entry point; only imported modules are bundled.
**How to avoid:** add the `app.js` `Injection` in the same change. Prove it with the generated-host smoke, not with a file-existence assertion.
**Warning signs:** `* creating assets/js/admin_hooks.js` appears in the installer output but the theme switch is still inert in the booted host.

### P2 — Reusing `:app_js_passkeys`
**What goes wrong:** the injection silently degrades to a printed manual instruction (or worse, a corrupt `hooks:` object) because the anchor matches the literal `PasskeyHooks` string.
**Why it happens:** the anchor is feature-specific, not generic (§A.2).
**How to avoid:** a new anchor with its own marker pair and a merge that rewrites the hooks object's contents.
**Warning signs:** the installer prints a "could not safely edit `assets/js/app.js`" block in a scaffold test.

### P3 — Adding assets to the golden tree
**What goes wrong:** `golden_diff_test` fails with "Missing from generated output (in fixture but not generated)".
**Why it happens:** `--no-assets` at scaffold time + `tracked_dirs` excludes `assets/` (§E.3).
**How to avoid:** regenerate `STDOUT.txt` only.
**Warning signs:** the failure message names `assets/js/admin_hooks.js` as *missing from generated output*.

### P4 — Formatting in the wrong direction
**What goes wrong:** an `activity_value`-style `%Z` survives somewhere, or `format_timestamp`'s silent `""` catch-all is carried forward, or a `NaiveDateTime` renders blank.
**Why it happens:** four different helpers, one of which prints a zone and one of which silently swallows non-`DateTime`.
**How to avoid:** delete the competing helpers, not just add a new one; make the new helper raise on a wrong type and treat `NaiveDateTime` as UTC.
**Warning signs:** any admin markup containing ` UTC`, ` AM`, or ` PM`; a blank Occurred cell in `board-cfg-audit`.

### P5 — The catalog clock pin trips on `data-utc`
**What goes wrong:** `catalog_test.exs` flunks with "rendered date … is the run day".
**Why it happens:** `assert_clock_pinned!/3` scans the whole HTML with `@clock_token ~r/\b\d{4}-\d{2}-\d{2}\b/` after scrubbing only opaque values of **40+** characters (`@opaque_value ~r/="[A-Za-z0-9_\-.=+\/]{40,}"/`). A `data-utc="2026-05-14T07:10:13Z"` value is 20 characters, so it is **not** scrubbed, and `replace_capture_stamps/2` only replaces `%Y-%m-%d %H:%M:%S` and `%Y-%m-%d %H:%M` — not the ISO `T…Z` form. The capture session's own activity row carries today's date.
**Why it happens (mechanically):** `[VERIFIED: test/example/test/example_web/catalog_test.exs:137-140,579-587,606-629]`.
**How to avoid:** extend `replace_capture_stamps/2` with `Calendar.strftime(stamp, "%Y-%m-%dT%H:%M:%SZ")` — the exact copy payload — and keep the longest-first ordering.
**Warning signs:** the catalog lane goes red on the day of the change but not on a re-run of an older commit.

### P6 — New `sg-*` classes only in the example CSS
**What goes wrong:** `css_undefined_classes_test` fails; a generated host renders unstyled.
**Why it happens:** `CssGap.used_classes/0` scans `lib/sigra/admin/**` + `priv/templates/sigra.install/admin/**`, and `defined_classes/0` reads **only** `priv/templates/sigra.install/admin/sigra_admin.css`.
**How to avoid:** define `sg-timestamp`, `sg-time-switch`, `sg-time-switch__button` in the template CSS, then copy the file to the example (the parity test requires byte-identity, `[VERIFIED: test/sigra/install/asset_parity_test.exs:72-77]`).

### P7 — Snapshot recapture on darwin
**What goes wrong:** committed PNGs drift from what CI renders; every subsequent PR shows pixel diffs.
**Why it happens:** frozen baselines are amd64/ubuntu-native; darwin rasterisation differs (the spec's own comment says so).
**How to avoid:** `workflow_dispatch` the recapture jobs; list intended slugs in the allowlist in the same diff; reset to empty after merge.
**Warning signs:** `snapshot-canary-guard.sh` fails naming a slug you did not intend to change — especially `impersonation-banner` or `board-notice`.

### P8 — Forgetting the served example bundle
**What goes wrong:** the example's `/admin` still shows `Copied` and 12-hour times, because `test/example/priv/static/assets/js/app.js` is a hand-maintained inline mirror.
**Why it happens:** no parity test exists between the two example copies.
**How to avoid:** propagate the hook body into all three copies in one commit; assert the behaviour with live Playwright.

### P9 — Suppression rule without a bound
**What goes wrong:** Local mode with a missing bundle leaves every timestamp permanently invisible.
**How to avoid:** the timestamp-scoped `data-sg-admin-time-js` attribute plus a `setTimeout` deadline, stated numerically in the plan; and the F1 test.

---

## Code Examples

### G.1 `Sigra.Admin.Components.timestamp/1` — server shape

Modelled on the UI-SPEC's markup block and on the existing private-helper style at `[VERIFIED: lib/sigra/admin/components.ex:1285-1292]`. One function derives all three strings:

```elixir
# iso/1 is the ONLY producer of the timestamp string. data-utc, data-copy and
# <time datetime> all read it, so they cannot drift.
defp iso(%DateTime{} = dt) do
  dt
  |> DateTime.shift_zone!("Etc/UTC")
  |> Calendar.strftime("%Y-%m-%dT%H:%M:%SZ")   # microseconds truncated by the format
end

defp iso(%NaiveDateTime{} = ndt), do: Calendar.strftime(ndt, "%Y-%m-%dT%H:%M:%SZ")

defp iso(nil), do: nil

defp iso(value) do
  raise ArgumentError,
        "timestamp/1 expected %DateTime{}, %NaiveDateTime{}, or nil, got: #{inspect(value)}"
end
```

Rendering rules: `nil` → `<span class="sg-muted">—</span>` with **no** `data-utc`, `data-copy`, or `title`; otherwise the `<button class="sg-timestamp" data-copy={iso} data-utc={iso} aria-describedby="sg-timestamp-copy-hint"><time datetime={iso}>{utc_render}</time></button>` shape from the UI-SPEC, where `utc_render` is the same value formatted `"%Y-%m-%d %H:%M:%S"`.

### G.2 Client formatter skeleton (hooks bundle, plain JS, no import/export)

```js
var TIME_STORAGE_KEY = "sigra.admin.timestamps";

function timePreference() {
  try {
    var value = window.localStorage && window.localStorage.getItem(TIME_STORAGE_KEY);
    return value === "local" ? "local" : "utc";
  } catch (err) {
    return "utc";
  }
}

function pad(value) {
  return value < 10 ? "0" + value : String(value);
}

// Deterministic YYYY-MM-DD HH:MM:SS in the browser zone, no locale punctuation.
function renderLocal(date) {
  var parts = new Intl.DateTimeFormat("en-US", {
    hourCycle: "h23",
    year: "numeric", month: "2-digit", day: "2-digit",
    hour: "2-digit", minute: "2-digit", second: "2-digit",
  }).formatToParts(date);
  var get = function (type) {
    for (var i = 0; i < parts.length; i += 1) if (parts[i].type === type) return parts[i].value;
    return "";
  };
  return get("year") + "-" + get("month") + "-" + get("day") + " " +
         get("hour") + ":" + get("minute") + ":" + get("second");
}
```

The rewrite loop keys on `[data-utc]:not([data-sg-time-formatted])`, writes the display text, writes the complementary rendering into `title`, then sets `data-sg-time-formatted=""`. Every element is wrapped in its own `try/catch` that still sets the marker, so a per-element failure degrades to the server's UTC text rather than a blank cell.

### G.3 Delegated copy handler — the selector change

Current (`[VERIFIED: priv/templates/sigra.install/admin/admin_hooks.js:494-520]`):

```js
  function installCopyDelegate() {
    if (window.__sigraCopyDelegateInstalled) return;
    window.__sigraCopyDelegateInstalled = true;

    document.addEventListener("click", function (event) {
      var target = event.target;
      if (!target || typeof target.closest !== "function") return;
      var code = target.closest(".sg-admin-shell code.sg-code");
      if (!code) return;

      var text = (code.textContent || "").trim();
      if (!text) return;

      var done = function () {
        showToast("Copied");
      };
```

Target: `target.closest("[data-copy]")`, payload `el.getAttribute("data-copy")` (trimmed, empty ⇒ return, never throw), `showToast("Copied to clipboard")`, and a rejection/unavailable path that calls `showToast("Could not copy. Select the text and copy it.")`. The example copy additionally carries `code.vt-code--copy` today (`[VERIFIED: test/example/assets/js/admin_hooks.js:501]`) — those chips must gain `data-copy` carrying their trimmed text and keep `title="Click to copy"`.

`showToast/1` currently **appends** a toast (`[VERIFIED: …admin_hooks.js:97-113]`). The "no stacking" requirement means replacing the current toast instead of appending — a small change inside `showToast/1`, not in the delegate.

### G.4 Test-harness pattern for the JS (no browser needed)

`test/sigra/install/features/passkeys_js_test.exs:493-509` shows the established shape: write the module under test into a tmp dir with a stub dependency, write a `runner.mjs`, `System.cmd(node, [...])`, `Jason.decode!` the printed JSON. Reuse it for (a) `renderLocal/1` determinism with a fixed `TZ`, (b) the copy delegate's selector/payload/idempotency, (c) the toast replace-not-append behaviour.

---

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| 12-hour clock with `%Z` (`2:07 PM UTC`) | 24-hour `YYYY-MM-DD HH:MM:SS`, no zone inline | This phase | Digits stack with tabular numerals; the shell's toggle states the zone once. |
| Per-helper timestamp formatting (4 helpers) | One `timestamp/1` + one client formatter | This phase | Copy, hover, and display cannot drift. |
| `code.sg-code` copy selector | `[data-copy]` attribute | This phase | Adding a copyable element is an attribute, not a handler. |
| Copy toast `"Copied"` | `"Copied to clipboard"` + honest failure copy | This phase | Brand voice: say what happened and what to do. |
| `admin_hooks.js` shipped but unbundled | `admin_hooks.js` + an `assets/js/app.js` import | This phase | The theme switch registers in a real generated host. |

**Deprecated/outdated:**
- `Sigra.Admin.Components.activity_value/1` as a *public* formatter — it is `@doc false` but public and used by two LiveViews (`[VERIFIED: lib/sigra/admin/components.ex:1308-1316]`). Keep the name if external callers might use it, or fold it into `timestamp/1` and update both call sites plus its two tests.
- `format_date/1` in `components.ex` — becomes dead once `audit_row` migrates; delete rather than leave a second path.
- The `code.vt-code--copy` selector in the example delegate — replaced by `[data-copy]` on the chip itself.

---

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | A `setTimeout` deadline of ~1500 ms is acceptable for the timestamp failsafe. | §D, P9 | Too short → a slow bundle shows UTC then flips (visible flash); too long → a blank Local view for that window. Needs a stated number in the plan; the exact value is a judgement call, not a measured constant. |
| A2 | Feeding an admin payload to the existing `:app_js_passkeys` anchor produces `:manual_action`; a new `:app_js_admin_hooks` anchor is preferable to generalising the passkey one. | §A.2 | The `:manual_action` outcome is inferred from the `with`-else branch, not executed. If the plan instead generalises the passkey anchor, `passkeys_js_test.exs` must be re-baselined — larger blast radius, not a correctness risk. |
| A3 | `impersonation-banner` will not move (non-admin page, no topbar, no timestamps); the other 8 checkpoint slugs will. | §E.5 | If the canary moves, the guard fails and the change must be investigated as an out-of-shell leak — the correct response is to fix the leak, never allowlist. The "8 of 9" count is derived from which pages render the admin topbar, not from a measured diff; let the recapture job produce the real list. |
| A4 | Extending `admin-theme.spec.ts` is preferable to adding a new spec file. | §E.2 | If the plan adds a new spec, it must also update `spec-ownership.json`, `ADMIN_BEHAVIOR_SPECS`, and the `ci.yml` step — three extra edits with their own gates. |
| A5 | Existing adopters will not receive the SHELL-01 fix via `mix sigra.upgrade`. | §F10, Open Q1 | If the phase is expected to fix upgraded hosts too, the scope grows substantially (upgrade task must gain feature-file/injection replay). |
| A6 | A `data-utc`-bearing element inside the catalog capture will not be caught by anything other than `assert_clock_pinned!`. | P5 | If a different catalog guard also scans attribute values, the fix is the same (extend `replace_capture_stamps/2`) — low risk. |

---

## Open Questions (RESOLVED)

1. **Should `mix sigra.upgrade` deliver the theme fix to already-installed hosts?**
   - What we know: `Sigra.Upgrade.injections_to_apply/2` returns only the version sentinel and (optionally) the vault child injection (`[VERIFIED: lib/sigra/upgrade.ex:151-158]`); it never re-runs feature `files/1` or `injections/1`.
   - What's unclear: whether the milestone intends SHELL-01 to mean "fresh installs only" (the requirement text says "a freshly generated host", which reads as yes).
   - Recommendation: keep the phase scoped to fresh installs, and add one line to the CHANGELOG / post-install instructions telling upgraders to re-run `mix sigra.install` or add the two lines manually. Do **not** extend `sigra.upgrade` in this phase.

2. **Does the `sr-only` hint class exist in a `phx.new 1.8.8` host's `default.css`?**
   - What we know: `sigra_admin.css` does not define `.sr-only` (0 matches); the example's `default.css` does; and shipped admin markup **already** relies on it in five places (`components.ex:391,946,955,964,973`).
   - What's unclear: the pinned 1.8.8 archive is not installed locally (the local archive is 1.8.13), so I could not inspect its `default.css`. Because the dependency is pre-existing and shipped, this is a non-issue for this phase.
   - Recommendation: proceed; the UI-SPEC's instruction "Do not add a duplicate to `sigra_admin.css`" is correct and the dependency is already proven by the existing markup.

3. **Which exact PNGs move?**
   - What we know: 9 checkpoint slugs × 3 projects, and up to 84 design boards; the topbar toggle moves every admin page, and the timestamp change moves every timestamp-bearing board.
   - What's unclear: the exact board subset (depends on which MG boards embed `audit_row` and on render-time layout).
   - Recommendation: let the recapture job compute the diff; the plan should not hand-list PNGs, only the allowlist slugs it *intends*.

---

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Elixir / Mix | everything | ✓ | 1.19.5 (OTP 28) | — |
| PostgreSQL (local, 5432) | root `mix test`, example ExUnit | ✓ | reachable on `127.0.0.1:5432` | — |
| Ephemeral Docker PG from `tmp/db.env` | — | ✗ | `tmp/db.env` points at port **60509**, which is **closed** | Use the 5432 fallback; do **not** `source tmp/db.env` while it is stale — it would point tests at a dead port |
| `phx_new` archive | `golden_diff_test` | ✓ but **wrong version** | 1.8.13 locally vs the pinned 1.8.8 | Downgrade with `mix archive.install --force hex phx_new 1.8.8` before trusting a local golden run |
| Node | JS harness tests (`passkeys_js_test` pattern) | ✓ | present (`System.find_executable("node")`) | Those tests `flunk` if absent; CI has it |
| Playwright + browsers | example browser suite | ✓ (deps installed under `test/example/priv/playwright`) | `playwright` 1.59.1 per CI cache key | — |
| Docker | ephemeral test PG, UAT stack | ✓ | up | 5432 fallback |

**Missing dependencies with no fallback:** none.

**Missing dependencies with fallback:**
- Stale `tmp/db.env` (dead port 60509) → use the 5432 fallback.
- `phx_new` 1.8.13 instead of 1.8.8 → install the pin, or treat a local golden failure as inconclusive.

**Verified:** `env -u SIGRA_TEST_PG_* … MIX_ENV=test mix test test/sigra/admin/components_test.exs` → **44 tests, 0 failures** on the 5432 fallback.

---

## Validation Architecture

> `workflow.nyquist_validation` is absent from `.planning/config.json` → treated as **enabled**. Every requirement below has a deterministic, automated proof; none requires human UAT.

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit (Elixir 1.19.5) + Playwright 1.59.1 |
| Config file | `mix.exs` aliases (`ci`, `ci.install_golden`); `test/example/priv/playwright/playwright.config.ts` |
| Quick run command | `MIX_ENV=test mix test test/sigra/admin/components_test.exs test/sigra/install/features/admin_test.exs test/sigra/install/injector_test.exs test/sigra/install/asset_parity_test.exs test/sigra/install/css_undefined_classes_test.exs` |
| Full suite command | `MIX_ENV=test mix ci` (root) then `cd test/example && mix test --include example_app` then the `admin_behavior` Playwright seam |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command / Assertion | File Exists? |
|--------|----------|-----------|-------------------------------|--------------|
| **SHELL-01a** | `files/1` ships `admin_hooks.js` to `assets/js/admin_hooks.js` | unit | `mix test test/sigra/install/features/admin_test.exs` — assert the tuple is in `Admin.files/1` | ✅ extend |
| **SHELL-01b** | `injections/1` carries an `assets/js/app.js` injection with marker `// Sigra admin hooks:start` and the new anchor | unit | same file — pattern-match the injection list | ✅ extend |
| **SHELL-01c** | The anchor merges into a plain `app.js`, into a passkeys-injected `app.js`, and is idempotent | scaffold | New test modelled on `passkeys_js_test.exs:40-103`: write a standard `app.js`, run `mix sigra.install`, assert one marker pair, `...AdminHooks` present, `count_occurrences(app_js, "hooks:") == 1`; run twice → still one; install with passkeys → both `...PasskeyHooks` and `...AdminHooks` | ❌ Wave 0 |
| **SHELL-01d** | Non-standard `app.js` → exact manual instruction, file untouched | scaffold | same file, mirroring `passkeys_js_test.exs:80-103` | ❌ Wave 0 |
| **SHELL-01e** | The golden fixture reflects the new file in **STDOUT only** | golden | `mix ci.install_golden` → `golden_diff_test` green; `git status` shows no new file under `test/fixtures/install_golden/tree/` | ✅ exists |
| **SHELL-01f** | **Runtime:** a freshly generated host's hooks module actually executes and the theme switch works | e2e (generated host) | `scripts/ci/admin-acceptance-smoke.sh` → `admin-generated.spec.ts`: assert `window.SigraAdminHooks` is an object **and** `window.__sigraCopyDelegateInstalled === true` (hooks-set markers, not the bootstrap attribute), then click a theme segment and assert `html[data-sg-admin-theme]` changed | ✅ extend |
| **SHELL-02a** | The shell renders a UTC/Local radiogroup with roving tabindex | unit (HEEx) | `test/example/test/example_web/admin_shell_test.exs` — `role="radiogroup"`, `aria-label="Timestamps"`, `data-time-value="utc"` with `aria-checked="true"` + `tabindex="0"`, `local` with `-1` | ✅ extend |
| **SHELL-02b** | Defaults to UTC; toggling persists; reload restores | e2e | `admin-theme.spec.ts`: fresh context → UTC checked; click Local → `html[data-sg-admin-time-preference="local"]` + `localStorage["sigra.admin.timestamps"] === "local"`; reload → still Local | ✅ extend |
| **SHELL-02c** | APG keyboard parity with `ThemeSwitch` | e2e | `admin-theme.spec.ts`: focus Local, `ArrowLeft` → UTC focused **and** checked; `Home`/`End`; `Space`/`Enter` select | ✅ extend |
| **SHELL-02d** | `localStorage` unavailable → works in memory, reload falls back to UTC, no error copy | e2e | Override `Storage.prototype.getItem` to throw via `addInitScript`; assert the control still toggles and no toast appears | ✅ extend |
| **SHELL-03a** | `timestamp/1` markup: button + `data-copy` = `data-utc` = `<time datetime>`, all `YYYY-MM-DDTHH:MM:SSZ`; display `YYYY-MM-DD HH:MM:SS` | unit | `components_test.exs`: render and assert all four strings from one input | ✅ extend |
| **SHELL-03b** | `nil` → `—`, no `data-utc`/`data-copy`/`title`; wrong type raises | unit | `components_test.exs` (mirrors the existing `format_date` cases at 800-814) | ✅ extend |
| **SHELL-03c** | `NaiveDateTime` treated as UTC (design gallery) | unit | `components_test.exs` — `~N[2026-01-15 10:30:00]` → `2026-01-15 10:30:00` | ❌ Wave 0 |
| **SHELL-03d** | No admin surface prints a zone or 12-hour time | unit (guard) | Assert the rendered HTML of `audit_row`, `audit_table_row`, the sessions table, and the users index contains no `" UTC"`, no `/\d{1,2}:\d{2} (AM\|PM)/` | ❌ Wave 0 |
| **SHELL-03e** | Every `[data-utc]` on every admin surface is formatted, in the fixed 19-char shape | e2e | `admin-coherence-sweep.spec.ts` (or `admin-theme`): for each screen, `await expect.poll(() => count('[data-utc]:not([data-sg-time-formatted])')).toBe(0)` and every text matches `/^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$/` | ✅ extend |
| **SHELL-04** | `title` carries the complementary rendering in both modes | e2e | `test.use({ timezoneId: "America/New_York" })`; UTC mode → `title` starts `Local: ` and differs by the known offset; Local mode → `title` starts `UTC: ` and equals the server text | ✅ extend |
| **SHELL-05a** | Copy payload is ISO-8601 UTC `Z` regardless of mode | e2e | `context.grantPermissions(["clipboard-read","clipboard-write"])`; set Local; click a timestamp; `navigator.clipboard.readText()` matches `/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$/` and equals the element's `data-copy`, and **≠** its display text | ✅ extend |
| **SHELL-05b** | The three strings derive from one function | unit | Covered by SHELL-03a (all four equal by construction) | ✅ extend |
| **SHELL-06a** | One delegate serves `[data-copy]` only; `code.sg-code` chips migrated | unit (node harness) + e2e | Node harness: selector is `[data-copy]`; empty payload no-ops; second install is a no-op (`__sigraCopyDelegateInstalled`). e2e: a `code.sg-code` chip and a timestamp both copy their own payload | ❌ Wave 0 (harness) / ✅ e2e extend |
| **SHELL-06b** | Success toast is exactly `Copied to clipboard`, one at a time | e2e | Click two copyables within 2 s → `.sg-toast` count is 1 and its text is the success string | ✅ extend |
| **SHELL-06c** | Failure is honest | e2e | `addInitScript` stubs `navigator.clipboard.writeText` to reject; click → toast text is `Could not copy. Select the text and copy it.` | ✅ extend |
| **SHELL-06d** | The handler never throws | unit (node harness) | Invoke the listener with a non-element target and an empty `data-copy`; assert no throw | ❌ Wave 0 |
| **SHELL-07a** | Catalog previews force UTC and hide both controls | unit (HEEx) | Render the example shell with `storybook_preview`; assert no `.sg-time-switch`, no `.sg-theme-switch`, and the preview root carries `data-sg-admin-time-preference="utc"` | ✅ extend |
| **SHELL-07b** | The in-app theme control stays in Sigra's own screens | unit + e2e | `admin_shell_test.exs` (already asserts the theme switch) + `admin-theme.spec.ts` | ✅ exists |
| **SHELL-07c** | Catalog previews actually render UTC | e2e | `test/example/priv/playwright/storybook/review.spec.ts`: iframe root has `data-sg-admin-time-preference="utc"` and every formatted timestamp equals the server text | ✅ extend |

### Sampling Rate

- **Per task commit:** the targeted ExUnit files above (`~10 s`).
- **Per wave merge:** `MIX_ENV=test mix ci` + `cd test/example && mix test --include example_app`.
- **Phase gate:** the `admin_behavior` Playwright seam green on chromium (`--retries=0`), `golden_diff_test` green in `ci.install_golden`, `css_undefined_classes_test` + `asset_parity_test` + `copy_inventory_test` green, and the generated-host smoke green — before `/gsd-verify-work`.

### Wave 0 Gaps

- [ ] `test/sigra/install/features/admin_js_test.exs` — scaffold coverage for SHELL-01c / 01d (model: `passkeys_js_test.exs`).
- [ ] Anchor unit tests in `test/sigra/install/injector_test.exs` for `:app_js_admin_hooks` (plain, passkeys-present, idempotent, non-standard).
- [ ] A node harness for the formatter + copy delegate (SHELL-06a/06d) — new file, e.g. `test/sigra/install/features/admin_hooks_js_test.exs`, reusing the `run_node_script!/2` shape.
- [ ] `NaiveDateTime` + wrong-type cases for `timestamp/1` (SHELL-03c/03b).
- [ ] The "no zone, no 12-hour" markup guard (SHELL-03d).
- [ ] No framework install needed — ExUnit and Playwright are present.

---

## Security Domain

`security_enforcement` is not set to `false`; the domain is included.

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | This phase touches no credential path. |
| V3 Session Management | no | No token, cookie, or session change. The preference is `localStorage`, deliberately not a cookie. |
| V4 Access Control | no | No route, scope, or policy change. |
| V5 Input Validation | **yes** | Server: `timestamp/1` raises `ArgumentError` on a non-`DateTime`/`NaiveDateTime`/`nil` value (T-158-01) instead of rendering a populated-but-wrong value into HEEx. Client: `Intl` output is assembled field-by-field from `formatToParts`, never from untrusted string concatenation; the copy payload is read verbatim from `data-copy` and trimmed, never executed or interpolated into HTML. |
| V6 Cryptography | no | No new crypto. No token, hash, or key. |

### Known Threat Patterns for this stack

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| DOM-based XSS via a `data-copy`/`title` value | Tampering / Elevation | Server values are HEEx-escaped attributes; the client writes with `textContent` / `setAttribute`, never `innerHTML`. |
| Malicious `data-copy` payload exfiltration | Information disclosure | The delegate copies only the clicked element's own attribute; there is no read from `textContent` of arbitrary ancestors and no network call. |
| Clipboard write silently failing (operator believes they copied a credential/ID) | Repudiation | The failure path shows an explicit, actionable toast; silent failure is forbidden by the contract. |
| Prototype pollution via a crafted `localStorage` value | Tampering | The preference is coerced by strict equality (`=== "local"` else `"utc"`); never used as an object key or `eval`'d. |
| Layout-shift / clickjacking via hidden-but-present timestamps | Spoofing | `visibility: hidden` (not `display: none`) keeps the box; the suppression is bounded by a timer so content cannot stay invisible. |
| Copy handler throwing and breaking the whole delegated listener | Denial of service | Every path is `try`/`catch`-guarded and the handler returns early on any non-element target. |

**No secrets, no PII, no new trust boundary.** The only data crossing is a UTC timestamp already visible on screen.

---

## Sources

### Primary (HIGH confidence — read this session, with line ranges)
- `lib/sigra/install/features/passkeys.ex:51-57` — the `assets/js/app.js` injection to mirror
- `lib/sigra/install/features/admin.ex:28,67-78` — `files/1` and `injections/1` to extend
- `lib/sigra/install/injection.ex:29-30` — `%Injection{}` field contract
- `lib/sigra/install/injector.ex:93-97 (runner), 149-155, 606-612, 643-716` — anchor dispatch and the passkey-specific merge that blocks reuse
- `lib/sigra/install/runner.ex:93-106` — silent skip when the injection target is absent; marker short-circuit
- `lib/sigra/upgrade.ex:151-158` — upgrade does not replay feature files/injections
- `lib/sigra/admin/components.ex:817,822,870,1277-1292,1309-1332` — the four competing renderers
- `lib/sigra/admin/live/users_index_live.ex:224,260,712-721` — activity + registered date
- `lib/sigra/admin/live/organization_live.ex:130,158-161` — invitation expiry (date-only)
- `lib/sigra/admin/live/user_sessions_live.ex:167-169`, `user_show_live.ex:110-112,340-350` — `activity_value` call sites
- `priv/templates/sigra.install/admin/admin_hooks.js:25,85-113,493-540,1055-1141,1143-1155` — storage key, toast helper, copy delegate, `ThemeSwitch`, exports
- `priv/templates/sigra.install/admin/sigra_admin.css:660-753,1579-1593,2765-2800` — theme switch CSS, `.sg-code`, toast
- `priv/templates/sigra.install/admin/components/admin_shell.ex:28-46,96-126` — bootstrap and theme-switch markup
- `test/example/lib/example_web/components/admin_shell.ex:13,30,54,144,184` — `storybook_preview` (example-only)
- `test/example/lib/example_web/components/layouts/root.html.heex:1-40` — storybook theme pin script
- `test/support/install_fixture.ex:50-53,333-341` — `--no-assets` scaffold + tracked dirs
- `test/sigra/install/golden_diff_test.exs:135-168` — fixture tree comparison semantics
- `test/sigra/install/asset_parity_test.exs:49-182,303-305` — template↔example↔golden relations, snippet registration, rebless runbook
- `test/sigra/install/features/passkeys_js_test.exs:19-103,465-509` — the scaffold + node-harness patterns
- `test/sigra/install/features/admin_test.exs:24-70,261-276` — `files/1` and template-existence assertions
- `test/sigra/admin/components_test.exs:95,98,712-731,777-814,846-859` — byte goldens and formatter tests that will move
- `test/example/test/example_web/admin_shell_test.exs:12-71` — shell markup assertions
- `test/example/test/example_web/catalog_test.exs:80-140,579-629` — clock pin + capture-stamp replacement (Pitfall P5)
- `test/example/priv/playwright/tests/admin-theme.spec.ts:489-524,1927-1952` — no-flash pattern and radiogroup keyboard test
- `test/example/priv/playwright/tests/admin-generated.spec.ts:655-703` — generated-host theme assertions
- `test/example/priv/playwright/tests/admin-checkpoints.spec.ts:150-179,225-424` — checkpoint slugs, CI tolerances, the impersonation-banner page
- `test/example/priv/playwright/tests/previous-release-css-compat.spec.ts:55,144-146` — frozen previous-release fixture (do not touch)
- `test/example/priv/playwright/playwright.config.ts:27-28` — `ADMIN_BEHAVIOR_SPECS`
- `test/example/priv/playwright/spec-ownership.json` — the manifest that must reconcile
- `test/sigra/planning/phase_234_playwright_inventory_contract_test.exs:58-78` — the reconciliation gate
- `scripts/ci/snapshot-canary-guard.sh:52-59` — canary must never be allowlisted
- `scripts/ci/admin-css-conformance.sh`, `scripts/ci/admin-token-completeness.sh` — merge-blocking CSS guards
- `test/support/brand/css_gap.ex:22-23` — which trees the class-coverage guard scans
- `test/support/brand/copy_inventory.ex:56,95` — lanes and the `.js` extraction exclusion
- `mix.exs:157-166` — the `ci` alias

### Secondary (MEDIUM confidence)
- `.github/workflows/ci.yml:742-816` (`example_unit_smoke`), `:1284-1370` (`example_playwright_shard`, the `admin_behavior` step's explicit spec list), `:1518+` (`generated_admin_playwright_smoke`), `:1843-1970` (`admin_design_recapture`), `:2089+` (`admin_checkpoint_recapture`) — CI lane wiring and recapture dispatch
- `guides/reference/admin-design-contract.md:1-22,24+` — the Job → Component Mapping table that gains the `timestamp` entry
- `CLAUDE.md` — "Admin UI Direction" (binding) and the local-prerequisites section

### Tertiary (LOW confidence — needs confirmation)
- The exact `setTimeout` deadline for the failsafe (A1) — a judgement call, not a measured constant.
- The exact subset of design-board PNGs that will move (Open Q3).

---

## Metadata

**Confidence breakdown:**
- **Standard stack: HIGH** — no new dependency; every API used is already in the shipped code or a browser platform API, and all named `--sg-*` tokens were verified present in the shipped CSS.
- **Architecture: HIGH** — the install chain, the renderer inventory, the theme-switch template, the bootstrap, and the copy delegate were all read in full this session with line citations. Two UI-SPEC claims were refuted against the code (golden tree contents; `storybook_preview` scope) and corrected here.
- **Pitfalls: HIGH** — each pitfall is anchored to a specific guard or line range (golden tracked-dirs, the catalog clock token, `CssGap`'s scan roots, the canary allowlist rule, the three hook copies with no parity test).
- **Blast radius of snapshot recapture: MEDIUM** — the checkpoint slug list is exact (9 × 3); the design-board subset depends on render-time layout and is left to the recapture job.

**Research date:** 2026-12-22
**Valid until:** 2027-01-21 (30 days) — the codebase moves fast around the admin shell; re-verify the `asset_parity_test` table and the snapshot slug lists if more than a few weeks pass.
