#!/usr/bin/env bash
# SessionStart hook: mirror origin/main, link its skills into ~/.claude/skills.
# Never fails the session: offline → last synced version is kept.
# Runs from a copy in ~/.claude/hooks, so a push cannot change the code run here.
set -u
URL="${CLAUDE_SKILLS_URL:-https://github.com/gdarquie/claude-skills.git}"
MIRROR="$HOME/.claude/claude-skills-mirror" # read-only copy, reset on each sync
SKILLS="$HOME/.claude/skills"
export GIT_TERMINAL_PROMPT=0
limit() { if command -v timeout >/dev/null; then timeout 10 "$@"; else "$@"; fi; }

mkdir -p "$SKILLS"
msg=""
if [ -d "$MIRROR/.git" ]; then
  if limit git -C "$MIRROR" fetch -q --depth 1 origin main 2>/dev/null; then
    git -C "$MIRROR" reset -q --hard FETCH_HEAD
  else
    msg="claude-skills: sync failed, using last synced version"
  fi
elif ! limit git clone -q --depth 1 --branch main "$URL" "$MIRROR" 2>/dev/null; then
  msg="claude-skills: first clone failed, skills not installed"
fi

for dir in "$MIRROR"/*/; do
  [ -f "$dir/SKILL.md" ] || continue
  name=$(basename "$dir")
  dest="$SKILLS/$name"
  if [ -L "$dest" ]; then
    case "$(readlink "$dest")" in
      */claude-skills/"$name" | "$MIRROR/$name") rm "$dest" ;; # link to a clone of this repo
      *) continue ;;
    esac
  elif [ -e "$dest" ]; then
    continue # not ours, never overwrite
  fi
  ln -s "$MIRROR/$name" "$dest"
done

# Skills removed from the repo
for link in "$SKILLS"/*; do
  [ -L "$link" ] && [ ! -e "$link" ] || continue
  case "$(readlink "$link")" in "$MIRROR"/*) rm "$link" ;; esac
done

if [ -n "$msg" ]; then sys="\"systemMessage\":\"$msg\","; else sys=""; fi
printf '{%s"hookSpecificOutput":{"hookEventName":"SessionStart","reloadSkills":true}}\n' "$sys"
exit 0
