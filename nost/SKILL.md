---
name: nost
description: Write user's daily work recap (done today + plan for next workday) as `## Bilan` at end of today's nost note, short, Trello diff; also weekly check of forgotten items. Use when user asks for bilan/récap/standup/point du jour/ce que j'ai fait, or for weekly check/oublis/rappel de la semaine.
---

# Nost daily report

Output: `## Bilan` section appended at end of today's nost note. Markdown bullets, concise, factual, 1 line per item.

Language: as user asks, else language of today's note (FR by default).

## Note

- nost = md notes, `<not_path>/YYYY/MM/<week of month>/DD/DD.work.md` (week 1 = days up to 1st Sunday). E.g. 8 Dec 2026 → `2026/12/2/08/08.work.md`.
- `not_path`: path given by user, else `not_path=` in nost `config.toml` (nost repo `nost-not/nost`, locate per `local-repos`), else ask.
- Missing note → ask, never create.

## Gather (done today)

- Today's note = only source (its `##` sections = tasks of the day), + user's message. No git log, no PR search.
- Done = written as done in note. Others' work → name them, never credit user.
- Don't invent. Unsure item → keep out or ask.

## Trello diff

- Fetch board + user's cards per `proconnect-trello` (read-only).
- Each item (done + plan) linked to a card (match rules of `proconnect-trello`) → append ` ([Trello](shortUrl))`. Doubtful match → no link.
- User's cards in `To Do`/`Doing`/`Code Review` not in note or plan → list as "À reprendre ?" (name + shortUrl). Max ~5, most relevant.
- Never move/comment cards. API fails → say check not done.

## Write

- Group by topic, merge small items. Status in words: déployé, en review, à finir, bloqué.
- Follow-ups/open questions → keep as items w/ `?`, short indirect form (`le job a disparu, suppression manuelle ou auto ?`), not full inverted question.
- Next day = next workday (vendredi → lundi). Include fixed-time events first (`14h: …`).
- Same keywords as user (product/project names as written).
- No secrets/tokens.

## Edit note

- Re-read note right before writing (user edits it live).
- `## Bilan` already there → replace that section in place, no duplicate. `## Bilan de la veille` / `## Bilan de <jour>` ≠ it, never touch.
- Else append at very end of file, after 1 blank line.
- Edit nothing else. Never commit notes.
- After: show written section, list doubtful items.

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

## Format

- Day = top bullet, lowercase + `-` (`- jeudi:`), items = sub-bullets (2 spaces). No blank lines inside list.
- Item = `<Topic> : <what>.` Topic = project/subject as user names it. Done items in nominal style (`vérification des données`, `suppression des anciens jobs`), not passive sentences (`les données ont été vérifiées`).
- Item listing contents (deploy, release…) → end w/ `:` + sub-sub-bullets (4 spaces), nouns w/o article, no final period.

```markdown
## Bilan

- mardi:
  - Admin : correctif du timeout déployé en prod.
  - Job d'export : migration vers Node, PR ouverte, en review ([Trello](https://trello.com/c/yyyy)).
  - k8s : déploiement de configurations préparé, lancement prévu à 15h. Il contient :
    - suppression des anciennes clés de signature
    - nouvelles plages d'IP
  - Image Docker : on garde l'ancienne ou on passe sur latest ?
- mercredi:
  - 10h: weekly
  - Job d'export : finir la PR de migration après review ([Trello](https://trello.com/c/yyyy)).
  - Certificats : reprendre le renouvellement.
- À reprendre ? (Trello)
  - [Mettre à jour la doc d'install](https://trello.com/c/xxxx)
```
