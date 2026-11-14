#!/usr/bin/env bash
# Upload firebase/database.rules.json to the RTDB, then check public reads.
# Uses the RTDB secret from homeassistant/secrets.yaml (./scripts/secrets.sh decrypt).
set -euo pipefail
cd "$(dirname "$0")/.."

U=$(grep '^firebase_health_url' homeassistant/secrets.yaml | sed -E 's/^[^:]+: *"?([^"]*)"?$/\1/')
BASE=${U%%/health.json*}
AUTH=${U#*\?}

curl -sf -m 10 -X PUT --data-binary @firebase/database.rules.json \
  "$BASE/.settings/rules.json?$AUTH" >/dev/null
echo "Rules uploaded. Public read check (no auth):"
for p in presence/state health/last health; do
  printf '  %-14s %s\n' "$p" "$(curl -s -m 10 -o /dev/null -w '%{http_code}' "$BASE/$p.json?shallow=true")"
done
