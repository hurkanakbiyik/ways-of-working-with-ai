# Result Cards

Result Cards makes every finished reply from a Claude Code agent end with the same three sections: what is done, what is missing, and what actions to do. In the terminal, the card is drawn as three colored boxes.

![A reply that ends with a Result Card: Done, Missing and Actions as three colored boxes](terminal-stacked-reply.png)

## The problem

I run several agent sessions in parallel. Every idea becomes another branch, with a session running on it in the background. Sometimes I lost myself on a topic and could not tell where it stood.

Result Cards fixes that for me. The card at the end of each reply says where the topic stands and what is next on it. It is my Back to the Future car.

## What I built

One Claude Code plugin with two parts.

- **An output style.** One markdown file that tells the agent to end each finished task with a card in a fixed format. The three headings always have the same names and order:
  - **✔ What is done?** Only what the agent did and verified.
  - **✘ What is missing?** Skipped steps, unverified parts and assumptions. If the agent stopped early, the first line says why.
  - **➜ What actions to do?** Numbered steps for me, with exact commands. Decisions that are mine are written as questions.

  The card is plain markdown, with no code fence. No card is shown in progress updates or when the whole reply is a question.
- **A mod.** One `ui.render` hook on assistant messages. When a reply holds a card, Claude Code draws the text above it as usual, and the mod draws the card below as three rounded boxes. The colors come from the theme: success (green) for done, error (red) for missing, and the accent color for actions. From 130 columns, Done and Missing sit side by side. The terminal has one font size, so the headings are block letters built from half-block characters. On surfaces that have type sizes, such as the Desktop app, the headings use a large title instead.

![The whole session at 150 columns: the prompt, the diff, the reply, and the card with Done and Missing side by side](terminal-wide-session.png)

How it fits together:

| Part | What it does |
|------|--------------|
| `output-styles/result-cards.md` | The output style: the card format and the rules for each section. |
| `hooks/hooks.json` | Points Claude Code to the hooks module. |
| `hooks/register.tsx` | The hooks module. Registers the `ui.render` hook. |
| `hooks/parse.ts` | Finds the card in a reply and reads its three sections. |
| `hooks/card.tsx` | Draws the three boxes. |
| `hooks/bigtext.ts` | The two-row block-letter font for the headings. |
| `hooks/card.test.tsx` | Tests for the parser and the drawing. |

### Layouts

Below 130 columns, the three boxes are stacked:

![The card alone, stacked: Done, Missing and Actions one under the other](terminal-stacked-card.png)

From 130 columns, Done and Missing sit side by side, and Actions spans the full width below them:

![The card alone at 150 columns, Done and Missing side by side](terminal-wide-card.png)

### With the mod off

The output style works without the mod. Where the mod does not draw, the card stays plain markdown, so it reads well on the web and on a phone. This is the same reply as above with the mod off:

![The same reply with the mod off: the card as plain markdown](terminal-plain-markdown.png)

## How to use it

### Requirements

- Claude Code v2.1.292 or later. Mods need v2.1.287 or later in the terminal, and the one-command install from your shell needs v2.1.292 or later. Check with `claude --version`.
- Where the boxes appear: the terminal, the Code tab of the Desktop app, and the VS Code extension's chat panel from extension version 2.1.299. `claude -p` and the Agent SDK draw nothing, so you see the plain markdown card. See [Where mods run](https://code.claude.com/docs/en/plugins/mods/overview.md#where-mods-run).

The mods API can change between Claude Code releases. If the boxes stop appearing after an update, the output style still works and the card shows as plain markdown.

### Install

In your shell:

```sh
claude plugin install result-cards --marketplace hurkanakbiyik/ways-of-working-with-ai
```

This adds this repository as a marketplace and installs the plugin, in one step. The command comes from [Add a marketplace and install in one command](https://code.claude.com/docs/en/plugins/install.md#add-a-marketplace-and-install-in-one-command). Inside a Claude Code session, `/plugin install result-cards --marketplace hurkanakbiyik/ways-of-working-with-ai` does the same, on v2.1.275 or later.

If a session is already open, run `/reload-plugins` in it. To check that the mod loaded, run `/plugin`: the line under the tabs lists `result-cards` among the active mods.

A mod runs with your permissions. To see what this one does before you install it, clone the repository and run `claude plugin validate plugins/result-cards`. It lists one hook, `ui.render{component=AssistantMessage}`, and one call, `$.ui.resolve`.

### Turn the output style on

Installing the plugin does not switch your output style. Turn it on in one of these ways:

- In a session, run `/output-style result-cards:Result Cards`.
- Run `/config` and pick **Output style**.
- Set it in a settings file, for example `~/.claude/settings.json` for every project:

  ```json
  { "outputStyle": "result-cards:Result Cards" }
  ```

The command and the menu save the choice to `.claude/settings.local.json` in the current project. The new style applies from your next message. The style sets `keep-coding-instructions: true`, so Claude Code keeps its usual software engineering instructions. See [Output styles](https://code.claude.com/docs/en/output-styles.md).

### Try it without installing

Clone the repository and load the plugin for one session:

```sh
claude --plugin-dir ./ways-of-working-with-ai/plugins/result-cards
```

Then run `/output-style result-cards:Result Cards` and give the agent a small task.

### Uninstall

```sh
claude plugin uninstall result-cards@ways-of-working-with-ai
```

If you set `outputStyle` to this style, set it back, for example with `/output-style default`.

### Work on the mod

Run the tests from the repository root:

```sh
claude plugin test plugins/result-cards
```

The mod gets its TypeScript types from Claude Code. When you load it with `--plugin-dir` in an interactive session, Claude Code writes declarations for your version into `.claude-plugin/types/`, including a `tsconfig.json`. The plugin's own `tsconfig.json` extends that file, so `tsc -p plugins/result-cards` type-checks the mod after the first load. The generated folder is not committed. See [Get type definitions for your version](https://code.claude.com/docs/en/plugins/mods/create.md#get-type-definitions-for-your-version).

## What I learned

- The card started as a box drawn inside a code fence. It looked right in the terminal and wrong on the web and on the phone.
- Now the card text is plain markdown, and the mod owns the look. The card reads well on the web and on the phone, and the terminal still gets the colored boxes.
- The parser still reads the two older fenced formats, so replies written in them are still drawn as cards.
