# Phase 262: Words and Layout - Pattern Map

**Mapped:** 2026-11-16
**Files analyzed:** 31 planned source, fixture, and test targets (grouped by slice below)
**Analogs found:** 31 / 31

This map preserves the locked 4a → acceptance gate → 4b/4c order and three separate PR boundaries. Keep admin markup/styles in `sg-*`; generated host auth and organization screens use `sigra-auth-*`. Routes, route helpers, function names, tier-1 exact strings, persisted data, and auth behavior remain frozen. All analog paths below were checked with `git ls-files` and are tracked sources, not ignored install mirrors.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `lib/sigra/admin/components.ex` | component / utility | transform | same file, `activity_value/1` and existing shared components | exact |
| `lib/sigra/admin/live/users_index_live.ex` | controller (LiveView) | request-response | same file, current filters/status/list rows | exact |
| `lib/sigra/admin/live/user_show_live.ex` | controller (LiveView) | request-response | `user_sessions_live.ex` and shared components | role-match |
| `lib/sigra/admin/live/user_sessions_live.ex` | controller (LiveView) | CRUD / request-response | same file, scope-safe revoke and confirmation flow | exact |
| `lib/sigra/admin/live/audit_user_live.ex` | controller (LiveView) | request-response | `audit_index_live.ex` and `Sigra.Admin.Components.audit_*` | role-match |
| `lib/sigra/admin/live/index_live.ex` | controller (LiveView) | request-response | same file, overview task/summary components | exact |
| `lib/sigra/admin/live/audit_index_live.ex` | controller (LiveView) | CRUD / request-response | same file, filters, pagination, empty state | exact |
| `lib/sigra/admin/live/organization_live.ex` | controller (LiveView) | request-response | `index_live.ex` / `audit_index_live.ex` list composition | role-match |
| `lib/sigra/admin/live/branding_live.ex` | controller (LiveView) | CRUD / request-response | same file and `Sigra.Admin.Components` branding controls | exact |
| `priv/templates/sigra.install/admin/sigra_admin.css` | config / stylesheet | transform | same stylesheet; Phase 261 tokens and `sg-*` layers | exact |
| `lib/mix/tasks/sigra.doctor.ex`, `lib/sigra/doctor.ex` | utility / diagnostic | request-response | same task and pure diagnostic module | exact |
| `priv/templates/sigra.install/core/login_html.ex` | component/template | request-response | same template and `auth_ui_contract_test.exs` | exact |
| `priv/templates/sigra.install/core/registration_live.ex`, `registration_html.ex` | controller/template | request-response | same templates; `login_html.ex` copy boundary | role-match |
| `priv/templates/sigra.install/core/emails.ex` | service/template | event-driven | same email builders and HTML/text branches | exact |
| `priv/templates/sigra.install/organizations/**` (presentation in generated organization pages) | component/template | request-response | `invitation_accept_live.ex` and generated auth templates | role-match |
| `priv/templates/sigra.install/organizations/components/org_switcher.ex` | component/template | request-response | same component and `test/example/lib/example_web/components/org_switcher.ex` | exact |
| `test/example/lib/example_web/components/org_switcher.ex` | component/template copy | request-response | generated switcher template above | exact |
| `priv/templates/sigra.install/passkeys/config_injection.ex` | config/template | transform | same EEx injection and `generator_passkey_primary_login_test.exs` | exact |
| `test/sigra/admin/components_test.exs`, `test/sigra/admin/live/*` (4a and 4b coverage) | test | request-response | `test/sigra/install/features/admin_test.exs` | role-match |
| `test/sigra/install/features/admin_test.exs` | test | request-response | same generated admin render/parity suite | exact |
| `test/sigra/brand/catalog_test.exs`, `catalog_diff_test.exs` | test | transform | same catalog writer/normalizer/diff harness | exact |
| `test/sigra/brand/copy_contract_test.exs`, `copy_inventory_test.exs`, `test/fixtures/brand/copy-inventory/*.tsv`, `copy-baseline.json` | test / fixture | transform | same `CopyScan` / `CopyInventory` and shrink-only baseline | exact |
| `test/sigra/brand/css_contrast_test.exs`, `css_contract_test.exs`, `contrast_pairs_test.exs` | test | transform | same CSS token/contrast assertions | exact |
| `test/sigra/install/auth_ui_contract_test.exs` | test | request-response | same generated auth class/copy contract suite | exact |
| `test/sigra/install/generator_passkey_primary_login_test.exs` | test | request-response | same template rendering contract | exact |
| `test/sigra/install/asset_parity_test.exs`, `golden_diff_test.exs` | test | transform / file-I/O | same template/example/golden parity and guarded rebless | exact |
| `test/sigra/doctor_test.exs`, `test/sigra/mix/tasks/doctor_task_test.exs` | test | request-response | same pure diagnostic and CaptureIO task seam | exact |
| `test/example/priv/playwright/tests/admin-design.spec.ts` | test | request-response | same admin theme/readiness/axe browser suite | exact |
| `test/example/priv/playwright/tests/*auth*.spec.ts`, `passkey-login.spec.ts`, `organizations.spec.ts` | test | request-response | `passkey-login.spec.ts` and `organizations.spec.ts` | role-match |
| `test/example/test/example_web/catalog_test.exs` and generated auth/email catalog capture | test | transform | `test/sigra/brand/catalog_test.exs` capture lanes | role-match |

The target set spans all explicit context/research targets plus implied verification surfaces: both copies of generated templates, catalog/copy/contrast contracts, and browser checks. Treat “organizations/**” as markup/copy changes only; no auth or route behavior is in scope.

## Pattern Assignments

### 4a — support path (hard gate)

**Shared status and time component —** extend `Sigra.Admin.Components`; keep `sg-status-pill` for its existing decision details and add a distinct text-bearing `status_mark`. Existing imports are Phoenix component imports and HEEx stays inside the shared module:

**Imports and component ownership** (`lib/sigra/admin/components.ex`, lines 1–12, 34):

```elixir
defmodule Sigra.Admin.Components do
  @moduledoc """
  Lib-owned canonical admin component set for Sigra's admin LiveViews.
  ...
  Each component emits only `sg-*` CSS classes defined by the design contract.
  """
  use Phoenix.Component
```

**Timestamp helper to adapt** (`lib/sigra/admin/components.ex`, lines 1195–1202):

```elixir
@doc false
def activity_value(%DateTime{} = at), do: Calendar.strftime(at, "%Y-%m-%d %H:%M")

@doc false
def activity_value(_), do: "Not available"
```

Convert the instant to `Etc/UTC` before formatting and include `%Z` on the same line. Use the existing stateless component conventions and preserve `Not available` fallback. For status precedence, use existing persisted state only. The current list checks `confirmed_at`, `locked_at`, and `deleted_at` (`lib/sigra/admin/live/users_index_live.ex`, lines 398–404); scheduled deletion specifically requires both `deleted_at` and `scheduled_deletion_at` (`lib/sigra/account/deletion.ex`, lines 121–128). Visible wording remains “Deletion scheduled”; do not infer a finalized deletion from `deleted_at` alone.

**Support LiveViews —** `users_index_live.ex`, `user_show_live.ex`, and `user_sessions_live.ex` already own their respective search/list, detail, and session flows. Preserve their scope and return-path logic. `UserSessionsLive` imports shared components and delegates detail loading through existing scope-safe modules (`user_sessions_live.ex`, lines 1–10, 23–29). Use its existing `confirm_action` state for a dialog copy/accessibility update; keep handlers and authorization unchanged. Existing list status assembly is:

```elixir
defp status_pills(row) do
  []
  |> maybe_append(is_nil(row.user.confirmed_at), {"Unconfirmed", "warn"})
  |> maybe_append(row.user.locked_at, {"Locked", "risk"})
  |> maybe_append(row.user.deleted_at, {"Deletion scheduled", "warn"})
end
```

**Test analog:** `test/sigra/install/features/admin_test.exs` covers generated admin rendering/parity; `test/sigra/admin/components_test.exs` is the direct unit-test home for shared helper/component output. Browser assertions should follow `admin-design.spec.ts`: wait for the connected LiveView (`[data-phx-session].phx-connected`) and use roles/stable selectors; do not use sleeps. Catalog changes belong to the after lane and must be reviewed for both themes. This slice's normalized-HTML, contrast, axe, enumeration, lexicon, previous-CSS, and shrinking-copy-baseline checks are a hard dependency before any 4b/4c work.

### 4b — remaining admin pages and CSS/doctor compatibility

**Page analogs:** Keep each LiveView's existing page archetype and shared `Sigra.Admin.Components` usage. `audit_user_live.ex` should follow the audit row/table/pagination and empty-state patterns in `audit_index_live.ex`; overview stays on `index_live.ex` summary/task components; organizations follows existing collection/list compositions; `branding_live.ex` remains the workbench owner. Preserve route helpers and scope handling. Use only additive `sg-*` CSS/BEM rules and the Phase 261 `--sg-*` tokens for selected rows/current tabs, with Light/Dark/System behavior.

**Stylesheet parity and stamp:** the tracked generated stylesheet is `priv/templates/sigra.install/admin/sigra_admin.css`; its example and golden copies are parity outputs. The existing asset test documents the contract: the first-line integer is a CSS contract level, and checks template/example/golden equality (`test/sigra/install/asset_parity_test.exs`, lines 319–345). Follow that contract when introducing the old-CSS compatibility check; do not create a second CSS system.

**Doctor boundary:** keep library diagnostics pure (`lib/sigra/doctor.ex`, lines 7–16), and keep console formatting/warnings in `Mix.Tasks.Sigra.Doctor` (`lib/mix/tasks/sigra.doctor.ex`, lines 82–89, 96–110). `run_with_opts/1` is the existing injection seam. A stale generated CSS level should add a nonfatal warning without changing the diagnostic result map or exit verdict.

**Catalog and browser tests:** `Sigra.Brand.CatalogTest` provides deterministic normalization, privacy checks, and opt-in after capture (`test/sigra/brand/catalog_test.exs`, lines 5–24, 30–50). Extend capture coverage per changed screen/state/theme; never overwrite the committed before tree. Keep generated asset changes aligned across template, example, and golden paths and spend no more than the single phase-approved golden rebless. Use `admin-design.spec.ts` for theme, LiveView readiness, and full-page axe structure (lines 23–40, 50–76).

### 4c — generated auth, organization screens, and email

**Generated auth markup and copy:** generated templates use `use <%= web_module %>, :html`, import their generated auth components, and `use Gettext` with the frozen `sigra` domain. `login_html.ex` is the strongest analog for accessible form labels, stable IDs, neutral classes, and table-approved “Sign in” msgids (`priv/templates/sigra.install/core/login_html.ex`, lines 15–30, 33–70):

```elixir
use <%= web_module %>, :html
import <%= web_module %>.SigraAuthComponents
use Gettext, backend: <%= web_module %>.Gettext

<.header>
  {dgettext("sigra", "Sign in")}
  <:subtitle>{dgettext("sigra", "New here?")}</:subtitle>
</.header>
...
<.input field={f[:email]} type="email" label={dgettext("sigra", "Email")} autocomplete="username webauthn" required />
```

Apply the approved rename table before changing msgids; wrap eligible raw literals with `dgettext("sigra", original_text)` while preserving exact source text. Keep route expressions, function names, and identity-safe behavior unchanged. `registration_live.ex` and `registration_html.ex` own their own generated surfaces; update both where copy appears. `emails.ex` renders HTML and plain-text bodies from each builder (`priv/templates/sigra.install/core/emails.ex`, lines 19–62, 65–92, 94–120). Keep the two branches semantically aligned and action-first. Auth-neutral surfaces must use only `sigra-auth-*` and must not display Sigra identity except the explicit opt-in text footer.

**Organization template and example parity:** the existing generated `org_switcher.ex` currently demonstrates generated EEx conventions and organization action semantics (lines 20–29, 59–76), with a tracked example counterpart at `test/example/lib/example_web/components/org_switcher.ex`. Convert presentation classes/copy in both copies consistently; preserve POST + CSRF and all routes. Treat the remainder of `organizations/**` as generated-template presentation, retaining the same template/example/golden parity protections. Do not port admin `sg-*` or third-party `vt-*` styling into host-auth surfaces.

**Passkey default:** `config_injection.ex` is an EEx insertion into new installs; keep the substitution in that template. Its current `rp_name: "<%= app_name %>"` shape (`priv/templates/sigra.install/passkeys/config_injection.ex`, lines 2–8) is the correct boundary. Generated configuration must resolve from the product name and must not rewrite an installed host's configuration.

**Tests:** `AuthUIContractTest` is the direct contract for generated auth classes, copy, and cross-lane exclusions (`test/sigra/install/auth_ui_contract_test.exs`, lines 27–53, 55–66, 86–100). `GeneratorPasskeyPrimaryLoginTest` checks template output and frozen paths/IDs (`test/sigra/install/generator_passkey_primary_login_test.exs`, lines 6–36). Extend these patterns for unique label/ID association, 320px/200% reflow, all touched generated auth surfaces, axe coverage, and host identity absence. Inventory raw literals separately from lexicon checks; define scanner coverage and make the exception baseline shrink-only. Keep the copy inventory in fixture/TSV form—no runtime copy map.

## Shared Patterns

### Frozen boundaries and delivery sequence

Apply the 4a support-path gate first. Do not start 4b or 4c until its required evidence passes. Keep three distinct PRs in order: 4a, then 4b, then 4c. Preserve routes, route helpers, function names, frozen tier-1 strings, persistence, and auth semantics. Keep enumeration parity on each touched pre-auth surface. Only one golden rebless is allowed; isolate mechanical fixture changes in a separate commit after template/example parity is final.

### Admin and host-auth styling ownership

| Surface | Source | Required classes | Apply to |
|---|---|---|---|
| Operator admin | `priv/templates/sigra.install/admin/sigra_admin.css` and `Sigra.Admin.Components` | `sg-*`, BEM, existing cascade layers, `--sg-*` tokens | All admin LiveViews and generated admin shell |
| Host auth / organization flows | `priv/templates/sigra.install/core/sigra_auth.css`, auth components and `organizations/**` | `sigra-auth-*` only | Generated host-user pages, emails, organization switcher |

### Copy, catalog, and generated parity

- Use the brand glossary/rubric; keep identity-boundary auth responses generic and uniform.
- `dgettext("sigra", ...)` is the existing localization boundary. A msgid changes only when an explicit rename-table row authorizes it.
- Keep raw-literal inventory and its shrink-only allowlist distinct from lexicon/frozen-surface tests; passing one does not prove the other.
- Catalog source: `test/sigra/brand/catalog_test.exs`; inspect normalized after output and `catalog-diff` by surface/state/theme. Never regenerate the frozen before baseline.
- Generated output parity: `test/sigra/install/asset_parity_test.exs` and `golden_diff_test.exs`; keep template, example, and golden trees synchronized.

### Accessibility and deterministic browser checks

Use visible status words and explicit labels; never depend on color alone. Keep modal title/consequence, keyboard actions, focus visibility, and return focus. Browser tests wait for LiveView readiness and use role selectors/stable hooks. Reuse `test/example/priv/playwright/tests/admin-design.spec.ts` for theme/axe patterns and touched auth specs for generated host pages.

## No Analog Found

No phase target lacks an analog. New `status_mark` geometry and the explicit stale-CSS warning behavior are new requirements; implement them within the existing shared component and doctor-task seams above rather than creating new styling or diagnostics frameworks.

## Metadata

**Analog search scope:** `lib/sigra/admin/`, `lib/mix/tasks/`, `lib/sigra/doctor.ex`, `priv/templates/sigra.install/{admin,core,organizations,passkeys}/`, `test/sigra/{admin,brand,install}/`, `test/example/{lib,priv/playwright,test}/`
**Files scanned:** 31 planned targets plus 5 direct supporting analogs
**Tracked-source gate:** all named code/test analogs verified by `git ls-files`; no `.gsd/capabilities` mirror paths used
**Pattern extraction date:** 2026-11-16
