# Deferred Items — Phase 272 Plan 02

- **Out-of-scope test filter warning:** `(cd test/example && mix precommit)` reported that `test/storybook_route_contract.exs` and `test/storybook_tasklane_contract.exs` do not match the configured `:test_load_filters` / `:test_ignore_filters`. The auth plan gates passed; leave this Storybook-owned test discovery warning for its owning work.
  status: acknowledged
