# RFC-[NNN]: [Title]

> **Audience note:** this doc goes to both engineering and product. Keep the Summary, Problem, and Recommendation sections readable without a technical background. Detailed Design can go as deep as it needs to. Where you're not sure, write `[NEEDS CLARIFICATION: your question (owner: name)]` instead of guessing. Every number (effort, running cost, performance, scale) says where it comes from.

**Author(s):**
**Status:** Draft / In Review / Accepted / Rejected / Superseded
**Created:**
**Reviewers / Approvers:**
**Decision:** [filled in by the approvers after review: accepted option + date]
**Related product spec:** [link]

---

## 1. Summary

One paragraph. What's being proposed, and why. A reviewer who reads only this should understand the shape of the decision being asked of them.

## 2. Problem & Context

Restate the problem from the product spec in technical terms. Why does it need solving now? Link back to the product spec rather than repeating its evidence section here.

## 3. Goals & Non-Goals

- **Technical goals:** what this design has to achieve
- **Non-goals:** what it's explicitly not trying to solve. Keeps the comparison in section 7 honest.

## 4. Requirements

### 4.1 Functional Requirements
Carried over from the product spec, restated where the technical framing sharpens them. Keep the spec's IDs and priorities, so each option's coverage in section 7 can be traced back to the spec.

- **FR-001 (P1):** When [trigger], the system shall [response].
- **FR-002:**

### 4.2 Non-Functional Requirements
Performance, security, compliance, scale, availability. Numbers, not adjectives.

### 4.3 Requirements From Other Teams
| Team | Requirement | Priority | Status |
|---|---|---|---|
| | | Must / Should | Agreed / Pending |

## 5. Assumptions

What's being taken as given about existing systems, data, or timing. State it so it can be challenged.

## 6. Current Architecture (As-Is)

Brief description, plus a diagram if the current flow matters to understanding the problem. Say how you know: code read, logs, docs, or a person who confirmed it.

```mermaid
sequenceDiagram
    participant Client
    participant ServiceA
    participant ServiceB
    Client->>ServiceA: request
    ServiceA->>ServiceB: current flow
    ServiceB-->>ServiceA: response
    ServiceA-->>Client: response
```

*Diagram source (if drawio): [link to editable .drawio file]*

## 7. Proposed Solutions

Describe each candidate independently before comparing them. Add or remove options as needed: two is a minimum, not a target. "Do nothing" does not count toward the two. An option nobody would pick does not count either. Option 0 is the baseline every other option is compared against.

### Option 0: Do nothing

**Requirement coverage:** Meets: [FR IDs] Partly meets: [FR IDs] Drops: [FR IDs]
**Running cost:** [what the problem keeps costing each month if nothing is built, with its basis]

### Option A: [Name]

**Description:**

**Diagram:**

```mermaid
sequenceDiagram
    participant Client
    participant NewService
    Client->>NewService: proposed flow
    NewService-->>Client: response
```

*Or, for a more complex architecture: ![Option A architecture](path/to/exported-diagram.svg), [editable source](link-to-drawio)*

**Pros:**
-

**Cons:**
-

**Requirement coverage:** Meets: [FR IDs] Partly meets: [FR IDs, and what is missing] Drops: [FR IDs]
**Effort:** [rough estimate, and who estimated it or what it is based on]
**Running cost:** [money and people time per month once live, with its basis]
**Risk:** Low / Medium / High, and why
**Reversibility:** Easy / Hard to undo later, and what undoing it would take

### Option B: [Name]

**Description:**

**Diagram:**

**Pros:**
-

**Cons:**
-

**Requirement coverage:**
**Effort:**
**Running cost:**
**Risk:**
**Reversibility:**

### Option C: [Name] *(add more as needed)*

---

### Comparison

| Approach | Pros | Cons | Coverage | Effort | Running cost | Risk | Reversibility |
|---|---|---|---|---|---|---|---|
| Option 0: Do nothing | | | | | | | |
| Option A | | | | | | | |
| Option B | | | | | | | |
| Option C | | | | | | | |

## 8. Recommendation

Which option, and why. Name the trade-offs being accepted, not just the ones avoided. A reviewer trusts a recommendation more when it admits what it costs.

## 9. Detailed Design (Recommended Option)

- **Data model changes:**
- **API changes / contracts:**
- **Detailed sequence diagram:**

```mermaid
sequenceDiagram
    participant Client
    participant API
    participant DB
    Client->>API: detailed request
    API->>DB: query/write
    DB-->>API: result
    API-->>Client: response
```

- **Migration path:**
- **Architecture change:** does this option change the architecture (a new service, data store, integration pattern or external dependency)? Yes / No, and why. If yes, the team writes an architecture decision record (ADR).

## 10. Cross-Team Dependencies & Sign-off

| Team | What's needed from them | Status |
|---|---|---|
| | | Not started / In progress / Signed off |

## 11. Open Questions

Things that need an answer before or during build. Give each one an owner so it doesn't sit unresolved.

| Question | Owner | Needed by |
|---|---|---|
| | | |

### Questions back to product

Gaps, conflicts or missing answers found in the product spec. Product answers them in the spec; the RFC never answers them for product. The spec and the RFC go back and forth until both agree.

| # | Question | Spec section | Owner | Blocks the recommendation? (Yes / No) | Status (Open / Answered in the spec) |
|---|---|---|---|---|---|

## 12. Risks & Mitigations

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| | | | |

## 13. Rollout & Rollback Plan

- **Phase 1:** [scope]: [timeline]
- **Phase 2:** [scope]: [timeline]
- **Rollback:** how to revert if this goes wrong in production
- **Work split, first cut:** the chunks this work breaks into. For each chunk: the FR IDs it covers and what blocks it. The work split refines it.

## 14. Appendix

- Diagram sources: [links to .drawio files, Mermaid Live Editor links if useful for editing]
- Further reading / prior art:

## Decision Log

Every resolved `[NEEDS CLARIFICATION]`: the answer, who decided and when. The final Decision at the top belongs to the approvers.

| Date | Question | Decision | Decided by |
|---|---|---|---|
