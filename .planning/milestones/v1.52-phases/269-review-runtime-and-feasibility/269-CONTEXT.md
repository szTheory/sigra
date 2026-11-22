# Phase 269: Review Runtime and Feasibility - Context

**Gathered:** 2026-11-21
**Status:** Ready for planning

<domain>
## Phase Boundary

Prove an opt-in Phoenix Storybook in the existing Tasklane example. The proof must include one production primitive, one full production Users screen and one working link into the mounted task. The phase establishes compatibility, access isolation and preview fidelity before catalog expansion.

</domain>

<decisions>
## Implementation Decisions

Source for locked scope decisions is the [owner-approved v1.52 brief](../../research/2026-11-21-v1.52-operator-storybook-proposal.md). The phase has no additional product choices awaiting owner feedback.

### Runtime and dependency

- **D-01:** Use the existing `test/example` host and opt in on a loopback development launch with synthetic records. Start with an example-only `:dev` dependency. Document any narrowly justified `:test` exposure for proof.
- **D-02:** Assess Phoenix Storybook 1.5.0 against the actual example lock and supported local/CI targets. Lock the compatible resolution only after checking the native dependency, advisory and asset footprint. Keep the library, published package, generated installer and deployed example independent of Storybook.
- **D-03:** Preserve the example global-admin access boundary at HTTP and connected LiveView. Test the disabled and non-loopback Docker launch boundaries. Stop before catalog expansion if small example-owned integration cannot preserve them.

### Preview and evidence

- **D-04:** Use the production component and Users renderer, real CSS and Kiln assets, public `--sg-*` names, and the native Storybook shell. Use the minimum documented preview isolation that preserves theme, reflow and keyboard focus. No duplicate production template.
- **D-05:** Use a small deterministic Tasklane fixture through the existing render seam, and a link into the real mounted app for routing and authentication. Full product task authoring belongs to Phase 270.
- **D-06:** Run fast source and fixture checks before build and browser verification. Record exact resolution and observed cold/warm cost. Prove both the valid enabled runtime and its absence from the other environments. Apply the roadmap's cut line if fidelity, auth, or compatibility would require broader product work.

### The agent's Discretion

- Choose the minimal documented encoding, adapter location, preview isolation and focused verification seam based on the actual package and host behavior within the decisions above.

</decisions>

<code_context>
## Existing Code Insights

- `test/example/lib/example_web/router.ex` owns browser, authenticated and global-admin pipelines. The existing design gallery adds a separate live session with `on_mount` guards.
- `test/example/config/dev.exs` configures the loopback and Docker bind modes. The example has separate development and production configurations.
- `test/support/brand/catalog.ex` exercises the real Users `render/1` seam. The production screen and its mounted `handle_params/3` logic live in `lib/sigra/admin/live/users_index_live.ex`.
- The example root layout references both the shipped `sigra_admin.css` and example `sigra_admin_brand.css`. The test/example installer and existing gallery isolation checks give a package and generated-host regression seam.

</code_context>

<specifics>
## Specific Ideas

- Start with the ordinary Tasklane Users view and one control that appears there. Check isolated CSS and app links in the actual browser before committing to a broader preview strategy.
- Keep the example-only launcher identifiable and background-friendly so Phase 271 can leave it open for review.

</specifics>

<deferred>
## Deferred Ideas

- The complete Tasklane catalog and mounted investigation belong to Phase 270. The milestone audit and visible review belong to Phase 271. A backdrop catalog inventory, new comparison matrix, adopting a second fictional brand, legacy gallery retirement and unrelated delivery work are outside the phase.

</deferred>
