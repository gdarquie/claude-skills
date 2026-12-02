---
name: writing-skills
description: Rules to write/edit personal Claude Code skills (SKILL.md). Use before creating/changing any skill.
---

# Writing skills

Goal: min tokens, zero ambiguity for Claude. Concision > grammar/spelling.

- EN only, even if user speaks FR.
- Telegraphic style OK: drop articles/verbs, use abbrevs (e.g. cfg, deps, repo, msg, w/, w/o, →), symbols, fragments. Only if meaning stays unambiguous.
- Bullets > prose. No filler, no repetition, no explaining what Claude already knows.
- 1 example > rules paragraph. Examples of expected output stay in full correct prose.
- `description`: 1 line, what + when.

## Location

- `<clone>` = parent of `readlink -f ~/.claude/skills/writing-skills` if it is a clone of `gdarquie/claude-skills`, else `~/dev/gdarquie/claude-skills`.
- Create in `<clone>/<name>/SKILL.md`, never in project repo.
- Link: `ln -s <clone>/<name> ~/.claude/skills/<name>`
- No skill list in `~/.claude/CLAUDE.md` (not synced; descriptions suffice).
- Repo `main` on GitHub = source of truth: edit skills only in repo, never in claude.ai. After change: commit + push branch; live elsewhere once merged + synced (`sync-skills`).
- Repo is public: no private repo names, internal infra, secrets in skills, commits, PRs, branch names. Project-specific private rules → `.claude/skills/` of that private repo.
