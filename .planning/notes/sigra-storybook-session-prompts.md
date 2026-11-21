# Sigra Storybook handoff prompts

Copy the block for each project into its existing LLM session. Bring the replies back to the Sigra session for comparison with the repository evidence. The [cross-project research note](2026-11-21-sigra-storybook-cross-project-research.md) is the destination for confirmed lessons and open questions.

## Accrue

```text
I'm scoping Sigra's dev-only Phoenix Storybook after its brand refresh. Please give me a concise handoff from our Accrue work on turning a brandbook and production UI into a review catalog, from primitive controls through groups, screen areas, full screens, and user flows. Pick one strong vertical slice and one place the approach cost more than it returned. Walk through the fixture's adopter, operator job, records, chronology, happy path, error, and boundary state. Explain how the story reuses production rendering, what clicks or transitions work in the preview, and what a connected test proves separately. Include the key preview-shell, asset, and review-loop tradeoffs. Which choice would you repeat for Sigra, and which would you change?

Reply in one Markdown block I can paste back. Cite exact repo-relative paths and lines or commits. Label implemented, verified, and proposed claims. Include one concrete example of what changed after human feedback and any remaining coverage gap. Keep it to roughly 500 words and use fictional data only.
```

## Threadline

```text
I'm scoping Sigra's dev-only Phoenix Storybook. Please give me a concise handoff on how Threadline organizes its catalog, reuses production components and brand assets, and uses realistic examples across primitives, patterns, screen areas, screens, and workflows. Pick one audit investigation or review journey that retains the same user, records, and timeline at multiple levels. Show the happy path, a real error or denial, and a meaningful edge case. Which failures did fixed instants, long data, empty data, or Playwright coverage expose? Explain how Threadline distinguishes a renderable story from behavior verified in the mounted app and how it avoids story-only component copies or a coverage list that drifts.

Reply in one Markdown block I can paste back. Cite exact repo-relative paths and lines or commits. Label implemented, verified, and proposed claims. Name two practices Sigra should borrow and one thing you would simplify. Keep it to roughly 500 words and use fictional data only.
```

## Mailglass

```text
I'm scoping Sigra's dev-only Phoenix Storybook. Please give me an honest status handoff from Mailglass. What can I actually review in Phoenix Storybook today, and what lives in a separate Playwright capture or browser flow? Use one operator journey around a realistic email delivery or investigation, including the actor, relevant data and timestamps, a normal result, an error, and a boundary such as degraded delivery data or an empty filter result. Identify which production components and brand assets are reused, what navigation or behaviors are real, and where coverage is still represented only in plans. Which parts were worth doing early, and which coverage, capture, or CI work would you defer on a second pass?

Reply in one Markdown block I can paste back. Cite exact repo-relative paths and lines or commits. Label implemented, verified, and proposed claims. Give the smallest working slice and the highest-value missing layer. Keep it to roughly 500 words and use fictional data only.
```

## Scrypath

```text
I'm scoping Sigra's dev-only Phoenix Storybook. Please give me a concise handoff on the Scrypath Storybook decision, the actual state of implementation, and lessons from your realistic ecommerce demo and browser flows. Pick one end-to-end journey where a normal permission transition, an expected denial, or a stale state changes the next operator action. Show how the actors, roles, records, and timeline stay coherent. Which of those states can be previewed from production components and which need the mounted app to prove behavior? What did you learn about keeping optional tooling out of the published package or generated host, and what would you do first if starting the catalog today?

Reply in one Markdown block I can paste back. Cite exact repo-relative paths and lines or commits. Label implemented, verified, and proposed claims. Pick the most useful lesson from a failed design or review approach. Keep it to roughly 500 words and stick to fictional UI scenarios.
```

## ExifCleaner

```text
I'm scoping Sigra's Phoenix LiveView review catalog and want the portable lessons from ExifCleaner's React Storybook and rebrand. Please give me a concise handoff on how you connected the brandbook with primitives, control groups, reference screens, and complete flows. Choose one workflow with a realistic user and source files and show what the happy path, error or retry, and a boundary state look like. Cover how you represented native or filesystem-dependent behavior, kept mock state faithful, and used controls, review tags, or browser tests. Which evidence or review loops caught actual issues, and which conventions became overhead or are specific to React/Electron?

Reply in one Markdown block I can paste back. Cite exact repo-relative paths and lines or commits. Label implemented, verified, and proposed claims. Include one particularly useful fixture and one anti-pattern. Keep it to roughly 500 words and use fictional data only.
```

## Fablebook

```text
I'm scoping Sigra's dev-only Phoenix Storybook and want to learn from Fablebook's workbench and its fictional adopters. Please summarize the current state of the hierarchy from primitives to flows, the scenario and coverage conventions, and which parts have actually worked in the host apps. Identify two fictional adopters whose industry or operating model would materially change what Sigra's sign-in, organization admin, recovery, or audit UI needs to handle. For each, give one realistic customer or operator task, a coherent happy path, an expected error, and a boundary condition. Include any candidate you ruled out and why. Distinguish the workbench roadmap from examples I can inspect today.

Reply in one Markdown block I can paste back. Cite exact repo-relative paths and lines or commits, including where to find the matching brandbooks or host examples. Label implemented, verified, and proposed claims. Keep it to roughly 500 words and use fictional data only.
```

## Brandbook session

```text
I'm preparing Sigra's Phoenix Storybook after the Kiln rebrand. I found the pinned Chatly, Logistify, and Clinicly books and validated their fictional records. Please flag any newer canon or other fictional adopters you've developed. Recommend two or three whose industry, organization structure, operator jobs, or constraints actually exercise different authentication and admin needs. Include one as a strong default for a calm happy path and one that naturally surfaces a hard boundary. Use source material already created where available, and label any additions you propose.

For each, give me the product and its users, two or three plausible roles, one consistent fictional organization and actor, realistic identifiers or record shapes, and a short sequence of events. Show one normal workflow, one expected error with a recovery action, and one boundary. For example, pick among invitation or sign-in, recovering access, passkey or MFA, and investigating membership or audit history. Explain why the condition arises in that industry and what the user should see or do next.

Also give the brandbook version/path and the few design or voice rules that would show up in the preview. Include who owns the look, what terms and tone to use, and how to handle dense or difficult states. Sigra's own admin follows Sigra's brand rules. End-user auth and email are host-owned. Flag any reusable assets and where I can find them.

Reply as one Markdown block I can paste back. Cite the source for each adopter and separate existing canon from suggestions. Use fictional people and reserved example domains. Keep it to roughly 700 words.
```
