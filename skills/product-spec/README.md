# Product Spec

A skill that helps product people write a product spec engineers and coding agents can build from without guessing. It interviews you from an idea to a finished spec, audits any spec, PRD or user story you give it, and tells you whether a spec is ready for engineering.

It works at epic level. A spec covers one whole idea, a big piece of work that agents and engineers can deliver from, not one task. It still works on a single user story. For work smaller than an epic (a bug, a small feature or a spike), a full spec may be more than it needs. The interview says so early and lets you choose a short spec or an audit of the story. A skill that splits work into smaller pieces is planned.

It is the product spec layer of the [way of working](../../WAY-OF-WORKING.md): the spec says what and why, and engineering answers with the how in an [engineering RFC](../engineering-rfc/).

## The problem

Talking with product people, I noticed that LLM-generated product content is noisy and sloppy, and it does not help engineers design solutions. Engineers and LLMs both dislike ambiguity. This spec is there to remove it for both.

## What I built

One skill folder with a template, the instructions for the agent, and two references.

| File | What it does |
|------|--------------|
| `SKILL.md` | The instructions: three modes, the rules for weak answers, and the session summary. |
| `template.md` | The product spec template, 14 sections plus a decision log, notes for engineering and a glossary. |
| `references/questions.md` | For each section: what to ask, why an engineer needs it, and what a strong and a weak answer look like. |
| `references/audit.md` | The audit rubric: must-have areas, Clear, Partial and Missing, the report format, the user story check and the ready check. |
| `examples/library-hold-reminders.md` | A finished spec for an invented library feature. It passes the skill's own ready check and keeps one open `[NEEDS CLARIFICATION]` outside the must-have sections. |

### Three modes

- **Interview.** From an idea to a finished spec. The agent asks one question at a time, in plain words, and says in one line why an engineer needs the answer. It writes the spec file after every answer, so you can stop at any time without losing work.
- **Audit.** Give it any spec, PRD, ticket or user story, in any format. It marks each area Clear, Partial or Missing, quotes each weak passage with the exact question that would fix it, and lists what an engineer or an agent would have to guess. For a single user story it runs the INVEST check, checks that the acceptance criteria are testable, and looks for unhappy paths. Then it offers to go through the open questions with you.
- **Ready check.** "Ready for engineering" only when every must-have area is Clear and no `[NEEDS CLARIFICATION]` is left in a must-have section. The agent never sets the status to Approved. That decision is yours.

### The rules it enforces

The agent asks, the person decides. In practice:

- It never fills a gap with its own guess. What you cannot answer becomes `[NEEDS CLARIFICATION: question (owner: name)]`.
- It refuses weak answers, says why, and asks again in a sharper form. Weak answers include adjectives without numbers ("fast", "easy", "scalable"), "users" without a named group, a metric without baseline, target, date and measurement, a requirement nobody can test, evidence without a link, a solution where the problem belongs, only the happy path, and "TBD".
- "I do not know yet" is allowed and recorded. A vague answer does not pass as an answer. After two attempts on one question, the agent records the gap and moves on.
- Technical ideas go to a "Notes for Engineering" list, not into the requirements.
- Every session ends with a short summary: what is finished, what is open, and who owns each open question.

### What the template adds

The template keeps the original 14 sections and their wording. It adds:

1. Edge cases and unhappy paths in "Users & Scenarios", and the "If ... then", "While" and "Where" requirement patterns next to "When".
2. A priority (P1, P2, P3) on every scenario and requirement. Each P1 scenario is valuable and testable on its own.
3. An appetite: how much time this is worth to the business, stated before any estimate.
4. Roles and information in business words: who can see or do what, and what is kept, shown or deleted.
5. "What if we do nothing?", the alternatives considered, and the hardest questions a skeptic would ask, with answers.
6. A guardrail metric: what must not get worse.
7. A decision log: each resolved clarification, with who decided and when.

## How to use it

### Requirements

- Claude Code, or a Claude plan with skills turned on in the desktop or web app.

### Install in Claude Code with one command

In your shell:

```sh
claude plugin install product-spec --marketplace hurkanakbiyik/ways-of-working-with-ai
```

This adds this repository as a plugin marketplace and installs the skill as a plugin. The command comes from [Add a marketplace and install in one command](https://code.claude.com/docs/en/plugins/install.md#add-a-marketplace-and-install-in-one-command). As a plugin skill, its command is `/product-spec:product-spec`.

To uninstall:

```sh
claude plugin uninstall product-spec@ways-of-working-with-ai
```

### Install in Claude Code by copying the folder

Clone the repository, then copy the folder into your personal skills folder. Personal skills work in all your projects on this machine:

```sh
mkdir -p ~/.claude/skills
cp -R ways-of-working-with-ai/skills/product-spec ~/.claude/skills/
```

To use it in one project only, and share it with your team, copy it to `.claude/skills/product-spec/` in that project and commit it. See [Where skills live](https://code.claude.com/docs/en/skills.md#where-skills-live). The command is `/product-spec`. To uninstall, delete the folder.

### Install in the Claude desktop or web app

These steps come from [Use skills in Claude](https://support.claude.com/en/articles/12512180-use-skills-in-claude) and [How to create custom skills](https://support.claude.com/en/articles/12512198-creating-custom-skills).

1. Turn on code execution. On Free, Pro, Max and Ultra plans, go to **Settings > Capabilities** and make sure **Code execution and file creation** is on. In the updated Settings layout it is called **Create and edit files**. On Team and Enterprise plans, an owner goes to **Organization settings > Plugins & skills**, clicks the **Policy** tab, and makes sure **Cloud code execution and file creation** and **Skills** are both on.
2. Zip the skill folder. The folder name must match the skill name, `product-spec`, and the zip must hold that folder as its root, not the files directly. This command does both:

   ```sh
   cd ways-of-working-with-ai/skills
   zip -r product-spec.zip product-spec
   ```

3. Click **Plugins** in the sidebar, or go to [claude.ai/plugins](https://claude.ai/plugins). Click **Add**, then select **Upload plugin**. Upload the zip file. The skill appears under **Your plugins**.
4. If you still see **Customize** in your sidebar, go to **Customize > Skills** instead, click the **+** button, click **+ Create skill**, then select **Upload a skill**.

The skill's frontmatter uses only `name` and `description`, which uploads accept. The name is under the 64-character limit and the description under the 1,024-character limit.

### Use it

You do not need a command. Say what you want, and the agent loads the skill:

- "I have an idea for a feature. Help me write a spec."
- "Review this PRD and tell me what is missing before engineering can start."
- "Is `product-spec-hold-reminders.md` ready for engineering?"
- "Check this user story: As a user, I want better notifications."

To call it directly, type `/product-spec` (or `/product-spec:product-spec` when installed as a plugin).

## What I learned

The skill was tested in a temporary project with `claude -p`, Claude Code's non-interactive mode.

- **The audit is specific.** On a deliberately weak 20-line PRD, it rated none of the 11 must-have areas Clear, quoted 10 weak passages with a question for each, and listed 14 things an engineer would have to guess, such as whether the named technologies were required or only suggested.
- **The first interview guessed.** It filled the Author field with the account name on the machine instead of asking. That is the kind of guess the skill is meant to stop. The skill now asks for the author's name or role, and the next run did.
- **The ready check found gaps in the example.** It found five, including a retention period stated two different ways and a role that could do something no requirement described. After the fixes, the example passed. The last run still listed four small questions that do not block. An audit always finds something; the ready check only blocks on the must-have sections.

## Credits

- [GitHub Spec Kit](https://github.com/github/spec-kit) (MIT License): the `[NEEDS CLARIFICATION]` marker, numbered requirements, and prioritized scenarios.
- [EARS, the Easy Approach to Requirements Syntax](https://alistairmavin.com/ears/), by Alistair Mavin and colleagues: the "When", "If ... then", "While" and "Where" requirement patterns.
- [Shape Up](https://basecamp.com/shapeup/1.2-chapter-03), by Ryan Singer at Basecamp: the appetite.
- [Amazon's PR/FAQ](https://www.aboutamazon.com/news/workplace/an-insider-look-at-amazons-culture-and-processes): the hard questions a skeptic would ask.
- [INVEST in Good Stories, and SMART Tasks](https://xp123.com/articles/invest-in-good-stories-and-smart-tasks/), by Bill Wake: the user story check.
