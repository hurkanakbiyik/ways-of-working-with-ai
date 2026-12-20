# Full setup

This page sets up everything in this repository on your machine, with your coding agent doing the work and you making every decision.

Copy the prompt below and paste it into your coding agent (for example Claude Code). The agent checks the requirements, clones the repository, and goes through every entry in the [Entries](#entries) table. Before each install or settings change it explains what will change and waits for your answer. You can skip any entry.

## Assumptions

- **macOS.** The entries are built and tested on macOS.
- **Claude Code.** Entries that add hooks, commands or skills target Claude Code and its `~/.claude` folder.
- **Orca.** Orca is the multi-agent IDE I use. Entries that need it say so in the table below. Every other entry works without it.

## The prompt

Replace `<repository URL>` with the URL of this repository, then paste the whole block into your agent.

```text
Set up the "Ways of Working with AI" repository on this machine.
Repository: <repository URL>

The rule of this repository is: the agent asks, the person decides.
Follow it at every step. Never install anything, change a setting, or
delete a file without asking me first and getting a clear yes.

1. Check the requirements. Report the macOS version, the chip (Apple
   Silicon or Intel), and whether git, python3, swiftc, Claude Code and
   Orca are installed. Do not install anything in this step.
2. Ask me which folder to clone into. Then clone the repository there.
3. Open SETUP.md in the clone and read the "Entries" table. Go through
   every entry in it, one at a time, in order.
4. For each entry:
   a. Read its README.
   b. Tell me in a few plain sentences what it does, what it installs,
      and which files and settings on my machine it changes.
   c. Tell me if a requirement is missing, and how I could get it.
   d. Ask me: install, skip, or stop. Wait for my answer.
5. If I say install, follow the "How to use it" section of that README.
   Before each command that writes outside the cloned folder (for
   example into ~/.claude or a settings file), show me the command and
   ask again. Back up any settings file before you change it.
6. If something fails, stop, show me the error, and ask what to do.
7. At the end, list what you installed, what I skipped, every file you
   changed, and how to undo each install.
```

## Entries

Every entry in the repository is listed here. The prompt above reads this table, so it stays correct as long as the table is complete.

| Entry | Category | What it installs | Requirements | Needs Orca | README |
|-------|----------|------------------|--------------|------------|--------|
| Decision Island | Tools | Builds a small popup app from source into `~/.claude/decision-island`, adds three hooks to `~/.claude/settings.json` (with a backup), and adds the `/island` command to `~/.claude/commands` | macOS 14 or later, Apple Silicon, Swift compiler (`swiftc`), Python 3, Claude Code | No. Orca is one of the terminals it can bring to the front, along with Terminal, iTerm2, VS Code, Warp and Ghostty | [tools/decision-island/README.md](tools/decision-island/README.md) |
| Result Cards | Plugins | Installs the `result-cards` plugin with `claude plugin install`, which also adds this repository as a plugin marketplace in your user settings. The plugin adds an output style, which you turn on with `/output-style result-cards:Result Cards`, and a mod that draws the card in the terminal | Claude Code v2.1.292 or later | No | [plugins/result-cards/README.md](plugins/result-cards/README.md) |
| Product Spec | Skills | Installs the `product-spec` skill with `claude plugin install`, which also adds this repository as a plugin marketplace in your user settings. Or copy the folder to `~/.claude/skills/product-spec`. The plugin holds only the skill: no hooks, commands or output styles | Claude Code | No | [skills/product-spec/README.md](skills/product-spec/README.md) |
| Engineering RFC | Skills | Installs the `engineering-rfc` skill with `claude plugin install`, which also adds this repository as a plugin marketplace in your user settings. Or copy the folder to `~/.claude/skills/engineering-rfc`. The plugin holds only the skill: no hooks, commands or output styles | Claude Code, v2.1.292 or later for the one-command install | No | [skills/engineering-rfc/README.md](skills/engineering-rfc/README.md) |

## Keeping this page up to date

This page must list every entry. A pull request that adds an entry also adds its row to the table above. See [CONTRIBUTING.md](CONTRIBUTING.md).
