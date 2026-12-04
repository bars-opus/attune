# Planning To-dos and Reminders Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. Subagents use Opus.

**Goal:** A To-dos view on the Planning home that gathers every open checklist item with an owner or a due date across the couple's plans. Items can be ticked off in place. Morning reminders go out on the due day, an optional weekly nudge goes out when a goal falls behind its pace, and two switches in Settings → Notifications control both.

**Architecture:** The server comes first. One read RPC (`list_planning_todos`) feeds the view. One pg_cron job (`planning_enqueue_reminders`, every 15 minutes) selects reminders and queues them into `scheduled_notifications`, the same queue, quiet-hours guard, copy guard and OneSignal worker (`process-scheduled-notifications`) every other scheduled push uses. A private ledger (`planning_reminder_log`) gives the "once per item, once per goal per week" guarantees. Ticking reuses `set_planning_block_item_checked` and the Planning outbox. The switches are two new columns on `notification_settings`, written through the existing notifier.

**Tech Stack:** Flutter 3.29, Riverpod 2 (AsyncNotifier family), GoRouter, Supabase PG17 (pg_cron, plpgsql SECURITY DEFINER), Deno edge function (allowlist only), psql against the scratch DB `attune_spec3a`.

**Spec:** the owner-approved brief of 2026-12-03 (sections A, B and C, relayed by the coordinator); there is no separate spec file. Precedents this plan argues from:
- `supabase/migrations/20261026100000_journal_reminders.sql` + `20261202140000_journal_reminder_days.sql`: the per-user scheduled push in SQL (pg_cron, `notification_recipient_tz`, account holds, a source key per local day, catch-up within the day only)
- `supabase/migrations/20261014130000_together_daily.sql`: the `*/15` cron with a 08:00–10:00 local morning window
- `supabase/migrations/20261012200900_planning_couple_blocks.sql` (`planning_enqueue_countdown_pushes`, push `type` `planning_entry` with `entry_id`)
- `supabase/migrations/20261017170000_quiet_hours.sql` (an engine-level 22:00–08:00 deferral on every queued push) and `20261017180000_push_copy.sql` (no plan titles on a lock screen)
- `supabase/migrations/20261018140000_quiet_states.sql` (`quiet_states`, `user_is_quiet`)
- `supabase/migrations/20261018100000_relationship_lifecycle_v2.sql` (`relationship_cancel_pending_pushes` cancels pending rows by `metadata->>'relationship_id'`)
- `lib/features/planning/domain/goal_pace.dart` (the pace rule this plan ports to SQL)

## Global Constraints

- Work on main; no commits unless the owner asks; never deploy; never run dart format on pre-existing files (only new files).
- Migrations: new files in supabase/migrations with timestamps later than every existing one (latest existing is 20261202140010; use 20261203xxxxxx), explicit GRANTs to authenticated for client-touched tables/RPCs, RLS on new tables, REVOKE from anon/public where the repo does.
- SQL contract tests only on the local database attune_spec3a (or a clone created and dropped by the test); never attune_test; never run local_pg_setup.sh or local_pg_grants.sql. Find the existing SQL test pattern under supabase/tests and how they're run.
- Don't touch Opinions client code, in-chat Games code, Profile, or lib/features/auth/**/auth_exports.dart.
- Reuse shared widgets (CardInkWell, InfoRowWidget, AppDivider, SemanticContainerWidget, CircleAppBar, SearchFormField, SchimmerSkeletonLines, PlaceholderCard, AppTextFormField, PillTextButton, ConfirmationDialog); never a second version of a widget; app bars use CircleAppBar.
- Copy: never "you both"/"both of you" in user-facing text — use the couple's chosen chat name (coupleNameProvider) where a group name is needed; "Both of us" as a filter label was approved by the owner. Displayed dates use MyDateFormat. Calm onSurface error text, never error-red for ordinary failures. l10n keys in lib/i10n/app_en.arb (others fall back), regenerate with: flutter gen-l10n --arb-dir=lib/i10n --template-arb-file=app_en.arb --output-dir=lib/i10n/generated --output-localization-file=app_localizations.dart --no-synthetic-package
- Accessibility: 48dp targets, semantics labels, reduce motion respected, large text.
- Haptics: selectionHaptic() on checkbox/radio/chip changes (lib/core/ui/selection_haptic.dart).
- Never update the 3 healing journal_list goldens (pre-existing failures).
- Subagents use Opus.
- Every phase carries Algorithm Quality Review Checklist v3.1 evidence (`lib/architecture/algorithms/algorithm_quality_review_checklist.md`), using the scoping below and the phase's evidence map.

How the repo runs a SQL file (precedent: `docs/superpowers/plans/2026-10-18-chat-w2-media.md`):
`psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f <file>`. Each contract file is one `BEGIN … ROLLBACK` that `RAISE EXCEPTION 'CONTRACT VIOLATED: …'` on failure and `\echo`s `PASS` at the end (style: `supabase/tests/journal_reminder_days_contracts.sql`, `supabase/tests/planning_recent_contracts.sql`). Run all psql commands **from the repo root** (the pace grid is read by a relative `\copy`).

**Before Task 1, make sure the scratch DB is current.** Run `psql -X -d attune_spec3a -Atc "select exists(select 1 from information_schema.columns where table_name='journal_reminder_settings' and column_name='iso_weekdays')"`. If it prints `f`, apply every migration newer than the DB's newest one, in filename order, with the psql command above. They are existing repo migrations; applying them to the scratch DB is allowed.

## Decisions (made here; open questions for the owner are at the end)

1. **Where "top of Planning" is.** A compact **To-dos card** goes first in the Planning tab's list header (`planning_home_screen.dart` `_categories` → `ReorderableListView.builder(header: …)`), directly above the existing `PlanningRecentSection`. It shows up to three of *your* open to-dos (overdue first) and a "See all" link that opens a full **PlanningTodosScreen** with the Mine / Both of us / Overdue filters. `home_card_order` is the Conversations home's card order (`lib/features/chat/data/home_card_order_repository.dart`), so it doesn't apply here. Like Recent, the card shows nothing while loading, on failure, or when there are no to-dos, so the categories below never wait on it. The full screen has the skeleton, empty and error states.
2. **What counts as a to-do (the view).** An item in a live **checklist** block that is unchecked, in an `active`, non-template, non-deleted plan, in a non-deleted, **non-hidden** category (Recent's rule, `20261015140000_planning_recent.sql`), with `assigned_to IS NOT NULL OR due_date IS NOT NULL`. Expense lines aren't to-dos, because they can't be ticked. **Amended by the final-review I-1 fix (owner decision):** the list also carries the dated Home & bills Expenses lines the reminder job sends, as `kind: 'bill'` rows with no tick box (tapping opens the plan), so a reminder's tap always lands on a list that holds what it mentions. `assigned_to` in the list follows the job's rule 6 (a member as is; anyone outside the couple reads as unassigned).
3. **Scheduling precedent.** SQL generator plus pg_cron, like `enqueue_journal_reminders` (`*/15`) and `together_enqueue_daily` (`*/15`, morning window). Delivery is the existing `process-scheduled-notifications` worker → OneSignal (`supabase/functions/process-scheduled-notifications/index.ts`). `send-checkin-reminders` is not used: it is deliberately unscheduled (`20261018130400_checkin_reminders.sql` header).
4. **Morning, time zone and quiet.** A reminder fires in the recipient's local window **[08:00, 11:00)**, from `notification_recipient_tz(user)`: the phone's zone, then Planning's, then presence. A null zone means **no reminder** (never guessed; `20261017160000_user_timezone.sql`, quiet-hours review C1). Cron runs every 15 minutes, so a late or skipped run catches up inside the window. A day whose whole window is missed is skipped, never moved (journal ruling M-1). Quiet hours (22:00–08:00) are already enforced for every queued row by `scheduled_notifications_quiet_guard`; the window never overlaps them. **Quiet for a while**: a person with a `quiet_states` row where `until > p_now` gets nothing (their partner is unaffected). An open `account_holds` row also suppresses (journal precedent).
5. **Copy is owned by the server**, in English, like every other queued push (`20261012200900`, `20261018130400`). It never contains an item text or plan title (`20261017180000_push_copy.sql`, F8 (4)).
6. **Deep links.** A one-item to-do push and a goal nudge both use the existing `type: 'planning_entry'` with `relationship_id` and `entry_id`. They open the plan through today's handler, even on older app builds. A to-do push also carries `item_id`, which the new build uses to scroll to and highlight the item (this needs `item_id` added to the worker's data allowlist; an owner deploy). A multi-item push whose items are all in one plan is `type: 'planning_entry'` with that `entry_id` and no `item_id` (final-review I-1 fix); a multi-item push across plans is `type: 'planning_todos'` with `relationship_id` and opens the To-dos screen. On an older build `planning_todos` falls to `default` → Home.
7. **Opt-ins.** These are two columns on `public.notification_settings`: `planning_todo_reminders boolean NOT NULL DEFAULT true` and `planning_goal_nudges boolean NOT NULL DEFAULT false`. The table already has RLS `users_own_settings` and `GRANT SELECT, INSERT, UPDATE … TO authenticated` (`20261202130000_client_table_grants.sql`), and table-level grants cover new columns. A missing row means the defaults (`coalesce`).
8. **Rollback switch.** `feature_flags` row `planning_reminders`, seeded **on** (the owner's flags-on testing programme). When it is off, the job returns 0 and queues nothing. The To-dos view is additive and has no flag.
9. **Correctness fix found while reading (flag to the owner).** `goal_pace.dart` `_days` subtracts two *local* midnights and takes `.inDays`. Across a spring-forward DST change that span is 23 h, so it counts **0** days instead of 1. SQL date subtraction is exact, so Task 3 makes Dart use UTC calendar dates, which keeps the two sides in parity. Behaviour changes only on DST-crossing spans.

## Checklist v3.1 scoping

Scope tags: `[ALL]`; `[SERVICE]` (the read RPC); `[ASYNC]` (the cron generator and the prune job); `[MUTATION]` (the tick, the settings write, the generator's queue and ledger inserts); `[UI]`; `[MOBILE]` (push deep links, offline tick). **Skipped:** `[FIN]`, because no money is moved or computed (a home_bills expense line's *due date* is read; its amount never is), so 2.19–2.23 are N/A. `[UI-WEB]` is skipped because the app is native-mobile only, so 7.6 is N/A.

### The selection algorithm (specified precisely; implemented in Task 4, ported rule in Task 3)

**Inputs** (all read inside one transaction at `p_now timestamptz`, the DB clock; no client clock is involved):
- `planning_block_items i` ⋈ `planning_blocks b` ⋈ `planning_entries e` ⋈ `planning_categories c` ⋈ `relationships r`
- per person: `notification_recipient_tz(u)`, `notification_settings` (two columns), `quiet_states`, `account_holds`
- `planning_reminder_log` (ledger), `feature_flags('planning_reminders')`

**To-do rule.** For each item and each recipient `u`, `T(i, u)` is a to-do reminder candidate iff all of the following hold:
1. `i.deleted_at IS NULL`, `i.checked_at IS NULL`, `i.due_date IS NOT NULL`
2. `b.deleted_at IS NULL`, and either `b.block_type = 'checklist'` or (`b.block_type = 'expenses'` and `c.seed_key = 'home_bills'`) (see Open question 1)
3. `e.deleted_at IS NULL`, `NOT e.is_template`, `e.status = 'active'` (done or archived plans, and "Put away gently", never remind)
4. `c.deleted_at IS NULL`, `c.hidden_at IS NULL`
5. `r.status = 'active'`, `r.chat_archived_at IS NULL` (paused, ended, archived and sealed relationships, and a person who left, get nothing)
6. recipients: `{i.assigned_to}` if `i.assigned_to ∈ {r.user_a, r.user_b}`, otherwise `{r.user_a, r.user_b} \ {NULL}` (unassigned, or the assignee's account is gone, which sets `assigned_to` NULL)
7. `tz = notification_recipient_tz(u)` is not NULL; `local_day = (p_now AT TIME ZONE tz)::date`; `local_time = (p_now AT TIME ZONE tz)::time ∈ [08:00, 11:00)`
8. `fire_day = i.due_date - 1` if `c.seed_key = 'home_bills'`, otherwise `i.due_date`; and `fire_day = local_day`
9. `coalesce(ns.planning_todo_reminders, true)`
10. no `quiet_states q` with `q.user_id = u AND q.until > p_now`; no `account_holds h` with `h.user_id = u AND h.resolved_at IS NULL`
11. no ledger row `('todo', i.id, u, '')`, so each item is reminded to each person at most once, ever (see Open question 2)

**Grouping.** The candidates for `(u, local_day)` become **one** row in `scheduled_notifications` with `source_key = 'planning_todo:' || u || ':' || local_day`. The source key's unique index means one push per person per local day across any number of runs. The ledger rows for exactly that group's items are written **only if the push row was inserted**. Where `n_today` is the count with `due_date = local_day` and `n_tomorrow` is the count with `due_date = local_day + 1` (only home_bills), the copy is (title always `To-dos`):

| n_today | n_tomorrow | body |
|---|---|---|
| 1 | 0 | `1 thing is due today.` |
| k>1 | 0 | `k things are due today.` |
| 0 | 1 | `1 thing is due tomorrow.` |
| 0 | k>1 | `k things are due tomorrow.` |
| a>0 | b>0 | `<a> things due today, <b> tomorrow.` (`1 thing due today, …` when a = 1), e.g. `3 things due today, 1 tomorrow.` |

The payload is `{type:'planning_entry', relationship_id, entry_id, item_id}` when the group has one item; `{type:'planning_entry', relationship_id, entry_id}` when it has several, all in one plan (`count(DISTINCT entry_id) = 1`; final-review I-1 fix, migration `20261203100500`); otherwise `{type:'planning_todos', relationship_id}`. All add `title` and `body`. **Invariant I7 (final-review I-1):** a reminder's tap lands on a screen holding every item it mentions: a `planning_entry` push names only items of that plan, and every item of a `planning_todos` push is in the recipient's `list_planning_todos` under Mine (contract C26).

**Goal rule.** A goal entry `e` is one where `c.seed_key = 'goals'` and rules 3–5 hold. Its *progress block* `b` is the first live `progress` block by `(sort_key, id)`. Pace inputs, from the existing functions `planning_v2_block_computed(b)` and `planning_v2_progress_pace(b)` (`20261018230000_planning_goals.sql`):
- checklist mode (`coalesce(b.payload->>'mode','numeric') = 'checklist'`): `done = computed.done`, `total = computed.total`
- numeric mode: `done = computed.current`, `total = coalesce(b.target_minor, 0)`
- `target_date = pace.target_date`, `started_on = pace.started_on`

For each member `u` with `coalesce(ns.planning_goal_nudges, false)`, a nudge candidate also needs rules 7 and 10 and `planning_goal_behind_pace(done, total, started_on, target_date, local_day)`, with no ledger row `('goal', e.id, u, to_char(local_day, 'IYYY-IW'))`. **At most one goal nudge per person per local day** (`source_key = 'planning_goal:' || u || ':' || local_day`), choosing the candidate with the earliest `target_date`, then the lowest `entry_id`. The rest wait for later mornings, each still at most once per ISO week. The payload is `{type:'planning_entry', relationship_id, entry_id, title:'Your goal', body:'A small step this week would get it back on pace.'}`.

**`planning_goal_behind_pace(done, total, started_on, target_date, today)` ports `planningGoalPace(...) is PaceBehind` (goal_pace.dart lines 52–82):**
```
total <= 0                          -> false   (null pace)
done >= total                       -> false   (PaceReached)
target_date IS NULL                 -> false   (null pace)
days_left := target_date - today
days_left < 0                       -> false   (PaceOverdue)
days_left = 0                       -> false   (PaceDueToday)
done <= 0                           -> false   (PaceNotStarted)
elapsed := greatest(1, today - coalesce(started_on, today))     -- "a goal made today has had one day"
needed  := ceil((total - done)::numeric * elapsed / done)
behind  := needed > days_left       -- PaceBehind iff not (needed <= days_left)
```

**Outputs:** rows in `scheduled_notifications` (status `pending`, `scheduled_for = p_now`, `delivery_channel` default `push`) and rows in `planning_reminder_log`. The function returns the number of push rows queued.

**Invariants (each pinned by a contract in Task 4):**
- I1. Per (person, local day): at most one to-do push and at most one goal push.
- I2. Per (item, person): at most one to-do reminder, ever. Per (goal, person, ISO week): at most one nudge.
- I3. No push ever contains an item text or a plan title.
- I4. Nothing for a person who is quiet, on hold, opted out, has no known zone, or is outside their window. Nothing for an inactive relationship, a done, archived, deleted or template plan, a hidden or deleted category, a deleted block, or a checked or deleted item.
- I5. Re-running the job (any number of times, concurrently or not) changes nothing after the first run in a window (idempotency).
- I6. Every queued row carries `relationship_id`, so `relationship_cancel_pending_pushes` cancels it on pause or end.

**Edge cases and their rulings:**
- **DST.** The window is wall-clock local time and DST jumps happen overnight, so the window exists exactly once on change days. The source key is per local date, so a fall-back day can't double-send. (Contract C14.)
- **Time-zone boundaries.** Partners in different zones are each evaluated on their own local date. An unassigned item reaches each partner on that partner's due morning. (Contract C15.)
- **Travel.** A zone change that repeats a local date (flying west) can't send twice, because of the source key and the ledger (C16). A change that skips a window (flying east) skips that day's reminder. This is accepted and documented.
- **Item set or ticked after the morning push.** An item ticked before the run is excluded (C6). An item ticked after queueing can still be in a push sent within about a minute (the worker runs every minute). This is accepted: no change to `set_planning_block_item_checked` (a shared core RPC). An item given today's date after that day's push gets no reminder (the person-day key exists). This is accepted and documented.
- **Overdue.** The rule only fires on `fire_day = local_day`, and the ledger blocks repeats, so overdue items are never nagged. (C7.)
- **Plan deleted, archived or put away after queueing.** `put_planning_entry_away` already cancels pending `planning_entry` rows for its entry (`20261018140400`). Grouped rows go out with neutral copy that opens the To-dos list, which no longer shows the item. Accepted.
- **Relationship paused, ended or sealed after queueing.** `relationship_cancel_pending_pushes` cancels by `relationship_id` (I6, contract C19). Because the ledger was written, no re-send after a resume; that is stricter than the spec, and accepted.
- **Duplicate cron runs.** `pg_try_advisory_xact_lock(hashtext('planning_enqueue_reminders'))` makes an overlapping run return 0. The source keys and `ON CONFLICT DO NOTHING` on the ledger cover anything else. (Task 5 concurrency script.)
- **Clock skew.** Only the DB clock (`now()` passed as `p_now`) is used. The client's own clock is used only for the To-dos *display* (overdue = before the device's today), which never affects what is sent.
- **A late quiet-hours deferral.** A row queued in the morning is sent within minutes. If the worker were more than 11 h behind, the guard would defer it to 08:00 next day and "due today" would be stale. Accepted (Review Focus 4); the quiet guard is not modified (a shared core trigger).

### Which checklist items apply

| # | Applies? | Why / where proven |
|---|---|---|
| 1.1 / 2.18 Idempotency | Yes | Generator: source keys plus the ledger (Tasks 4, 5). Tick: `p_op_id` replay through `planning_applied_ops` (existing) plus the outbox (Task 7) |
| 1.2 Timeouts | Partial | Client RPCs use the existing Supabase client timeouts; the worker's OneSignal timeout is unchanged. No new external calls |
| 1.3 Graceful degradation | Yes | Card hidden on failure; screen error state with Try again (Task 8); offline tick goes to the outbox (Task 7); flag off means no pushes (Task 4) |
| 1.4 / 1.5 AuthN/Z | Yes | `list_planning_todos` calls `planning_v2_actor` (Task 2); the job and the ledger are revoked from clients (Tasks 1, 4) |
| 1.6 / 2.16 Concurrency | Yes | Advisory lock, unique source key, ledger PK (Tasks 4, 5); tick outbox ordering (Task 7) |
| 1.7 State | Yes | All state is in the DB; the client caches only provider state |
| 1.8 Complexity | Yes | Read: O(k log k), k ≤ 200 open to-dos per couple, via the partial index. Job: O(d) items due within a ±2-day UTC band (partial index on `due_date`) plus O(g) goals of opted-in people; the per-person tz lookup is O(1) indexed (Tasks 2, 4, 5) |
| 1.9 Consistency | Yes | Read-your-writes for your own tick; the partner's view refetches on `planning_change_signals` (eventual, seconds) |
| 1.10 Rollback paths | Yes | The job runs in one transaction: push insert and ledger insert commit together or not at all (Task 4, contract C20) |
| 1.11 Privacy | Yes | The ledger holds UUIDs and a week string only; push copy has no titles (I3); retention via prune (Task 5) |
| 1.12 Cost | Yes | Estimate in Task 5's EXPLAIN notes |
| 2.1 Input validation | Yes | `p_relationship_id` uuid typed; RPC refuses non-members; settings columns are booleans |
| 2.2 No dynamic SQL | Yes | grep in Task 5 |
| 2.3 Constant-time secrets | N/A | No secrets compared |
| 2.4 / 5.5 No leakage | Yes | `planning:not_found` for strangers (Task 2); UI copy through `planningErrorMessage` (Task 8) |
| 2.5 / 2.14 / 3.1 Limits and pagination | Yes | Read capped at 200 with `truncated` (Task 2); the outbox is capped at 200 (existing); the ledger is pruned (Task 5) |
| 2.6 Output sanitisation | Yes | Item text rendered as plain `Text` |
| 2.7–2.9 Secrets | Yes | None added; secret scan in final verification |
| 2.10 / 2.13 Resources | Yes | No new streams or controllers beyond Riverpod-owned ones; the highlight reveal loop is bounded to 8 frames and checks `mounted` (Task 9) |
| 2.12 / 2.15 Bounded work | Yes | The job's loops are set-based; the reveal loop is bounded |
| 2.17 Pure logic isolated | Yes | `planning_todos.dart` filtering and labels are pure (Task 6); `planning_goal_behind_pace` is IMMUTABLE (Task 3) |
| 3.2 No N+1 | Yes | The read RPC builds rows in one query (no per-row `planning_v2_item_object`) |
| 3.3 Indexes / EXPLAIN | Yes | Two partial indexes (Task 1); EXPLAIN recorded (Task 5) |
| 3.4 Cache | N/A | Provider state only; refetch on change signal |
| 3.7 / 3.8 Backpressure / rate limit | Yes | The generator caps each person at ≤ 1 to-do push and ≤ 1 goal push per day by construction; the read RPC is per-couple and capped |
| 3.9 / 3.10 Retry | Yes | Existing outbox (6 attempts, jitter; permanent errors dropped) and the worker's `MAX_ATTEMPTS = 5` are unchanged; a tick on a deleted item (`not_found`) is not retried (Task 7) |
| 4.1 / 4.5 Logs | Partial | SQL jobs log through `cron.job_run_details`; the function returns its count. No client logging of item text |
| 4.4 No PII in logs | Yes | No `debugPrint` of item text or names (grep in final verification) |
| 4.6–4.10, 4.12–4.13 | N/A | No service of our own; Supabase-managed. Repo-wide gap noted, as in planning-v2-p1-checklist-evidence.md |
| 4.11 Configuration | Yes | The window (08:00, 11:00), list cap 200 and ledger retention 21 days are named once each: SQL `planning_reminder_window_ok` and `list_planning_todos`'s `c_cap`; Dart `planningTodosCardShown = 3` |
| 4.14 DLQ | Existing | The worker marks `failed` after 5 attempts |
| 5.1 Actionable errors | Yes | "Couldn't load your to-dos." plus Try again; tick failure via `showPlanningError` |
| 5.2 / 5.3 Latency | Yes | Skeleton (PlaceholderCard) on the first frame; filters are local (no RPC) |
| 5.6 Accessibility | Yes | 48dp tick targets and chips, semantics labels, 200% text, reduce motion (Tasks 8, 9, 10) |
| 6.1 Edge cases | Yes | DST, zones, travel, window boundaries 07:59/08:00/10:59/11:00, null zone, unassigned, gone assignee, empty list, 200-cap (Tasks 2, 3, 4, 6) |
| 6.2 Failure tests | Yes | RPC failure, tick `not_found`, tick offline, settings save failure (Tasks 7, 8, 10) |
| 6.3 Concurrency tests | Yes | Two-session SQL script on a cloned DB (Task 5) |
| 6.4 Negative tests | Yes | Every I4 exclusion; failed tick restores the row and queues nothing (Tasks 4, 7) |
| 6.5 Property tests | Yes | A 1500-case seeded grid with Dart↔SQL parity for the pace rule; monotonicity properties (Task 3) |
| 6.6 Determinism | Yes | `p_now` parameter; seeded grid |
| 6.7 Coverage | Yes | `flutter test --coverage` line coverage recorded per phase (branch not measured, as in repo precedent) |
| 6.8 Mutation | Yes | Named mutants per contract task (Tasks 2, 3, 4) |
| 6.9–6.12 Perf, soak, load, chaos | N/A beyond EXPLAIN | No long-running service; the cron is bounded by indexes (Task 5) |
| 7.1–7.3 Scans | Yes | No new dependencies; analyze plus secret grep in final verification |
| 7.4 Least privilege | Yes | Ledger: no client grants; job: service_role only; read RPC: authenticated only (Tasks 1, 2, 4) |
| 7.5 TLS | Platform | Supabase/OneSignal HTTPS |
| 8.1 Rollback | Yes | Tier 2: `UPDATE feature_flags SET enabled=false WHERE key='planning_reminders'` stops all pushes at once; `SELECT cron.unschedule('planning_reminders')`; the client view is additive (a revert of the card line) |
| 8.2 Smoke | Owner step | The post-deploy smoke SQL is in Task 5 (run by the owner on hosted) |

## Review Focus

1. **An unassigned to-do while the partners are in different time zones.** Each partner must get exactly one reminder on *their own* local due morning, never two and never a day early. Pinned by Task 4 contract C15.
2. **One partner is in "Quiet for a while" and the other isn't.** The quiet person gets nothing; the other still gets the unassigned item; once quiet ends inside the same window, the first person gets it on the next run. Pinned by Task 4 contract C9.
3. **Ticking from the To-dos list while offline, then reopening the app.** The tick is queued in the Planning outbox, the row stays gone (overlay of pending ops), and nothing is lost. A tick on an item the partner deleted restores nothing and says so calmly. Pinned by Task 7 tests `offline tick is queued and the row stays hidden after refetch` and `a deleted item: the row goes, a calm message`.
4. **A morning with three things due today and one home_bills thing tomorrow.** The person gets exactly one push, `3 things due today, 1 tomorrow.`, with no item text or plan title anywhere in the payload. Pinned by Task 4 contracts C3 and C18.
5. **Large text (200%) and narrow phones on the To-dos rows and filter chips.** No overflow, ticks stay 48dp and chips wrap. Pinned by Task 8 test `200% text: rows and chips lay out without overflow` and Task 9 card test.

---

# Phase 1: Server (migrations, scheduled job, SQL contracts)

Ends green when every Phase 1 contract passes on `attune_spec3a`, the neighbouring contracts still pass, and the pace parity test passes in Dart under both UTC and `TZ=America/Toronto`.

### Task 1: Schema: opt-in columns, ledger, indexes, flag, grants

**Files:**
- Create: `supabase/migrations/20261203100000_planning_todos_reminders_schema.sql`
- Create: `supabase/migrations/20261203100010_planning_todos_reminders_grants.sql`
- Test: `supabase/tests/planning_todos_reminders_schema_contracts.sql`

**Interfaces:**
- Produces:
  - `public.notification_settings.planning_todo_reminders boolean NOT NULL DEFAULT true`
  - `public.notification_settings.planning_goal_nudges boolean NOT NULL DEFAULT false`
  - `public.planning_reminder_log(kind text CHECK (kind IN ('todo','goal')), subject_id uuid NOT NULL, user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE, period text NOT NULL DEFAULT '', sent_at timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (kind, subject_id, user_id, period))`, RLS on, no policies, no client grants
  - index `planning_block_items_todo_idx ON public.planning_block_items (relationship_id) WHERE deleted_at IS NULL AND checked_at IS NULL AND (assigned_to IS NOT NULL OR due_date IS NOT NULL)`
  - index `planning_block_items_due_open_idx ON public.planning_block_items (due_date) WHERE deleted_at IS NULL AND checked_at IS NULL AND due_date IS NOT NULL`
  - index `notification_settings_goal_nudges_idx ON public.notification_settings (user_id) WHERE planning_goal_nudges`
  - `feature_flags('planning_reminders', true)`, inserted with `ON CONFLICT (key) DO NOTHING`

- [ ] **Step 1: Write the failing contract** `supabase/tests/planning_todos_reminders_schema_contracts.sql` in the `journal_reminder_days_contracts.sql` style (`pg_temp.id`, `pg_temp.as_user`, `pg_temp.want`; UUID prefix `3e3e0000-…`; users `+15558820001/2`). Contracts:
  - S1 `defaults`: insert two `auth.users` (the `on_auth_user_created_notification_settings` trigger creates the rows) → `planning_todo_reminders = true`, `planning_goal_nudges = false`.
  - S2 `own row writable`: as user A, `UPDATE public.notification_settings SET planning_goal_nudges = true WHERE user_id = A` affects 1 row; the same for B's row affects 0 rows (RLS).
  - S3 `ledger closed to clients`: `has_table_privilege('authenticated','public.planning_reminder_log','SELECT')` = false; the same for `anon` with `INSERT`; `has_table_privilege('service_role','public.planning_reminder_log','INSERT')` = true; `relrowsecurity` true.
  - S4 `flag seeded on`: `public.feature_flag_on('planning_reminders')` = true.
  - S5 `indexes exist`: `to_regclass('public.planning_block_items_todo_idx')`, `…_due_open_idx` and `…goal_nudges_idx` are not null.
  - End with `ROLLBACK; \echo 'planning todos reminders schema contracts: PASS'`.

- [ ] **Step 2: Run it and see it fail**
Run: `psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/planning_todos_reminders_schema_contracts.sql`
Expected: FAIL with `column "planning_todo_reminders" does not exist`.

- [ ] **Step 3: Write both migrations.** Wrap in `BEGIN; SET LOCAL lock_timeout = '5s'; … COMMIT;` with a header comment that names this plan. Use `ADD COLUMN IF NOT EXISTS`, `CREATE TABLE IF NOT EXISTS` and `CREATE INDEX IF NOT EXISTS`. Grants file: `REVOKE ALL ON public.planning_reminder_log FROM PUBLIC, anon, authenticated; GRANT SELECT, INSERT, DELETE ON public.planning_reminder_log TO service_role;`. Restate `GRANT SELECT, INSERT, UPDATE ON public.notification_settings TO authenticated;` (idempotent; documents that the new columns rely on it).

- [ ] **Step 4: Apply and run**
Run: `psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/migrations/20261203100000_planning_todos_reminders_schema.sql && psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/migrations/20261203100010_planning_todos_reminders_grants.sql && psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/planning_todos_reminders_schema_contracts.sql && psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/client_table_grants_contracts.sql`
Expected: both `PASS` lines. Apply both migrations a second time: no error (idempotent).

- [ ] **Step 5: Mutation check.** In a scratch `BEGIN; GRANT SELECT ON public.planning_reminder_log TO authenticated;` then run S3's assertion inside the same transaction: it must raise `CONTRACT VIOLATED`; then `ROLLBACK`. Record the result in the phase ledger.

- [ ] **Step 6: Commit (only if the owner asks)**
```bash
git add supabase/migrations/20261203100000_planning_todos_reminders_schema.sql supabase/migrations/20261203100010_planning_todos_reminders_grants.sql supabase/tests/planning_todos_reminders_schema_contracts.sql
git commit -m "feat(planning): to-do reminder opt-ins, ledger and indexes"
```

### Task 2: Read RPC `list_planning_todos`

**Files:**
- Create: `supabase/migrations/20261203100100_planning_todos_read.sql`
- Create: `supabase/migrations/20261203100110_planning_todos_read_grants.sql`
- Test: `supabase/tests/planning_todos_read_contracts.sql`

**Interfaces:**
- Consumes: `planning_v2_actor(uuid)` (raises `planning:unauthenticated` / `planning:not_found` / `planning:inactive`), index `planning_block_items_todo_idx` (Task 1)
- Produces: `public.list_planning_todos(p_relationship_id uuid) RETURNS jsonb`, STABLE SECURITY DEFINER, `search_path = public`:
```json
{
  "members": [{"id": "uuid", "display_name": "Ama"}],
  "todos": [{
    "id": "uuid", "text": "Book flights", "assigned_to": "uuid|null", "due_date": "YYYY-MM-DD|null",
    "version": 3, "block_id": "uuid", "entry_id": "uuid", "entry_title": "Lisbon",
    "category": {"id": "uuid", "name": "Trips", "icon": "plane", "color": "teal", "seed_key": "trips|null"}
  }],
  "truncated": false
}
```
  Rows follow Decision 2's rule, ordered `due_date ASC NULLS LAST, e.title, i.sort_key, i.id`, capped at `c_cap constant int := 200` (fetch 201; `truncated = count > 200`). `members` uses the same query as `planning_v2_entry_detail` (`20261012200800_planning_rich_blocks.sql:356`). Built in one query; no per-row helper calls.

- [ ] **Step 1: Write the failing contract** `supabase/tests/planning_todos_read_contracts.sql` (fixtures as in `planning_recent_contracts.sql`: users Ama/Kofi/Stranger, an active relationship plus a second couple; categories via `create_planning_category`, plans via `create_planning_entry`, checklist blocks via `add_planning_block(id, entry, 'checklist', '{}'::jsonb, NULL, NULL, NULL)`, items via `add_planning_block_item(id, block, text, NULL, assigned_to, due_date, NULL)`; then direct `UPDATE`s with claims cleared for the deleted, hidden, done and archived cases). Contracts:
  - R1 `includes`: an item assigned with no date, a dated item with no owner, and an item with both, across two categories → all three, with `category.name`, `icon`, `color` and `entry_title` set.
  - R2 `excludes`: no owner and no date; checked; deleted item; deleted block; deleted plan; template item; plan `done`; plan `archived`; hidden category; an Expenses line with `due_date` (via `save_planning_rich_item(id, block, NULL, '{"label":"Rent","amount_minor":100,"due_date":"2026-12-10"}', NULL)`); another couple's item → none of them present (assert by id set).
  - R3 `order`: due 12-05 < 12-09 < no date; ties by plan title, then sort key.
  - R4 `cap`: 205 qualifying items → `jsonb_array_length(todos) = 200` and `truncated = true`; 200 items → `truncated = false`.
  - R5 `members`: two members with display names.
  - R6 `stranger`: as Stranger → raises a message containing `not_found`; `has_function_privilege('anon','public.list_planning_todos(uuid)','EXECUTE')` = false; `authenticated` = true.
  - R7 `inactive`: set the relationship `status = 'paused'` → raises `inactive`.

- [ ] **Step 2: Run it and see it fail**
Run: `psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/planning_todos_read_contracts.sql`
Expected: FAIL with `function public.list_planning_todos(uuid) does not exist`.

- [ ] **Step 3: Implement** `list_planning_todos` (first line: `PERFORM public.planning_v2_actor(p_relationship_id);`). Grants file: `REVOKE ALL ON FUNCTION public.list_planning_todos(uuid) FROM PUBLIC, anon; GRANT EXECUTE ON FUNCTION public.list_planning_todos(uuid) TO authenticated;`.

- [ ] **Step 4: Apply and run**
Run: `psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/migrations/20261203100100_planning_todos_read.sql && psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/migrations/20261203100110_planning_todos_read_grants.sql && psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/planning_todos_read_contracts.sql`
Expected: `planning todos read contracts: PASS`.

- [ ] **Step 5: Mutation checks.** In a transaction, re-create the function without `planning_v2_actor` → R6 must fail. Re-create it without `c.hidden_at IS NULL` → R2 must fail. `ROLLBACK` each and record them.

- [ ] **Step 6: Commit (only if the owner asks)**
```bash
git add supabase/migrations/20261203100100_planning_todos_read.sql supabase/migrations/20261203100110_planning_todos_read_grants.sql supabase/tests/planning_todos_read_contracts.sql
git commit -m "feat(planning): list_planning_todos read RPC"
```

### Task 3: The pace rule in SQL, with Dart↔SQL parity (and the DST fix)

**Files:**
- Create: `supabase/migrations/20261203100200_planning_goal_pace.sql`
- Create: `supabase/tests/planning_goal_pace_contracts.sql`
- Create: `supabase/tests/fixtures/planning_goal_pace_grid.csv` (generated by the Dart test below, then committed)
- Create: `test/features/planning/planning_goal_pace_grid_test.dart`
- Modify: `lib/features/planning/domain/goal_pace.dart:49-50` (`_days` only)
- Modify: `test/features/planning/planning_goal_pace_test.dart` (one test added)

**Interfaces:**
- Produces: `public.planning_goal_behind_pace(p_done bigint, p_total bigint, p_started_on date, p_target_date date, p_today date) RETURNS boolean LANGUAGE sql IMMUTABLE`. Its body is the port in "The selection algorithm", with a comment citing `lib/features/planning/domain/goal_pace.dart` lines 52–82. `REVOKE ALL … FROM PUBLIC, anon, authenticated` (server-internal).
- Produces: the CSV columns `done,total,started_on,target_date,today,behind` with a header, 1500 rows plus the hand cases.

- [ ] **Step 1: Write the failing Dart DST test** in `planning_goal_pace_test.dart`:
```dart
test('whole days across a DST change', () {
  // Spring forward in Toronto is 2026-03-08: a 23-hour local day.
  // 1 done since 03-07 (2 days), 9 left need 18 days; due 03-20 (11 left).
  final p = planningGoalPace(
    done: 1, total: 10,
    startedOn: DateTime(2026, 3, 7), targetDate: DateTime(2026, 3, 20),
    today: DateTime(2026, 3, 9),
  );
  expect(p, isA<PaceBehind>());
  // elapsed 2, daysLeft 11: needed ceil(9*2/1) = 18 > 11; ceil(9 / (11/7)) = 6 a week.
  expect((p! as PaceBehind).amount, 6);
});
```
Under `TZ=America/Toronto` the current code counts 03-07→03-09 as 47 h, so `.inDays` = 1 and `elapsed` = 1. That gives `needed = 9 ≤ 11` and, with margin 3, On track, so the test fails.

- [ ] **Step 2: Run it under Toronto time and see it fail**
Run: `TZ=America/Toronto flutter test test/features/planning/planning_goal_pace_test.dart`
Expected: FAIL on `whole days across a DST change` (an `PaceOnTrack`, or a different subtype, is returned).

- [ ] **Step 3: Fix `_days`** in `goal_pace.dart`:
```dart
DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
int _days(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;
```
(`_day` stays for the returned dates.)

- [ ] **Step 4: Run both time zones**
Run: `TZ=America/Toronto flutter test test/features/planning/planning_goal_pace_test.dart && flutter test test/features/planning/planning_goal_pace_test.dart`
Expected: PASS, both runs.

- [ ] **Step 5: Write the grid test** `planning_goal_pace_grid_test.dart` (a new file, so dart format is allowed). It builds the grid with `Random(20261203)`: 1500 cases with `today = 2026-12-03`, `total ∈ [1, 60]`, every tenth case with `total ∈ [1e6, 1e9]` (money in minor units), `done ∈ [0, total + 2]`, `startedAgo ∈ [0, 400]`, `dueIn ∈ [-3, 400]`. It adds the eleven hand cases of `planning_goal_pace_test.dart` and `total = 0` / `targetDate = null` rows (`target_date` written empty). Each row's `behind = planningGoalPace(...) is PaceBehind`. With `UPDATE_PACE_GRID=1` the test writes `supabase/tests/fixtures/planning_goal_pace_grid.csv`; otherwise it asserts the file's content equals the generated text. Also add two property tests:
  - `more done never makes a goal more behind`: for every grid row with `behind == false` and `done < total`, the same row with `done + 1` is also not behind.
  - `a later date never makes a goal more behind`: for every row with `behind == false` and a target date, the same row with `targetDate + 1 day` is also not behind.

- [ ] **Step 6: Generate the fixture and run it**
Run: `UPDATE_PACE_GRID=1 flutter test test/features/planning/planning_goal_pace_grid_test.dart && flutter test test/features/planning/planning_goal_pace_grid_test.dart`
Expected: PASS; the CSV exists with 1500+ data rows.

- [ ] **Step 7: Write the failing SQL contract** `planning_goal_pace_contracts.sql`:
```sql
BEGIN;
CREATE TEMP TABLE pace_grid (done bigint, total bigint, started_on date, target_date date, today date, behind boolean);
\copy pace_grid FROM 'supabase/tests/fixtures/planning_goal_pace_grid.csv' WITH (FORMAT csv, HEADER true, NULL '')
DO $$
DECLARE n int; bad int;
BEGIN
  SELECT count(*) INTO n FROM pace_grid;
  IF n < 1500 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: grid has % rows', n; END IF;
  SELECT count(*) INTO bad FROM pace_grid g
   WHERE public.planning_goal_behind_pace(g.done, g.total, g.started_on, g.target_date, g.today) IS DISTINCT FROM g.behind;
  IF bad > 0 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: % rows differ from goal_pace.dart', bad; END IF;
  IF has_function_privilege('authenticated', 'public.planning_goal_behind_pace(bigint,bigint,date,date,date)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: pace helper open to clients';
  END IF;
END $$;
ROLLBACK;
\echo 'planning goal pace contracts: PASS'
```

- [ ] **Step 8: Run it and see it fail; then apply and pass**
Run: `psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/planning_goal_pace_contracts.sql` → FAIL (`function … does not exist`). Then `psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/migrations/20261203100200_planning_goal_pace.sql && psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/planning_goal_pace_contracts.sql`
Expected: `planning goal pace contracts: PASS`.

- [ ] **Step 9: Mutation checks.** In a transaction, re-create the helper with `needed >= days_left` → mismatches > 0. Re-create it with `elapsed := today - started_on` (no floor of 1) → mismatches > 0. Record both.

- [ ] **Step 10: Commit (only if the owner asks)**
```bash
git add supabase/migrations/20261203100200_planning_goal_pace.sql supabase/tests/planning_goal_pace_contracts.sql supabase/tests/fixtures/planning_goal_pace_grid.csv test/features/planning/planning_goal_pace_grid_test.dart lib/features/planning/domain/goal_pace.dart test/features/planning/planning_goal_pace_test.dart
git commit -m "feat(planning): goal pace rule in SQL with Dart parity grid; whole days across DST"
```

### Task 4: The reminder generator and its cron

**Files:**
- Create: `supabase/migrations/20261203100300_planning_reminders_job.sql`
- Test: `supabase/tests/planning_reminders_job_contracts.sql`

**Interfaces:**
- Consumes: Task 1 (columns, ledger, indexes, flag), Task 3 (`planning_goal_behind_pace`), the existing `notification_recipient_tz(uuid)`, `feature_flag_on(text)`, `planning_v2_block_computed(planning_blocks)`, `planning_v2_progress_pace(planning_blocks)` and `scheduled_notifications` (unique partial index on `source_key`).
- Produces (all `SECURITY DEFINER SET search_path = public`, `REVOKE ALL … FROM PUBLIC, anon, authenticated`, `GRANT EXECUTE … TO service_role` in the same file, as journal's grants file does):
  - `public.planning_reminder_window_ok(p_user uuid, p_tz text, p_now timestamptz) RETURNS boolean STABLE`: local time in `[time '08:00', time '11:00')` (the one place the window is named), no live `quiet_states` (`until > p_now`), no open `account_holds`
  - `public.planning_todo_reminder_body(p_today int, p_tomorrow int) RETURNS text IMMUTABLE`: the copy table above
  - `public.planning_enqueue_reminders(p_now timestamptz DEFAULT now()) RETURNS integer`
  - cron job `'planning_reminders'`, `'*/15 * * * *'`, `$$ SELECT public.planning_enqueue_reminders(); $$`, made idempotent with `PERFORM cron.unschedule(jobid) FROM cron.job WHERE jobname = 'planning_reminders'` first (journal precedent)

- [ ] **Step 1: Write the failing contract** `planning_reminders_job_contracts.sql`. Fixtures: users A (Ama), B (Kofi), C and D (a second couple) with `public.users.timezone`; an active relationship A–B. Seed the starter categories with `get_planning_home(rel)` as A, then read `goals` and `home_bills` category ids by `seed_key`, plus one custom `Trips` category. Use helpers `pg_temp.as_user`, `pg_temp.want` and `pg_temp.pushes(p_user uuid, p_type text) RETURNS int` (count of `scheduled_notifications` rows for the user with `metadata->>'type' = p_type` and a `source_key` like `planning_%`). Each contract resets with `DELETE FROM scheduled_notifications WHERE source_key LIKE 'planning_todo:%' OR source_key LIKE 'planning_goal:%'; DELETE FROM planning_reminder_log;` unless it tests repetition. Time zones: A and B `Africa/Accra` (UTC+0) unless stated. `p_now` values are explicit `TIMESTAMPTZ` literals. Contracts (name → assertion):
  - C1 `assigned to A, due today` (2026-12-10 08:30Z): A 1 push, B 0.
  - C2 `unassigned, due today`: A 1, B 1.
  - C3 `three things today, one home_bills thing tomorrow` (A-owned): A exactly 1 row, `metadata->>'type' = 'planning_todos'`, `body = '3 things due today, 1 tomorrow.'`, `title = 'To-dos'`.
  - C4 `one item`: `type = 'planning_entry'`, `entry_id` and `item_id` match, `relationship_id` present.
  - C5 `home_bills fires the day before`: a home_bills checklist item and a home_bills Expenses line (`save_planning_rich_item`), each due 12-11 → reminded on 12-10. A home_bills item due 12-10 → **not** reminded on 12-10.
  - C6 `exclusions` (one item each, all due today, all A-owned): no due date; checked; deleted item; deleted block; deleted plan; template; plan done; plan archived (`put_planning_entry_away`); hidden category; Expenses line outside home_bills → A 0 pushes.
  - C7 `once`: run at 08:30Z, 08:45Z and 10:30Z → still 1 row. Next day (12-11 08:30Z) the now-overdue item → 0 new rows. Ledger has 1 row for (todo, item, A).
  - C8 `opted out`: A `planning_todo_reminders = false`, unassigned item → A 0, B 1.
  - C9 `quiet`: a `quiet_states` row for A (`until = 2026-12-10 09:00Z`); unassigned item; run 08:30Z → A 0, B 1. Run 09:15Z → A 1 (quiet ended, same window).
  - C10 `zone unknown`: A `timezone = NULL`, no planning settings, no presence → A 0.
  - C11 `window edges` (Accra): 07:59Z → 0; 08:00Z → 1 (reset between); 10:59Z → 1; 11:00Z → 0.
  - C12 `relationship not active`: `paused` → 0; `ended` → 0; `active` with `chat_archived_at` set → 0.
  - C13 `account hold`: an open `account_holds` row for A → A 0.
  - C14 `DST`: A in `America/Toronto`, item due 2026-03-08 (spring forward). Run every 15 min from 2026-03-08 11:00Z to 17:00Z → exactly 1 row, and it lands at local ≥ 08:00. Repeat for 2026-11-01 (fall back) from 12:00Z to 17:00Z → exactly 1.
  - C15 `two zones`: A `Pacific/Auckland`, B `America/Toronto`, unassigned item due 2026-12-10. Loop `p_now` every 15 min from 2026-12-09 00:00Z to 2026-12-11 23:45Z → A 1 row with `source_key` ending `:2026-12-10`, B 1 row ending `:2026-12-10`; each row's `scheduled_for AT TIME ZONE tz` is on 12-10 between 08:00 and 11:00.
  - C16 `travel west repeats a date`: A Accra, run 12-10 08:30Z (1 row). Set A `Pacific/Honolulu`; on 12-10 at 19:00Z it is 09:00 local on 12-10 again → still 1 row.
  - C17 `flag off`: `UPDATE feature_flags SET enabled = false WHERE key = 'planning_reminders'` → the function returns 0 and inserts nothing.
  - C18 `no titles on the lock screen`: for every row from C1–C16, `metadata::text` contains neither any item text nor any plan title used in the fixtures (assert with `position(...) = 0` over the fixture texts).
  - C19 `lifecycle cancels`: after C2, `PERFORM public.relationship_cancel_pending_pushes(rel)` → both rows `status = 'cancelled'`. A rerun the same morning queues nothing (ledger).
  - C20 `atomic`: make the ledger insert fail inside the function with a temporary `CHECK (kind <> 'todo')` constraint added in the transaction → the call raises, and `scheduled_notifications` has no `planning_todo:%` row afterwards (the run's transaction rolled back as one).
  - G1 `goal behind`: a goal plan from the template (`create_planning_entry(id, goals_cat, 'Run 10k', true, 'GHS')`), `created_at = 2026-11-23`, Target date block `date_start = 2026-12-24`, 10 Steps with 2 ticked (by 12-03 → elapsed 10, needed 40 > 21: behind). A and B `planning_goal_nudges = true` → each 1 push on 12-03 08:30Z, `type = 'planning_entry'`, `title = 'Your goal'`, no plan title.
  - G2 `goal default off`: the same goal, B not opted in → B 0.
  - G3 `weekly`: G1, then runs on 12-04 and 12-06 (same ISO week 2026-49) → no more; 12-07 (week 50, still behind) → 1 more each.
  - G4 `not behind`: on track, ahead, not started (0 done), overdue (date passed), due today, reached → 0 each.
  - G5 `one a day`: two behind goals for A → 12-03: 1 push (the earlier target date); 12-04: 1 push (the other goal).
  - G6 `quiet`: A quiet → A 0, B 1.
  - G7 `not a goals plan`: a progress block in a Trips plan → 0.
  - P1 `privileges`: `has_function_privilege('authenticated','public.planning_enqueue_reminders(timestamptz)','EXECUTE')` = false; `anon` = false; `service_role` = true. The same checks for `planning_reminder_window_ok` and `planning_todo_reminder_body`.
  - P2 `cron`: `SELECT count(*) FROM cron.job WHERE jobname = 'planning_reminders'` = 1, schedule `*/15 * * * *`.
  - `ROLLBACK; \echo 'planning reminders job contracts: PASS'`

- [ ] **Step 2: Run it and see it fail**
Run: `psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/planning_reminders_job_contracts.sql`
Expected: FAIL with `function public.planning_enqueue_reminders(timestamp with time zone) does not exist`.

- [ ] **Step 3: Implement the migration.** This is the algorithm the signatures don't determine; implement this body exactly (add comments citing the "selection algorithm" rule numbers):
```sql
CREATE OR REPLACE FUNCTION public.planning_enqueue_reminders(p_now timestamptz DEFAULT now())
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_todo int := 0;
  v_goal int := 0;
  v_utc_day constant date := (p_now AT TIME ZONE 'UTC')::date;
BEGIN
  IF NOT public.feature_flag_on('planning_reminders') THEN RETURN 0; END IF;
  -- An overlapping run (a slow previous tick) does nothing (I5).
  IF NOT pg_try_advisory_xact_lock(hashtext('planning_enqueue_reminders')) THEN RETURN 0; END IF;

  WITH cand AS (                                         -- rules 1-5
    SELECT i.id AS item_id, i.due_date, i.assigned_to, e.id AS entry_id,
           c.seed_key, r.id AS relationship_id, r.user_a, r.user_b
    FROM public.planning_block_items i
    JOIN public.planning_blocks b ON b.id = i.block_id AND b.deleted_at IS NULL
    JOIN public.planning_entries e ON e.id = b.entry_id AND e.deleted_at IS NULL
         AND NOT e.is_template AND e.status = 'active'
    JOIN public.planning_categories c ON c.id = e.category_id
         AND c.deleted_at IS NULL AND c.hidden_at IS NULL
    JOIN public.relationships r ON r.id = i.relationship_id
         AND r.status = 'active' AND r.chat_archived_at IS NULL
    WHERE i.deleted_at IS NULL AND i.checked_at IS NULL AND i.due_date IS NOT NULL
      -- every zone's local day lies in utc_day ± 1; the day before adds one
      AND i.due_date BETWEEN v_utc_day - 1 AND v_utc_day + 2
      AND (b.block_type = 'checklist'
           OR (b.block_type = 'expenses' AND c.seed_key = 'home_bills'))
  ), rcpt AS (                                           -- rule 6
    SELECT cand.*, u.user_id
    FROM cand CROSS JOIN LATERAL unnest(
      CASE WHEN cand.assigned_to IN (cand.user_a, cand.user_b) THEN ARRAY[cand.assigned_to]
           ELSE ARRAY[cand.user_a, cand.user_b] END) AS u(user_id)
    WHERE u.user_id IS NOT NULL
  ), due AS (                                            -- rules 7-11
    SELECT rcpt.*, (p_now AT TIME ZONE z.tz)::date AS local_day
    FROM rcpt
    CROSS JOIN LATERAL (SELECT public.notification_recipient_tz(rcpt.user_id) AS tz) z
    LEFT JOIN public.notification_settings ns ON ns.user_id = rcpt.user_id
    WHERE z.tz IS NOT NULL
      AND coalesce(ns.planning_todo_reminders, true)
      AND public.planning_reminder_window_ok(rcpt.user_id, z.tz, p_now)
      AND CASE WHEN rcpt.seed_key = 'home_bills' THEN rcpt.due_date - 1 ELSE rcpt.due_date END
          = (p_now AT TIME ZONE z.tz)::date
      AND NOT EXISTS (SELECT 1 FROM public.planning_reminder_log l
                      WHERE l.kind = 'todo' AND l.subject_id = rcpt.item_id
                        AND l.user_id = rcpt.user_id AND l.period = '')
  ), grp AS (
    SELECT user_id, relationship_id, local_day, count(*) AS n,
           count(*) FILTER (WHERE due_date = local_day) AS n_today,
           count(*) FILTER (WHERE due_date = local_day + 1) AS n_tomorrow,
           (array_agg(entry_id ORDER BY due_date, item_id))[1] AS one_entry,
           (array_agg(item_id ORDER BY due_date, item_id))[1] AS one_item
    FROM due GROUP BY user_id, relationship_id, local_day
  ), queued AS (
    INSERT INTO public.scheduled_notifications
      (user_id, notification_type, scheduled_for, status, metadata, source_key, created_at, updated_at)
    SELECT g.user_id, 'immediate', p_now, 'pending',
      CASE WHEN g.n = 1
           THEN jsonb_build_object('type', 'planning_entry', 'relationship_id', g.relationship_id,
                                   'entry_id', g.one_entry, 'item_id', g.one_item)
           ELSE jsonb_build_object('type', 'planning_todos', 'relationship_id', g.relationship_id) END
      || jsonb_build_object('title', 'To-dos',
           'body', public.planning_todo_reminder_body(g.n_today::int, g.n_tomorrow::int)),
      'planning_todo:' || g.user_id || ':' || g.local_day, p_now, p_now
    FROM grp g
    ON CONFLICT (source_key) WHERE source_key IS NOT NULL DO NOTHING
    RETURNING user_id, split_part(source_key, ':', 3)::date AS local_day
  ), logged AS (
    INSERT INTO public.planning_reminder_log (kind, subject_id, user_id, period, sent_at)
    SELECT 'todo', d.item_id, d.user_id, '', p_now
    FROM due d JOIN queued q ON q.user_id = d.user_id AND q.local_day = d.local_day
    ON CONFLICT DO NOTHING
    RETURNING 1
  )
  SELECT count(*) INTO v_todo FROM queued;

  WITH people AS (                                       -- opted-in only (default off: a small set)
    SELECT ns.user_id, z.tz, (p_now AT TIME ZONE z.tz)::date AS local_day
    FROM public.notification_settings ns
    CROSS JOIN LATERAL (SELECT public.notification_recipient_tz(ns.user_id) AS tz) z
    WHERE ns.planning_goal_nudges AND z.tz IS NOT NULL
      AND public.planning_reminder_window_ok(ns.user_id, z.tz, p_now)
  ), goal AS (
    SELECT DISTINCT ON (e.id) e.id AS entry_id, e.relationship_id, r.user_a, r.user_b, b.target_minor,
           coalesce(b.payload ->> 'mode', 'numeric') AS mode,
           public.planning_v2_block_computed(b) AS c, public.planning_v2_progress_pace(b) AS p
    FROM people pp
    JOIN public.relationships r ON pp.user_id IN (r.user_a, r.user_b)
         AND r.status = 'active' AND r.chat_archived_at IS NULL
    JOIN public.planning_entries e ON e.relationship_id = r.id AND e.deleted_at IS NULL
         AND NOT e.is_template AND e.status = 'active'
    JOIN public.planning_categories c ON c.id = e.category_id AND c.seed_key = 'goals'
         AND c.deleted_at IS NULL AND c.hidden_at IS NULL
    JOIN public.planning_blocks b ON b.entry_id = e.id AND b.block_type = 'progress' AND b.deleted_at IS NULL
    ORDER BY e.id, b.sort_key, b.id
  ), cand AS (
    SELECT pp.user_id, pp.local_day, g.entry_id, g.relationship_id,
           (g.p ->> 'target_date')::date AS target_date
    FROM goal g
    JOIN people pp ON pp.user_id IN (g.user_a, g.user_b)
    WHERE public.planning_goal_behind_pace(
            CASE WHEN g.mode = 'checklist' THEN (g.c ->> 'done')::bigint ELSE (g.c ->> 'current')::bigint END,
            CASE WHEN g.mode = 'checklist' THEN (g.c ->> 'total')::bigint ELSE coalesce(g.target_minor, 0) END,
            (g.p ->> 'started_on')::date, (g.p ->> 'target_date')::date, pp.local_day)
      AND NOT EXISTS (SELECT 1 FROM public.planning_reminder_log l
                      WHERE l.kind = 'goal' AND l.subject_id = g.entry_id AND l.user_id = pp.user_id
                        AND l.period = to_char(pp.local_day, 'IYYY-IW'))
  ), pick AS (
    SELECT DISTINCT ON (user_id) * FROM cand ORDER BY user_id, target_date, entry_id
  ), queued AS (
    INSERT INTO public.scheduled_notifications
      (user_id, notification_type, scheduled_for, status, metadata, source_key, created_at, updated_at)
    SELECT k.user_id, 'immediate', p_now, 'pending',
      jsonb_build_object('type', 'planning_entry', 'relationship_id', k.relationship_id,
        'entry_id', k.entry_id, 'title', 'Your goal',
        'body', 'A small step this week would get it back on pace.'),
      'planning_goal:' || k.user_id || ':' || k.local_day, p_now, p_now
    FROM pick k
    ON CONFLICT (source_key) WHERE source_key IS NOT NULL DO NOTHING
    RETURNING user_id, (metadata ->> 'entry_id')::uuid AS entry_id,
              split_part(source_key, ':', 3)::date AS local_day
  ), logged AS (
    INSERT INTO public.planning_reminder_log (kind, subject_id, user_id, period, sent_at)
    SELECT 'goal', q.entry_id, q.user_id, to_char(q.local_day, 'IYYY-IW'), p_now FROM queued q
    ON CONFLICT DO NOTHING
    RETURNING 1
  )
  SELECT count(*) INTO v_goal FROM queued;

  RETURN v_todo + v_goal;
END;
$$;
```
Note for the implementer: `scheduled_notifications_copy_guard` and `scheduled_notifications_quiet_guard` fire on these inserts unchanged. Neither rewrites `planning_entry` rows whose source key isn't `planning_countdown:%`, and neither returns NULL for non-chat types, so `RETURNING` sees every inserted row.

- [ ] **Step 4: Apply and run**
Run: `psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/migrations/20261203100300_planning_reminders_job.sql && psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/planning_reminders_job_contracts.sql`
Expected: `planning reminders job contracts: PASS`. Apply the migration a second time and re-run P2 (still exactly one cron job).

- [ ] **Step 5: Mutation checks** (each in a transaction: re-create the function mutated, run the named contract, expect `CONTRACT VIOLATED`, `ROLLBACK`):
  - drop the ledger `NOT EXISTS` from the to-do branch → C19 fails (as built; C7 can't see it, the source key already blocks same-day repeats)
  - drop the quiet clause from `planning_reminder_window_ok` → C9 fails
  - replace the home_bills `due_date - 1` with `due_date` → C3 fails (the first contract to hit it; C5 also covers it)
  - give the source key a per-run timestamp suffix → C4 fails (its exact key check; C7 and C14 can't see it, the ledger blocks the second push)
  - drop `e.status = 'active'` → C6 fails
  Record all five in the phase ledger.

- [ ] **Step 6: Neighbour regression run**
Run: `for f in quiet_hours_contracts quiet_state_contracts quiet_effects_contracts journal_reminder_contracts journal_reminder_days_contracts checkin_reminder_contracts planning_couple_blocks_contracts planning_goals_contracts planning_recent_contracts planning_bills_contracts client_table_grants_contracts; do psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/$f.sql || exit 1; done`
Expected: every file prints its PASS line. (If one fails, check it on a fresh clone without our migrations first; record pre-existing failures, never "fix" them in this plan.)

- [ ] **Step 7: Commit (only if the owner asks)**
```bash
git add supabase/migrations/20261203100300_planning_reminders_job.sql supabase/tests/planning_reminders_job_contracts.sql
git commit -m "feat(planning): morning to-do reminders and weekly goal nudges (pg_cron)"
```

### Task 5: Concurrency, prune, EXPLAIN and smoke SQL

**Files:**
- Create: `supabase/migrations/20261203100400_planning_reminder_log_prune.sql`
- Create: `supabase/tests/planning_reminders_concurrency.sh`
- Create: `supabase/tests/planning_reminders_smoke.sql` (for the owner on hosted after deploy; never run here against hosted)
- Modify: `supabase/tests/planning_reminders_job_contracts.sql` (add contract C21 for the prune)

**Interfaces:**
- Produces: `public.planning_reminder_log_prune() RETURNS integer`, SECURITY DEFINER, service_role only. It deletes `todo` rows whose item no longer exists, is soft-deleted, or is checked, and `goal` rows with `sent_at < now() - interval '21 days'`. Cron `'planning_reminder_log_prune'`, `'29 3 * * *'`, idempotent schedule.

- [ ] **Step 1: Write the failing contract C21** in the job contracts file: insert three ledger rows (a live unchecked item, a checked item, a goal row 30 days old) → after `planning_reminder_log_prune()` only the first remains, and the function returns 2.

- [ ] **Step 2: Run it and see it fail** (function missing). Run the job contracts command from Task 4. Expected: FAIL, `function public.planning_reminder_log_prune() does not exist`.

- [ ] **Step 3: Implement the prune migration**, then apply it and re-run the job contracts. Expected: PASS.

- [ ] **Step 4: Write `planning_reminders_concurrency.sh`.** Its header comment names the cases. It **clones and drops** its own database, never touching `attune_spec3a`'s data:
```bash
set -euo pipefail
export PATH="/opt/homebrew/opt/postgresql@17/bin:$PATH"
DB="attune_planrem_cc_$$"
createdb -T attune_spec3a "$DB"
trap 'dropdb --if-exists "$DB"' EXIT
```
  Setup (committed in the clone): the A–B couple, Accra zones, five unassigned items due on `p_now`'s day. Case 1: two sessions each run `BEGIN; SELECT public.planning_enqueue_reminders('2026-12-10 08:30Z'); SELECT pg_sleep(1); COMMIT;` at the same time → each session exits 0, and in total there is exactly 1 `planning_todo:%` row per person and 5 ledger rows per person. Case 2: the same with the advisory lock removed (`CREATE OR REPLACE` a copy without the lock in the clone) → still 1 row per person (the source key alone holds). Use `wait $P || { echo FAIL; exit 1; }` per session, as in `planning_v2_concurrency.sh`. Print `planning reminders concurrency: PASS`. Note: `createdb -T` needs no other connections to `attune_spec3a`, so close other psql sessions first.

- [ ] **Step 5: Run it**
Run: `bash supabase/tests/planning_reminders_concurrency.sh` (three times)
Expected: PASS 3/3, and `psql -Atc "select count(*) from pg_database where datname like 'attune_planrem_cc_%'"` prints `0`.

- [ ] **Step 6: EXPLAIN.** Run `EXPLAIN (ANALYZE, BUFFERS)` on the `cand` CTE (as a SELECT) with `p_now = now()`, and on `list_planning_todos`'s inner query, in `attune_spec3a` after inserting 5 000 throwaway items in a transaction you roll back. Expected: `planning_block_items_due_open_idx` / `planning_block_items_todo_idx` used (Bitmap or Index Scan), with no Seq Scan on `planning_block_items`. Paste both plans into the phase ledger with a cost line (rows scanned per run ≈ items due within ±2 days).

- [ ] **Step 7: Write `planning_reminders_smoke.sql`** (read-only, for the owner on hosted): it checks `cron.job` has `planning_reminders` and `planning_reminder_log_prune`; `feature_flag_on('planning_reminders')`; `SELECT public.planning_enqueue_reminders(now())` runs inside `BEGIN … ROLLBACK` without error; and the last 24 h of `cron.job_run_details` for the job show `status = 'succeeded'`. Comment at top: "Owner step after deploy; never run by an agent."

- [ ] **Step 8: No dynamic SQL**
Run: `grep -n "EXECUTE format\|EXECUTE '" supabase/migrations/20261203*.sql`
Expected: no output.

- [ ] **Step 9: Commit (only if the owner asks)**
```bash
git add supabase/migrations/20261203100400_planning_reminder_log_prune.sql supabase/tests/planning_reminders_concurrency.sh supabase/tests/planning_reminders_smoke.sql supabase/tests/planning_reminders_job_contracts.sql
git commit -m "test(planning): reminder concurrency, ledger prune, smoke SQL"
```

## Checklist v3.1 evidence map (Phase 1)

Filled 2026-12-03 after the Phase 1 build, on `attune_spec3a` (all 2026-12 migrations applied first). Extended by the final-review I-1 fix pass (migration `20261203100500`; contracts R8, C24, C25, C26; bill rows): see "Fix pass: final review I-1" after Phase 3. Every SQL file run with `psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f <file>` from the repo root.

| Item | Where it's proven | Result |
|---|---|---|
| 1.1 / 2.18 Idempotency | `planning_reminders_job_contracts.sql` C7 (08:30/08:45/10:30 runs → one row; 12-11 overdue → none), C16 (Honolulu repeat of 12-10 → still one), C19 (rerun after cancel → nothing); `planning_reminders_concurrency.sh` Case 1 and Case 2 | PASS; concurrency 3/3 |
| 1.4 / 1.5 AuthN/Z | `planning_todos_read_contracts.sql` R6 (stranger → `not_found`; anon no EXECUTE; authenticated EXECUTE), R7 (paused → `inactive`); job contracts P1 (job, window, body: service_role only); C21 (prune service_role only); schema contracts S3 (ledger closed) | PASS |
| 1.6 / 2.16 / 6.3 Concurrency | `planning_reminders_concurrency.sh`: Case 1 (lock: one run queues 2, the other 0), Case 2 (lock removed: unique source key alone → 1 push and 5 ledger rows per person) | PASS 3/3; 0 clone DBs left |
| 1.8 / 1.12 / 3.3 Complexity, cost, indexes | EXPLAIN (ANALYZE, BUFFERS) with 5 000 throwaway items over 20 couples (rolled back): job `cand` → Bitmap Index Scan on `planning_block_items_due_open_idx` (29 rows of 5 000 read); `list_planning_todos` inner → Bitmap Index Scan on `planning_block_items_todo_idx`; no Seq Scan on `planning_block_items`. Whole job 12.9 ms. Cost line: rows scanned per run ≈ open items due within UTC day −1..+2, plus one indexed zone lookup per candidate recipient | Recorded |
| 1.10 Rollback path | C20: a temporary `CHECK (kind <> 'todo')` makes the ledger insert fail → the call raises and no `planning_todo:%` row survives | PASS |
| 1.11 Privacy and retention | C18 (every push queued by C1–G7: no fixture item text or plan title, no `zq7` marker); C21 prune (checked / deleted / gone items' rows and 21-day-old goal rows go; a live item's row and a 20-day goal row stay) | PASS |
| 2.1 Input validation | R6/R7 (typed uuid, membership); S2 (booleans, own row only via RLS) | PASS |
| 2.2 No dynamic SQL | `grep -n "EXECUTE format\|EXECUTE '" supabase/migrations/20261203*.sql` | No output |
| 2.4 No leakage | R6: a stranger gets `not_found`, never "exists" | PASS |
| 2.5 / 3.1 Limits | R4: 205 → 200 and `truncated = true`; exactly 200 → `truncated = false` | PASS |
| 3.7 / 3.8 Rate limiting | I1 by construction (source key per person per local day); C3 (four items → one push), G5 (two behind goals → one a day) | PASS |
| 4.11 Configuration | Window only in `planning_reminder_window_ok`; cap `c_cap` in `list_planning_todos`; retention `c_goal_retention` in `planning_reminder_log_prune` | Done |
| 6.1 Edge cases | C22 assignee outside the couple (treated as unassigned: both partners, never the outsider), C23 non-ISO DateStyle (keys and ISO week unchanged, no duplicate on rerun), C11 window edges (07:59 no, 08:00 yes, 10:59 yes, 11:00 no), C14 DST (spring 03-08 and fall 11-01, Toronto: one push at local ≥ 08:00), C15 two zones (Auckland + Toronto, 3 UTC days every 15 min: one each, both on local 12-10 08:00–11:00), C16 travel, C10 null zone, C2 unassigned, R4 cap; Dart `whole days across a DST change` | PASS |
| 6.4 Negative tests | C6 (no date, checked, deleted item, deleted block, deleted plan, template, done, put away, hidden category, Expenses line outside home_bills), C8, C9, C10, C12 (paused, ended, chat archived), C13, C17, G2, G4 (on track, ahead, not started, overdue, due today, reached), G6, G7; goal branch's own filters: G8 (paused, ended, chat archived), G9 (done, put away, hidden category, deleted progress bar), G10 (account hold) | PASS |
| 6.5 Property tests | `planning_goal_pace_grid_test.dart`: `the grid matches the SQL fixture` (1 518 rows: 1 500 seeded + 18 hand), `more done never makes a goal more behind`, `a later date never makes a goal more behind`; `planning_goal_pace_contracts.sql` (0 rows differ) | PASS (3/3 Dart under UTC and Toronto; SQL PASS) |
| 6.6 Determinism | `p_now` everywhere; `Random(20261203)`; grid text identical under `TZ=UTC` and `TZ=America/Toronto` | PASS |
| 6.7 Coverage | `goal_pace.dart` line coverage 31/31 (100%) from the two pace test files | Recorded |
| 6.8 Mutation | Task 1: ledger SELECT granted → S3 killed. Task 2: no `planning_v2_actor` → R6 killed; no `hidden_at` filter → R2 killed. Task 3: `needed >= days_left` → 1 grid row differs; no elapsed floor → 1 row differs. Task 4: no to-do ledger check → C19 killed; no quiet clause → C9 killed; home_bills same day → C3 killed; per-run source key → C4 killed; no `status = 'active'` → C6 killed. Fix pass (review): goal CTE without the couple filter → G8 killed; without `e.status = 'active'` → G9 done killed; without the category filters → G9 hidden killed; without `b.deleted_at IS NULL` → G9 deleted progress killed; recipients `assigned_to IS NOT NULL` → C22 killed; ledger `GRANT UPDATE … TO authenticated` and `GRANT SELECT … TO anon` → S3 killed (the old S3 let both survive); keys built with the session DateStyle (the pre-fix code) → C23 red | 18/18 killed |
| 7.4 Least privilege | S3 (all 8 anon/authenticated × SELECT/INSERT/UPDATE/DELETE pairs on the ledger), P1, R6, C21 | PASS |
| 8.1 Rollback | C17 (flag off → returns 0, nothing queued, no ledger); cron unschedule command in scoping | PASS |
| 8.2 Smoke | `supabase/tests/planning_reminders_smoke.sql` (owner, hosted; syntax checked once on local `attune_spec3a` only) | Written |

---

# Phase 2: To-dos view (client)

Ends green when `flutter test test/features/planning` passes (including every existing Planning test, unchanged) and `flutter analyze lib/features/planning` reports no errors or warnings on touched files.

### Task 6: Model, repository call and pure filtering

**Files:**
- Modify: `lib/features/planning/data/planning_models.dart` (append; no existing class touched)
- Modify: `lib/features/planning/data/planning_repository.dart` (add `'list_planning_todos'` to `rpcNames`, add `listTodos`)
- Create: `lib/features/planning/domain/planning_todos.dart`
- Test: `test/features/planning/planning_todos_test.dart`

**Interfaces:**
- Produces (models):
```dart
class PlanningTodo {
  const PlanningTodo({required this.id, required this.text, required this.assignedTo,
    required this.dueDate, required this.version, required this.blockId, required this.entryId,
    required this.entryTitle, required this.categoryId, required this.categoryName,
    required this.categoryIcon, required this.categoryColor, required this.categorySeedKey});
  final String id; final String text; final String? assignedTo; final DateTime? dueDate;
  final int version; final String blockId; final String entryId; final String entryTitle;
  final String categoryId; final String categoryName; final String categoryIcon;
  final String categoryColor; final String? categorySeedKey;
  factory PlanningTodo.fromJson(Map<String, dynamic> j); // JSON shape: Task 2
}
class PlanningTodos {
  const PlanningTodos({required this.members, required this.todos, required this.truncated});
  final List<PlanningMember> members; final List<PlanningTodo> todos; final bool truncated;
  factory PlanningTodos.fromJson(Map<String, dynamic> j);
  PlanningTodos without(String itemId);          // the list minus one item
  PlanningTodos withTodo(PlanningTodo t);        // puts it back (server order is restored on refetch)
}
```
- Produces (repository): `Future<PlanningTodos> listTodos(String relationshipId)` → `_call('list_planning_todos', {'p_relationship_id': relationshipId})`.
- Produces (domain, pure; no Flutter imports):
```dart
enum PlanningTodoFilter { mine, couple, overdue }
/// Calendar-day comparison on the device's date (DateTime.utc of y/m/d).
bool planningTodoOverdue(PlanningTodo t, DateTime today);
/// mine: assigned to [me] or unassigned (what reminders send you; Open question 3).
/// couple: all. overdue: planningTodoOverdue. Order: overdue (oldest first),
/// then dated (soonest first), then undated, each stable in server order.
List<PlanningTodo> planningTodosFor(List<PlanningTodo> all, PlanningTodoFilter f,
    {required String me, required DateTime today});
/// "You", the partner's display name ("Partner" if blank), or [coupleName]
/// for an unassigned to-do (never "both of you").
String planningTodoAssignee(PlanningTodo t, {required String me,
    required List<PlanningMember> members, required String coupleName});
/// The row's info line: MyDateFormat.join([due, assignee]). due is
/// MyDateFormat.toDateShort(dueDate), plus "Overdue" joined after it when overdue.
/// Lives in presentation (Task 8) because it uses MyDateFormat; domain gives the parts.
```

- [ ] **Step 1: Write the failing tests** in `planning_todos_test.dart`:
  - `fromJson reads every field and the category` (a full JSON row per Task 2; null `assigned_to` and `due_date`; `truncated` true).
  - `the repository calls list_planning_todos with the relationship` (`FakePlanningGateway`; `g.callsTo('list_planning_todos').single == {'p_relationship_id': 'r1'}`).
  - `mine: mine and unassigned, not the partner's`.
  - `couple: everything`.
  - `overdue: before today only; today is not overdue` (today = `DateTime(2026, 12, 3, 23, 59)`; due 12-03 → not overdue; due 12-02 → overdue).
  - `order: overdue oldest first, then soonest, then undated, stable`.
  - `empty in, empty out for every filter`.
  - `assignee: You, the partner's name, Partner when blank, the couple name when unassigned`.
  - `without / withTodo round-trip keeps the other rows`.

- [ ] **Step 2: Run them and see them fail**
Run: `flutter test test/features/planning/planning_todos_test.dart`
Expected: FAIL at compile (`PlanningTodo` undefined).

- [ ] **Step 3: Implement** the models (appended to `planning_models.dart`), `listTodos`, and `planning_todos.dart`. Use `dart format` on the new domain file only.

- [ ] **Step 4: Run them, plus the repository's existing tests**
Run: `flutter test test/features/planning/planning_todos_test.dart test/features/planning/planning_repository_test.dart test/features/planning/planning_models_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit (only if the owner asks)**
```bash
git add lib/features/planning/data/planning_models.dart lib/features/planning/data/planning_repository.dart lib/features/planning/domain/planning_todos.dart test/features/planning/planning_todos_test.dart
git commit -m "feat(planning): to-do model, list call and filters"
```

### Task 7: To-dos controller: load, tick, undo, offline

**Files:**
- Modify: `lib/features/planning/presentation/planning_providers.dart` (append a `// ---- to-dos ----` section after Recent; reuse `_refetchOnSignal`, `planningOutboxProvider`, `planningCurrentUserIdProvider`, `_uuid`)
- Test: `test/features/planning/planning_todos_controller_test.dart`

**Interfaces:**
- Consumes: `PlanningRepository.listTodos`, `setItemChecked({id, checked, opId})`; `PlanningOutbox.hasPendingFor/enqueue/replay/pending`; `CheckItemOp`; `TickOutcome` (existing enum).
- Produces:
```dart
class PlanningTodosController extends AutoDisposeFamilyAsyncNotifier<PlanningTodos, String> {
  Future<PlanningTodos> build(String relationshipId); // _refetchOnSignal(ref, arg, replayOutbox: true);
                                                      // drops todos with a pending CheckItemOp(checked: true)
  Future<TickOutcome> tick(PlanningTodo t);           // optimistic remove; as PlanningEntryController.setChecked
  Future<void> undo(PlanningTodo t);                  // checked:false with a NEW op id; then invalidateSelf
}
final planningTodosProvider = AsyncNotifierProvider.autoDispose
    .family<PlanningTodosController, PlanningTodos, String>(PlanningTodosController.new);
```
  `tick` flow (mirrors `PlanningEntryController.setChecked`, lines 523–549): remove the row; `opId = _uuid.v4()`; if `outbox.hasPendingFor(t.entryId)` → enqueue plus replay, return `queued`; else `repo.setItemChecked(id: t.id, checked: true, opId: opId)` → `synced`. On `PlanningNetwork` → enqueue `CheckItemOp(opId, relationshipId: arg, entryId: t.entryId, itemId: t.id, checked: true)` → `queued`. On `OutboxFullException` → put the row back and rethrow. On `PlanningNotFound` → leave the row out (it's gone) and rethrow. On any other `PlanningError` → put the row back and rethrow. The server RPC has no version check; replays are idempotent by `p_op_id` (`planning_applied_ops`), so there is no stale-version path.

- [ ] **Step 1: Write the failing tests** (a `ProviderContainer` with `planningOverrides(gateway, store: MemoryOutboxStore())` from `support/planning_test_app.dart`):
  - `loads the couple's to-dos`.
  - `tick: the row goes at once and the RPC gets checked true with an op id`.
  - `offline tick is queued and the row stays hidden after refetch` (the gateway throws a network `PostgrestException`/`SocketException`, mapped to `PlanningNetwork`; `store.ops.single` is a `CheckItemOp` with `checked == true`; after `container.invalidate(...)` and a re-read the row is still absent).
  - `a deleted item: the row goes, a calm message` (the gateway raises `planning:not_found` → `PlanningNotFound` rethrown; the row stays out).
  - `a refused tick puts the row back` (`planning:inactive` → `PlanningUnauthorized` rethrown; the row is back).
  - `undo sends checked false with a different op id and refetches`.
  - `a tick while the plan has queued ops joins the queue` (pre-seed the store with an op for the same entry → no direct RPC call, outcome `queued`).

- [ ] **Step 2: Run them and see them fail**
Run: `flutter test test/features/planning/planning_todos_controller_test.dart`
Expected: FAIL at compile (`planningTodosProvider` undefined).

- [ ] **Step 3: Implement** the section in `planning_providers.dart` (don't reformat the file; add code by hand in its existing style).

- [ ] **Step 4: Run them, plus the providers and outbox tests**
Run: `flutter test test/features/planning/planning_todos_controller_test.dart test/features/planning/planning_providers_test.dart test/features/planning/planning_outbox_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit (only if the owner asks)**
```bash
git add lib/features/planning/presentation/planning_providers.dart test/features/planning/planning_todos_controller_test.dart
git commit -m "feat(planning): to-dos controller with offline-safe ticks"
```

### Task 8: To-do row and the full To-dos screen

**Files:**
- Create: `lib/features/planning/presentation/widgets/planning_todo_row.dart`
- Create: `lib/features/planning/presentation/screens/planning_todos_screen.dart`
- Modify: `lib/i10n/app_en.arb` (keys below), then regenerate l10n
- Test: `test/features/planning/planning_todos_screen_test.dart`

**Interfaces:**
- Consumes: `planningTodosProvider` (Task 7); `planningTodosFor`, `planningTodoOverdue`, `planningTodoAssignee` (Task 6); `coupleNameProvider` + `coupleLabel` (`lib/core/providers/couple_name_provider.dart`); `planningIcon`, `planningCategoryFill`, `planningRoute`, `showPlanningError`, `mapPlanningError`, `planningErrorMessage` (`planning_ui.dart`, `planning_error.dart`); `AppFilterChip` (`lib/core/widgets/app_filer_chip.dart`, which already calls `withSelectionHaptic`); `PlaceholderCard`; `PillTextButton`; `CircleAppBar`; `CardInkWell`; `AppDivider`; `withSelectionHaptic` (`lib/core/ui/selection_haptic.dart`); `MyDateFormat`.
- Produces:
```dart
class PlanningTodoRow extends StatelessWidget {
  const PlanningTodoRow({super.key, required this.todo, required this.assignee,
      required this.today, required this.last, required this.onTick, required this.onOpen});
  // Row(Checkbox(padded 48dp, withSelectionHaptic), Expanded(InkWell(onOpen,
  //   Column(text; [category icon in its fill, 16dp] join([entryTitle, categoryName]);
  //   join([toDateShort(due) (+ "Overdue" in onSurfaceVariant, not red), assignee])))))
  // Semantics on the checkbox: label "<text>, not done", checked false, excludeSemantics.
  final PlanningTodo todo; final String assignee; final DateTime today; final bool last;
  final VoidCallback onTick; final VoidCallback onOpen;
}
/// Opens the plan scrolled to the item (Task 9 adds highlightItemId).
void openPlanningTodo(BuildContext context, String relationshipId, PlanningTodo t);
class PlanningTodosScreen extends ConsumerStatefulWidget {
  const PlanningTodosScreen({super.key, required this.relationshipId,
      this.initialFilter = PlanningTodoFilter.mine});
}
```
  Until Task 9 lands, `openPlanningTodo` pushes `planningRoute(PlanningEntryScreen(relationshipId:, entryId:, categoryId:, categoryName:))`.
  Screen layout: `Scaffold(backgroundColor: colorScheme.neutral, appBar: CircleAppBar(title: Text(l.todos_title), backgroundColor: transparent, centerTitle: false))` (Recent screen's style). Body: a `Wrap` of three `AppFilterChip`s (min height 48 via `ConstrainedBox`), then the list inside one `CardInkWell(margin: EdgeInsets.zero)` with `PlanningTodoRow`s and `AppDivider` between them, then the `truncated` note. `RefreshIndicator`. `AppContentWidth.padded`.
  - Loading: `Semantics(label: l.todos_loading, child: Column(PlaceholderCard() ×3))`.
  - Error: `Center(Column(Text(planningErrorMessage(mapPlanningError(e)), style: bodyMedium onSurface), Gap(Spacing.md), PillTextButton(label: l.todos_tryAgain, onPressed: invalidate)))`. For `PlanningUnauthorized` the button is "Close" (`maybePop`), as `PlanningErrorState` does.
  - Empty per filter: `PlanningEmptyState(icon: Icons.checklist_rounded, message: l.todos_empty{Mine|Couple|Overdue}, detail: l.todos_emptyDetail)`.
  - Tick: `ref.read(planningTodosProvider(rel).notifier).tick(t)`, then `context.showInfoSnackbar(l.todos_ticked, actionLabel: l.todos_undo, onAction: () => …undo(t))`. Errors go to `showPlanningError`.
  - Motion: removal uses no animation when `MediaQuery.disableAnimationsOf(context)`; otherwise `AnimatedSize` (200 ms).
- l10n keys (app_en.arb): `todos_title` "To-dos", `todos_seeAll` "See all", `todos_filterMine` "Mine", `todos_filterCouple` "Both of us", `todos_filterOverdue` "Overdue", `todos_assigneeYou` "You", `todos_overdue` "Overdue", `todos_emptyMine` "Nothing on your list", `todos_emptyCouple` "No to-dos yet", `todos_emptyOverdue` "Nothing overdue", `todos_emptyDetail` "Give a checklist item an owner or a due date and it shows here.", `todos_loading` "Loading to-dos", `todos_tryAgain` "Try again", `todos_ticked` "Ticked off", `todos_undo` "Undo", `todos_truncated` "Showing the first 200.", `todos_notDone` "{text}, not done" (placeholder `text`: String).

- [ ] **Step 1: Write the failing widget tests** (`planningTestApp(gateway, PlanningTodosScreen(relationshipId: 'r1'), coupleName: 'The Mensahs')` with a `list_planning_todos` handler; user `u-a`, partner `u-b`):
  - `Mine first: mine and unassigned, with plan, category, date and who` (finds `MyDateFormat.join([MyDateFormat.toDateShort(due), 'You'])` and `'The Mensahs'` for the unassigned row; no text containing "both of you").
  - `Both of us shows the partner's too; Overdue only past dates` (tap chips; an `HapticFeedback`/`SystemSound` mock counts one call per chip change).
  - `tick: the row goes, Ticked off with Undo, the RPC is called` (`g.callsTo('set_planning_block_item_checked').single['p_checked'] == true`).
  - `tap a row opens its plan` (an `entryId` match on the pushed `PlanningEntryScreen`).
  - `loading shows placeholder cards with one label` (gateway completes late via a `Completer`; `find.byType(PlaceholderCard)` count 3; `find.bySemanticsLabel('Loading to-dos')`).
  - `a failed load: a calm line and Try again, then the list` (the error text colour is `colorScheme.onSurface`, not `error`; tap `Try again`, the list shows).
  - `empty: per-filter copy`.
  - `200% text: rows and chips lay out without overflow` (`tester.view.physicalSize = Size(320, 640)`, `TextScaler.linear(2)`; `expect(tester.takeException(), isNull)`).
  - `tap targets meet 48dp and every control is labelled` (`await expectLater(tester, meetsGuideline(androidTapTargetGuideline)); await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));`).
  - `reduce motion: removal does not animate` (`MediaQuery(disableAnimations: true)`; after a tick one `pump()` without a duration already has the row gone).
  - `truncated: the note shows`.

- [ ] **Step 2: Run them and see them fail**
Run: `flutter test test/features/planning/planning_todos_screen_test.dart`
Expected: FAIL at compile (`PlanningTodosScreen` undefined).

- [ ] **Step 3: Implement** the row and the screen; add the arb keys; regenerate:
`flutter gen-l10n --arb-dir=lib/i10n --template-arb-file=app_en.arb --output-dir=lib/i10n/generated --output-localization-file=app_localizations.dart --no-synthetic-package`. Run `dart format` on the two new files only.

- [ ] **Step 4: Run them**
Run: `flutter test test/features/planning/planning_todos_screen_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit (only if the owner asks)**
```bash
git add lib/features/planning/presentation/widgets/planning_todo_row.dart lib/features/planning/presentation/screens/planning_todos_screen.dart lib/i10n/app_en.arb lib/i10n/generated test/features/planning/planning_todos_screen_test.dart
git commit -m "feat(planning): To-dos screen with Mine, Both of us and Overdue"
```

### Task 9: The To-dos card on Planning home, and "open the plan at that item"

**Files:**
- Create: `lib/features/planning/presentation/widgets/planning_todos_card.dart`
- Modify: `lib/features/planning/presentation/screens/planning_home_screen.dart` (the `header:` of `_categories`' `ReorderableListView.builder`, and `onRefresh`; nothing else)
- Modify: `lib/features/planning/presentation/screens/planning_entry_screen.dart` (add `highlightItemId` to `PlanningEntryScreen` and `_EntryBody`; pass it to `ChecklistBlockView`)
- Modify: `lib/features/planning/presentation/widgets/checklist_block_view.dart` (add an optional `highlightItemId`; key and highlight that row)
- Modify: `lib/features/planning/presentation/widgets/planning_doc_scope.dart` (`PlanningDocController.keyForItem`, `revealItem`)
- Modify: `lib/features/planning/presentation/widgets/planning_todo_row.dart` (`openPlanningTodo` passes `highlightItemId: t.id`)
- Test: `test/features/planning/planning_todos_card_test.dart`, `test/features/planning/planning_todo_highlight_test.dart`

**Interfaces:**
- Produces:
```dart
const planningTodosCardShown = 3;
class PlanningTodosCard extends ConsumerWidget {
  const PlanningTodosCard({super.key, required this.relationshipId, required this.onSeeAll});
  // Nothing while loading, on error, or with no to-dos (Recent's rule).
  // Header row "To-dos" (titleSmall w600, onSurface 0.8) + TextButton See all;
  // CardInkWell with up to 3 PlanningTodoRow from planningTodosFor(mine),
  // falling back to couple when mine is empty.
}
// PlanningEntryScreen / _EntryBody / ChecklistBlockView gain: final String? highlightItemId;
// PlanningDocController:
GlobalKey keyForItem(String itemId);           // stable per controller
void revealItem(String itemId, {required bool reduceMotion});
// Post-frame loop, at most 8 frames: if keyForItem(id).currentContext != null ->
// Scrollable.ensureVisible(ctx, alignment: 0.3, duration: reduceMotion ? Duration.zero
// : const Duration(milliseconds: 300)) and stop; else if scroll.hasClients and
// offset < maxScrollExtent -> jumpTo(min(offset + viewportDimension * 0.8, max)); else stop.
```
  Home header becomes `Column(mainAxisSize: MainAxisSize.min, children: [PlanningTodosCard(relationshipId:, onSeeAll: () => Navigator.of(context).push(planningRoute(PlanningTodosScreen(relationshipId:)))), PlanningRecentSection(...)])`. `onRefresh` also invalidates `planningTodosProvider(widget.relationshipId)`. The highlighted checklist row is wrapped in `KeyedSubtree(key: doc.keyForItem(id))` and an `AnimatedContainer` whose `primaryContainer` tint (alpha 0.35) fades to transparent after 2 s; with reduce motion it fades instantly after 2 s. `_EntryBody` calls `doc.revealItem` once, on the first frame with data.

- [ ] **Step 1: Write the failing tests:**
  - card: `shows up to three of mine above Recent` (order in the tree: the card's "To-dos" text above "Recent"), `nothing when empty or failing` (the `list_planning_todos` handler throws → no "To-dos" text, and categories still show), `See all opens the To-dos screen`, `a tick on the card removes the row`.
  - highlight: `opening at an item scrolls it into view` (a plan with 12 text blocks then a checklist whose 5th item is the target; `PlanningEntryScreen(highlightItemId: 'i5')`; after `pumpAndSettle` the item's rect is inside the viewport), `reduce motion: no scroll animation` (`disableAnimations: true`; one `pump()` after load reaches the item), `an unknown item id opens the plan normally` (no exception after 8 frames).
  - regression: `flutter test test/features/planning/planning_home_screen_test.dart test/features/planning/planning_recent_test.dart test/features/planning/planning_entry_screen_test.dart` stays green unchanged (their gateways have no `list_planning_todos` handler; the card hides on that error by design).

- [ ] **Step 2: Run them and see them fail**
Run: `flutter test test/features/planning/planning_todos_card_test.dart test/features/planning/planning_todo_highlight_test.dart`
Expected: FAIL at compile.

- [ ] **Step 3: Implement.** Edit `planning_home_screen.dart`, `planning_entry_screen.dart`, `checklist_block_view.dart` and `planning_doc_scope.dart` by hand, with **no dart format** on them. Run `dart format` on `planning_todos_card.dart` only.

- [ ] **Step 4: Run the whole Planning suite**
Run: `flutter test test/features/planning`
Expected: PASS (all pre-existing tests unchanged).

- [ ] **Step 5: Analyze**
Run: `flutter analyze lib/features/planning 2>&1 | grep -E "^\s*(error|warning)" || echo clean`
Expected: `clean`.

- [ ] **Step 6: Commit (only if the owner asks)**
```bash
git add lib/features/planning test/features/planning/planning_todos_card_test.dart test/features/planning/planning_todo_highlight_test.dart
git commit -m "feat(planning): To-dos card on Planning home; open a plan at its item"
```

## Checklist v3.1 evidence map (Phase 2)

Filled 2026-12-03 after the Phase 2 build. Extended by the final-review I-1 fix pass (migration `20261203100500`; contracts R8, C24, C25, C26; bill rows): see "Fix pass: final review I-1" after Phase 3. `flutter test test/features/planning` → 499 passed, 0 failed; `flutter test test/architecture test/app` → 259 passed; `flutter analyze` on touched planning files → no errors or warnings (only pre-existing infos).

| Item | Where it's proven | Result |
|---|---|---|
| 1.1 / 2.18 Idempotency | `planning_todos_controller_test.dart`: `tick: the row goes at once and the RPC gets checked true with an op id`, `undo sends checked false with a different op id and refetches`; server replay via `planning_applied_ops` (existing) | PASS |
| 1.3 Graceful degradation | `planning_todos_card_test.dart` `nothing when empty or failing` (no handler → card hidden, categories show); `planning_todos_screen_test.dart` `a failed load: a calm line and Try again, then the list`; controller `offline tick is queued and the row stays hidden after refetch` | PASS |
| 1.9 Consistency | Controller `build` uses `_refetchOnSignal(replayOutbox: true)`; last queued `CheckItemOp` per item overlays the fetch (offline test above) | PASS |
| 2.4 / 5.5 No leakage | Screen failed-load test: text is `planningErrorMessage(PlanningNetwork)` only | PASS |
| 2.6 Output | Item text rendered as plain `Text` in `PlanningTodoRow` | Done |
| 2.10 / 2.13 Resources | `PlanningDocController.revealItem`: ≤ 8 frames, checks `_disposed`/`hasClients`, once per item; `planning_todo_highlight_test.dart` `an unknown item id opens the plan normally`; highlight `Timer` cancelled in dispose | PASS |
| 2.17 Pure logic | `planning_todos_test.dart` (9 tests, no Flutter imports in `domain/planning_todos.dart`) | PASS 9/9 |
| 3.2 No N+1 | One `list_planning_todos` call per load (`loads the couple's to-dos` asserts the single call); filters local | PASS |
| 3.9 / 3.10 Retry | Existing outbox; `a deleted item: the row goes, a calm message` asserts `store.raw` empty (not_found never queued) | PASS |
| 4.4 No PII in logs | `grep -nE "debugPrint|print\(" ` over the 4 new lib files and the added provider/doc-scope lines → none | none |
| 5.1 / 5.2 UX | Calm onSurface line + Try again (screen test asserts colour = `onSurface`); `loading shows placeholder cards with one label`; filters local | PASS |
| 5.6 Accessibility | Screen: `tap targets meet 48dp and every control is labelled` (android + labeled guidelines), `200% text: rows and chips lay out without overflow`, `reduce motion: removal does not animate`; card: `200% text on a narrow phone: the card fits`; highlight: `reduce motion: no scroll animation`; chip haptic counted in `Both of us shows the partner's too; Overdue only past dates` | PASS |
| 6.1 Edge cases | `overdue: before today only; today is not overdue` (23:59, midnight, UTC today), `empty in, empty out for every filter`, `empty: per-filter copy`, `truncated: the note shows`, unknown highlight id | PASS |
| 6.2 Failure tests | network (offline tick, failed load), not_found, inactive (`a refused tick puts the row back`), `a full outbox puts the row back` | PASS |
| 6.4 Negative tests | Refused tick restores the row and queues nothing; deleted item stays gone; `Partner one` not on the card's Mine | PASS |
| 6.7 Coverage | `flutter test --coverage test/features/planning`: `domain/planning_todos.dart` 24/24 (100%); controller section of `planning_providers.dart` 45/49 (91.8%); `planning_todo_row.dart` 64/64 (100%), `planning_todos_screen.dart` 108/112 (96.4%), `planning_todos_card.dart` 45/47 (95.7%), `planning_doc_scope.dart` 63/65 (96.9%) | Recorded |
| 6.8 Mutation | (1) drop the pending-tick overlay → `offline tick … stays hidden after refetch` killed; (2) put a not_found row back → `a deleted item …` killed; (3) ignore reduceMotion in `revealItem` → `reduce motion: no scroll animation` killed; (4) no `revealItem` call → both highlight scroll tests killed | 4/4 killed |
| 8.1 Rollback | Additive: revert the home header `Column` back to `PlanningRecentSection` to hide the card; nothing else depends on it | Done |

**Fix pass (independent review, 2026-12-03).** These tests were added test-first. After this pass, `flutter test test/features/planning test/architecture test/app` gave 773 passed, 0 failed.
- C1: `ticking the highlighted item with Done open: no duplicate key`.
- I1: `offline undo keeps the list: no refetch into an error`, `offline Undo keeps the list on screen`, `a refresh that fails keeps the list and says so calmly`.
- I2: `reapplyPending hides rows ticked elsewhere, without a fetch`, `ticking inside the plan offline, then back: the row is gone`.
- I3: `opening at an item already ticked stays at the top`.
- I4: `the chips: a 48dp target around a pill as tall as any other chip`.
- Minors: `Overdue is recomputed when the app comes back`, `queued ticks decide visibility on load: the last op for an item wins`, `the item is tinted, then the tint fades`, `info line: a short date this year, the full date in another year`.
- Mutation: each fix was reverted in turn and its test failed (6/6 caught).

---|---|
| 1.1 / 2.18 Idempotency | Every tick has its own op id; undo uses a new one (Task 7 tests); server replay via `planning_applied_ops` (existing) |
| 1.3 Graceful degradation | Card hidden on failure (Task 9); screen error and Try again (Task 8); offline tick queued (Task 7) |
| 1.9 Consistency | Change-signal refetch via `_refetchOnSignal` (Task 7); the pending-op overlay keeps an offline tick hidden |
| 2.4 / 5.5 No leakage | Error text from `planningErrorMessage` only (Task 8 failed-load test) |
| 2.6 Output | Item text as plain `Text` (Task 8) |
| 2.10 / 2.13 Resources | `revealItem` bounded to 8 frames and checks `hasClients` (Task 9 unknown-id test) |
| 2.17 Pure logic | `planning_todos.dart` tested without Flutter (Task 6) |
| 3.2 No N+1 | One RPC per load; filters are local (Task 6) |
| 3.9 / 3.10 Retry | Existing outbox; `not_found` not retried (Task 7) |
| 4.4 No PII in logs | No `debugPrint` added (final grep) |
| 5.1 / 5.2 UX | Calm line plus Try again; PlaceholderCard on the first frame; local filters (Task 8) |
| 5.6 Accessibility | `androidTapTargetGuideline`, `labeledTapTargetGuideline`, 200% text, reduce motion (Tasks 8, 9) |
| 6.1 Edge cases | today vs overdue boundary, empty lists, truncated, unknown highlight id (Tasks 6, 8, 9) |
| 6.2 Failure tests | network, not_found, inactive, load failure (Tasks 7, 8) |
| 6.4 Negative tests | A refused tick restores the row and queues nothing; a deleted item stays gone (Task 7) |
| 6.7 Coverage | `flutter test --coverage test/features/planning`; record line % for `domain/planning_todos.dart` (target ≥ 90%), the controller (≥ 70%) and widgets (≥ 50%) |
| 8.1 Rollback | Additive: revert the card's two header lines to hide it; nothing else depends on it |

---

# Phase 3: Switches, push deep links, manual docs

Ends green when `flutter test test/core/notifications test/app/documentations test/features/planning` passes, the full `flutter test` passes except the 3 known healing `journal_list` goldens, and `deno test` passes for `process-scheduled-notifications`.

### Task 10: The two switches in Settings → Notifications

**Files:**
- Modify: `lib/core/notifications/presentation/providers/notification_state.dart` (`NotificationSettingsState`: two fields, constructor defaults, `copyWith`)
- Modify: `lib/core/notifications/presentation/providers/notification_settings_notifier.dart` (load the two keys; `setPlanningTodoRemindersEnabled`, `setPlanningGoalNudgesEnabled`; `_updateSetting` gains the two params; `resetToDefaults` passes true/false)
- Modify: `lib/core/notifications/data/repositories/notification_repository_interface.dart` and `…_impl.dart` (`updateNotificationSettings` gains `bool? planningTodoRemindersEnabled, bool? planningGoalNudgesEnabled` → columns `planning_todo_reminders`, `planning_goal_nudges`; the default-row map gains `'planning_todo_reminders': true, 'planning_goal_nudges': false`)
- Modify: `lib/core/notifications/presentation/screens/notification_settings_screen.dart` (a new `NoteSection` titled `l.notif_planningSection` after "Chat"; update the class doc comment)
- Modify: `lib/i10n/app_en.arb` (keys below; also `notificationsItemSubtitle` → "Chat, to-dos and goal nudges")
- Modify: `test/core/notifications/notification_settings_screen_test.dart`

**Interfaces:**
- Produces: `NotificationSettingsState.planningTodoRemindersEnabled` (default `true`), `.planningGoalNudgesEnabled` (default `false`). The notifier methods are `Future<void> setPlanningTodoRemindersEnabled(bool)` and `Future<void> setPlanningGoalNudgesEnabled(bool)`. Each saves at once (optimistic, and reverts with the existing "Couldn't save that. Please try again." on failure).
- Rows: `InfoRowWidget(pinAvatar: false, showAvatar: false, isToggleItem: true, …)` exactly like the chat rows. Each has `key: const ValueKey('notif-todo-reminders')` / `ValueKey('notif-goal-nudges')`, and the second has `showDivider: false`. Icons are `Icons.checklist_rounded` and `Icons.flag_outlined`. `onToggleChanged: (on) { if (!state.isSaving) notifier.set…(on); }`. The haptic comes from the toggle's existing behaviour: confirm `InfoRowWidget`'s toggle path already calls `selectionHaptic`. If it doesn't, wrap the callback with `withSelectionHaptic`, in the new rows only.
- l10n: `notif_planningSection` "Planning", `notif_todoReminders` "To-do reminders", `notif_todoRemindersSub` "One morning reminder on the day a to-do is due.", `notif_goalNudges` "Goal nudges", `notif_goalNudgesSub` "At most once a week, when a goal falls behind its pace."

**Regression note (shared file):** the existing test's `_Repo` fake overrides `updateNotificationSettings`. Adding parameters breaks the override at compile time, so update the fake's signature. Its finders `findsNWidgets(2)` and `find.byType(Switch).first/.last` assume two switches; change them to key-scoped finders for the chat rows. The existing behaviours (two chat rows save as before, previews locked when chat is off, revert on failure, retry on load failure) must keep passing unchanged in substance.

- [ ] **Step 1: Write the failing tests** in `notification_settings_screen_test.dart`:
  - update `_Repo`: return and record the two new keys (`saved` becomes a list of named records).
  - `the Planning switches: to-dos on, goal nudges off by default` (repo returns no planning keys → the todo switch is true and the goal switch false).
  - `each Planning switch saves at once` (tap goal → recorded `planningGoalNudgesEnabled: true`; tap todo → `planningTodoRemindersEnabled: false`).
  - `a failed Planning save goes back and says so`.
  - `200% text: the Planning rows fit` (existing `textScale` param, `Size(320, 640)`; no exception).
  - `labels and 48dp` (`androidTapTargetGuideline`, `labeledTapTargetGuideline`).
  - re-key the existing tests: `find.byType(Switch)` counts become 4; preview/chat finders use `find.descendant(of: find.byKey(ValueKey('notif-chat')), …)`. Add `key: const ValueKey('notif-chat')` and `ValueKey('notif-previews')` to the two existing rows. That is a key-only change to the existing rows, with no visual change.

- [ ] **Step 2: Run them and see them fail**
Run: `flutter test test/core/notifications/notification_settings_screen_test.dart`
Expected: FAIL (the new tests can't find the rows; the fake doesn't compile until the interface changes, so change the interface first in Step 3 if compilation blocks the red run, and record that).

- [ ] **Step 3: Implement** state, notifier, repository, screen and arb, then regenerate l10n (command in Global Constraints). Edit these pre-existing files by hand, with no dart format.

- [ ] **Step 4: Run them, plus the rest of the notifications tests**
Run: `flutter test test/core/notifications test/features/settings`
Expected: PASS.

- [ ] **Step 5: Commit (only if the owner asks)**
```bash
git add lib/core/notifications lib/i10n/app_en.arb lib/i10n/generated test/core/notifications/notification_settings_screen_test.dart
git commit -m "feat(settings): to-do reminders and goal nudges switches"
```

### Task 11: Push deep links: plan at item, and the To-dos list

**Files:**
- Modify: `lib/app/routing/app_router.dart` (`RouteNames.planningTodos = '/planning/todos'`; a new `GoRoute(path: RouteNames.planningTodos, name: 'planning_todos', builder: … routeExtra<String>(state) → PlanningTodosScreen or PlanningUnavailableScreen)`; in the existing `planningEntry` builder, pass `highlightItemId: state.uri.queryParameters['item']`)
- Modify: `lib/core/notifications/config/notification_config.dart` (`case 'planning_entry'`: when `data['item_id']` is a non-empty String, push `Uri(path: RouteNames.planningEntry, queryParameters: {'item': itemId}).toString()` with the same `extra`; add `case 'planning_todos'`: non-empty `relationship_id` → `push(RouteNames.planningTodos, extra: rel)`, else `go(RouteNames.home)`)
- Modify: `supabase/functions/process-scheduled-notifications/index.ts` (`privacySafeData` allowlist: add `"item_id",` after `"entry_id",` with the comment `// Planning to-do reminder: the item to scroll to (an id, never its text).`)
- Modify: `supabase/functions/process-scheduled-notifications/privacy_allowlist.test.ts` (add a test)
- Test: `test/core/notifications/planning_reminder_tap_test.dart`

**Interfaces:**
- Consumes: Task 9's `PlanningEntryScreen.highlightItemId`; Task 8's `PlanningTodosScreen`.
- Produces: `RouteNames.planningTodos`. Push payloads (Task 4) map as follows: `planning_entry` with `item_id` → plan at that item; `planning_entry` without it → plan (unchanged); `planning_todos` → To-dos screen (filter Mine).

**Regression note (shared files):** `app_router.dart` and `notification_config.dart` are core. The changes are one new route, one new `case`, and an optional query parameter on an existing route whose `extra` type is unchanged. A `planning_entry` push without `item_id` must behave exactly as today (test below).

- [ ] **Step 1: Write the failing tests** in `planning_reminder_tap_test.dart` (the `journal_reminder_tap_test.dart` pattern: a GoRouter with stub routes `RouteNames.planningEntry` → `Text('ENTRY ${extra.entryId} ${uri.queryParameters['item']}')` and `RouteNames.planningTodos` → `Text('TODOS ${extra}')`; call `buildNanoEmbryoNotificationConfig().onNotificationTap!`):
  - `planning_entry with item_id opens the plan at the item` → `ENTRY e1 i1`.
  - `planning_entry without item_id is unchanged` → `ENTRY e1 null`.
  - `planning_todos opens the To-dos list` → `TODOS r1`.
  - `planning_todos without a relationship goes home`.
  And in `privacy_allowlist.test.ts`:
```ts
Deno.test("privacySafeData keeps 'item_id' for Planning to-do reminders", () => {
  const start = src.indexOf("function privacySafeData");
  const end = src.indexOf("return Object.fromEntries", start);
  const list = src.slice(start, end);
  if (!/"item_id",/.test(list)) throw new Error("'item_id' is not in the allowlist");
});
```

- [ ] **Step 2: Run them and see them fail**
Run: `flutter test test/core/notifications/planning_reminder_tap_test.dart; (cd supabase/functions/process-scheduled-notifications && deno test privacy_allowlist.test.ts)`
Expected: FAIL (`RouteNames.planningTodos` undefined; `'item_id' is not in the allowlist`).

- [ ] **Step 3: Implement** the three edits by hand (no formatting of these files).

- [ ] **Step 4: Run them**
Run: `flutter test test/core/notifications && (cd supabase/functions/process-scheduled-notifications && deno test)`
Expected: PASS.

- [ ] **Step 5: Commit (only if the owner asks)**
```bash
git add lib/app/routing/app_router.dart lib/core/notifications/config/notification_config.dart supabase/functions/process-scheduled-notifications/index.ts supabase/functions/process-scheduled-notifications/privacy_allowlist.test.ts test/core/notifications/planning_reminder_tap_test.dart
git commit -m "feat(planning): reminder taps open the plan at its item or the To-dos list"
```

### Task 12: User manual section and final verification

**Files:**
- Modify: `lib/app/documentations/user_manual/data/planning_docs.dart` (add one `ManualSection`, order 4, after "Building a plan"; update the `planning_tabs` bullet for Planning to mention To-dos)
- Test: `test/app/documentations/planning_todos_docs_test.dart`

**Interfaces:**
- Produces: `ManualSection(id: 'planning_todos_reminders', title: 'To-dos and reminders', subtitle: 'What\'s yours, and a nudge on the day', icon: Icons.checklist_rounded, category: 'Planning', order: 4, contents: [...])` with this exact copy:
  1. `ManualContent(id: 'planning_todos_view', title: 'To-dos', numberPrefix: '1', content: 'Every checklist item with an owner or a due date, from every plan, in one list at the top of Planning. Show yours, everything in your journal, or what\'s overdue, and tick things off right there.')`
  2. `ManualContent(id: 'planning_todo_reminders', title: 'A reminder on the day', numberPrefix: '2', content: 'On the morning a to-do is due, its owner gets one reminder; with no owner, each of you does. In Home & bills it comes the day before. Several on one day arrive as one, and an overdue to-do is never reminded again.')`
  3. `ManualContent(id: 'planning_goal_nudges', title: 'Goal nudges', numberPrefix: '3', content: 'Turn on Goal nudges in Settings → Notifications to hear, at most once a week, about a goal that\'s behind its pace.')`
  4. `ManualContent(id: 'planning_reminders_quiet', title: '', type: ManualContentType.tip, content: 'Reminders come in your own morning, and stop while you\'re in a quiet patch. Turn them off any time in Settings → Notifications.')`
  - `planning_tabs` Planning bullet becomes: `'**Planning:** your to-dos, then your categories and plans, with what you worked on recently.'`
  No flag is required (`DocumentationRegistry._requiredFlags` is untouched: To-dos ships without a client flag).

- [ ] **Step 1: Write the failing test** `planning_todos_docs_test.dart`: `DocumentationRegistry.initialize()`; get the module `planning`; expect a section with id `planning_todos_reminders` whose four content ids are as above; no text in the module contains `'both of you'` or `'you both'` (case-insensitive); `'**'` counts are balanced.

- [ ] **Step 2: Run it and see it fail**
Run: `flutter test test/app/documentations/planning_todos_docs_test.dart`
Expected: FAIL (`section planning_todos_reminders not found`).

- [ ] **Step 3: Implement** the section by hand, with no formatting of `planning_docs.dart`.

- [ ] **Step 4: Run the manual tests**
Run: `flutter test test/app/documentations`
Expected: PASS (including `manual_content_guard_test.dart`: unique ids; this plan uses no id that already exists — `planning_todos` exists, so the new ids are `planning_todos_view` and the others above).

- [ ] **Step 5: Final verification (whole feature)**
  - `flutter test 2>&1 | tail -5` → all pass except the 3 known healing `journal_list` goldens (never update them).
  - `flutter analyze 2>&1 | grep -E "^\s*(error|warning)" | grep -v "^$" || echo clean` on touched paths → `clean`.
  - `flutter test --coverage test/features/planning test/core/notifications && lcov --summary coverage/lcov.info` → record per-area line coverage in the ledger (domain/planning_todos.dart ≥ 90%).
  - Re-run every Phase 1 SQL contract plus the concurrency script on `attune_spec3a` → all PASS.
  - PII and secrets: `git diff --name-only | xargs grep -nE "debugPrint\(.*(text|title|display_?[Nn]ame)|print\(" || echo none` → `none`; `git diff | grep -nE "sk_|Bearer |service_role_key" || echo none` → `none`.
  - Copy: `grep -rniE "both of you|you both" lib/features/planning/presentation/screens/planning_todos_screen.dart lib/features/planning/presentation/widgets/planning_todo*.dart lib/core/notifications/presentation/screens/notification_settings_screen.dart supabase/migrations/20261203*.sql` → no output.
  - Write the phase ledgers: `.superpowers/sdd/2026-12-03-planning-todos-reminders/phase-{1,2,3}.md`, each with its evidence map filled with actual commands, outputs and mutant results.

- [ ] **Step 6: Commit (only if the owner asks)**
```bash
git add lib/app/documentations/user_manual/data/planning_docs.dart test/app/documentations/planning_todos_docs_test.dart
git commit -m "docs(manual): To-dos and reminders"
```

## Checklist v3.1 evidence map (Phase 3)

Filled 2026-12-03 after the Phase 3 build (Tasks 10–12). Commands: `flutter test test/core/notifications/notification_settings_screen_test.dart` → 14 passed; `flutter test test/core/notifications` → 138 passed; `flutter test test/app/documentations` → 43 passed; `(cd supabase/functions/process-scheduled-notifications && deno test --allow-read --allow-env)` → 18 passed, 0 failed (the repo's Deno tests read `index.ts`, so `--allow-read` is needed; the plan's bare `deno test` fails on permissions); `flutter test test/features/planning test/features/settings test/architecture test/app test/core` → 1333 passed; its 21 failures were 20 Phase 2 planning files mid-edit by the parallel review plus `text_scale_routes_test` (fixed, see rulings); re-run `flutter test test/features/planning` → 511 passed, 0 failed; full `flutter test` → 10120 passed, 5 failed: the 3 known healing `journal_list` goldens, `settings_large_text_test` `Settings, 390 wide, text 1.0` (golden pixel diff 0.37%; still fails with this phase's subtitle change reverted, so pre-existing), and `planning_todos_screen_test.dart` failing to load while the review was editing it (passes in the re-run); Phase 1 SQL contracts re-run on `attune_spec3a` (schema, read, goal pace, job, plus neighbours journal_reminder_days and planning_recent) → all PASS; `planning_reminders_concurrency.sh` → PASS.

| Item | Where it's proven | Result |
|---|---|---|
| 1.1 / 2.18 Idempotency | `updateNotificationSettings` writes absolute booleans with `.update(...).eq('user_id', …)`; `each Planning switch saves at once` records exactly one write per tap | PASS |
| 1.3 / 6.2 Failure | `a failed Planning save goes back and says so` (switch back to off, calm snackbar, no `StateError` text); `planning_todos without a relationship goes home`; `planning_entry without its plan still goes home` | PASS |
| 1.4 / 1.5 AuthN/Z | Unchanged RLS `users_own_settings` + table grants (`20261202130000_client_table_grants.sql`); the client writes only `eq('user_id', userId)`; new columns covered by table-level grants (Phase 1 schema contracts PASS) | PASS |
| 2.4 / 5.5 No leakage | Allowlist adds `item_id` (an id) only; Deno test `privacySafeData keeps 'item_id' for Planning to-do reminders`; push copy has no titles (Phase 1 job contracts PASS) | PASS |
| 4.4 No PII in logs | `git diff -- <touched files> \| grep "^+" \| grep -nE "debugPrint\(.*(text\|title\|display_?[Nn]ame)\|print\("` → none; secret grep (`sk_`, `Bearer `, `service_role_key`) → none | none |
| 5.1 Actionable | "Couldn't save that. Please try again." re-tested for both the chat and the Planning switches | PASS |
| 5.6 Accessibility | `labels and 48dp` (androidTapTargetGuideline + labeledTapTargetGuideline over all four switches); `200% text: the Planning rows fit` (320×640); existing `fits at text 1.3/2.0`; new rows' toggles call `selectionHaptic` via `withSelectionHaptic` (InfoRowWidget's toggle has none) | PASS |
| 6.1 Edge cases | Missing Planning keys → defaults on/off; saved values read back; `item_id` empty or non-String → plain plan route | PASS |
| 6.4 Negative tests | `planning_entry without item_id is unchanged` (`ENTRY e1 null`); previews stay locked when chat is off (existing, re-keyed); a Planning save never writes the chat columns | PASS |
| 6.7 Coverage | `flutter test --coverage test/core/notifications test/app/documentations/planning_todos_docs_test.dart`: `notification_settings_screen.dart` 86/93 (92.5%), `notification_settings_notifier.dart` 41/51 (80.4%), `notification_config.dart` 83/116 (71.6%), `planning_docs.dart` 35/37 (94.6%) | Recorded |
| 6.8 Mutation | (1) todo default `?? true` → `?? false`: 3 tests killed; (2) `_labelled` without `MergeSemantics`: `labels and 48dp` killed; (3) ignore `item_id` in the tap handler: `planning_entry with item_id …` killed; (4) roll back to current state instead of `previousState` on failure: 2 tests killed; (5) `item_id` absent from the allowlist: Deno test red (the TDD red run) | 5/5 killed |
| 7.1–7.3 Scans | No new packages; `flutter analyze` on touched files → no errors/warnings from this phase (one pre-existing `unused_import` warning in untouched `notification_provider.dart`); secret grep none | PASS |
| 8.1 Rollback | Server: `planning_reminders` flag off stops all pushes; the switches are harmless with the flag off; the new route and `planning_todos` case are inert without pushes; client revert = the route, the case and the NoteSection | Done |
| 8.2 Smoke | Owner runs `supabase/tests/planning_reminders_smoke.sql` after deploy | Owner step |

Phase 3 rulings:
- Ruling: the four Notifications switch rows are wrapped in a screen-local `MergeSemantics` — `InfoRowWidget` leaves toggle rows unmerged, so the existing chat switches had no label and the plan's `labeledTapTargetGuideline` test could not pass — cost if wrong: screen readers now read each row as one labelled switch (intended); no visual change; the shared `InfoRowWidget` is untouched.
- Ruling (corrected after the final review, M-1): `planning_todos` is listed in `text_scale_routes_test.dart`'s `_audited` (large text allowed), not `_notYetAudited` — the architecture guard requires every route to be classified, and `/planning/todos` gets the large-text cap under the `/planning` prefix like the other audited Planning routes — cost if wrong: none found; the screen is tested at 200% on 320×640 (`200% text: rows and chips lay out without overflow`, and since the I-1 fix `200% text on a narrow phone: bill rows fit`).
- Ruling: the route is named `planning_todos`, not `planningRouteName` — GoRouter route names must be unique — cost if wrong: a To-dos screen opened from a push is not closed by `closePlanningFlow` when the relationship ends (same as the Planning home route today); its RPC then refuses and the screen shows the error state.
- Ruling: two pre-existing lines in `planning_docs.dart` said "both of you" / "you both" (the "Needs you" to-do line and the Map bullet); reworded to "each of you" so the plan's copy test can hold for the whole Planning topic — cost if wrong: two manual lines read slightly differently.
- Ruling: phase ledgers stay in this plan (as Phases 1 and 2 did), not in `.superpowers/sdd/…/phase-{1,2,3}.md` — cost if wrong: none; the evidence is above.
- Ruling: `notificationsItemSubtitle` changed in `app_en.arb` only; the five other locales keep their translated "Chat notifications and previews" until translated — cost if wrong: non-English Settings subtitles don't mention to-dos yet.

| Item | Where it's proven (plan) |
|---|---|
| 1.1 / 2.18 Idempotency | The settings write is an UPDATE of absolute values (re-sending the same value has the same effect) (Task 10) |
| 1.4 / 1.5 AuthN/Z | RLS `users_own_settings` (Phase 1 S2); the client writes only `eq('user_id', userId)` |
| 1.3 / 6.2 Failure | A failed save reverts with a message (Task 10); a tap without a relationship goes Home (Task 11) |
| 2.4 / 5.5 No leakage | The push data allowlist adds an id only; copy has no titles (Phase 1 C18; Task 11 Deno test) |
| 4.4 No PII in logs | Final verification grep |
| 5.1 Actionable | "Couldn't save that. Please try again." (existing, re-tested) |
| 5.6 Accessibility | Tap target and label guidelines, 200% text on the new rows (Task 10) |
| 6.4 Negative tests | `planning_entry` without `item_id` is unchanged (Task 11); previews still locked when chat is off (Task 10 existing test) |
| 6.7 Coverage | Final verification coverage summary |
| 7.1–7.3 Scans | No new packages; analyze and secret grep in final verification |
| 8.1 Rollback | Flag `planning_reminders` off (server); the switches stay harmless with the flag off; the new route and case are inert without pushes |
| 8.2 Smoke | Owner runs `supabase/tests/planning_reminders_smoke.sql` after deploy |

## Fix pass: final review I-1 (2026-12-03)

Finding: a grouped reminder that included Home & bills Expenses lines opened a To-dos list that didn't hold them ("2 things are due tomorrow" for two bills → "Nothing on your list"). Owner decision, implemented: (1) the To-dos list also shows the dated Home & bills Expenses lines the job reminds about, as bills (Expenses icon, "Bill" in the info line, no tick box; tapping opens the plan); (2) a person's group all in one plan is sent as `planning_entry` for that plan (no `item_id`); only a cross-plan group is `planning_todos`; (3) the Phase 3 text-scale ruling is corrected (above).

Rulings:
- Ruling: the server change is a **new** migration, `20261203100500_planning_todos_bills_and_single_plan_push.sql` (CREATE OR REPLACE of `list_planning_todos` and `planning_enqueue_reminders`, grants restated exactly), not an in-place edit of `…100100`/`…100300` — the scratch DB already had those applied and a separate file keeps the review trail and the fail-first runs honest — cost if wrong: one more file in the deploy list (all eight push together).
- Ruling: `list_planning_todos`'s `assigned_to` now follows the job's rule 6 — a member as is, anyone outside the couple reads as unassigned (and an undated checklist item "owned" by an outsider drops out) — without it the C22 case (an outsider-assigned item reminds both partners) still broke the invariant under Mine — cost if wrong: an item whose owner is no longer a member shows the couple name instead of the partner's.
- Ruling: an Expenses line isn't scrolled to; `PlanningEntryScreen` reveals only checklist items (one guard in `planning_entry_screen.dart`), so a bill opens its plan at the top — before, the reveal loop found no key and jumped the page down for 8 frames, away from the hero — cost if wrong: on a long Home & bills plan the person scrolls to the bill themselves.
- Ruling: the single-item push for an Expenses line still carries `item_id` (M-8 left as is) — the client guard above makes it harmless — cost if wrong: none.
- Ruling: `planning_todo_row.dart`, `planning_todos_card.dart`, `planning_todos_screen.dart` and the new to-do test files were `dart format`ted — they are new, untracked files of this feature and were formatter-clean before the edit (checked with `--set-exit-if-changed`); tracked files (`planning_models.dart`, `planning_entry_screen.dart`, `planning_docs.dart`, `planning_todos_docs_test.dart`) were edited by hand — cost if wrong: none.
- Ruling: the manual's To-dos line gains one sentence ("Bills with a due date in Home & bills are listed too; tap one to open its plan.") so it stays true — cost if wrong: one line of copy for the owner's copy pass (M-6).

| Item | Where it's proven | Result |
|---|---|---|
| I7 invariant | `planning_reminders_job_contracts.sql` C26: a mixed morning (checklist items in two plans, unassigned and Kofi's bills, an outsider-assigned item); for every to-do push, planning_todos → every ledger item of the push is in the recipient's `list_planning_todos` under Mine; planning_entry → every item is in that plan; both partners' list branch ran | PASS (red before: 3 of A's pushed items missing from Mine) |
| Single-plan group | C24: two Home & bills lines due tomorrow → `planning_entry`, `entry_id` = the bills plan, no `item_id`, body `2 things are due tomorrow.`, B the same; two checklist items in one plan today → the same | PASS (red before: got `planning_todos`) |
| Cross-plan group | C25: a Lisbon to-do today + a Home & bills line tomorrow → `planning_todos`, no `entry_id`/`item_id`, body `1 thing due today, 1 tomorrow.`, and the list it opens holds both (`bill,todo`); B (the bill only) → `planning_entry` for the bills plan | PASS (red before: the list held no bill) |
| List: bills | `planning_todos_read_contracts.sql` R8: dated Home & bills lines in, `kind` `bill` (checklist rows `todo`), text/due/plan/block/category; for both partners; Kofi's line carries his id; an outsider-assigned item reads unassigned; out: undated, paid, deleted, done plan, archived plan, put-away plan, hidden Home & bills category, another couple's line, an Expenses line outside Home & bills (x10, R2); ordered by due date with the to-dos | PASS (red before: dated bills missing) |
| 1.4 / 1.5 / 7.4 AuthN/Z | `planning_v2_actor` unchanged; R6 (stranger `not_found`, anon no EXECUTE, authenticated EXECUTE) and P1 (job service_role only) re-run after the new migration | PASS |
| 1.11 / I3 Privacy | C18 re-run over every push including C24–C26 (no fixture text, no plan title, no `zq7`) | PASS |
| 1.1 / 1.6 Idempotency, concurrency | Source keys, ledger, advisory lock unchanged; C7, C16, C19, C23 and `planning_reminders_concurrency.sh` re-run | PASS; concurrency PASS, no clone DB left |
| 5.6 Accessibility | `planning_todos_screen_test.dart` `a bill shows in Mine, marked as a bill, with no tick box` (no Checkbox in the bill row, the to-do keeps its; semantics `Water, bill due <date>, in House` and `Rates, bill overdue since <date>, in House`, never "not done"; androidTapTargetGuideline + labeledTapTargetGuideline with bill rows); `200% text on a narrow phone: bill rows fit` (320×640) | PASS |
| 6.1 Edge cases | `planning_todos_test.dart` group `bills (final review I-1)`: `kind` bill / todo / missing (older server) / unknown; Mine holds unassigned and mine bills, never the partner's; Overdue holds overdue bills; info line `date - [Overdue -] Bill - who`, never on a to-do | PASS 4/4 |
| 6.2 / 6.4 Failure, negative | `tapping a bill opens its plan at the line` (entry e9, `highlightItemId` water, no tick RPC); `tickPlanningTodo` returns early for a bill; `planning_todo_highlight_test.dart` `opening at an Expenses line (a bill): the plan stays at its top, no error` | PASS (the highlight test was red before: the page jumped away) |
| Card | `planning_todos_card_test.dart` `a bill on the card: marked as a bill, no tick box` | PASS |
| Manual | `planning_todos_docs_test.dart` asserts the bills sentence | PASS (red first) |
| 6.8 Mutation | (1) no `WHEN g.n_entries = 1` arm → C24 killed (the fail-first run); (2) no `expenses` arm in the list → R8, C25, C26 killed (fail-first runs); (3) raw `assigned_to` in the list → R8 `outsider reads as unassigned` and C26 killed; (4) the row ignores `isBill` → `a bill shows in Mine …` and the card test killed; (5) no checklist guard on the reveal → the Expenses-line highlight test killed | 5/5 killed |

Commands (all from the repo root, on `attune_spec3a` only): every Phase 1 SQL file (`planning_todos_reminders_schema_contracts`, `planning_todos_read_contracts`, `planning_goal_pace_contracts`, `planning_reminders_job_contracts`, plus neighbours `journal_reminder_days_contracts` and `planning_recent_contracts`) → PASS; `bash supabase/tests/planning_reminders_concurrency.sh` → PASS; `flutter test test/features/planning test/core/notifications test/architecture test/app` → 921 passed, 0 failed; `flutter test test/app/documentations/planning_todos_docs_test.dart` → 3 passed; `flutter analyze` on the 14 changed Dart files → No issues found.

---

## Owner deploy steps (never run by an agent)

Final list, 2026-12-03 after Phase 3:

1. Push the migrations in order: `20261203100000`, `…100010`, `…100100`, `…100110`, `…100200`, `…100300`, `…100400`, `…100500` (schema + opt-in columns, grants, read RPC + grants, pace rule, generator + its `*/15` cron, ledger prune cron, and the I-1 fix: bills in the To-dos list + single-plan groups open their plan). Push all eight together; `…100500` replaces two functions from `…100100` and `…100300`. Flag `planning_reminders` is seeded **on** (Open question 4: turn it off first if pushes should wait for device checks).
2. Redeploy the `process-scheduled-notifications` function (the `item_id` allowlist; `supabase functions deploy process-scheduled-notifications`). Until then, to-do pushes open the plan at its top, not at the item. Its Deno tests: `cd supabase/functions/process-scheduled-notifications && deno test --allow-read --allow-env` (18 pass).
3. Ship an app build with Phases 2–3 (To-dos card/screen, the two switches, deep links) only after step 1. Older builds: a single to-do push, or a group in one plan, opens the plan; a grouped `planning_todos` push opens Home. No build with Phase 2 has shipped; ship the one with the I-1 fix (a Phase 2 build without it ignores `kind` and would draw a bill row with a tick box).
4. Run `supabase/tests/planning_reminders_smoke.sql` against hosted.
5. Device checks: a to-do due tomorrow assigned to you → a reminder the next morning between 08:00 and 11:00 local; tap → the plan scrolls to the item. Three due the same day in different plans → one push → the To-dos list, holding all three; two bills due tomorrow in Home & bills → one push → that plan; the To-dos list shows the bills with "Bill" and no tick box. Goal nudges on, with a goal behind pace → one nudge that week. Quiet for a while on → nothing. Settings → Notifications: To-do reminders off → no to-do push next morning; both switches survive an app restart; airplane mode → a switch flips back with "Couldn't save that. Please try again."; VoiceOver/TalkBack read each switch with its title.
6. Rollback if needed: `UPDATE public.feature_flags SET enabled = false WHERE key = 'planning_reminders';`

## Open questions for the owner (with recommended answers)

1. **Bills as reminders.** The Home & bills starter keeps bills as *Expenses lines* with due dates, not checklist items, so "the day before for home_bills" would almost never fire on checklist items alone. **Recommended: yes.** Expense lines with a due date in Home & bills get the day-before reminder too (built in: rule 2). **Decided (final-review I-1, owner decision):** they are also in the To-dos list, marked "Bill" with the Expenses icon and no tick box (they can't be ticked there); tapping opens the plan (an Expenses line isn't scrolled to: the plan opens at its top). If the answer to reminders is ever no, delete the `expenses` arm of rule 2 and of `list_planning_todos` (20261203100500), contract C5's expense half, R8, C24's first half and C25/C26's bill lines.
2. **"At most one reminder per item ever" when the due date is moved later.** As built, an item reminded once is never reminded again, even after you give it a new date. **Recommended: keep it as built** (no nagging is the point). If the owner wants a reminder on the new date, the ledger's `period` becomes the due date (`period = i.due_date::text`) — a two-line change plus one contract.
3. **What "Mine" shows.** **Recommended: yours plus unassigned dated to-dos**, which is exactly what reminders send you, so a reminder's tap always lands on a list that contains it. The alternative is "assigned to you only". **Decided:** yours plus unassigned (bills included). Since the I-1 fix the promise holds for bills too, an owner outside the couple reads as unassigned in the list (as the job sends it to both), and a group in one plan opens that plan instead of the list; pinned by contracts R8, C24, C25 and C26.
4. **Rollout.** The `planning_reminders` flag is seeded **on**, to match the flags-on testing programme. **Recommended: on.** Turn it off before the first deploy if reminders should wait until device checks are done.
5. **The DST fix in `goal_pace.dart`** (Decision 9) changes the app's pace line only on spans that cross a spring-forward DST change, where it was a day short. **Recommended: accept it** (it's required for the server and the app to agree).
