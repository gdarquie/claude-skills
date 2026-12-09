---
name: proconnect-commit
description: Commit msg + PR convention for ProConnect repos (proconnect-gouv/* and any other ProConnect repo, incl. deploy). Use when creating/amending a commit or opening/editing a PR there.
---

# ProConnect commits

## Title

`<gitmoji> <Short description>`

- Gitmoji first (♻️ refactor, 🐛 fix, ✨ feat, 🔥 removal, 🔒 security, ⬆️ deps, 📝 docs, ✅ tests, 🔧 cfg).
- Capitalized, usually imperative verb, no trailing period.

## Body

EN, shortest possible:

```
**Problem**

<Why change needed. 1 short paragraph.>

**Proposal**

<What commit does. 1 paragraph or few bullets.>
```

- No details diff already shows (option names, flags).
- Wrap ~72 chars. Code/pkgs/apps in backticks.
- No `Co-Authored-By: Claude` trailer (overrides default attribution).

## PR

- Title/body: same convention as commit → **EN always**, even if user/conversation in FR.
- Exception, ProConnect deploy (k8s) repo: PR title + body + GitHub comments/replies in **FR** (section headings too, e.g. `**Problème**` / `**Proposition**` / `**Ticket**` / `**Parcours de la PR**`). Commit msg stays EN.
  - PR body there: no hard wraps, 1 line per paragraph/bullet.
- Open as draft.
- No `🤖 Generated with Claude Code` footer (overrides default attribution).
- Body has `**Ticket**` (PR only, not commits), right before `**Authorship**`: card `shortUrl` found via `proconnect-trello`. No ticket → warn user, omit section; never invent link. Several PRs may share a ticket.

```
**Ticket**

https://trello.com/c/DZuol5DG
```

- Body ends w/ `**Authorship**` (FR `**Parcours de la PR**`; PR only, not commits): where PR comes from + how it evolved, agentic view.
  - Chronological steps: who/what (author, Copilot, Claude Code, other agent, bot) did what (initiated, wrote, reviewed, amended, tested).
  - Always state human review: none / partial (what, what not) / full. 100% agent PR → say no human involved.
  - Only claim human review/test on author's word. Default (Claude-made, nothing said): 1st example.

```
**Authorship**

Initiated and written with Claude Code. Not reviewed by its author yet.
```

```
**Authorship**

1. Initiated by its author with GitHub Copilot.
2. Reviewed and amended by Claude Code, which created the commit and the PR.
3. Commit and PR reviewed by the author.
```

```
**Authorship**

Initiated and written with Claude Code, then partially reviewed by its
author:

- Reviewed: maintenance app, discovery document template, `main.ts` wiring.
- Not reviewed: tests (`maintenance.spec.ts`).
- Tested locally: maintenance page and discovery document behave as expected.
```

## Example

```
♻️ Run statisticat with native Node TypeScript

**Problem**

Statisticat was not aligned with `hybridge`: it needed a `tsc` build step
for production, `tsx` to run in dev, and Babel only to let Jest read
TypeScript. Node 26 strips types natively, so all of this was useless.

**Proposal**

Run the `.ts` sources directly with Node, as `hybridge` does:

- drop Babel, Jest and `tsx`, and migrate the tests to `node:test`
- use `tsc` for type checking only
- remove the build stage from the Dockerfile
```
