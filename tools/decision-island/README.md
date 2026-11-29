# Decision Island

Decision Island brings a Claude Code agent's questions and permission prompts to the top of your screen, just below the MacBook notch. You pick an answer and it goes straight back to the agent. A short ping tells you when an agent has finished.

![Decision Island: a question, a permission and the finished ping](demo.gif)

## The problem

I was building MyFuture Finance, an AI accountant, with several agents running at once. The agents needed answers from me, and I kept going through Orca, agent by agent, to find out which one was waiting.

## What I built

A small macOS popup and a Claude Code hook.

- **Questions.** When the agent calls `AskUserQuestion`, each question is shown with its options as buttons. Multi-select and a free-text "Other" answer work too. Several questions are shown one page at a time.
- **Permissions.** When Claude Code needs a permission, the popup shows the tool, the command or file, and three buttons: Allow, Always allow (only when Claude Code suggests a rule), and Deny.
- **Finished ping.** When the agent stops, a small notice shows the first line of its last reply and closes itself after a few seconds.
- **Go to the terminal.** Every popup has a button that brings the right terminal tab to the front. This works by tab in Orca, iTerm2 and Terminal. For VS Code, Warp and Ghostty it brings the app to the front.
- **Design.** On macOS 26 and later the popup uses the system Liquid Glass material. On macOS 14 and 15 it uses the standard popover material. It follows the light or dark appearance of the system and sits centered just below the notch or menu bar.

How it fits together:

| Part | What it does |
|------|--------------|
| `hooks/island_hook.py` | Runs on three Claude Code hook events: `PreToolUse` for `AskUserQuestion`, `PermissionRequest`, and `Stop`. |
| `hooks/island_lib.py` | Config, the lock that allows one popup at a time, and the ping. |
| `hooks/focus.py` | Brings the session's terminal tab to the front. |
| `src/*.swift` | The popup. It reads one request as JSON on stdin, shows it, prints the answer as JSON on stdout, and exits. |
| `island` | A small CLI to turn popups and sounds on and off. |
| `commands/island.md` | The `/island` slash command, which runs the CLI. |

If the popup times out, fails, or I click "Answer in terminal", the hook prints nothing. Claude Code then shows its normal terminal prompt, as if the hook was not there.

## How to use it

### Requirements

- macOS 14 or later. The popup is built for `arm64-apple-macos14.0`.
- A Mac with Apple Silicon. The build targets `arm64` only.
- The Swift compiler (`swiftc`), from Xcode or the Xcode Command Line Tools (`xcode-select --install`).
- Python 3 (`python3` on your `PATH`). The hooks use only the standard library.
- Claude Code, with hooks enabled.
- A notch is not needed. On a Mac with a notch the popup drops down just below the notch. On other screens it shows at the top center of the main screen, below the menu bar.
- Liquid Glass needs macOS 26 or later. Older versions get the standard material.

### Install

Clone this repository, then:

```sh
cd ways-of-working-with-ai/tools/decision-island
./install.sh
```

The script:

1. Checks the requirements above.
2. Builds the popup from source in a temporary folder.
3. Copies the tool to `~/.claude/decision-island`. An existing `config.json` there is kept.
4. Backs up `~/.claude/settings.json`, then adds the three hooks. It reads and writes the file as JSON, keeps every other setting and hook, and does not add the hooks twice.
5. Installs the `/island` command to `~/.claude/commands/island.md`. If a different `island.md` is already there, it is moved to a `.bak-<date>` file first.

Start a new Claude Code session afterwards so it loads the hooks.

### Try it

```sh
~/.claude/decision-island/island test          # shows a sample ping
~/.claude/decision-island/build.sh demo        # builds, then shows a sample question
~/.claude/decision-island/build.sh demo-perm   # builds, then shows a sample permission
~/.claude/decision-island/build.sh demo-ping   # builds, then shows a sample finished ping
```

In a popup: press `1` to `9` to pick an option, `Return` to submit, `Esc` to answer in the terminal.

### Turn things on and off

From a Claude Code session, use `/island`. From a shell, use the CLI:

```sh
island                       # show current settings
island on | off              # every popup
island sound on|off|toggle   # all sounds
island sound questions off   # one kind: questions | permissions | ping
island ping off              # the "Claude finished" ping
island permissions off       # permission popups
```

(`island` here means `~/.claude/decision-island/island`.)

The settings live in `~/.claude/decision-island/config.json`. `timeout` is how many seconds a question waits before it falls back to the terminal (default 300). `ping_seconds` is how long the ping stays (default 6). The speaker button in the popup also writes this file.

The hook also does nothing when:

- `DECISION_ISLAND=0` is set in the environment,
- the session runs over SSH (`SSH_CONNECTION` is set),
- the binary has not been built.

Two variables change the look, for testing:

- `DECISION_ISLAND_APPEARANCE=light` or `dark` forces one appearance instead of following the system.
- `DECISION_ISLAND_CLASSIC=1` shows the pre-macOS 26 material on a newer Mac.

### Uninstall

```sh
./uninstall.sh
```

It backs up `~/.claude/settings.json`, removes only the Decision Island hooks, removes the `/island` command if it is the one this tool installed, and deletes `~/.claude/decision-island`. Other hooks stay as they are.

### Manual install

If you prefer to do it by hand:

```sh
mkdir -p ~/.claude/decision-island
cp -R src hooks samples build.sh island config.json ~/.claude/decision-island/
~/.claude/decision-island/build.sh
cp commands/island.md ~/.claude/commands/island.md
```

Then add these hooks to `~/.claude/settings.json`. Merge them with any `hooks` you already have.

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "AskUserQuestion",
        "hooks": [
          { "type": "command", "command": "python3 \"$HOME/.claude/decision-island/hooks/island_hook.py\"", "timeout": 900 }
        ]
      }
    ],
    "PermissionRequest": [
      {
        "matcher": "*",
        "hooks": [
          { "type": "command", "command": "python3 \"$HOME/.claude/decision-island/hooks/island_hook.py\"", "timeout": 900 }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          { "type": "command", "command": "python3 \"$HOME/.claude/decision-island/hooks/island_hook.py\"", "timeout": 10 }
        ]
      }
    ]
  }
}
```

The hook timeout (900 seconds) is longer than the popup timeout (300 seconds by default). A question that nobody answers closes on its own and falls back to the terminal before Claude Code stops waiting for the hook.

## What I learned

Now I do my own work, and the agents summon me when a decision is needed. Nobody is stuck waiting on the process. It feels like working with a junior engineer who comes to you when they need a decision.

How the design supports that:

- **It always falls back to the terminal.** Every path that is not a clear answer prints nothing: timeout, error, a missing binary, or "Answer in terminal". Claude Code then shows its own prompt, so the popup cannot block a session.
- **One popup at a time.** When several sessions ask at once, a file lock makes them wait in line, so two popups never cover each other. A question also closes any ping that is still on screen.
- **No background process.** Each hook starts the popup, and the popup exits when it is done. Nothing runs between prompts.
- **It jumps to the right tab.** Every popup can bring the terminal tab of its own session to the front.
- **Plan approval stays in the terminal.** The hook does not show `ExitPlanMode` as a permission popup.
