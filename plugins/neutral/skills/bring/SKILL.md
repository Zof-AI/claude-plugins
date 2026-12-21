---
name: bring
description: Bring this folder's Claude Code or Codex work into a Neutral room as a new agent that picks up where you stopped. The person reviews the brief and presses Start in their browser.
argument-hint: "\"<room name or ID>\" [--from claude|codex] [--session <id>] [--brief-only]"
disable-model-invocation: true
allowed-tools: Bash(zof-neutral room *)
---

# Bring this work into a Neutral room

The user asked: `$ARGUMENTS`

1. **Room ID.** Run `zof-neutral room --json`. Find the room whose `id` equals the first argument, or whose `title`
   matches it ignoring case. Exactly one match: use its `id`. None or several: list the rooms briefly and ask which
   one. No argument: list them and ask. Don't guess.
2. **Options.** Pass on only these: `--from claude` or `--from codex`, `--session <id>` (needs `--from`) and
   `--brief-only`. Ignore anything else and say so.
3. **Check** that the room ID and any session ID contain only letters, digits, `_`, `-` and `.`. If one doesn't,
   stop and say so. Never put a room name, or any other text from the user, into the command: names can hold
   characters the shell would run.
4. **Run** from this folder, with each ID in single quotes:
   `zof-neutral room '<room id>' --bring --browser [--from claude|codex] [--session '<session id>'] [--brief-only]`
   `--browser` is required here: this shell has no terminal for the yes, so the room opens in the browser with the
   brief to review.
5. **Report** in two lines: the brief is open in the browser (give the link the command printed), and nothing starts
   until the user reads it and presses **Start**. Their folder and this session stay as they are; secret-looking
   files such as `.env` and keys are never brought in.

## When it fails

Answer in one line from the command's message, then stop. Never print a token, a cookie or a config value.

- Exit 5 (refused), for example another repository: say the server's reason. If it suggests `--brief-only`, offer to
  run again with it.
- "No Claude Code or Codex session worked in this folder": offer `--from` and `--session <id>`.
- "No room called ...": list the rooms from `zof-neutral room --json` and ask.
- "isn't set up for Neutral yet" or "No Neutral server": start one with `zof-neutral start`.
- "Sign in first" (exit 4): run `zof-neutral login`.
- "Couldn't reach" (exit 6): the server isn't running; start it with `zof-neutral start`.
- `command not found`: install with `uv tool install zof-neutral`.
