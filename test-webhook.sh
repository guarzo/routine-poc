#!/usr/bin/env bash
# test-webhook.sh — verify your Discord webhook works before setting up any routine.
# Run locally with DISCORD_WEBHOOK_URL set.

set -euo pipefail

if [[ -z "${DISCORD_WEBHOOK_URL:-}" ]]; then
  echo "ERROR: export DISCORD_WEBHOOK_URL before running" >&2
  echo "  export DISCORD_WEBHOOK_URL='https://discord.com/api/webhooks/...'" >&2
  exit 1
fi

./post-to-discord.sh \
  "✅ Webhook test — if you see this, Discord is wired up correctly" \
  "Card Yeti Routine POC" \
  "This is a standalone test of the Discord webhook. No routine or cloud session involved — just your local machine posting directly.

If this works, you're clear to set up the Claude Code routine and test again from the cloud."
