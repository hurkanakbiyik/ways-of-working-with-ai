# Ways of Working with AI

Tools, setups and notes for working with AI coding agents, kept in one repository.

**The agent asks. I decide.**

## About

I am an engineer who has been building with LLMs for more than two years. This repository is where I keep what lets me run several agents at once and still make every decision that matters myself.

The setup is opinionated. It is built on Claude Code, Orca and macOS, because those are the tools I use every day. You do not need the same stack. Copy any entry and adapt it to your own tools and style.

## Start here

**[Full setup](SETUP.md)** is the place to start. It has one prompt you paste into your coding agent. The agent checks the requirements, goes through every entry, explains what each one changes, and asks you before every install or settings change. You can skip any entry.

## The rule behind all of it

Agents are fast. They also make many decisions on your behalf, and most of them you never see.

Everything here serves one rule: **the agent asks, and I decide.** That means tools that bring the agent's questions to me, habits that keep me up to date with what was built, and setups that make it hard for a decision to slip past without me.

## The way of working

How an idea becomes a release, one layer at a time. An idea can be a feature request, a bug, a question or a spike. Epic-sized work gets a product spec, an engineering RFC, and a work split into chunks; smaller work goes straight to the split. The product spec and the engineering RFC are available now. A team approves every move to the next layer. See [The way of working](WAY-OF-WORKING.md) for what each layer does.

<img src="assets/way-of-working.svg" width="420" alt="An idea is a feature request, a bug, a question or a spike. An epic-sized idea goes to Product spec (available now), which goes back and forth with Engineering solutions (available now) until product and engineering agree. An architecture change in a solution leads to an ADR (coming soon). The agreed solution goes to Work split (coming soon). A design change found in the work split goes back to a new RFC. The work split and an ADR both send new items back to the start. An idea smaller than an epic skips straight to the work split. Then a step marked with a question mark (coming soon), then Deployment. A team approves every move to the next layer.">

## How entries work

Entries are grouped by kind, one folder per category. Each entry is one folder with a README in four parts:

1. **The problem.** What went wrong, or what kept bothering me.
2. **What I built or changed.** The tool, hook, prompt or habit.
3. **How to use it.** Requirements and install steps you can follow in a few minutes.
4. **What I learned.** What worked, what did not, and what I would do differently.

Each entry stands on its own, so you can copy one without the rest.

## Categories

| Category | What belongs there | Entries |
|----------|--------------------|---------|
| [Skills](skills/) | Skills an agent can load for one kind of task | [Product Spec](skills/product-spec/): interviews you from an idea to a product spec for an epic that engineers and agents can build from, audits any spec, PRD or user story, and checks if it is ready for engineering. [Engineering RFC](skills/engineering-rfc/): drafts an engineering RFC with you that answers a product spec with real candidate solutions, audits any RFC or design doc, and checks if it is ready for review |
| [Plugins](plugins/) | Bundles of commands, hooks, skills or agents | [Result Cards](plugins/result-cards/): every finished reply ends with what is done, what is missing and what actions to do, drawn as three colored boxes in the terminal |
| [Tools](tools/) | Programs and hooks that run next to an agent | [Decision Island](tools/decision-island/): the agent's questions and permission prompts as buttons under the MacBook notch |
| [Harnesses](harnesses/) | Setups that run, supervise and check agents | None yet |
| [Templates](templates/) | Files to copy and fill in | None yet |

## Support

If something does not work on your setup, open an issue. Say what you ran, what you expected, and what happened.

## Contributing

Pull requests are welcome. Anybody can open one; the owner reviews and merges. See [CONTRIBUTING.md](CONTRIBUTING.md) for how to add an entry.

## License

[MIT](LICENSE)
