---
name: local-repos
description: Local machines - repos live in `~/dev/[<group>/]<github-owner>/<repo>`, git over SSH by default. Use when cloning, adding a remote, locating or referring to another repo.
---

# Local repos

- Layout: `~/dev/<owner>/<repo>`, or nested under a group dir `~/dev/<group>/<owner>/<repo>` (e.g. work orgs).
- Locate: search by remote, not path guess: `find ~/dev -maxdepth 4 -name .git -type d` + `git -C <dir> remote get-url origin`. Never conclude "not cloned" before this.
- Clone: `git clone git@github.com:<owner>/<repo>.git ~/dev/<owner>/<repo>`; if sibling repos of same owner exist under a group dir → clone there.
- New remote → SSH URL. Existing HTTPS remote → leave, unless asked.
- SSH fails → tell user to set up key; no silent HTTPS fallback.
- Need another repo → look in `~/dev` first. Missing → ask before cloning.
- Local machines only, not claude.ai/cloud.
