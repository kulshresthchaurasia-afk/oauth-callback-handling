#!/bin/bash
# Usage: apps.sh up|down|ps [app ...]
R="$(cd "$(dirname "$0")/.." && pwd)"; S="$R/_setup"
dc(){ case $1 in
 openseo)     shift; cd "$R/open-seo" && docker compose "$@";;
 openproject) shift; cd "$R/openproject-docker" && docker compose -f docker-compose.yml -f "$S/openproject.yml" "$@";;
 chatwoot)    shift; cd "$R/chatwoot" && docker compose -f docker-compose.production.yaml -f "$S/chatwoot.yml" "$@";;
 calcom)      shift; docker compose --env-file "$S/calcom.env" -f "$S/calcom.yml" "$@";;
 cap)         shift; cd "$R/cap" && docker compose -f docker-compose.yml -f "$S/cap.yml" "$@";;
 appflowy)    shift; cd "$R/appflowy-cloud" && docker compose -f docker-compose.yml -f "$S/appflowy.yml" "$@";;
 voicestudio) shift; cd "$R/voicestudio/deploy" && docker compose --profile cpu "$@";;
 *) echo "unknown app: $1" >&2; return 1;; esac; }
act=${1:?usage: apps.sh up|down|ps [app ...]}; shift
[ $# = 0 ] && set -- openseo openproject chatwoot calcom cap appflowy voicestudio
for a; do echo "== $a"; case $act in
 up) [ $a = chatwoot ] && (dc $a run --rm rails bundle exec rails db:chatwoot_prepare) ; (dc $a up -d);;
 down|ps) (dc $a $act);; esac; done
