---
phase: quick-261127-ktz
plan: "01"
type: execute
wave: 1
depends_on: []
autonomous: true
requirements: [AUTHUI-08]
files_modified:
  - test/example/priv/playwright/tests/generated-public-auth.spec.ts
  - scripts/ci/generated-public-auth-results.py
  - priv/templates/sigra.install/core/sigra_auth.css
  - test/example/priv/static/assets/sigra_auth.css
  - test/fixtures/install_golden/tree/priv/static/assets/sigra_auth.css
  - priv/templates/sigra.install/core/settings_live.ex
  - test/example/lib/example_web/live/settings_live.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/settings_live.ex
  - priv/templates/sigra.install/core/sigra_auth_components.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/components/sigra_auth_components.ex
  - .planning/quick/261127-ktz-fix-the-serious-color-contrast-violation/evidence/settings-deletion-pass.json
estimate:
  tokens: 9000
  raw_tokens: 18000
  tasks: 3
  confidence: high
must_haves:
  truths:
    - "The restored account settings identify a contrast failure by a safe DOM target, computed foreground and background colors, and numeric ratio."
    - "The affected rendered element meets the applicable contrast threshold and remains readable in supported theme modes."
    - "The generated deletion journey passes the existing axe gate after cancellation, with an exit-zero run and a passing sanitized receipt."
    - "Phase 275 plan 03 stays halted while any full deletion smoke evidence is missing or failing."
  artifacts:
    - path: test/example/priv/playwright/tests/generated-public-auth.spec.ts
      provides: "Safe axe diagnostics, synthetic diagnostic regression, and restored-settings contrast check"
    - path: scripts/ci/generated-public-auth-results.py
      provides: "Sanitized report tied to the generated source that controls the repaired element"
    - path: .planning/quick/261127-ktz-fix-the-serious-color-contrast-violation/evidence/settings-deletion-pass.json
      provides: "Passing local generated-host deletion journey receipt"
  key_links:
    - from: test/example/priv/playwright/tests/generated-public-auth.spec.ts
      to: scripts/ci/generated-public-auth-results.py
      via: "the existing runner's JUnit failure status and sanitized message"
    - from: scripts/ci/generated-public-auth-smoke.sh
      to: test/example/priv/playwright/tests/generated-public-auth.spec.ts
      via: "the generated LiveView host and @settings-deletion selector"
    - from: scripts/ci/generated-public-auth-results.py
      to: .planning/quick/261127-ktz-fix-the-serious-color-contrast-violation/evidence/settings-deletion-pass.json
      via: "the exact scenario count, result gate, and source fingerprint"
---

<objective>
Restore accessible contrast in the generated account settings after a passwordless user cancels scheduled deletion. Produce safe, actionable diagnostics and a passing receipt for the full existing deletion journey.
</objective>

<context>
@AGENTS.md
@.planning/VERIFICATION-POLICY.md
@.planning/notes/2026-11-22-ui-review-lessons.md
@.planning/phases/275-signed-in-security-and-browser-evidence/275-03-SUMMARY.md
@.planning/phases/275-signed-in-security-and-browser-evidence/275-03-PLAN.md

Use the existing Playwright, axe, installer, and result-gate interfaces. The edit branches declared below are conditional on live diagnostic evidence. Preserve the pre-existing admin and Storybook changes, keep edits and any commits scoped to this task, and preserve shared Docker services and caches. Create `SIGRA_CONTRAST_TMP` with `mktemp -d` and use it for task-owned reports, logs, and disposable output. Run browser and database-backed checks in the background. Use the configured local database service with the runner's run-owned database and teardown. Track process, working-directory, and database ownership, verify cleanup, and retain only reviewed sanitized evidence.

Maintain one task-wide ledger of automated fix attempts with a maximum of three. The pre-fix diagnostic run establishes the baseline. Count each applied remedy followed by a recheck, including any retry. Retry a transient failure at most once after diagnosing it and within the same cap. Halt with sanitized diagnostics when a fix exceeds the approved scope, evidence is unavailable, or the cap is reached. Preserve the existing phase halt. The quick task can supply evidence for reconciliation of plan 03 after a passing full smoke. Phase execution and milestone changes are outside this scope.
</context>

<tasks>
<task type="tracer">
  <name>Task 1: Reproduce and identify the restored-settings contrast failure safely</name>
  <files>test/example/priv/playwright/tests/generated-public-auth.spec.ts</files>
  <action>
Add a narrowly scoped contrast diagnostic to the existing restored-settings axe check. Preserve the `main` scope, WCAG tags, every existing call site, and the zero-violations requirement. Assert on a count or throw a bounded safe error. Report the raw axe result to neither the assertion diff nor other output.

For the restored state, resolve the axe target inside the page and describe it with an allowlisted static locator or a compact structural path based on known HTML tags and child indexes. Accept only a resolvable target and validated scalar axe contrast data `fgColor`, `bgColor`, and `contrastRatio`. Use the axe measurement so composited backgrounds are reflected. The line includes the fixed state label and the axe rule and impact so the proof identifies the expected failure. Emit a compact JSON object after `contrast=` with exactly `target`, `foreground`, `background`, and `ratio`. Keep arbitrary selectors, attribute values, rendered text, markup, error internals, emails, credentials and tokens out of it. For unresolvable targets or invalid values, fail the gate with a fixed safe message. Keep the formatted first line under 300 characters and ensure the existing sanitizer preserves the safe target. Keep screenshots, traces and video disabled.

Add a standalone `@axe-diagnostics` check in the same spec using a synthetic in-memory page. Prove that the known failing contrast still throws, that the exact diagnostic contains a usable target and computed color pair and ratio, and that synthetic sensitive values in the element's text and selector attributes are absent. Use a known passing color pair to prove the check succeeds when contrast is sufficient. Keep this tag outside the runner's existing journey selection. Run the cheap preflight checks, then the synthetic check and the unmodified deletion journey on a fresh generated host. Inspect only the sanitized result and record the safe target and measurement in the task summary before choosing the correction.
  </action>
  <verify>
    <automated>git diff --check HEAD -- test/example/priv/playwright/tests/generated-public-auth.spec.ts && bash -n scripts/ci/generated-public-auth-smoke.sh && mix test test/sigra/install/generated_confirmation_ci_contract_test.exs</automated>
    <automated>npm --prefix test/example/priv/playwright exec -- playwright test --config test/example/priv/playwright/playwright.config.ts --project=generated-public-auth-chromium tests/generated-public-auth.spec.ts --grep '@axe-diagnostics|@settings-deletion' --list</automated>
    <automated>CI=true npm --prefix test/example/priv/playwright exec -- playwright test --config test/example/priv/playwright/playwright.config.ts --project=generated-public-auth-chromium tests/generated-public-auth.spec.ts --grep @axe-diagnostics --reporter=list --output "$SIGRA_CONTRAST_TMP/diagnostic-test"</automated>
    <automated>if TMPDIR="$SIGRA_CONTRAST_TMP" SIGRA_GENERATED_AUTH_RESULTS_DIR="$SIGRA_CONTRAST_TMP/before" GITHUB_WORKSPACE="$PWD" scripts/ci/generated-public-auth-smoke.sh --core live --passkeys off --journey settings-deletion tests/generated-public-auth.spec.ts; then exit 1; fi
python3 -c 'import json, pathlib, sys; receipts = list(pathlib.Path(sys.argv[1]).glob("generated-public-auth-*.json")); assert len(receipts) == 1; result = json.loads(receipts[0].read_text())["result"]; [case] = result["scenarios"]; assert result["status"] == "fail" and result["tests"] == result["failed_cases"] == 1 and case["name"] == "settings_deletion"; detail = case["failure_summary"]; assert "account restored through the grace-period recovery path" in detail and "color-contrast" in detail and "serious" in detail; diagnostic, _ = json.JSONDecoder().raw_decode(detail.split("contrast=", 1)[1]); ratio = diagnostic["ratio"]; assert set(diagnostic) == {"target", "foreground", "background", "ratio"} and "[credential]" not in diagnostic["target"] and ratio > 1 and 4.5 > ratio' "$SIGRA_CONTRAST_TMP/before"</automated>
  </verify>
  <done>The synthetic check passes. Exactly one deletion case is discovered, and the generated pre-fix run exits nonzero at the restored-account axe check with the one serious color-contrast violation and safe target, computed colors, and ratio in its sanitized receipt. Any other failure, missing target, or missing measurement is unresolved.</done>
</task>

<task type="auto">
  <name>Task 2: Repair the measured color pair and add the targeted regression</name>
  <files>test/example/priv/playwright/tests/generated-public-auth.spec.ts, scripts/ci/generated-public-auth-results.py if the corrected source is outside its fingerprint scope, and exactly one source/copy set identified by Task 1: (A) priv/templates/sigra.install/core/sigra_auth.css, test/example/priv/static/assets/sigra_auth.css, test/fixtures/install_golden/tree/priv/static/assets/sigra_auth.css; (B) priv/templates/sigra.install/core/settings_live.ex, test/example/lib/example_web/live/settings_live.ex, test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/settings_live.ex; or (C) priv/templates/sigra.install/core/sigra_auth_components.ex, test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/components/sigra_auth_components.ex</files>
  <action>
Use Task 1's measured target to trace the winning color and backdrop to the canonical generated-auth source. Make the smallest correction at that owner using the existing design tokens and scope the change to the affected role and surface. Preserve the adopted token names and Light, Dark and System behavior. Apply the correction to the generated golden counterpart and to the example only if its corresponding rule or markup exists and shares the failure. The example auth CSS already differs from the template and its settings page has independently authored markup. Check changed-region parity and preserve existing differences outside the diagnosed rule or markup. If the corrected canonical source is absent from the receipt fingerprint, add that single path to `FINGERPRINT_PATHS`.

Add a focused assertion in the existing deletion journey for the diagnosed element after cancellation. Use a role or static hook and check the resolved foreground/background behavior at the applicable WCAG minimum for the element, covering Light, Dark, and System resolution where the correction applies. Keep the verified post-cancellation status announcement, keyboard flow, real LiveView readiness, and existing final axe scan. Check the regression against the uncorrected values or the pre-fix measurement. Preserve deletion scheduling, proofs, sign-out, reactivation, cancellation, and the existing journey selection and receipt acceptance rules.

Before editing or committing any selected source or copy, set `SIGRA_CONTRAST_PARITY_BASE` to the result of `git rev-parse HEAD`. Set `SIGRA_CONTRAST_SOURCE` to the selected canonical path. Run the diff and syntax checks, focused install contracts, source/copy parity, and Playwright discovery before the browser run. The parity check requires exact golden CSS bytes for branch A. For B or C it renders the template with the golden binding and compares its changed tokens with the golden copy's changes from the same baseline. For A or B it compares the changes against the selected example copy whenever that file differs from the baseline. This allows existing differences outside the correction to remain in place. Use the same source path in Task 3 to verify the receipt fingerprint.
  </action>
  <verify>
    <automated>git diff --check HEAD -- "$SIGRA_CONTRAST_SOURCE" test/example/priv/playwright/tests/generated-public-auth.spec.ts scripts/ci/generated-public-auth-results.py && bash -n scripts/ci/generated-public-auth-smoke.sh && python3 -c 'import ast, pathlib; ast.parse(pathlib.Path("scripts/ci/generated-public-auth-results.py").read_text())' && mix test test/sigra/install/generated_confirmation_ci_contract_test.exs test/sigra/install/auth_ui_contract_test.exs</automated>
    <automated>python3 -c '
from difflib import SequenceMatcher
from pathlib import Path
import re
import subprocess
import sys

source, baseline = sys.argv[1:3]
template = "priv/templates/sigra.install/core/"
golden_root = "test/fixtures/install_golden/tree/"
golden_web = golden_root + "lib/sigra_install_golden_tmp_web/"
branches = {
    template + "sigra_auth.css": (
        golden_root + "priv/static/assets/sigra_auth.css",
        "test/example/priv/static/assets/sigra_auth.css",
    ),
    template + "settings_live.ex": (
        golden_web + "live/settings_live.ex",
        "test/example/lib/example_web/live/settings_live.ex",
    ),
    template + "sigra_auth_components.ex": (
        golden_web + "components/sigra_auth_components.ex",
        None,
    ),
}

def before(path):
    return subprocess.check_output(["git", "show", f"{baseline}:{path}"], text=True)

def render(content, app):
    expression = (
        "app = hd(System.argv()); "
        "IO.write(EEx.eval_string(IO.read(:stdio, :eof), "
        "web_module: ~s(#{app}Web), context_module: ~s(#{app}.Accounts), "
        "app_name: app, from_email: ~S(noreply@example.com)))"
    )
    return subprocess.check_output(["elixir", "-e", expression, app], input=content, text=True)

def delta(old, new):
    token = re.compile(r"[\w-]+|[^\w\s]")
    left, right = token.findall(old), token.findall(new)
    changes = SequenceMatcher(None, left, right, autojunk=False).get_opcodes()
    return [(left[i:j], right[k:l]) for op, i, j, k, l in changes if op != "equal"]

golden, example = branches[source]
original = before(source)
corrected = Path(source).read_text()
assert delta(original, corrected), f"No correction in {source}"
if source.endswith(".css"):
    assert Path(golden).read_bytes() == Path(source).read_bytes(), f"CSS mismatch in {golden}"
else:
    expected = delta(render(original, "SigraInstallGoldenTmp"), render(corrected, "SigraInstallGoldenTmp"))
    assert expected and delta(before(golden), Path(golden).read_text()) == expected, f"Correction mismatch in {golden}"
if example is not None:
    old_example = before(example)
    new_example = Path(example).read_text()
    if new_example != old_example:
        expected = delta(original, corrected) if source.endswith(".css") else delta(render(original, "Example"), render(corrected, "Example"))
        assert expected and delta(old_example, new_example) == expected, f"Correction mismatch in {example}"
print(f"Source/copy parity passed for {source}")
' "$SIGRA_CONTRAST_SOURCE" "$SIGRA_CONTRAST_PARITY_BASE"</automated>
    <automated>npm --prefix test/example/priv/playwright exec -- playwright test --config test/example/priv/playwright/playwright.config.ts --project=generated-public-auth-chromium tests/generated-public-auth.spec.ts --grep @settings-deletion --list</automated>
  </verify>
  <done>The measured correction passes automated parity for the selected golden copy and any edited example copy. Its regression is wired to the diagnosed element and focused preflight checks pass.</done>
</task>

<task type="auto">
  <name>Task 3: Rerun the deletion journey and retain the sanitized passing receipt</name>
  <files>.planning/quick/261127-ktz-fix-the-serious-color-contrast-violation/evidence/settings-deletion-pass.json</files>
  <action>
Rerun the full deletion journey in the background using a new generated host and set `SIGRA_CONTRAST_ATTEMPT_RESULTS` to a fresh subdirectory of the scratch directory for the current attempt. Require process exit zero, expected LiveView/passkeys-off configuration, one passing deletion case, zero failed or skipped cases, no gate reasons, and a fingerprint including the repaired source. Review and retain only the sanitized passing JSON at the declared evidence path. Record why the color pairing failed, the change, the commands and outcomes, fix-attempt count, and verified resource cleanup in the quick summary. Preserve the phase halt if proof is incomplete.
  </action>
  <verify>
    <automated>TMPDIR="$SIGRA_CONTRAST_TMP" SIGRA_GENERATED_AUTH_RESULTS_DIR="$SIGRA_CONTRAST_ATTEMPT_RESULTS" GITHUB_WORKSPACE="$PWD" scripts/ci/generated-public-auth-smoke.sh --core live --passkeys off --journey settings-deletion tests/generated-public-auth.spec.ts</automated>
    <automated>python3 -c 'import json, pathlib, sys; receipt = json.loads(pathlib.Path(".planning/quick/261127-ktz-fix-the-serious-color-contrast-violation/evidence/settings-deletion-pass.json").read_text()); result = receipt["result"]; config = receipt["configuration"]; assert (config["core"], config["passkeys"], config["journey"]) == ("live", "off", "settings-deletion"); assert result["status"] == "pass" and result["tests"] == result["passed_cases"] == 1 and result["failed_cases"] == result["skipped_cases"] == 0 and not result["gate_reasons"]; assert [(case["name"], case["status"]) for case in result["scenarios"]] == [("settings_deletion", "pass")]; assert sys.argv[1] in receipt["source"]["fingerprint_scope"]' "$SIGRA_CONTRAST_SOURCE"</automated>
  </verify>
  <done>The measured failure is corrected in generated source and relevant copies, the restored-state regression and full deletion smoke pass with the existing zero-violation gate, and a reviewed receipt permits later reconciliation of plan 275-03. Temporary processes, files, and the run-owned database have been removed and cleanup verified.</done>
</task>
</tasks>

<threat_model>
## Trust boundaries

Rendered account content crosses into browser diagnostics and the sanitized receipt. The smoke invokes a local database service while using a per-run database and temporary workspace.

## STRIDE register

ASVS level 1. Blocking threshold is high.

| Threat ID | Category | Component | Severity | Disposition | Mitigation |
|---|---|---|---|---|---|
| T-quick-261127-ktz-01 | Information disclosure | Browser diagnostics and receipt | high | mitigate | Emit only an allowlisted or structural target, typed computed colors and ratio, and a numeric violation count. Exercise synthetic sensitive content in the diagnostic regression and keep raw artifacts disposable. |
| T-quick-261127-ktz-02 | Tampering | Axe and receipt acceptance | high | mitigate | Preserve all axe checks and exact-result acceptance. Require the generated runner's exit-zero result and source-bound receipt. |
| T-quick-261127-ktz-03 | Tampering | Local and shared test resources | high | mitigate | Verify run ownership before cleanup, target the run-owned database and processes, and preserve shared services and user changes. |
| T-quick-261127-ktz-SC | Tampering | Package installation | low | accept | Reuse the existing pinned smoke toolchain and dependencies. This task authorizes no package changes. |
</threat_model>

<verification>
Scope audit. The Phase 275 goal and AUTHUI-08 requirement apply only to the halted deletion gate and are covered by the three tasks. There are no quick-task CONTEXT or RESEARCH artifacts. The authorized request contributes safe diagnostics, one measured correction with regression, full deletion evidence, three-attempt limit, workspace preservation, and a phase halt until proof. All are covered above.
</verification>

<success_criteria>
One focused contrast correction passes on a fresh generated host, the safe diagnostic remains tested, the exact deletion scenario passes with sanitized evidence, and the rest of Phase 275 remains outside this quick task.
</success_criteria>

<output>
Create .planning/quick/261127-ktz-fix-the-serious-color-contrast-violation/261127-ktz-SUMMARY.md with the verification and cleanup outcomes.
</output>
