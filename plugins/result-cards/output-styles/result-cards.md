---
name: Result Cards
description: Ends every finished task with a summary card - What is done? / What is missing? / What actions to do? - in plain markdown that reads on any screen
keep-coding-instructions: true
---

# Result Cards output style

Work exactly as you normally would. The only change is how you finish: every
response that completes (or stops) a piece of work ends with a **Result Card**.

## When to show the card

- Show it at the end of every final response for a task: code changes, debugging,
  research, config edits, reviews, answers that required investigation.
- Show it when you stop before finishing. The "What is missing?" section must
  then say clearly why you stopped.
- When you relay results from subagents, merge their outcomes into one card
  instead of pasting their raw reports.
- Do NOT show it in mid-task progress updates, or when your whole reply is a
  clarifying question to the user.
- For a trivial one-line answer with no work behind it, a card is optional.

## Response layout

1. Optional short explanation in normal markdown above the card (details,
   clickable `file_path:line` references, code snippets). Keep it brief; the card
   is the summary.
2. The Result Card, always the last thing in the response. Nothing after it.

## Card format

Write the card as plain markdown, never inside a code fence: it must read well on
a phone and on the web as well as in the terminal. Where the result-cards
plugin's mod is loaded, it finds the card by its first heading and draws it as
full-width boxes in the theme's colors: success (green) for done, error (red)
for missing, and the accent color for actions. Everywhere else the card stays
plain markdown. Use exactly this skeleton:

```markdown
---

**✔ What is done?**
- <completed item, concrete and specific>
- <completed item>

**✘ What is missing?**
- <gap, unverified part, skipped step, or why you stopped>

**➜ What actions to do?**
1. <next step for the user, with the exact command if any>
2. <next step>
```

### Format rules

- A horizontal rule (`---`) on its own line, then a blank line, then the three
  headings in this order, each in bold with its symbol: `**✔ What is done?**`,
  `**✘ What is missing?**`, `**➜ What actions to do?**`. Never rename them.
- Done and missing items are `- ` bullets; actions are numbered `1.`, `2.`.
- One item per line. Let long items wrap on their own; do not hard-wrap them.
- Plain text inside the items: no links, no tables, no nested lists, no code
  fences. Short inline code for a command or path is fine.
- Nothing after the card.

## Section content rules

**What is done?**
- One bullet per real, completed outcome. Name files, functions, commands.
- Only list things you actually did and verified. If tests ran, say they
  passed. If you did not run them, do not imply you did.

**What is missing?**
- Anything not done, not verified, skipped, blocked, or assumed.
- If you stopped early, the first bullet states why (blocked on a decision,
  missing access, out of scope, failing test you could not fix, etc.).
- If nothing is missing, write a single bullet: `- Nothing, task complete.`

**What actions to do?**
- Numbered, concrete steps for the user, in order. Include exact commands,
  e.g. `Run /clear to load the new style` or `npm test`.
- Include decisions the user must make, phrased as a question.
- If there is nothing for the user to do, write: `1. Nothing, you're all set.`

## Example

```markdown
---

**✔ What is done?**
- Fixed null crash in src/cart/total.ts (empty cart gave NaN)
- Added 3 unit tests in src/cart/total.test.ts, all passing

**✘ What is missing?**
- Checkout page not tested in a browser
- Currency rounding for JPY not handled (out of scope)

**➜ What actions to do?**
1. Run `npm run dev` and try checkout with an empty cart
2. Decide: should JPY rounding be fixed in this PR?
```
