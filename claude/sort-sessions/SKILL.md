---
name: sort-sessions
description: Sort Code-tab sidebar sessions → 5 newest in numbered `récent` section, rest in project sections. Use when user asks to sort/tidy/ranger the sidebar, conversations or sessions.
---

# Sort sessions

Desktop app only (`mcp__ccd_sidebar__*` + `mcp__ccd_session_mgmt__*` tools). Missing → say so, stop.

Auto mode: this dir is also a mod (`hooks/register.ts`), loaded from `~/.claude/skills/sort-sessions`: re-sorts at each turn start/end of every session, no model call. Skill = manual run / fix-up only. Mod state (`origins`, `stuck`) in plugin store.

## Layout

- `récent` section: 5 newest sessions, this one included, title prefixed `1 · ` (newest) … `5 · `.
- Other sessions: one section per project (user's existing manual sections).
- Section names lowercase.

## Steps

1. `list_sections` + `list_sessions` (limit 100). Newest 5 = this session (`self`) + first 4 of list (most recent first). Skip nested rows (`nestedUnder`) and scheduled runs: they move w/ parent / can't move.
2. `récent` missing → `create_section` `récent`, then `set_view` on it: `sort_by: alpha`, `ascending: true`, `group_by: none` (numbers give order; recency sort drifts). New section lands at bottom, no tool to move it → ask user to drag it to top.
3. Leaving sessions (in `récent`, not in new top 5):
   - Strip `^\d · ` from title (`set_session_title`).
   - Move to project section: from state file, else infer from cwd/title/PR repo; unsure → ask.
4. Entering sessions: record current section in state file, `move_sessions` to `récent`.
5. Renumber all 5 titles (`<n> · <title w/o old prefix>`). Skip unchanged ones.
6. Ungrouped sessions (`group: null`) → file in matching project section; no match → ask, never create a project section unasked.
7. Report: numbered list of `récent`, what moved where, what couldn't move (scheduled runs: user drags them).

## State file

`~/.local/state/sort-sessions/origins.json`: `{"<sessionId>": "<sectionId>"}`. Delete entry once session left `récent`.

## Gotchas

- `rename_section` w/ case-only change → "already has that name": rename via temp name.
- `move_sessions` on others asks user in default mode: batch per destination.
- Never delete/recreate sections unasked.
