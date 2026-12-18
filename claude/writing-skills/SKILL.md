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

- `<clone>` = `git -C "$(dirname "$(readlink -f ~/.claude/skills/writing-skills)")" rev-parse --show-toplevel` if it is a clone of `gdarquie/claude-skills`, else `~/dev/gdarquie/claude-skills`.
- Create in `<clone>/<project>/<name>/SKILL.md` if tied to a project (existing: `claude/`, `proconnect/`), else `<clone>/<name>/SKILL.md`. Project w/ 1 skill → skill named after project (e.g. `nost/SKILL.md`); 2nd skill → move it into `<project>/<name>/`. Never in project repo.
- Name unique across whole repo (flat namespace in `~/.claude/skills`).
- Link: `ln -s <clone>/[<project>/]<name> ~/.claude/skills/<name>`
- No skill list in `~/.claude/CLAUDE.md` (not synced; descriptions suffice).
- Repo `main` on GitHub = source of truth: edit skills only in repo, never in claude.ai. After change: commit + push branch; live elsewhere once merged + synced (`sync-skills`).
- Repo is public: no private repo names, internal infra, secrets in skills, commits, PRs, branch names. Project-specific private rules → `.claude/skills/` of that private repo.

## Publishing

- Any skill change, in any repo (this one or a private repo's `.claude/skills/`) → branch + PR. Never commit directly on `main` unless user explicitly OKs it for that change.
- This repo, before PR: `tests/lint-skills.sh --local` (frontmatter, names, links in `~/.claude/skills`); script changed → its test (`tests/*.test.sh`). Same checks run in CI.
