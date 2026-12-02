#!/usr/bin/env bash
# Once per machine (rerun after a change to sync.sh): registers the SessionStart hook.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p "$HOME/.claude/hooks"
install -m 755 sync.sh "$HOME/.claude/hooks/claude-skills-sync.sh"
python3 - <<'P'
import json, os, shutil
path = os.path.expanduser("~/.claude/settings.json")
cfg = {}
if os.path.exists(path):
    cfg = json.load(open(path))
    shutil.copy(path, path + ".bak")
cmd = "~/.claude/hooks/claude-skills-sync.sh"
starts = cfg.setdefault("hooks", {}).setdefault("SessionStart", [])
if not any(h.get("command") == cmd for g in starts for h in g.get("hooks", [])):
    starts.append({"matcher": "startup|resume", "hooks": [{"type": "command", "command": cmd, "timeout": 20}]})
    with open(path, "w") as f:
        json.dump(cfg, f, indent=2, ensure_ascii=False)
        f.write("\n")
P
"$HOME/.claude/hooks/claude-skills-sync.sh"
