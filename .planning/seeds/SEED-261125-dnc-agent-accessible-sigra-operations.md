---
id: SEED-261125-dnc
status: dormant
planted: 2026-11-25
planted_during: "v1.53 Generated Auth Proof / Phase 274, between Plans 274-03 and 274-04"
trigger_when: "When the admin/operator experience has a reviewed end-to-end support-investigation journey and its friction findings are triaged; surface earlier if repeated support work shows agent-assisted diagnosis is needed."
scope: "Discovery and design first; implementation size is unknown until the actor, permissions, CLI/API boundary, and authentication model are understood."
related:
  - .planning/seeds/SEED-009-admin-audit-active-filter-visibility.md
audit_acknowledged:
  milestone: v1.53
  at: 2026-12-21
  status: dormant
---

# SEED-261125-dnc: Agent-accessible Sigra operations CLI and API

## Why This Matters

The owner wants Sigra to be easier for LLM agents to use when investigating and resolving support issues. A gh-like CLI with a later authenticated API could let an agent gather permitted diagnostics and help complete an operator task without forcing the work through a human-only interface. The useful product is the supported operator outcome, shaped by Sigra's jobs to be done and personas, rather than a generic collection of admin commands.

The current admin/operator experience should be brought to a good, reviewable place first. The owner then proposed a gh-like CLI and an authenticated API so an authenticated LLM can diagnose and fix issues. Whether the CLI is local, calls a remote API, or supports both remains open. A support-investigation journey already provides a concrete starting point for deciding whether an agent is a new actor, a delegated operator, or both.

## When to Surface

**Trigger:** After the admin/operator catalog has a reviewed end-to-end support-investigation journey and its observed friction has been triaged. Surface earlier if repeated support work shows that an agent needs to collect or act on information the current interface cannot expose safely.

The v1.54 Operator Catalog and CI Simplification work is currently a proposed next milestone, not an approved schedule. Re-evaluate this seed against actual operator feedback when planning that work.

## Hypothesis to Explore

An LLM agent could help an authorized Sigra operator investigate a support issue: establish the relevant identity and organization scope, gather permitted evidence, explain what it found, and either recommend a bounded fix or perform one when its grant allows. Explore a gh-like CLI and an authenticated API as candidate interfaces, following the operator UI work. The original idea used GitHub CLI as an analogy and mentioned JWT or OAuth as examples; neither the interface split nor the authentication mechanism is selected.

## Questions and Guardrails

- Which existing operator job should come first: platform triage, support investigation, or organization-scoped administration? Does the agent act as its own persona or as a delegated actor for one of these roles?
- What diagnostic evidence can it read, and what must be redacted or kept inside an organization boundary?
- Which operations are read-only, which can be proposed, and which can be performed? Define the authorization, human approval, audit, and recovery boundaries before enabling changes.
- What belongs in a local/developer CLI versus a remote API? Define human-readable and machine-readable results around the same jobs to be done.
- Compare authentication and credential lifecycle options, including the owner's JWT/OAuth examples, without treating either as a decision.
- Keep the first investigation bounded to real operator workflows; do not expose an unrestricted shell or generic admin CRUD surface as an agent shortcut.

This is a discovery seed, not an implementation request or an authorization to expose new privileged endpoints.

## Provenance and Findings

- **Primary source:** Owner's “lib cli” idea in the conversation on 2026-11-25. The owner asked to improve the admin/operator UI first, then explore an agent-accessible CLI/API grounded in the library's jobs to be done and personas. JWT and OAuth were examples raised by the owner, not a chosen design.
- **Repository fan-out:** Two independent read-only scans were used for this capture: one checked seed and second-brain conventions; the other checked roadmap overlap, existing seeds, and operator/JTBD references. No external sources were consulted.
- **Overlap finding:** No existing seed or backlog item covers an agent-accessible Sigra CLI/API. [SEED-009](SEED-009-admin-audit-active-filter-visibility.md) concerns visibility of applied admin filters and is only adjacent.
- **Product-context finding:** The [v1.52 operator proposal](../research/2026-11-21-v1.52-operator-storybook-proposal.md) defines a Tasklane support investigation as a concrete review journey. The [admin persona-JTBD rubric](../../guides/reference/admin-persona-jtbd-rubric.md) distinguishes platform admin, support investigator, and org admin lenses from Phoenix adopter personas; preserve that distinction while deciding how an agent is authorized.
- **Roadmap evidence:** [ROADMAP.md](../ROADMAP.md) lists v1.54 Operator Catalog and CI Simplification as a proposed next milestone. This seed is not scheduled by that proposal.
- **Follow-up fan-out (2026-11-26):** Two read-only subagent passes checked seed placement/duplicates and product shape/roadmap context. Both found this seed is the single matching record and should remain dormant. The v1.52 owner review is still open with no feedback recorded ([271 owner-review evidence](../milestones/v1.52-phases/271-focused-verification-and-owner-review/271-OWNER-REVIEW.json)); v1.54 remains proposed. The CLI/API boundary and the agent's delegated permissions remain discovery questions.

These findings establish where to resume the investigation. They do not validate demand, choose an interface, or settle security architecture.

## Scope Estimate

**Discovery first; implementation size unknown.** A future planning pass should define one operator journey, its permission boundary, the evidence available to an agent, and the CLI/API split before estimating implementation.

## Breadcrumbs

- [v1.52 Operator Storybook proposal](../research/2026-11-21-v1.52-operator-storybook-proposal.md)
- [v1.52 owner-review evidence](../milestones/v1.52-phases/271-focused-verification-and-owner-review/271-OWNER-REVIEW.json)
- [Admin persona-JTBD panel](../v1.42-PERSONA-JTBD-PANEL.md)
- [Admin persona-JTBD rubric](../../guides/reference/admin-persona-jtbd-rubric.md)
- [SEED-009 admin filter visibility](SEED-009-admin-audit-active-filter-visibility.md)
- [ROADMAP.md, proposed next milestones](../ROADMAP.md#proposed-next-milestones)
