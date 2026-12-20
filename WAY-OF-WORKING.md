# The way of working

How an idea becomes a release. Each layer has one job. A team approves every move to the next layer.

<img src="assets/way-of-working.svg" width="420" alt="An idea is a feature request, a bug, a question or a spike. An epic-sized idea goes to Product spec (available now), which goes back and forth with Engineering solutions (available now) until product and engineering agree. An architecture change in a solution leads to an ADR (coming soon). The agreed solution goes to Work split (coming soon). A design change found in the work split goes back to a new RFC. The work split and an ADR both send new items back to the start. An idea smaller than an epic skips straight to the work split. Then a step marked with a question mark (coming soon), then Deployment. A team approves every move to the next layer.">

## The layers

### 1. Idea

The start. An idea can be a feature request, a bug, a question or a spike, which is an investigation ticket. A team decides how big it is and where it goes next.

### 2. Product spec

Available now: [Product Spec skill](skills/product-spec/). For epic-sized work, the product team writes one spec that covers the whole idea: what to build and why, never how. The skill interviews the author, refuses vague answers, and marks every open question with an owner, so engineers and agents do not have to guess.

### 3. Engineering solutions

Available now: [Engineering RFC skill](skills/engineering-rfc/). Engineers answer the spec with an RFC of at least two candidate solutions, which can differ in technology, design or architecture, and the spec and the RFC go back and forth until product and engineering agree. The agent drafts the RFC with the engineer, refuses vague answers and invented numbers, and leaves the sign-off to the named approvers.

### ADR, a side step

Coming soon. When an RFC needs a change at architecture level, the team writes an architecture decision record (ADR). It is a side step of the RFC, not a layer every piece of work passes.

### 4. Work split

Coming soon. The agreed solution is split into chunks. Some chunks ship on their own in smaller pieces, and some block others. While splitting, the team can find that the design must change; that goes back to a new RFC.

### 5. ?

Coming soon. The steps between the work split and release. They are not described here yet.

### 6. Deployment

The release.

## What comes back

The work split and an ADR can both turn up new work: a feature request, a bug, a question or a spike. Each one goes back to the start as a new idea.

## Work smaller than an epic

A bug, a small feature, a question or a spike can be smaller than an epic. Then it skips the spec and the RFC and goes straight to the work split. A skill for that split is planned.

## The rule

The agent asks, the team decides. No layer moves to the next one without a team's approval.
