#!/usr/bin/env bash
# Brings the bot up to date. Backs up first, and goes back by itself when the new one doesn't start.
# Use:  bash UPDATE-BOT.sh          (as root, in this folder)
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
stop() { printf '\n[!!] %s\n' "$*" >&2; exit 1; }
[ -f .env ] || stop "Run DEPLOY-VPS.sh first."
healthy() { for _ in $(seq 60); do [ "$(docker inspect -f '{{.State.Health.Status}}' "$(docker compose ps -q bot)" 2>/dev/null || echo none)" = healthy ] && return 0; sleep 2; done; return 1; }

if [ -d .git ]; then
  [ -z "$(git status --porcelain --untracked-files=no)" ] || stop "Files in this folder were changed by hand. Nothing was updated."
  old=$(git rev-parse HEAD); git pull --ff-only
else old=""; echo "No Git here: using the files in this folder."; fi
if docker compose ps --status running -q bot | grep -q .; then docker compose exec -T bot node dist/cli/backup.js || stop "The backup failed, so nothing was updated."; fi
docker image inspect suluclip-discord-bot:latest >/dev/null 2>&1 && docker tag suluclip-discord-bot:latest suluclip-discord-bot:before
nice -n 10 docker compose build bot
docker compose up -d
if healthy; then echo; echo "RESULT ok: the bot is up to date."; docker image prune -f --filter label=com.docker.compose.project=suluclip-discord-bot >/dev/null 2>&1 || true; exit 0; fi
docker compose logs --tail 12 bot || true
docker image inspect suluclip-discord-bot:before >/dev/null 2>&1 || stop "The new bot doesn't start."
echo; echo "The new one doesn't start. Going back..."
docker tag suluclip-discord-bot:before suluclip-discord-bot:latest; docker compose up -d --no-build
[ -z "$old" ] || git reset -q --keep "$old"
healthy && stop "The bot runs again as it was before. The lines above say what was wrong." || stop "The old one doesn't start either. Look at: docker compose logs bot"
