# Question bank

Questions for each section of the template. Ask one at a time, in plain words. Each question comes with the line to say about why an engineer needs it. The strong and weak answers show what to accept and what to refuse.

## 1. Summary

- "How much time is this worth to the business, before anyone estimates it? For example: six weeks of one team." Why an engineer needs this: it decides how big a solution they should design.
- (Write the summary last.) "Does this paragraph say what we are building and why, in words a new colleague would understand?" Why an engineer needs this: it is the first thing they read.

**Strong:** "Worth one team for six weeks. If it needs more, we cut scope, not extend time."
**Weak:** "As soon as possible." "However long it takes." "About two sprints, I think" (an estimate, not an appetite).

## 2. Current Situation

- "What do people do today, step by step, without this?" Why an engineer needs this: they must know what they are replacing or changing.
- "Who has the problem, and how often?" Why an engineer needs this: frequency decides how much the solution must handle.
- "What does it cost? Money, hours, complaints, lost customers." Why an engineer needs this: it tells them which trade-offs are worth making.
- "Where is the evidence? A report, a ticket search, research notes. Paste the link." Why an engineer needs this: they can check the size of the problem themselves.
- "What happens in six to twelve months if we never build this?" Why an engineer needs this: it shows how urgent the work is compared with other work.

**Strong:** "31% of holds expire before pickup (circulation report, March to August, linked). Each expired hold delays the next reader by about 8 days."
**Weak:** "Users are frustrated." "Everyone knows this is a problem." "Data shows people want this" with no link.

## 3. Desired Situation

- "When this works, what is different for the user? Describe their day, not the screen." Why an engineer needs this: they design toward an outcome, not a picture.
- "What else could reach the same result? A process change, a manual fix, buying something, a smaller version. Why not those?" Why an engineer needs this: it stops them proposing an option you already rejected.

**Strong:** "Members collect their holds before they expire, without staff calling them. We considered staff phone calls; they cost 20 hours a week."
**Weak:** "A new reminders page with a bell icon." (a solution) "Better experience." (no outcome)

## 4. Goals & Success Metrics

- "Which one number must move for this to count as a success?" Why an engineer needs this: it decides what they measure and log.
- "What is that number today?" Why an engineer needs this: without a baseline nobody can prove a change.
- "What should it be, and by when?" Why an engineer needs this: the target sets how far the solution must go.
- "Where do we read it, and who reads it?" Why an engineer needs this: they may need to build the measurement.
- "What must not get worse while this number moves? What is the worst value you accept?" Why an engineer needs this: it stops them hitting the goal by breaking something else.
- "What is this explicitly not trying to fix?" Why an engineer needs this: it keeps the scope from growing during the build.

**Strong:** "Expired holds: from 31% to 15% within three months of launch, read from the monthly circulation report. Guardrail: opt-outs from all library messages stay under 2% a month."
**Weak:** "Increase engagement." "Improve satisfaction." "Reduce expired holds significantly."

## 5. Scope

- "List what is in the first release, item by item." Why an engineer needs this: they plan the work from this list.
- "List what people might expect that is not in it." Why an engineer needs this: an item that is not written down gets built by someone who assumed it.

**Strong:** "In: email and push reminders for ready holds. Out: SMS, reminders for overdue loans, changing the pickup branch."
**Weak:** "Everything related to holds." "MVP features." "Out of scope: anything not needed."

## 6. Users & Scenarios

- "Who exactly is this for? Name the group and how you would recognize them." Why an engineer needs this: different groups need different rules.
- "Tell me the most important situation as a short story: who, what happens, what they see." Why an engineer needs this: each story becomes a test.
- "Is that a must for the first release (P1), a should (P2) or a nice to have (P3)?" Why an engineer needs this: priorities decide what gets cut when time runs out.
- "If we shipped only that P1 story, would someone get value from it?" Why an engineer needs this: each P1 story must work and be tested on its own.
- "What happens when it goes wrong? The action fails, the information is wrong, nothing is there yet, a limit is hit." Why an engineer needs this: they will meet these cases on day one, and someone has to decide them.
- "How does the user find out something went wrong, and what can they do next?" Why an engineer needs this: recovery is part of the design.

**Strong:** "S1 (P1): Given a member with a hold that became ready today, when the library marks it ready, then they get a message with the title, branch and last pickup day." Edge case: "If the member has no email and no app, the message goes to staff for a phone call."
**Weak:** "Users get notified." "As a user, I want reminders so that I am reminded." Only happy paths.

## 7. Functional Requirements

- "When <something happens>, what must the system do?" Why an engineer needs this: each answer becomes one numbered, testable requirement.
- "If <something goes wrong>, what must the system do?" Why an engineer needs this: error handling is decided here, not on call.
- "While <a state lasts>, what must hold true?" Why an engineer needs this: it defines behavior that must not break during that state.
- "Is any part only for some plans, regions or settings? Where it is included, what must happen?" Why an engineer needs this: optional parts change the design.
- "How would a tester know this requirement is met?" Why an engineer needs this: a requirement that cannot be tested cannot be finished.
- "Who can see this, who can change it, and who cannot?" Why an engineer needs this: access rules are hard to add later.
- "What information do we keep, who sees it, and when do we delete it?" Why an engineer needs this: it decides what they store and for how long.

**Strong:** "FR-003 (P1): If a reminder cannot be delivered, then the system shall add the member to the staff call list for that branch the same day."
**Weak:** "The system should handle notifications properly." "Use a message queue for reminders." (a solution) "Admins can manage everything."

## 8. Non-Functional Requirements

- "How quickly must it happen? Give a number." Why an engineer needs this: speed targets change the design.
- "How many people at once, at the busiest time?" Why an engineer needs this: load decides cost and structure.
- "Which accessibility, language and privacy rules apply?" Why an engineer needs this: they are expensive to add after launch.

**Strong:** "Reminder sent within 15 minutes of the hold becoming ready. Messages in English and Spanish. Meets WCAG 2.2 AA."
**Weak:** "Fast and reliable." "Scalable." "Accessible."

## 9. Constraints & Dependencies

- "What can this not change? Existing systems, contracts, devices." Why an engineer needs this: they design inside these limits.
- "Which other teams or projects does this rely on, and who is the contact?" Why an engineer needs this: they must plan around others' timelines.
- "Which laws, policies or contracts apply?" Why an engineer needs this: compliance rules can rule out whole designs.

**Strong:** "Must work with the current member app. Message sending depends on the communications team (contact: their lead)."
**Weak:** "Nothing special." "The usual."

## 10. Assumptions

- "What are you taking for granted about users, data or timing?" Why an engineer needs this: a hidden assumption becomes a bug when it is wrong.

**Strong:** "Most members check email at least weekly. We have an email address for 88% of members (member report, linked)."
**Weak:** "None." "Users will figure it out."

## 11. Implementation Phases

- "If this ships in stages, what does each stage give users on its own?" Why an engineer needs this: they can release early without throwaway work.

**Strong:** "Phase 1: email reminders. Phase 2: push reminders. Each one lowers expired holds by itself."
**Weak:** "Phase 1: backend. Phase 2: frontend." (slices, not value)

## 12. Risks & Open Questions

- "What could go wrong, and what would it cost?" Why an engineer needs this: they can design to reduce the worst risks.
- "What is still undecided?" Why an engineer needs this: they know where to expect changes.
- "What is the hardest question a skeptic would ask about this? What is your answer?" Why an engineer needs this: a weak answer here often means the problem is not understood yet.

**Strong:** "Q: Why not just extend the pickup window? A: It makes the next reader wait longer; the waiting list grows."
**Weak:** "No risks." "We will handle issues as they come."

## 13. Stakeholders

- "Who makes the final decision on this spec?" Why an engineer needs this: they know whose answer counts when opinions differ.
- "Who reviews it, and who only needs to be informed?" Why an engineer needs this: they know whom to ask.

**Strong:** "Decides: head of member services. Reviews: branch operations lead, engineering lead."
**Weak:** "The team." "Management."

## 14. Supporting Material

- "Which research, mockups or data should an engineer open? Paste the links." Why an engineer needs this: they can check details without asking.

**Strong:** a list of links with one line each.
**Weak:** pasted screenshots with no source, "see the shared drive".
