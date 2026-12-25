# SuluClip Discord Bot

**CREATE. CLIP. EDIT. SHARE.** One bot that builds and runs the server *SuluClip | AI Creator Studio*. Made by HXPPY.

It is its own project. It never touches SuluClip: other folder, other database, other containers.

What is tested and what isn't: [STATUS.md](STATUS.md).

## Start

1. Make the Discord application: [docs/DISCORD-APP.md](docs/DISCORD-APP.md) (10 minutes, works on a phone too).
2. Invite the bot to a **test server** first.
3. Start the bot, on your computer or on the server.
4. In Discord: `/setup preview` shows what it will make, `/setup apply` makes it.

**On a Windows computer.** Double-click `SETUP-WINDOWS.bat`, answer three questions, then `START-BOT.bat`. It brings its own PostgreSQL. The bot is online while that window is open.

**On the server, always online.** As root, in this folder: `bash DEPLOY-VPS.sh`. It asks for the token (hidden) and the server ID, says what it will do, and waits for your yes. It uses up to 576 MB of memory, listens on 127.0.0.1 only, and leaves Nginx and SuluClip alone. New version later: `bash UPDATE-BOT.sh` (backs up first, goes back by itself when the new one doesn't start).

Run it in **one** place at a time. Two bots with the same token answer everything twice.

## After the first setup

- Drag the bot's role to the top in Server Settings, Roles. It can only manage roles under its own.
- Give yourself **Founder** and your team their roles: `/panel`, Roles.
- Forums and announcement channels need Community: Server Settings, Enable Community (pick the rules channel and staff-chat when it asks), then `/setup apply` again. Discord only lets a person switch this on.
- Safety: Server Settings, Safety Setup: verification level Medium or higher, and two-step sign-in for moderators.
- Onboarding: `/setup onboarding` saves the questions, switched off. Discord wants 7 open channels to switch it on, and this server only opens after verifying. Most servers like this leave it off.

## Commands

| Who | Commands |
| --- | --- |
| Everyone | `/help` `/ask` `/rank` `/leaderboard` `/suggest` `/bug` `/showcase` `/room` `/language` `/suluclip` `/ping` |
| Support team | `/ticket` list, add, remove, and the buttons in each ticket |
| Moderators | `/warn` `/timeout` `/untimeout` `/restrict` `/unrestrict` `/purge` `/cases` `/raid` `/verify-member` `/poll` |
| Head moderators | `/kick` `/ban` `/unban` `/lock` `/giveaway` `/suggestion` |
| Administrators | `/monitor` |
| Owner | `/setup` `/panel` |

`/panel` has everything else: settings, channels, roles, AI, moderation, monitor, backups, and who did what.

## What it can't do

SuluClip has no way for other programs to sign in for a person. So linking accounts, starting clips from Discord, progress messages, captions and clip history **aren't available**, and the bot says so in `/suluclip features`. They can be built once SuluClip has such an API.

No bot can bring back deleted Discord messages.

## GitHub news (optional, server only)

1. In `.env`: `GITHUB_WEBHOOK_SECRET=` with a long random text (`openssl rand -hex 32`), then `docker compose up -d`.
2. Nginx has to hand on one address. Put this in the `server` block of your site, run `nginx -t`, then reload:

       location = /discord-bot/github { proxy_pass http://127.0.0.1:8795/github; client_max_body_size 2m; }

3. On GitHub, your repository, Settings, Webhooks, Add webhook: address `https://YOUR-SITE/discord-bot/github`, content type `application/json`, the same secret, and pick pushes, pull requests, issues, releases, deployment statuses and workflow runs.

Everything goes to the private developer channels. Only a published release of a **public** repository is also posted for members.

## SuluClip's video queue in the monitor (optional, server only)

    echo '* * * * * root bash /opt/suluclip-discord-bot/scripts/queue-status.sh' > /etc/cron.d/suluclip-bot-queue

and in `.env`: `QUEUE_FILE=/app/queue/queue.json`, then `docker compose up -d`. The script only reads three numbers.

## Backups

Every day, encrypted with `BACKUP_KEY`, the newest 14, in `backups/`. Keep a copy of the key apart from the server: without it a backup can't be opened.

    docker compose stop bot
    docker compose run --rm bot node dist/cli/restore.js backups/FILE.backup --replace
    docker compose start bot

On Windows: stop the bot, then `npm run restore -- backups\FILE.backup --replace`.

## Change the server plan

`templates/suluclip.json` has every role, category and channel. Add something, start the bot again, and `/setup apply` makes only what is new. The answers of `/ask` come from `knowledge/*.md`.

## Safety

- The token is only in `.env` on the computer the bot runs on. Did it leak? Developer Portal, Bot, **Reset Token**.
- The bot isn't an administrator. It has the permissions in `src/setup/blueprint.ts` and nothing more.
- Kicks, bans, deleting messages and deleting tickets ask first. Setup never deletes anything.
- Emails, phone numbers, passwords, keys and card numbers are taken out of tickets, transcripts, bug reports and AI questions.

## Work on it

    npm ci && npm run check && npm test

The tests want an empty PostgreSQL database whose name ends in `_test` (`TEST_DATABASE_URL`). Discord is played by a stand-in (`tests/discord.ts`) that keeps to Discord's rules about permissions and rank. `src/core` is the frame, `src/setup` the server builder, `src/features` one file per feature, `src/services` the parts without Discord.
