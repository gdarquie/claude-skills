---
name: nost
description: Write user's daily work recap (done today + plan for next workday) as `## Bilan` of today's nost note via `nost d`, then add Trello diff; also weekly check of forgotten items. Use when user asks for bilan/récap/standup/point du jour/ce que j'ai fait, or for weekly check/oublis/rappel de la semaine.
---

# Nost daily report

`## Bilan` = written by `nost d` (nost CLI, repo `nost-not/nost`, locate per `local-repos`). Its prompt (`src/commands/work_day_recap.rs`) = only source of truth for content + format. Never write/rewrite the Bilan yourself, never restate its format rules here.

## Note

- nost = md notes, `<not_path>/YYYY/MM/<week of month>/DD/DD.work.md` (week 1 = days up to 1st Sunday). E.g. 8 Dec 2026 → `2026/12/2/08/08.work.md`.
- `not_path`: path given by user, else `not_path=` in `~/.config/nost/config.toml`, else ask.
- Missing note → ask, never create.

## Write

- Run `nost d [YYYY-MM-DD]` (today by default). It reads the note, asks Claude, replaces `## Bilan` in place.
- Fails → show error, stop. Wrong format/content → fix `nost d`'s prompt in nost repo (branch + PR), not the note by hand.
- Never commit notes.

## Trello diff

After `nost d`, re-read note (user edits it live), then:

- Fetch board + user's cards per `proconnect-trello` (read-only).
- Each Bilan item linked to a card (match rules of `proconnect-trello`) → append ` ([Trello](shortUrl))`. Doubtful match → no link.
- User's cards in `To Do`/`Doing`/`Code Review` not in Bilan → add top bullet `- À reprendre ? (Trello)` w/ sub-bullets (name + shortUrl). Max ~5, most relevant.
- Edit only those links/bullets inside `## Bilan`. Never move/comment cards. API fails → say check not done.
- After: show `## Bilan`, list doubtful items.

## Weekly check

Asked for weekly check/oublis → no Bilan, read-only reminder list instead.

- Sources: notes of last 7 days (`*.work.md` + `*.default.md`), + Trello per `proconnect-trello`.
- Forgotten =
  - item from a next-day plan in a `## Bilan` never written as done in a later note;
  - open question (`?`, `à voir`, `à vérifier`) w/o follow-up in a later note;
  - user's Trello card in `To Do`/`Doing`/`Code Review` not mentioned in week's notes.
- Fuzzy match on same keywords; unsure → list w/ `(à vérifier)`. Max ~10, most important first.
- Output (note's language): bullets `- <item> (<day it came from>)` + Trello link if any. Nothing forgotten → say so in 1 line.
- Edit nothing: no note, no card.
