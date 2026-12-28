---
phase: 263-public-surfaces-and-release-narrative
plan: "03"
subsystem: public-docs-and-ci
tags: [readme, install-pins, hex, github-actions]

# Dependency graph
requires:
  - phase: 262-words-and-layout
    provides: Approved public copy, brand decisions, and the immutable base SHA.
  - phase: 263-plan-01
    provides: Current package metadata and documentation assets.
provides:
  - Approved README identity, Tasklane demo name, and repository social-card link.
  - A consistent `~> 1.7.1` requirement across all 11 public install declarations.
  - A guarded pull-request CI resolver proof using isolated temporary Hex state.
affects: [adopter-docs, hex-resolution, pull-request-ci]

# Actuals are chars/4 over changed text lines; no binary assets were part of this plan.
actuals:
  tokens: 1599
  tasks: 3
  commits: 3
plan_head_before: 2f9326b2f0d010cfaa037690ee14c425f9153f93
plan_head_after: 304cdacabd2ce09ae53df36ad3f7904a4b22288d

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Use immutable raw GitHub asset URLs for the README lockup.
    - Keep the Hex resolver check in a scratch Mix project with a temporary HEX_HOME.
key-files:
  created:
    - scripts/ci/verify-sigra-pin-resolution.sh
  modified:
    - README.md
    - .github/workflows/ci.yml
    - guides/reference/brand-compatibility.md
    - guides/introduction/installation.md
    - guides/introduction/getting-started.md
    - guides/introduction/first-hour.md
    - guides/recipes/companion-libs/rulestead.md
    - guides/recipes/companion-libs/relyra.md
    - guides/recipes/companion-libs/accrue.md
    - guides/recipes/companion-libs/threadline.md
    - guides/recipes/companion-libs/mailglass.md
    - guides/recipes/companion-libs/lockspire.md
    - test/sigra/brand/install_snippet_test.exs
key-decisions:
  - "Pin every documented Sigra dependency to `~> 1.7.1`; leave Phoenix, Elixir, companion-library pins, and mix.lock unchanged."
  - "Run actual dependency resolution only on GitHub pull requests and fail closed in local invocations."
requirements-completed: [BPUB-01, BPUB-05]
coverage:
  - id: D1
    description: "README presents the approved theme-aware lockup and text, Tasklane, and the repository social-card reference."
    requirement: BPUB-01
    verification:
      - kind: unit
        ref: "HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/vocabulary_docs_test.exs test/sigra/brand/claims_docs_test.exs — 81 passed"
        status: pass
      - kind: static
        ref: "Immutable SHA, exact tagline/descriptor, Tasklane name, and social-card link contract"
        status: pass
    human_judgment: false
  - id: D2
    description: "Every public Sigra declaration uses the same three-segment requirement and unrelated dependencies remain untouched."
    requirement: BPUB-05
    verification:
      - kind: unit
        ref: "HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/install_snippet_test.exs — 11 passed"
        status: pass
      - kind: static
        ref: "11 declarations all equal `~> 1.7.1`; no stale public examples; mix.lock checksum unchanged"
        status: pass
    human_judgment: false
  - id: D3
    description: "The resolver proof is wired only into pull-request CI, uses temporary registry state, and cannot resolve dependencies locally."
    requirement: BPUB-05
    verification:
      - kind: static
        ref: "bash -n, ShellCheck, local fail-closed guard, lockfile version extraction, and actionlint (existing SC2209/SC2010/SC2034 warnings filtered)"
        status: pass
    human_judgment: false

# Metrics
duration: 9 min
completed: 2026-11-17
status: complete
---

# Phase 263 Plan 03: README and Install Pin Migration Summary

**Approved the public README identity, aligned adopter install examples, and isolated the resolver proof to pull-request CI.**

## Accomplishments

- Added the README theme-aware lockup using the immutable Phase 262 SHA, with the approved tagline and descriptor outside the logo, Tasklane demo name, and social-card link.
- Migrated all 11 documented Sigra dependency declarations together to `~> 1.7.1` and refreshed the compatibility and installation explanations.
- Updated the existing install-pin contract explanation without changing its anchored shape, equality, non-vacuous, or planted-input checks.
- Added a scratch resolver script with a local fail-closed guard and temporary `HEX_HOME`, then wired it into the existing CI job for pull requests only.

## Task Commits

1. **Task 1: Add the approved README lockup, public copy, and social-card reference** — `d7740eb5f` (docs)
2. **Task 2: Migrate every documented Sigra pin and its existing contract together** — `a8a72a5a1` (docs)
3. **Task 3: Add the isolated scratch resolver proof to existing PR CI** — `304cdacab` (ci)

## Verification

- README lexicon and claims contracts: 81 tests passed.
- Install snippet contract: 11 tests passed.
- Static parity check found exactly 11 declarations, all set to `~> 1.7.1`; `mix.lock` and unrelated dependency requirements were unchanged.
- The new script passed Bash syntax, ShellCheck, and a local guard check that failed before any dependency resolution. The lockfile-version extractor was checked against a representative lock entry.
- `actionlint` parsed the workflow after filtering its existing ShellCheck warnings (SC2209, SC2010, SC2034); none applied to the new step.
- The resolver was not run locally. The actual registry proof is restricted to PR CI and was not dispatched in this phase.

## Deviations from Plan

None — the plan was implemented as written.

## Issues Encountered

An initial broad grep also matched the install contract's planted mismatch fixtures. Those are intentional failure controls; the public documentation scan was rerun separately and was clean.

---
*Phase: 263-public-surfaces-and-release-narrative*
*Completed: 2026-11-17*

## Self-Check: PASSED

- Summary file exists at the requested phase path.
- All three task commits are ancestors of the current branch head.
- The measured plan commit count is 3, matching `actuals.commits`.
