# Phase 269: Review Runtime and Feasibility - Research

**Researched:** 2026-11-21
**Domain:** Phoenix LiveView routing, example-only Storybook integration, build isolation
**Confidence:** MEDIUM

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

### Runtime and dependency
- D-01: Use the existing `test/example` host and opt in on a loopback development launch with synthetic records. Start with an example-only `:dev` dependency. Document any narrowly justified `:test` exposure for proof.
- D-02: Assess Phoenix Storybook 1.5.0 against the actual example lock and supported local/CI targets. Lock the compatible resolution only after checking the native dependency, advisory and asset footprint. Keep the library, published package, generated installer and deployed example independent of Storybook.
- D-03: Preserve the example global-admin access boundary at HTTP and connected LiveView. Test the disabled and non-loopback Docker launch boundaries. Stop before catalog expansion if small example-owned integration cannot preserve them.

### Preview and evidence
- D-04: Use the production component and Users renderer, real CSS and Kiln assets, public `--sg-*` names, and the native Storybook shell. Use the minimum documented preview isolation that preserves theme, reflow and keyboard focus. No duplicate production template.
- D-05: Use a small deterministic Tasklane fixture through the existing render seam, and a link into the real mounted app for routing and authentication. Full product task authoring belongs to Phase 270.
- D-06: Run fast source and fixture checks before build and browser verification. Record exact resolution and observed cold/warm cost. Prove both the valid enabled runtime and its absence from the other environments. Apply the roadmap's cut line if fidelity, auth, or compatibility would require broader product work.

### The agent's Discretion
- Choose the minimal documented encoding, adapter location, preview isolation and focused verification seam based on the actual package and host behavior within the decisions above.

### Deferred Ideas (OUT OF SCOPE)
- The complete Tasklane catalog and mounted investigation belong to Phase 270. The milestone audit and visible review belong to Phase 271. A backdrop catalog inventory, new comparison matrix, adopting a second fictional brand, legacy gallery retirement and unrelated delivery work are outside the phase.
</user_constraints>

[VERIFIED: .planning/phases/269-review-runtime-and-feasibility/269-CONTEXT.md:13-57]

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| STORY-01 | An example-only Phoenix Storybook starts on an opt-in, loopback development endpoint. It shows a production primitive, a full production Users screen, and a working link into the mounted product. The resolved dependency, native compilation and asset cost are recorded from the actual build. | Exact published dependency compatibility fits the current Phoenix/LiveView lock on paper. Use an example-only route adapter, direct production render seam, existing app layout/assets in the isolated screen, then record actual lock/build/browser evidence. |
| STORY-02 | The HTTP and connected preview preserve the example admin access boundary. A disabled review launch, including the Docker bind mode, exposes no catalog route, assets or live connection. The library package, production example and fresh generated host work without Storybook. | Use both the example global-admin Plug pipeline and matching LiveView mount hooks; compile Storybook routes/assets off for disabled and production builds. Prove those builds rather than inferring from configuration. |
| STORY-03 | The preview loads the shipped admin CSS, Kiln fonts and marks, and preserves public `--sg-*` names. A real browser verifies Light, Dark and System behavior plus focus and reflow on the full Users preview. The Storybook shell retains its native styling. | Keep stock shell routes/layout; render the full Users screen in the package iframe route with the existing Example root layout under an admin-prefixed Storybook path. Load current CSS and marks, then prove computed theme, focus, network and reflow in the browser. |

[VERIFIED: .planning/REQUIREMENTS.md:11-15]

## Summary

Phoenix Storybook 1.5.0 is feasible for this example if Phase 269 accepts a small, pinned, example-owned router adapter around one private package helper. The public router macro does not accept an authentication hook: the pinned implementation calls an internal `__options__/4` helper that hardcodes the package mount hook. That helper returns the stock root layout, session MFA and route-private metadata, so an adapter can retain them while composing the package hook with Sigra's existing authentication and global-admin hooks. This is private API and must be pinned and guarded by route/auth contract tests; it does not require a shell fork, copied template, or product-library change. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L55-L162] [CITED: https://phoenix-live-view.hexdocs.pm/1.1.28/security-model.html]

The full Users specimen should be an example story that invokes the public production `UsersIndexLive.render/1` with deterministic assigns. Its database/config lookup is in `mount/3` and query loading is in `handle_params/3`; Storybook child examples cannot implement `handle_params/3`. Use a primitive inline, and test the full screen in Storybook's optional iframe route with the existing Example root layout. The existing favicon predicate only matches admin paths, so either show the production marks through the AdminShell used in the story or mount under `/admin/storybook` if the root-layout favicon itself is required. Leave `PhoenixStorybook.LayoutView.root` in place for the native catalog shell. [VERIFIED: lib/sigra/admin/live/users_index_live.ex:17-44,76-90] [CITED: https://phoenix-storybook.hexdocs.pm/PhoenixStorybook.Story.html] [CITED: https://phoenix-storybook.hexdocs.pm/PhoenixStorybook.Router.html] [VERIFIED: test/example/lib/example_web/components/layouts.ex:34-42] [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/live/story/component_iframe_live.ex#L17-L19]

The current example lock contains the exact values `"phoenix": {:hex, :phoenix, "1.8.5"` and `"phoenix_live_view": {:hex, :phoenix_live_view, "1.1.28"`; Phoenix Storybook 1.5.0 declares Phoenix `~> 1.8.1` and LiveView `~> 1.1.21 or ~> 1.2.0`, so resolution is compatible on paper. Its Markdown dependency is declared `~> 0.12`, which permits current MDEx 0.14.7; MDEx 0.14.7 depends on mdex_native `>= 0.3.2`. Lock a non-vulnerable MDEx release only after resolving and building the actual tree. No dependency resolution, NIF compilation, or browser run was performed during this research, so cost and runtime success remain phase evidence, not findings. [VERIFIED: test/example/mix.lock:38,42] [CITED: https://hex.pm/packages/phoenix_storybook/1.5.0/dependencies] [CITED: https://hex.pm/packages/mdex/versions] [CITED: https://hex.pm/packages/mdex/0.14.7/dependencies]

Do not interpret a disabled Storybook launch as a disabled dependency in the development Docker image. The current Dockerfile runs with `MIX_ENV=dev`, fetches and compiles dependencies before it sets the external bind value, then compiles the app. A normal `:dev` Storybook dependency will therefore incur its MDEx/NIF cost in that image even if the router macros are compiled off. The requirement asks for routes, assets and Storybook live content to be absent in disabled mode; it does not require the development Docker image to omit the dev dependency. Record this cost. Keep Storybook absent from production/library/generated-host dependency graphs and compile outputs. [VERIFIED: scripts/uat/Dockerfile.example:19-21,43-75] [VERIFIED: .planning/REQUIREMENTS.md:14]

**Primary recommendation:** Use Phoenix Storybook 1.5.0 only in `test/example`; make a pinned adapter that keeps stock shell routes, adds the global-admin LiveView mount hooks, and retains the iframe route for the full Users view. Compile both Storybook route and asset macros off in disabled Docker and production builds. Use direct `href` links so `helpers: false` stays unchanged. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex] [VERIFIED: test/example/lib/example_web.ex:22-30]

## Project Constraints (from AGENTS.md)

- Preserve the `sg-*` cascade-layer/BEM system, the public `--sg-*` tokens, current Kiln brand guidance, and Light/Dark/System behavior. [VERIFIED: AGENTS.md:3-10] [VERIFIED: test/example/AGENTS.md:5-18]
- Keep browser checks deterministic: role-based selectors, stable hooks, LiveView readiness and no sleeps. [VERIFIED: AGENTS.md:10] [VERIFIED: test/example/AGENTS.md:7]
- Use existing patterns or small local wiring for this bounded need; any dependency needs a clear example-only boundary and measured benefit. [VERIFIED: AGENTS.md:14-16]
- Follow the existing admin UI principles and design contract; do not create a second theme or copy the production Users template. [VERIFIED: AGENTS.md:3-9] [VERIFIED: .planning/phases/269-review-runtime-and-feasibility/269-CONTEXT.md:24-28]
- Keep changes in the example and planning evidence. Do not change the library, published package, generated installer or deployed example for this phase. [VERIFIED: .planning/REQUIREMENTS.md:39]
- Run the cheapest format/source/contract and browser-list checks before long builds or suites; fix preflight failures before proceeding and preserve missing-evidence failures. [VERIFIED: AGENTS.md:18-27]
- In `test/example`, follow the existing Phoenix/Elixir rules: use HEEx, route scopes carefully, use existing component/form helpers, and do not use `String.to_atom/1` on user input. [VERIFIED: test/example/AGENTS.md:56-60,83-119,142-171]
- Use `mix precommit` after implementation changes. Do not use `mix deps.clean --all` without a concrete reason. [VERIFIED: test/example/AGENTS.md:5] [VERIFIED: test/example/AGENTS.md:64-79]
- Any Docker resource created for verification must be named for this project/task and removed after use; never use global prune. [VERIFIED: AGENTS.md:27]

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Opt-in route and dependency boundary | Frontend Server (SSR) | Build configuration | Router macros and Mix dependency selection determine what compiles and is exposed. |
| HTTP and connected admin authorization | API / Backend | Frontend Server (SSR) | The HTTP Plug pipeline handles the initial request; LiveView `live_session` hooks repeat auth and scope checks on mount. |
| Full Users story and fixture | Frontend Server (SSR) | Browser / Client | The story calls the production renderer with stable fixture assigns; browser is responsible for focus, theme and reflow proof. |
| Product CSS, fonts and marks | CDN / Static | Browser / Client | Example endpoint serves shipped static assets; the browser verifies their payload and computed effect. |
| MDEx native compilation | Build configuration | — | Mix resolves and compiles the transitive native dependency before the app starts. |

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Phoenix Storybook | 1.5.0 | Story shell, story discovery, inline specimens and iframe examples | Exact approved package and published router/story implementation researched. [CITED: https://hex.pm/packages/phoenix_storybook/1.5.0/dependencies] |
| Phoenix | 1.8.5 locked | Example router and HTTP boundary | Current example lock satisfies Storybook's declared Phoenix range. [VERIFIED: test/example/mix.lock:38] [CITED: https://hex.pm/packages/phoenix_storybook/1.5.0/dependencies] |
| Phoenix LiveView | 1.1.28 locked | Story shell and connected mount authorization | Current example lock satisfies Storybook's declared LiveView range; its security guide requires checks at HTTP and connected mount. [VERIFIED: test/example/mix.lock:42] [CITED: https://hex.pm/packages/phoenix_storybook/1.5.0/dependencies] [CITED: https://phoenix-live-view.hexdocs.pm/1.1.28/security-model.html] |

### Supporting

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| MDEx | Candidate 0.14.7; exact lock unverified | Transitive Markdown rendering | Phoenix Storybook declares `~> 0.12`; lock a release at or above fixed advisory floors after actual resolution. [CITED: https://hex.pm/packages/phoenix_storybook/1.5.0/dependencies] [CITED: https://hex.pm/packages/mdex/0.14.7/dependencies] [CITED: https://osv.dev/vulnerability/CVE-2026-53426] |
| mdex_native | Candidate 0.3.2 or newer; exact lock unverified | Rust-backed native Markdown functions | Track its precompiled artifact and target compatibility in the real build; MDEx 0.14.7 requires `>= 0.3.2`. [CITED: https://hex.pm/packages/mdex/0.14.7/dependencies] [CITED: https://hex.pm/packages/mdex/0.14.5/files/guides/compilation.md] |
| ExUnit / Phoenix LiveViewTest | Existing example toolchain | Route and hook contract tests | Use focused HTTP and connected mount tests without adding a test dependency. [VERIFIED: test/example/mix.exs:13,82-87] |

**Dependency boundary:** Add Storybook to the example only, beginning with `:dev`. A narrowly justified `:test` scope may be needed for router/auth contract tests; if used, document it as test-only and prove production dependency absence. The current host has `{:phoenix, "~> 1.8.5"}` and `{:phoenix_live_view, "~> 1.1.0"}` in `test/example/mix.exs`, and the lock has Phoenix `1.8.5` and LiveView `1.1.28`. [VERIFIED: test/example/mix.exs:41-50] [VERIFIED: test/example/mix.lock:38,42]

**Native build note:** The local host reports `Darwin arm64`, Elixir/Mix 1.19.5 and OTP 28; `rustc` and `cargo` are absent. MDEx 0.14.5's official guide lists precompiled targets including `aarch64-apple-darwin` and `aarch64-unknown-linux-gnu`, but the exact 0.14.7 resolution and this host's native build were not tested. [VERIFIED: local runtime probe] [CITED: https://hex.pm/packages/mdex/0.14.5/files/guides/compilation.md]

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| A small pinned adapter around Phoenix Storybook's private router helper | Stop before integration and report the public router macro cannot enforce the required LiveView hook | A stop is unnecessary at this scope: exact 1.5.0 source exposes the stock session/root/route metadata through a private helper that an example-only adapter can preserve and extend. The cost is upgrade coupling, mitigated by an exact lock and contract tests. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L115-L162] |

**Installation:** No package was installed during research. Use the existing example Mix project; do not add Storybook to the library's dependency list. [VERIFIED: test/example/mix.exs:41-71] [VERIFIED: .planning/REQUIREMENTS.md:39]

## Dependency Decision During Execution

The example began at LiveView 1.1.28. EEF published an advisory on 2026-11-20 that affects the router-level connected authorization hook this review relies on. The fixed 1.1 release is 1.1.34. Pin that version in the example lock within its existing `~> 1.1.0` requirement and rerun the focused connected authorization proof on the exact candidate. [EEF advisory](https://cna.erlef.org/cves/CVE-2026-126334.html) · [Hex release metadata](https://hex.pm/api/packages/phoenix_live_view/releases/1.1.34)

A disposable resolution using `mix deps.update phoenix_live_view --only dev` also upgraded twelve locked dependencies. In a fresh disposable candidate, `mix deps.unlock phoenix_live_view` followed by `mix deps.get --only dev` changed just the LiveView entry relative to the candidate that introduced Storybook. Keep the narrower resolution. Candidate builds and browser results are recorded separately during execution. Existing library and generated-consumer dependency audits need their own resolution.

## Package Legitimacy Audit

The available package-legitimacy seam accepts npm, PyPI and crates ecosystems, not Hex, so it could not issue a verdict for these Hex packages. Treat this as “no verdict,” not as approval or a suspicious-package flag. Review exact Hex lock, release checksums, advisories and native build before accepting. [VERIFIED: local GSD seam supports npm/pypi/crates only] [CITED: https://hex.pm/packages/phoenix_storybook/1.5.0/dependencies] [CITED: https://hex.pm/packages/mdex/versions]

| Package | Registry | Age / release date | Downloads | Source Repo | Verdict | Disposition |
|---------|----------|--------------------|-----------|-------------|---------|-------------|
| phoenix_storybook | Hex | 1.5.0, Sep 15 2026 | 57,402 last 30 days | github.com/phenixdigital/phoenix_storybook | No Hex verdict | Use only in example; exact lock and auth/route contract tests required. |
| mdex | Hex | 0.14.7, Nov 14 2026 | Not checked | github.com/leandrocp/mdex | No Hex verdict | Resolve at or above fixed advisory floors and inspect all current advisories. |
| mdex_native | Hex | 0.3.2, Nov 14 2026 | Not checked | github.com/leandrocp/mdex_native | No Hex verdict | Verify artifact download, compile target and cold/warm cost. |

Hex lists Phoenix Storybook advisories affecting versions below 1.1.0; the selected 1.5.0 version is outside those stated affected ranges. Hex/OSV identifies an MDEx issue fixed before 0.13.2, so do not let the broad Storybook `~> 0.12` constraint resolve to an affected older MDEx. Recheck the full advisory set against the actual locked tree; a recent release or missing vulnerability badge is not by itself a security proof. [CITED: https://hex.pm/packages/phoenix_storybook/advisories] [CITED: https://osv.dev/vulnerability/CVE-2026-53426] [CITED: https://hex.pm/packages/mdex/advisories]

**Packages removed due to SLOP verdicts:** None; the Hex seam cannot produce this verdict.
**Packages flagged as SUS:** None; the Hex seam cannot produce this verdict.

## Architecture Patterns

### System Architecture Diagram

~~~mermaid
flowchart LR
    Browser --> HTTP["Example browser pipeline"]
    HTTP --> Auth["Require authenticated + global-admin plugs"]
    Auth --> Routes["Example-owned Storybook routes"]
    Routes --> Shell["Stock StoryLive shell"]
    Shell --> Inline["Production primitive story"]
    Shell --> Frame["Optional stock iframe story route"]
    Frame --> Root["Example root layout"]
    Root --> CSS["Shipped admin CSS, brand CSS, fonts, marks, app JS"]
    Shell --> Mount["PhoenixStorybook mount + example auth/scope hooks"]
    Mount --> Fixture["Deterministic Tasklane fixture"]
    Fixture --> Render["Production UsersIndexLive.render/1"]
    Browser --> Product["Ordinary href into mounted /admin/users"]
    Product --> HTTP
~~~

### Recommended Component Responsibilities

| Responsibility | Recommended location | Guidance |
|---|---|---|
| Backend config and content root | Example-only Storybook module | Keep discovery and asset URLs in `test/example`; no package-wide config. |
| Route adapter | Existing example router or a small example module imported by it | Use the pinned package's internal options helper and preserve its returned route-private/session fields; replace only the root layout for the iframe route and the `:on_mount` list. |
| Story scripts and fixture | Example-only content/fixture module | Use one literal fixture for the full screen; primitives remain production component stories. |
| Tests | Example ExUnit plus existing Playwright project | Cover auth boundaries, disabled compile boundary, assets and actual-browser fidelity. |

### Pattern 1: Authenticated Stock Shell with a Narrow Route Adapter

**What:** Build only the stock core shell routes using `PhoenixStorybook.StoryLive` at the mount root and wildcard story path. The pinned helper `PhoenixStorybook.Router.__options__/4` is marked `@doc false`; retain its root layout, `PhoenixStorybook.Mount`, session MFA and route-private metadata, while setting `:on_mount` to the stock package hook plus the example's auth/scope hooks. Mirror the existing global-admin HTTP pipeline on these routes. This adds two `StoryLive` routes; keep the package's `ComponentIframeLive` route only for stories with `container: :iframe`. Omit the separate visual-test routes unless that subsystem becomes an explicit requirement. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L79-L106] [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L115-L185] [CITED: https://phoenix-storybook.hexdocs.pm/PhoenixStorybook.Story.html]

**Why it is in scope:** The adapter only reconstructs stock route wiring and hook composition inside the example. It does not fork the shell or rewrite production rendering. The helper is private, so pin the package lock and assert route shape and auth outcomes before accepting package updates. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L115-L162]

**Authentication:** Existing router code quotes `pipe_through [:browser, :require_authenticated, :admin_global]` and `on_mount: [{ExampleWeb.UserAuth, :ensure_authenticated}, {Sigra.LiveView.AdminScope, ...}]`. Reuse those same boundaries in the HTTP route and connected LiveView. `Phoenix.LiveView.Router.live_session` accepts both session and on_mount configuration; LiveView's security guide requires checks in both HTTP and mount because live navigation can skip Plug pipelines. [VERIFIED: test/example/lib/example_web/router.ex:276-293] [CITED: https://phoenix-live-view.hexdocs.pm/1.1.28/security-model.html]

Sigra's current AdminScope hook returns `{:halt, socket}` with forbidden/not-found flags and no redirect, while LiveView 1.1.28 raises when an on_mount hook halts without redirect. Add an example-owned wrapper that translates those denial sentinels to the example's generic safe redirect; do not change the library hook for this proof. The existing HTTP error handler already sends authenticated insufficient-scope users to `/app`, which is a plausible generic target to verify. [VERIFIED: lib/sigra/live_view/admin_scope.ex:15-32] [VERIFIED: test/example/deps/phoenix_live_view/lib/phoenix_live_view/lifecycle.ex:155-164] [VERIFIED: test/example/lib/example_web/auth_error_handler.ex:41-61]

The Storybook session MFA returns backend module, root/socket/asset paths, CSP nonce assigns and CSRF flag. Phoenix LiveView merges this route session with the verified browser/socket session; the existing `user_token` therefore survives without adding it to Storybook's `__session__/7` map. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L164-L185] [VERIFIED: test/example/deps/phoenix_live_view/lib/phoenix_live_view/static.ex:47-50] [VERIFIED: test/example/deps/phoenix_live_view/lib/phoenix_live_view/channel.ex:1227]

### Pattern 2: Native Shell with Example-Owned Product Frame

Phoenix Storybook examples render inline by default. Its optional iframe example route uses the stock `ComponentIframeLive`; that LiveView has a passthrough inner `live_iframe` layout, while its outer `live_session` root layout is supplied by the router helper. For the full Users story, replace only that iframe route's root layout with `{ExampleWeb.Layouts, :root}`. The root template already loads `/assets/sigra_admin.css`, `/assets/css/sigra_admin_brand.css`, `/assets/js/app.js`, and the favicon marks for Sigra-owned admin paths. [CITED: https://phoenix-storybook.hexdocs.pm/PhoenixStorybook.Story.html] [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/live/story/component_iframe_live.ex#L17-L19] [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L79-L106] [VERIFIED: test/example/lib/example_web/components/layouts/root.html.heex:10-21]

If Storybook uses the conventional `/storybook` path, Example root suppresses its favicon because its predicate only matches `/admin` and paths beginning `/admin/`. Put the production AdminShell in the Users story so its real marks are present, or mount under `/admin/storybook` if the root-layout favicon itself is the intended mark proof. The outer catalog continues to use Phoenix Storybook's native root layout. [VERIFIED: test/example/lib/example_web/components/layouts.ex:34-42] [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L143-L162]

The default asset route is `/storybook/assets`; it serves package CSS/font files and JavaScript routes outside the CSRF-protected Storybook pipeline. Keep that stock route when enabled, and assert it is absent in disabled builds. Keep `use Phoenix.Router, helpers: false`: the official Storybook router docs require ordinary `href` navigation on first entry; the example can use stable literal URLs for both `/storybook` and `/admin/users`, without changing app-wide helper generation. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L211-L235] [CITED: https://phoenix-storybook.hexdocs.pm/PhoenixStorybook.Router.html] [VERIFIED: test/example/lib/example_web.ex:22-30] [VERIFIED: test/example/lib/example_web/router.ex:286-290]

### Pattern 3: Render the Production Screen Without Mounting Product Data

The production Users screen exposes `render/1`; its `mount/3` reads runtime config and its `handle_params/3` performs query work. Call the renderer with literal fixture assigns from an example story. Do not copy HEEx or invoke the screen's data path. Existing brand-catalog tests already render library LiveViews with literal assigns, but their private filter-list copies are explicitly not an authoritative source, so keep the new Tasklane fixture small and purpose-specific. [VERIFIED: lib/sigra/admin/live/users_index_live.ex:17-44,76-90] [VERIFIED: test/support/brand/catalog.ex:16-18,109-113] [CITED: https://phoenix-storybook.hexdocs.pm/PhoenixStorybook.Story.html]

### Compile-Time Enablement and Build Boundary

The pinned Storybook route and asset macros branch on `PhoenixStorybook.enabled?()`; the package defaults this value to true and reads `:phoenix_storybook, :enabled` during macro expansion. Therefore a runtime environment flag alone cannot remove routes already compiled into a router. Compile loopback review mode enabled only with an explicit opt-in; compile the Docker external-bind mode and production with Storybook disabled. `test/example/config/runtime.exs` explicitly runs after compilation and cannot change compile-time route expansion. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L66-L110] [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L211-L235] [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook.ex#L254-L256] [VERIFIED: test/example/config/runtime.exs:3-7]

The example's bind parser recognizes `"127.0.0.1"` and `"0.0.0.0"`, with the former default; it raises for other values. In the Dockerfile, `ENV MIX_ENV=dev` is set before dependency fetch/compile, and `ENV SIGRA_EXAMPLE_BIND=0.0.0.0` is set before app compilation. Thus the docker build is useful proof of disabled route output, but ordinary dev dependencies (including the MDEx native tree) are still fetched/compiled. A disabled Storybook build should assert no catalog page, no `/storybook/assets` response, no Storybook HTML or scripts initiating a catalog LiveView, and no catalog route; do not claim the shared application `/live` socket endpoint is removed. [VERIFIED: test/example/config/dev.exs:20-40] [VERIFIED: scripts/uat/Dockerfile.example:19-21,43-75] [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L211-L235]

### Anti-Patterns to Avoid

- **Use public `live_storybook` without a mount hook:** the pinned macro hardcodes its own package mount hook and does not accept the needed authorization hook. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L55-L162]
- **Use Sigra AdminScope directly as a LiveView hook:** forbidden/not-found outcomes halt without redirect, which LiveView 1.1.28 rejects. Wrap it in the example. [VERIFIED: lib/sigra/live_view/admin_scope.ex:24-32] [VERIFIED: test/example/deps/phoenix_live_view/lib/phoenix_live_view/lifecycle.ex:155-164]
- **Duplicate Users markup or mount/query behavior:** call the production renderer with deterministic assigns; the child example cannot own `handle_params/3`. [VERIFIED: lib/sigra/admin/live/users_index_live.ex:17-44,76-90] [CITED: https://phoenix-storybook.hexdocs.pm/PhoenixStorybook.Story.html]
- **Assume compile-time route macros can be disabled at runtime:** test each enabled/disabled compiled variant. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L66-L110]
- **Enable global router helpers for one Storybook link:** use ordinary `href` values and preserve the example's existing helpers setting. [VERIFIED: test/example/lib/example_web.ex:22-30] [CITED: https://phoenix-storybook.hexdocs.pm/PhoenixStorybook.Router.html]
- **Assume disabled Docker has no native dependency:** its Dockerfile uses dev dependencies and compiles them before the external bind setting is applied. Measure it and report the boundary precisely. [VERIFIED: scripts/uat/Dockerfile.example:19-21,43-64]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Story navigation and native shell | A Sigra-owned catalog shell or copied shell templates | Phoenix Storybook 1.5.0 stock `StoryLive` routes/layout | The required proof is an integration feasibility phase; the package owns catalog UI. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L90-L106] |
| Admin permission resolution | A second role/permission check in the story | Example browser pipeline plus existing auth and AdminScope hooks, wrapped for safe deny redirects | Reuses the current example's global-admin policy at both HTTP and LiveView mount seams. [VERIFIED: test/example/lib/example_web/router.ex:52-66,276-293] |
| Production Users template | A story-specific duplicate of the screen | Public `UsersIndexLive.render/1` with fixture assigns | Maintains one source for production markup. [VERIFIED: lib/sigra/admin/live/users_index_live.ex:76-90] |
| Storybook session auth keys | A duplicate session map or custom merge | Stock package session MFA and LiveView's normal cookie/socket session merge | Existing `user_token` remains in the merged session. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L164-L185] [VERIFIED: test/example/deps/phoenix_live_view/lib/phoenix_live_view/static.ex:47-50] |
| Static asset server | A second server or copied asset bytes | Example endpoint's current static assets plus the Storybook's documented CSS path | The Storybook CSS and example static assets are served by the existing endpoint; browser proof must confirm actual URLs. [CITED: https://phoenix-storybook.hexdocs.pm/setup.html] [VERIFIED: test/example/lib/example_web.ex:20] |

## Common Pitfalls

### Private route helper can change
**What goes wrong:** An upstream update changes or removes `__options__/4`, silently dropping session metadata or route-private values.
**How to avoid:** Keep exact locked 1.5.0 for the pilot and add a focused compile/route-shape check that verifies stock session, package mount hook, root layout and private metadata remain composed. Re-audit source before updating the lock. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L115-L162]

### AdminScope denial is not a LiveView redirect
**What goes wrong:** A forbidden or not-found scope returns a halt without a redirect; Phoenix LiveView raises instead of rendering a denied page.
**How to avoid:** An example-owned on_mount wrapper converts the sentinel to the existing generic safe landing path and ensures neither story content nor sensitive assigns reach the client. Add connected mount coverage for anonymous, non-admin and global-admin actors. [VERIFIED: lib/sigra/live_view/admin_scope.ex:24-32] [VERIFIED: test/example/deps/phoenix_live_view/lib/phoenix_live_view/lifecycle.ex:155-164]

### Root layout determines whether brand marks appear
**What goes wrong:** The default Storybook root does not load the example app's CSS or favicon; reusing Example root at a non-admin path still suppresses Sigra marks because its predicate only matches admin paths.
**How to avoid:** Keep the Storybook shell's stock root layout, set only the iframe route's outer root layout to Example root, and either include the production AdminShell's marks in the story or use an admin-prefixed route if root favicon marks are required. Assert CSS/font/favicon requests in the real browser. [VERIFIED: test/example/lib/example_web/components/layouts.ex:34-42] [VERIFIED: test/example/lib/example_web/components/layouts/root.html.heex:10-21] [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L143-L162]

### Disabled behavior is determined at compile time
**What goes wrong:** Setting a runtime flag to off leaves compiled route and asset plugs available.
**How to avoid:** Compile the disabled Docker mode with package route/asset macros disabled, then assert absent routes/assets and absence of catalog LiveView startup from page HTML. Test enabled loopback as a separate build/compile configuration. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L66-L110] [VERIFIED: scripts/uat/Dockerfile.example:56-75]

### MDEx compatibility is wider than its advisory range
**What goes wrong:** Storybook's `~> 0.12` requirement may allow an older MDEx release flagged by Hex/OSV. Its native package also creates build and network cost.
**How to avoid:** Resolve the exact tree, check all MDEx and mdex_native advisories, assert MDEx is at or above fixed advisory floors, and run the cold build on each supported target. Official MDEx compilation docs list precompiled macOS ARM64 and Linux targets, but do not replace the actual 0.14.7 build proof. [CITED: https://hex.pm/packages/phoenix_storybook/1.5.0/dependencies] [CITED: https://osv.dev/vulnerability/CVE-2026-53426] [CITED: https://hex.pm/packages/mdex/0.14.5/files/guides/compilation.md]

### Development Docker pays dependency cost even with routes disabled
**What goes wrong:** A `:dev` dependency is still installed and compiled in the current disabled Docker image because the dependency steps precede bind-mode setup.
**How to avoid:** Record this as development-image cost. Do not introduce dynamic conditional dependencies unless absence from this dev image becomes an explicit requirement: the example's precommit alias runs `deps.unlock --unused`, and Mix defines unused lock entries as packages no longer mentioned in `mix.exs`. [VERIFIED: scripts/uat/Dockerfile.example:19-21,43-64] [VERIFIED: test/example/mix.exs:80-87] [VERIFIED: Mix 1.19.5, mix help deps.unlock]

## Code Examples

The official manual setup mounts the package from a root scope and pipes the route through the browser pipeline:

~~~elixir
scope "/" do
  pipe_through :browser
  live_storybook "/storybook", backend_module: MyAppWeb.Storybook
end
~~~

For this phase, preserve the root scope but adapt the package's pinned internal route construction to use the existing browser/auth/global-admin pipelines and on_mount chain. The Storybook Router docs require plain `href` navigation to establish its own first session; keep the example's `helpers: false`. [CITED: https://phoenix-storybook.hexdocs.pm/setup.html] [CITED: https://phoenix-storybook.hexdocs.pm/PhoenixStorybook.Router.html] [VERIFIED: test/example/lib/example_web.ex:22-30]

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Hand-built catalog and copied screen markup | Pinned Storybook shell plus production renderer and fixture assigns | Phase 269 scope, 2026-11-21 | Gives the requested feasibility proof while leaving the package and production template untouched. [VERIFIED: .planning/phases/269-review-runtime-and-feasibility/269-CONTEXT.md:18-28] |
| Implicit renderer isolation | Inline component examples and opt-in iframe for full document isolation | Phoenix Storybook 1.5.0 docs | Use iframe only for full-page fidelity requirements; it is not a default for every story. [CITED: https://phoenix-storybook.hexdocs.pm/PhoenixStorybook.Story.html] [CITED: https://phoenix-storybook.hexdocs.pm/sandboxing.html] |

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | `PhoenixStorybook.Router.__options__/4` can be called by an example adapter and its returned hook/session options can be transformed without an upstream compile-time constraint. | Summary / Architecture | If it fails under the project's compiler or Router macro expansion, the approved small integration may hit its cut line. Prove with a focused compile before expanding the story. |
| A2 | Setting the iframe route root layout to Example root preserves the stock `ComponentIframeLive` LiveView connection and lets the shipped app JS boot correctly in the iframe. | Pattern 2 | If not, use the package's inline sandbox only if it passes theme/reflow/focus; otherwise report the fidelity cut line. |

## Open Questions

1. **How will we determine whether the resolved MDEx/native artifacts work on the supported targets?** — **RESOLVED:** Verify candidate resolution and native loading in Wave 1. Actual builds are pending.
   - What we know: the pinned Storybook dependency range accepts MDEx 0.14.7, MDEx's 0.14.5 guide lists precompiled ARM64 macOS and Linux targets, and the local host has no Rust/Cargo toolchain. [CITED: https://hex.pm/packages/phoenix_storybook/1.5.0/dependencies] [CITED: https://hex.pm/packages/mdex/0.14.7/dependencies] [CITED: https://hex.pm/packages/mdex/0.14.5/files/guides/compilation.md] [VERIFIED: local runtime probe]
   - Recommendation: run actual dependency resolution and cold compile before committing the lock; record native target, download/compile time and second-run time.
2. **How will we decide whether the full Users view can use the proposed frame?** — **RESOLVED:** Verify the production appearance and interaction in the Wave 2 browser checks. The browser run is pending.
   - What we know: Storybook supports an iframe example route, and Example root already loads the production and brand stylesheet, app script and conditional marks. [CITED: https://phoenix-storybook.hexdocs.pm/PhoenixStorybook.Story.html] [VERIFIED: test/example/lib/example_web/components/layouts/root.html.heex:10-21]
   - Recommendation: let the authorized browser gate decide; do not build a second layout or abandon the native shell in advance.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|-------------|-----------|---------|----------|
| Elixir / Mix | Dependency and app build | Yes | Elixir 1.19.5 / Mix 1.19.5 | — |
| Erlang/OTP | LiveView and NIF runtime | Yes | OTP 28 | — |
| Rust / Cargo | Manual MDEx native fallback | No | — | MDEx docs list precompiled targets; actual artifact download/compile must prove this path. |
| Docker CLI | Docker UAT build | Yes | Not checked | Run the repository's project-scoped Docker checks after preflight. |
| PostgreSQL listener | Example integration and seeded app | Yes | Local pg_isready reports accepting on /tmp:5432 | Existing UAT database setup if needed. |
| Phoenix Storybook / MDEx resolved deps | Runtime package proof | Not installed by research | — | Resolve in approved Phase 269 build and record exact lock/cost. |

The local check found no Rust/Cargo executable. It found the Docker CLI but did not check daemon availability. No native compile, app boot, dependency installation or browser test was run during research. [VERIFIED: local runtime probe]

## Validation Architecture

Nyquist validation is enabled in `.planning/config.json`; Phase 269 should add focused automated coverage rather than leave auth and disabled-runtime checks as owner UAT. [VERIFIED: .planning/config.json:16-25]

### Test Framework

| Property | Value |
|----------|-------|
| Framework | Existing Mix/ExUnit and Phoenix LiveViewTest; Playwright for browser checks |
| Config file | `test/example/test/test_helper.exs`; `test/example/priv/playwright/playwright.config.ts` |
| Quick run command | `cd test/example && mix test <new-storybook-router-test.exs>` |
| Full browser command | `cd test/example/priv/playwright && SIGRA_EXAMPLE_URL=<loopback-url> npx playwright test <new-storybook-spec.ts> --project=chromium --retries=0` |

The angle-bracketed test paths and loopback URL above are placeholders for files/values the implementation creates; choose the exact names in PLAN.md. [VERIFIED: test/example/mix.exs:80-87] [VERIFIED: scripts/uat/up.sh:968] [VERIFIED: test/example/priv/playwright/package.json:7]

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| STORY-01 | Opt-in loopback Storybook renders a production primitive, full Users renderer and real app link; cold/warm dependency and asset cost is machine-readable | ExUnit + browser + build evidence | Focused route test; Playwright spec; dependency/build timing capture | ❌ New phase evidence |
| STORY-02 | HTTP and connected mount require global admin; disabled Docker build omits routes, Storybook assets and catalog startup; production/library/fresh host have no Storybook dependency | ExUnit + build contract | Focused route/auth test and disabled/prod compile/asset route assertions | ❌ New phase evidence |
| STORY-03 | Real browser sees shipped CSS/fonts/marks, public tokens and shell style; Light/Dark/System, focus and narrow reflow work in full Users view | Playwright + accessibility/browser inspection | Focused Storybook browser spec using existing no-sleep, role/hook/readiness conventions | ❌ New phase evidence |

### Sampling Rate

- **Per implementation task:** format/static parse and focused source/fixture contracts.
- **Before native compile or server boot:** run the cheapest source, generated-copy, browser --list, and route/auth checks; fix failures first.
- **Phase gate:** focused ExUnit; enabled and disabled compile/build checks; real browser proof of styles, focus, theme and reflow; record cold/warm build evidence. [VERIFIED: AGENTS.md:18-27] [VERIFIED: .planning/phases/269-review-runtime-and-feasibility/269-CONTEXT.md:24-28]

### Wave 0 Gaps

- Add the Storybook HTTP/on_mount auth and disabled-route contract test.
- Add the minimal deterministic production Users fixture story.
- Add a focused Playwright story preview test and stable selectors/URL.
- Establish an opt-in review compile/run command that sets environment before dependency resolution and compilation.
- Add a disabled Docker compilation assertion without broad Docker cleanup or weakening existing UAT tests.

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | Yes | Existing browser authentication Plug plus `ExampleWeb.UserAuth.on_mount(:ensure_authenticated)`. |
| V3 Session Management | Yes | Use the normal signed Phoenix session and stock Storybook session MFA; preserve LiveView cookie/session merge. |
| V4 Access Control | Yes | Existing `:admin_global` Plug and `Sigra.LiveView.AdminScope` hook; wrapper turns deny sentinels into safe redirects. |
| V5 Input Validation | Yes | Only fixed story paths and deterministic fixture values; preserve package validation and existing route matching. |
| V6 Cryptography | Yes | Use Phoenix session signing, CSRF and Phoenix.Token mechanisms; do not hand-roll tokens. |

[VERIFIED: test/example/lib/example_web/router.ex:7-15,52-66,276-293] [VERIFIED: test/example/lib/example_web/user_auth.ex:328-341] [VERIFIED: lib/sigra/live_view/admin_scope.ex:15-32] [CITED: https://phoenix-live-view.hexdocs.pm/1.1.28/security-model.html]

### Known Threat Patterns

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Connected LiveView route bypasses Plug pipeline on same-session navigation | Elevation of privilege | Require the same global-admin scope in live_session on_mount hooks, and test a connected denied actor. [CITED: https://phoenix-live-view.hexdocs.pm/1.1.28/security-model.html] |
| Public CSRF-exempt Storybook asset route remains compiled in a disabled build | Information disclosure / exposure | Compile assets macro off and assert no package asset route responds. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L211-L235] |
| Missing or replaced session MFA loses Storybook assigns or admin token | Spoofing / elevation of privilege | Preserve the pinned package session MFA and standard LiveView merged session; test the user token on connected mount. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex#L164-L185] [VERIFIED: test/example/deps/phoenix_live_view/lib/phoenix_live_view/channel.ex:1227] |

## Sources

### Primary (HIGH confidence)

- Phoenix Storybook 1.5.0 pinned router source — route pipeline, shell routes, private session options, iframe and asset macros: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/router.ex
- Phoenix Storybook 1.5.0 pinned mount and iframe sources: https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/mount.ex and https://github.com/phenixdigital/phoenix_storybook/blob/v1.5.0/lib/phoenix_storybook/live/story/component_iframe_live.ex
- Phoenix Storybook 1.5.0 official Hex dependencies and advisories: https://hex.pm/packages/phoenix_storybook/1.5.0/dependencies and https://hex.pm/packages/phoenix_storybook/advisories
- Phoenix LiveView 1.1.28 security model: https://phoenix-live-view.hexdocs.pm/1.1.28/security-model.html
- Phoenix Storybook 1.5.0 router, story, sandbox and setup docs: https://phoenix-storybook.hexdocs.pm/PhoenixStorybook.Router.html · https://phoenix-storybook.hexdocs.pm/PhoenixStorybook.Story.html · https://phoenix-storybook.hexdocs.pm/sandboxing.html · https://phoenix-storybook.hexdocs.pm/setup.html
- Hex/OSV MDEx release, dependencies, advisories and native compilation docs: https://hex.pm/packages/mdex/versions · https://hex.pm/packages/mdex/0.14.7/dependencies · https://hex.pm/packages/mdex/advisories · https://hex.pm/packages/mdex/0.14.5/files/guides/compilation.md · https://osv.dev/vulnerability/CVE-2026-53426

### Repository (VERIFIED)

- Phase constraints: `.planning/phases/269-review-runtime-and-feasibility/269-CONTEXT.md`, `.planning/REQUIREMENTS.md`, `.planning/research/2026-11-21-v1.52-operator-storybook-proposal.md`
- Router/auth and layout: `test/example/lib/example_web/router.ex`, `test/example/lib/example_web/user_auth.ex`, `test/example/lib/example_web/components/layouts.ex`, `test/example/lib/example_web/components/layouts/root.html.heex`
- Production render and fixture precedent: `lib/sigra/admin/live/users_index_live.ex`, `lib/sigra/live_view/admin_scope.ex`, `test/support/brand/catalog.ex`
- Lock/build/config: `test/example/mix.exs`, `test/example/mix.lock`, `test/example/config/dev.exs`, `test/example/config/runtime.exs`, `scripts/uat/Dockerfile.example`

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — official pinned dependency/API docs and the actual example lock agree on Phoenix/LiveView compatibility; MDEx resolution/native compile remains untested.
- Architecture: MEDIUM — exact upstream route source and local auth seams support a bounded adapter, but no adapter was compiled and the helper is private.
- Pitfalls: HIGH — route macro expansion, LiveView session merge/halt behavior, current Docker ordering and root-layout asset guard were inspected in source.

**Research date:** 2026-11-21
**Valid until:** 2026-12-21 for stable integration guidance; re-check Hex advisories and native-target compilation before locking or upgrading.
