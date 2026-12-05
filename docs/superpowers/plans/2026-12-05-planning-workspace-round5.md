# Planning Workspace Round 5 (Goals) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A goal is one of three kinds: **reach a number** (a count or money, as today), **finish steps** (a checklist, as today) or **build a habit** ("n times a week", which starts fresh every Monday). Diet's "Cook at home" becomes a 5-a-week habit, so it finally resets. Every contribution says who added it and when, and each goal has a **progress-over-time chart** (snapshots per contribution or tick; habits shown as weeks). A goal can turn on an optional weekly **"How's it going?"** check-in: each of you adds one line and a feeling, and the check-ins are kept as the goal's story. It is off by default and never a streak. **Reaching a goal celebrates for both of you**, each once, with the app's petals, and offers **Share a win** (Spec 7).

**Architecture:**
- **Server:**
  - A progress block's `payload.mode` gains `'habit'`; its `target_minor` is the times per week (1–7). `payload.checkin` (boolean) turns on the weekly check-in.
  - A habit mark is a progress item made by `save_planning_rich_item` with `{day?, label?}`. It counts 1 for the day in the new `counts_for` column. Only one live mark per habit per day (pre-check + partial unique index).
  - `planning_v2_block_computed`'s habit branch gives `current` (this week's count, in the viewer's local week, Monday start), `per_week`, `week_start` and `marked_days`.
  - A BEFORE trigger on `planning_blocks` guards progress blocks: a habit target is 1–7, and the unit can't change, nor can money switch to habit, while contributions exist.
  - New `planning_progress_snapshots` table (no user column), written by AFTER triggers on items and blocks for numeric and checklist goals, and backfilled from existing items. New RPC `get_planning_progress_history(p_block_id)` returns the points (numeric/checklist) or the last 12 weeks (habit).
  - New `planning_goal_checkins` table (one per person per goal per local ISO week), RPCs `save_planning_goal_checkin` / `delete_planning_goal_checkin`. The story (newest 52) is embedded in the progress block object. Your own check-ins join "Download my data".
  - New `planning_goal_celebration_seen` table. The entry object gains `celebrated_at` and `celebration_seen` (for the reader). New RPC `mark_planning_goal_celebration_seen(p_entry_id)`. A habit never "reaches". The quiet path marks the goal seen for both.
  - Contributions and habit marks are kept out of the activity push (they are ticks in spirit: Call 3). Habits are kept out of the weekly goal nudge (no guilt).
  - Progress blocks hold up to 5,000 contributions. The block object embeds the newest 60 (`items_more`).
- **Client:**
  - `PlanningProgress` gains `isHabit`, `perWeek`, `weekStart`, `markedDays`, `checkinOn`, `checkins`, `myCheckinThisWeek` and `itemsMore`. `PlanningEntry` gains `celebratedAt` and `celebrationSeen`.
  - Two shared fl_chart widgets in `lib/core/widgets/charts/`: `AppLineChart` (stepped, with an optional target line) and `AppBarChart` (weeks, with an optional target line). `fl_chart ^0.68.0` is already a dependency (used by `AppPieChart`), so nothing new is added.
  - `ProgressBlockView` gains the habit week row with "Did it today" / "Another day", who-and-when on each contribution, the chart, the check-in card and the story.
  - The add-block kind picker gains "Build a habit", and the block's menu gains "Change kind" and "Weekly check-in".
  - The entry screen plays the petals and shows a celebration card with Share a win.
  - Everything new is behind `planning_workspace_r5`.

**Tech Stack:** Flutter 3.29 / Dart 3.7, Riverpod 2.6, Supabase (Postgres plpgsql), fl_chart 0.68 (existing).

**Spec:** `docs/superpowers/specs/2026-12-04-planning-workspace-upgrade-design.md` (Round 5, Anti-goals, Constraints, "Calls made after the builder check" — Call 1 keeps the weekly goal nudge, Call 3 keeps ticks out of the activity push). Standing brief: `.superpowers/sdd/rounds-2-7-brief.md`.

## Global Constraints

- Work on `main` in the owner's working tree, on top of uncommitted Rounds 1–4. **No git commit/push/stash/reset/checkout**. Every "Commit" step means: leave it uncommitted and list the files. Ledger: `.superpowers/sdd/2026-12-05-planning-workspace-round5/progress.md`.
- Never `dart format` a pre-existing file. New files may be formatted.
- Migration timestamps are `20261209100000`+. Each migration has a `…10` `_grants` sibling:
  - REVOKE from PUBLIC and anon.
  - GRANT EXECUTE to authenticated only on client RPCs.
  - Helpers and trigger functions also REVOKE from authenticated.
  - New tables: RLS on, no client grants (read only through SECURITY DEFINER RPCs).
- **Re-create every function from its LIVE definition** (`SELECT pg_get_functiondef('public.<name>'::regproc)` on attune_spec3a, dumped to `/private/tmp/claude-501/r5-live-<name>.sql`) at build time. Never re-create from an older migration file or from this plan's description of the body. Round 4's review fix pass may still change functions, and a function this round re-creates twice (`planning_v2_block_object`, `planning_v2_maybe_celebrate`) is dumped again before its second change. The functions this round re-creates are:
  - `planning_v2_validate_block` (last R3 `20261207100000`);
  - `planning_v2_block_computed` (last R3 `20261207100100`);
  - `planning_v2_rich_item_fields` (`20261018200000`);
  - `save_planning_rich_item` (`20261018180000`);
  - `planning_v2_maybe_celebrate` (Spec 7 `20261018140100`);
  - `planning_enqueue_reminders` (R1 `20261205100700`);
  - `planning_activity_item_trg` (R2 `20261206100000`);
  - `planning_v2_item_limit` and `planning_limits`;
  - `planning_v2_block_object` (R3 `20261207100200`);
  - `planning_v2_entry_object` (`20261012200800`);
  - `export_bundle` (R2 `20261206100700`).
  Also read live, without changing them, and confirm the assumption next to each:
  - `planning_v2_copy_blocks` skips progress items (a copied goal starts fresh; check-ins and snapshots are not copied);
  - `planning_v2_instantiate_blocks` writes `target_minor` from a definition;
  - `planning_v2_ensure_starters` re-seeds an unedited template whose `seed_version` is lower;
  - `set_planning_block_item_checked`, `delete_planning_block_item`, `restore_planning_block_item`, `update_planning_block_target` and `update_planning_block` still call `planning_v2_maybe_celebrate` (they are **not** re-created: snapshots come from triggers);
  - `update_planning_block` validates the payload through `planning_v2_validate_block`.
  If any assumption no longer holds, stop, write a `Ruling:` line and adapt.
- Re-read the Dart files at build time too. Round 4's fix pass may edit `planning_providers.dart`, `planning_models.dart`, `planning_entry_screen.dart` and `test/features/planning/support/planning_test_app.dart`.
- SQL runs only on local `attune_spec3a` (`psql -d attune_spec3a`).
  - Contracts: `supabase/tests/planning_*contracts.sql`, in the style of `planning_take_turns_contracts.sql` (`BEGIN … ROLLBACK`, `SET LOCAL TIME ZONE 'UTC'`, users in `Africa/Accra`).
  - Fixtures: `supabase/tests/support/planning_r1_fixtures.sql`.
  - Runner: `bash .superpowers/sdd/2026-12-04-planning-workspace-round1/contracts.sh`.
- Pre-launch: RPCs and payloads may change shape, and existing dev data migrates without loss:
  - existing contributions keep counting;
  - Diet's "Cook at home" blocks become habits with their marks kept;
  - existing goals get a chart backfilled from their items;
  - goals already celebrated are not celebrated again.
- Flag `planning_workspace_r5`: seeded `enabled = true` (`ON CONFLICT (key) DO UPDATE SET enabled = true`, as R4), read like `planning_workspace_flag.dart`. **With the flag off, the client looks exactly as after Round 4:**
  - the old add-block kind sheet (no habit option);
  - no Change kind or Weekly check-in in the block menu;
  - no who-and-when line, chart, check-in card, story or celebration card.
  - A habit block (Diet after the migration) renders as today's numeric view: "3 of 5" for this week, and Add to it. The server takes an amount of 1 and refuses others with the existing error.
  - The server changes run either way (additive, or data migrated). The chat "🎉 Goal reached" notice is unchanged.
- **No scorecards (permanent constraint 1):**
  - Contributions show who and when, one row each. Nothing anywhere sums, counts or compares per person: no "Kofi added 3", no split of the total by person, no per-person colours in a chart.
  - Snapshots store no user. The history RPC returns no user. The week row shows filled days without names.
  - The check-in story shows entries only, never how many each person wrote or a "waiting for Ama".
- **No guilt:**
  - No streaks: no "n weeks in a row" or "weeks hit", and no count of check-ins.
  - No "you missed": an empty week is an empty bar, in the same colour family, with no label. No red, no "behind" on a habit.
  - Habits get no weekly nudge, and a habit has no pace line.
  - The check-in prompt shows only to the person who hasn't written one this week, can be put off for the week, and is never pushed.
- **No noise:** marks, contributions, check-ins and celebrations send no push and record no activity event. Nothing new goes on the notification queue.
- Copy rules:
  - The partner by first name (`planningFirstName`).
  - The couple by `coupleLabel(coupleNameProvider)` (placeholder "Couples"), never "both of you".
  - Dates via `MyDateFormat`, joined with `MyDateFormat.join`.
  - The progress block, sheets and celebration card stay inline English, as `progress_block_view.dart` is today.
- UI rules:
  - `GlassMenuButton`/`GlassMenuItem` (block menu), `GlassSelect`, `AppTextFormField` (dictation on the check-in line), `AppButton`, `BottomSheetHeader`, `pickPlanningLink` for the kind choice, `InfoRowWidget`. No `ListTile` in a new sheet.
  - `AnimatedKeyedColumn` for the contributions and the story.
  - Outside tap unfocuses (`excludeFromSemantics`).
  - 200% text, RTL, reduce motion. A chart's plot stays left-to-right in RTL (time runs left to right); its labels follow the locale.
- Don't touch Games, Opinions, Profile, `auth_exports.dart` or `app_router.dart`. Don't update the 3 healing goldens.
- Checklist v3.1 evidence for Task 1 (the week window), Task 2 (one mark a day, the day window), Task 4 (snapshot dedupe, backfill, downsampling) and Task 7 (`goal_history.dart` week buckets), recorded in the ledger.

## Review Focus

1. **The week boundary.** Kofi (Accra) marks "Cook at home" at Sunday 23:30 local. It counts for Sunday, in the week that's ending. At Monday 00:10 his `current` is 0 and Sunday is in last week's bar. Ama, in a time zone 3 hours ahead, already sees Monday's empty week at Kofi's Sunday 22:00. Each person's week is their own local week; a mark's day never moves. Pinned in Task 1 (`habit_week_is_viewer_local`, `monday_starts_fresh`) and Task 7 (`week buckets at the boundary`).
2. **One mark a day.** Both partners tap "Did it today" at once → one mark. The second gets `invalid_input {"field":"day","reason":"taken"}`, and the app says "Already counted today", with who and when. A day older than 6 days, or tomorrow, is refused. Deleting a mark frees its day. Pinned in Task 2 (`one_mark_per_day`, `day_window`, `deleted_mark_frees_the_day`) and Task 10.
3. **No scorecard anywhere.** No per-person number in the item object, block computed, history RPC, story or screens. Pinned in Task 4 (`history_has_no_user`), Task 5 (`story_has_no_counts`), Task 10 (`no per-person total`) and Task 12 (`story shows no counts`).
4. **Celebrated once, for each of you.** Reaching a goal gives the actor the petals and the card right after the save. The partner gets them on their next open or live refetch, once. Already-celebrated goals (backfill) don't celebrate again. On the quiet path there is nothing later. A habit never celebrates. Pinned in Task 6 (`seen_per_person`, `backfill_marks_old_goals_seen`, `quiet_marks_both_seen`, `habit_never_celebrates`) and Task 13.
5. **Diet without loss.** Every existing "Cook at home" contribution still counts, in the week it was made. The template re-seeds only where unedited. Renamed blocks are untouched. Pinned in Task 3.
6. **Charts are readable by everyone.** Each chart has a semantics summary (first and last point, or this week and the weeks shown). They appear at once with reduce motion, have no overflow at 200%, and keep a sensible layout in RTL. Pinned in Task 8 and Task 11.

---

## Wave A — Server (Tasks 1–6)

### Task 1: The habit kind, the check-in switch and the progress guard

**Files:**
- Create: `supabase/migrations/20261209100000_planning_goal_kinds.sql`, `supabase/migrations/20261209100010_planning_goal_kinds_grants.sql`
- Create: `supabase/tests/planning_goal_kinds_contracts.sql`

**Interfaces:**
- Produces: the column `planning_block_items.counts_for date` (nullable; only habit marks set it). Also the partial unique index `planning_block_items_habit_day_key ON (block_id, counts_for) WHERE deleted_at IS NULL AND counts_for IS NOT NULL`.
- Produces: `planning_v2_validate_block`, re-created live. Its progress branch:
  - `mode IN ('numeric','checklist','habit')`;
  - the allowed keys gain `'checkin'`, and `checkin`, when present, must be a JSON boolean;
  - `unit` keeps its rule (`count`/`money`, default count). It is ignored for `habit` and `checklist`.
  - All other block types are unchanged.
- Produces: helper `planning_v2_habit_day(p_item planning_block_items) RETURNS date`: `coalesce(counts_for, (created_at AT TIME ZONE coalesce(notification_recipient_tz(created_by), 'UTC'))::date)`. It is IMMUTABLE-free (STABLE) and is used by Tasks 1, 4 and 6.
- Produces: helper `planning_v2_week_start(p_day date) RETURNS date` = `p_day - (extract(isodow FROM p_day)::int - 1)` (Monday).
- Produces: helper `planning_v2_habit_week(p_block planning_blocks, p_today date) RETURNS jsonb` (STABLE). With `ws := planning_v2_week_start(p_today)` it returns
  `{'mode':'habit', 'current': sum(coalesce(amount_minor,1)) of live items whose habit_day is in [ws, ws+6], 'per_week': target_minor, 'week_start': ws, 'marked_days': sorted distinct habit_days in that window}`.
  The explicit `p_today` is the test seam.
- Produces: `planning_v2_block_computed`, re-created live. The progress `CASE` gains, before the numeric `ELSE`:
  - `WHEN p_block.payload ->> 'mode' = 'habit' THEN planning_v2_habit_week(p_block, planning_v2_local_today(auth.uid()))` (UTC when there is no caller).
  - It gives no pace keys (a habit has no pace).
  - The numeric and checklist branches are unchanged.
- Produces: trigger function `planning_v2_progress_guard()`, as `BEFORE INSERT OR UPDATE OF payload, target_minor ON planning_blocks FOR EACH ROW WHEN (NEW.block_type = 'progress')`:
  - mode `habit` and `target_minor IS NOT NULL AND target_minor NOT BETWEEN 1 AND 7` → `planning_v2_fail('invalid_input','{"field":"target_minor"}')`;
  - on UPDATE with live items in the block: refused with `invalid_input {"field":"mode"}` when either
    - the unit changes for a numeric block (`coalesce(OLD.payload->>'unit','count') <> coalesce(NEW.payload->>'unit','count')` while both are numeric), or
    - the block moves between numeric-money and habit (either way).
    Allowed with items: count ↔ habit, anything ↔ checklist (a checklist-mode block ignores its own items and keeps them).
  - Template blocks get no special case.
- Produces: the feature flag row `planning_workspace_r5`, enabled.
- Grants sibling: restate `planning_v2_validate_block` and `planning_v2_block_computed` exactly as live (check `has_function_privilege` for authenticated before writing). The new helpers (`planning_v2_habit_day`, `planning_v2_week_start`, `planning_v2_habit_week`) and the trigger function are REVOKEd from PUBLIC, anon and authenticated.

- [ ] **Step 1: Write the failing contract test.** Cases:
  - Add a progress block `{"mode":"habit","title":"Cook at home"}` → saved. `{"mode":"habit","checkin":true}` → saved. `{"checkin":"yes"}` → `invalid_input` (`progress`). `{"mode":"weekly"}` → `invalid_input`.
  - `update_planning_block_target` on a habit with 0 or 8 → `invalid_input {"field":"target_minor"}`. With 5 → saved.
  - `habit_week_is_viewer_local`: insert marks directly (`counts_for` Sun 2026-12-06 and Mon 2026-12-07).
    - `planning_v2_habit_week(b, '2026-12-06')` (Kofi's Sunday) → `week_start 2026-11-30`, counts Sunday.
    - `planning_v2_habit_week(b, '2026-12-07')` (Ama's Monday, 3 hours ahead) → `week_start 2026-12-07`, counts Monday only.
    - Through the real path: with the caller set to A (`request.jwt.claims`, as the fixtures do), `planning_v2_block_computed(b)->>'week_start'` equals `planning_v2_week_start(planning_v2_local_today(A))`.
  - `monday_starts_fresh`: marks on Mon–Sun of one week; on the next Monday `current = 0` and `marked_days = []`.
  - A mark with NULL `counts_for` (an old contribution) counts on its creator's local `created_at` day.
  - `amount_minor = 3` on an old item counts 3 (no loss).
  - The guard: a money progress block with one contribution → changing it to habit, or the unit to count → `invalid_input {"field":"mode"}`. A count block with contributions → habit is allowed, and back again. Numeric → checklist with items is allowed, and the items are kept.
  - The numeric and checklist computed objects equal their pre-migration output for a fixture goal (capture before applying, inside the test, via a saved copy in a temp table at the top).
  - The flag row exists and is enabled. Grants: anon has no EXECUTE on the helpers, and authenticated has none on the helpers or the trigger function.
  - `planning_goals_contracts.sql`, `planning_goal_pace_contracts.sql`, `planning_rich_blocks_contracts.sql`, `planning_groceries_contracts.sql` and `planning_wishlist_schema_contracts.sql` stay green.
- [ ] **Step 2: Run** `psql -d attune_spec3a -v ON_ERROR_STOP=1 -f supabase/tests/planning_goal_kinds_contracts.sql`. Expected: FAIL (`habit` refused).
- [ ] **Step 3: Dump the live definitions, write the migration and grants, apply both.**
- [ ] **Step 4: Run the test and the runner.** Expected: all PASS. Record the Checklist v3.1 evidence (the week window table: instant, tz, `week_start`, counted days).
- [ ] **Step 5:** Leave uncommitted; list the files.

### Task 2: Habit marks; contributions stay out of pushes and nudges; room for a long habit

**Files:**
- Create: `supabase/migrations/20261209100100_planning_habit_marks.sql`, `supabase/migrations/20261209100110_planning_habit_marks_grants.sql`
- Create: `supabase/tests/planning_habit_marks_contracts.sql`

**Interfaces:**
- Consumes: Task 1.
- Produces: `planning_v2_rich_item_fields`, re-created live. The progress branch:
  - `mode = 'numeric'`: unchanged.
  - `mode = 'habit'`: keys within `['day','label','amount_minor']`.
    - `amount_minor`, if present, must be exactly 1 (this keeps a flag-off client's "Add to it" with 1 working).
    - `label` ≤ 120 chars.
    - `day`, if present, must be a `YYYY-MM-DD` string that parses.
    - `v_day := coalesce(day, planning_v2_local_today(auth.uid()))`. It must be `BETWEEN local_today - 6 AND local_today`, else `invalid_input {"field":"day"}`.
    - Returns `{'amount_minor':1, 'text': label-or-null, 'counts_for': v_day}`.
  - Any other mode: `invalid_input {"field":"mode"}`, as today.
- Produces: `save_planning_rich_item`, re-created live:
  - Insert path: writes `counts_for` from `v_cols`. Before the insert, when `v_cols ? 'counts_for'` and a live item in the block already has that `counts_for`, it fails with `invalid_input {"field":"day","reason":"taken","by":<created_by>,"at":<created_at>}`. The block lock (`planning_v2_lock_block`) serialises two taps; the unique index is the backstop.
  - Update path on a habit mark: `counts_for` changes only when sent, with the same taken check (excluding `p_id`).
  - Everything else is unchanged (expense audit, `maybe_celebrate`, touch, signal).
- Produces: `planning_v2_maybe_celebrate`, re-created live. The `EXISTS` check skips habit blocks (`AND coalesce(b.payload->>'mode','numeric') <> 'habit'`), so a habit never "reaches".
- Produces: `planning_enqueue_reminders`, re-created live. In the `goal` CTE, the progress-block join gains `AND coalesce(b.payload ->> 'mode','numeric') <> 'habit'`. The goal's first **non-habit** bar is used, and a goal with only a habit gets no nudge. Nothing else in the job changes.
- Produces: `planning_activity_item_trg`, re-created live. After resolving `v_entry`, it returns early when the item's block is a progress block (`b.block_type = 'progress'` in the same SELECT). Contributions and marks are like ticks: no activity event (Call 3).
- Produces: `planning_v2_item_limit`, re-created: `'progress'` → `5000, 'contributions'`. `planning_limits()` gains `"contributions":5000`.
- Produces: `planning_v2_block_object`, re-created live. For progress blocks, `items` holds only the newest 60 live items by `created_at` (then shown in `sort_key, id` order), and `'items_more'` is `true` when there are more. Other block types are unchanged.
- Grants sibling: restate each re-created function exactly as live. `planning_activity_item_trg` stays a trigger function with no client EXECUTE.

- [ ] **Step 1: Failing test.** Cases (A = Kofi, B = Ama, `Africa/Accra`):
  - A marks a habit with `{}` → one item, `counts_for = A's local today`, `amount_minor = 1`, `created_by = A`.
  - `one_mark_per_day`: B marks the same day → `invalid_input` with `reason = taken` and `by = A`. B marks `day = today - 1` → saved.
  - `day_window`: `day = today + 1` and `day = today - 7` → `invalid_input {"field":"day"}`. `day = "2026-02-30"` → `invalid_input`.
  - `deleted_mark_frees_the_day`: A deletes his mark (`delete_planning_block_item`), then B marks today → saved.
  - `amount_minor: 2` on a habit → `invalid_input`. `amount_minor: 1` → saved.
  - A numeric contribution is unchanged (amount 50 saves; `counts_for` NULL).
  - `habit_never_celebrates`: a habit in a Goals plan with target 1, marked → `celebrated_at` stays NULL and no chat notice. A numeric goal reaching its target still celebrates.
  - Nudge: a Goals plan whose only progress block is a habit with a Target date in the past week → no `planning_goal:%` notification for an opted-in member. A plan with a habit first and a behind-pace numeric bar second → the nudge still fires, for the numeric bar.
  - Activity: a contribution and a mark by A record no `planning_activity_events` row. A checklist item added in the same plan still does.
  - Limits: the 501st contribution saves. `planning_limits() ->> 'contributions' = '5000'`.
  - Block object: 65 contributions → 60 items, `items_more = true`, and they are the 60 newest. With 3 → 3 items and `items_more = false`.
  - `planning_rich_blocks_contracts.sql`, `planning_goals_contracts.sql`, `planning_reminders_v2_contracts.sql`, `planning_reminders_job_contracts.sql`, `planning_activity_push_contracts.sql`, `planning_wishes_rpc_contracts.sql` and `planning_shop_trips_contracts.sql` stay green.
- [ ] **Step 2: Run it.** Expected: FAIL (`day` is an unknown key).
- [ ] **Step 3: Dump the live definitions, write the migration and grants, apply.**
- [ ] **Step 4: Run it and the runner.** Expected: PASS. Record the Checklist v3.1 evidence (the day window and taken-day table).
- [ ] **Step 5:** Leave uncommitted.

### Task 3: Diet's "Cook at home" becomes a 5-a-week habit

**Files:**
- Create: `supabase/migrations/20261209100200_planning_diet_habit.sql`, `supabase/migrations/20261209100210_planning_diet_habit_grants.sql` (no function changes; the sibling only records that, as R1's data-only migrations did)
- Create: `supabase/tests/planning_diet_habit_contracts.sql`

**Interfaces:**
- Consumes: Tasks 1–2.
- Produces: `planning_starter_templates` row `diet`:
  - `version = 2`;
  - its progress definition becomes `{"type":"progress","payload":{"title":"Cook at home","mode":"habit"},"target_minor":5}`;
  - the other blocks are unchanged (read the live `blocks` and replace only that element by position/type, don't retype the array).
  Unedited Diet templates then re-seed on the next home read (`planning_v2_ensure_starters`, unchanged).
- Produces a data migration, run once. For every live progress block with `payload->>'mode' = 'numeric'`, `coalesce(payload->>'unit','count') = 'count'` and `payload->>'title' = 'Cook at home'`, in an entry whose category has `seed_key = 'diet'` or `gallery_key = 'diet'` (template or not):
  - `payload := (payload - 'unit') || '{"mode":"habit"}'`, and `version + 1`;
  - `target_minor := least(greatest(coalesce(target_minor,5),1),7)`;
  - the items are untouched (`counts_for` stays NULL; they count on their creator's local day, Task 1).
  It runs with `planning.skip_activity = 'on'`, the guard satisfied (count → habit is allowed), and `RAISE NOTICE` the number of blocks moved.
- Renamed or money blocks are left alone. The couple can change kind themselves (Task 9).
- The Goals starter is **not** changed: its default stays "finish steps". The kind picker covers the other two.

- [ ] **Step 1: Failing test.**
  - The diet starter is version 2, its progress block is a habit with target 5, and its other blocks equal the pre-migration ones.
  - A fixture couple with a Diet plan (made from the v1 template before the migration: build it inside the test by instantiating the old definition) and 4 old contributions (one with amount 2) this week. After running the migration body (wrap the data step in a helper `pg_temp`-free function `planning_v2_move_cook_at_home()` RETURNS int, kept REVOKEd, so the test can call it): mode habit, `current = 5`, `per_week = 5`, and the items count is unchanged.
  - A renamed block ("Cook more") and a money block are unchanged.
  - Running it twice moves nothing the second time (returns 0).
  - An unedited Diet template re-seeds to the habit on `planning_v2_ensure_starters`. An edited one (`seed_version` NULL) is migrated by the data step, not re-seeded.
  - `planning_personalised_starters_contracts.sql` and `planning_setup_contracts.sql` stay green. If one pins diet's version 1, update the expectation with a `Ruling:` line.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Write the migration, apply.**
- [ ] **Step 4: Run it and the runner.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 4: Progress snapshots and the history read

**Files:**
- Create: `supabase/migrations/20261209100300_planning_progress_history.sql`, `supabase/migrations/20261209100310_planning_progress_history_grants.sql`
- Create: `supabase/tests/planning_progress_history_contracts.sql`

**Interfaces:**
- Consumes: Tasks 1–3.
- Produces: table `planning_progress_snapshots`:
  - columns: `id bigint generated always as identity PRIMARY KEY`, `relationship_id uuid NOT NULL REFERENCES relationships ON DELETE CASCADE`, `block_id uuid NOT NULL REFERENCES planning_blocks ON DELETE CASCADE`, `taken_at timestamptz NOT NULL DEFAULT clock_timestamp()`, `value bigint NOT NULL`, `total bigint` (target, or checklist total; NULL when no target);
  - index `(block_id, taken_at)`; RLS on, no policies, no grants;
  - **no user column**.
- Produces: helper `planning_v2_snapshot_progress(p_block_id uuid)`:
  - for a live, non-template progress block that is numeric or checklist, it reads `planning_v2_block_computed`;
  - `value` = `current` (numeric) or `done` (checklist); `total` = `target_minor` (numeric) or `total` (checklist);
  - it inserts only when `(value,total)` differs from the block's latest snapshot;
  - habit blocks are skipped (their weeks come from the marks).
- Produces: trigger function `planning_v2_progress_snapshot_item_trg()`, `AFTER INSERT OR UPDATE OF amount_minor, deleted_at, checked_at ON planning_block_items FOR EACH ROW`. It snapshots:
  - the item's own block when it is a progress block;
  - every live progress block in the same entry whose `planning_v2_progress_checklist(b) = NEW.block_id`.
  The first lookup is cheap: it returns at once when the item's block is neither a progress block nor a checklist in an entry that has a progress block.
- Produces: trigger function `planning_v2_progress_snapshot_block_trg()`, `AFTER UPDATE OF target_minor, payload ON planning_blocks FOR EACH ROW WHEN (NEW.block_type = 'progress')` → snapshot that block.
- Produces: a backfill, run once in the migration. For each live non-template numeric progress block, one snapshot per live contribution in `created_at` order, holding the running sum and the current `target_minor`. For each checklist-mode block, one per currently checked item of its tracked list in `checked_at` order, holding the running count and the current total. Then one final "now" snapshot through the helper, which dedupes. `taken_at` is the item's own time.
- Produces: RPC `get_planning_progress_history(p_block_id uuid) RETURNS jsonb`:
  - checks: the block is live, `block_type = 'progress'`, and `planning_v2_actor(rel)` passes; else `not_found` / the actor error;
  - numeric/checklist: `{'mode':…, 'started_on': entry created_at date, 'points':[{'at','value','total'}]}`. Above 120 snapshots, keep the latest per UTC day, then the last 120;
  - habit: `{'mode':'habit', 'per_week': target_minor, 'weeks':[{'week_start','count'}]}`. These are the last 12 weeks ending with the reader's current week (`planning_v2_local_today(auth.uid())`), zeros included, summed from live marks by `planning_v2_habit_day`;
  - no user ids anywhere in the result.
- Grants sibling: the RPC to authenticated; the helper and the trigger functions REVOKEd from authenticated.

- [ ] **Step 1: Failing test.**
  - Three contributions (10, 20, 5) → 3 snapshots with values 10, 30, 35 and total = target. Setting the target adds a snapshot with the same value and the new total. Deleting the 20 → value 15. Restoring it → 35.
  - A checklist goal: ticking 2 of 4 steps → values 1, 2 with total 4. Adding a step → total 5, value 2. Unticking → 1.
  - Dedupe: an item edit that changes no amount (text only) adds no snapshot.
  - A checklist item in a plan with **no** progress block adds no snapshot (and the trigger exits early: assert the count stays 0).
  - A habit mark adds no snapshot. The history `weeks` has 12 entries, the last one is this week with the right count, and an empty week has `count 0`.
  - Backfill: a goal created before the migration (fixtures insert items with backdated `created_at`, then the test calls the backfill helper `planning_v2_backfill_progress_snapshots()`, kept REVOKEd) → points in time order, with the running sum.
  - Downsampling: 300 snapshots over 200 days → ≤ 120 points, the last one is the latest.
  - `history_has_no_user`: the result JSON has no key named `by`, `user_id`, `created_by` or `done_by` at any depth (a recursive `jsonb_path_query` check), and the snapshot table has no uuid column besides `relationship_id` and `block_id`.
  - Access: an outsider → the actor error. anon has no EXECUTE.
  - `planning_v2_block_item_contracts.sql`, `planning_item_repeat_contracts.sql`, `planning_take_turns_tick_contracts.sql` and `planning_partner_ticks_contracts.sql` stay green (the item trigger must not change their results).
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Write the migration and grants, apply.**
- [ ] **Step 4: Run it and the runner.** Expected: PASS. Record the Checklist v3.1 evidence (dedupe, backfill and downsampling inputs and outputs).
- [ ] **Step 5:** Leave uncommitted.

### Task 5: The weekly check-in and the goal's story

**Files:**
- Create: `supabase/migrations/20261209100400_planning_goal_checkins.sql`, `supabase/migrations/20261209100410_planning_goal_checkins_grants.sql`
- Create: `supabase/tests/planning_goal_checkins_contracts.sql`

**Interfaces:**
- Consumes: Tasks 1–2.
- Produces: table `planning_goal_checkins`:
  - columns: `id uuid PK DEFAULT gen_random_uuid()`, `relationship_id uuid NOT NULL REFERENCES relationships ON DELETE CASCADE`, `block_id uuid NOT NULL REFERENCES planning_blocks ON DELETE CASCADE`, `user_id uuid NOT NULL REFERENCES auth.users ON DELETE CASCADE`, `week_start date NOT NULL`, `line text NOT NULL CHECK (char_length(line) BETWEEN 1 AND 140)`, `feeling text NOT NULL CHECK (feeling IN ('great','good','okay','hard'))`, `created_at`, `updated_at`;
  - `UNIQUE (block_id, user_id, week_start)`; RLS on, no grants.
- Produces: RPC `save_planning_goal_checkin(p_block_id uuid, p_line text, p_feeling text) RETURNS jsonb`:
  - checks: the actor is a member; the block is live, progress, non-template, with `payload->>'checkin' = 'true'` (else `invalid_input {"field":"checkin"}`);
  - the line is trimmed, 1–140 chars, with no newline (`invalid_input {"field":"line"}`); the feeling is in the set (`invalid_input {"field":"feeling"}`);
  - it upserts for `week_start = planning_v2_week_start(planning_v2_local_today(actor))`, so editing within the week replaces the line;
  - it bumps the signal and returns the check-in object `{id, user_id, week_start, line, feeling, created_at, updated_at}`;
  - no push, no activity, no touch of `last_activity_at` (a check-in isn't a plan edit).
- Produces: RPC `delete_planning_goal_checkin(p_id uuid) RETURNS void`. Own rows only (`not_found` otherwise); it bumps the signal.
- Produces: `planning_v2_block_object`, re-created live **after Task 2's version** (dump it again). For progress blocks it adds:
  - `'checkins'`: the newest 52 by `week_start DESC, created_at DESC`, both people's;
  - `'checkin_mine_this_week'`: the reader's id for the current local week, or null.
- Produces: `export_bundle`, re-created live. Beside `planning_gifts` (R2), it adds `'planning_checkins'`: the requester's own check-ins `{plan title, goal title, week_start, line, feeling}`. The partner's are not included.
- Grants sibling: both RPCs to authenticated; restate `planning_v2_block_object` and `export_bundle` as live.

- [ ] **Step 1: Failing test.**
  - Check-in off (no `checkin` in the payload) → `invalid_input {"field":"checkin"}`.
  - On: A saves "Cooked 3 times, felt good" / `good` → one row. Saving again in the same week → still one row, updated. B saves her own → two rows.
  - Line with a newline, 141 chars or blank → `invalid_input`. A feeling `meh` → `invalid_input`.
  - Next week (move `week_start` back 7 days on A's row) → A's `checkin_mine_this_week` is null, and a new save makes a second row.
  - B can't delete A's row (`not_found`). A deletes his own.
  - `story_has_no_counts`: the block object's progress keys are exactly the expected set: no `checkin_count`, no streak, and no per-person keys.
  - Off again after saving: the story is still returned, and saving is refused.
  - A template's block → refused. An outsider → the actor error. No `planning_activity_events` and no `scheduled_notifications` rows appear.
  - `export_bundle` for A has A's check-ins only.
  - The deleted block cascades its check-ins away.
  - `planning_wish_final_contracts.sql` (export) and `planning_wishes_rpc_contracts.sql` stay green.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Dump the live definitions, write the migration and grants, apply.**
- [ ] **Step 4: Run it and the runner.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 6: Celebrated once for each of you

**Files:**
- Create: `supabase/migrations/20261209100500_planning_goal_celebration.sql`, `supabase/migrations/20261209100510_planning_goal_celebration_grants.sql`
- Create: `supabase/tests/planning_goal_celebration_contracts.sql`

**Interfaces:**
- Consumes: Task 2 (`maybe_celebrate` with the habit skip).
- Produces: table `planning_goal_celebration_seen (entry_id uuid REFERENCES planning_entries ON DELETE CASCADE, user_id uuid REFERENCES auth.users ON DELETE CASCADE, seen_at timestamptz NOT NULL DEFAULT clock_timestamp(), PRIMARY KEY (entry_id, user_id))`. RLS on, no grants.
- Produces: a backfill. For every entry with `celebrated_at IS NOT NULL`, a seen row for each current member (no retroactive petals).
- Produces: `planning_v2_maybe_celebrate`, re-created live (dumped after Task 2). The quiet path also inserts seen rows for both members (`ON CONFLICT DO NOTHING`): no notice now and none later. The normal path is unchanged; the chat notice stays.
- Produces: `planning_v2_entry_object`, re-created live, gaining `'celebrated_at', e.celebrated_at` and `'celebration_seen', EXISTS (seen row for auth.uid())`.
- Produces: RPC `mark_planning_goal_celebration_seen(p_entry_id uuid) RETURNS void`. It requires membership (`planning_v2_actor`) and inserts with `ON CONFLICT DO NOTHING`. It works only when `celebrated_at` is set (else a no-op), and doesn't touch or signal.
- Grants sibling: the RPC to authenticated; restate both re-created functions as live.

- [ ] **Step 1: Failing test.**
  - `seen_per_person`: A's contribution reaches a Goals target → `celebrated_at` set; the entry object for A and for B has `celebration_seen = false`. A marks seen → A true, B false. B marks → both true. Marking twice is harmless.
  - `backfill_marks_old_goals_seen`: an entry celebrated before the migration (fixture sets `celebrated_at` and runs the backfill helper `planning_v2_backfill_celebration_seen()`, REVOKEd) → both true.
  - `quiet_marks_both_seen`: with B quiet (`user_is_quiet`; copy the setup from `planning_goals_contracts.sql` or the Spec 7 quiet tests) → `celebrated_at` set, no chat notice, both seen true.
  - `habit_never_celebrates` (again, at the entry level): `celebrated_at` NULL and `celebration_seen` false.
  - Marking an uncelebrated entry → no row. An outsider → the actor error.
  - `planning_goals_contracts.sql`, `planning_v2_entry_contracts.sql` and `planning_recent_contracts.sql` stay green (the entry object gained keys only).
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Dump the live definitions, write the migration and grants, apply.**
- [ ] **Step 4: Run it and the runner.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

## Wave B — Client (Tasks 7–13)

### Task 7: Flag, models, repository, fake gateway, history maths

**Files:**
- Modify: `lib/features/planning/presentation/planning_workspace_flag.dart` (R5 providers, same shape as R4)
- Modify: `lib/features/planning/data/planning_models.dart` (`PlanningProgress`, `PlanningBlock.progress`, `PlanningEntry`, new `PlanningGoalCheckin`)
- Modify: `lib/features/planning/data/planning_repository.dart`
- Modify: `lib/features/planning/presentation/planning_providers.dart` (controller methods, `planningProgressHistoryProvider`)
- Create: `lib/features/planning/domain/goal_history.dart`
- Modify: `test/features/planning/support/planning_test_app.dart` (`workspaceR5`, default true, in both helpers) and the fake gateway in `test/features/planning/support/` (handlers for the new RPCs)
- Test: `test/features/planning/planning_goal_kinds_model_test.dart`, `test/features/planning/planning_goal_history_test.dart`

**Interfaces:**
- Produces: `kPlanningWorkspaceR5Flag = 'planning_workspace_r5'`, `planningWorkspaceR5Provider` (FutureProvider<bool>) and `planningWorkspaceR5OnProvider` (Provider<bool>).
- Produces on `PlanningProgress`:
  - `bool get isHabit => mode == 'habit'`;
  - `isMoney` stays `!isChecklist && !isHabit && unit == 'money'`;
  - `int? perWeek` (from `computed.per_week`), `DateTime? weekStart`, `List<DateTime> markedDays`;
  - `bool checkinOn` (`payload.checkin == true`), `List<PlanningGoalCheckin> checkins`, `String? myCheckinThisWeek`, `bool itemsMore`;
  - `fraction`: for a habit, `current / perWeek` clamped;
  - `isComplete`: false for a habit, always. `bool get weekDone => isHabit && (perWeek ?? 0) > 0 && current >= perWeek!`.
- Produces: `PlanningGoalCheckin {id, userId, weekStart, line, feeling (enum PlanningFeeling {great, good, okay, hard}), createdAt, updatedAt}`, with `fromJson`.
- Produces on `PlanningEntry`: `DateTime? celebratedAt`, `bool celebrationSeen` (default true when absent, so an older read never celebrates).
- Produces on the repository and the entry controller:
  - `markHabit(blockId, {DateTime? day, String? label})`. It goes through `saveRichItem` with `{'day': yyyy-mm-dd?}` and maps `invalid_input` with `reason: taken` to `PlanningHabitDayTaken(by, at)` in `planning_error.dart`.
  - `saveGoalCheckin(blockId, line, feeling)` and `deleteGoalCheckin(id)`, both followed by the entry refetch.
  - `fetchProgressHistory(blockId) → PlanningProgressHistory`.
  - `markCelebrationSeen(entryId)`.
- Produces: `planningProgressHistoryProvider` (`FutureProvider.autoDispose.family<PlanningProgressHistory, ({String blockId, String stamp})>`). `stamp` = the block's `version` plus its computed `current/done/total`, so the chart re-reads when the goal moves.
- Produces in `goal_history.dart` (pure):
  - `PlanningProgressHistory` (`points: List<({DateTime at, int value, int? total})>`, `weeks: List<({DateTime weekStart, int count})>`, `perWeek`, `startedOn`) and its `fromJson`;
  - `DateTime planningWeekStart(DateTime day)` (Monday, date only);
  - `List<DateTime> planningWeekDays(DateTime weekStart)` (7 days);
  - `List<({DateTime at, double y})> planningChartSeries(PlanningProgressHistory h)`, which prepends `(startedOn, 0)` when the first point is later and appends "now" with the last value;
  - `String planningHistorySummary(...)` for semantics. It is the couple's numbers only, e.g. "From 0 on 1 Dec to 35 on 5 Dec, target 100", or "This week 3 of 5; 12 weeks shown".

- [ ] **Step 1: Failing tests.**
  - `PlanningBlock.fromJson` with a habit computed → `isHabit`, `perWeek 5`, `weekStart`, `markedDays`, `isComplete false`, `weekDone` when `current ≥ 5`.
  - A money block is still `isMoney`, and a habit with `unit: money` left in the payload is not.
  - Check-ins and `checkin_mine_this_week` parse. `items_more` parses.
  - `PlanningEntry` parses `celebrated_at`/`celebration_seen`. Absent → seen.
  - `goal_history`:
    - `week buckets at the boundary`: Sunday 23:59 → that week's Monday; Monday 00:00 → itself;
    - the series prepends the start and appends now;
    - the summary for a numeric goal, a checklist goal and a habit;
    - the summary has no person's name.
  - Repository: `markHabit` sends `p_fields {'day': '2026-12-04'}` when given a day, `{}` when not. A `taken` error maps to `PlanningHabitDayTaken` with by/at.
  - The R5 providers read the flag (override in `planningOverrides`).
- [ ] **Step 2: Run** `flutter test test/features/planning/planning_goal_kinds_model_test.dart test/features/planning/planning_goal_history_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.** Record the Checklist v3.1 evidence for the week buckets in the ledger.
- [ ] **Step 4: Run them and `flutter test test/features/planning`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 8: Shared charts: `AppLineChart` and `AppBarChart`

**Files:**
- Create: `lib/core/widgets/charts/app_line_chart.dart`, `lib/core/widgets/charts/app_bar_chart.dart`
- Test: `test/core/widgets/charts/app_line_chart_test.dart`, `test/core/widgets/charts/app_bar_chart_test.dart`

**Interfaces:**
- Search first (`grep -rn "LineChart\|BarChart" lib`): none exist outside Games today. `AppPieChart` is the model to follow for animation, reduce motion and semantics. If a line or bar chart has appeared since, extend it instead and write a `Ruling:` line.
- Produces: `AppLineChart({required List<({DateTime at, double y})> points, required String semanticLabel, double? target, String targetLabel = 'Target', required String Function(double) yLabel, required String Function(DateTime) xLabel, bool stepped = true, double height = 160})`:
  - built on fl_chart `LineChart`, with a stepped line (`isStepLineChart`) in `scheme.primary` and a light area fill;
  - an optional dashed horizontal target line in `scheme.outline` with `targetLabel` at its end;
  - first and last x labels only, and 3 y labels;
  - no touch tooltips (screen readers use the label);
  - it draws in once (the `AppPieChart` sweep pattern, `MotionTokens` duration). With reduce motion the line is there at once;
  - the plot is wrapped in `Directionality(textDirection: TextDirection.ltr)` (time runs left to right), and its labels use the ambient text scale;
  - `Semantics(label: semanticLabel, container: true, child: ExcludeSemantics(child: chart))`;
  - with fewer than 2 points it returns `SizedBox.shrink()`.
- Produces: `AppBarChart({required List<({String label, double value})> bars, required String semanticLabel, double? target, double height = 140})`:
  - bars in `scheme.primary`; a zero bar is a thin `scheme.surfaceContainerHighest` stub (an empty week, never red or "missed");
  - a dashed target line, labels every other bar when more than 8;
  - the same reduce-motion, LTR-plot and semantics rules.
- Both are generic (no Planning imports) and live beside `app_pie_chart.dart`.

- [ ] **Step 1: Failing widget tests.**
  - Line: 3 points → a `LineChart` with `isStepLineChart` true. A target draws the extra line. 1 point → nothing. The semantics label is exposed and the plot is excluded.
  - Bar: 12 bars with zeros; a zero bar uses the stub colour, not `error`.
  - Reduce motion (`MediaQuery(disableAnimations: true)`): after one pump, the final values are drawn (no pending animation; `tester.hasRunningAnimations` false).
  - RTL ambient: the plot's `Directionality` is LTR. At 200% text: no overflow in a 320-wide box.
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement** (format the two new files).
- [ ] **Step 4: Run them and `flutter test test/core`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 9: Choosing the kind: add-block picker, Change kind, times a week

**Files:**
- Modify: `lib/features/planning/presentation/screens/planning_entry_screen.dart` (`_askProgressKind`, the progress block's `GlassMenuButton` items)
- Modify: `lib/features/planning/presentation/widgets/progress_block_view.dart` (expose the target dialog for habits; `_AmountDialog` gains an optional `max`)
- Test: `test/features/planning/planning_goal_kind_picker_test.dart`

**Interfaces:**
- Consumes: Task 7.
- Produces: `_askProgressKind(context, {required bool r5})`:
  - R5 off: the current sheet, byte-for-byte.
  - R5 on: `pickPlanningLink` (the shared link picker) titled "What kind of goal?", with:
    - `money` "Reach an amount" / "Add money toward a target" (`Icons.savings_outlined`);
    - `count` "Reach a number" / "Workouts, books, anything you count" (`Icons.exposure_plus_1_rounded`);
    - `checklist` "Finish steps" / "Fills up as this plan's checklist is ticked" (`Icons.checklist_rounded`);
    - `habit` "Build a habit" / "A few times a week, fresh every Monday" (`Icons.repeat_rounded`).
  - It maps to the payloads `{'mode':'numeric','unit':'money'}`, `{…'count'}`, `{'mode':'checklist'}` and `{'mode':'habit'}`. A new habit then asks "Times a week" at once (the target dialog, count, 1–7, example 3) and sets it with `setTarget`.
- Produces: in the progress block's menu (R5 on), "Change kind" (`_BlockMenu.kind`). It opens the same picker with the current kind marked (`current:`).
  - Options the guard would refuse are left out while the block has contributions: with items, money offers only money and checklist; count offers count, habit and checklist; habit offers habit, count and checklist.
  - Choosing one calls `updateBlockPayload(block, {...payload, 'mode': …, 'unit'?: …})`, removing `unit` for habit/checklist. Choosing habit asks "Times a week" when `target_minor` is null or above 7.
  - `PlanningStaleVersion` shows the existing "Your partner just changed the progress. Showing theirs." snackbar. `invalid_input {"field":"mode"}` shows "That kind can't hold what's already added."
- Produces: the habit target is set from the block ("Times a week" button, Task 10) through `_AmountDialog(max: 7)`, which disables Save above 7.

- [ ] **Step 1: Failing widget tests** (`planningOverrides(..., workspaceR5: true)`):
  - Adding a Progress block shows the four options. Picking "Build a habit" then 5 → `add_planning_block` with `{'mode':'habit'}`, then `update_planning_block_target` with 5.
  - R5 off: the old three-option sheet (find its texts "Saving money", "Counting something", "Following a checklist").
  - Change kind on a count block with contributions → the options are count, habit and checklist (no money). Picking habit with target 12 asks Times a week, and 8 keeps Save disabled.
  - Change kind on a money block with contributions → no habit and no count.
  - A server `mode` refusal shows its snackbar.
  - `200% text, RTL: picker rows no overflow`.
  - The guard tests (no ListTile in new sheets) stay green.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it, `test/features/planning/planning_goal_view_test.dart`, `flutter test test/features/planning` and `test/architecture`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 10: The habit view and who-and-when on contributions

**Files:**
- Modify: `lib/features/planning/presentation/widgets/progress_block_view.dart`
- Modify: `lib/features/planning/presentation/screens/planning_entry_screen.dart` (pass `members` and `meId` to `ProgressBlockView`; `PlanningGoalPaceLine` returns nothing for a habit)
- Test: `test/features/planning/planning_habit_view_test.dart`, `test/features/planning/planning_contributions_who_when_test.dart`

**Interfaces:**
- Consumes: Tasks 7, 9.
- Produces: `ProgressBlockView(..., members, meId)`. With R5 on and `p.isHabit`:
  - The summary reads "{current} of {perWeek} this week" (`PlanningRollingCount`), with `PlanningProgressBar(segments: perWeek)`. When `weekDone`: "That's this week done" in `scheme.primary` (no 🎉, no petals: a habit is never finished).
  - The week row has 7 day dots, Mon→Sun (follows RTL), from `planningWeekDays(p.weekStart)`. A dot is filled when its day is in `markedDays`, has a weekday initial under it, and is outlined for today. No names, and no colour for empty days beyond the outline. Semantics: "Monday, counted" / "Tuesday, not yet".
  - "Did it today" (`AppButton`, `Icons.check_rounded`) calls `markHabit`. When today is already marked, the button reads "Counted today" (disabled), and the line under it gives who and when from that day's mark: `MyDateFormat.join(['Ama', '7:40 pm'])` or "You".
  - "Another day" (a `TextButton`) opens `showWheelPickerSheet` limited to the last 7 days, with days already marked shown as taken.
  - "Times a week" (`TextButton`) opens the target dialog (Task 9).
  - `PlanningHabitDayTaken` shows "Already counted for that day" and refetches.
  - Ticks animate the dot fill (`MotionTokens`). With reduce motion, at once.
- Produces, for numeric and habit contributions with R5 on: each row gets a second line `MyDateFormat.join([who, when])`:
  - who: "You" or `planningFirstName(partner)`; a member who left is "Someone";
  - when: today → time, otherwise `MyDateFormat.toDateShort`; habit rows use their `counts_for` day.
  - The row's semantics: "{amount}, added by {who}, {when}".
  - Rows keep `ValueKey('contribution-<id>')` and the swipe-to-delete.
  - `p.itemsMore` → a footer "Showing the latest 60".
- Nothing sums by person: no total per name, no avatar stack with counts.
- R5 off: the block is as after Round 4. A habit shows the numeric layout (`p.current` of `target`), and its Add sends what the dialog gives (the server takes 1).

- [ ] **Step 1: Failing widget tests.**
  - A habit with 3 of 5 and `markedDays` Mon/Tue/Thu shows "3 of 5 this week", three filled dots, today outlined, and "Did it today".
  - Tapping it calls `save_planning_rich_item` with `p_fields {}`. The refetched block (fake gateway) shows "Counted today" and "You - 7:40 pm".
  - A taken-day error from the gateway → the "Already counted for that day" snackbar.
  - "Another day" offers only the last 7 days and sends `{'day': 'yyyy-mm-dd'}`.
  - `weekDone` → "That's this week done" and no `petal-bloom` key in the tree.
  - The pace line is absent for a habit even with a Target date block.
  - Who-and-when: a numeric goal with a contribution by me today and by Ama on 2 Dec → "You - 9:15 am" and "Ama - Tue, 2 Dec".
  - `no per-person total`: no text matching `\b(you|ama)\b.*\d+ (added|total)` and no number beside a name except the date/time.
  - `items_more` → "Showing the latest 60".
  - R5 off: no second line, and a habit shows "3 of 5".
  - `200% text, RTL: week row wraps, buttons visible` (`ensureVisible`).
  - `planning_goal_view_test.dart` and `planning_goal_pace_test.dart` stay green.
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run them and `flutter test test/features/planning`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 11: Progress over time

**Files:**
- Modify: `lib/features/planning/presentation/widgets/progress_block_view.dart`
- Test: `test/features/planning/planning_progress_chart_test.dart`

**Interfaces:**
- Consumes: Tasks 7, 8, 10.
- Produces (R5 on): under the bar and summary, a "Progress over time" section (`titleSmall`).
  - Numeric/checklist: `AppLineChart(points: planningChartSeries(h), target: last total, yLabel: money or count or steps, xLabel: MyDateFormat.toDateShort)`.
  - Habit: `AppBarChart(bars: h.weeks → (label: MyDateFormat.toDateShort(weekStart), value: count), target: perWeek)`.
- It reads `planningProgressHistoryProvider((blockId, stamp))`:
  - loading → a 160-high `SchimmerSkeleton` box (the shared skeleton);
  - error → nothing (the chart is a nicety; no error card);
  - fewer than 2 points (and not a habit) → nothing, and the section title is hidden too.
- The semantics label is `planningHistorySummary(...)`.
- No names, no per-person series, no "weeks in a row".

- [ ] **Step 1: Failing widget tests** (the fake gateway answers `get_planning_progress_history`):
  - A numeric goal with 3 points shows an `AppLineChart` whose semantics label is "From 0 on 1 Dec to 35 on 5 Dec, target 100".
  - A habit with 12 weeks shows an `AppBarChart` with 12 bars and target 5.
  - One point → no section. A gateway error → no section, no error text.
  - A contribution added → the provider is read again (the stamp changed; assert the gateway saw two history calls).
  - R5 off → no section and no history call.
  - `200% text, RTL: chart section no overflow`.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it and `flutter test test/features/planning`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 12: "How's it going?" — the check-in and the story

**Files:**
- Modify: `lib/features/planning/presentation/screens/planning_entry_screen.dart` (the "Weekly check-in" menu item)
- Modify: `lib/features/planning/presentation/widgets/progress_block_view.dart` (the prompt card and the story)
- Create: `lib/features/planning/presentation/widgets/goal_checkin_sheet.dart`
- Test: `test/features/planning/planning_goal_checkin_test.dart`

**Interfaces:**
- Consumes: Task 7.
- Produces: a progress block menu item (R5 on): "Weekly check-in", with a check mark when on (`GlassMenuItem` with `selected:` if the kit has it; otherwise the label "Turn on weekly check-in" / "Turn off weekly check-in"). It calls `updateBlockPayload(block, {...payload, 'checkin': true})`, or removes the key.
- Produces: `showGoalCheckinSheet(context, {required PlanningEntryArgs args, required PlanningBlock block, PlanningGoalCheckin? mine})`:
  - `BottomSheetHeader` "How's it going?";
  - one `AppTextFormField` (single line, `maxLength 140`, `dictation: true`, `textInputAction: done`, newlines filtered), hint "One line about this week";
  - a feeling choice: four tappable chips in a `Wrap` (Great 😄 / Good 🙂 / Okay 😐 / Hard 😕), single-select, each with `Semantics(selected:, button: true)`. Search first for a shared chip/choice widget and reuse it if one exists;
  - "Save" (`AppButton`), enabled when both are filled; "Delete" when editing mine;
  - outside tap unfocuses (`excludeFromSemantics`).
- Produces in `ProgressBlockView` (R5 on):
  - **Prompt:** when `p.checkinOn && p.myCheckinThisWeek == null` and it hasn't been put off for this week, a small card: "How's it going?" / "Add a line for this week". It has "Add" (opens the sheet) and "Not this week". The put-off is stored locally (`SharedPreferences` key `planning_checkin_later_<blockId>_<weekStart>`). It is shown only to me; nothing says whether the partner has written.
  - **Story:** when `p.checkins` isn't empty (even if check-in was turned off later), a section headed "How it's been going" (no counts, no names in the heading). It is an `AnimatedKeyedColumn` of rows, newest first:
    - the feeling emoji and the line;
    - under them, `MyDateFormat.join([who, 'Week of ${MyDateFormat.toDateShort(weekStart)}'])`;
    - my row this week is tappable to edit.
    Show the newest 4, with "Show all" expanding in place.
  - No counts, no "n weeks", no empty-week placeholders.

- [ ] **Step 1: Failing widget tests.**
  - Check-in off → no prompt. Turning it on from the menu sends `update_planning_block` with `checkin: true`.
  - On with no check-in of mine → the prompt shows. "Not this week" hides it, and it stays hidden after a rebuild (fake prefs). In a new week (`planningTodayProvider` +7) it shows again.
  - The sheet: Save is disabled until a line and a feeling are chosen. Save calls `save_planning_goal_checkin` with `p_line`/`p_feeling 'good'`. A pasted newline is stripped.
  - The story with my and Ama's check-ins shows "You - Week of 1 Dec" and "Ama - Week of 1 Dec", newest first. Tapping mine opens the sheet filled in, and Delete calls `delete_planning_goal_checkin`.
  - `story shows no counts`: no digits in the story except the dates.
  - Ama's check-in exists and mine doesn't → the prompt says nothing about Ama.
  - R5 off → no menu item, prompt or story.
  - `200% text, RTL: sheet Save visible, chips wrap` (`ensureVisible`).
  - The dictation field-count guard stays green (one new dictation field: update the expected count with a `Ruling:` line if the guard counts it).
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement** (format the new file).
- [ ] **Step 4: Run it, `flutter test test/features/planning` and `test/architecture`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 13: Reaching a goal: petals for both and Share a win

**Files:**
- Modify: `lib/features/planning/presentation/screens/planning_entry_screen.dart`
- Create: `lib/features/planning/presentation/widgets/goal_reached_card.dart`
- Modify: `lib/features/wins/presentation/share_win_sheet.dart` (an optional `initialTitle` on `showShareWinSheet` and `ShareWinSheet`; the default behaviour is unchanged)
- Test: `test/features/planning/planning_goal_reached_test.dart`; extend `test/features/wins/` with one prefill test (find the existing share-win sheet test first)

**Interfaces:**
- Consumes: Tasks 6, 7.
- Produces in the entry screen (R5 on, not a template). When the detail has `entry.celebratedAt != null && !entry.celebrationSeen` (first build with data, or any refetch, e.g. right after my own contribution or a realtime refetch of Ama's):
  - once per screen instance, the petals: `showPetalBloom(context, origin: Offset(0.5, 0.3))` plus `hapticsProvider.medium()`, not while `isQuietProvider` (as Planning home does);
  - then `markCelebrationSeen(entryId)`, fire and forget (a failure shows nothing; it shows again next open, which is acceptable);
  - then `GoalReachedCard` at the top of the blocks: "Goal reached" (`titleMedium`), and the body `'$couple reached "${entry.title}"'` (`coupleLabel(coupleNameProvider)`). It has:
    - "Share a win" (`AppButton`), shown only when `winsEnabledProvider` is true. It calls `showShareWinSheet(context, relationshipId: rel, initialTitle: _winTitle(entry.title))`, with `_winTitle` = "We reached: {title}" cut at a grapheme boundary to 80 chars (the `share_a_win` limit);
    - "Close", which hides the card for this screen instance.
  - The card enters with the block motion (`planning_block_motion.dart`) and respects reduce motion.
- Quiet: no petals and no haptic, but the card still shows (the server already marked both seen on the quiet path, so in practice it won't show).
- A habit never sets `celebratedAt` (server), so it never reaches here.
- `ShareWinSheet(initialTitle:)` seeds `_title.text` once in `initState`. Existing callers are unchanged.

- [ ] **Step 1: Failing widget tests.**
  - An entry with `celebrated_at` set and `celebration_seen` false → the `petal-bloom` overlay, then `mark_planning_goal_celebration_seen` called once, then the card with "Couples reached \"Save for a sofa\"" (couple name not loaded) or "The Harolds reached …".
  - A refetch that still says unseen (the mark hasn't landed) → no second bloom (once per screen).
  - Seen already → nothing.
  - My contribution reaching the target: the gateway returns the refetched entry with `celebrated_at` → petals and card right away.
  - Share a win shown with wins on (override `winsEnabledProvider`), hidden with it off. Tapping it opens `ShareWinSheet` with the title field "We reached: Save for a sofa". A 120-char title is cut to 80.
  - Quiet → no bloom, card shown. Reduce motion → no bloom (`showPetalBloom` returns false), card shown.
  - R5 off → nothing (no mark call).
  - `200% text, RTL: card buttons wrap`.
  - The wins test: `ShareWinSheet(initialTitle: 'X')` starts with X and Share enabled. Without it, it starts empty (unchanged).
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement** (format the new file only).
- [ ] **Step 4: Run them, `flutter test test/features/planning`, `test/features/wins` and `test/architecture`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

## Wave C — Docs and the whole round

### Task 14: User manual, flag guard, full suites, report

**Files:**
- Modify: `lib/app/documentations/user_manual/data/planning_docs.dart`. Add a `_goalsR5` guard like `_todosR4`, and a "Goals" section `planning_goals` with topics:
  - `planning_goals_kinds`;
  - `planning_goals_habits`;
  - `planning_goals_who_when`;
  - `planning_goals_chart`;
  - `planning_goals_checkin`;
  - `planning_goals_reached`.
- Modify: `lib/app/documentations/user_manual/data/manual_documentation_registry.dart` (each new topic → `['planning_workspace_r5']`)
- Modify: `test/app/documentations/planning_workspace_docs_test.dart`

- [ ] **Step 1: Failing test.** The topics declare their flag, and they are hidden with the flag off and shown with it on (copy the Round 4 pair). Run it and watch it fail.
- [ ] **Step 2: Write the passages.** They cover:
  - three kinds of goal, and changing kind;
  - a habit counts days, one a day for your couple, and starts fresh every Monday; Diet's Cook at home is one;
  - each contribution says who and when;
  - the chart shows how it's gone over time, and habits show weeks;
  - the weekly check-in is off until you turn it on: one line and a feeling each, kept as the goal's story, nothing counted and no reminders;
  - reaching a goal celebrates for each of you once, and you can Share a win.
  No counts, no streaks, no "missed".
- [ ] **Step 3: Run the full suites.** Run `flutter test test/features/planning test/features/wins test/app/documentations test/core test/architecture` and the contracts runner. Expected: all PASS (only the 3 healing goldens may fail, and they aren't in these paths).
- [ ] **Step 4: Write the report.** Path: `.superpowers/sdd/2026-12-05-planning-workspace-round5/report.md`. It lists:
  - the migrations in order (`20261209100000/10` through `20261209100500/510`);
  - the flag `planning_workspace_r5`;
  - the rulings;
  - the owner's to-dos:
    - deploy the 12 migrations with the app build;
    - a two-phone check: a habit mark on each phone on the same day, the week row, a numeric goal reached (petals on both phones, once each), Share a win, a check-in from each, and the chart at large text;
    - confirm the feeling set (Great / Good / Okay / Hard) and the "How it's been going" heading.
- [ ] **Step 5:** Leave uncommitted.

## Overlaps with Rounds 1–4

- **SQL functions re-created again** (always from the live definition): `planning_v2_validate_block` (R2, R3), `planning_v2_block_computed` (R2, R3), `planning_v2_block_object` (R2, R3; twice in this round), `planning_enqueue_reminders` (R1 and its review fix), `planning_activity_item_trg` (R1, R2), `export_bundle` (R2).
- **Read only, relied on:** `set_planning_block_item_checked` (R1, R4), `update_planning_block` (R3), `planning_v2_copy_blocks` (R2, R3), `planning_v2_item_object` (R1–R3). The new item trigger runs after R4's rotation and R1's repeat writes, so their contracts are re-run in Task 4.
- **Dart files shared with R1–R4:** `planning_models.dart`, `planning_repository.dart`, `planning_providers.dart`, `planning_entry_screen.dart`, `planning_workspace_flag.dart`, `planning_test_app.dart` and the fake gateway, `planning_docs.dart`, `manual_documentation_registry.dart` and `planning_workspace_docs_test.dart`. Not touched: the details sheet, the checklist view, the To-dos screen.

## Rulings on spec ambiguities (made in this plan)

1. **What a goal is.** A goal is a progress block, so its kind is `payload.mode`: numeric (count or money) = "reach a number", checklist = "finish steps", habit = "build a habit". The Goals template stays "finish steps" by default, and the kind is picked when adding a block or with Change kind.
2. **A habit counts days.** At most one mark per day per habit for the couple, so `n` is 1–7. Two people cooking one dinner is one dinner. A mark can be back-dated up to 6 days ("we forgot last night"), never forward.
3. **The week.** Monday to Sunday (ISO, matching the goal nudge's `IYYY-IW`), in each reader's own time zone. A mark's day is fixed when it's made (the marker's local day). "Resets weekly" is computed, so no job is needed.
4. **Reaching a habit.** A habit is never "complete": no celebration, no chat notice, no Share a win. A done week reads "That's this week done", calmly and without petals.
5. **Habits get no nudge** (no guilt). The weekly goal nudge (Call 1) is otherwise unchanged and uses the goal's first non-habit bar.
6. **Diet's Cook at home.** Only blocks titled exactly "Cook at home" (count, numeric, in a Diet category) move to a 5-a-week habit. Their old contributions keep counting (an old "+2" counts 2) in the week they were added. Renamed or money blocks are untouched.
7. **Who and when** is a line on each contribution ("Ama - Tue, 2 Dec"). No sum, split or comparison by person anywhere. Snapshots, history and the week row carry no user at all.
8. **Contributions are like ticks** for the activity push: never in "Ama added 3 things to …" (that would count her contributions, Call 3's scorecard rule).
9. **The chart** uses snapshots taken by triggers on every contribution, tick, untick, delete, restore and target change, deduped, with no user. Existing goals are backfilled from their items, so every goal has a history on day one. Above 120 points it keeps the latest per day. Habits show the last 12 weeks as bars. fl_chart is already a dependency, so the chart is two new shared widgets beside `AppPieChart`, not a new package.
10. **The check-in** belongs to the goal (`payload.checkin`), off by default. Either of you turns it on or off for both. One line (≤140) and one of four feelings, one per person per week, editable that week. The story is visible to both and kept when the check-in is turned off. It is in-app only: no push, no activity, never counted. The prompt can be put off for the week on this device. Your own check-ins are in "Download my data".
11. **Celebrating for both.** "Once per person" is tracked by the server (`planning_goal_celebration_seen`), so a second phone doesn't celebrate again. The actor sees it right after the save that reached it, and the partner on their next open or live refetch. Already-celebrated goals don't replay. The quiet path (Spec 7) means no celebration now or later. The chat notice is unchanged.
12. **Share a win** is offered on the celebration card, prefilled "We reached: {title}" (cut to 80 chars) through the existing sheet, gated by the existing `share_a_win` flag. Nothing is shared automatically.
13. **A long habit.** Progress blocks hold 5,000 contributions (a habit at 7 a week lasts 13 years), and the plan read embeds the newest 60 with "Showing the latest 60". The total, the week and the chart are computed by the server from all of them.
14. **Offline.** Marks, contributions and check-ins need the network, as contributions do today. The Round 1 outbox is unchanged.
15. **Flag off.** The client looks as after Round 4. A migrated habit shows as "3 of 5" with Add to it, and the server takes an amount of 1 for a habit so that path still works.
