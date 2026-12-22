# Deferred Items — Phase 277

Out-of-scope discoveries logged during execution. Not fixed here.

## Plan 277-03

- **`test/fixtures/brand/copy-inventory/library.tsv` drift grew by two rows.** The
  committed library copy inventory was already 42 rows stale at HEAD `b0dd9ec1f`
  (whole files such as `lib/sigra/admin/scope_switcher.ex`,
  `lib/sigra/admin/audit/presenter.ex` and
  `lib/sigra/admin/organization_directory.ex` were never inventoried), so
  `Sigra.Brand.CopyInventoryTest`'s two library-lane tests are pre-existing reds
  (recorded in `277-01-baseline-red.txt`). This plan's two copy fixes add two
  more rows to that drift:
  - `lib/sigra/admin/live/branding_live.ex` — the workbench intro now reads
    "Tune the generated sign-in, email confirmation, invitation, and
    transactional email defaults without replacing your app's templates."
  - `lib/sigra/admin/live/users_index_live.ex` — the empty state now opens
    "User health, lockouts, and scheduled deletions will appear here once there
    are users in this directory."

  Regenerating the TSV (`SIGRA_BRAND_COPY=regen mix test
  test/sigra/brand/copy_inventory_test.exs`) would sweep in all 44 rows,
  including files this plan does not touch, and the test itself asks for the
  diff to be reviewed by hand. That is a fixture-rebless job outside this
  plan's `files_modified`; it belongs to whichever plan owns the copy-inventory
  lane.

- **`test/fixtures/brand/before/**` still carries the old branding copy.** The
  `before` tree is a historical capture of the admin surfaces, not a live
  extraction, so no test compares it against the tree today
  (`catalog_diff_test.exs` and `phase_260_ci_alias_contract_test.exs` are both
  green). Left as captured; it will be refreshed by the next catalog capture.

- **`end` / `ended` session-termination sites.** Four shipped sites still say
  "end" (`user_sessions_live.ex`, `user_show_live.ex`, `components.ex` and the
  generated `admin_shell.ex`). Phase 279 (CAT-05) owns that sweep; this plan
  only records the rule on the glossary's `revoke` row.

- **`test/sigra/brand/catalog_test.exs` — 15 pre-existing failures** (`KeyError
  :list_error` from `test/support/brand/catalog.ex:680-703`). Untouched here;
  the ADR 005 catalog-only Suspended specimen is proved instead by a focused
  render test in `test/sigra/admin/glossary_test.exs`.

- **`:generated` copy-contract scope** — one pre-existing hit in
  `priv/templates/sigra.install/core/settings_live.ex` whose baseline entry was
  never updated. Fixing it needs a golden-fixture rebless, outside this phase's
  boundary.
