---
name: bring
description: Bring this folder's Claude Code or Codex work into a Neutral room as a new agent that picks up where you stopped. The person reviews the brief and presses Start in their browser.
argument-hint: "\"<room name or ID>\" [--from claude|codex] [--session <id>] [--brief-only]"
disable-model-invocation: true
allowed-tools: Bash(zof-neutral room *)
---

# Bring this work into a Neutral room

The user asked: `$ARGUMENTS`

1. **Room.** The first argument is the room's name or ID. If none was given, run `zof-neutral room --json`, list the
   rooms briefly and ask which one. Don't guess.
2. **Options.** Pass on only these, as given: `--from claude` or `--from codex`, `--session <id>` (needs `--from`),
   `--brief-only`. Ignore anything else and say so.
3. **Run** from this folder, with the room name quoted:
   `zof-neutral room "<room>" --bring --browser [options]`
   `--browser` is required here: this shell has no terminal for the yes, so the room opens in the browser with the
   brief to review.
4. **Report** in two lines: the brief is open in the browser (give the link the command printed), and nothing starts
   until the user reads it and presses **Start**. Their folder and this session stay as they are; secret-looking
   files such as `.env` and keys are never brought in.

## When it fails

Answer in one line from the command's message, then stop. Never print a token, a cookie or a config value.

- Exit 5 (refused), for example another repository: say the server's reason. If it suggests `--brief-only`, offer to
  run again with it.
- "No Claude Code or Codex session worked in this folder": offer `--from` and `--session <id>`.
- "No room called ...": run `zof-neutral room --json` and offer the closest names.
- "isn't set up for Neutral yet" or "No Neutral server": start one with `zof-neutral start`.
- "Sign in first" (exit 4): run `zof-neutral login`.
- `command not found`: install with `uv tool install zof-neutral`.
