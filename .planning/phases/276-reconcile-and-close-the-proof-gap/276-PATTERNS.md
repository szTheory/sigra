# Phase 276: Reconcile and Close the Proof Gap - Pattern Map

**Mapped:** 2026-12-21
**Files analyzed:** 5 modified/deleted items (+1 optional)
**Analogs found:** 5 / 5 (1 exact, 3 role-match, 1 precedent-only)

This is an operational phase (provenance ref, CI wiring, planning-artifact hygiene). There is **no
application code** in scope. The only file with a real code analog is the CI contract test; the rest are
planning documents whose "pattern" is *precedent* — how prior commits edited archived planning docs,
deleted planning files, and rewrote the `STATE.md` deferred-items note.

---

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `test/sigra/install/generated_token_journeys_ci_contract_test.exs` | test (CI contract) | file-I/O → string assertion | `test/sigra/install/generated_confirmation_ci_contract_test.exs` | exact (same job, same helpers, already asserts job-level `if:`) |
| `.planning/milestones/v1.51-phases/259-…copy-contract/259-08-PLAN.md` (line 177 only) | planning doc | single-line transform | `260-…png-park.1/260-04-PLAN.md:84` (the `%s`-substitution idiom, already established in the same archive) | exact idiom |
| `.planning/milestones/v1.51-phases/261-…and-contrast/deferred-items.md` | planning doc | merge / append sections | `261-…and-contrast.1/deferred-items.md` (the source of the two sections) | exact (source-of-truth copy) |
| `.planning/STATE.md` (`## Deferred Items` paragraph, line ~119) | planning doc | rewrite one paragraph | `a3c684652` (v1.51 close: rewrote the same paragraph) | precedent-only |
| `.planning/milestones/v1.51-phases/{259,260,261}*.1/` (3 dirs) | deletion | `git rm -r` | `7ad976c3f`, `7cd20df6a` (planning deletions) | precedent-only |
| *(optional)* a planning contract test asserting no `*.1` archive dirs | test | file-I/O → glob assertion | `test/sigra/planning/phase_234_playwright_inventory_contract_test.exs:397-401` | role-match |

---

## Pattern Assignments

### 1. `test/sigra/install/generated_token_journeys_ci_contract_test.exs` (test, file-I/O → assertion)

**Primary analog:** `test/sigra/install/generated_confirmation_ci_contract_test.exs` (672 lines)
**Secondary analog:** `test/sigra/planning/phase_146_release_validation_test.exs` (trigger regex)
**Tertiary analog:** `test/sigra/planning/phase_267_ci_integrity_contract_test.exs` (job/step extraction helpers)

#### Imports + module head (target file, lines 1-6) — unchanged

```elixir
defmodule Sigra.Install.GeneratedTokenJourneysCiContractTest do
  use ExUnit.Case, async: true

  @root Path.expand("../../..", __DIR__)
  @runner "scripts/ci/generated-public-auth-smoke.sh"
  @results "scripts/ci/generated-public-auth-results.py"
```

#### The `section/3` and `read/1` helpers — copy verbatim (target file, lines 178-186)

```elixir
  defp read(path), do: File.read!(Path.join(@root, path))

  defp section(source, start_marker, end_marker) do
    source
    |> String.split(start_marker)
    |> Enum.at(1)
    |> String.split(end_marker)
    |> hd()
  end
```

The sibling file adds a `nil` end-marker clause and a `committed_read/1`; the target file has neither.
**Extend in place — do not switch `read/1` to `committed_read/1`**, which would change the existing
assertions' semantics (they currently read the working tree):

```elixir
  # generated_confirmation_ci_contract_test.exs:654-671
  defp committed_read(path) do
    {contents, 0} =
      System.cmd("git", ["show", "HEAD:#{path}"], cd: @root, stderr_to_stdout: true)

    contents
  end

  defp section(source, start_marker, nil) do
    source |> String.split(start_marker) |> Enum.at(1)
  end

  defp section(source, start_marker, end_marker) do
    source
    |> String.split(start_marker)
    |> Enum.at(1)
    |> String.split(end_marker)
    |> hd()
  end
```

#### The test to extend — copy this shape exactly (target file, lines 20-42)

```elixir
  test "the owned Playwright matrix selects every Phase 274 tag and the feature-off route probe" do
    runner = read(@runner)
    workflow = read(".github/workflows/ci.yml")
    job = section(workflow, "  generated_admin_playwright_smoke:\n", "  ci-gate:\n")

    assert runner =~
             "@confirmation|@registration|@reset|@password-change|@reactivation|@invitation"

    assert runner =~ "--journey no-organizations"
    assert runner =~ "--no-organizations"
    assert runner =~ "run_mode controller off no-organizations off"

    assert job =~
             "run: scripts/ci/generated-public-auth-smoke.sh --matrix tests/generated-public-auth.spec.ts"

    assert job =~
             "SIGRA_GENERATED_AUTH_RESULTS_DIR: ${{ runner.temp }}/sigra-generated-public-auth-results"

    assert job =~ "Upload sanitized generated public-auth results"

    refute job =~ "generated-public-auth-*.xml",
           "raw JUnit and browser attachments must stay inside the disposable runner workdir"
  end
```

**Already asserted here:** the run command, the results-dir env var, the upload step name, and the
negative raw-JUnit assertion. **Missing (this phase adds):** the `pull_request` trigger, the job-level
absence of `if:`, and the step-success gate.

#### Trigger assertion — copy verbatim (phase_146, line 26)

```elixir
  test "146-01-01: CI remains dispatchable on release refs with canonical gate job ids" do
    ci = read!(".github/workflows/ci.yml")

    assert ci =~ ~r/^  workflow_dispatch:$/m
    assert ci =~ ~r/release-ref evidence path/i
    assert ci =~ ~s(gh workflow run "CI" --ref v1.0.0)
    assert ci =~ ~r/^  push:\n    branches: \[main, release-please--branches--main\]/m
    assert ci =~ ~r/^  pull_request:\n    branches: \[main\]/m
```

Line 26 is the exact assertion to reuse for the `pull_request: branches: [main]` trigger. Use the
`~r/^  …/m` anchored-regex style, not `String.contains?` — `test/sigra/planning/phase_234_playwright_inventory_contract_test.exs:314`
uses a bare `String.contains?` "events" check that is file-level only, which is precisely why this
phase's job/trigger-level test is still needed (RESEARCH §Sources, Secondary).

#### Job-level `if:` absence — copy verbatim (generated_confirmation_ci_contract_test.exs, lines 6-14)

```elixir
  test "the required generated-host job runs the confirmation Chromium target on pull requests" do
    workflow = committed_read(".github/workflows/ci.yml")
    job = section(workflow, "  generated_admin_playwright_smoke:\n", "  ci-gate:\n")
    job_header = job |> String.split("    services:\n") |> hd()

    assert job =~ "run: scripts/ci/admin-acceptance-smoke.sh --test all"

    refute job_header =~ "if:",
           "generated-host acceptance must run on pull requests as well as other CI events"
```

**This is the load-bearing nuance:** the job body contains step-level `if:` expressions
(`ci.yml:1594`, `1604`, `1623`). A naive `refute job =~ "if:"` **fails**. Truncate at
`"    services:\n"` (as above) or use the 4-space anchored form `refute job =~ ~r/^    if:/m`.
Verified this session: the job body has **zero** lines matching `^    if:` (all `if:` are 8-space
step-level).

#### Step-success-gate assertion — reuse the phase_267 extractor (lines 25-54)

```elixir
  defp workflow_job(source, name) do
    pattern = Regex.compile!("^  #{Regex.escape(name)}:\\n(.*?)(?=^  [a-z_-]+:|\\z)", "ms")

    case Regex.run(pattern, source, capture: :all_but_first) do
      [job] -> job
      nil -> nil
    end
  end

  defp named_step(source, name) do
    pattern =
      Regex.compile!(
        "^      - name: #{Regex.escape(name)}\\n(.*?)(?=^      - name:|\\z)",
        "ms"
      )

    case Regex.run(pattern, source, capture: :all_but_first) do
      [step] -> step
      nil -> nil
    end
  end
```

Usage precedent (`phase_267_ci_integrity_contract_test.exs:181-199`):

```elixir
  test "admin-eval remains a non-PR lane outside ci-gate with its full harness" do
    source = File.read!(@workflow_path)
    admin_eval = workflow_job(source, "admin_eval_render")
    ci_gate = workflow_job(source, "ci-gate")

    harness =
      named_step(admin_eval || "", "Run admin-eval harness (render matrix + derivative guards)")

    assert is_binary(admin_eval)
    assert admin_eval =~ "if: github.event_name != 'pull_request'"
```

`phase_234`'s variant raises with a diagnostic instead of returning `nil` (line 404-410) — prefer this
form for new assertions so a renamed step fails loudly rather than on a `nil`-vs-string mismatch:

```elixir
  defp workflow_job!(workflow, job_id) do
    pattern = ~r/^  #{Regex.escape(job_id)}:\n(?<body>(?:(?!^  [a-zA-Z0-9_]+:).*(?:\n|\z))*)/m

    case Regex.named_captures(pattern, workflow) do
      %{"body" => body} -> body
      _ -> raise ArgumentError, "missing workflow job: #{job_id}"
    end
  end
```

#### Exact `ci.yml` text the new assertions must match (read this session)

Trigger block, `ci.yml:3` and `37-40`:

```yaml
on:
  # … (workflow_dispatch inputs at 5-35) …
  schedule:
    # Nightly-broad run (04:30 UTC). Avoids the 45 6 slot used by playwright-github-pages.yml.
    # Runs the 5 exhaustive/low-probability jobs that are skipped on pull_request events.
    - cron: '30 4 * * *'
  push:
    branches: [main, release-please--branches--main]
  pull_request:
    branches: [main]
```

Job header, `ci.yml:1518-1538` (comment block elided — it is the GATE-02/D-06 rationale and **must stay**):

```yaml
  generated_admin_playwright_smoke:
    name: Generated admin Playwright smoke
    runs-on: ubuntu-24.04
    # Phase 230 (FAST-07): … 15 replaces the prior 60 …
    timeout-minutes: 15
    # Phase 231 GATE-02 / D-06: this job now runs on every event, including
    # pull_request, with no condition at all. …
    needs: release_ref_guard
```

`timeout-minutes` is at `ci.yml:1525`, `needs` at `ci.yml:1538`.

The auth step, `ci.yml:1592-1602` (verbatim):

```yaml
      - name: Run generated public auth smoke
        id: generated_public_auth
        if: always() && steps.playwright_browser_setup.outcome == 'success'
        continue-on-error: true
        env:
          PGUSER: postgres
          PGPASSWORD: postgres
          PGHOST: localhost
          GITHUB_WORKSPACE: ${{ github.workspace }}
          SIGRA_GENERATED_AUTH_RESULTS_DIR: ${{ runner.temp }}/sigra-generated-public-auth-results
        run: scripts/ci/generated-public-auth-smoke.sh --matrix tests/generated-public-auth.spec.ts
```

The success gate, `ci.yml:1603-1621` (verbatim — this is what the step-success-gate assertion pins):

```yaml
      - name: Preserve generated-host smoke failures
        if: always()
        env:
          BROWSER_SETUP_RESULT: ${{ steps.playwright_browser_setup.outcome }}
          ADMIN_RESULT: ${{ steps.generated_admin_acceptance.outcome }}
          PUBLIC_AUTH_RESULT: ${{ steps.generated_public_auth.outcome }}
        run: |
          failed=false
          if [ "$BROWSER_SETUP_RESULT" = "success" ]; then
            if [ "$ADMIN_RESULT" != "success" ]; then
              echo "generated admin acceptance result: $ADMIN_RESULT" >&2
              failed=true
            fi
            if [ "$PUBLIC_AUTH_RESULT" != "success" ]; then
              echo "generated public auth result: $PUBLIC_AUTH_RESULT" >&2
              failed=true
            fi
          fi
          [ "$failed" = "false" ]
```

The artifact upload, `ci.yml:1622-1629`:

```yaml
      - name: Upload sanitized generated public-auth results
        if: always() && steps.playwright_browser_setup.outcome == 'success'
        uses: actions/upload-artifact@043fb46d1a93c77aae656e7c1c64a875d1fc6a0a # v7.0.1
        with:
          name: generated-public-auth-results-${{ github.run_id }}
          path: ${{ runner.temp }}/sigra-generated-public-auth-results/
          retention-days: 7
          if-no-files-found: warn
```

**Do not assert the gate text in a way that would let a future edit relax it silently.** The intent
(Phase 231 GATE-02 / D-06, `ci.yml:1523-1535`) is that the job is unconditioned. An assertion like
`assert gate =~ ~S([ "$failed" = "false" ])` pins the fail-closed behaviour; asserting only the step
name does not.

#### Scaffold/partition bookkeeping — none required

`test/support/ci/library_test_partitions.exs:6-14` lists the seven `@scaffold_paths`. The target file is
**not** in it, and neither are the sibling `*_ci_contract_test.exs` files. Extending the existing file
therefore requires zero partition bookkeeping (RESEARCH Pattern 2).

---

### 2. `.planning/milestones/v1.51-phases/259-…copy-contract/259-08-PLAN.md` line 177 (planning doc, single-line transform)

**Analog for the idiom:** `260-…png-park.1/260-04-PLAN.md:84` and `259-…copy-contract/259-11-PLAN.md:140`
— the same archive already uses the `%s`-substitution form for privacy controls, so the fix is
*consistent with the surrounding documents*, not a novel edit.

**The rewrite (applied in Phase 276 Plan 01):** the line now uses the split-variable idiom already
established at `260-04-PLAN.md:84` — the first home-root segment pair is assigned to two shell
variables and the second pair to two more, both the negative check and the planted-failure control are
built from those variables, and the two halves are passed to `printf` as separate arguments so the
concrete example path never appears in the file bytes. The guard's home-path rule requires a trailing
slash after the name segment, so neither the assembled form nor a bare home-root argument matches; the
command still prints the same demonstration output, so the planted-failure control keeps proving that
the negative check can actually fire.

Measured at plan revision: the file produced four raw matches resolving to three distinct finding
values — the two character-class literals in the grep pattern plus the one concrete example path
beside them — so swapping only the `printf` argument left three and the file would still have been
reported. The split-variable rewrite yields zero.

**Guard-detection regex to satisfy** (`scripts/ci/tracked-privacy-guard.pl:96`):

```perl
while ($bytes =~ m{(/(?:Users|home)/[^/\x00\r\n]+/)}g) { push @matches, ['home_path', $1] }
```

The match requires a **trailing slash after the name segment**, which is why the alternation form
above (and the split-variable form in the plan) produces no finding: a bare home-root argument has no
trailing `/<name>/` to complete the match.

**Commit precedent for in-place edits to archived phase docs:** `e98104a89 chore: keep planning artifacts
out of product PR` (edited `.planning/milestones/v1.51-phases/259-…/259-REVIEW.md`, +208/−32) and
`3477f4414 docs(gsd): normalize archived markdown endings` (mechanical edit across ~40 archived docs).
Both are `docs(...)`/`chore:` commits that touch only `.planning/`. Follow that shape.

---

### 3. `.planning/milestones/v1.51-phases/261-…and-contrast/deferred-items.md` (planning doc, merge)

**Analog (source of truth):** `261-…and-contrast.1/deferred-items.md` — the `.1` copy that is about to be
deleted holds the only record of `261-03` and `261-04`.

**Maintained original (3 sections, all resolved) — current file, lines 1-27:**

```markdown
# Phase 261 Deferred Items

Out-of-scope discoveries logged by executors. Each is pre-existing and was not fixed by the plan that found it.

## 261-02

- **Status:** resolved
- **Resolution:** The HEEx image tag was wrapped to satisfy the example formatter; …

- `test/example/lib/example_web/components/layouts.ex` (…): … Left untouched.

## 261-12

- **Status:** resolved
- **Resolution:** The dev-only mailbox link is isolated behind a helper, …

- `test/example/lib/example_web/live/settings_live.ex:133` (…): … left untouched.

## 261-07

- **Status:** resolved
- **Resolution:** The live admin design guides and panel lenses cite the canonical v2 brand book. …
```

**The `.1` copy's two extra sections to absorb — verbatim (`.1/deferred-items.md:13-21`):**

```markdown
## 261-03

- `test/example/priv/static/assets/css/app.css` `.sg-nav-link:focus-visible` and `.sg-scope-switch__item:focus-visible`: both set `outline: none` and show only the hover tint (`--sg-color-brand-soft` ground, `--sg-color-brand-strong` text), not `--sg-focus-ring`. Every other `:focus-visible` consumer in the template and in `app.css` reads `var(--sg-focus-ring)`, so they inherited the new two-layer ring with no edit. These two set no ring colour of their own (so the plan's "change a consumer that sets its own ring colour" rule did not apply) and a tint-only focus state is existing behaviour that belongs to the layout phase (Phase 262). Left untouched.

## 261-04

- `test/example/priv/static/assets/css/app.css` `.sg-color-field__input` (a text input, `border: 1px solid var(--sg-color-line-strong)`) and `.sg-cmdk__trigger` (a button, `border: 1px solid var(--sg-color-line)`): both are interactive controls whose only edge is a divider-grade line, which the book forbids ("never Paper Line as the only edge of a control"). … Each is a one-token fix (`--sg-color-control-edge`); …
- Template `.sg-btn--secondary:hover` replaces the resting control edge with `--sg-elev-2`, … Phase 262.
- `guides/reference/admin-token-reference.md`: 31 `Brand Ref` cells in the Spacing, Type Scale, Radii, Elevation and Motion tables cite paths that `brand/tokens.json` does not contain (`space.*` 9, `typography.*` 12, `radius.*` 4, `shadow.*` 2, `motion.*` 4); … Re-pointing them is a docs-only change with no guard behind it today.
```

**Section shape to copy** (the original's resolved-entry form, e.g. lines 5-10):

```markdown
## 261-03

- **Status:** resolved
- **Resolution:** <what closed it, or an explicit "superseded by Phase 262 — no longer live" note>

<the finding body, verbatim from the .1 copy>
```

**Important:** a `- **Status:** resolved` line is what keeps the scanner's verdict unchanged — a resolved
entry is dropped either way (RESEARCH Pitfall 6 / `audit.cjs:1075-1079`). Adding the two sections with a
`resolved` status is therefore **audit-neutral** and pure content preservation. If the planner instead
files them as todos, the todo must land in `.planning/todos/pending/` (a `todos` audit category), which
*would* create a new open item — prefer the `resolved`-section route.

**File-naming inconsistency to be aware of:** 259 and 261 use `deferred-items.md`; 260 uses
`260-deferred-items.md` (both copies). Do not "normalize" these names in this phase — the scanner's
discovery glob is not part of this phase's scope.

---

### 4. `.planning/STATE.md` — `## Deferred Items` note (planning doc, one paragraph)

**Analog (precedent):** `a3c684652 chore: close out v1.51 milestone archive`, which rewrote the same
paragraph from the v1.50 wording to the v1.51 wording:

```diff
-Items acknowledged by the production audit writer at the v1.50 closeout. Acknowledgment suppresses the audit until an item changes; it does not resolve the underlying work. Forty-two records were newly acknowledged; 54 were already acknowledged by prior closes.
+Items acknowledged by the production audit writer at prior closeouts and at v1.51. Acknowledgment suppresses the audit until an item changes; it does not resolve the underlying work. At v1.51 close, three records were newly acknowledged and 96 were already acknowledged by earlier closes.
```

**Current text to rewrite (`.planning/STATE.md:119`), verbatim:**

```markdown
**Not acknowledged at v1.53 close (11).** The acknowledge writer could not target these because three archived v1.51 phase directories exist twice (`259-…`, `260-….1`, `261-…`). The scanner reads the stale `.1` copies while the writer resolves to the maintained originals, which already record `status: resolved`. They therefore still read as open and are carried into v1.54 Phase 276 as duplicate-directory cleanup: 5 deferred items under phase 259, 5 under phase 261, and the `261-VERIFICATION.md` verification gap.
```

**Rewrite shape (follows the v1.51 precedent — one sentence of history, one of current state):**

```markdown
**Reconciled at v1.54 Phase 276.** The 11 items that were unacknowledged at v1.53 close (5 deferred
items under phase 259, 5 under phase 261, and the `261-VERIFICATION.md` verification gap) resolved
without an acknowledgment call: the three duplicate `.1` archive directories were removed, so the
scanner now reads the maintained originals, which already record `status: resolved` and
`status: passed`.
```

**Do not touch the table above it.** `complete-milestone.md:65` states the table is a *disclosure record
only* — it suppresses nothing. The historical rows (`verification_gaps | 261/261-VERIFICATION.md |
human_needed | 2026-12-21 | v1.53`) record what was acknowledged *at v1.53 close* and are correct as
history. Changing them would falsify the record without changing the audit verdict.

---

### 5. Delete `.planning/milestones/v1.51-phases/{259,260,261}*.1/` (deletion)

**No direct code analog** — no commit in the repository's history has ever deleted an archived phase
directory (`git log --diff-filter=D -- '.planning/milestones'` returns nothing). The nearest precedents
are planning-file deletions committed as plain `chore:` commits:

- `7ad976c3f chore: remove REQUIREMENTS.md for v1.53 milestone` — 1 file, 164 deletions
- `7cd20df6a chore: clear archived milestone requirements` — `.planning/REQUIREMENTS.md`, 164 deletions
- `2b923c672 docs(218): finalize wave-1 todo moves (drop pending duplicates now in resolved/)` — the
  closest semantic match: removing *duplicates* of planning records

**Mechanics (per RESEARCH §Security Domain, V12 Files & Resources):** delete through the index, not the
filesystem — `git rm -r -- <dir>` for each of the three, then one commit. A filesystem `mv`/`rm` leaves
the index stale and the deletion will not appear in the pushed ref.

**Verified safe from the test suite:** no test or script references any `.1` archive path
(`grep -rn "v1\.51-phases/.*\.1\b" test/ scripts/` → empty). Deleting them breaks no contract test.

**Tracked file counts** (all confirmed present in the index this session):

| Directory | Tracked files |
|---|---|
| `259-compatibility-policy-pinned-source-and-copy-contract.1` | 46 |
| `260-deterministic-output-before-catalog-and-png-park.1` | 31 |
| `261-tokens-type-logo-favicon-and-contrast.1` | 30 |

**Content-loss guard before deleting:** `260-…png-park.1/260-deferred-items.md` is **strictly poorer** than
the original — the original's `### 4` carries a `**Closure:**` paragraph (with the successful PR CI run
`44336228060` and the `brand-before-html-catalog` artifact verification) that the `.1` copy lacks. Diffing
confirmed this session: the only differences are lines the *original* has extra. No action needed for 260.
For 261, see item 3 above.

---

### 6. *(Optional)* a planning contract test asserting no `*.1` archive dirs

**Analog:** `test/sigra/planning/phase_234_playwright_inventory_contract_test.exs:397-401`

```elixir
  defp live_specs do
    "test/example/priv/playwright/tests/*.spec.ts"
    |> Path.wildcard()
    |> Enum.sort()
  end
```

The absence form the plan would write (RESEARCH Validation Architecture, Wave 0 option 3 — the
"most durable anti-rot option"):

```elixir
  test "no duplicate archived phase directories remain" do
    assert [] == Path.wildcard(".planning/milestones/*-phases/*.1")
  end
```

This runs in the broad Library shard with no `@scaffold_paths` bookkeeping. RESEARCH ranks it third of
three options and the phase does not require it — if added, place it under `test/sigra/planning/` with a
descriptive module name (the directory's convention is `phase_<N>_<topic>_contract_test.exs`; a hygiene
test would need a non-phase name, e.g. `archive_directory_hygiene_test.exs`).

---

## Shared Patterns

### File reading in contract tests
**Source:** `test/sigra/install/generated_token_journeys_ci_contract_test.exs:178`
**Apply to:** every new assertion
```elixir
defp read(path), do: File.read!(Path.join(@root, path))
```
`@root` is `Path.expand("../../..", __DIR__)`. The sibling uses `File.read!` in a one-liner and a
`committed_read/1` that shells to `git show HEAD:<path>`; the target file uses the working tree. Keep the
working tree (`read/1`) — the phase's own edits are uncommitted when the test first runs.

### Workflow section extraction
**Source:** `test/sigra/install/generated_token_journeys_ci_contract_test.exs:180-186`
**Apply to:** the job-scoped assertions
```elixir
defp section(source, start_marker, end_marker) do
  source
  |> String.split(start_marker)
  |> Enum.at(1)
  |> String.split(end_marker)
  |> hd()
end
```
Markers for this job: start `"  generated_admin_playwright_smoke:\n"`, end `"  ci-gate:\n"`.

### Anchored trigger regexes
**Source:** `test/sigra/planning/phase_146_release_validation_test.exs:25-26`
**Apply to:** the new `on:` block assertion
```elixir
assert ci =~ ~r/^  push:\n    branches: \[main, release-please--branches--main\]/m
assert ci =~ ~r/^  pull_request:\n    branches: \[main\]/m
```

### Job-header truncation before asserting `if:` absence
**Source:** `test/sigra/install/generated_confirmation_ci_contract_test.exs:9`
**Apply to:** the unconditioned-job assertion
```elixir
job_header = job |> String.split("    services:\n") |> hd()
refute job_header =~ "if:"
```

### Pre-push verification of the privacy verdict
**Source:** `.github/workflows/ci.yml:226-230` (the CI invocation this mirrors)
**Apply to:** confirming the line-177 sanitization actually clears its finding
```bash
BASE=$(git merge-base origin/main HEAD)
perl scripts/ci/tracked-privacy-guard.pl --root . --base "$BASE" \
  --baseline test/fixtures/ci/tracked-privacy-exceptions.tsv --print-current-findings
```

### Audit oracle (never a hand-read of the tree)
**Source:** `gsd_run query audit-open --json`
**Apply to:** SC-3 / SC-4
```bash
gsd_run query audit-open --json | python3 -c \
  'import json,sys; d=json.load(sys.stdin); print(d["has_open_items"], d["counts"]["total"])'
```

---

## Measured Discrepancy — the planner must resolve this before writing PROOF-08's acceptance check

CONTEXT line 35 states `fast_checks` reports **exactly one** unreviewed home-path finding. Re-measured
this session against the same base (`8ab038970c64a11a0eec3cd688b791ac31695209`), the guard's *first*
failure is indeed one finding, but the total is far larger:

```
perl scripts/ci/tracked-privacy-guard.pl --root . --base 8ab038970… \
  --baseline test/fixtures/ci/tracked-privacy-exceptions.tsv
# → unreviewed privacy finding: home_path  01ff88d0…  .planning/milestones/v1.51-phases/259-…copy-contract.1/259-VERIFICATION.md
# → exit 1   (the guard exits on the FIRST failure; it does not enumerate)

# enumerate: 275 current findings, 106 baseline rows → 250 unreviewed
# after the three .1 dirs are removed: 174 unreviewed remain
```

Distribution of the 174 (excluding `.1`): 259 plans/summaries (~45), 262/263/264 v1.51 plans and UAT
logs (~55), v1.52 phases 269-271 (~12), v1.53 phases 272-275 (~20), plus this phase's own
`276-CONTEXT.md` and `276-RESEARCH.md`.

**Consequences the plan must state explicitly:**

1. Sanitizing `259-08-PLAN.md:177` removes **one** of 174 findings. It is a correctness/consistency fix
   (the literal is a placeholder that should never have shipped), **not** a route to a green
   `fast_checks`.
2. Deleting the `.1` dirs changes the *first* reported failure, not the verdict.
3. RESEARCH Pitfall 2 stands and its conclusion is unchanged: `fast_checks` will be red on the PR, it is
   **not** one of the five ruleset-required contexts (`gh api repos/szTheory/sigra/rulesets/14941512`),
   so it does not block the draft PR. Record it as expected-red in the SUMMARY with the count.
4. Do **not** add baseline rows: `tracked-privacy-guard.pl:201-205` fails any baseline finding absent at
   the merge-base, so an in-PR exception cannot land.

---

## No Analog Found

| File | Role | Data Flow | Reason |
|---|---|---|---|
| `.planning/milestones/v1.51-phases/{259,260,261}*.1/` deletion | deletion | `git rm -r` | No commit in history has ever deleted an archived phase directory. Use the `chore:` planning-deletion precedent (`7ad976c3f`, `7cd20df6a`) and `git rm -r`. |
| `.planning/STATE.md` `## Deferred Items` paragraph rewrite | planning doc | rewrite | Precedent exists (`a3c684652`) but only as a diff inside a milestone-close commit, not as a standalone task. Follow the one-sentence-history + one-sentence-current-state shape quoted above. |

---

## Metadata

**Analog search scope:** `test/sigra/install/`, `test/sigra/planning/`, `test/support/ci/`,
`.github/workflows/`, `scripts/ci/`, `.planning/milestones/v1.51-phases/`, `.planning/STATE.md`,
git history (`-S` and `--diff-filter=D` searches)
**Files scanned:** 14 read in full or in targeted ranges; ~40 located by search
**Pattern extraction date:** 2026-12-21
**Base for all measurements:** `8ab038970c64a11a0eec3cd688b791ac31695209`
