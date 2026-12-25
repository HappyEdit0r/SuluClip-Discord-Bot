# Status, 25 December 2026

What was really tried, and how. "Pretend Discord" is a stand-in on the test computer that keeps to Discord's rules about permissions, rank and limits. It isn't Discord itself.

## Works, tested with the pretend Discord and a real PostgreSQL

95 automated tests, all passed. The type check is clean and no known holes were found in the parts it uses (npm audit).

- **Server builder:** 11 categories, 50 channels, 27 roles. Preview changes nothing, a second run makes nothing new, deleted channels come back, opened staff channels are closed again, nothing is deleted. Only the owner. Works with and without Community.
- **Privacy:** no member, booster, VIP, partner or guest sees a staff or developer channel. Checked for every channel.
- **Welcome, goodbye, verifying** with a picture code, account age, 4 languages, self roles.
- **Tickets:** 8 topics, private, claim, priority, add people, close, open again, delete after a yes, transcript without personal details, stars, two quick presses make one ticket.
- **AI help:** answers only from the guide, limits, pause, falls back to the guide's text, "Talk to the team".
- **Moderation:** warn, time out, restrict, kick, ban, purge, cases, lock, anti-spam, anti-raid, alerts, ranks are respected.
- **Community:** XP with limits, level roles, leaderboard, polls, suggestions, bugs, showcase, giveaways, voice rooms.
- **GitHub news:** signature, no doubles, private repositories stay with the developers.
- **Monitor, control panel, backups, export and restore, reconnecting, restarting.**

## Works, rehearsed for real

- `DEPLOY-VPS.sh` and `UPDATE-BOT.sh` with Docker on a test computer: first start, wrong token refused, token never shown, update with a backup, and a broken update that went back by itself. The images came from a stand-in, because Docker Hub can't be reached from there. The bot used about 45 MB of memory and its database 40 MB.
- The questions of the setup, the check with Discord, and the built-in database, on Linux.
- The queue script, with a stand-in for SuluClip.

## Not tried yet

- **The real Discord.** This needs your token. Do it in a test server first.
- **The two .bat files on Windows.** They were written and read through, not run.
- **Your VPS.** Nothing was put there.
- A real AI key, and a real webhook from GitHub.
- The Punjabi, Hindi and Urdu texts were written by AI. Have someone who speaks them read `src/core/words.ts`.

## Missing: only you can give these

| What | For |
| --- | --- |
| Discord bot token | everything |
| Server ID | everything |
| Gemini key | AI answers in `/ask` (without it: the guide's own text) |
| Webhook secret and one Nginx line | GitHub news |
| Community switched on | forums and announcement channels |

## Not available, and why

Account linking, clip jobs, progress and finished-clip messages, captions, transcription and clip history: SuluClip has no API for other programs. The bot says so in `/suluclip features`. Nothing is faked.

Redis isn't used: one bot in one server doesn't need it.
