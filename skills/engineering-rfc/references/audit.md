# Audit rubric

Use this rubric for Audit mode and for the ready for review check. It works on any RFC or design document. Map the text to the areas below even when its headings are different. Text that answers an area under another heading still counts.

## Ratings

- **Clear:** every check for the area passes. A reviewer could decide without asking.
- **Partial:** the area is there, but at least one check fails.
- **Missing:** nothing in the text answers the area.

## Must-have areas

All of these must be Clear for "ready for review".

| Area | Template section | Checks |
|---|---|---|
| Summary | 1 Summary | One paragraph a product reader can follow. Says what is proposed, why, and what decision is asked. |
| Problem | 2 Problem & Context | States the problem in technical terms. Links the product spec instead of repeating it. Says why now. |
| Goals | 3 Goals & Non-Goals | Goals can be checked. Non-goals are listed. |
| Requirements | 4.1, 4.2 | Functional requirements carry the spec's IDs and priorities. Each one traces to the spec. Non-functional requirements use numbers, not adjectives. |
| Current system | 6 Current Architecture | Describes what exists today and says how it is known (code, logs, docs, a person). If there is a diagram, it matches the text. |
| Options | 7 Proposed Solutions | At least two real options, plus do nothing as the baseline. Options differ in approach, not only in size. Each has a description, pros, cons, requirement coverage by ID, effort with its basis, running cost with its basis, risk with a reason, and reversibility. Each diagram matches its text. |
| Comparison | 7 Comparison | Every option is in the table, including do nothing, with coverage, effort, running cost, risk and reversibility. The table agrees with the option sections. |
| Recommendation | 8 Recommendation | Names one option and why, in plain words. Names its costs: accepted trade-offs, partly met or dropped requirements, running cost. |
| Design | 9 Detailed Design | Data changes, interface or contract changes, and a migration path for the recommended option. If there is a diagram, it matches the text. Says whether the architecture changes, and so whether an ADR is needed, with the reason. |
| Rollout and rollback | 13 Rollout & Rollback Plan | Phases with scope. A rollback that says how, how fast, and what happens to data written meanwhile. A first cut of the work split, with what blocks what. |
| Questions back to product | 11 Open Questions | Every gap found in the spec is listed with an owner and a status. No question that blocks the recommendation is still open. |
| Ownership | Header, 10 | Reviewers and approvers are named, by name or role. The Decision field is empty until the approvers fill it. |

No `[NEEDS CLARIFICATION]` may remain in a must-have section.

## Other areas

Rate these too. A Partial or Missing rating here does not block the check, but list it.

| Area | Template section | Checks |
|---|---|---|
| Other teams | 4.3, 10 | Each requirement or dependency names the team and a status. |
| Assumptions | 5 Assumptions | Stated so they can be challenged. Unverified ones are marked. |
| Open questions | 11 Open Questions | Each has an owner and a date it is needed by. |
| Risks | 12 Risks & Mitigations | Each risk has a likelihood, an impact and a mitigation. |
| Appendix | 14 Appendix | Diagram sources and prior art are linked, not pasted. |
| Decisions | Decision Log | Every resolved clarification has a date and a decider. |

## Signals of a weak passage

Quote any passage that has one of these. The first seven must always be flagged when present.

1. A single option, or a second option nobody would pick: a straw option, a "rewrite everything" option, or one that drops most P1 requirements with no reason to consider it.
2. An adjective where a number belongs: scalable, performant, fast, simple, robust, cheap, lightweight, flexible, future-proof.
3. A recommendation that names no cost or trade-off.
4. A requirement that does not trace to the spec: no ID, an ID the spec does not have, or a new requirement with no question back to product.
5. No rollback, or a rollback that ignores data: "revert the deploy", "we can always roll back".
6. An open question without an owner.
7. A diagram that does not match the text: a component, call or data store in one and not the other.
8. "Best practice" or "industry standard" used as the reason.
9. Effort with no basis, or risk with no reason.
10. "We will monitor it" with no signal, threshold or person named.
11. A technology named as if it were already decided, when nobody chose it and the current system does not use it.
12. TBD, later, etc., as needed, where possible.
13. A filled Decision field or an Accepted status with no named approver.

## Report format

Write the report in this order.

### 1. Verdict

One line: "Ready for review" or "Not ready", and how many must-have areas are not Clear.

### 2. Areas

| Area | Rating | Note |
|---|---|---|
| Options | Partial | Only one option, no do nothing |

### 3. Weak passages

For each weak passage:

> "the quoted passage, exactly as written"

- **Problem:** which signal it shows, in one sentence.
- **Question that fixes it:** one specific question the author can answer.

### 4. What a reviewer would have to guess

A numbered list. Each item is something a reviewer would decide on their own if they approved this text today. Example: "What happens to reminders already scheduled if we roll back. The text says 'revert'."

### 5. Clarification markers and questions back to product

Every `[NEEDS CLARIFICATION]` with its owner and whether it is in a must-have section. Every question back to product with its owner, status, and whether it blocks the recommendation.

### 6. Session summary

The summary from "End every session" in `SKILL.md`.

### 7. Offer

End with: "Do you want to go through these questions together, one at a time? I will write your answers into the RFC as we go."

## Ready for review check

Report "Ready for review" only when:

- Every must-have area above is Clear.
- No `[NEEDS CLARIFICATION]` remains in a must-have section.
- Reviewers and approvers are named.

Otherwise report "Not ready" with the list of blockers. List markers in other sections with their owners; they do not block. Never fill in the Decision field and never set the status to Accepted, Rejected or Superseded. That belongs to the named approvers.

## Rules for the auditor

- Quote, do not paraphrase.
- One question per weak passage. Make it answerable in a sentence or a number.
- Do not answer the questions yourself and do not rewrite the RFC.
- Do not say which option you prefer. Judge whether the text lets the approvers decide.
