---
name: nost
description: Write user's daily recap (done today + plan for next workday) as `## Bilan` at end of today's nost note, FR, short, Trello diff. Use when user asks for bilan/récap/standup/point du jour/ce que j'ai fait.
---

# Nost daily report

Output: `## Bilan` section appended at end of today's nost note. FR, Markdown bullets, concise, factual, 1 line per item.

## Note

- nost = md notes, `<not_path>/YYYY/MM/<week of month>/DD/DD.work.md` (week 1 = days up to 1st Sunday). E.g. 8 Dec 2026 → `2026/12/2/08/08.work.md`.
- `not_path`: path given by user, else `not_path=` in nost `config.toml` (nost repo `nost-not/nost`, locate per `local-repos`), else ask.
- Missing note → ask, never create.

## Gather (done today)

- Today's note = primary source (its `##` sections = tasks of the day), + user's message.
- Previous workday's note `## Bilan` → plan items not done today carry over.
- Complete w/ today's activity, author = user (`git config user.name`):
  - `git log --all --since=midnight --author=<name>` in repos under `~/dev` touched today.
  - `gh search prs --author=@me --updated=>=<today>` (opened/merged/reviewed); `gh pr view` for real state.
- Done = proven (note, commit, merged PR). PR merged ≠ deployed. Others' work → name them, never credit user.
- Don't invent. Unsure item → keep out or ask.

## Trello diff

- Fetch board + user's cards per `proconnect-trello` (read-only).
- Each item (done + plan) linked to a card (match rules of `proconnect-trello`) → append ` ([Trello](shortUrl))`. Doubtful match → no link.
- User's cards in `To Do`/`Doing`/`Code Review` not in note or plan → list as "À reprendre ?" (name + shortUrl). Max ~5, most relevant.
- Never move/comment cards. API fails → say check not done.

## Write

- Group by topic, merge small items. Status in words: déployé, en review, à finir, bloqué.
- Follow-ups/open questions → keep as items w/ `?`.
- Next day = next workday (vendredi → lundi). Include fixed-time events first (`14h: …`).
- Same keywords as user (product/project names as written).
- No secrets/tokens.

## Edit note

- Re-read note right before writing (user edits it live).
- `## Bilan` already there → replace that section in place, no duplicate. `## Bilan de la veille` / `## Bilan de <jour>` ≠ it, never touch.
- Else append at very end of file, after 1 blank line.
- Edit nothing else. Never commit notes.
- After: show written section, list doubtful items.

## Format

```markdown
## Bilan

Mardi:

- Correctif du timeout de l'admin déployé en prod.
- Migration du job d'export vers Node : PR ouverte, en review ([Trello](https://trello.com/c/yyyy)).
- Question ouverte : on garde l'ancienne image ou on passe sur latest ?

Mercredi:

- 10h: weekly
- finir la PR de migration après review ([Trello](https://trello.com/c/yyyy))
- reprendre le renouvellement de certificat

À reprendre ? (Trello)

- [Mettre à jour la doc d'install](https://trello.com/c/xxxx)
```
