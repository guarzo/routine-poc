# Card Yeti — Routine POC

This repo is operated by a scheduled Claude Code routine. The routine's job is to analyze PSA Partner Offers campaign data and post recommendations to Discord.

## Context

**Card Yeti** is a PSA-graded Pokémon card resale business. We run automated buying campaigns on PSA Partner Offers targeting cards at 70–80% of their Card Ladder (CL) value. Each campaign has:

- A **buy rate** (% of CL we're willing to pay)
- A **price floor** (don't buy below this absolute $)
- A **CL Confidence threshold** (skip if comp data is too thin)
- **Fills** — accepted offers, recorded with date and amount

## What you should do when this routine runs

1. Read `mock-campaigns.json` (later: query Supabase)
2. For each campaign, evaluate:
   - Is it getting fills at an expected rate?
   - Are any cards showing significant CL value drop (risk of overpaying)?
   - Is the buy rate too tight (zero fills) or too loose (flooded with offers)?
3. Generate 1–3 concrete recommendations (e.g., "lower Campaign 4 buy rate to 75%", "pause Campaign 2 — CL trending down 8% WoW")
4. Post a summary to Discord using `./post-to-discord.sh`

## Posting to Discord

Use the helper:

```bash
./post-to-discord.sh "Summary line" "Title of embed" "Body of embed"
```

The script reads `DISCORD_WEBHOOK_URL` from the environment. Do **not** log or echo the webhook URL anywhere.

## Output format

Keep the summary line short and scannable (< 100 chars). The embed body can be longer but stay under ~1500 chars — Discord truncates past 4096 and readers won't scroll that far anyway. Use markdown in the embed body (bold for campaign names, bullet points for recommendations).

## Constraints

- This is a POC. Do not attempt to write back to the repo, call external APIs, or do anything beyond read → analyze → post to Discord.
- If `DISCORD_WEBHOOK_URL` is unset, exit with a clear error — do not proceed silently.
- If `mock-campaigns.json` is malformed, post an error message to Discord and exit.
