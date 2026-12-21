---
name: rooms
description: List the Neutral rooms you can open, with their agents and how recent they are. Use when the user asks "what rooms do I have?", "show my Neutral rooms" or wants a room's name before bringing work in.
allowed-tools: Bash(zof-neutral room --json)
---

# My Neutral rooms

1. Run `zof-neutral room --json`. Change nothing else.
2. It prints `{"schema": 1, "rooms": [...]}`, newest first. Each room has `id`, `title`, `agents`, `yours` and
   `updated_at` (Unix seconds). Show a short table: name (or "Untitled"), agents, "yours" or "shared with you", and
   how long ago. Keep the ID in the last column, since a room can be named by it.
3. No rooms: say so, and that adding an agent to a chat, or sharing one, makes a room.
4. End with one line: `/neutral:bring "<room>"` brings this folder's work into a room, and `zof-neutral room "<room>"`
   opens it in a terminal.

If the command fails, see "When it fails" in `/neutral:status`, and use the same one-line answers.
