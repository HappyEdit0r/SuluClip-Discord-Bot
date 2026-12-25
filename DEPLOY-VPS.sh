#!/usr/bin/env bash
# Puts the bot on a server as its own small service. It changes nothing of SuluClip, opens no port and leaves Nginx alone.
# Use:  bash DEPLOY-VPS.sh          (as root, in this folder)
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
say() { printf '\n%s\n' "$*"; }
stop() { printf '\n[!!] %s\n' "$*" >&2; exit 1; }
ask() { local a; read -r -p "$1" a </dev/tty; printf '%s' "$a"; }
hidden() { local a; read -r -s -p "$1" a </dev/tty; printf '\n' >/dev/tty; printf '%s' "$a"; }
get() { [ -f .env ] && sed -n "s/^$1=//p" .env | head -1 | tr -d '\r' || true; }
put() { # name, value: the value goes through the environment, so it never shows up in the list of running programs
  V="$2" awk -v k="$1" 'BEGIN{v=ENVIRON["V"]} index($0,k"=")==1{print k"="v; d=1; next} {print} END{if(!d) print k"="v}' .env >.env.new && cat .env.new >.env && rm -f .env.new; }

[ "$(id -u)" = 0 ] || stop "Run it as root: sudo bash DEPLOY-VPS.sh"
command -v docker >/dev/null || stop "Docker isn't here. SuluClip's setup installs it."
docker compose version >/dev/null 2>&1 || stop "Docker Compose is missing."
docker info >/dev/null 2>&1 || stop "Docker isn't running."
free_mb=$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo); disk_mb=$(df -Pm . | awk 'NR==2{print $4}')
say "Free memory: ${free_mb} MB. Free disk: ${disk_mb} MB."
[ "$free_mb" -ge 500 ] || stop "The bot needs 500 MB of free memory. Nothing was changed."
[ "$disk_mb" -ge 2500 ] || stop "The bot needs 2.5 GB of free disk. Nothing was changed."
port=$(get HTTP_PORT); port=${port:-8795}
if [ -z "$(docker compose ps -q bot 2>/dev/null || true)" ] && (exec 3<>"/dev/tcp/127.0.0.1/$port") 2>/dev/null; then stop "Something else uses port $port. Put another HTTP_PORT in .env."; fi

umask 077
[ -f .env ] || cp .env.example .env
chmod 600 .env
re_token='^[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{5,}\.[A-Za-z0-9_-]{20,}$'
while ! [[ "$(get DISCORD_TOKEN)" =~ $re_token ]]; do
  t=$(hidden "The bot token (you won't see it, just paste and press Enter): "); t=$(printf '%s' "$t" | tr -d '[:space:]')
  if [[ "$t" =~ $re_token ]]; then put DISCORD_TOKEN "$t"; else echo "That isn't a bot token. It's long and has two dots in it."; fi
done
while ! [[ "$(get GUILD_ID)" =~ ^[0-9]{15,22}$ ]]; do
  g=$(ask "Your Discord server's ID: "); g=$(printf '%s' "$g" | tr -d '[:space:]')
  if [[ "$g" =~ ^[0-9]{15,22}$ ]]; then put GUILD_ID "$g"; else echo "That's a long number. In Discord: hold or right-click the server, Copy Server ID."; fi
done
if [ -z "$(get AI_KEY)" ]; then a=$(hidden "A Gemini key for /ask (Enter: without AI): "); a=$(printf '%s' "$a" | tr -d '[:space:]'); [ -z "$a" ] || put AI_KEY "$a"; fi
[ -n "$(get DB_PASSWORD)" ] || put DB_PASSWORD "$(od -An -N24 -tx1 /dev/urandom | tr -d ' \n')"
[ -n "$(get BACKUP_KEY)" ] || put BACKUP_KEY "$(od -An -N24 -tx1 /dev/urandom | tr -d ' \n')"

say "This will:
  - build the bot and start two small containers (bot: up to 384 MB, database: up to 192 MB)
  - listen on 127.0.0.1:$port only
  - not touch SuluClip, its database, Nginx or the firewall"
[ "$(ask 'Go on? Type yes: ')" = yes ] || stop "Nothing was started."

mkdir -p backups queue; chown 1000:1000 backups; chmod 700 backups; chmod 755 queue
nice -n 10 docker compose build bot
docker compose up -d
say "Starting..."
for _ in $(seq 60); do
  s=$(docker inspect -f '{{.State.Health.Status}}' "$(docker compose ps -q bot)" 2>/dev/null || echo none)
  if [ "$s" = healthy ]; then
    say "RESULT ok: the bot is online. In Discord type /setup preview, then /setup apply."
    echo "Backups are in $(pwd)/backups. Keep a copy of BACKUP_KEY from .env somewhere else: without it they can't be opened."
    exit 0
  fi
  sleep 2
done
docker compose logs --tail 12 bot || true
docker compose stop bot >/dev/null 2>&1 || true
stop "The bot didn't start. The lines above say why. Fix it (nano .env) and run this again. SuluClip wasn't touched."
