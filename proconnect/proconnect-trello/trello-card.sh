#!/usr/bin/env bash
# Create or update cards on the ProConnect Trello board, as the user (their API key + token).
#
#   trello-card.sh check
#   trello-card.sh create --title T [--desc D] [--list "To Do"] [--label Fédération | --no-label] [--no-assign] [--dry-run]
#   trello-card.sh update --card URL|ID [--list L] [--title T] [--desc D] [--add-label L] [--remove-label L] [--not-mine] [--dry-run]
#   trello-card.sh checklist --card URL|ID --name N --item TEXT [--item '[x] TEXT'...] [--not-mine] [--dry-run]
#     (update/checklist refuse cards the user isn't a member of, unless --not-mine;
#      checklist refuses a name already on the card; '[x] ' prefix = checked item)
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

# load_card SHORTLINK NOT_MINE: sets $c (card JSON) and $mine; dies if not on board or not user's
load_card() {
  local board_id me_id
  c=$(api GET "/cards/$1?fields=name,desc,idBoard,idList,idMembers,shortUrl&list=true&labels=true") || die "card $1 not found"
  board_id=$(api GET "/boards/$BOARD?fields=id" | jq -r .id)
  [[ $(jq -r .idBoard <<<"$c") == "$board_id" ]] || die "card not on ProConnect board"
  me_id=$(api GET "/members/me?fields=id" | jq -r .id)
  mine=$(jq -r --arg m "$me_id" '.idMembers | index($m) != null' <<<"$c")
  [[ $mine == true ]] || (( $2 )) || die "user isn't a member of this card (use --not-mine after explicit OK)"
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

cmd_update() {
  local card="" list="" title="" desc="" desc_set=0 add="" rm="" not_mine=0 dry=0
  while (($#)); do
    case $1 in
      --card) card=$2; shift 2 ;;
      --list) list=$2; shift 2 ;;
      --title) title=$2; shift 2 ;;
      --desc) desc=$2; desc_set=1; shift 2 ;;
      --add-label) add=$2; shift 2 ;;
      --remove-label) rm=$2; shift 2 ;;
      --not-mine) not_mine=1; shift ;;
      --dry-run) dry=1; shift ;;
      *) die "unknown arg: $1" ;;
    esac
  done
  card=${card##*/c/}; card=${card%%/*}
  [[ -n $card ]] || die "--card required"
  [[ -n $list$title$add$rm ]] || (( desc_set )) || die "nothing to change"
  load_creds || die "no credentials (env TRELLO_KEY/TRELLO_TOKEN or $CREDS)"

  local c mine lists labels l="" la="" lr=""
  load_card "$card" "$not_mine"

  if [[ -n $list ]]; then
    lists=$(api GET "/boards/$BOARD/lists?filter=open&fields=name")
    l=$(pick "$list" "$lists" list)
  fi
  if [[ -n $add$rm ]]; then
    labels=$(api GET "/boards/$BOARD/labels?fields=name&limit=1000")
    [[ -n $add ]] && la=$(pick "$add" "$labels" label)
    [[ -n $rm ]] && lr=$(pick "$rm" "$labels" label)
  fi

  echo "Card:   $(jq -r '.shortUrl + "  " + .name' <<<"$c")"
  echo "Mine:   $mine"
  [[ -n $l ]] && echo "List:   $(jq -r .list.name <<<"$c") -> $(cut -f2 <<<"$l")"
  [[ -n $title ]] && echo "Title:  -> $title"
  (( desc_set )) && echo "Desc:   -> $desc"
  [[ -n $la ]] && echo "Label:  + $(cut -f2 <<<"$la")"
  [[ -n $lr ]] && echo "Label:  - $(cut -f2 <<<"$lr")"
  if (( dry )); then echo "(dry run, nothing changed)"; return; fi

  local id args=()
  id=$(jq -r .id <<<"$c")
  [[ -n $l ]] && args+=(--data-urlencode "idList=$(cut -f1 <<<"$l")" --data-urlencode "pos=top")
  [[ -n $title ]] && args+=(--data-urlencode "name=$title")
  (( desc_set )) && args+=(--data-urlencode "desc=$desc")
  (( ${#args[@]} )) && api PUT "/cards/$id" "${args[@]}" >/dev/null
  [[ -n $la ]] && api POST "/cards/$id/idLabels" --data-urlencode "value=$(cut -f1 <<<"$la")" >/dev/null
  [[ -n $lr ]] && api DELETE "/cards/$id/idLabels/$(cut -f1 <<<"$lr")" >/dev/null
  echo "Updated: $(jq -r .shortUrl <<<"$c")"
}

cmd_checklist() {
  local card="" name="" items=() not_mine=0 dry=0
  while (($#)); do
    case $1 in
      --card) card=$2; shift 2 ;;
      --name) name=$2; shift 2 ;;
      --item) items+=("$2"); shift 2 ;;
      --not-mine) not_mine=1; shift ;;
      --dry-run) dry=1; shift ;;
      *) die "unknown arg: $1" ;;
    esac
  done
  card=${card##*/c/}; card=${card%%/*}
  [[ -n $card ]] || die "--card required"
  [[ -n $name ]] || die "--name required"
  (( ${#items[@]} )) || die "at least one --item required"
  load_creds || die "no credentials (env TRELLO_KEY/TRELLO_TOKEN or $CREDS)"

  local c mine id existing item text checked
  load_card "$card" "$not_mine"
  id=$(jq -r .id <<<"$c")
  existing=$(api GET "/cards/$id/checklists?fields=name&checkItems=none")
  jq -e --arg n "$name" 'any(.[]; .name == $n)' <<<"$existing" >/dev/null && die "checklist '$name' already on this card"

  echo "Card:      $(jq -r '.shortUrl + "  " + .name' <<<"$c")"
  echo "Mine:      $mine"
  echo "Checklist: $name"
  for item in "${items[@]}"; do
    [[ $item == '[x] '* ]] && echo "  [x] ${item#\[x\] }" || echo "  [ ] $item"
  done
  if (( dry )); then echo "(dry run, nothing changed)"; return; fi

  local cl
  cl=$(api POST "/cards/$id/checklists" --data-urlencode "name=$name" | jq -r .id)
  for item in "${items[@]}"; do
    text=$item checked=false
    [[ $item == '[x] '* ]] && { text=${item#\[x\] }; checked=true; }
    api POST "/checklists/$cl/checkItems" --data-urlencode "name=$text" --data-urlencode "checked=$checked" --data-urlencode "pos=bottom" >/dev/null
  done
  echo "Updated: $(jq -r .shortUrl <<<"$c")"
}

case ${1:-} in
  check) shift; cmd_check "$@" ;;
  create) shift; cmd_create "$@" ;;
  update) shift; cmd_update "$@" ;;
  checklist) shift; cmd_checklist "$@" ;;
  *) sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
