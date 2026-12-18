---
name: export-md
description: Give requested content as raw Markdown in one copyable code block. Use when user's msg has `export md`, `exp md`, `en md`, `version md` or similar (e.g. "résumé de la journée exp md", "rend ça exportable en md"), applied to content made now or earlier in the conversation.
---

# Export md

Trigger only if it makes sense: user wants text to paste elsewhere (Slack, Trello, PR, notes, doc). Not for code files or a file format to write on disk.

- Content: what was asked, same substance as a normal answer. If it refers to an earlier answer, export that one (rewritten for the reader if needed), don't re-research.
- Self-contained: no "see above", no refs to this conversation, tools or local paths. Full URLs for links (no bare `#123`, use `owner/repo#123` or full link).
- Wrap in one fenced block tagged `md`, w/ 4 backticks if content has code fences. Raw Markdown inside, no other fences around it.
- Outside block: at most 1 short line. No repeat of content.
- Language: user's.
- Don't also write a file unless asked.

Example: "point du jour exp md" →

````md
## Point du 19/12

- **Grist RIE** : 3 PR federation prêtes en draft, déploiement bloqué par la review
- **Harica** : script de listing DNS mergé
````
