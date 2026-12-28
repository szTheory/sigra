---
created: 2026-11-13T00:00:00.000Z
status: completed
title: Duplicate-email registration returns faster than a new email (timing oracle)
area: security
severity: major
source: v1.50 branch triage (product-code review of the enumeration-safe register fix)
files:
  - lib/sigra/auth.ex
  - priv/templates/sigra.install
completed: 2026-11-20
---

The enumeration-safe `register/3` fix removes the text oracle, but in the generated user changeset the uniqueness check runs before password hashing and hashing only happens when the changeset is valid. A duplicate email returns in milliseconds; a new email pays Argon2 plus an insert (~200-500 ms).

Options: always hash (dummy hash) before returning, or drop `unsafe_validate_unique` from the generated changeset and rely on the DB constraint path. Also note: a successful registration auto-logs-in while a duplicate shows only the flash; inherent to the design, document it. Add a regression test asserting comparable work on both paths.

## Resolution (2026-11-20)

Closed for the default generated and example registration flows. The generated `registration_changeset/3` calls `validate_email(opts, false)`, so the registration path does not run the pre-insert `unsafe_validate_unique/3` lookup. It hashes valid passwords before the database `unique_constraint/3` handles the insert, including duplicate addresses. `test/sigra/install/generator_wiring_test.exs` pins this order; the example registration and enumeration-parity tests pin the generic response and manual-sign-in behavior.

This does not claim exact wall-clock equality. `Sigra.Auth.register/3` accepts a host-supplied `changeset_fn`, so custom hosts can reintroduce a pre-hash lookup; hosts that need this timing property must use the generated ordering. Successful inserts and uniqueness conflicts still have different database outcomes.
