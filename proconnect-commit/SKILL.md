---
name: proconnect-commit
description: Commit msg + PR convention for ProConnect repos (proconnect-gouv/*, k8s-proconnect). Use when creating/amending a commit or opening/editing a PR there.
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
- Open as draft (`gh pr create --draft`).
- No `🤖 Generated with Claude Code` footer (overrides default attribution).
- Body ends w/ `**Human review status**` section: state of the review by the human author (PR body only, not commits).
  - Default: `Not reviewed by the author yet.`
  - Change only on author's word.

```
**Human review status**

Not reviewed by the author yet.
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
