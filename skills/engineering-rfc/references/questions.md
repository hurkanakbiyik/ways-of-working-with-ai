# Question bank

Questions for each section of the template. Ask one at a time. Each question comes with the line to say about why the reviewers need it. The strong and weak answers show what to accept and what to refuse. The examples come from an invented library feature; they show the shape of an answer, not a stack to use.

## Before any option: the spec

- "Where is the product spec? Paste the path or the link." Why the reviewers need this: every requirement in the RFC must trace back to it.
- (If a must-have part of the spec is weak) "The spec has no testable requirement for <X>. Do you want to go on and record it as a question back to product, or wait for the spec?" Why the reviewers need this: an RFC built on a guess about the spec is decided twice.

## Before any option: the current system

- (With a codebase) "I read <files>. The current flow is <three lines>. Is that right, and is anything missing?" Why the reviewers need this: every option is a change to what exists.
- (Without a codebase) "What does the system do today for this flow, step by step? Which parts does your team own?" Why the reviewers need this: they cannot judge a change without knowing the start.
- "What can we verify, and what are we taking on trust?" Why the reviewers need this: unverified facts go under Assumptions, where they can be challenged.

**Strong:** "The catalog marks holds ready and sends one email through the communications team's mail service. Confirmed in the integration code and with the communications lead."
**Weak:** "It's a standard setup." "Probably a REST API." "You know, the usual stack."

## 1. Summary

- (Write it last.) "Does this paragraph say what we propose, why, and what we ask the approvers to decide, in words a product manager would follow?" Why the reviewers need this: some of them read only this.

## 2. Problem & Context

- "In technical terms, what has to change for the spec's outcome to happen?" Why the reviewers need this: it connects the spec's problem to the system.
- "Why now? What happens if this waits six months?" Why the reviewers need this: it sets the urgency against other work.

**Strong:** "The catalog has no event or schedule for 'two days before expiry'. Nothing in the system knows a hold is about to expire."
**Weak:** "We need a better notification system." (a solution) "Users want reminders." (the spec's words, not the technical problem)

## 3. Goals & Non-Goals

- "What must this design achieve, in terms the reviewers can check?" Why the reviewers need this: options are compared against these goals.
- "What is it explicitly not solving?" Why the reviewers need this: it stops an option from winning on a goal nobody asked for.

**Strong:** "Goal: send reminders without changing the catalog. Non-goal: a general notification platform for other library messages."
**Weak:** "Build it right." "Make it scalable for the future."

## 4. Requirements

- "These are the spec's requirements with their IDs. Does any one need a technical restatement to be testable?" Why the reviewers need this: coverage is traced by ID.
- "Which non-functional numbers apply: latency, throughput, availability, data kept, privacy?" Why the reviewers need this: numbers decide between options.
- "Does any other team need something from this design, or set a rule for it?" Why the reviewers need this: another team's rule can rule out an option.

**Strong:** "FR-001 (P1): unchanged. NFR: 2,000 messages in the busiest hour, from the spec, section 8."
**Weak:** "Same as the spec." (with no IDs) "Must be performant."

## 5. Assumptions

- "What are we taking as given about the current system, the data, other teams or timing?" Why the reviewers need this: a wrong assumption sinks the recommended option.
- "Which of these has nobody verified?" Why the reviewers need this: they know what to check first.

**Strong:** "The catalog's read API allows 10 requests a second (vendor docs, linked). Not load-tested by us."
**Weak:** "None." "It should be fine."

## 6. Current Architecture (As-Is)

- "Which components, data and calls are involved today? Can we draw it in five or six steps?" Why the reviewers need this: a diagram shows what changes and what stays.
- "How do we know: code, logs, docs, or someone who confirmed it?" Why the reviewers need this: a picture from memory is often wrong.

## 7. Proposed Solutions

- "Here are two or three candidates, in two lines each. Which would you keep, change or drop? What would you add?" Why the reviewers need this: they want real alternatives, chosen by the team.
- "Would a reasonable team pick this option? If not, what is the real alternative?" Why the reviewers need this: a straw option makes the comparison worthless.
- "What happens if we build nothing: what does the problem keep costing, and which requirements stay unmet?" Why the reviewers need this: do nothing is the baseline every option must beat.
- "Which spec requirements does this option meet, partly meet or drop?" Why the reviewers need this: an option that drops a P1 requirement changes the spec.
- "What is the effort, who estimated it, and based on what?" Why the reviewers need this: they plan with it.
- "What does it cost each month once live, in money and in people time? Where is that number from?" Why the reviewers need this: the cheapest build can be the most expensive to run.
- "What is the worst case, how likely is it, and why?" Why the reviewers need this: a risk without a reason cannot be weighed.
- "If we choose this and are wrong, what does undoing it take?" Why the reviewers need this: an easy-to-undo option can be chosen with less proof.

**Strong:** "Effort: 3 weeks for 2 engineers, team estimate from a task breakdown on 2026-11-12. Running cost: no new license; about 2 hours a month of on-call time, based on the current integration server."
**Weak:** "Effort: medium." "Running cost: negligible." "Risk: low." "Option B: rewrite the catalog." (nobody would pick it)

## 8. Recommendation

- (Only when the engineer asks) "Do you want me to draft a recommendation from the comparison? You confirm or change it." Why the reviewers need this: it is the engineer's recommendation, not the agent's.
- "What does the recommended option cost us: which trade-offs, which partly met requirements, what running cost?" Why the reviewers need this: a recommendation that admits its costs is the one they trust.
- "What would make it the wrong choice?" Why the reviewers need this: they know what to watch after the decision.

**Strong:** "Option A. It fits the appetite and needs no new service. It accepts up to 5 minutes of delay and more read calls on the catalog."
**Weak:** "Option A, because it is the best." "Option A is simpler." (than what, in what?)

## 9. Detailed Design

- "Which data does the recommended option add, change or delete, and for how long is it kept?" Why the reviewers need this: data is the hardest part to change later.
- "Which interfaces or contracts change, and who calls them?" Why the reviewers need this: contract changes break other teams.
- "How do we move from today to the new state without downtime or lost data?" Why the reviewers need this: the migration is where releases fail.
- "Does this change the architecture: a new service, data store, integration pattern or external dependency? If yes, an ADR is needed." Why the reviewers need this: architecture changes need their own record.

## 10 to 12. Dependencies, Open Questions, Risks

- "Which teams must deliver or sign off something, and what is the status?" Why the reviewers need this: they plan around other teams.
- "What is still open, who owns it, and by when is it needed?" Why the reviewers need this: an open question without an owner stays open.
- "What could go wrong, how likely, how bad, and what reduces it?" Why the reviewers need this: mitigations become work items.

**Weak:** "We will monitor it." "Ask the team." "No risks."

## 13. Rollout & Rollback

- "In which phases does this go live, and what does each phase give users on its own?" Why the reviewers need this: early value lowers the risk.
- "How do we turn it off in production, how long does that take, and what happens to data written meanwhile?" Why the reviewers need this: rollback is a design decision, not an incident decision.
- "What are the chunks for the work split, and which blocks which?" Why the reviewers need this: the next layer starts from this cut.

**Strong:** "Rollback: switch off the reminder job with a configuration flag, within 5 minutes. The single ready email keeps working. Sent records stay, and are deleted after 90 days."
**Weak:** "Revert the deploy." "We can always roll back."
