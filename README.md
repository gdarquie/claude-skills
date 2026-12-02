# claude-skills

Personal Claude Code skills. `main` is the source of truth: a `SessionStart` hook syncs it into `~/.claude/skills` each time Claude Code starts.

## Install (once per machine, needs bash, git, python3)

```bash
git clone https://github.com/gdarquie/claude-skills.git ~/dev/gdarquie/claude-skills
~/dev/gdarquie/claude-skills/install.sh
```

Edit skills in this clone, never in `~/.claude/claude-skills-mirror` (reset on each sync). Changes are live once merged to `main`.

After a change to `sync.sh`, pull and rerun `install.sh`: the hook runs a local copy on purpose.
