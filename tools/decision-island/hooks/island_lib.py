"""Shared helpers for Decision Island: config, running the popup, the idle ping."""
import fcntl
import json
import os
import signal
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BIN = os.environ.get("DECISION_ISLAND_BIN", os.path.join(ROOT, "bin", "decision-island"))
CONFIG = os.path.join(ROOT, "config.json")
LOCK = os.path.join(ROOT, ".lock")
PING_PID = os.path.join(ROOT, ".ping.pid")

DEFAULTS = {
    "enabled": True, "questions": True, "permissions": True, "idle_ping": True,
    "timeout": 300, "ping_seconds": 6,
    "sound": {"enabled": True, "name": "Glass",
              "questions": True, "permissions": True, "idle_ping": False},
}


def load_config():
    cfg = json.loads(json.dumps(DEFAULTS))  # deep copy
    try:
        with open(CONFIG) as f:
            user = json.load(f)
    except (OSError, ValueError):
        user = {}
    sound = user.pop("sound", None)
    cfg.update(user)
    if isinstance(sound, str):            # old format: "sound": "Glass"
        cfg["sound"]["name"] = sound
        cfg["sound"]["enabled"] = bool(sound)
    elif isinstance(sound, dict):
        cfg["sound"].update(sound)
    return cfg


def save_config(cfg):
    tmp = CONFIG + ".tmp"
    with open(tmp, "w") as f:
        json.dump(cfg, f, indent=2, sort_keys=True)
        f.write("\n")
    os.replace(tmp, CONFIG)


def sound_for(cfg, kind_key):
    """Sound name to play for this kind of popup, or "" for silence."""
    s = cfg["sound"]
    return s.get("name", "") if s.get("enabled") and s.get(kind_key) else ""


FOCUS = os.path.join(ROOT, "hooks", "focus.py")
APP_NAMES = {"com.apple.Terminal": "Terminal", "com.googlecode.iterm2": "iTerm",
             "com.stablyai.orca": "Orca", "com.microsoft.VSCode": "VS Code",
             "dev.warp.Warp-Stable": "Warp", "com.mitchellh.ghostty": "Ghostty"}


def session_tty():
    """The tty of the Claude process that ran this hook (walks up the parents)."""
    pid = os.getppid()
    for _ in range(6):
        try:
            out = subprocess.run(["/bin/ps", "-o", "ppid=,tty=", "-p", str(pid)],
                                 capture_output=True, text=True, timeout=2).stdout.split()
        except (OSError, subprocess.TimeoutExpired):
            return ""
        if len(out) < 2:
            return ""
        if out[1] not in ("??", "-"):
            return "/dev/" + out[1]
        pid = int(out[0])
        if pid <= 1:
            return ""
    return ""


def focus_target():
    """Where 'Go to terminal' should jump: the app, the tab's tty, Orca's handle."""
    return {"bundle": os.environ.get("__CFBundleIdentifier", ""),
            "tty": session_tty(),
            "orca_handle": os.environ.get("ORCA_TERMINAL_HANDLE", "")}


def base_request(event, cfg, kind, title, kind_key, timeout=None):
    target = focus_target()
    app = APP_NAMES.get(target["bundle"], "terminal")
    return {"kind": kind, "title": title,
            "subtitle": os.path.basename(event.get("cwd") or os.getcwd()),
            "questions": [], "message": None,
            "timeout": int(timeout or cfg["timeout"]),
            "sound": sound_for(cfg, kind_key),
            "soundOn": bool(cfg["sound"].get("enabled")),
            "configPath": CONFIG,
            "focusCommand": [sys.executable or "/usr/bin/python3", FOCUS, json.dumps(target)],
            "focusLabel": f"Go to {app}"}


def kill_ping():
    """Close a ping that's still on screen so it never overlaps a question."""
    try:
        with open(PING_PID) as f:
            os.kill(int(f.read().strip()), signal.SIGTERM)
    except (OSError, ValueError):
        pass
    try:
        os.remove(PING_PID)
    except OSError:
        pass


def run_island(request):
    """Show a question popup (one at a time across sessions). Returns answers or None."""
    kill_ping()
    with open(LOCK, "w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        proc = subprocess.run([BIN], input=json.dumps(request), capture_output=True,
                              text=True, timeout=request["timeout"] + 30)
    result = json.loads(proc.stdout or "{}")
    return result.get("answers") if result.get("status") == "answered" else None


def show_ping(request):
    """Fire-and-forget notice; the hook returns immediately."""
    kill_ping()
    proc = subprocess.Popen([BIN], stdin=subprocess.PIPE, stdout=subprocess.DEVNULL,
                            stderr=subprocess.DEVNULL, start_new_session=True, text=True)
    with open(PING_PID, "w") as f:
        f.write(str(proc.pid))
    proc.stdin.write(json.dumps(request))
    proc.stdin.close()


def last_message(event):
    """Claude's last reply: from the Stop event, else the transcript tail."""
    text = event.get("last_assistant_message")
    if text:
        return text
    path = event.get("transcript_path")
    if not path:
        return ""
    try:
        with open(path, "rb") as f:
            f.seek(0, os.SEEK_END)
            f.seek(max(0, f.tell() - 200_000))
            lines = f.read().decode("utf-8", "ignore").splitlines()
    except OSError:
        return ""
    for line in reversed(lines):
        try:
            entry = json.loads(line)
        except ValueError:
            continue
        if entry.get("type") != "assistant":
            continue
        parts = entry.get("message", {}).get("content", [])
        texts = [p.get("text", "") for p in parts if isinstance(p, dict) and p.get("type") == "text"]
        if any(t.strip() for t in texts):
            return "\n".join(texts)
    return ""


def snippet(text, limit=140):
    """First readable line outside code blocks, trimmed."""
    in_code = False
    for raw in text.splitlines():
        line = raw.strip()
        if line.startswith("```"):
            in_code = not in_code
            continue
        if in_code or not line:
            continue
        line = line.lstrip("#>*-• ").replace("**", "").replace("`", "")
        if line:
            return line if len(line) <= limit else line[:limit - 1] + "…"
    return ""
