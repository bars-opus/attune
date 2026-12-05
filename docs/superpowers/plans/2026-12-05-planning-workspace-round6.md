# Planning Workspace Round 6 (Money and big days) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:**
- **Bills repeat monthly by themselves.** Round 1's repeat now works on expense lines. In Home & bills it is on by default once a bill has a due date. Marking a bill paid records that month (who paid, how much) and moves the line to next month's due date, unpaid. It never skips a month. The existing day-before reminder (Call 1) reaches every month's bill.
- **Splits can be a percentage** as well as equal or an amount.
- **Wedding guests** hold up to 500 rows. They have an RSVP column (Invited / Coming / Not coming / No reply), a Meal column and counts you can tap to filter.
- **Baby names are private until they match.** Each of you hearts names on your own. The server never shows one person's heart to the other. Only names you both heart show, as "You both love this". This private-like model is built once, generically (a `pick_list` block with `kind` `names` or `ideas`), so Round 7's Date nights ideas reuse it unchanged.

**Architecture:**
- **Server, money:**
  - `planning_block_items.split_pct` (the other person's share, 0–100) feeds `planning_v2_split_net`.
  - Expense lines accept `repeat` (monthly only) through `save_planning_rich_item`.
  - `planning_item_occurrences` gains a money snapshot (`amount_minor, currency, paid_by, split_share_minor, split_pct`). `set_planning_block_item_checked` (re-created live) writes the snapshot. For expense lines it moves exactly one month on (no skipping), and it audits `paid` / `unpaid`.
  - Split balances count a repeating line's paid months, never its open line.
  - Existing dated Home & bills lines are migrated to monthly.
- **Server, tables:** a new column type `choice` with `options` (validated in `planning_v2_validate_block` and the table branch of `planning_v2_rich_item_fields`). Wedding starter v2 has Name / RSVP / Meal / Plus one. Existing Wedding guest tables move their Invited/Coming ticks into RSVP without loss.
- **Server, private likes:**
  - A new block type `pick_list`. Items are shared (label, optional note), written by `save_planning_rich_item`.
  - Hearts live in `planning_item_likes`: RLS on, no grants, no trigger. They are written only by `set_planning_item_like`.
  - The item object carries only `liked_by_me`, `matched` and `matched_at` (the later of the two hearts).
  - An un-matched heart never touches the item row, the entry, the change signal, activity, the queue, the audit or any count the partner can read. Only forming or breaking a match bumps the signal.
  - Your own hearts join "Download my data".
  - Baby starter v2 uses a `pick_list`. Existing "Names we like" tables convert in place: a "We both love it" tick becomes a heart from each of you.
- **Client:**
  - `PlanningItem` gains `splitPct`, `likedByMe`, `matched`, `matchedAt` and `lastDone.dueDate`. `PlanningColumnType.choice` with `options`. `PlanningBlockType.pickList`.
  - Pure domain helpers: `planningSplitShare`, `planningBillPaidThisMonth`, `planningTableCounts` and `planningPickGroups`.
  - `ExpenseEditor` gains a "Repeats every month" switch and a split choice (Equal / Amount / Percent). Expense rows show the repeat and "Paid for {month}".
  - `TableBlockView` gains choice columns, a 500-row Add, pages of 50 with "Show more", and (R6) a counts row that filters, plus search above 20 rows.
  - A new `PickListBlockView`, and a "Heart privately" tool in Insert.
  - Everything new is behind `planning_workspace_r6`.

**Tech Stack:** Flutter 3.29 / Dart 3.7, Riverpod 2.6, Supabase (Postgres plpgsql), pg_cron (unchanged reminder job).

**Spec:** `docs/superpowers/specs/2026-12-04-planning-workspace-upgrade-design.md`. It covers Round 6, the Anti-goals ("No leaks", "No scorecards", "No noise"), the Constraints, and the "Calls made after the builder check": Call 1 keeps the bills' day-before reminder, Call 2 gives expense lines repeat in Round 6, Call 3 keeps ticks out of the activity push, and Call 4 means no backward compatibility. Standing brief: `.superpowers/sdd/rounds-2-7-brief.md`.

## Global Constraints

- Work on `main` in the owner's working tree, on top of uncommitted Rounds 1–5. **No git commit/push/stash/reset/checkout**. Every "Commit" step means: leave it uncommitted and list the files. Ledger: `.superpowers/sdd/2026-12-05-planning-workspace-round6/progress.md`. Every deviation gets a `Ruling:` line.
- **Round 5 is in review, and its fix pass edits the tree.** Do not start building until the controller says Round 5's fixes are in.
- Never `dart format` a pre-existing file. New files may be formatted.
- Migration timestamps are `20261210100000`+. Each migration has a `…10` `_grants` sibling:
  - REVOKE from PUBLIC and anon.
  - GRANT EXECUTE to authenticated only on client RPCs.
  - Helpers and trigger functions also REVOKE from authenticated.
  - New tables: RLS on, no policies, REVOKE ALL from PUBLIC, anon and authenticated (read only through SECURITY DEFINER functions).
- **Re-create every function from its LIVE definition.** Run `SELECT pg_get_functiondef('public.<name>'::regproc)` on attune_spec3a and dump it to `/private/tmp/claude-501/r6-live-<name>.sql` at build time. Never re-create a function from an older migration file or from this plan's description of the body.
  - Round 5's fix pass may still change functions.
  - A function this round re-creates twice must be dumped again before its second change. These are `planning_v2_item_object`, `planning_v2_rich_item_fields`, `save_planning_rich_item`, `planning_v2_copy_blocks` and `planning_v2_validate_block`.
  - The functions this round re-creates (last known writer in brackets):
    - `planning_v2_rich_item_fields` (R5 `20261209100100`);
    - `save_planning_rich_item` (R5 `20261209100100`);
    - `planning_v2_split_net` (`20261012200920`);
    - `planning_v2_item_object` (R5 `20261209100600`);
    - `set_planning_block_item_checked` (R4 `20261208100200`);
    - `planning_v2_validate_block` (R5 `20261209100000`);
    - `planning_v2_copy_blocks` (R3);
    - `export_bundle` (R5 `20261209100400`).
  - Also read these live without changing them, and confirm each assumption next to it:
    - `planning_enqueue_reminders` still selects `b.block_type = 'expenses' AND c.seed_key = 'home_bills'` lines with `checked_at IS NULL`. Their `default` reminder fires on `due_date - 1`, and the log period is the due date. So a repeating bill is reminded once per month, the day before. **It is not re-created.**
    - `update_planning_block_item` and `add_planning_block_item` refuse non-checklist blocks through `planning_v2_validate_item`, so they can't write `pick_list` items.
    - `delete_planning_block_item`, `restore_planning_block_item` and `move_planning_block_item` work on any block type and record nothing beyond touch, signal and expense audit.
    - `set_planning_item_cheer` needs `checked_at`, so a `pick_list` item can never be cheered.
    - `planning_v2_instantiate_blocks` copies `payload` and `items[].text` from a starter definition.
    - `planning_v2_ensure_starters` re-seeds an unedited template whose `seed_version` is lower.
    - `export_relationship` exports items without any like data.
    - Only `planning_change_signals` is in the `supabase_realtime` publication (`pg_publication_tables`).
  - If any assumption no longer holds, stop, write a `Ruling:` line and adapt.
- Re-read the Dart files at build time too, because Round 5's fix pass may have edited them. Re-read `planning_models.dart`, `planning_repository.dart`, `planning_providers.dart`, `planning_outbox.dart`, `planning_entry_screen.dart`, `expenses_block_view.dart`, `table_block_view.dart`, `block_tool_tray.dart`, `expense_view.dart`, `planning_test_app.dart` and the fake gateway.
- SQL runs only on local `attune_spec3a` (`psql -d attune_spec3a`).
  - Contracts: `supabase/tests/planning_*contracts.sql`, in the style of `planning_goal_kinds_contracts.sql` (`BEGIN … ROLLBACK`, `SET LOCAL TIME ZONE 'UTC'`, users in `Africa/Accra`).
  - Fixtures: `supabase/tests/support/planning_r1_fixtures.sql`.
  - Runner: `bash .superpowers/sdd/2026-12-04-planning-workspace-round1/contracts.sh`.
- Pre-launch: RPCs and payloads may change shape, and existing dev data migrates without loss:
  - every expense line keeps its money and who paid;
  - a paid dated Home & bills line becomes a paid month in its history;
  - every guest keeps their Invited/Coming answer (as RSVP) and their other cells;
  - every typed name is kept, and a "We both love it" tick becomes a match.
- Flag `planning_workspace_r6`: seeded `enabled = true` with `ON CONFLICT (key) DO UPDATE SET enabled = true` (as R4/R5). Read it like `planning_workspace_flag.dart`. **With the flag off, the client looks as after Round 5:**
  - the expense editor has its old Equal switch and amount, and no repeat switch;
  - expense rows show no repeat glyph and no "Paid for";
  - the column editor offers no Choice type, and the table has no counts row, filter or search;
  - a `pick_list` block reads as a plain, read-only list of its labels (no hearts, no matches, no add);
  - Insert offers no "Heart privately".
  - Behaviour that runs either way, because it follows from server data:
    - choice cells render as their text and can be edited with a `GlassSelect` (the migrated Wedding table must stay usable);
    - the 500-row Add fix and the pages of 50 (bug fix and performance);
    - a repeating line moving on when paid (server).
  - The server changes run either way (additive, or data migrated).
- **No leaks (spec anti-goal, server-enforced).** A partner can never learn the other's un-matched hearts through any RPC, table, signal, activity event, push, export, audit row, version, timestamp or count. The full contract is the "Privacy proof" in Task 6.
- **No scorecards (permanent constraint 1):**
  - Nothing counts, sums or compares per person: no "Ama hearted 12", no hearts-per-person, no "Kofi paid 8 bills".
  - Who-and-when lines are single rows ("Paid for Dec - Kofi").
  - Table counts are counts of guests, not of either person's actions.
- **No guilt:** an unpaid past-due bill shows its date as today's rows do, with the one overdue follow-up (Call 1). There is no red "missed" and no streak of paid months.
- **No noise:** hearts, matches, choice edits and paid months send no push. A heart is never on the notification queue. Adding or editing names is a normal list edit (activity digest, Call 3); a heart is not.
- Copy rules:
  - The partner by first name (`planningFirstName`).
  - The couple by `coupleLabel(coupleNameProvider)` (placeholder "Couples"), never "both of you" (the match label "You both love this" is the spec's own words and stays).
  - Dates via `MyDateFormat`, joined with `MyDateFormat.join`.
  - The new block and sheets stay inline English, as the other block views are.
- UI rules:
  - `GlassMenuButton`/`GlassMenuItem`, `GlassSelect` (split mode, choice cells, column types), `AppTextFormField`, `AppButton`, `BottomSheetHeader`, `SearchFormField` (table search and pick-list search), `InfoRowWidget`, `showWheelPickerSheet` (due date, as today). No `ListTile` in a new sheet; no raw `TextField`.
  - `AnimatedKeyedColumn` for the rows (names, guests, bills) and the motion tokens; reduce motion respected.
  - Outside tap unfocuses (`excludeFromSemantics`). 200% text, RTL.
- Don't touch Games, Opinions, Profile, `auth_exports.dart` or `app_router.dart`. Don't update the 3 healing goldens.
- Checklist v3.1 evidence, recorded in the ledger, for:
  - Task 1: percent rounding;
  - Task 2: next due with no skipping, the snapshot net and the undo;
  - Task 4: the match state machine;
  - Task 7: `planningSplitShare`, `planningBillPaidThisMonth`, `planningTableCounts` and `planningPickGroups`.

## Review Focus

1. **A heart leaking through a read that isn't `get_planning_entry`.** Check Recent, home, summary, to-dos, done to-dos, partner ticks, calendar, entries list, setup, gallery, both exports, the change signal, activity events, the queue, the expense audit, and `version`/`updated_at` on the item, block and entry.
   - Expected: every one of Ama's reads is byte-identical before and after Kofi hearts and un-hearts names she hasn't hearted.
   - Only a formed or broken match changes her reads, and only by `matched`/`matched_at` and one signal bump.
   - Pinned in Task 6: `reads_identical_after_unmatched_heart`.
2. **The match timing.** `matched_at` is the *later* heart, so it never reveals when the earlier heart was made.
   - Kofi hearts on Monday and Ama on Friday → Friday.
   - Ama un-hearts and hearts again on Sunday → Sunday.
   - Pinned in Task 4: `matched_at_is_the_later_heart`.
3. **Bills never skip a month, and money isn't lost or doubled.**
   - Rent due 1 Nov, paid on 5 Dec → one paid month (1 Nov), and the line is due 1 Dec (overdue), not 1 Jan.
   - Paying again → due 1 Jan.
   - The split balance counts each paid month once and the open line never.
   - Undo within 10 minutes removes that month and its money, and puts the date back.
   - Pinned in Task 2: `no_skipped_month`, `net_counts_paid_months_only` and `undo_removes_the_month`.
4. **Percent rounding agrees on both sides.** The server's share and `planningSplitShare` agree for amounts 1, 3, 999, 1001 and 100000000000 at 0, 1, 33, 50, 67 and 100 percent (round half up).
   - Pinned in Task 1 (`percent_rounding`) and Task 7.
5. **The Wedding move keeps every answer.**
   - Invited ✓ + Coming ✓ → "Coming". Invited only → "Invited". Coming only → "Coming". Neither → blank.
   - Plus one and every other column are kept.
   - Renamed or unrelated tables are untouched. Running the move twice changes nothing.
   - Pinned in Task 3: `move_keeps_every_answer`.
6. **500 rows stay smooth.** A 500-row table builds at most 50 row widgets until "Show more", and counts and search run over all 500. There is no overflow at 200% text, and the layout works in RTL.
   - Pinned in Task 9: `500 rows builds 50`.

---

## Wave A — Server (Tasks 1–6)

### Task 1: Split by percentage, and the flag

**Files:**
- Create: `supabase/migrations/20261210100000_planning_split_percent.sql`, `supabase/migrations/20261210100010_planning_split_percent_grants.sql`
- Create: `supabase/tests/planning_split_percent_contracts.sql`

**Interfaces:**
- Produces the column `planning_block_items.split_pct smallint NULL CHECK (split_pct IS NULL OR split_pct BETWEEN 0 AND 100)`, and the CHECK `planning_items_split_one_way CHECK (split_pct IS NULL OR split_share_minor IS NULL)`.
- Produces helper `planning_v2_split_share(p_amount bigint, p_share bigint, p_pct smallint) RETURNS bigint` (IMMUTABLE). It is the one formula, used by Tasks 1 and 2 and mirrored by the client:
  - `coalesce(p_share, CASE WHEN p_pct IS NOT NULL THEN floor((p_amount * p_pct + 50) / 100.0)::bigint END, p_amount / 2)`.
  - That is round half up for a percentage, and today's integer halving for an equal split. A `NULL` amount gives `NULL`.
- Produces `planning_v2_rich_item_fields`, re-created live. Its expenses branch:
  - The allowed keys gain `'split_pct'`.
  - `split_pct`, when present and not null, must be a whole JSON number 0–100 (`planning_v2_is_int`), else `invalid_input {"field":"split_pct"}`.
  - Both `split_pct` and a non-null `split_share_minor` sent → `invalid_input {"field":"split"}`.
  - The return gains `'split_pct'` **only when `p_fields ? 'split_pct'`**. A non-null `split_share_minor` sent also returns `'split_pct': null` (an amount clears a percentage).
  - Everything else is unchanged.
- Produces `save_planning_rich_item`, re-created live. It writes `split_pct` on insert, and on update with `CASE WHEN v_cols ? 'split_pct' …`. Nothing else changes.
- Produces `planning_v2_split_net`, re-created live. Each line's share becomes `public.planning_v2_split_share(i.amount_minor, i.split_share_minor, i.split_pct)` in place of `coalesce(i.split_share_minor, i.amount_minor / 2)`. Task 2 changes it again (dump it again there).
- Produces `planning_v2_item_object`, re-created live, gaining `'split_pct', i.split_pct`.
- Produces `planning_v2_copy_blocks`, re-created live. Its item insert also copies `split_pct` (expenses keep their split, as `split_share_minor` already does).
- Produces the feature flag row `planning_workspace_r6`, enabled.
- Grants sibling: restate each re-created function's grants exactly as live (check `has_function_privilege` for authenticated before writing). The helper is REVOKEd from PUBLIC, anon and authenticated.

- [ ] **Step 1: Write the failing contract test.** Cases (A = Kofi, B = Ama, `Africa/Accra`, a plan with split on):
  - `percent_rounding`: a table of `planning_v2_split_share(amount, NULL, pct)` for amounts 1, 3, 999, 1001 and 100000000000 at 0, 1, 33, 50, 67 and 100. The expected values are written out by hand in the test (e.g. 999 at 33 → 330, 1 at 50 → 1, 3 at 50 → 2, 1001 at 67 → 671).
  - Equal (`NULL`, `NULL`) is `amount / 2` (999 → 499), as today.
  - A save with `split_pct: 40` on a 10000 line paid by A → `split_pct = 40`, `split_share_minor` NULL, item object `split_pct 40`. The entry's balances say B owes A 4000.
  - Then a save sending `split_share_minor: 2500` → `split_pct` NULL and the balance is 2500.
  - Then a save sending neither (a flag-off client's edit sends `split_share_minor: null`) → `split_share_minor` NULL. `split_pct` stays as it was (NULL here). Repeat from a `split_pct: 40` line: an edit without `split_pct` keeps 40.
  - Errors: `split_pct: 101`, `-1`, `40.5` and `"40"` → `invalid_input {"field":"split_pct"}`. Both `split_pct` and `split_share_minor` → `invalid_input {"field":"split"}`.
  - `duplicate_planning_entry` copies `split_pct`.
  - `settle_planning_split` then a new 40% line → the balance shows only the new line.
  - The flag row exists and is enabled. anon has no EXECUTE on the helper; authenticated has none on it.
  - `planning_rich_blocks_contracts.sql`, `planning_bills_contracts.sql`, `planning_v2_entry_contracts.sql` and `planning_groceries_estimate_contracts.sql` stay green.
- [ ] **Step 2: Run** `psql -d attune_spec3a -v ON_ERROR_STOP=1 -f supabase/tests/planning_split_percent_contracts.sql`. Expected: FAIL (`split_pct` is an unknown key).
- [ ] **Step 3: Dump the live definitions, write the migration and grants, apply both.**
- [ ] **Step 4: Run the test and the runner.** Expected: all PASS. Record the Checklist v3.1 evidence: the rounding table, with its inputs, expected and observed values.
- [ ] **Step 5:** Leave uncommitted; list the files.

### Task 2: Bills repeat monthly

**Files:**
- Create: `supabase/migrations/20261210100100_planning_bill_repeat.sql`, `supabase/migrations/20261210100110_planning_bill_repeat_grants.sql`
- Create: `supabase/tests/planning_bill_repeat_contracts.sql`

**Interfaces:**
- Consumes: Task 1.
- Produces the columns on `planning_item_occurrences`: `amount_minor bigint NULL`, `currency character(3) NULL`, `paid_by uuid NULL REFERENCES auth.users ON DELETE SET NULL`, `split_share_minor bigint NULL` and `split_pct smallint NULL`. All of them are NULL on checklist occurrences.
- Produces `planning_expense_events_action_check` re-created with `'paid'` and `'unpaid'` added. The table is append-only; altering a CHECK is DDL, which its triggers don't block.
- Produces `planning_v2_rich_item_fields`, re-created live (dump again after Task 1). Its expenses branch:
  - The allowed keys gain `'repeat'`.
  - `repeat` is `null` or exactly `{"freq":"monthly"}`. Anything else → `invalid_input {"field":"repeat"}`.
  - The return gains `'repeat_rule'` **only when sent**: `null`, or `{"freq":"monthly","anchor_day": d}`, where `d` is the day of the effective due date (sent, else the row's, else the actor's local today).
  - When `repeat` is sent non-null and there is no due date anywhere, the return also carries `'due_date'` = local today (a repeat always has a date, as in R1).
- Produces `save_planning_rich_item`, re-created live (dump again after Task 1):
  - It writes `repeat_rule` on insert and on update when `v_cols ? 'repeat_rule'`.
  - On update, when the due date changes and the row keeps a monthly rule, `anchor_day` re-anchors to the new day (R1's review I2 rule).
  - When a repeat is newly turned on for a line that is **already paid** (`checked_at` set), it calls `planning_v2_bill_roll(p_id)` after the update (below).
  - A due-date change or turning the repeat off deletes the line's snoozes (as R1).
- Produces helper `planning_v2_bill_next(p_rule jsonb, p_due date) RETURNS date` = `public.planning_next_due(p_rule, p_due, p_due + 1)`. That is the next monthly date strictly after `p_due`, with **no today floor**, so a late payment never skips a month.
- Produces helper `planning_v2_bill_roll(p_item_id uuid) RETURNS void`. For a live expense line with a monthly rule, a due date and `checked_at` set, it:
  - inserts an occurrence (`due_date`, `done_by = checked_by`, `done_at = checked_at`, the money snapshot);
  - then clears `checked_at`/`checked_by` and sets `due_date = planning_v2_bill_next(rule, due_date)`, `version + 1`;
  - runs under `planning.skip_activity = 'on'`.
  It is used by `save_planning_rich_item` and by the data step below.
- Produces `set_planning_block_item_checked`, re-created live. **Keep every Round 4 line** (the `p_due_date` noop, the snooze delete, take turns, the 10-minute undo). Only these changes:
  - In the repeating tick branch:
    - the occurrence INSERT also writes the money snapshot (`amount_minor, currency, paid_by, split_share_minor, split_pct` from `v_row`) when `v_block.block_type = 'expenses'`;
    - the new due date is `CASE WHEN v_block.block_type = 'expenses' THEN planning_v2_bill_next(v_row.repeat_rule, v_row.due_date) ELSE planning_next_due(…, local_today) END`;
    - for expenses it then calls `planning_v2_audit_expense(rel, entry, p_id, 'paid', NULL, jsonb_build_object('due_date', v_row.due_date, 'amount_minor', …, 'paid_by', …))`.
  - In the undo branch, for expenses, it audits `'unpaid'` with the removed occurrence's snapshot as `before`.
  - Take turns stays checklist-only: R4 never stores `turns` on an expense line, and `update_planning_block_item` refuses it.
- Produces `planning_v2_split_net`, re-created live (dump again after Task 1):
  - Lines with `repeat_rule IS NOT NULL` are **left out**.
  - Added to the sum: every occurrence of a live expense line in a live expenses block of this entry with `o.paid_by IS NOT NULL AND o.amount_minor IS NOT NULL`, signed and shared the same way, using `planning_v2_split_share(o.amount_minor, o.split_share_minor, o.split_pct)`, and grouped by `o.currency`.
  - A deleted line's months drop out, as a deleted line does today.
- Produces `planning_v2_item_object`, re-created live (dump again after Task 1). `last_done` becomes `{'by', 'at', 'due_date'}` (the occurrence's `due_date` is added). Nothing else changes.
- Produces `planning_v2_copy_blocks`, re-created live (dump again after Task 1). For expenses blocks it also copies `repeat_rule`. Occurrences are never copied, and the next due date rule stays as it is.
- Produces the data step `planning_v2_migrate_bill_repeats() RETURNS int` (kept REVOKEd; the migration calls it once and `RAISE NOTICE`s the count). It acts on every live expense line with `due_date IS NOT NULL AND repeat_rule IS NULL`, in a live non-template entry whose category has `seed_key = 'home_bills'`:
  - it sets `repeat_rule = {"freq":"monthly","anchor_day": day(due_date)}`, `version + 1`;
  - then, for a line that is paid (`checked_at` set), it calls `planning_v2_bill_roll`.
  It runs with `planning.skip_activity = 'on'`. Run twice, it returns 0.
  It also `RAISE NOTICE`s how many converted open lines have `paid_by` set: those stop counting in the split until paid (Ruling 3; listed for the owner).
- **Not changed:** `planning_enqueue_reminders` (confirmed live; Call 1), the budget's `spent_minor` (it sums the current lines: this month's bills) and the Home & bills starter row.
- Grants sibling: restate each re-created function as live. The helpers and the data step are REVOKEd from authenticated.

- [ ] **Step 1: Failing test.** Cases (Accra; "today" is set with the fixture's local-today seam, or `planning_v2_local_today` read in the test and dates computed from it):
  - A line saved with `{"label":"Rent","amount_minor":150000,"paid_by":A,"due_date":"2026-11-01","repeat":{"freq":"monthly"}}` → `repeat_rule {"freq":"monthly","anchor_day":1}`.
  - `repeat: {"freq":"weekly"}` → `invalid_input {"field":"repeat"}`.
  - `repeat` with no due date → due date = local today.
  - `no_skipped_month`:
    - Paying (`set_planning_block_item_checked`, `p_due_date '2026-11-01'`) on 5 Dec → one occurrence for 1 Nov with the snapshot 150000/A. The line is open and due **2026-12-01**.
    - Paying again (`p_due_date '2026-12-01'`) → due 2027-01-01.
    - A stale tick for `'2026-11-01'` → `noop` (R4 unchanged).
  - Anchor clamp: due 31 Jan → paid → 28 Feb → paid → 31 Mar.
  - `net_counts_paid_months_only`: with split on, before any payment the repeating line adds nothing to the balance. After two paid months the balance is 2 × 75000 owed to A. A plain (non-repeating) line still counts as today.
  - A 40% line (`split_pct`) paid → its month counts 40%.
  - `undo_removes_the_month`: untick within 10 minutes → the occurrence is gone, the due date is back, the balance drops by one month, and the audit has `paid` then `unpaid`.
  - Audit rows: one `paid` per month with the snapshot in `after`.
  - Turning repeat on for an already-paid line (due 1 Nov) → one occurrence for 1 Nov and the line open, due 1 Dec.
  - The edit path: changing the due date to the 15th re-anchors to 15. `repeat: null` removes the rule and keeps the date.
  - Reminder: the open repeating line in Home & bills is due tomorrow → `planning_enqueue_reminders` at 09:00 local queues the morning push and logs the period as its due date. After paying (the line moves a month on), a second run the same day queues nothing new. The next month's day-before run queues again. Use the same time seam as `planning_reminders_job_contracts.sql`.
  - `planning_v2_migrate_bill_repeats()`:
    - an open dated home_bills line → monthly;
    - a paid dated line due 1 Nov → one occurrence (`done_by` = the old `checked_by`) and the line open, due 1 Dec;
    - an undated line is untouched, and so is a line in another category;
    - a second run returns 0.
  - `duplicate_planning_entry` copies `repeat_rule` and no occurrences.
  - Activity: paying records no `planning_activity_events` row (ticks, Call 3).
  - `planning_item_repeat_contracts.sql`, `planning_take_turns_tick_contracts.sql`, `planning_bills_contracts.sql`, `planning_reminders_job_contracts.sql`, `planning_reminders_v2_contracts.sql`, `planning_partner_ticks_contracts.sql`, `planning_progress_history_contracts.sql` and `planning_rich_blocks_contracts.sql` stay green.
- [ ] **Step 2: Run it.** Expected: FAIL (`repeat` is an unknown key).
- [ ] **Step 3: Dump the live definitions (again for the ones Task 1 changed), write the migration and grants, apply.** Before applying, count the dated home_bills lines on attune_spec3a (open and paid). Afterwards, confirm the NOTICE numbers match.
- [ ] **Step 4: Run it and the runner.** Expected: PASS. Record the Checklist v3.1 evidence:
  - the next-due table (due, paid on, new due);
  - the net before and after each step;
  - the undo.
- [ ] **Step 5:** Leave uncommitted.

### Task 3: Choice columns and the Wedding guests

**Files:**
- Create: `supabase/migrations/20261210100200_planning_table_choice.sql`, `supabase/migrations/20261210100210_planning_table_choice_grants.sql`
- Create: `supabase/tests/planning_table_choice_contracts.sql`

**Interfaces:**
- Produces `planning_v2_validate_block`, re-created live. Its table branch:
  - The column keys gain `'options'`, and the types gain `'choice'`.
  - A `choice` column must have `options`: a JSON array of 1–12 strings, each trimmed to 1–30 chars, unique case-insensitively. Otherwise → `invalid_input {"field":"columns"}`.
  - Any other type with `options` → `invalid_input {"field":"columns"}`.
  - The other block types are unchanged. Task 4 changes this function again.
- Produces `planning_v2_rich_item_fields`, re-created live (dump again after Task 2). In its table branch, `WHEN 'choice'`: the cell must be a JSON string equal to one of the column's `options`, or JSON null.
- Produces the `planning_starter_templates` row `wedding`:
  - `version = 2`;
  - the Guests definition becomes these columns:
    - `{"key":"c0","label":"Name","type":"text","hint":"Ama Owusu"}`;
    - `{"key":"c4","label":"RSVP","type":"choice","options":["Invited","Coming","Not coming","No reply"]}`;
    - `{"key":"c5","label":"Meal","type":"choice","options":["Meat","Fish","Vegetarian","Child's meal"]}`;
    - `{"key":"c3","label":"Plus one","type":"check"}`.
  - The other blocks are unchanged: read the live `blocks` and replace only the Guests element, found by position and type.
  - Unedited templates re-seed on the next home read.
- Produces the data step `planning_v2_move_wedding_guests() RETURNS int` (kept REVOKEd; called once by the migration, with a `RAISE NOTICE` count). It acts on every live `table` block, template or not, in an entry whose category has `seed_key = 'wedding'` or `gallery_key = 'wedding'`, that has a `check` column labelled `Invited` **and** a `check` column labelled `Coming` (labels compared case-insensitively and trimmed). For each such block:
  - It adds an RSVP choice column, with the next free key, in the Invited column's position.
  - It adds a Meal choice column after it, when no column is labelled Meal.
  - It removes the Invited and Coming columns, keeping at most 12 columns. When adding Meal would pass 12, Meal is skipped and a NOTICE is raised.
  - For each live row, RSVP = `Coming` when its Coming cell is true, else `Invited` when its Invited cell is true, else no cell. The two old cells are removed from `cells`, and every other cell is untouched.
  - `version + 1` on the block and on each changed row. It runs with `planning.skip_activity = 'on'`.
  - Run twice, it returns 0, because a converted table no longer has the two check columns.
- Grants sibling: restate both re-created functions as live. The data step is REVOKEd from authenticated.

- [ ] **Step 1: Failing test.**
  - A table with a choice column `["Yes","No"]` validates through `add_planning_block`.
  - These are refused with `invalid_input {"field":"columns"}`:
    - `options` missing, empty, 13 options, a 31-char option or duplicates (`"Yes","yes"`);
    - `options` on a text column.
  - A row with `{"c1":"Yes"}` saves. `"Maybe"` → `invalid_input` with `"column":"c1"`. `null` clears it.
  - `move_keeps_every_answer`: build a v1-shaped Guests table (Name / Invited / Coming / Plus one, plus an extra "Table no." number column) with five rows: both ticks, Invited only, Coming only, neither, and an empty row. Then call `planning_v2_move_wedding_guests()`:
    - the columns are Name, RSVP, Meal, Plus one, Table no.;
    - the rows' RSVP values are Coming, Invited, Coming, none, none;
    - Plus one and Table no. cells are unchanged;
    - the row count is unchanged.
  - A Guests table that someone renamed "Coming?" (no exact pair), and a table in a non-wedding category, are untouched. A second run returns 0.
  - The wedding starter is version 2 with the four columns, and its other blocks equal the old ones.
  - `planning_v2_ensure_starters` re-seeds an unedited wedding template.
  - `planning_v2_limit`: the 500th row saves and the 501st → `limit_reached {"limit":"table_rows"}` (R1, re-pinned here).
  - The budget's table source still adds only money cells (a choice column adds nothing).
  - `planning_table_person_contracts.sql`, `planning_column_hints_contracts.sql`, `planning_budget_source_contracts.sql`, `planning_setup_contracts.sql` and `planning_personalised_starters_contracts.sql` stay green. If one pins wedding's version 1 or its columns, update that expectation and write a `Ruling:` line.
- [ ] **Step 2: Run it.** Expected: FAIL (`choice` refused).
- [ ] **Step 3: Dump the live definitions, write the migration and grants, apply.**
- [ ] **Step 4: Run it and the runner.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 4: The private-like model (`pick_list`), built once

**Files:**
- Create: `supabase/migrations/20261210100300_planning_pick_list.sql`, `supabase/migrations/20261210100310_planning_pick_list_grants.sql`
- Create: `supabase/tests/planning_pick_list_contracts.sql`

**Interfaces:**
- Produces: the `planning_blocks.block_type` CHECK gains `'pick_list'`.
- Produces `planning_v2_validate_block`, re-created live (dump again after Task 3). `pick_list` payload keys are within `['title','kind']`, and `kind` is required, in `('names','ideas')`. Otherwise → `invalid_input {"field":"payload"}`.
- Produces the table `planning_item_likes`:
  - columns: `item_id uuid NOT NULL REFERENCES planning_block_items ON DELETE CASCADE`, `user_id uuid NOT NULL REFERENCES auth.users ON DELETE CASCADE`, `liked_at timestamptz NOT NULL DEFAULT clock_timestamp()`, `PRIMARY KEY (item_id, user_id)`;
  - RLS on, no policies, no grants, **no triggers**;
  - **never** added to the realtime publication.
- Produces helper `planning_v2_like_state(p_item_id uuid) RETURNS jsonb` (STABLE, SECURITY DEFINER). With `me := auth.uid()` and the members of the item's relationship (`user_a`, `user_b`), it returns:
  - `liked_by_me`: whether a like exists for `me`;
  - `matched`: whether `me` is a member and both members (non-null and distinct) have a like;
  - `matched_at`: `greatest` of the two `liked_at` values when matched, else null.
  It never returns the partner's like alone.
- Produces `planning_v2_item_object`, re-created live (dump again after Task 2). It gains `'liked_by_me'`, `'matched'` and `'matched_at'` from the helper, for every item (false/false/null outside a `pick_list`, because likes can only be written on `pick_list` items).
- Produces `planning_v2_rich_item_fields`, re-created live (dump again after Task 3). A `WHEN 'pick_list'` branch:
  - keys within `['label','note']`;
  - `label`: trimmed, 1–120 chars, required;
  - `note`: null or trimmed 1–2000 chars, where blank → null;
  - it returns `{'text': label, 'notes': note-or-null}` (the `notes` key only when `note` is sent).
- Produces `save_planning_rich_item`, re-created live (dump again after Task 2):
  - It writes `notes` from `v_cols` (insert, and update when sent).
  - On insert into a `pick_list`, a live item in the block with the same `lower(btrim(text))` → `invalid_input {"field":"label","reason":"duplicate"}`. The same check applies on an update that changes the text, excluding `p_id`.
  - On a template entry, `pick_list` inserts are allowed (templates may carry starter names) but likes are not (below).
  - Expense audit, touch and signal are unchanged: adding or editing a name is a normal shared edit.
- Produces the trigger function `planning_pick_guard()`, `BEFORE UPDATE OF checked_at, checked_by, assigned_to, due_date, repeat_rule, reminder ON planning_block_items FOR EACH ROW`. When the item's block is a `pick_list` and any of those columns changes → `planning_v2_fail('invalid_input','{"field":"pick"}')`. Names are never ticked, assigned, dated or reminded, because a shared tick would be a visible mark.
- Produces the RPC `set_planning_item_like(p_id uuid, p_on boolean) RETURNS jsonb`. Under the block lock (`planning_v2_lock_block`, which checks membership):
  - The item must be live, its block a live `pick_list` in a non-template entry, and `p_on` not null. Otherwise `not_found` (not live or not a member) or `invalid_input {"field":"pick"}`.
  - It reads `v_before := planning_v2_like_state(p_id)`.
  - On → `INSERT … ON CONFLICT DO NOTHING`. Off → delete the caller's row.
  - It reads `v_after`. **Only when `v_before->'matched' IS DISTINCT FROM v_after->'matched'`** does it `bump_planning_signal(rel)`.
  - **It never touches the item row, the block, the entry (`planning_v2_touch_entry`), activity, the queue or the audit.**
  - It returns `{'item_id': p_id} || v_after` (the same keys whether or not the partner has liked).
- Produces `planning_v2_copy_blocks`, re-created live (dump again after Task 2). For `pick_list` blocks it also copies `notes`. Likes are never copied (a copied list starts with no hearts).
- Produces `export_bundle`, re-created live. Beside `planning_gifts` and `planning_checkins`, it adds `'planning_likes'`: the requester's own likes, `{plan title, list title, text, liked_at}`. The partner's likes are never included, and matches are not listed separately (they are just your own likes).
- Grants sibling:
  - the RPC to authenticated;
  - the helper and the trigger function REVOKEd from authenticated;
  - restate the re-created functions as live;
  - `REVOKE ALL ON planning_item_likes FROM PUBLIC, anon, authenticated`.

- [ ] **Step 1: Failing test.** Cases:
  - Adding a `pick_list` with `{"title":"Names we like","kind":"names"}` → saved. Without `kind` → refused, and so is `kind: "votes"`.
  - A saves `{label:"Esi"}` → an item with `text` Esi, `created_by` A, `liked_by_me` false, `matched` false. B saving `" esi "` → `invalid_input` with `reason = duplicate`. A note saves, and a blank note clears it.
  - The match state machine (`set_planning_item_like`):
    - A likes Esi → A sees `liked_by_me true, matched false`; B sees `liked_by_me false, matched false`.
    - B likes Esi → both see `matched true`, and `matched_at` = B's `liked_at`.
    - A un-likes → both `matched false`. A sees `liked_by_me false`; B sees `liked_by_me true`.
    - Liking twice is harmless.
  - `matched_at_is_the_later_heart`: backdate A's like to Monday and B's to Friday → `matched_at` is Friday. B un-likes and re-likes → `matched_at` is B's new time.
  - Signal: A likes (no match) → `planning_change_signals` for the relationship is unchanged. B likes (match) → bumped once. A un-likes (break) → bumped once.
  - Untouched by a like (compare before/after): the item's `version`/`updated_at`, the block's `version`/`updated_at`, the entry's `last_activity_at`/`updated_at`, `planning_activity_events`, `scheduled_notifications`, `planning_expense_events`.
  - The RPC's return has exactly the keys `item_id, liked_by_me, matched, matched_at`, for every partner state.
  - `planning_pick_guard`: a direct UPDATE of `checked_at` as a member → `invalid_input {"field":"pick"}`. `set_planning_block_item_checked` on a name → refused. `set_planning_item_cheer` → `invalid_input`. `update_planning_block_item` → `invalid_input {"field":"block_type"}`.
  - Template: a like on a template's name → `invalid_input {"field":"pick"}`.
  - Outsider: a like → `not_found`. anon has no EXECUTE. authenticated has no privilege on `planning_item_likes` (`has_table_privilege` false for SELECT, INSERT, UPDATE and DELETE). RLS is on.
  - `delete_planning_block_item` on a matched name → gone for both. `restore_planning_block_item` → the hearts are back (a soft delete keeps likes).
  - `duplicate_planning_entry` copies names and notes, with no likes.
  - `export_bundle` for A lists A's likes only. B's bundle lists B's only.
  - A deleted user's likes cascade.
  - The item limit: the 501st name → `limit_reached`.
  - Activity: adding a name records an `add` activity event (a shared list), and a like records none.
  - `planning_v2_block_item_contracts.sql`, `planning_item_cheers_contracts.sql`, `planning_wishlist_schema_contracts.sql`, `planning_wish_final_contracts.sql` and `planning_goal_checkins_contracts.sql` stay green.
- [ ] **Step 2: Run it.** Expected: FAIL (block type refused).
- [ ] **Step 3: Dump the live definitions (again where needed), write the migration and grants, apply.**
- [ ] **Step 4: Run it and the runner.** Expected: PASS. Record the Checklist v3.1 evidence: the state machine table, (A, B) × (like, unlike), with each person's view and the signal bump.
- [ ] **Step 5:** Leave uncommitted.

### Task 5: Baby names move to the pick list

**Files:**
- Create: `supabase/migrations/20261210100400_planning_baby_names.sql`, `supabase/migrations/20261210100410_planning_baby_names_grants.sql` (no client functions; the sibling REVOKEs the data step)
- Create: `supabase/tests/planning_baby_names_contracts.sql`

**Interfaces:**
- Consumes: Task 4.
- Produces the `planning_starter_templates` row `baby`:
  - `version = 2`;
  - the "Names we like" table becomes `{"type":"pick_list","payload":{"title":"Names we like","kind":"names"}}`;
  - the other blocks are unchanged (replace that element only, found by position and type).
- Produces the data step `planning_v2_move_baby_names() RETURNS int` (kept REVOKEd; called once, with a NOTICE count). It acts on every live `table` block, template or not, with at least one `text` column, in an entry whose category has `seed_key = 'baby'` or `gallery_key = 'baby'`, and whose title is `Names we like`, or which has a `check` column labelled `We both love it`. It converts the block in place: same id, `block_type = 'pick_list'`, payload `{"title": old title or "Names we like", "kind":"names"}`, `version + 1`. For each live row:
  - `text` = the first non-empty text cell, cut to 120 chars. When it was longer, the full text goes first in `notes`.
  - `notes` = every other non-empty cell, except the "We both love it" cell, as `Label: value` lines. Money is formatted as minor/10^2 and person cells as the member's first name, as R2's move did. It is capped at 2000.
  - `cells` = NULL. Rows with no non-empty cell are soft-deleted. A row with no text cell but other cells gets the text `Name`.
  - Duplicate names are kept as they are (no merge, no loss).
  - **"We both love it" ✓** (any check column with that label is true) → a like for `user_a` and for `user_b`, when both exist and the entry isn't a template. That is a match, which is what the shared tick meant.
  - The check columns' `checked_at` is not used (table rows were never ticked).
  It runs with `planning.skip_activity = 'on'`. Run twice, it returns 0.

- [ ] **Step 1: Failing test.**
  - The baby starter is version 2 with the `pick_list`, and its other blocks are unchanged.
  - Build a v1 "Names we like" table (Name / We both love it, plus an extra "Meaning" text column) with rows: Esi ✓ with meaning "Born on Sunday", Kwame unticked, an empty row, and a 150-char name. Then call `planning_v2_move_baby_names()`:
    - the block type is `pick_list`, with the same id and `kind` names;
    - Esi is matched for both, with `notes` "Meaning: Born on Sunday";
    - Kwame has no likes;
    - the empty row is deleted;
    - the long name is cut to 120 with the full text in notes.
  - A table in another category is untouched. A second run returns 0.
  - An unedited baby template re-seeds to the `pick_list`, with no likes.
  - `planning_setup_contracts.sql` and `planning_personalised_starters_contracts.sql` stay green (with `Ruling:` lines if they pin baby v1).
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Write the migration and grants, apply.** Count the live baby-category tables and rows before; confirm the NOTICE afterwards.
- [ ] **Step 4: Run it and the runner.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 6: Privacy proof — un-matched hearts never leave their owner

**Files:**
- Create: `supabase/tests/planning_pick_privacy_contracts.sql`
- Create, only if a leak is found: `supabase/migrations/20261210100500_planning_pick_privacy_fix.sql` and its `…100510_…_grants.sql`. Ledger it.

**Interfaces:**
- Consumes: Tasks 4–5.
- **The contract.** Ama (the reader) must not be able to tell, from anything she can call or receive, whether Kofi has hearted any name she hasn't hearted, or when.
  - It must hold for every client RPC that reads planning data, and for her export.
  - It must hold for the realtime signal, activity events and the notification queue.
  - It must hold for the expense audit, item/block/entry `version`, `updated_at` and `last_activity_at`, and any count.
  - The only things that may change for her are, on a name she has hearted: `matched` and `matched_at` (the later heart), plus one signal bump when a match forms or breaks.

- [ ] **Step 1: Write the test.** It should pass at once; if not, fix the leaking function and ledger it.
  - Setup: a Baby plan with a `pick_list` of 6 names, plus one plan of every other kind with a due checklist item (so the to-dos, calendar and recent reads have content).
  - `reads_identical_after_unmatched_heart`. As Ama, capture the text of each of:
    - `get_planning_entry` (the Baby plan);
    - `get_planning_home`;
    - `list_planning_entries` (the Baby category);
    - `list_planning_recent`;
    - `get_planning_summary`;
    - `list_planning_todos`;
    - `list_planning_done_todos`;
    - `list_planning_partner_ticks`;
    - `list_planning_calendar_entries` (this month);
    - `get_planning_setup`;
    - `list_planning_gallery` (both overloads);
    - `export_bundle` for Ama, minus its timestamp key;
    - `export_relationship` as Ama;
    - her `planning_change_signals` row;
    - the counts of `planning_activity_events`, `scheduled_notifications`, `planning_expense_events` and `planning_reminder_log` for the relationship.
    Then Kofi, in a separate `as_user` context: hearts 3 names Ama hasn't hearted, un-hearts one, hearts it again, and hearts and un-hearts a fourth. Re-capture as Ama: every capture is **byte-identical**.
  - Ideas kind: repeat the same with `kind = 'ideas'` (Round 7's reuse) → identical.
  - `match_reveals_only_the_match`: Ama hearts name 1, which Kofi has hearted.
    - Her `get_planning_entry` differs from before **only** at that item's `liked_by_me`, `matched` and `matched_at`. Check it with a JSON diff in SQL: walk the two objects and collect the differing paths.
    - `matched_at` = Ama's own `liked_at` (the later heart), never Kofi's earlier one.
    - The signal is bumped once.
  - `partner_like_never_in_any_object`: a recursive `jsonb_path_query` over every capture above, after Kofi's likes, finds no key named `liked_by`, `likes`, `hearts`, `like_count`, `partner_liked` or `liked_at`.
  - `matched_at` appears only on matched items.
  - Direct table access: as authenticated, `SELECT count(*) FROM planning_item_likes` → permission denied (catch `insufficient_privilege`). anon likewise.
  - Error-shape oracle: `set_planning_item_like` returns the same key set and the same `liked_by_me` value whether or not Kofi has hearted that name (it differs only in `matched`, which is the match itself).
  - Push: no `scheduled_notifications` row of any type appears for either person across the whole test.
  - Templates: the starter's template names have no likes, and liking them is refused.
  - Outsider: a third user calling `get_planning_entry` on the Baby plan and `set_planning_item_like` on its names gets `not_found`.
  - Grants: anon has no EXECUTE on `set_planning_item_like`, `planning_v2_like_state` or any of the R6 data steps.
- [ ] **Step 2: Run it and the runner.** Expected: PASS.
- [ ] **Step 3:** Leave uncommitted.

## Wave B — Client (Tasks 7–10)

### Task 7: Flag, models, repository, fake gateway and the pure maths

**Files:**
- Modify: `lib/features/planning/presentation/planning_workspace_flag.dart` (R6 providers, the same shape as R5)
- Modify: `lib/features/planning/data/planning_models.dart`:
  - `PlanningColumnType.choice`, and `PlanningTableColumn.options`;
  - `PlanningBlockType.pickList` (wire `pick_list`), `PlanningBlock.pickKind`;
  - `PlanningItem.splitPct`, `likedByMe`, `matched`, `matchedAt`, `repeatRule` on expenses, and `lastDone.dueDate`.
- Modify: `lib/features/planning/data/planning_repository.dart`, `lib/features/planning/data/planning_error.dart`
- Modify: `lib/features/planning/presentation/planning_providers.dart` (controller `setLike`, `savePick`; the `saveRichItem` field picker learns `split_pct` and `repeat`)
- Modify: `lib/features/planning/domain/planning_outbox.dart`, only if its expense-edit fold lists field keys (re-read first). `split_pct` and `repeat` must fold like `split_share_minor` and `due_date`.
- Create: `lib/features/planning/domain/planning_bills.dart`, `lib/features/planning/domain/planning_table_counts.dart`, `lib/features/planning/domain/planning_pick.dart`
- Modify: `test/features/planning/support/planning_test_app.dart` (`workspaceR6`, default true, in both helpers) and `test/features/planning/support/fake_planning_gateway.dart` (handlers for `set_planning_item_like`)
- Test: `test/features/planning/planning_r6_models_test.dart`, `test/features/planning/planning_bills_test.dart`, `test/features/planning/planning_table_counts_test.dart`, `test/features/planning/planning_pick_test.dart`

**Interfaces:**
- Produces `kPlanningWorkspaceR6Flag = 'planning_workspace_r6'`, `planningWorkspaceR6Provider` (FutureProvider<bool>) and `planningWorkspaceR6OnProvider` (Provider<bool>).
- Produces the models:
  - `PlanningTableColumn.options` (`List<String>`, empty when absent). `toJson` writes `options` only for choice columns. `fromJson` maps the type `choice`.
  - An unknown column type still maps as today (re-read the current fallback).
  - `PlanningItem.splitPct` (`int?`), `likedByMe` (`bool`, default false), `matched` (`bool`), `matchedAt` (`DateTime?`).
  - `PlanningItem.lastDone` gains `dueDate` (`DateTime?`). Re-read R1's last-done model; extend it, don't add a second one.
  - `PlanningBlock.pickKind`: `PlanningPickKind {names, ideas}` from `payload.kind` (default names).
- Produces in `planning_bills.dart` (pure):
  - `int? planningSplitShare({required int? amountMinor, int? shareMinor, int? pct})`, the exact mirror of `planning_v2_split_share`: round half up via `(amount * pct + 50) ~/ 100`, and an equal split is `amount ~/ 2`.
  - `bool planningIsRepeatingBill(PlanningItem i)` (`repeatRule?['freq'] == 'monthly'`).
  - `bool planningBillPaidThisMonth(PlanningItem i, DateTime today)`: for a repeating line, `lastDone?.dueDate` is on or after the first of `today`'s month; otherwise `i.isChecked`.
  - `String planningBillPaidLabel(PlanningItem i, {required String who})` → `MyDateFormat.join(['Paid for ${month name of lastDone.dueDate}', who])`.
- Produces in `expense_view.dart` (existing file, minimal change): `planningExpenseTotals(items, {DateTime? today})` counts a repeating line as paid when `planningBillPaidThisMonth` is true. Without `today`, it behaves as now.
- Produces in `planning_table_counts.dart` (pure):
  - `List<PlanningTableCount> planningTableCounts(List<PlanningTableColumn> cols, List<PlanningItem> rows)`. There is one group per choice column: each option in order with its count, then "No answer" for blank or unknown values, but only when it is non-zero. There is one count per check column: the ticked rows, labelled with the column's label.
  - `List<PlanningItem> planningTableFilter(rows, {String? query, ({String columnKey, String? value})? choice, String? checkKey})`. `query` matches any text cell, case- and accent-insensitively (use the existing fold helper if Planning has one; search first).
- Produces in `planning_pick.dart` (pure):
  - `({List<PlanningItem> matches, List<PlanningItem> rest}) planningPickGroups(List<PlanningItem> items, {bool mineOnly = false, String query = ''})`. Matches are sorted by `matchedAt` descending. The rest keep their order. `mineOnly` keeps only `likedByMe`.
  - `String planningPickMatchLabel(PlanningPickKind k)` → `names`: "You both love this", `ideas`: "You both liked this".
- Produces on the repository and the entry controller:
  - `setLike(itemId, bool on) → PlanningLikeState(likedByMe, matched, matchedAt)`. It patches that item in the loaded detail without a refetch, so nothing else on screen changes.
  - `savePick(blockId, {PlanningItem? existing, String id, String label, String? note})` goes through `saveRichItem`, and maps `reason: duplicate` to `PlanningPickDuplicate`.
  - `PlanningPickDuplicate` message: "That's already on the list."

- [ ] **Step 1: Failing tests.**
  - Models: a choice column with options round-trips, and a `pick_list` block parses `pickKind`. An item parses `split_pct`, `liked_by_me`, `matched`, `matched_at` and `last_done.due_date`. When they are absent, the defaults are false/null.
  - `planningSplitShare`: the same table as Task 1's `percent_rounding`, with identical expected values. Equal → `amount ~/ 2`, and a share wins over a percentage.
  - `planningBillPaidThisMonth`:
    - lastDone due 1 Dec, today 5 Dec → true;
    - due 30 Nov, today 1 Dec → false;
    - an early pay (lastDone due 1 Jan, today 28 Dec) → true;
    - a non-repeating checked line → true.
  - `planningExpenseTotals` with `today` counts a repeating paid-this-month line as paid.
  - `planningTableCounts`: 5 guests (Coming ×2, Invited, Not coming, blank) → Invited 1, Coming 2, Not coming 1, No reply 0 (shown, because it is an option), No answer 1. Plus one ticked ×1 → 1. A stale value "Maybe" counts as No answer.
  - `planningTableFilter`: by choice, by check and by query ("ama" matches "Ama Owusu", "āma" too if the fold helper exists).
  - `planningPickGroups`: matches first, newest match first; `mineOnly`; query.
  - Repository: `setLike` sends `p_id`/`p_on` and parses the state. `savePick` sends `p_fields {'label': 'Esi'}` (plus `note` when given). A duplicate error maps to `PlanningPickDuplicate`.
  - The R6 providers read the flag (override in `planningOverrides`).
- [ ] **Step 2: Run** `flutter test test/features/planning/planning_r6_models_test.dart test/features/planning/planning_bills_test.dart test/features/planning/planning_table_counts_test.dart test/features/planning/planning_pick_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement** (format the three new files). Record the Checklist v3.1 evidence for the four pure functions in the ledger.
- [ ] **Step 4: Run them and `flutter test test/features/planning`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 8: Bills that repeat, and the percent split, in the expense editor and rows

**Files:**
- Modify: `lib/features/planning/presentation/widgets/expenses_block_view.dart` (`ExpenseEditor`, the row, `_togglePaid`, `_TotalRow`)
- Test: `test/features/planning/planning_bill_repeat_view_test.dart`, `test/features/planning/planning_split_percent_view_test.dart`

**Interfaces:**
- Consumes: Task 7.
- Produces `ExpenseEditor(..., r6: bool, inBills: bool)`. `inBills` is `detail.entry.categorySeedKey == 'home_bills'`. With R6 on:
  - **Repeat:** under the due-date row, a switch row "Repeats every month" (an `InkWell` row with a `Switch`, as the details sheet's Important row does: no ListTile).
    - Default: on for a new line in Home & bills once a due date is picked; off elsewhere. An existing line shows its rule.
    - Turning it on with no due date picks today, as the server would, and shows it.
    - It sends `'repeat': {'freq': 'monthly'}` or `'repeat': null`, and only when it changed from the line's state (so an edit doesn't resend it).
  - **Split** (when split is on): the old "Split equally" switch is replaced by a `GlassSelect<_SplitMode>` with Equal / An amount / A percentage.
    - An amount shows today's "The other person's share" field.
    - A percentage shows a field "The other person's share (%)" (digits only, 0–100). Under it is a live preview, `= {money}` from `planningSplitShare`.
    - It sends `split_pct` (and no `split_share_minor`) for a percentage, `split_share_minor` for an amount, and `split_share_minor: null` for Equal. For Equal it sends `split_pct: null` only when the line had a percentage.
    - Errors: "Enter a percentage from 0 to 100".
  - R6 off: the editor is byte-for-byte as after Round 5 (the switch and the amount).
- Produces the row (R6 on):
  - A repeating line shows a small repeat glyph (`Icons.repeat_rounded`, the same as checklist rows; reuse `planning_item_meta.dart` if it has one) beside "Due {date}".
  - When `planningBillPaidThisMonth`, the row reads as paid: struck, with the paid style, and the line under it is `planningBillPaidLabel` ("Paid for December - Kofi"; "You" for me; "Someone" for a member who left).
  - Semantics: "Rent, 1,500 cedis, due 1 January, repeats monthly, paid for December".
- Produces `_togglePaid` for a repeating line (R6 on). It calls `setChecked` (which passes the shown `dueDate`, as R4 does; confirm in the controller). On success it shows the snackbar "Rent paid for November. Next due 1 Dec" with Undo, which unticks within the 10-minute window. A `noop` result shows "Already paid. Showing the latest." and refetches.
  - R6 off: today's toggle (the server still moves the line).
- Produces `_TotalRow` with `planningExpenseTotals(items, today: planningToday)`, so "Paid" includes this month's paid bills.
- No per-person sums: the block shows the total and the paid amount, as today.

- [ ] **Step 1: Failing widget tests** (`planningOverrides(..., workspaceR6: true)`, fake gateway):
  - A new line in a Home & bills plan: pick a due date → "Repeats every month" is on → Save sends `repeat {'freq':'monthly'}`.
  - In another plan → off by default.
  - Editing a line without touching the switch → no `repeat` key sent.
  - Turning it off → `repeat: null`.
  - A repeating row with `last_done.due_date` this month → "Paid for December - Kofi" and the paid style. Last month's → unpaid, with no "Paid for" line.
  - Tapping paid → `set_planning_block_item_checked` with `p_due_date`. The refetched row is due next month, and the snackbar reads "Rent paid for November. Next due 1 Dec". Undo sends the untick.
  - A `noop` reply → "Already paid. Showing the latest.".
  - Totals: 2 bills, one paid this month → Paid equals that one.
  - Percent: choose "A percentage", type 40 on 10,000 → the preview "= GH₵40.00", and Save sends `split_pct 40` and no `split_share_minor`. 101 → the error, and Save is disabled.
  - Switching back to Equal from a percentage line sends `split_share_minor: null, split_pct: null`.
  - R6 off: the old switch is shown, with no repeat row, no glyph and no "Paid for".
  - `200% text, RTL: editor Save visible, rows no overflow` (`ensureVisible`).
  - `test/features/planning` expense tests stay green, along with the guard tests (no ListTile, no raw TextField). If the dictation inventory counts fields and none is added, it stays unchanged.
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run them, `flutter test test/features/planning` and `test/architecture`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 9: Choice columns, 500 guests, counts, filter and search

**Files:**
- Modify: `lib/features/planning/presentation/widgets/table_block_view.dart` (`_ColumnsEditor`, `_RowEditor`, `_cell`, `_grid`, `build`)
- Test: `test/features/planning/planning_table_choice_test.dart`, `test/features/planning/planning_table_large_test.dart`

**Interfaces:**
- Consumes: Task 7.
- Produces in `_ColumnsEditor` (R6 on): the type `GlassSelect` gains "Choice". A choice column shows, under its name field, its options as an `AnimatedKeyedColumn` of `AppTextFormField`s (30 chars) with remove buttons, plus "Add option" (up to 12).
  - Removing an option that a row uses is disabled, with the tooltip "In use".
  - Save refuses a choice column with no options ("Add at least one option") or duplicate options ("Options must differ").
  - `planningColumnsKeepingHints` keeps `options` with the column.
  - With R6 off, there is no Choice type in the select, but an existing choice column keeps its type and options when saved, so columns are never lost.
- Produces in `_RowEditor`: a choice column is a `GlassSelect<String?>` with its options plus "No answer" (null). This works with R6 on or off (Ruling 8). A stale value is shown as an extra disabled "{value} (removed)" entry until changed.
- Produces in the grid: a choice cell is its text (`bodyMedium`), and empty cells are blank.
- Produces the **row cap fix**: "Add row" shows while `block.items.length < PlanningLimits.tableRows` (500), replacing the hard-coded 50. This is not flag-gated.
- Produces **paging** (not flag-gated): the grid builds the first 50 rows of the (filtered) list, and a "Show more" `TextButton` under the grid adds 50 at a time ("Show 50 more of 312"). The page size is per screen instance. Adding a row from the editor shows it (it extends the window when needed).
- Produces (R6 on), above the grid, when the table has any choice or check column:
  - **A counts row:** a `Wrap` of tappable chips from `planningTableCounts`, e.g. "Coming 82", "Not coming 10", "No reply 28", "Plus one 14".
    - Tapping a chip filters the grid to it, and it shows selected. Tapping it again clears it.
    - The chips are announced as "Coming, 82 guests, filter" and use `Semantics(selected:, button: true)`. Search first for a shared chip widget, as R5's check-in sheet did, and reuse it.
    - The counts always cover all rows, not just the filtered ones.
  - **Search:** with more than 20 rows, a `SearchFormField` (the universal search) filters by any text cell. It combines with the chip filter. An empty result shows "No rows match".
  - The filters are local to this device and screen, and never saved.
- Totals (money) keep summing all rows, not the filtered ones. A footnote "Totals are for all rows" shows while a filter is on.
- Copy: the counts are guests' numbers and never mention either of you.

- [ ] **Step 1: Failing widget tests.**
  - The column editor: choose Choice, add "Yes"/"No" → Save sends `update_planning_block` with `{"type":"choice","options":["Yes","No"]}`. Duplicates → the error, and nothing is sent. An option in use → remove is disabled.
  - The row editor: a choice column offers its options plus "No answer". Picking "Coming" → `save_planning_rich_item` with `cells {"c4":"Coming"}`.
  - R6 off: no Choice type in the column editor. The row editor still offers the options of an existing choice column. There is no counts row and no search.
  - `500 rows builds 50`: a table with 500 rows → exactly 50 `planning-table-row` widgets. "Show more" → 100. "Add row" is visible. With 500 rows, `limit_reached` is not hit client-side, and "Add row" is hidden at 500.
  - The counts row with the wedding fixture shows "Coming 2", "Invited 1", "Not coming 1", "No reply 0" and "No answer 1". Tapping "Coming" → 2 rows, and the counts are unchanged.
  - Search "ama" with 25 rows → only the matching rows. Combined with a chip, both apply. No match → "No rows match".
  - The money total stays the all-rows sum while filtered, with the footnote.
  - `200% text, RTL: counts wrap, editor Save visible, no overflow`.
  - `planning_table_*` tests stay green, along with `test/architecture` (no ListTile, no raw TextField). If the dictation inventory changes, write a `Ruling:` line.
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run them, `flutter test test/features/planning` and `test/architecture`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 10: The pick list — hearts that stay private until they match

**Files:**
- Create: `lib/features/planning/presentation/widgets/pick_list_block_view.dart`
- Modify: `lib/features/planning/presentation/screens/planning_entry_screen.dart` (dispatch `PlanningBlockType.pickList`; with R6 off, a read-only list; the `_isEmpty` case)
- Modify: `lib/features/planning/presentation/widgets/block_tool_tray.dart` (`planningPickTool`, offered when R6 is on, the way the Wishlist tool is offered with R2; adding it asks names or ideas via `pickPlanningLink`)
- Test: `test/features/planning/planning_pick_list_view_test.dart`

**Interfaces:**
- Consumes: Task 7.
- Produces `PickListBlockView({args, block, detail, menu})` (R6 on):
  - **Header:** the block title, and the menu. Under it, a one-line privacy note in `bodySmall`: names: "Your hearts are private. A name shows here as loved only when you both heart it."; ideas: "Your likes are private. An idea shows as liked only when you both like it." It has an info button that opens the manual topic (`BottomSheetUtils.showDocumentationBottomSheet`, as other blocks do).
  - **"You both love this"** (`planningPickMatchLabel`) section, shown only when there are matches: the matched rows, newest first, each with a filled heart in `scheme.primary`. A match newer than this device's watermark (SharedPreferences `planning_pick_seen_<blockId>`, the max `matchedAt` seen, updated when the section has been on screen) gets a small "New" label. Nothing says who hearted last.
  - **The list:** every other row, in list order. Each row has the label, an optional note line (`bodySmall`, 2 lines), and a heart `IconButton`:
    - outlined when not mine;
    - filled when mine (`scheme.primary`), with the tooltip and semantics "Loved, only you can see this", or "Love {label}" when off.
  - Above the list: "Only my hearts" (a toggle chip, local) and, with more than 20 rows, a `SearchFormField`.
  - **Add:** an `AppTextFormField` "Add a name" / "Add an idea" (120 chars, `textInputAction: done`, no dictation). Submit calls `savePick` with a new uuid kept for the field until success. `PlanningPickDuplicate` shows "That's already on the list." and keeps the text.
  - **Row tap** opens a small sheet (`BottomSheetHeader`): label, note (`AppTextFormField`, multi-line, 2000), a footer "Added by {name} - {date}" (`MyDateFormat.join`, as the details sheet does) and Save/Delete. Delete has Undo (`restoreItem`), as other rows do. Outside tap unfocuses.
  - **Heart tap** calls `setLike` (optimistic: the heart flips at once and reverts with a snackbar on error).
    - When the reply says `matched` became true, the row moves into the match section (list motion) and the petals play once (`showPetalBloom`, not while quiet or with reduce motion), with a light haptic. The snackbar reads names: "You both love Esi"; ideas: "You both liked this".
    - When a match breaks (I un-heart a matched row), the row moves back with no message.
  - Rows use `AnimatedKeyedColumn` with `ValueKey('pick-<id>')`. Swipe right deletes, as everywhere in Planning.
  - Offline: a heart needs the network (`showPlanningError` on failure, and the heart reverts). Adding names goes through the normal item path.
- **No counts anywhere:** no "12 hearts", no "Ama has hearted…", and no number in the match heading. The only number is the search result count when searching ("3 names").
- Produces the R6-off fallback in the entry screen: a `pick_list` renders its title and its labels as plain text rows (no hearts, no add, no match section). The wire type maps to `pickList` regardless of the flag.
- Produces the Insert tool "Heart privately" (`Icons.favorite_border_rounded`). Choosing it asks "What are you choosing?": "Names" / "Ideas" (`pickPlanningLink`), then adds `{"title":"Names we like" | "Ideas","kind":…}`.

- [ ] **Step 1: Failing widget tests.**
  - A list with Esi (matched, `matchedAt` now), Kwame (mine), Ama (not mine) → the "You both love this" section holds Esi with a "New" label. The list holds Kwame (filled heart) and Ama (outline). There are no digits on screen.
  - Tapping Ama's heart → `set_planning_item_like` with `p_on true`. The reply `matched false` → the heart is filled and nothing moves. The reply `matched true` → the row moves to the match section, the snackbar reads "You both love Ama", and the `petal-bloom` key appears (none with reduce motion or quiet).
  - Un-hearting a matched row → it moves back, with no snackbar.
  - An error reply → the heart reverts, with the error snackbar.
  - Add: typing "Esi" (a duplicate) → the gateway's duplicate error → "That's already on the list.", and the text is kept. A new name → `save_planning_rich_item` with `p_fields {'label':'Yaa'}`, and the field clears.
  - "Only my hearts" shows only `likedByMe` rows. Search appears at 21 rows and filters.
  - The ideas kind → "You both liked this", "Add an idea" and the ideas privacy note.
  - The row sheet: edit the note → Save sends `{'label','note'}`. Delete → `delete_planning_block_item`, and Undo → restore.
  - Insert: R6 on shows "Heart privately" → Names → `add_planning_block` with `{"title":"Names we like","kind":"names"}`. R6 off → no tool.
  - R6 off: a `pick_list` shows its labels as plain rows, with no heart buttons and no add field.
  - `200% text, RTL: hearts visible, sheet Save visible` (`ensureVisible`).
  - `test/architecture` stays green (no ListTile in the sheet, no raw TextField). The new field has no dictation; if the inventory counts plain fields, write a `Ruling:` line.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement** (format the new file).
- [ ] **Step 4: Run it, `flutter test test/features/planning` and `test/architecture`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

## Wave C — Docs and the whole round

### Task 11: User manual, flag guard, full suites, report

**Files:**
- Modify: `lib/app/documentations/user_manual/data/planning_docs.dart`. Add a `_moneyR6` guard like `_goalsR5`, and a section `planning_money_big_days` with these topics:
  - `planning_bills_repeat`;
  - `planning_split_percent`;
  - `planning_guest_list`;
  - `planning_private_hearts`.
  Also update the existing passage that says "Start the next one carries your bills into a new plan…" so that, with R6 on, it says bills now repeat by themselves. Keep the old sentence for R6 off.
- Modify: `lib/app/documentations/user_manual/data/manual_documentation_registry.dart` (each new topic → `['planning_workspace_r6']`)
- Modify: `test/app/documentations/planning_workspace_docs_test.dart`

- [ ] **Step 1: Failing test.** The topics declare their flag, and they are hidden with the flag off and shown with it on (copy the Round 5 pair). Run it and watch it fail.
- [ ] **Step 2: Write the passages.** They cover:
  - in Home & bills, a bill with a due date repeats every month; marking it paid keeps that month and moves it to next month; you're reminded the day before; Undo for a few minutes;
  - a split can be equal, an amount or a percentage of the other person's share;
  - the guest list holds up to 500 guests, with an RSVP and a meal for each, and counts you can tap to filter, plus search;
  - hearts are private: nobody, including Attune's screens, shows your heart to your partner; only names (or ideas) you both heart show as "You both love this"; a heart sends no notification; your hearts are in "Download my data".
  No counts of either person, no streaks, no "missed".
- [ ] **Step 3: Run the full suites.** Run `flutter test test/features/planning test/app/documentations test/core test/architecture` and the contracts runner. Expected: all PASS (only the 3 healing goldens may fail, and they aren't in these paths).
- [ ] **Step 4: Write the report.** Path: `.superpowers/sdd/2026-12-05-planning-workspace-round6/report.md`. It lists:
  - the migrations in order (`20261210100000/10` through `20261210100400/410`, plus `100500/510` only if Task 6 needed a fix);
  - the flag `planning_workspace_r6`;
  - the rulings;
  - the owner's to-dos:
    - deploy the migrations with the app build;
    - a two-phone check:
      - hearts on each phone, with no change on the other until a match, then "You both love this" on both;
      - pay a bill, see next month, and Undo;
      - a 40% split balance;
      - a 500-guest table at large text, with the counts filter;
    - the owner questions below.
- [ ] **Step 5:** Leave uncommitted.

## Overlaps with Rounds 1–5

- **SQL functions re-created again** (always from the live definition):
  - `planning_v2_rich_item_fields` (R5; three times here: Tasks 1, 2/3 and 4);
  - `save_planning_rich_item` (R5; Tasks 1, 2 and 4);
  - `planning_v2_item_object` (R1, R2 and R5; Tasks 1, 2 and 4);
  - `set_planning_block_item_checked` (R1 and R4, with R4's `p_due_date` noop and take turns kept);
  - `planning_v2_validate_block` (R2, R3 and R5; Tasks 3 and 4);
  - `planning_v2_copy_blocks` (R2 and R3; Tasks 1, 2 and 4);
  - `export_bundle` (R2 and R5);
  - `planning_v2_split_net` (P3; Tasks 1 and 2).
  The table CHECKs `planning_blocks.block_type` (R2 added `wishlist`) and `planning_expense_events_action_check` are re-created with added values. The starter rows `wedding` (v1→2) and `baby` (v1→2) change.
- **Read only, relied on:**
  - `planning_enqueue_reminders` (R1, R5): the bills' day-before path is unchanged;
  - `planning_next_due` (R1);
  - `update_planning_block_item` (R1, R4);
  - `delete_`/`restore_`/`move_planning_block_item`;
  - `set_planning_item_cheer` (R1);
  - `planning_v2_instantiate_blocks` and `planning_v2_ensure_starters`;
  - `export_relationship`;
  - `planning_activity_item_trg` (R5): likes never fire it, because they live in a side table.
- **Dart files shared with R1–R5:**
  - `planning_models.dart`, `planning_repository.dart`, `planning_providers.dart`, `planning_error.dart`;
  - `planning_outbox.dart` (R1; only the expense field fold, if it lists keys);
  - `expense_view.dart` (R2, R3);
  - `expenses_block_view.dart` (R1 outbox, R3 Done shopping);
  - `table_block_view.dart`, `block_tool_tray.dart` (R2);
  - `planning_entry_screen.dart` (every round);
  - `planning_workspace_flag.dart`, `planning_test_app.dart` and the fake gateway;
  - `planning_docs.dart`, `manual_documentation_registry.dart` and `planning_workspace_docs_test.dart`.
  Not touched: the details sheet, checklist view, To-dos screen, wishlist view and progress view.

## Rulings on spec ambiguities (made in this plan)

1. **"Bills repeat monthly automatically."** Expense lines take R1's repeat with one frequency, monthly. In Home & bills it is on by default as soon as a bill has a due date (the editor's switch starts on). Elsewhere it is off but available. Existing dated Home & bills lines are migrated to monthly. "Start next one" stays and carries the rule.
2. **A bill never skips a month.** Unlike a checklist repeat (which skips missed days), paying a bill moves it exactly one month on from its own due date, even when paid late. A missed month is still owed, so it stays as an overdue line with Call 1's single follow-up, not quietly skipped.
3. **The money of a repeating bill.** Paying records the month with a snapshot (amount, currency, who pays, split). The split balance counts each paid month, never the open line. A one-off line counts as today. The budget ("Monthly budget") sums the current lines, which are this month's bills. *Consequence for dev data:* an open Home & bills line with "paid by" set stops counting in the balance until it is paid. The migration reports how many.
4. **"Paid" for a repeating bill** means paid for this calendar month: the last paid month's due date is on or after the 1st. The row shows "Paid for December - Kofi". The paid total uses the same rule.
5. **The reminder** is unchanged (Call 1). Home & bills lines are reminded in the morning push the day before, once per month's due date, with one overdue follow-up. No new push.
6. **Percentage** is the other person's share, in whole percent 0–100, rounded half up per line, with one formula on the server and the client. A line has either an amount share or a percentage, never both. A percentage changes only when one is sent (or when an amount replaces it).
7. **Wedding RSVP** is one choice column with exactly Invited / Coming / Not coming / No reply. Blank means not invited yet. Meal is a choice column with editable options. Old Invited/Coming ticks become RSVP without loss. "Counts" are tappable chips per option and per yes/no column; they count guests, not either of you, so they are not a scorecard.
8. **`choice` is a generic column type** for any table. Its cells render and edit even with the flag off, because the migrated Wedding table must stay usable. Only the new column option, counts, filter and search are flagged.
9. **500 rows:** the client's leftover 50-row Add cap is fixed. The grid shows 50 rows at a time with "Show more", and counts and search cover every row. Filters are local and never saved.
10. **The private-like model** is a generic `pick_list` block (`kind` names | ideas) with a side table of likes, never stored on the item row. The list itself is shared, so both see every name and who added it (adding is suggesting, not hearting). Hearts are private. A match needs both current members. `matched_at` is the later heart, so the earlier one's time is never revealed. Round 7's Date nights ideas use `kind: 'ideas'` with no server change.
11. **Editing names:** either of you can add, edit or delete (a shared list). Edits keep hearts, so a typo fix doesn't wipe them. Duplicates (case- and space-insensitive) are refused on add or rename. Names can't be ticked, assigned, dated or cheered (a guard trigger).
12. **The old "We both love it" tick** was a shared statement, so it becomes a heart from each of you, which is a match.
13. **What a match reveals** is inherent to the model. Hearting a name tells you whether your partner already hearted it, and that is the feature. Hearting every name therefore turns all of your partner's hearts into matches. There is no cap (owner question 1).
14. **No push for a match** (No noise). The person whose heart makes the match sees petals and "You both love Esi". The partner sees the row in "You both love this" with a "New" label on their next open or live refetch (a local watermark, nothing on the server).
15. **Offline:** hearts need the network, as claims do (R2). Names use the normal item path.
16. **Copies:** "Start next one" or duplicating copies names and notes but never hearts, and copies bills with their repeat and split but never their paid months.
17. **Flag off:** the client looks as after Round 5. A `pick_list` reads as a plain list. Choice cells still work, and a repeating bill still moves on when paid (server).

## Owner questions

1. **A heart cap?** Hearting everything would reveal all of the partner's hearts as matches (inherent to any match model). Leave it uncapped (planned), or cap hearts per person per list (say 30)?
2. **Meal options** for the Wedding starter: "Meat / Fish / Vegetarian / Child's meal" (planned), or your own set? The couple can edit them either way.
3. **Show "Added by" on names?** Planned: yes, as every Planning item does (adding isn't hearting). The alternative is to hide who added a name.
