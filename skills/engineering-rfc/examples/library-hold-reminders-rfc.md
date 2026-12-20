# RFC-014: Hold Pickup Reminders

> This is an example. The library, its current system, the roles, the numbers and the links are invented. It answers the example product spec [Hold Pickup Reminders](../../product-spec/examples/library-hold-reminders.md). Links point to example.org.

**Author(s):** Senior engineer, member systems team
**Status:** In Review
**Created:** 2026-11-16
**Reviewers / Approvers:** Reviewers: communications lead, privacy officer, product manager for member services. Approvers: engineering lead, app tech lead.
**Decision:**
**Related product spec:** [Hold Pickup Reminders](../../product-spec/examples/library-hold-reminders.md)

---

## 1. Summary

The product spec asks for reminders that tell library members when a hold is ready and again 2 days before it expires, by email and in the member app, plus a daily call list for staff. Today the library catalog sends one email and nothing else. This RFC compares two ways to build it: a scheduled job that checks the catalog every 5 minutes, and a new service that reacts to messages the catalog sends when a hold changes. It recommends the scheduled job: it covers every requirement, fits the six-week appetite and adds no new system. It costs up to 5 minutes of delay and more read traffic on the catalog. The approvers are asked to choose one option.

## 2. Problem & Context

The catalog knows when a hold is marked ready and sends one email through the communications team's mail service. Nothing in our systems knows that a hold is 2 days from expiry, moves a last pickup day past a closed day, sends a push message, or builds a call list. The catalog is a vendor product; we cannot change its code. The spec sets the size of the problem (about 1,900 expired holds a month) and an appetite of six weeks of one team: see [spec, sections 1 and 2](../../product-spec/examples/library-hold-reminders.md#2-current-situation).

## 3. Goals & Non-Goals

- **Technical goals:** send the ready message and the expiry reminder for every ready hold within the spec's limits; build the staff call list; change no catalog code; use the existing mail service and push gateway.
- **Non-goals:** a general notification platform for other library messages; SMS; any change to hold rules or the pickup window in the catalog.

## 4. Requirements

### 4.1 Functional Requirements
IDs and priorities as in the spec, section 7.
- **FR-001 (P1):** When a hold is marked ready, send a ready message within 15 minutes with title, branch and last pickup day.
- **FR-002 (P1):** When 2 days remain before a ready hold expires, send one expiry reminder, unless it was collected or cancelled. The check runs again just before sending.
- **FR-003 (P1):** If a member has no email address and no app, add them to the branch's call list that day.
- **FR-004 (P1):** If a message cannot be delivered (bounce or push failure), add the member to the branch's call list the same day.
- **FR-005 (P1):** If the last pickup day falls on a closed day, use the next open day, read from the catalog's branch calendar.
- **FR-006 (P2):** Where a member has the app, let them choose email only, app only or both. Default: both. A member with only one channel gets every message on that channel.
- **FR-007 (P2):** While a member has turned off all library messages, send nothing and add them to no call list.
- **FR-008 (P3):** When several holds become ready on one day, send one message listing up to 10 and the count of the rest.

### 4.2 Non-Functional Requirements
From the spec, section 8: ready message within 15 minutes for 99 out of 100 holds; up to 2,000 messages in the busiest hour; English and Spanish, by the member's language setting, and English when there is none; the channel setting meets WCAG 2.2 AA. From the spec, section 7: sent records kept 90 days; call list entries deleted 7 days after the hold closes.

### 4.3 Requirements From Other Teams
| Team | Requirement | Priority | Status |
|---|---|---|---|
| Communications | All email goes through their mail service, at most 5,000 messages an hour | Must | Agreed |
| App | Push goes through their push gateway; the channel setting ships in their release | Must | Agreed |

## 5. Assumptions

- The catalog's read API returns holds by status and date, and the branch calendar, at up to 10 requests a second ([vendor API docs](https://example.org/vendor/catalog-api)). Read in the docs; not load-tested by us.
- The catalog can call a web address when a hold changes status, with no retry ([vendor API docs](https://example.org/vendor/catalog-api#webhooks)). Unverified: nobody here has used it.
- The integration server runs three of our scheduled jobs today and uses under 20% of its CPU ([ops dashboard](https://example.org/ops/integration-server)).
- The mail service accepts 5,000 messages an hour (communications lead, 2026-11-14). Our peak is 2,000.
- The 7-day pickup window stays the same during this work (spec, section 10).

## 6. Current Architecture (As-Is)

Staff mark a hold ready in the catalog. The catalog sends one email through the mail service. There is no reminder, no push message and no call list. The member app saves member settings in custom fields of the catalog's member record, with free fields left ([vendor docs](https://example.org/vendor/catalog-api#members)). Known from the integration code, the vendor docs, and the communications lead, who confirmed the email flow.

## 7. Proposed Solutions

Options ruled out early: the vendor's notification add-on sends email only, so it drops FR-003, FR-004 and FR-006 ([vendor brochure](https://example.org/vendor/notify-addon)). The author and the app tech lead dropped it on 2026-11-12.

### Option 0: Do nothing
- **Requirement coverage:** Meets: none. Partly meets: FR-001 (one email, no last pickup day, no push). Drops: FR-002 to FR-008.
- **Running cost:** about 1,900 expired holds a month and about 20 staff hours a week on calls and reshelving (spec, section 2).

### Option A: Scheduled job on the integration server

**Description:** a job on the existing integration server runs every 5 minutes. It reads new ready holds, holds 2 days from expiry, and holds closed since the last run from the catalog, applies the branch calendar, and checks the member's settings in the catalog. It sends email through the mail service and push through the push gateway, records each send, and adds unreachable members to a call list page in the existing staff portal.

```mermaid
sequenceDiagram
    participant Job as Reminder job, every 5 minutes
    participant Catalog
    participant DB as Integration database
    participant Out as Mail service and push gateway
    Job->>Catalog: read new ready, 2 days from expiry, and closed holds, and the branch calendar
    Job->>DB: skip holds already reminded
    Job->>Out: send message
    Job->>DB: record the send, or add the member to the call list
```

- **Pros:** no new system: it runs where three of our jobs already run. The catalog does not change. A missed run is caught by the next one.
- **Cons:** up to 5 minutes of delay before a message goes out. It reads the catalog every 5 minutes even when nothing changed. It gives no events that other library messages could reuse later.
- **Requirement coverage:** Meets: FR-001 to FR-008, with FR-008 as answered in Q4. Partly meets: none. Drops: none.
- **Effort:** 3 weeks for 2 engineers, plus 1 week of app team work for the channel setting (team estimate from a task breakdown, 2026-11-12; app tech lead).
- **Running cost:** no new license or server. About 2 hours a month of on-call time, based on the three jobs on the same server (ops log, last 6 months). Mail and push fit the current plans (communications lead, app tech lead).
- **Risk:** Low. Each run makes 4 read calls (three hold queries, which return member settings with each hold, and one calendar query), far under the limit of 10 a second, and a failed run is retried 5 minutes later.
- **Reversibility:** Easy. A configuration flag stops the job, and the catalog's own ready email can be turned back on in its admin settings.

### Option B: Event-driven reminder service

**Description:** the catalog calls a new reminder service when a hold changes status. The service puts the hold on a new queue that schedules the ready message now and the expiry reminder for the right day. When a reminder is due, the service checks the hold is still ready, then sends it through the same mail service and push gateway. Each night the service compares holds with the catalog, because the catalog does not retry a failed call. Like Option A, it applies the branch calendar, reads member settings from the catalog, and keeps sent records and the call list in the integration database.

```mermaid
sequenceDiagram
    participant Catalog
    participant Svc as Reminder service, new
    participant Q as Queue, new
    participant Out as Mail service and push gateway
    participant DB as Integration database
    Catalog->>Svc: hold status changed
    Svc->>Q: schedule ready message and expiry reminder
    Q-->>Svc: reminder due
    Svc->>Catalog: check the hold is still ready
    Svc->>Out: send message
    Svc->>DB: record the send, or add the member to the call list
    Svc->>Catalog: nightly: compare holds, catch missed changes
```

- **Pros:** messages go out within seconds of the change. No reads on the catalog when nothing changed.
- **Cons:** a new service and a new queue to run, secure and watch; the team has not run a queue in production. The catalog's call is untested by us and has no retry, so the nightly check job is needed anyway.
- **Requirement coverage:** Meets: FR-002 to FR-008, with FR-008 as answered in Q4. Partly meets: FR-001, because a lost catalog call is caught only by the nightly check, hours late. Drops: none.
- **Effort:** 5 weeks for 2 engineers, plus a 3-day test of the catalog's call and 1 week of app team work (same task breakdown, 2026-11-12).
- **Running cost:** about $150 a month for hosting the service and queue ([price calculator export](https://example.org/costs/option-b)), plus about 6 hours a month of on-call time, based on the app team's similar service (app tech lead).
- **Risk:** Medium. The catalog's call is unverified, and the team has no production experience with a queue.
- **Reversibility:** Hard. Stopping it is quick, but removing the service, the queue and the catalog's call setup is a project of its own.

### Comparison

| Approach | Pros | Cons | Coverage | Effort | Running cost | Risk | Reversibility |
|---|---|---|---|---|---|---|---|
| Option 0: Do nothing | No work | Problem stays | Partly FR-001 | None | ~1,900 expired holds a month, ~20 staff hours a week | No new risk | Easy |
| Option A: Scheduled job | No new system | Up to 5 min delay | All 8 | 6 engineer-weeks + 1 app week | ~2 on-call hours a month | Low | Easy |
| Option B: Event-driven service | Seconds, no idle reads | New service and queue | 7 of 8; FR-001 partly when a call is lost | 10 engineer-weeks + 3-day test + 1 app week | ~$150 + ~6 on-call hours a month | Medium | Hard |

## 8. Recommendation

Option A, the scheduled job. It meets all eight requirements, where Option B only partly meets FR-001, fits the six-week appetite with room to spare, adds no new system, and is easy to undo. The costs we accept: up to 5 minutes of delay, which is still inside the 15-minute limit in FR-001; read calls on the catalog every 5 minutes; and no events for other messages, so a future notification platform would start again from something like Option B. It would be the wrong choice if the catalog's read API loses the date filter or its limit drops in the vendor's next upgrade (see the open question in section 11; until then, a test against the vendor's sandbox runs on every build).

## 9. Detailed Design (Recommended Option)

- **Data model changes:** two tables in the integration database. Sent records: hold, member, kind (ready or expiry), channel, time, result; deleted after 90 days. Call list entries: branch, member, hold, reason, done by, done at; deleted 7 days after the hold closes. The channel choice and the "all messages off" setting stay in the catalog's member record, where the app already saves member settings.
- **API changes / contracts:** no catalog change. The ready message reuses the existing "hold ready" email template with the last pickup day added, as the spec's Notes for Engineering suggest; the expiry reminder gets a new template; both in English and Spanish. The job reads the mail service's bounce report on each run (communications lead); push failures come back from the gateway at send time. One new call list page in the staff portal: branch staff see their branch, the branch operations lead sees all branches and the sent totals per branch (spec, roles and information tables).
- **Detailed sequence diagram:** the expiry reminder by email. Push works the same way through the push gateway, which reports a failure at send time. Members who turned off all messages are skipped before the send and get no call list entry (FR-007).

```mermaid
sequenceDiagram
    participant Job as Reminder job
    participant Catalog
    participant DB as Integration database
    participant Mail as Mail service
    Job->>Catalog: branch calendar, and holds whose last pickup day is in 2 days
    Job->>DB: skip holds already reminded
    Job->>Mail: send expiry reminder
    Job->>Mail: read bounces reported since the last run
    Job->>DB: record the send, and add bounced members to the call list
```

- **Migration path:** one shadow week in which the job records what it would send and sends nothing; we compare that with the catalog's email. Then, branch by branch, turn the catalog's ready email off (a per-branch setting in the catalog's admin, vendor docs) and the job's messages on in the same change.
- **Architecture change:** No. The job runs on the existing integration server, uses the catalog's existing read API, and adds two tables to the existing integration database. No new service, data store, integration pattern or external dependency, so no ADR. Option B would need one.

## 10. Cross-Team Dependencies & Sign-off

| Team | What's needed from them | Status |
|---|---|---|
| Communications | New email template in English and Spanish | In progress |
| App | Channel setting, including what a member sees before their first hold (spec, section 6), and push sending, in the week 6 release | Not started |
| Privacy officer | Approval of all message text | In progress |

## 11. Open Questions
| Question | Owner | Needed by |
|---|---|---|
| [NEEDS CLARIFICATION: Does the 2027 catalog upgrade keep the read API date filter and its limit of 10 requests a second? (owner: catalog vendor contact)] | Catalog vendor contact | 2027-01-15 |

### Questions back to product
| # | Question | Spec section | Owner | Blocks the recommendation? | Status |
|---|---|---|---|---|---|
| Q1 | Are the 2 days in FR-002 calendar days or open days? | 7 | Head of member services | Yes | Answered: calendar days. The product manager adds it to the spec's decision log. |
| Q2 | May the title appear in a push message on a locked screen? (the spec's open marker) | 8 | Privacy officer | No: both options can leave the title out with one template setting | Open |
| Q3 | FR-004 says "the same day". A bounce can be reported after the branch closes. Does it go on the next open day's list? | 7 | Head of member services | No: both options handle either answer | Open |
| Q4 | FR-008 combines holds ready on the same day, but FR-001 sends each ready message within 15 minutes. Which holds are combined? | 7 | Head of member services | No: FR-008 is P3, after launch | Answered on 2026-11-19 by the head of member services: holds found in the same run |

## 12. Risks & Mitigations

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| The job stops and nobody notices | Low | Reminders stop; expiries rise again | Page on-call when no run has finished for 15 minutes |
| A rerun sends a reminder twice | Medium | Members get duplicates and may opt out | One sent record per hold and kind, checked before every send |

## 13. Rollout & Rollback Plan

- **Phase 1:** email ready message, expiry reminder and call list (FR-001 to FR-005, FR-007): shadow week, then one branch, then all 6, by week 4
- **Phase 2:** push and channel setting (FR-006): with the app release in week 6
- **Phase 3:** one message for several holds (FR-008): after launch, if time allows, as in the spec
- **Rollback:** a configuration flag stops the job within 5 minutes, and staff turn the catalog's own ready email back on in its admin settings (tested in the shadow week). Messages already sent stay sent. Sent records and call list entries stay and are deleted on their normal schedule. No catalog data changes, so nothing needs restoring.
- **Work split, first cut:** 1. catalog reader and sent records (FR-001, FR-005), blocked by nothing. 2. email messages (FR-001, FR-002, FR-007), blocked by 1 and the email template. 3. call list page (FR-003, FR-004), blocked by 1. 4. push and channel setting (FR-006), blocked by 2 and the app release. 5. combined message (FR-008), blocked by 2.

## 14. Appendix

- Diagram sources: the Mermaid blocks in this file. Further reading / prior art: [catalog read API](https://example.org/vendor/catalog-api), [the overdue export job on the same server](https://example.org/code/overdue-export).

## Decision Log

| Date | Question | Decision | Decided by |
|---|---|---|---|
| 2026-11-18 | Are the 2 days in FR-002 calendar days or open days? | Calendar days | Head of member services |
| 2026-11-19 | Which holds does FR-008 combine? | Holds found in the same run | Head of member services |
