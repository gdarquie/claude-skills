---
name: local-repos
description: Local machines - repos live in `~/dev/<github-owner>/<repo>`, git over SSH by default. Use when cloning, adding a remote, locating or referring to another repo.
---

# Local repos

- Clone: `git clone git@github.com:<owner>/<repo>.git ~/dev/<owner>/<repo>`.
- Default layout = above, but legacy exceptions exist (e.g. `~/dev/<group>/<owner>/<repo>`). Locate by remote before concluding "not cloned": `find ~/dev -maxdepth 4 -name .git -type d` + `git -C <dir> remote get-url origin`. Never mimic exceptions for new clones.
- New remote → SSH URL. Existing HTTPS remote → leave, unless asked.
- SSH fails → tell user to set up key; no silent HTTPS fallback.
- Need another repo → look in `~/dev` first. Missing → ask before cloning.
- Local machines only, not claude.ai/cloud.
