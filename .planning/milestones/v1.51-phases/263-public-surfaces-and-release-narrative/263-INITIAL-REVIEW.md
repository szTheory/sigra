# Initial Plan Review and Resolution

## ISSUES FOUND

**Phase:** Public Surfaces and Release Narrative (263)
**Plans checked:** 7
**Issues:** 1 blocker, 1 warning, 0 info

### Blockers — these properties must hold

**1. [requirement_coverage] Every roadmap success criterion has an executable task or documented output.**
- Plan: phase-level
- Evidence: The Phase 263 success criteria require the future GitHub social-preview setup to be recorded as a manual operator step. `263-VALIDATION.md` likewise instructs recording the image URL and action in a delivery note, but none of plans 263-01 through 263-07 creates or updates that note. The README task adds a repository social-card link, and the Context defers changing GitHub settings; neither records the required follow-up.
- Example fix (non-binding): Include the social-preview URL and operator action in a planned local delivery note or another explicitly scoped phase artifact, without changing GitHub settings.

### Warnings — these properties should hold

**1. [task_completeness] Plan-level modified-file inventory includes every file created by its tasks.**
- Plan: 263-06
- Evidence: Task 3 creates `scripts/brand/check-public-diff-privacy.pl`, but that path is absent from the plan frontmatter `files_modified` list. The task's own `<files>` list does include it, so the implementation is specified, but plan-level scope tracking is incomplete.
- Example fix (non-binding): Add the privacy-gate path to `files_modified`.

### Structured Issues

```yaml
issues:
  - plan: null
    dimension: requirement_coverage
    severity: blocker
    required_property: "Every roadmap success criterion has an executable task or documented output"
    description: "The roadmap requires recording the GitHub social-preview setup as a manual operator step, and VALIDATION.md specifies a delivery note, but no plan creates or updates such a note. The README social-card link and the decision not to change GitHub settings do not record the operator follow-up."
    fix_hint: "Include the social-preview URL and operator action in a planned local delivery note or another explicitly scoped phase artifact, without changing GitHub settings."
  - plan: "263-06"
    dimension: task_completeness
    severity: warning
    required_property: "Plan-level modified-file inventory includes every file created by its tasks"
    description: "Task 3 creates scripts/brand/check-public-diff-privacy.pl, but this path is omitted from frontmatter files_modified, although it is present in the task files list."
    fix_hint: "Add the privacy-gate path to files_modified."
```

### Resolution check: prior findings

- 45-row threshold versus 44 tokens: resolved; no such count threshold remains in the current plan set.
- External package baseline/output paths: resolved; package inspection uses `tmp/phase263-hex-inspect`, compares against the immutable Phase 262 base, and removes the in-checkout inspection output on successful completion. The resolver proof uses runner-temporary files and an isolated `HEX_HOME`.
- Privacy gate: resolved; plan 263-06 adds a dynamic privacy gate with planted controls, and plan 263-07 includes the draft in that scan.
- Duplicate asset-test runs: resolved; the copied-asset contract is run once after the full asset batch in plan 263-02, with the earlier 263-01 tracer using static/parity checks.
- UI contrast thresholds: resolved; plan 263-01 specifies 4.5:1 for authored text, links, code and syntax tokens and 3:1 for visible focus, read from CSS and measured with the existing contrast helper.

### Recommendation

1 blocker and 1 warning require revision before the plans fully cover the stated phase criteria.


## Resolution audit

The two findings are addressed in the current planning revision and receive local targeted checks before execution:

- The social-preview follow-up now has an explicit output, `.planning/phases/263-public-surfaces-and-release-narrative/263-DELIVERY.md`, created before the final authored product artifact. The plan verifies its immutable image URL, operator action, and separate-approval boundary. GitHub settings remain unchanged.
- Plan 263-06 frontmatter `files_modified` now includes `scripts/brand/check-public-diff-privacy.pl`, matching Task 3's `<files>` list.

### Targeted follow-up checks

- `263-06-PLAN.md` now lists the privacy helper in both `files_modified` and Task 3 `<files>`.
- `263-07-PLAN.md` now creates the delivery note before the final announcement and checks its immutable asset URL, operator step, and separate-approval boundary.
- `263-VALIDATION.md` maps the manual follow-up to that planned note.
- After these edits, targeted assertions and `git diff --check` passed. The GSD failure-direction probe reports 17 commands with zero blockers or warnings. The command-path probe reports no findings; it is `not_applicable` because the verify commands contain no unresolved executable target outside the workspace.

The report above is the checker’s pre-correction verdict; these follow-up checks verify the two specific corrections. No tests, builds, or remote actions were run during planning.
