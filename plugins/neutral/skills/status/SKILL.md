---
name: status
description: What waits for you in Neutral - agents asking for your OK, and teammates' requests to your agents - with the page to answer each on. Use when the user asks "does anything need me in Neutral?", "what's waiting for me?" or after a Neutral hint.
allowed-tools: Bash(zof-neutral waiting --json)
---

# What waits for me in Neutral

1. Run `zof-neutral waiting --json`. Change nothing else.
2. It prints `{"schema": 1, "total": N, "waiting": [...]}`. Each entry has `kind`, `room`, `agent`, `asker`, `count`
   and `link`.
   - `approval`: "`<agent>` in `<room>` waits for your OK" (add the count when it is more than 1).
   - `request`: "`<asker>` asked your `<agent>` in `<room>` something".
   Give each its `link`. Say that the answer is given on that page: only a signed-in browser may decide, so never
   try to approve or decline from here.
3. `total` 0: say "Nothing is waiting for you in Neutral."

## When it fails

Answer in one line, then stop. Never print a token, a cookie or a config value.

- `command not found`: Neutral isn't installed here. Install it with `uv tool install zof-neutral`, or
  `curl -fsSL https://raw.githubusercontent.com/Zof-AI/neutral/main/scripts/install_oss.sh | sh`.
- "No Neutral server to ask" or "Couldn't reach": start one with `zof-neutral start`, or set the team server with
  `zof-neutral config set --global server=<url>`.
- "Sign in first": run `zof-neutral login`.
- Anything else: show the command's own message, unchanged.
