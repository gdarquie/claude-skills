---
name: port-as-is
description: Port an existing feature to another code, target, language or format → copy its behavior as is, defects included; fixes go in separate PRs. Use when copying, moving, translating or re-targeting existing behavior.
---

# Port as is

Porting PR = same behavior, new place. Reviewer checks "identical?", nothing else.

- Copy behavior 1:1, defects incl. (missing guards, odd defaults, bugs). Same outputs for same inputs.
- Spot a defect → don't fix it in the port. List it, tell user, propose its own PR.
- Each fix PR: before the port (fix the source first, port inherits it) or after (fix both together), whichever needs less work or is more urgent. Ask user if unclear.
- Refactor needed to share code between old and new (extract fn, move file) → its own PR, before the port, no behavior change.
- Port PR body: say it's a port of `<source>`, list known defects kept + links to their fix PRs/cards.
- Port already mixes fixes → point it out, offer to split: port PR + 1 PR per fix.

Example: app syncs records to a spreadsheet API; new target = CSV files on S3.
- PR 1 (port): S3 CSV export w/ same mapping, same delete-missing-rows logic, same `undefined` cell for a missing field.
- PR 2: refuse empty list (would wipe all rows), API + S3.
- PR 3: empty cell instead of `undefined`.
