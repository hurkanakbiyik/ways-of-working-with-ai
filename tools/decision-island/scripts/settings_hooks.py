#!/usr/bin/env python3
"""Add or remove the Decision Island hooks in a Claude Code settings.json.

  settings_hooks.py add    <settings.json>
  settings_hooks.py remove <settings.json>
  settings_hooks.py check  <settings.json>   print other island hooks, if any

The file is parsed as JSON and written back as JSON. Every other key and every
other hook is kept. Running "add" twice changes nothing the second time.
Exit code 2 means the file could not be read as JSON; nothing was written.
"""
import json
import os
import shutil
import sys
import time

COMMAND = 'python3 "$HOME/.claude/decision-island/hooks/island_hook.py"'
MARKER = "decision-island/hooks/island_hook.py"

# (event, matcher or None, timeout in seconds)
HOOKS = [
    ("PreToolUse", "AskUserQuestion", 900),
    ("PermissionRequest", "*", 900),
    ("Stop", None, 10),
]


def load(path):
    if not os.path.exists(path):
        return {}
    try:
        with open(path) as f:
            data = json.load(f)
    except (OSError, ValueError) as err:
        print(f"error: cannot read {path} as JSON: {err}", file=sys.stderr)
        sys.exit(2)
    hooks = data.get("hooks", {}) if isinstance(data, dict) else None
    if not isinstance(hooks, dict) or not all(isinstance(v, list) for v in hooks.values()):
        print(f"error: {path} has a shape this script does not expect", file=sys.stderr)
        sys.exit(2)
    return data


def backup(path):
    if os.path.exists(path):
        dest = f"{path}.bak-{time.strftime('%Y%m%d-%H%M%S')}"
        shutil.copy2(path, dest)
        print(f"backed up settings to {dest}")


def save(path, data):
    os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
    tmp = path + ".tmp"
    with open(tmp, "w") as f:
        json.dump(data, f, indent=2)
        f.write("\n")
    os.replace(tmp, path)


def ours(hook):
    return isinstance(hook, dict) and MARKER in str(hook.get("command", ""))


def has_ours(groups):
    return any(ours(h) for g in groups if isinstance(g, dict) for h in g.get("hooks", []))


def add(data):
    hooks = data.setdefault("hooks", {})
    changed = False
    for event, matcher, timeout in HOOKS:
        groups = hooks.setdefault(event, [])
        if has_ours(groups):
            continue
        group = {"matcher": matcher} if matcher else {}
        group["hooks"] = [{"type": "command", "command": COMMAND, "timeout": timeout}]
        groups.append(group)
        changed = True
    return changed


def remove(data):
    hooks = data.get("hooks")
    if not isinstance(hooks, dict):
        return False
    changed = False
    for event in list(hooks):
        groups = hooks[event]
        if not isinstance(groups, list) or not has_ours(groups):
            continue
        kept = []
        for group in groups:
            inner = group.get("hooks", []) if isinstance(group, dict) else []
            left = [h for h in inner if not ours(h)]
            if len(left) == len(inner):
                kept.append(group)
            elif left:
                kept.append({**group, "hooks": left})
        changed = True
        if kept:
            hooks[event] = kept
        else:
            del hooks[event]
    if changed and not hooks:
        del data["hooks"]
    return changed


def others(data):
    """Hook commands that run some other copy of island_hook.py."""
    found = []
    for groups in (data.get("hooks") or {}).values():
        for group in groups if isinstance(groups, list) else []:
            for h in group.get("hooks", []) if isinstance(group, dict) else []:
                cmd = str(h.get("command", "")) if isinstance(h, dict) else ""
                if "island_hook.py" in cmd and not ours(h):
                    found.append(cmd)
    return found


def main(argv):
    if len(argv) != 3 or argv[1] not in ("add", "remove", "check"):
        sys.exit(__doc__)
    action, path = argv[1], argv[2]
    data = load(path)
    if action == "check":
        for cmd in others(data):
            print(cmd)
        return
    if not (add(data) if action == "add" else remove(data)):
        print(f"settings already up to date: {path}")
        return
    backup(path)
    save(path, data)
    print(f"{'added' if action == 'add' else 'removed'} Decision Island hooks in {path}")


if __name__ == "__main__":
    main(sys.argv)
