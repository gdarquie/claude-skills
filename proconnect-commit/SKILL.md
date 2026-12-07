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
- Exception, ProConnect deploy (k8s) repo: PR body + GitHub comments/replies in **FR** (section headings too, e.g. `**Problème**` / `**Proposition**` / `**Ticket**` / `**Statut de relecture humaine**`). Commit msg + PR title stay EN.
- Open as draft.
- No `🤖 Generated with Claude Code` footer (overrides default attribution).
- Body has `**Ticket**` (PR only, not commits), right before `**Human review status**`: card `shortUrl` found via `proconnect-trello`. No ticket → warn user, omit section; never invent link. Several PRs may share a ticket.

```
**Ticket**

https://trello.com/c/DZuol5DG
```

- Body ends w/ `**Human review status**` (PR only, not commits). Default: 1st example; 2nd only on author's word.

```
**Human review status**

This PR was initiated with Claude Code and has not been reviewed by its
author yet.
```

```
**Human review status**

This PR was initiated with Claude Code and reviewed by its author.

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
