#!/usr/bin/env bash
# Tests for proconnect/proconnect-trello/trello-card.sh, w/o network: curl = tests/fake-curl.
#
#   tests/trello-card.test.sh
# Conditions are single-quoted on purpose: t() evals them after each run.
# shellcheck disable=SC2016
set -uo pipefail

here=$(cd "$(dirname "$0")" && pwd)
script=$here/../proconnect/proconnect-trello/trello-card.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

mkdir "$tmp/bin"
ln -s "$here/fake-curl" "$tmp/bin/curl"
export PATH="$tmp/bin:$PATH" CURL_LOG=$tmp/curl.log

key=test-key token=test-token-s3cr3t
pass=0 fail=0
out="" status=0

# run [creds|nocreds] ARGS...: runs the script, sets $out (stdout+stderr) and $status
run() {
  local mode=$1; shift
  : >"$CURL_LOG"
  if [[ $mode == creds ]]; then
    out=$(TRELLO_KEY=$key TRELLO_TOKEN=$token TRELLO_CREDENTIALS="$tmp"/none "$script" "$@" 2>&1)
  else
    out=$(env -u TRELLO_KEY -u TRELLO_TOKEN TRELLO_CREDENTIALS="$tmp"/none "$script" "$@" 2>&1)
  fi
  status=$?
}

ok() { echo "✓ $1"; pass=$((pass + 1)); }
ko() { echo "✗ $1"; echo "  status=$status"; while IFS= read -r l; do echo "  | $l"; done <<<"$out"; fail=$((fail + 1)); }
# t NAME CONDITION...: CONDITION is evaluated after the last run
t() { local name=$1; shift; if eval "$*"; then ok "$name"; else ko "$name"; fi; }

has() { grep -qF -- "$1" <<<"$out"; }
called() { grep -qxF -- "$1" "$CURL_LOG"; }
writes() { grep -qxE -- 'POST|PUT|DELETE' "$CURL_LOG"; }

# --- usage / args
run nocreds
t "no command → usage, exit 1" '(( status == 1 )) && has "trello-card.sh check"'

run nocreds create --desc d --dry-run
t "create w/o --title refused" '(( status != 0 )) && has "--title required"'

run nocreds create --title T --bogus
t "unknown arg refused" '(( status != 0 )) && has "unknown arg: --bogus"'

# --- credentials
run nocreds check
t "check w/o creds fails" '(( status != 0 )) && has "no credentials"'

printf 'TRELLO_KEY=%s\nTRELLO_TOKEN=%s\n' "$key" "$token" >"$tmp/creds"
chmod 644 "$tmp/creds"
: >"$CURL_LOG"
out=$(env -u TRELLO_KEY -u TRELLO_TOKEN TRELLO_CREDENTIALS="$tmp"/creds "$script" check 2>&1); status=$?
t "creds file not chmod 600 refused" '(( status != 0 )) && has "must be chmod 600" && ! writes'

chmod 600 "$tmp/creds"
: >"$CURL_LOG"
out=$(env -u TRELLO_KEY -u TRELLO_TOKEN TRELLO_CREDENTIALS="$tmp"/creds "$script" check 2>&1); status=$?
t "check w/ creds file OK" '(( status == 0 )) && has "OK as jdoe (Jane Doe)" && has "Board: ProConnect"'
t "token never printed" '! has "$token" && ! has "$key"'
t "token sent in Authorization header" 'grep -q "^Authorization: OAuth .*oauth_token=\"$token\"" "$CURL_LOG"'
t "token never in a URL" '! grep "^https://" "$CURL_LOG" | grep -qF "$token"'

# --- create
run nocreds create --title "New card" --dry-run
t "create dry run works w/o creds (public board)" '(( status == 0 )) && has "dry run, nothing created"'
t "create dry run writes nothing" '! writes'
t "create default list To Do + label Fédération" 'has "List:   📋 To Do" && has "Label:  Fédération"'

run creds create --title "New card" --desc "Some desc"
t "create posts card" '(( status == 0 )) && has "Created: https://trello.com/c/NEW" && called POST'
t "create sends list, label, title, desc" 'called "idList=L1" && called "idLabels=B1" && called "name=New card" && called "desc=Some desc"'
t "create assigns user by default" 'called "idMembers=ME"'

run creds create --title T --no-assign --no-label
t "--no-assign / --no-label" '(( status == 0 )) && ! grep -q "^idMembers=" "$CURL_LOG" && ! grep -q "^idLabels=" "$CURL_LOG"'

run creds create --title T --list doing
t "list: unique substring, any case" '(( status == 0 )) && called "idList=L2"'

run creds create --title T --list "do"
t "list: ambiguous substring refused, nothing written" '(( status != 0 )) && has "several lists match" && ! writes'

run creds create --title T --list nope
t "list: no match refused, lists available ones" '(( status != 0 )) && has "no list matching" && has "Code Review" && ! writes'

run creds create --title T --label Bug
t "label: exact match wins over case-insensitive one" '(( status == 0 )) && called "idLabels=B2"'

run creds create --title T --label BUG
t "label: several case-insensitive matches refused" '(( status != 0 )) && has "several labels match" && ! writes'

# --- update
run creds update --card MINE --list review --dry-run
t "update dry run shows change, writes nothing" '(( status == 0 )) && has "List:   📋 To Do -> Code Review" && ! writes'

run creds update --card https://trello.com/c/MINE/42-fix-login --list review
t "update parses card URL, moves card to top" '(( status == 0 )) && grep -q "^https://api.trello.com/1/cards/MINE?" "$CURL_LOG"'
t "update sends PUT w/ list" 'called PUT && called "idList=L3" && called "pos=top" && has "Updated: https://trello.com/c/MINE"'

run creds update --card MINE --add-label Bug --remove-label fédé
t "update adds / removes labels" '(( status == 0 )) && called "value=B2" && called "https://api.trello.com/1/cards/C1/idLabels/B1"'

run creds update --card MINE --desc ""
t "update can clear desc" '(( status == 0 )) && called "desc="'

run creds update --card MINE
t "update w/o change refused" '(( status != 0 )) && has "nothing to change" && ! writes'

run creds update --card OTHER --title X
t "update refuses card user isn't member of" '(( status != 0 )) && has "isn'"'"'t a member" && ! writes'

run creds update --card OTHER --title X --not-mine
t "update other card w/ --not-mine" '(( status == 0 )) && called PUT && called "name=X"'

run creds update --card FOREIGN --title X --not-mine
t "update refuses card from another board, even --not-mine" '(( status != 0 )) && has "not on ProConnect board" && ! writes'

run creds update --card NOPE --title X
t "update unknown card refused" '(( status != 0 )) && has "card NOPE not found" && ! writes'

run nocreds update --card MINE --title X --dry-run
t "update needs creds, even dry run" '(( status != 0 )) && has "no credentials"'

# --- checklist
run creds checklist --card MINE --name PRs --item "a" --item "[x] b" --dry-run
t "checklist dry run shows items, writes nothing" '(( status == 0 )) && has "Checklist: PRs" && has "  [ ] a" && has "  [x] b" && ! writes'

run creds checklist --card MINE --name PRs --item "PR one" --item "[x] PR two"
t "checklist posts checklist then items in order" '(( status == 0 )) && called "https://api.trello.com/1/cards/C1/checklists" && called "name=PRs" && has "Updated: https://trello.com/c/MINE"'
t "checklist items: unchecked / checked w/o prefix" 'grep -A2 -xF "name=PR one" "$CURL_LOG" | grep -qxF "checked=false" && grep -A2 -xF "name=PR two" "$CURL_LOG" | grep -qxF "checked=true"'

run creds checklist --card MINE --name Existing --item a
t "checklist refuses a name already on the card" '(( status != 0 )) && has "already on this card" && ! writes'

run creds checklist --card MINE --name PRs
t "checklist w/o --item refused" '(( status != 0 )) && has "at least one --item" && ! writes'

run creds checklist --card OTHER --name PRs --item a
t "checklist refuses card user isn't member of" '(( status != 0 )) && has "isn'"'"'t a member" && ! writes'

run creds checklist --card OTHER --name PRs --item a --not-mine
t "checklist other card w/ --not-mine" '(( status == 0 )) && called "https://api.trello.com/1/cards/C2/checklists"'

echo
echo "$pass passed, $fail failed"
(( fail == 0 ))
