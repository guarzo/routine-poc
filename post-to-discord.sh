#!/usr/bin/env bash
# post-to-discord.sh — post a summary line + single embed to Discord.
#
# Usage:
#   ./post-to-discord.sh "summary line" "embed title" "embed body (markdown ok)"
#
# Requires DISCORD_WEBHOOK_URL in the environment.
# Uses Python for JSON construction (no jq dependency).

set -euo pipefail

if [[ -z "${DISCORD_WEBHOOK_URL:-}" ]]; then
  echo "ERROR: DISCORD_WEBHOOK_URL is not set" >&2
  exit 1
fi

if [[ $# -lt 3 ]]; then
  echo "Usage: $0 <summary> <embed_title> <embed_body>" >&2
  exit 2
fi

# Export args as env vars so Python reads them safely (no shell-escaping pitfalls).
export SUMMARY="$1"
export TITLE="$2"
export BODY="$3"

PAYLOAD=$(python3 <<'PY'
import json, os, datetime
print(json.dumps({
    "content": os.environ["SUMMARY"],
    "embeds": [{
        "title": os.environ["TITLE"],
        "description": os.environ["BODY"],
        "color": 5814783,
        "footer": {"text": "Card Yeti Routine"},
        "timestamp": datetime.datetime.now(datetime.timezone.utc).isoformat(),
    }],
}))
PY
)

# Discord returns 204 No Content on success.
HTTP_CODE=$(curl -sS -o /tmp/discord_response.txt -w "%{http_code}" \
  -H "Content-Type: application/json" \
  -X POST \
  -d "$PAYLOAD" \
  "$DISCORD_WEBHOOK_URL")

if [[ "$HTTP_CODE" == "204" ]]; then
  echo "✓ Posted to Discord (HTTP 204)"
  exit 0
else
  echo "ERROR: Discord returned HTTP $HTTP_CODE" >&2
  cat /tmp/discord_response.txt >&2
  exit 3
fi
