# [Feature / Initiative Name]: Product Spec

> **For the product team filling this out:** this spec covers an epic: one whole idea that agents and engineers can deliver from, not one task. Write the *what* and the *why*. Leave the *how* (architecture, frameworks, APIs) to engineering; it goes in an engineering RFC once this spec is approved. Where you're not sure, write `[NEEDS CLARIFICATION: your question]` instead of guessing. An unanswered question here is cheap. A wrong assumption an engineer or agent builds on top of is not.

**Author:**
**Date:**
**Status:** Draft / In Review / Approved
**Reviewers:**
**Related links:** (tickets, research docs, mockups, prior specs)

---

## 1. Summary

One paragraph. What is this, and why does it need to exist? A reader who stops here should still understand the shape of the problem.

- **Appetite:** how much time this is worth to the business, decided before anyone estimates. Example: "Worth six weeks of one team. If it needs more, we cut scope."

## 2. Current Situation

What users or the business are dealing with today, and what it costs.

- **What happens today:** the current workflow, feature, or absence of one
- **Pain points:** where it breaks down, for whom, how often
- **Cost of the problem:** lost revenue, support load, churn risk, competitive pressure, time wasted
- **Evidence:** data, user research, support ticket patterns, analytics. Link it, don't just assert it.
- **What if we do nothing?** What happens in six or twelve months if this is never built. If the honest answer is "not much", say so.

## 3. Desired Situation

What it looks like once this ships. Describe the outcome, not the solution.

- **The change in one or two sentences**
- **What's different for the user / the business**
- **Alternatives considered:** other ways to reach the same outcome (a process change, a manual workaround, buying instead of building, a smaller version) and why each was not chosen

## 4. Goals & Success Metrics

- **Primary metric:** the one thing that must move for this to count as a success
  - Current: [baseline]
  - Target: [number + timeframe]
  - How it's measured:
- **Guardrail metric:** what must not get worse while the primary metric moves
  - Current: [baseline]
  - Limit: [the worst value we accept]
  - How it's measured:
- **Secondary metrics:** (optional)
- **Non-goals:** what this is explicitly not trying to fix. Just as useful as the goals: it stops scope from drifting mid-build.

## 5. Scope

- **In scope:**
- **Out of scope:**

## 6. Users & Scenarios

- **Who this is for:** persona or segment
- **Primary scenarios:** the flows that matter most, written as short stories or Given/When/Then

  Example: *Given a returning customer with items in their cart, when they open the app after 24 hours, then they see a reminder with the cart contents intact.*

  Give every scenario a priority: **P1** (must have for the first release), **P2** (should have), **P3** (nice to have). Each P1 scenario must deliver value on its own and be testable on its own.

  - **S1 (P1):** Given ..., when ..., then ...
  - **S2 (P2):**

- **Edge cases and unhappy paths:** what happens when it goes wrong. Cover at least:
  - **Errors:** the action fails, the information is wrong, a step is interrupted
  - **Empty states:** nothing to show yet, the first use, a deleted item
  - **Limits:** too many, too large, too late, too often
  - **Recovery:** how the user finds out and what they can do next

## 7. Functional Requirements

Number every requirement. Write each one so it can be tested: a person or an agent should be able to check a box, not interpret intent.

Where you can, use this pattern: **When** `<trigger>`, the system **shall** `<response>`. For requirements that are always true, drop "when": the system **shall** `<response>`.

Use the other patterns where they fit:

- **If** `<unwanted condition>`, **then** the system **shall** `<response>`. For errors and things that go wrong.
- **While** `<state>`, the system **shall** `<response>`. For behavior that holds during a state.
- **Where** `<feature is included>`, the system **shall** `<response>`. For optional features, plans or regions.

Give every requirement a priority (P1, P2, P3) that matches the scenario it serves.

- **FR-001 (P1):** When [trigger], the system shall [response].
- **FR-002:**
- **FR-003:**

Mark anything underspecified: `FR-004: The system shall retain records for [NEEDS CLARIFICATION: retention period not specified].`

### Roles and permissions

Who can see or do what, in business words. No technology.

| Role | Can see | Can do | Cannot do |
|---|---|---|---|
| | | | |

### Information kept, shown or deleted

What information this feature keeps, who sees it, and when it is deleted. Business words only, no database design.

| Information | Shown to | Kept for | Deleted when |
|---|---|---|---|
| | | | |

## 8. Non-Functional Requirements

Performance, security, compliance, scale, accessibility, localization: whatever applies. Give numbers where you have them ("under 200ms p95," "supports 10k concurrent users"), not adjectives ("fast," "scalable").

## 9. Constraints & Dependencies

- **Technical constraints already known:** (existing systems this has to work with, things that can't change)
- **Dependencies:** other teams, systems, or initiatives this relies on
- **Regulatory / legal / compliance constraints:**

## 10. Assumptions

Anything you're taking as given: about users, data, existing systems, timing. State it so it can be challenged instead of discovered later.

## 11. Implementation Phases

If this ships in stages, lay them out. Each phase should be independently valuable, not just a slice of the whole.

| Phase | Scope | Target |
|---|---|---|
| Phase 1 | | |
| Phase 2 | | |
| Phase 3 | | |

## 12. Risks & Open Questions

- **Risks:** what could go wrong, and what it would cost
- **Open questions:** things the team still needs to resolve before or during build
- **Hard questions:** the toughest questions a skeptic would ask about this spec, each with an answer. Example: "Why would users change a habit they have had for years?"

  | Question | Answer |
  |---|---|
  | | |

## 13. Stakeholders

Who owns what: decision-maker, reviewers, people who need to be kept in the loop.

## 14. Supporting Material

Research, competitive analysis, mockups, data exports. Link, don't paste.

---

## Decision Log

Every `[NEEDS CLARIFICATION]` that was resolved, with the answer, who decided and when.

| Date | Question | Decision | Decided by |
|---|---|---|---|
| | | | |

## Notes for Engineering

Ideas about the *how* that came up while writing this spec. They are input for the engineering solution, not requirements.

-

## Glossary

Any domain term someone outside this project would need explained. Skip this section if there isn't one.
