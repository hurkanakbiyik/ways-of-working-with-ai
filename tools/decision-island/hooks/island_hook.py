#!/usr/bin/env python3
"""Decision Island hook.

- PreToolUse(AskUserQuestion): Claude's questions as buttons under the notch.
- PermissionRequest: Allow / Always allow / Deny under the notch.
- Stop: a small "Claude finished" ping that closes itself.

Any non-answer (Answer in terminal, timeout, error, disabled) prints nothing,
so Claude Code falls back to its normal terminal prompt.
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import island_lib as lib  # noqa: E402

# These tools have their own UI; never show them as a generic permission popup.
SKIP_PERMISSION_TOOLS = {"AskUserQuestion", "ExitPlanMode"}


def passthrough():
    sys.exit(0)


def emit(output):
    print(json.dumps({"hookSpecificOutput": output}))
    sys.exit(0)


def handle_question(event, cfg):
    tool_input = event.get("tool_input") or {}
    questions = tool_input.get("questions") or []
    if not cfg["questions"] or not questions:
        passthrough()
    request = lib.base_request(event, cfg, "question", "Claude needs an answer", "questions")
    request["questions"] = [{
        "question": q["question"], "header": q.get("header"),
        "options": [{"label": o["label"], "description": o.get("description")}
                    for o in q.get("options", [])],
        "multiSelect": bool(q.get("multiSelect")), "allowOther": True,
    } for q in questions]
    answers = lib.run_island(request)
    if not answers:
        passthrough()
    emit({"hookEventName": "PreToolUse", "permissionDecision": "allow",
          "updatedInput": {**tool_input, "answers": answers}})


def describe(tool_input):
    """Short text shown in the monospaced detail box."""
    for key in ("command", "file_path", "notebook_path", "url", "query", "pattern", "path"):
        if tool_input.get(key):
            text = str(tool_input[key])
            break
    else:
        text = json.dumps(tool_input, indent=1)
    return text if len(text) <= 600 else text[:600] + " …"


def handle_permission(event, cfg):
    tool = event.get("tool_name", "")
    if not cfg["permissions"] or tool in SKIP_PERMISSION_TOOLS:
        passthrough()
    tool_input = event.get("tool_input") or {}
    suggestions = event.get("permission_suggestions") or []
    question = f"Allow Claude to use {tool}?"
    options = [{"label": "Allow", "description": "Allow this once"}]
    if suggestions:
        options.append({"label": "Always allow",
                        "description": "Allow and save the suggested rule"})
    options.append({"label": "Deny", "description": "Block it and tell Claude"})
    request = lib.base_request(event, cfg, "permission", "Permission needed", "permissions")
    request["questions"] = [{
        "question": question, "header": tool[:24], "detail": describe(tool_input),
        "options": options, "multiSelect": False, "allowOther": False,
    }]
    choice = (lib.run_island(request) or {}).get(question)
    if choice == "Allow":
        decision = {"behavior": "allow"}
    elif choice == "Always allow":
        decision = {"behavior": "allow", "updatedPermissions": suggestions}
    elif choice == "Deny":
        decision = {"behavior": "deny", "message": "The user denied this from Decision Island."}
    else:
        passthrough()
    emit({"hookEventName": "PermissionRequest", "decision": decision})


def handle_stop(event, cfg):
    if not cfg["idle_ping"] or event.get("stop_hook_active"):
        passthrough()
    request = lib.base_request(event, cfg, "notice", "Claude finished", "idle_ping",
                               timeout=cfg["ping_seconds"])
    request["message"] = lib.snippet(lib.last_message(event))
    lib.show_ping(request)
    passthrough()


def main():
    event = json.load(sys.stdin)
    cfg = lib.load_config()
    if (not cfg["enabled"] or os.environ.get("DECISION_ISLAND") == "0"
            or os.environ.get("SSH_CONNECTION") or sys.platform != "darwin"
            or not os.access(lib.BIN, os.X_OK)):
        passthrough()
    name = event.get("hook_event_name")
    if name == "PreToolUse" and event.get("tool_name") == "AskUserQuestion":
        handle_question(event, cfg)
    elif name == "PermissionRequest":
        handle_permission(event, cfg)
    elif name == "Stop":
        handle_stop(event, cfg)
    passthrough()


if __name__ == "__main__":
    try:
        main()
    except SystemExit:
        raise
    except Exception:  # never break Claude Code: fall back to the terminal prompt
        sys.exit(0)
