# Hold Pickup Reminders: Product Spec

> This is an example. The library, the roles, the numbers and the links are invented to show a finished spec. The links point to example.org.

**Author:** Product manager, member services
**Date:** 2026-11-02
**Status:** In Review
**Reviewers:** Branch operations lead, engineering lead, privacy officer
**Related links:** [Holds research notes](https://example.org/research/holds), [Circulation report](https://example.org/reports/circulation-2026)

---

## 1. Summary

Members of a public library place holds on books. When a hold is ready, the book waits on the pickup shelf for 7 days. Today 31% of ready holds expire because the member does not come in time, so the book goes to the next member late and the first member has to start over. This spec adds reminders that tell members when a hold is ready and again before it expires, so more holds are collected and waiting lists move faster.

- **Appetite:** worth six weeks of one team. If it needs more, we cut scope, not extend time.

## 2. Current Situation

- **What happens today:** when a hold is ready, the library sends one email. There is no reminder before the hold expires. Staff phone members who have no email, when they have time.
- **Pain points:** members miss the single email, mostly because it lands in a promotions folder (research notes, 9 of 14 interviews). Staff spend time reshelving and moving books to the next member.
- **Cost of the problem:** about 1,900 expired holds a month across 6 branches. Each one delays the next member by about 8 days. Staff spend about 20 hours a week on phone calls and reshelving.
- **Evidence:** [circulation report, March to August 2026](https://example.org/reports/circulation-2026), [staff time survey](https://example.org/surveys/staff-time), [member interviews](https://example.org/research/holds).
- **What if we do nothing?** The expiry rate stays near 31%. Waiting lists for popular titles stay long, and the staff time stays the same. Nothing breaks, but the cost continues every month.

## 3. Desired Situation

- **The change in one or two sentences:** members know when a hold is ready and when it will expire, and they collect it in time. Staff call only the members the library cannot reach another way.
- **What's different for the user / the business:** members get their books on the first try. The next member on the list gets the book sooner. Staff spend less time on calls and reshelving.
- **Alternatives considered:**
  - Extend the pickup window to 14 days. Rejected: every member on the waiting list would wait longer.
  - More staff phone calls. Rejected: costs about 20 more hours a week and reaches members during work hours.
  - Do nothing until the new member app next year. Rejected: about 23,000 more expired holds in that time.

## 4. Goals & Success Metrics

- **Primary metric:** share of ready holds that expire uncollected
  - Current: 31% (March to August 2026 average)
  - Target: 15% or lower, three months after launch
  - How it's measured: monthly circulation report, expired holds divided by holds marked ready
- **Guardrail metric:** members who turn off all library messages
  - Current: 0.8% of members a month
  - Limit: no more than 2% a month
  - How it's measured: monthly member settings report
- **Secondary metrics:** staff hours on hold calls, from the staff time survey (today about 20 hours a week).
- **Non-goals:** reminders for overdue loans; changing the 7-day pickup window; changing how members place holds.

## 5. Scope

- **In scope:** a ready message and one expiry reminder, by email and by push message in the member app; a member setting to choose the channel; a daily staff list of members who cannot be reached.
- **Out of scope:** SMS messages; reminders for overdue loans or fines; changing the pickup branch from the reminder; reminders for interlibrary loans.

## 6. Users & Scenarios

- **Who this is for:** library members with at least one active hold. About 9,000 members a month. A secondary user is branch staff who handle the pickup shelf.
- **Primary scenarios:**
  - **S1 (P1):** Given a member with an email address on file, when their hold is marked ready, then they get a message with the title, the branch, and the last pickup day.
  - **S2 (P1):** Given a member whose hold is ready and not collected, when 2 days remain before it expires, then they get one reminder with the same details.
  - **S3 (P1):** Given a member with no email address and no app, when their hold is marked ready, then they appear on that branch's staff call list for the day.
  - **S4 (P2):** Given a member who prefers push messages, when they choose "app only" in their settings, then they get reminders only in the app.
  - **S5 (P3):** Given a member with several holds ready on the same day, when the messages go out, then they get one message that lists all of them.
- **Edge cases and unhappy paths:**
  - **Errors:** the email bounces or the push message fails. The member goes on the staff call list the same day.
  - **Errors:** a hold is collected or cancelled after the reminder is scheduled. The reminder is not sent.
  - **Empty states:** a member has the app but no email address. They get every message in the app.
  - **Empty states:** a member opens the reminders setting before ever placing a hold. They see what reminders they would get and can set the channel.
  - **Limits:** a member has more than 10 holds ready at once. One message lists the first 10 and says how many more are waiting.
  - **Limits:** a hold expires on a day the branch is closed. The last pickup day in the message is the next open day.
  - **Recovery:** a member who missed a hold sees it in their account as "expired", as today, and can place the hold again the usual way.

## 7. Functional Requirements

- **FR-001 (P1):** When a hold is marked ready, the system shall send a ready message within 15 minutes, naming the title, branch and last pickup day.
- **FR-002 (P1):** When 2 days remain before a ready hold expires, the system shall send one expiry reminder, unless the hold was collected or cancelled.
- **FR-003 (P1):** If a member has no email address and no app, then the system shall add them to the branch's staff call list for that day.
- **FR-004 (P1):** If a message cannot be delivered, then the system shall add the member to the branch's staff call list the same day.
- **FR-005 (P1):** If the last pickup day falls on a day the branch is closed, then the system shall give the next open day as the last pickup day.
- **FR-006 (P2):** Where a member has the member app, the system shall let them choose email only, app only, or both. The default is both. A member who has only one channel gets every message on that channel.
- **FR-007 (P2):** While a member has turned off all library messages, the system shall send no reminders and shall not add them to the staff call list.
- **FR-008 (P3):** When several holds for one member become ready on the same day, the system shall send one message that lists up to 10 of them and says how many more there are.

### Roles and permissions

| Role | Can see | Can do | Cannot do |
|---|---|---|---|
| Member | Their own holds and reminder settings | Choose their channel; turn off all library messages | See other members' holds |
| Branch staff | The call list for their own branch | Mark a call as done | See call lists of other branches; change a member's settings |
| Branch operations lead | Call lists for all branches | Mark a call as done in any branch | Change a member's settings |

### Information kept, shown or deleted

| Information | Shown to | Kept for | Deleted when |
|---|---|---|---|
| Reminder channel choice | The member | While the membership is active | The membership ends |
| Record that a reminder was sent | Branch operations lead, as totals only | 90 days | After 90 days |
| Staff call list entry | Staff of that branch | Until 7 days after the hold is collected or expires | 7 days after the hold closes |

## 8. Non-Functional Requirements

- Ready message sent within 15 minutes of the hold being marked ready, for 99 out of 100 holds.
- Messages in English and Spanish, following the member's language setting. Members with no language setting get English.
- The reminders setting meets WCAG 2.2 AA.
- Up to 2,000 messages in the busiest hour (Monday mornings, after weekend returns).
- Message text approved by the privacy officer: titles of borrowed books are personal information. [NEEDS CLARIFICATION: May the book title appear in a push message that shows on a locked phone screen? (owner: privacy officer)]

## 9. Constraints & Dependencies

- **Technical constraints already known:** must work with the current member app and the current library catalog. The app ships a release every 2 weeks.
- **Dependencies:** the communications team sends all library email (contact: communications lead). The app team ships push messages (contact: app product owner).
- **Regulatory / legal / compliance constraints:** the library's privacy policy treats borrowing history as confidential. Members must be able to turn off all messages.

## 10. Assumptions

- Most members read email or app messages at least once a week (member survey, [link](https://example.org/surveys/members)).
- The library has an email address for 88% of active members and an app install for 41% ([member report](https://example.org/reports/members)).
- The 7-day pickup window stays the same during this work.

## 11. Implementation Phases

| Phase | Scope | Target |
|---|---|---|
| Phase 1 | Ready message and expiry reminder by email; staff call list (S1, S2, S3) | Week 4 |
| Phase 2 | Push messages and channel setting (S4) | Week 6 |
| Phase 3 | One combined message for several holds (S5) | After launch, if time allows |

## 12. Risks & Open Questions

- **Risks:** members may feel reminders are too many and turn off all messages. Cost: they also stop getting overdue notices. The guardrail metric watches this.
- **Open questions:** see the marker in section 8.
- **Hard questions:**

  | Question | Answer |
  |---|---|
  | Members already get one email. Why would a second one change anything? | In interviews, 9 of 14 members said they missed the first email; the reminder arrives when the deadline is close. We will know within one month of Phase 1. |
  | Why not extend the pickup window instead? | Every member on the waiting list would wait longer. |
  | Will staff still have to make calls? | Yes, for members the library cannot reach. The target is fewer calls, not none. |

## 13. Stakeholders

- **Decides:** head of member services
- **Reviews:** branch operations lead, engineering lead, privacy officer
- **Kept informed:** communications lead, app product owner, branch managers

## 14. Supporting Material

- [Member interviews about holds](https://example.org/research/holds): 14 interviews, summary and notes
- [Circulation report, March to August 2026](https://example.org/reports/circulation-2026): hold and expiry numbers by branch
- [Staff time survey](https://example.org/surveys/staff-time): hours spent on holds

---

## Decision Log

| Date | Question | Decision | Decided by |
|---|---|---|---|
| 2026-11-04 | How many days before expiry should the reminder go out? | 2 days | Head of member services |
| 2026-11-05 | What happens when a hold expires on a closed day? | The next open day is the last pickup day | Branch operations lead |

## Notes for Engineering

- The author suggested reusing the existing "hold ready" email template for the reminder. Engineering to decide.

## Glossary

- **Hold:** a request to borrow a book that is out on loan or at another branch.
- **Ready hold:** a hold whose book is on the pickup shelf at the member's branch.
