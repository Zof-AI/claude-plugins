#!/bin/sh
# Runs the hint hook against a fake zof-neutral. Run: sh plugins/neutral/tests/waiting-hint.test.sh
here=$(cd "$(dirname "$0")" && pwd)
hook="$here/../hooks/waiting-hint.sh"
work=$(mktemp -d "${TMPDIR:-/tmp}/neutral-hint.XXXXXX")
bin="$work/bin"
mkdir -p "$bin"
fail=0

# The fake prints $FAKE_OUT and exits $FAKE_RC; it records each call.
cat >"$bin/zof-neutral" <<'FAKE'
#!/bin/sh
printf '%s\n' "$*" >>"$FAKE_LOG"
printf '%s' "$FAKE_OUT"
exit "${FAKE_RC:-0}"
FAKE
chmod +x "$bin/zof-neutral"

run() { # event out rc [extra env]
  printf '{"hook_event_name":"x"}' | env PATH="$bin:/usr/bin:/bin" CLAUDE_PLUGIN_DATA="$work/data" \
    FAKE_LOG="$work/log" FAKE_OUT="$2" FAKE_RC="$3" ${4:+"$4"} sh "$hook" "$1"
}
check() { # name actual expected
  if [ "$2" = "$3" ]; then echo "PASS $1"; else echo "FAIL $1: got [$2] want [$3]"; fail=1; fi
}
reset() { rm -rf "$work/data" "$work/log"; }
two='{"schema": 1, "total": 2, "waiting": []}'
one='{"schema":1,"total":1,"waiting":[]}'
none='{"schema": 1, "total": 0, "waiting": []}'
msg2='{"systemMessage":"Neutral: 2 things wait for you. Run /neutral:status to see what."}'
msg1='{"systemMessage":"Neutral: 1 thing waits for you. Run /neutral:status to see what."}'

reset; check "session start with waits says so" "$(run start "$two" 0)" "$msg2"
check "it asked with --json" "$(cat "$work/log")" "waiting --json"
check "compact JSON and one wait" "$(reset; run start "$one" 0)" "$msg1"
check "nothing waiting is silent" "$(reset; run start "$none" 0)" ""
check "a failing command is silent" "$(reset; run start "Sign in first" 4)" ""
check "unparseable output is silent" "$(reset; run start 'total: lots' 0)" ""
check "NEUTRAL_HINTS=off is silent" "$(reset; run start "$two" 0 NEUTRAL_HINTS=off)" ""
check "off asks nothing" "$(cat "$work/log" 2>/dev/null)" ""

reset; run start "$two" 0 >/dev/null
check "a prompt within 10 minutes asks nothing" "$(run prompt "$two" 0)" ""
check "only the start asked" "$(wc -l <"$work/log" | tr -d ' ')" "1"
touch -t 200001010000 "$work/data/hint-checked"
check "a later prompt with the same count stays quiet" "$(run prompt "$two" 0)" ""
touch -t 200001010000 "$work/data/hint-checked"
check "a later prompt with a new count says it" "$(run prompt "$one" 0)" "$msg1"

out=$(printf '' | env PATH="/usr/bin:/bin" CLAUDE_PLUGIN_DATA="$work/data2" sh "$hook" start); rc=$?
check "not installed: silent, exit 0" "$out:$rc" ":0"

if command -v node >/dev/null 2>&1; then
  if printf '%s' "$msg2" | node -e 'JSON.parse(require("fs").readFileSync(0,"utf8"))'; then
    echo "PASS message is JSON"
  else
    echo "FAIL message is JSON"; fail=1
  fi
fi
rm -rf "$work"
exit $fail
