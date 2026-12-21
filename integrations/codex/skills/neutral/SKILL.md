---
name: neutral
description: Neutral from Codex. "$neutral rooms" lists your rooms, "$neutral status" shows what waits for you, and "$neutral bring <room>" brings this folder's work into a room as a new agent. Use when the user mentions Neutral rooms, asks what waits for them in Neutral, or wants to bring this work into a room.
---

# Neutral

The user's words after `$neutral` pick the action: `rooms`, `status`, or `bring "<room>" [options]`. With none, run
`status`. Every action is a `zof-neutral` command on this computer; it reaches the Neutral server, so if the sandbox
blocks the network, ask to run it outside the sandbox. Never print a token, a cookie or a config value.

## rooms

Run `zof-neutral room --json`. It prints `{"schema": 1, "rooms": [...]}`, newest first, each with `id`, `title`,
`agents`, `yours` and `updated_at` (Unix seconds). Show name, agents, "yours" or "shared with you", how long ago,
and the ID. With none, say that adding an agent to a chat, or sharing one, makes a room.

## status

Run `zof-neutral waiting --json`. It prints `{"schema": 1, "total": N, "waiting": [...]}`; each entry has `kind`,
`room`, `agent`, `asker`, `count` and `link`. An `approval` is "`<agent>` in `<room>` waits for your OK"; a `request`
is "`<asker>` asked your `<agent>` in `<room>` something". Give each its link: the answer is given on that page, by a
signed-in browser, never from here. With `total` 0, say "Nothing is waiting for you in Neutral."

## bring

Only when the user asks for it. First run `zof-neutral room --json` and find the room whose `id` equals the user's
room, or whose `title` matches it ignoring case. Exactly one match: use its `id`; otherwise list the rooms and ask,
don't guess. Check that the room ID and any session ID contain only letters, digits, `_`, `-` and `.`; never put a
room name or other user text into the command. Then run from this folder, with each ID in single quotes:
`zof-neutral room '<room id>' --bring --browser`, adding only `--from claude|codex`, `--session '<session id>'` and
`--brief-only` if the user gave them. Then say the brief is open in the browser (give the printed link), and nothing
starts until the user presses **Start**. Their folder and this session stay as they are, and secret-looking files
such as `.env` and keys are never brought in.

## When it fails

One line, then stop:

- `command not found`: install with `uv tool install zof-neutral`.
- "No Neutral server to ask" or "Couldn't reach": start one with `zof-neutral start`, or set the team server with
  `zof-neutral config set --global server=<url>`.
- "Sign in first": run `zof-neutral login`.
- Anything else, such as a refusal: show the command's own message, unchanged. If it suggests `--brief-only`, offer it.
