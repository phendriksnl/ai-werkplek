#!/usr/bin/env bash
# opencode-projecten [map]: meldt elke submap van ~/projecten (of [map]) aan bij de opencode-server,
# zodat hij als project in de web-UI en in de CLI verschijnt. Veilig om herhaaldelijk te draaien.
set -euo pipefail

BASIS="${1:-$HOME/projecten}"
URL="${OPENCODE_URL:-http://127.0.0.1:4096}"
SERVICE_JSON="${OPENCODE_SERVICE_JSON:-$HOME/.config/opencode/service.json}"

mkdir -p "$BASIS"

# Wacht tot service.json bestaat (de server maakt dit aan bij eerste start).
for _ in $(seq 30); do
  [ -s "$SERVICE_JSON" ] && break
  sleep 1
done

if [ ! -s "$SERVICE_JSON" ]; then
  echo "opencode-projecten: $SERVICE_JSON niet gevonden, sla aanmelden over." >&2
  exit 0
fi

PW="$(jq -r '.password // empty' "$SERVICE_JSON")"
api() {
  if [ -n "$PW" ]; then
    curl -fsS --config - "$@" <<<"user = \"opencode:$PW\""
  else
    curl -fsS "$@"
  fi
}

for _ in $(seq 30); do
  api -o /dev/null "$URL/api/project" 2>/dev/null && break
  sleep 1
done

n=0
shopt -s nullglob
for d in "$BASIS"/*/; do
  d="${d%/}"
  [ -d "$d" ] || continue
  api -o /dev/null -G --data-urlencode "location[directory]=$d" "$URL/api/location" && n=$((n + 1))
done
echo "opencode-projecten: $n projecten aangemeld uit $BASIS"
