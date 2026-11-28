#!/usr/bin/env python3
"""Bring the terminal tab that runs a Claude session to the front.

Usage: focus.py '<json target>'   (target comes from island_lib.focus_target)

  Orca            orca terminal switch --terminal <handle>, then activate Orca
  Apple Terminal  select the tab whose tty matches, raise its window
  iTerm2          select the session whose tty matches
  anything else   activate the app by its bundle id
"""
import json
import shutil
import subprocess
import sys

ORCA_BUNDLE = "com.stablyai.orca"

TERMINAL_SCRIPT = """
on run argv
  set target to item 1 of argv
  tell application "Terminal"
    repeat with w in windows
      repeat with t in tabs of w
        if tty of t is target then
          set selected of t to true
          set index of w to 1
          activate
          return "found"
        end if
      end repeat
    end repeat
    activate
  end tell
  return "app"
end run
"""

ITERM_SCRIPT = """
on run argv
  set target to item 1 of argv
  tell application "iTerm2"
    repeat with w in windows
      repeat with t in tabs of w
        repeat with s in sessions of t
          if tty of s is target then
            select w
            select t
            select s
            activate
            return "found"
          end if
        end repeat
      end repeat
    end repeat
    activate
  end tell
  return "app"
end run
"""


def run(cmd):
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=10).returncode == 0
    except (OSError, subprocess.TimeoutExpired):
        return False


def activate(bundle):
    return bool(bundle) and run(["/usr/bin/open", "-b", bundle])


def focus(target):
    bundle = target.get("bundle") or ""
    tty = target.get("tty") or ""
    handle = target.get("orca_handle") or ""

    if handle:
        orca = shutil.which("orca") or "/usr/local/bin/orca"
        run([orca, "terminal", "switch", "--terminal", handle])
        return activate(bundle or ORCA_BUNDLE)
    if bundle == "com.apple.Terminal" and tty:
        return run(["/usr/bin/osascript", "-e", TERMINAL_SCRIPT, tty])
    if bundle == "com.googlecode.iterm2" and tty:
        return run(["/usr/bin/osascript", "-e", ITERM_SCRIPT, tty])
    return activate(bundle)


if __name__ == "__main__":
    try:
        ok = focus(json.loads(sys.argv[1]) if len(sys.argv) > 1 else {})
    except ValueError:
        ok = False
    sys.exit(0 if ok else 1)
