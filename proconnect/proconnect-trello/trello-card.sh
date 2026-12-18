#!/usr/bin/env bash
# Create a card on the ProConnect Trello board, as the user (their API key + token).
#
#   trello-card.sh check
#   trello-card.sh create --title T [--desc D] [--list "To Do"] [--label Fédération | --no-label] [--no-assign] [--dry-run]
#
# Credentials: env TRELLO_KEY + TRELLO_TOKEN, else file ~/.config/trello/credentials
# (lines TRELLO_KEY=... and TRELLO_TOKEN=..., chmod 600). Sent in an Authorization
# header, never in the URL. Never printed.
set -euo pipefail

BOARD=7JCsbXX5
API=https://api.trello.com/1
CREDS=${TRELLO_CREDENTIALS:-$HOME/.config/trello/credentials}

die() { echo "trello-card: $*" >&2; exit 1; }

load_creds() {
  if [[ -z ${TRELLO_KEY:-} || -z ${TRELLO_TOKEN:-} ]] && [[ -f $CREDS ]]; then
    [[ $(stat -c %a "$CREDS") == 600 ]] || die "$CREDS must be chmod 600"
    TRELLO_KEY=$(sed -n 's/^TRELLO_KEY=//p' "$CREDS")
    TRELLO_TOKEN=$(sed -n 's/^TRELLO_TOKEN=//p' "$CREDS")
  fi
  [[ -n ${TRELLO_KEY:-} && -n ${TRELLO_TOKEN:-} ]]
}

# api METHOD PATH [curl args...]; authenticated if creds loaded
api() {
  local method=$1 path=$2; shift 2
  local auth=()
  [[ -n ${TRELLO_TOKEN:-} ]] && auth=(-H "Authorization: OAuth oauth_consumer_key=\"$TRELLO_KEY\", oauth_token=\"$TRELLO_TOKEN\"")
  curl -sS --fail-with-body -X "$method" "${auth[@]}" "$@" "$API$path"
}

# pick QUERY JSON_ARRAY KIND: exact name, else case-insensitive exact, else unique substring
pick() {
  local query=$1 json=$2 kind=$3 res
  res=$(jq -r --arg q "$query" '
    (map(select(.name == $q))) as $e
    | (map(select((.name | ascii_downcase) == ($q | ascii_downcase)))) as $ci
    | (map(select(.name | ascii_downcase | contains($q | ascii_downcase)))) as $sub
    | if ($e | length) == 1 then $e
      elif ($ci | length) == 1 then $ci
      else $sub end
    | map(.id + "\t" + .name) | .[]' <<<"$json")
  [[ -n $res ]] || die "no $kind matching '$query'. Available: $(jq -r 'map(.name) | join(" | ")' <<<"$json")"
  (( $(wc -l <<<"$res") == 1 )) || die "several ${kind}s match '$query': $(cut -f2 <<<"$res" | paste -sd'|')"
  echo "$res"
}

cmd_check() {
  load_creds || die "no credentials (env TRELLO_KEY/TRELLO_TOKEN or $CREDS)"
  local me board
  me=$(api GET "/members/me?fields=username,fullName") || die "token rejected"
  echo "OK as $(jq -r '.username + " (" + .fullName + ")"' <<<"$me")"
  board=$(api GET "/boards/$BOARD?fields=name&memberships=me") || die "cannot read board"
  jq -r '"Board: " + .name' <<<"$board"
}

cmd_create() {
  local title="" desc="" list="To Do" label="Fédération" assign=1 dry=0
  while (($#)); do
    case $1 in
      --title) title=$2; shift 2 ;;
      --desc) desc=$2; shift 2 ;;
      --list) list=$2; shift 2 ;;
      --label) label=$2; shift 2 ;;
      --no-label) label=""; shift ;;
      --no-assign) assign=0; shift ;;
      --dry-run) dry=1; shift ;;
      *) die "unknown arg: $1" ;;
    esac
  done
  [[ -n $title ]] || die "--title required"
  local have_creds=0
  load_creds && have_creds=1
  (( have_creds || dry )) || die "no credentials (env TRELLO_KEY/TRELLO_TOKEN or $CREDS)"

  local lists labels l lb="" me_id=""
  lists=$(api GET "/boards/$BOARD/lists?filter=open&fields=name")
  l=$(pick "$list" "$lists" list)
  if [[ -n $label ]]; then
    labels=$(api GET "/boards/$BOARD/labels?fields=name&limit=1000")
    lb=$(pick "$label" "$labels" label)
  fi
  if (( assign && have_creds )); then
    me_id=$(api GET "/members/me?fields=id" | jq -r .id)
  fi

  echo "List:   $(cut -f2 <<<"$l")"
  echo "Label:  ${lb:+$(cut -f2 <<<"$lb")}"
  echo "Assign: $( ((assign)) && echo me || echo no)"
  echo "Title:  $title"
  echo "Desc:   $desc"
  if (( dry )); then echo "(dry run, nothing created)"; return; fi

  local args=(--data-urlencode "idList=$(cut -f1 <<<"$l")" --data-urlencode "name=$title" --data-urlencode "desc=$desc" --data-urlencode "pos=top")
  [[ -n $lb ]] && args+=(--data-urlencode "idLabels=$(cut -f1 <<<"$lb")")
  [[ -n $me_id ]] && args+=(--data-urlencode "idMembers=$me_id")
  api POST /cards "${args[@]}" | jq -r '"Created: " + .shortUrl'
}

case ${1:-} in
  check) shift; cmd_check "$@" ;;
  create) shift; cmd_create "$@" ;;
  *) sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
