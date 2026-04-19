# Card Yeti — Routine POC

Proof of concept for a Claude Code Routine that reads mock campaign data, generates recommendations, and posts them to Discord via webhook.

**Goal:** prove the cloud routine can reach Discord before wiring up Supabase + real analysis.

## Setup checklist

### 1. Create the Discord webhook (1 min)

1. In your Discord server, pick (or create) a channel like `#card-yeti-routines`
2. Channel settings → **Integrations** → **Webhooks** → **New Webhook**
3. Name it "Claude Code Routines", pick the channel, click **Copy Webhook URL**
4. Treat this URL like a password — anyone with it can post to your channel

### 2. Test the webhook locally (30 sec)

Before touching Claude Code, make sure the webhook itself works:

```bash
export DISCORD_WEBHOOK_URL="https://discord.com/api/webhooks/..."
./test-webhook.sh
```

You should see a test message show up in your Discord channel. If this fails, fix it here — no point involving routines until the webhook works standalone.

### 3. Push this repo to GitHub (2 min)

```bash
cd card-yeti-routine-poc
git init
git add .
git commit -m "Initial POC scaffold"
gh repo create card-yeti-routine-poc --private --source=. --push
```

(Or create via the web UI and push.)

### 4. Create the routine (5 min)

Go to **https://claude.ai/code/routines** → **New routine**:

- **Name:** `Card Yeti — POC Discord Test`
- **Repository:** `card-yeti-routine-poc` (the one you just pushed)
- **Prompt:** *(paste the contents of `ROUTINE_PROMPT.md`)*
- **Environment variables:**
  - `DISCORD_WEBHOOK_URL` — your webhook URL from step 1
- **Network:** allow egress to `discord.com` and `discordapp.com`
- **Triggers:**
  - **API trigger** (lets you fire it on-demand for testing)
  - **Schedule trigger** — nightly at 2:00 AM ET (the real use case)

### 5. Fire it manually (30 sec)

From the routine page, click **Run now** (or hit the API endpoint with the provided bearer token). Watch Discord.

If a formatted analysis message appears — **POC succeeds**, we can wire up Supabase next.

If it fails, check the session transcript at `claude.ai/code/routines` for the error.

## What's in this repo

| File | Purpose |
|---|---|
| `CLAUDE.md` | Orientation for the routine session — explains the repo |
| `ROUTINE_PROMPT.md` | The prompt you paste into the routine config |
| `post-to-discord.sh` | Helper script that posts a message+embed to Discord |
| `test-webhook.sh` | Standalone test (step 2) — no routine needed |
| `mock-campaigns.json` | Fake PSA campaign data for the routine to "analyze" |

## Next steps (after POC passes)

1. Swap `mock-campaigns.json` reads for Supabase queries (add `SUPABASE_URL` + `SUPABASE_SERVICE_ROLE_KEY` env vars, allow `*.supabase.co` egress)
2. Lift your real campaign-analysis skill into `skills/campaign-analysis/SKILL.md` and reference it from `CLAUDE.md`
3. Add a `reports/` directory and have the routine commit its analysis each night for audit trail
4. Tune the Discord output format (embeds per campaign vs. summary, etc.)
