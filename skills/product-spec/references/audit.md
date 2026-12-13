# Audit rubric

Use this rubric for Audit mode and for the ready check. It works on any spec, PRD, ticket or user story. Map the text to the areas below even when its headings are different. Text that answers an area under another heading still counts.

## Ratings

- **Clear:** every check for the area passes. An engineer could build from it without asking.
- **Partial:** the area is there, but at least one check fails.
- **Missing:** nothing in the text answers the area.

## Must-have areas

All of these must be Clear for "ready for engineering".

| Area | Template section | Checks |
|---|---|---|
| Problem | 2 Current Situation | Says what happens today, for whom and how often. States the cost. Evidence is linked, not only claimed. Says what happens if nothing is done. |
| Outcome | 3 Desired Situation | Describes the change for the user or the business, not a solution. Names at least one alternative and why it was not chosen, or says why there is none. |
| Success | 4 Goals & Success Metrics | Primary metric has a baseline, a target, a date and a way to measure it. A guardrail metric says what must not get worse, with a limit. Non-goals are listed. |
| Appetite | 1 Summary | One line on how much time this is worth, stated as a business decision, not an estimate. |
| Summary | 1 Summary | One paragraph a reader can stop after and still understand the problem. |
| Scope | 5 Scope | In scope and out of scope are both listed, as concrete items. |
| Users | 6 Users & Scenarios | Names a specific segment, not "users". |
| Scenarios | 6 Users & Scenarios | Every scenario has a priority. At least one is P1. Each P1 scenario delivers value and can be tested on its own. Edge cases cover errors, empty states, limits and recovery. |
| Requirements | 7 Functional Requirements | Every requirement is numbered, has a priority and can be tested. Unwanted conditions use "If ... then". No technology is named. |
| Roles and information | 7 Functional Requirements | Says who can see and do what. Says what information is kept, shown and deleted, in business words. |
| Ownership | 13 Stakeholders | Names the person who decides, by name or role. |

No `[NEEDS CLARIFICATION]` may remain in a must-have section.

## Other areas

Rate these too. A Partial or Missing rating here does not block the ready check, but list it.

| Area | Template section | Checks |
|---|---|---|
| Quality limits | 8 Non-Functional Requirements | Numbers, not adjectives, for whatever applies: speed, availability, accessibility, languages, privacy. |
| Constraints | 9 Constraints & Dependencies | Known limits, dependencies with owners, legal or compliance rules. |
| Assumptions | 10 Assumptions | Stated so they can be challenged. |
| Phases | 11 Implementation Phases | Each phase is valuable on its own. |
| Risks and hard questions | 12 Risks & Open Questions | Risks with their cost. Hard questions a skeptic would ask, each with an answer. |
| Material | 14 Supporting Material | Links, not pasted content. |
| Decisions | Decision Log | Every resolved clarification has a date and a decider. |

## Signals of a weak passage

Quote any passage that has one of these:

- An adjective without a number: fast, easy, simple, intuitive, scalable, secure, robust, seamless, modern, user-friendly.
- "Users", "customers" or "people" with no named group.
- A metric without baseline, target, date or measurement.
- A requirement nobody can test: "should support", "handle", "allow flexibility", "work well".
- "Data shows" or "users want" with no link.
- A solution where the problem should be: a screen, a button, a technology.
- Only the happy path. No errors, empty states or limits.
- TBD, later, etc., and so on, as needed, where possible.
- A technology choice inside a requirement.

## Report format

Write the report in this order.

### 1. Verdict

One line: "Ready for engineering" or "Not ready", and how many must-have areas are not Clear.

### 2. Areas

| Area | Rating | Note |
|---|---|---|
| Problem | Partial | No evidence link |

### 3. Weak passages

For each weak passage:

> "the quoted passage, exactly as written"

- **Problem:** which signal it shows, in one sentence.
- **Question that fixes it:** one specific question the author can answer.

### 4. What an engineer or agent would have to guess

A numbered list. Each item is a decision someone would make on their own if they built from this text today. Example: "How long a reminder stays valid. The text says 'a while'."

### 5. Clarification markers

Every `[NEEDS CLARIFICATION]` in the text, with its owner, and whether it is in a must-have section.

### 6. Session summary

The summary from "End every session" in `SKILL.md`.

### 7. Offer

End with: "Do you want to go through these questions together, one at a time? I will write your answers into the spec as we go."

## A single user story

When the input is one user story, or a ticket with acceptance criteria, check these instead of the full table, then list the guesses and the fixing questions in the same format.

**INVEST.** Rate each letter Pass or Fail, with one line why:

| Letter | Question |
|---|---|
| Independent | Can it be built and released without another story? |
| Negotiable | Does it describe a need, leaving room for how to meet it? |
| Valuable | Does it say who gets which benefit? |
| Estimable | Is it clear enough for a team to size it? |
| Small | Does it fit in one iteration? If not, how could it be split? |
| Testable | Could a tester say pass or fail? |

**Acceptance criteria.** Each criterion is testable: a given state, an action, an observable result. Flag any criterion that uses a weak signal above.

**Unhappy paths.** Name the errors, empty states and limits the story does not cover. For each one, give the question the author should answer.

**Who and why.** The story names a specific user group and the benefit. "As a user, I want..." fails the user check.

## Rules for the auditor

- Quote, do not paraphrase.
- One question per weak passage. Make it answerable in a sentence or a number.
- Do not answer the questions yourself and do not rewrite the spec.
- Do not judge the idea. Judge whether the text removes ambiguity.
