---
name: pr-validated
description: User says "valide PR", "PR validée", "pr ok" or equivalent → they fully reviewed the PR → record review, mark draft ready for review. Use on any such msg about a PR.
---

# PR validated

"valide PR", "PR validé(e)", "pr ok", "je valide (la PR)", "LGTM"… → user fully reviewed PR (commits + description). PR = one discussed in session; unclear → ask which.

1. Repo PR convention has authorship/review section (e.g. `proconnect-commit`) → update it: full review by author. Body via `gh api -X PATCH repos/<owner>/<repo>/pulls/<n> -F body=@<file>`.
2. Draft → `gh pr ready <n>`; fails (e.g. Projects classic GraphQL error) → GraphQL `markPullRequestReadyForReview`. Already ready → step 1 only.
3. Report: PR link, ready for review, reviewers not requested.

- Local commits/changes not pushed to PR → ask first: review doesn't cover them.
- Never merge, auto-merge, request reviewers, push commits unless asked.
