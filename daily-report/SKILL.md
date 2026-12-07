---
name: daily-report
description: Write user's daily work recap (done today + plan for next workday), FR, short, Trello diff. Use when user asks for bilan/récap/standup/point du jour/ce que j'ai fait.
---

# Daily report

Output: FR, Markdown bullets, ready to paste in chat. Concise, factual, 1 line per item.

## Gather (done today)

- User's notes/message = primary source. Ask only if nothing given and nothing found.
- Complete w/ today's activity, author = user (`git config user.name`):
  - `git log --all --since=midnight --author=<name>` in repos under `~/dev/*/*` touched today.
  - `gh search prs --author=@me --updated=>=<today>` (opened/merged/reviewed).
- Don't invent. Unsure item → keep out or ask.

## Trello diff

- Fetch board + user's cards per `proconnect-trello` (read-only).
- Each item (done + plan) linked to a card (match rules of `proconnect-trello`) → append ` ([Trello](shortUrl))`. Doubtful match → no link.
- User's cards in `To Do`/`Doing`/`Code Review` not in notes or plan → list as "À reprendre ?" (name + shortUrl). Max ~5, most relevant.
- Never move/comment cards. API fails → say check not done.

## Write

- Group by topic, merge small items. Status in words: déployé, en review, à finir, bloqué.
- Follow-ups/open questions → keep as items w/ `?`.
- Next day = next workday (vendredi → lundi). Include fixed-time events first (`14h: …`).
- Same keywords as user (product/project names as written).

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

Then ask user to validate/adjust before they paste it; never send it anywhere.
