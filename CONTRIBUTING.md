# Contributing

Anybody can open a pull request. The owner of this repo reviews every pull request and decides whether to merge it.

## Add an entry

1. **Pick a category.** Put the entry in one of the top-level folders:
   - `skills/`: skills an agent can load for one kind of task
   - `plugins/`: bundles of commands, hooks, skills or agents
   - `tools/`: programs and hooks that run next to an agent
   - `harnesses/`: setups that run, supervise and check agents
   - `templates/`: files to copy and fill in

   If none fits, say so in the pull request.

2. **Make one folder.** Use a short, lowercase name with dashes, for example `tools/decision-island/`.

3. **Write the README in four parts:**
   1. **The problem.** What went wrong, or what kept bothering you.
   2. **What you built or changed.** The tool, hook, prompt or habit.
   3. **How to use it.** Requirements and install steps someone can follow in a few minutes.
   4. **What you learned.** What worked, what didn't, and what you would do differently.

4. **Make it stand on its own.** Someone should be able to copy your folder without the rest of the repo. Do not depend on files in other entries.

5. **List it.** Add the entry to the category `README.md` and to the table in the root `README.md`.

6. **Add it to the full setup.** Add a row for the entry to the "Entries" table in [`SETUP.md`](SETUP.md): its category, what it installs, its requirements, whether it needs Orca, and the path to its README. The setup prompt reads that table, so an entry that is missing there is never installed. Do this in every pull request that adds an entry.

## Rules

- **One entry per pull request.** Fixes to an existing entry are welcome as their own pull requests.
- **Nothing private.** No company names, no personal information (names, email addresses, usernames), no home paths such as `/Users/<name>` or `/home/<name>`, and no secrets (keys, tokens, passwords). Use `~` or `$HOME` in paths. Names of public products your entry works with are fine.
- **No build output.** Do not commit binaries, caches or runtime files. Explain how to build them instead.
- **Keep files small.** No file longer than 200 lines. Split it into modules if it grows.
- **Plain English.** Short sentences. Say what it does, not how great it is.
- **Do not change someone's real setup in tests.** If your entry has an install script, test it against a temporary home directory, for example `HOME="$(mktemp -d)" ./install.sh`.

## Review

The owner reviews and merges. Expect questions, and possibly requests for changes, before a merge. A pull request may also be closed if it does not fit the repo.
