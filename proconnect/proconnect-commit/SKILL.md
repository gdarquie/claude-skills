---
name: proconnect-commit
description: Commit msg, signing + PR convention for ProConnect repos (proconnect-gouv/* and any other ProConnect repo, incl. deploy). Use when creating/amending/rewriting/pushing commits or opening/editing a PR there.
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
- No hard wraps: 1 line per paragraph/bullet (commits + PRs). Code/pkgs/apps in backticks.
- Keep `Co-Authored-By` trailer added by harness (AI traceability: harness + model, auto-added). Never edit/remove it, incl. on amend/rebase/squash.

## Signing

Every commit GPG-signed, incl. deploy (k8s) repo. User's key unlocked via GUI pinentry → may fail when Claude commits.

- Create commits only w/ `git commit` / `rebase` / `--amend` (they sign). Never `git commit-tree`, Git Data API or `-c commit.gpgsign=false`: unsigned. GitHub-signed commit (GraphQL `createCommitOnBranch`) only w/ user OK.
- Signing fails (`gpg: signing failed`) → stop, ask user to unlock key or run cmd in their terminal. No workaround.
- 1 call per step (commit, check, push). Never `| tail` / `| head` on a cmd whose failure must stop the chain.
- Before every push: `git log --format='%h %G? %s' origin/<base>..<sha>` → non-empty (empty = GitHub closes PR) and every line `G`. Else no push.
- Push explicit sha/branch, never unchecked `HEAD:`.
- After push: `gh api repos/<owner>/<repo>/pulls/<n>/commits --jq '.[]|.sha[0:8]+" "+(.commit.verification.verified|tostring)'` → all `true`. Else tell user.

## PR

- Title/body: same convention as commit → **EN always**, even if user/conversation in FR.
- Exception, ProConnect deploy (k8s) repo: PR title + body + GitHub comments/replies in **FR** (section headings too, e.g. `**Problème**` / `**Proposition**` / `**Ticket**` / `**Parcours de la PR**`). Commit msg stays EN.
- Open as draft.
- No `🤖 Generated with Claude Code` footer (overrides default attribution).
- Body has `**Ticket**` (PR only, not commits), right before `**Authorship**`: card `shortUrl` found via `proconnect-trello`. No ticket → warn user, omit section; never invent link. Several PRs may share a ticket.

```
**Ticket**

https://trello.com/c/DZuol5DG
```

- Body ends w/ `**Authorship**` (FR `**Parcours de la PR**`; PR only, not commits): where PR comes from + how it evolved, agentic view.
  - Chronological steps: who/what (author, Copilot, Claude Code, other agent, bot) did what (initiated, wrote, reviewed, amended, tested).
  - Name model next to Claude Code when known (current session's model), e.g. `Claude Code (Claude Opus 5.5)`. Unknown (other agent, past step) → no model, never guess.
  - Always state human review: none / partial (what, what not) / full. 100% agent PR → say no human involved.
  - Only claim human review/test on author's word. Default (Claude-made, nothing said): 1st example.
  - ≥2 people contributed content (review alone doesn't count) → timeline table (last example), else sentence/list.

Timeline table:

- 1 column per contribution step, not per commit: consecutive commits by same person = 1 step (time range `02/12 → 05/12`, commit count).
- No platform events (ready for review, auto-merge, merge, force-push w/o content change): Activity shows them; body is written before merge.
- Rows: Paris time `DD/MM HH:MM` (gh gives UTC) · symbol · `` `login` `` (backticks, no `@`: no notification) + ≤3 short lines via `<br>`.
- Symbols: ◆ opening · ● commit · ✗ changes requested · ✓ approval · ○ rebase / squash. Legend in `<sub>` below.
- 1 line under table: human review level, esp. if approval predates last push.
- Data from `gh` (timeline, reviews); commits lost by squash: `beforeCommit` of GraphQL `HeadRefForcePushedEvent`.
- \> ~6 steps → vertical table, 1 row per step.

```
**Authorship**

Initiated and written with Claude Code (Claude Opus 5.5). Not reviewed by its author yet.
```

```
**Authorship**

1. Initiated by its author with GitHub Copilot.
2. Reviewed and amended by Claude Code (Claude Opus 5.5), which created the commit and the PR.
3. Commit and PR reviewed by the author.
```

```
**Authorship**

Initiated and written with Claude Code (Claude Opus 5.5), then partially reviewed by its author:

- Reviewed: maintenance app, discovery document template, `main.ts` wiring.
- Not reviewed: tests (`maintenance.spec.ts`).
- Tested locally: maintenance page and discovery document behave as expected.
```

```
**Authorship**

| 14/12 17:15 | 14/12 17:25 | 15/12 10:21 | 15/12 10:51 | 15/12 10:51 |
|:-:|:-:|:-:|:-:|:-:|
| ◆ | ● | ✓ | ● | ○ |
| `alice`<br>opens the PR,<br>adds a key | `bob`<br>re-encrypts<br>the secrets | `carol`<br>approves | `carol`<br>re-encrypts prod<br>(new creds) | Claude Code<br>rebase,<br>squash |

Final commit and PR reviewed by `carol`.

<sub>◆ opening · ● commit · ✗ changes requested · ✓ approval · ○ rebase / squash</sub>
```

## Example

```
♻️ Run statisticat with native Node TypeScript

**Problem**

Statisticat was not aligned with `hybridge`: it needed a `tsc` build step for production, `tsx` to run in dev, and Babel only to let Jest read TypeScript. Node 26 strips types natively, so all of this was useless.

**Proposal**

Run the `.ts` sources directly with Node, as `hybridge` does:

- drop Babel, Jest and `tsx`, and migrate the tests to `node:test`
- use `tsc` for type checking only
- remove the build stage from the Dockerfile
```
