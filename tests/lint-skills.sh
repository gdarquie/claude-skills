#!/usr/bin/env bash
# Check every SKILL.md of the repo: layout, frontmatter, name, description.
#
#   tests/lint-skills.sh           repo checks (CI)
#   tests/lint-skills.sh --local   + links in ~/.claude/skills pointing into this clone
set -uo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
errors=0
err() { echo "✗ $*" >&2; errors=$((errors + 1)); }

declare -A seen

# Layout: <name>/SKILL.md or <project>/<name>/SKILL.md (see claude/sync-skills)
while IFS= read -r f; do
  rel=${f#"$root"/}
  depth=$(tr -cd / <<<"$rel" | wc -c)
  (( depth == 1 || depth == 2 )) || err "$rel: SKILL.md must be at <name>/ or <project>/<name>/"

  dir=$(basename "$(dirname "$f")")
  [[ $(sed -n 1p "$f") == --- ]] || { err "$rel: no frontmatter (line 1 must be ---)"; continue; }
  end=$(awk 'NR > 1 && /^---$/ { print NR; exit }' "$f")
  [[ -n $end ]] || { err "$rel: frontmatter not closed"; continue; }
  fm=$(sed -n "2,$((end - 1))p" "$f")

  name=$(sed -n 's/^name: *//p' <<<"$fm")
  desc=$(sed -n 's/^description: *//p' <<<"$fm")

  [[ -n $name ]] || { err "$rel: no name"; continue; }
  [[ $name == "$dir" ]] || err "$rel: name '$name' != dir '$dir'"
  [[ $name =~ ^[a-z0-9-]{1,64}$ ]] || err "$rel: name must be lowercase letters, digits, hyphens, ≤ 64 chars"
  if [[ -n ${seen[$name]:-} ]]; then
    err "$rel: name '$name' already used by ${seen[$name]} (flat namespace in ~/.claude/skills)"
  fi
  seen[$name]=$rel

  [[ -n $desc ]] || err "$rel: no description"
  (( ${#desc} <= 1024 )) || err "$rel: description > 1024 chars"
  # Multi-line YAML (|, >, or an indented continuation) breaks the 1-line rule
  [[ $desc != '|'* && $desc != '>'* ]] || err "$rel: description must be 1 line"
  grep -q '^ ' <<<"$fm" && err "$rel: indented frontmatter line (multi-line value?)"
  # Plain (unquoted) YAML scalar: ': ' starts a mapping, ' #' a comment → claude.ai rejects the skill
  if [[ $desc != \"* && $desc != \'* ]] && [[ $desc == *': '* || $desc == *' #'* || $desc == *: ]]; then
    err "$rel: description has ': ' or ' #' (invalid unquoted YAML), rephrase or quote it"
  fi
  [[ -n $(sed -n "$((end + 1)),\$p" "$f" | tr -d '[:space:]') ]] || err "$rel: empty body"
done < <(find "$root" -name SKILL.md -not -path '*/.git/*' | sort)

(( ${#seen[@]} )) || err "no SKILL.md found"

if [[ ${1:-} == --local ]]; then
  links=${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}
  for l in "$links"/*; do
    [[ -L $l ]] || continue
    target=$(readlink "$l")
    [[ $target == "$root"/* ]] || continue
    [[ -f $l/SKILL.md ]] || err "$l -> $target: dangling (skill moved?)"
  done
  for name in "${!seen[@]}"; do
    [[ -e $links/$name ]] || err "${seen[$name]}: not linked in $links"
  done
fi

if (( errors )); then
  echo "$errors error(s)" >&2
  exit 1
fi
echo "✓ ${#seen[@]} skills OK"
