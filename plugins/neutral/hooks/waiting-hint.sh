#!/bin/sh
# One line for the user when something in Neutral waits for them; silent otherwise, and it never blocks.
# Usage: waiting-hint.sh start|prompt. Turn it off with NEUTRAL_HINTS=off.

case "${NEUTRAL_HINTS:-}" in off | OFF | 0 | false | no) exit 0 ;; esac
command -v zof-neutral >/dev/null 2>&1 || exit 0
cat >/dev/null 2>&1

dir=${CLAUDE_PLUGIN_DATA:-${TMPDIR:-/tmp}/neutral-plugin}
mkdir -p "$dir" 2>/dev/null || exit 0
stamp="$dir/hint-checked"
shown="$dir/hint-shown"

# A prompt checks at most every 10 minutes, so typing never waits on the server.
if [ "${1:-start}" = prompt ] && [ -f "$stamp" ] && [ -n "$(find "$stamp" -mmin -10 2>/dev/null)" ]; then
  exit 0
fi
: >"$stamp" 2>/dev/null

out=$(zof-neutral waiting --json 2>/dev/null) || exit 0
total=$(printf '%s' "$out" | sed -n 's/.*"total": *\([0-9][0-9]*\).*/\1/p' | head -n 1)
case "$total" in '' | *[!0-9]*) exit 0 ;; esac

last=$(cat "$shown" 2>/dev/null)
printf '%s' "$total" >"$shown" 2>/dev/null
[ "$total" -gt 0 ] || exit 0
# A prompt repeats nothing the user already saw; a new session always says it once.
[ "${1:-start}" = prompt ] && [ "$total" = "$last" ] && exit 0

if [ "$total" -eq 1 ]; then what="1 thing waits"; else what="$total things wait"; fi
printf '{"systemMessage":"Neutral: %s for you. Run /neutral:status to see what."}\n' "$what"
exit 0
