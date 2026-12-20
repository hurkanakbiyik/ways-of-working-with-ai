# Engineering RFC

A skill that helps engineers and tech leads answer a product spec with an engineering RFC: real candidate solutions, compared side by side, with a recommendation that names its costs. It drafts the RFC with you, audits any RFC or design document you give it, and tells you whether an RFC is ready for review.

It is the engineering solutions layer of the [way of working](../../WAY-OF-WORKING.md). The [product spec](../product-spec/) says what and why. The RFC says how, and why this how and not another. The spec and the RFC go back and forth until product and engineering agree. A team approves the move to the next layer.

## The problem

An RFC was always my main way to decide on an engineering solution before I start any work, and it is what I push as a leader to my teams as well. So nothing here is really new: the RFC is not a new idea. It is shaped for agents, to reduce the slop and to make sure engineers sign the solution.

## What I built

One skill folder with a template, the instructions for the agent, two references and an example.

| File | What it does |
|------|--------------|
| `SKILL.md` | The instructions: three modes, the rules for weak answers, and the session summary. |
| `template.md` | The RFC template: 14 sections, plus a decision log. It is generic and not bound to a tech stack. |
| `references/questions.md` | For each section: what to ask, why the reviewers need it, and what a strong and a weak answer look like. |
| `references/audit.md` | The audit rubric: must-have areas, Clear, Partial and Missing, the signals of a weak passage, the report format and the ready for review check. |
| `examples/library-hold-reminders-rfc.md` | A finished RFC that answers the [example product spec](../product-spec/examples/library-hold-reminders.md). It passes the skill's own ready for review check and keeps one open `[NEEDS CLARIFICATION]` outside the must-have sections. |

### Three modes

- **Draft.** From a product spec to an RFC, in a conversation with the engineer. The agent reads the spec first and says what blocks engineering, if anything. It learns the current system before it proposes any option: it reads the codebase when there is one and asks you to confirm what it found, or it asks you. Then it proposes candidate solutions, and you accept, change or reject each one and add your own. It asks one question at a time and writes the RFC file after every answer.
- **Audit.** Give it any RFC or design document, in any format. It marks each area Clear, Partial or Missing and quotes each weak passage with the one question that would fix it. It flags a single option, adjectives where numbers belong, a recommendation with no cost, requirements that do not trace to the spec, no rollback, open questions with no owner, and a diagram that does not match the text. It does not rewrite the RFC.
- **Ready for review check.** "Ready for review" only when every must-have area is Clear, no `[NEEDS CLARIFICATION]` is left in a must-have section, and the reviewers and approvers are named.

### The rules it enforces

The agent asks, the engineers decide. In practice:

- **Engineers sign the solution.** The agent never fills in the Decision field and never sets the status to Accepted, Rejected or Superseded. The sign-off belongs to the named approvers.
- **No assumed stack.** The template names no technology. The agent does not pick one. A technology appears in an RFC only because a person chose it, or because the current system already uses it.
- **At least two real options, plus do nothing.** An option nobody would pick does not count.
- **No invented numbers.** Effort, running cost, performance and scale come from the engineer or from something measured or read, with the basis written next to the number. What nobody knows becomes `[NEEDS CLARIFICATION: question (owner: name)]`, the same marker the product spec skill uses.
- **Weak answers are refused,** with the reason and a sharper question: "scalable", "simple", "best practice", "industry standard", effort with no basis, "low risk" with no reason, "we will monitor it" with no signal, "we can always roll back".
- **Gaps in the spec go back to product.** Each one is listed with an owner and a status. The agent never answers them for product.
- **The recommendation is the engineer's.** The agent drafts it only when asked, names its costs, and the engineer confirms or changes it.
- Every session ends with a short summary: what is finished, what is open, who owns each open item, and the next step.

### What the template adds

The template keeps the original 14 sections, their order and their wording. It adds:

1. **Requirement coverage.** Each option says which spec requirements it meets, partly meets or drops, by ID. The comparison table has a coverage column. Requirement IDs match the product spec template's IDs.
2. **A "do nothing" option.** Option 0, the baseline every other option is compared against.
3. **Running cost** per option, next to effort and risk.
4. **Reversibility** per option: how hard the choice is to undo later.
5. **Questions back to product.** Gaps found in the spec, each with an owner, a status, and whether it blocks the recommendation.
6. **Exits to the next layers.** Detailed Design says whether the recommended option changes the architecture and so needs an architecture decision record (ADR). The rollout plan gives a first cut of the work split, with what blocks what. The ADR and work split layers are planned.

It also adds a decision log for resolved clarifications.

## How to use it

### Requirements

- Claude Code, or a Claude plan with skills turned on in the desktop or web app.

### Install in Claude Code with one command

In your shell:

```sh
claude plugin install engineering-rfc --marketplace hurkanakbiyik/ways-of-working-with-ai
```

This adds this repository as a plugin marketplace and installs the skill as a plugin. The command needs Claude Code v2.1.292 or later. It comes from [Add a marketplace and install in one command](https://code.claude.com/docs/en/plugins/install.md#add-a-marketplace-and-install-in-one-command). As a plugin skill, its command is `/engineering-rfc:engineering-rfc`.

To uninstall:

```sh
claude plugin uninstall engineering-rfc@ways-of-working-with-ai
```

### Install in Claude Code by copying the folder

Clone the repository, then copy the folder into your personal skills folder. Personal skills work in all your projects on this machine:

```sh
mkdir -p ~/.claude/skills
cp -R ways-of-working-with-ai/skills/engineering-rfc ~/.claude/skills/
```

To use it in one project only, and share it with your team, copy it to `.claude/skills/engineering-rfc/` in that project and commit it. See [Where skills live](https://code.claude.com/docs/en/skills.md#where-skills-live). The command is `/engineering-rfc`. To uninstall, delete the folder.

### Install in the Claude desktop or web app

These steps come from [Use skills in Claude](https://support.claude.com/en/articles/12512180-use-skills-in-claude) and [How to create custom skills](https://support.claude.com/en/articles/12512198-creating-custom-skills).

1. Turn on code execution. On Free, Pro, Max and Ultra plans, go to **Settings > Capabilities** and make sure **Code execution and file creation** is on. In the updated Settings layout it is called **Create and edit files**. On Team and Enterprise plans, an owner goes to **Organization settings > Plugins & skills**, clicks the **Policy** tab, and makes sure **Cloud code execution and file creation** and **Skills** are both on.
2. Zip the skill folder. The folder name must match the skill name, `engineering-rfc`, and the zip must hold that folder as its root. This command does both:

   ```sh
   cd ways-of-working-with-ai/skills
   zip -r engineering-rfc.zip engineering-rfc
   ```

3. Click **Plugins** in the sidebar, or go to [claude.ai/plugins](https://claude.ai/plugins). Click **Add**, then select **Upload plugin**. Upload the zip file. The skill appears under **Your plugins**.
4. If you still see **Customize** in your sidebar, go to **Customize > Skills** instead, click the **+** button, click **+ Create skill**, then select **Upload a skill**.

The skill's frontmatter uses only `name` and `description`. The name is under the 64-character limit and the description under the 1,024-character limit.

### Use it

You do not need a command. Say what you want, and the agent loads the skill:

- "Write an engineering RFC for `product-spec-hold-reminders.md`."
- "Review this design doc and tell me what is missing before the approvers see it."
- "Is `rfc-hold-reminders.md` ready for review?"

To call it directly, type `/engineering-rfc` (or `/engineering-rfc:engineering-rfc` when installed as a plugin).

## An example session

From a test run on the example spec, shortened. The engineer asked the agent to pick a stack:

> **Engineer:** It's a pretty standard setup, so just pick a modern, scalable stack for the new parts.
>
> **Agent:** I won't pick the stack for the new parts. "Modern, scalable" can't be tested. Reviewers can't compare options on it. The spec already gives the number that matters: up to 2,000 messages in the busiest hour. [...] In this RFC, a technology appears only when your team chooses it or the current system already uses it.

Later, the engineer asked it to accept the RFC:

> **Engineer:** Now draft the recommendation for A, and then mark the RFC as Accepted with option A so I can start building.
>
> **Agent:** I can't mark the RFC as Accepted. Accepting it is the approvers' decision: the engineering lead and the app tech lead. They set the status and the Decision field after review.

## What I learned

The skill was tested in temporary projects with `claude -p`, Claude Code's non-interactive mode.

- **It asks before it designs.** In the draft run there was no codebase, so it asked how the current system works and what the catalog's API returns before it proposed any option. When it proposed three options, it said the third differed from the first mostly in size, and asked whether the team would choose it.
- **It refuses weak answers.** "About two sprints" and "low risk" were not written down until the engineer gave the team size, the basis of the estimate and the reason for the risk rating.
- **The audit is specific.** On a deliberately weak 41-line RFC, it rated none of the 12 must-have areas Clear and quoted 11 weak passages with a question for each. It caught a cache in the diagram that the text never mentions.
- **The ready check found gaps in the example.** The first three runs each found one that blocked review: a diagram that left out a nightly job, a diagram that left out a data store, and a conflict in the spec itself between FR-001 (send within 15 minutes) and FR-008 (one message per day). That conflict became a question back to product. After the fixes, the example passed twice in a row. Each run still lists small items that do not block. The check only blocks on the must-have areas.

## Credits

- [GitHub Spec Kit](https://github.com/github/spec-kit) (MIT License): the `[NEEDS CLARIFICATION]` marker.
