---
name: app-tests
description: Test a desktop app, a mobile app or a routine in Zof, with the user's yes first, and wait for the result. Use when the user asks to "test my desktop app", "run a mobile test", "test the Android build" or "run the checkout routine".
---

# Test an app in Zof

Start a desktop app test, a mobile test or a routine run in Zof, then wait for its result. A run can use credits, so
it never starts without the user's explicit yes.

## Steps

1. **Which tool:** a Windows or Linux desktop app is `zof_start_desktop_test` (`routine_id` or `app`, optional
   `platform`, and optional `plan`, the plan's wording, to pick one of the app's routines). An Android build is `zof_start_mobile_test` (`build`, optional `goals`). A routine is `zof_run_routine`
   (`routine_id` or `name`). `zof_list_routines` lists the routines. Don't guess ids.
2. **Preview:** call the tool without `confirm_token`. It starts nothing.
   - If the error has `missing`, tell the user plainly what is missing, each item's `detail` with its `fix_url`, and
     stop. Don't confirm, and don't retry until the user says it's fixed.
   - If it has `choices`, ask the user to pick one, then preview again with that `field` set.
3. **Ask:** show the preview in plain words: `will_run`, `estimated_credits` and `cost_note`. Ask "Start it?" and
   stop. Wait for the answer.
4. **Start:** only after the user says yes, call the same tool again with the same arguments and the `confirm_token`.
   Give the user the `watch_url` straight away, so they can watch it live.
5. **Wait:** call `zof_wait_for_run` with the `run_id` and `kind`: `routine` for a desktop test or a
   routine, `mobile` for a mobile test (never `desktop` or `test`). While `finished` is false, call it again. Don't stop
   after one call. On a `rate_limited` error, wait `retry_after_s` seconds and call it again.
6. **Report:** say whether it passed (`result.passed`), the `summary`, each failure (`what` and `why`), any
   `findings`, and the `report_url`.

## Rules

- Never invent, guess or reuse a `confirm_token`. It is single-use, valid 10 minutes, and comes only from the preview.
  If it is `confirm_invalid`, preview again and ask again.
- If the user changes anything (app, build, goals, routine), preview again for a new token.
- If a call says the permission is missing (a 403, `forbidden`, or the `zof:run` scope), tell the user to run `/mcp`,
  choose `zof`, and reconnect to grant "Run tests". Don't retry.
- On any other tool error (`isError: true`), report `code` and `detail`.
