# Phase 278 snapshot verification

The phase requires Ubuntu amd64 captures, exact byte preservation for both canaries, review of the intended PNGs and a follow-up reset of both allowlists. The original branch had no active allowlist entries.

## Preflight

The example app's locked Bandit 1.10.4 triggered the hosted advisory. The lock update resolved Bandit 1.16.0 and its required dependencies. Ordinary dev and Storybook review builds compiled with warnings as errors and passed the route contract separately. Review-only previews now use the same compile condition as their Tasklane fixtures.

Scoped dispatch compares with the original checkout. The design guard uses its own snapshot directory. A disposable Git fixture verified rejection of changed canaries and unrelated images in each lane, and acceptance of an intended change. Playwright discovery selected the three checkpoint projects and six design boards per project, including the design canary. No local snapshots were captured.

The intended checkpoints are audit-explorer, global-overview, global-user-index, org-overview, org-scoped-admin, user-audit, user-detail and user-sessions. The intended design boards are board-audit-row, board-cfg-audit, board-cfg-user-detail, board-mg-6 and board-mg-10. The last two contain audit rows in the design gallery. The protected images are impersonation-banner and board-notice.

## Hosted verification

[First scoped dispatch](https://github.com/szTheory/sigra/actions/runs/51616508085) cleared the compile failure in both jobs. The design job rejected a changed board-notice. The checkpoint job stopped at a stale header text assertion across all three projects. The replacement checks the visible Sigra admin overview link and the scope pill. Neither job opened a PR.

[Second scoped dispatch](https://github.com/szTheory/sigra/actions/runs/51617648577) includes the corrected checkpoint and retains failing canary renders for diagnosis.

## Design canary diagnosis

The [CI artifact](https://github.com/szTheory/sigra/actions/runs/51617648577/artifacts/17781781995) confirms that the desktop and dark renders match the committed RGB pixels. The mobile board changed from 358 × 596 to 358 × 575. The sticky header covers the upper edge of the board in both images. The new UTC/Local button is visible in that crop and the Review accounts link now fits on the preceding line. The guard rejected the mobile change. The established canary has no allowlist entry.

The mobile screenshot cannot establish an isolated board comparison while the sticky header obscures it. A separate review of mobile screenshot positioning and the resulting baseline changes is needed before any canary replacement.

## Checkpoint diagnosis

The second checkpoint job passed in 5m05s. It opened no PR and published no branch. The [review screenshots from the separate checkpoint shard](https://github.com/szTheory/sigra/actions/runs/51617648577/artifacts/17781471453) show the UTC/Local control on the overview, where the committed image shows only the theme selector. The non-admin impersonation page includes a demo persona bar absent from the baseline. The scenario also generates fresh account identifiers and the review captures use device pixels on mobile. These are review captures, so their pixel counts cannot establish byte equality for the Playwright baseline. The phase therefore lacks the required proof.

The runner defaults to changed-only updates, which can retain stale PNGs inside the visual tolerance. The follow-up sets scoped checkpoint updates to all so the guard sees exact bytes. This change passed static workflow validation and awaits a hosted run after the canary decision. No PNGs changed in the repository. Both allowlists are empty.

## Prior decision

Preserve the existing baseline and stop Phase 278 here. To proceed, approve a separate review of the canaries. First keep the mobile board clear of the sticky header and make the impersonation fixture deterministic. Then review replacements for the affected canaries separately before rerunning Phase 278. Neither canary belongs on an allowlist.

## CI timing

The first dispatch took 14m03s for admin evaluation, 12m07s for generated-host smoke, and 4m46s for the slower recapture job. Each recapture spent over two minutes booting the example. The 7m52s generated public auth step ran separately from the snapshot jobs. A dedicated scoped dispatch could provide earlier feedback without repeating unrelated jobs. Preserve the normal PR and release gates. The fast-check privacy scan reproduced the archived-plan finding documented in Phase 276.

The second dispatch took 15m40s for generated-host smoke, including 10m18s for public auth, against a 15-minute job limit. The job was cancelled. Admin evaluation took 11m46s and the slower recapture took 5m05s. Both dispatches repeated the same library failures. The contract failure introduced by filtering design tests and the timestamp focus failure were addressed locally after these runs.

## Follow-up checks

The first dispatch exposed an incompatibility with the full design inventory contract. The final workflow runs the full design suite and limits eligible changes at the guard. The Phase 230 contract passed and Playwright listed 150 tests including setup. The CI admin evaluation also found a timestamp with no focus indicator after programmatic focus. Timestamp buttons now use the existing focus token for focus, including keyboard and programmatic focus. A headless Chromium check after pointer input verified the two-layer ring in both themes. The shipped, example and golden CSS match byte for byte.

The next hosted run must confirm both fixes. The larger branch still has unrelated failures, including golden fixture drift, privacy findings and the outdated example audit code assertion. The last two CI runs used the earlier workflow and CSS.

## Separate canary review

The owner approved a separate review of the canaries on December 24. The [review dispatch](https://github.com/szTheory/sigra/actions/runs/51621074171) uses independent seeded databases. Recapture uses stable, project-specific account and organization names in fresh databases. The mobile board screenshot temporarily keeps the topbar and bottom navigation in normal flow, leaving the board unobstructed. Reused databases retain unique fixture names. The review job collects candidates as artifacts with read-only permissions and no automatic publication.

Workflow validation, both inventory contracts and Playwright test discovery passed before dispatch. Both samples were byte-identical for all six PNGs. The impersonation images show the target, operator and End impersonation action at each size. The mobile design candidate still showed the header. Playwright's assertion reads a stylesheet using stylePath, so the inline style had no effect. The first candidates were rejected. The [corrected review](https://github.com/szTheory/sigra/actions/runs/51622103343) uses a dedicated stylesheet.

The corrected CI samples matched across all six PNGs. Compared with the rejected samples, only the mobile notice changed. It now shows the title, all five tones and the complete link without overlap from either sticky edge. The three impersonation images retain the demo bar, stable project-specific identities and the End impersonation action.

[Canary PR #394](https://github.com/szTheory/sigra/pull/394) contains only the six reviewed PNGs. [Sample 1](https://github.com/szTheory/sigra/actions/runs/51622103343/artifacts/17784110117) and [sample 2](https://github.com/szTheory/sigra/actions/runs/51622103343/artifacts/17783635333) are the comparison sources. The separate change leaves both allowlists empty. The milestone branch still needs the replacement baseline decision and the scoped timestamp refresh.

## Review run follow-up

The first review dispatch's admin evaluation still flagged the timestamp. The desktop probe was calling focus on a button in the hidden mobile-only audit list. The fix checks rendering before probing and the regression case keeps a visible defective control next to a hidden copy. Headless Chromium detected the visible defect at 1280 and 390 pixels, and detected the mobile defect only at 390 pixels. The rendered timestamp passed. Both review runs predate the probe fix.

The review jobs finished in under six minutes. The first review dispatch's admin evaluation took 18m26s and generated-host smoke took 13m45s. The full-inventory contract failure cleared. The archived-plan privacy failure and broader branch failures remain. The review PR targets the milestone ref, outside the main-only PR trigger. It has no required status and remains open for the separate baseline decision.

The corrected review ran both samples in parallel in 5m09s and 4m31s. General CI took 17m47s for admin evaluation and 15m41s for generated-host smoke. The latter exceeded its time limit. The hidden mobile timestamp finding repeated on the pre-fix probe. The next dispatch should verify the updated probe. Keeping a dedicated review dispatch independent of general CI would avoid the long unrelated setup and repeated failures. The normal required CI gates would still apply.
