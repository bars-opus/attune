# Planning Workspace Round 7 (The rest) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:**
- **Date nights: an ideas bank with private likes.** Each Date nights category gets one shared "Date ideas" plan. It holds a Round 6 `pick_list` of kind `ideas`, so each person likes ideas privately and only matches show ("You both liked this"). No second like model is built.
- **"Surprise us"** picks one of your matches at random. "Plan this date" turns it into a new date night.
- **A log of past date nights.** It lists them newest first with the date, the place and "What we loved".
- **Trips: the itinerary is grouped by day.** Day headers read "Day 1 - Sat 14 Mar", the trip's empty days show, and undated rows come last.
- **Next visit (and any plan with a poll):** before a poll locks, the countdown shows a "Pick your dates" state that follows the poll's progress and can lock from there. Once locked it counts down, and during a date range it shows "Together now - Day 2 of 5".

**Architecture:**
- **Server, itinerary:**
  - The table payload gains an optional `group_by`, which must be the key of a `date` column. `planning_v2_validate_block` is re-created live.
  - The Trips starter goes to v4: the Itinerary gets a `date` column "Day" and `group_by`.
  - Existing tables are untouched (a text "Mon" can't become a date).
- **Server, countdown:** `lock_planning_poll` is re-created live. After it turns the poll into a Date block, it pins every countdown in the plan that has no live linked date to that block. That way the countdown counts to the locked dates even when the plan has another Date block.
- **Server, date nights:**
  - `planning_entries.purpose` (`NULL | 'date_ideas'`), with one live bank per category.
  - `get_planning_date_nights(p_category_id)` ensures the bank, the way `get_planning_home` ensures the starters: it finds it, else revives a deleted one, else creates it with 8 seeded ideas. It returns the bank's ids and `has_matches`.
  - `surprise_planning_date(p_category_id, p_skip)` returns a random matched idea, or null. It is read-only and touches nothing.
  - `list_planning_date_log(p_category_id, p_before_date, p_before_id, p_limit)`.
  - The entry object and entry summary gain `purpose`.
  - The Date nights starter goes to v3, which drops its "Ideas" link block (the bank replaces it).
- **Server, privacy:** a new proof file, `planning_date_nights_privacy_contracts.sql`. Round 6's `planning_pick_privacy_contracts.sql` capture also gains the three new reads.
- **Client:**
  - Flag `planning_workspace_r7`.
  - Models: `PlanningEntry.purpose`, `PlanningEntrySummary.purpose`, `PlanningBlock.groupBy`, `PlanningDateNights`, `PlanningDateLogRow`.
  - Repository and provider methods.
  - Pure helpers: `planningItineraryGroups`, `planningCountdownState`, `planningTripRange`.
  - Grouped table rendering in `TableBlockView`, and the countdown states in `CountdownBlockView`.
  - The Date nights header (the ideas card with Surprise us, and "Past date nights"), the Surprise sheet, the log screen, the bank's menu limits, and "Plan this date" in the pick-list row sheet of the bank.

**Tech Stack:** Flutter 3.29 / Dart 3.7, Riverpod 2.6, Supabase (Postgres plpgsql). No new jobs.

**Spec:** `docs/superpowers/specs/2026-12-04-planning-workspace-upgrade-design.md`. It covers Round 7, the Anti-goals ("No leaks", "No scorecards", "No guilt", "No noise"), the Constraints, and the "Calls made after the builder check": Call 3 means no ticks in the push and no new push, and Call 4 means no backward compatibility. Standing brief: `.superpowers/sdd/rounds-2-7-brief.md`. Round 6 reuse: `docs/superpowers/plans/2026-12-05-planning-workspace-round6.md` and `.superpowers/sdd/2026-12-05-planning-workspace-round6/` (ledger rulings, owner rulings 1–3).

## Global Constraints

- Work on `main` in the owner's working tree, on top of uncommitted Rounds 1–6. **No git commit/push/stash/reset/checkout.** Every "Commit" step means: leave it uncommitted and list the files. Ledger: `.superpowers/sdd/2026-12-05-planning-workspace-round7/progress.md`. Every deviation gets a `Ruling:` line.
- **Round 6 is in review, and its fix pass edits the tree and the database.** Do not start building until the controller says Round 6's fixes are in. Then, before Task 1:
  - Re-read Round 6's ledger and fix report for changed function names, keys and files.
  - **Re-read every live SQL definition you touch or rely on.** Run `SELECT pg_get_functiondef('public.<name>'::regproc)` (or via `pg_proc` for overloads) on attune_spec3a and dump it to `/private/tmp/claude-501/r7-live-<name>.sql` at build time. Never re-create a function from an older migration file or from this plan's description of the body. A function re-created twice in this round is dumped again before its second change.
  - The functions this round re-creates (last known writer in brackets):
    - `planning_v2_validate_block` (R6 `20261210100300`);
    - `lock_planning_poll` (P-era v2);
    - `planning_v2_entry_object` (re-read for its writer);
    - `planning_v2_entry_summary` (re-read for its writer).
  - Also read these live without changing them, and confirm each assumption next to it:
    - `planning_v2_countdown_target` and `planning_v2_countdown_date_block` follow a pinned `date_block_id` when it is a live dated Date block in the plan, else fall back to the first dated Date block by `sort_key`.
    - `planning_v2_link_to_first_date` (AFTER INSERT) and `planning_v2_link_new_dated_tool` (BEFORE INSERT) fire only on INSERT, so a lock (an UPDATE of `block_type`) never pins a countdown today.
    - `planning_enqueue_countdown_pushes` uses `planning_v2_countdown_target`, so a pin changes the day of "Today's the day" only to the locked date.
    - `vote_planning_poll` stores votes in `planning_poll_votes`; the poll's item objects carry `votes` (member ids). That is already shared with both and unchanged.
    - `set_planning_item_like`, `planning_v2_like_state`, `planning_item_likes` and the item object's `liked_by_me`/`matched`/`matched_at` (R6, after its fixes).
    - `planning_activity_item_trg` records `pick_list` items of kind `ideas` (R6 owner ruling 3) and honours `planning.skip_activity = 'on'`. `planning_activity_block_trg` likewise.
    - `create_planning_entry(p_id, p_category_id, p_title, p_use_template, p_currency)` instantiates the category template, so "Plan this date" needs no new RPC.
    - `restore_planning_entry` restores a soft-deleted non-template entry with its blocks and items; note any time limit.
    - `duplicate_planning_entry` inserts named columns, so it never copies `purpose`. If it does, ruling and fix.
    - `delete_planning_entry`, `update_planning_entry` (status) and `put_planning_entry_away` work on any entry.
    - `planning_v2_ensure_starters` re-seeds an unedited template whose `seed_version` is lower. Check `planning_v2_personalise_blocks` and the `trips`/`date_nights` starters for `fit` variants.
    - `export_bundle` lists the requester's own likes (`planning_likes`, R6) and `export_relationship` exports items with no like data.
    - Only `planning_change_signals` is in the `supabase_realtime` publication.
    - `planning_v2_rich_item_fields`' table branch validates a `date` cell as a `YYYY-MM-DD` string.
  - If any assumption no longer holds, stop, write a `Ruling:` line and adapt.
- Re-read the Dart files at build time too: `planning_models.dart`, `planning_repository.dart`, `planning_providers.dart`, `planning_workspace_flag.dart`, `planning_entry_screen.dart`, `planning_category_screen.dart`, `table_block_view.dart`, `countdown_block_view.dart`, `date_poll_block_view.dart`, `pick_list_block_view.dart`, `planning_pick.dart`, `planning_table_counts.dart`, `planning_block_motion.dart`, `planning_test_app.dart` and the fake gateway.
- SQL runs only on local `attune_spec3a` (`psql -d attune_spec3a`).
  - Contracts: `supabase/tests/planning_*contracts.sql`, in the style of `planning_pick_list_contracts.sql` (`BEGIN … ROLLBACK`, `SET LOCAL TIME ZONE 'UTC'`, users in `Africa/Accra`).
  - Fixtures: `supabase/tests/support/planning_r1_fixtures.sql`.
  - Runner: `bash .superpowers/sdd/2026-12-04-planning-workspace-round1/contracts.sh`.
- Migration timestamps are `20261211100000`+. Each migration has a `…10` `_grants` sibling:
  - REVOKE from PUBLIC and anon.
  - GRANT EXECUTE to authenticated only on client RPCs.
  - Helpers and data steps also REVOKE from authenticated.
  - Restate re-created functions' grants exactly as live (check `has_function_privilege` first).
- Pre-launch: RPCs and payloads may change shape, and existing dev data migrates without loss:
  - existing itinerary tables keep every column and cell;
  - existing date-night plans keep their "Ideas" link block (only the template changes);
  - a locked poll's history stays in the Date block's `poll_history`.
- Flag `planning_workspace_r7`: seeded `enabled = true` with `ON CONFLICT (key) DO UPDATE SET enabled = true` (as R4–R6). Read it like `planning_workspace_flag.dart`. **With the flag off, the client looks as after Round 6:**
  - the countdown is the R6 view (its "Pick a date" text);
  - a table with `group_by` renders flat, and the column editor offers no "Group by day" — but saving columns **keeps** `group_by` (fix the payload drop, below);
  - the Date nights screen has no ideas card, no Surprise and no log link, and the bank (if one exists) lists as an ordinary plan;
  - the bank's menu is the ordinary plan menu.
  - The server changes run either way: they are additive, the starters re-seed, and the lock pins the countdown.
- **No leaks (spec anti-goal, server-enforced).** A partner can never learn the other's un-matched likes through Surprise us (what it returns, can't return, its empty state, its errors, its timing of writes), the log, the bank's creation, or any other read. The full contract is in Task 5.
- **No scorecards:**
  - No count of anyone's likes, of date nights ("12 date nights"), or of days since the last one.
  - The log has no totals.
  - The countdown never says who voted or how many times; it names an option that works for the couple (`coupleLabel`), never a person's vote tally.
- **No guilt:** no "It's been 40 days since your last date night", no streaks, and no "you missed". A past visit or date shows its date and nothing else.
- **No noise:** Surprise, Plan this date, the countdown pin and the bank's creation send no push. The bank's seeding records no activity (`planning.skip_activity = 'on'`). A new date night plan is an ordinary plan creation, with today's behaviour.
- Copy rules:
  - The partner by first name (`planningFirstName`).
  - The couple by `coupleLabel(coupleNameProvider)` (placeholder "Couples"), never "both of you". "You both liked this" is the spec's own words and stays.
  - Dates via `MyDateFormat`, joined with `MyDateFormat.join`. New code never uses raw `DateFormat`; the countdown's existing `DateFormat.yMMMMEEEEd` line moves to `MyDateFormat` when R7 is on (date format standard).
  - Inline English, as the other block views are.
- UI rules:
  - `GlassMenuButton`/`GlassMenuItem`, `GlassSelect`, `AppTextFormField`, `AppButton`, `BottomSheetHeader`, `CircleAppBar` (log screen), `InfoRowWidget`, `SearchFormField`, `AppFilterChip`, `showWheelPickerSheet` for the row's day picker (as the table's date cells do today; re-read). No `ListTile` in a new sheet; no raw `TextField`.
  - `AnimatedKeyedColumn` with stable keys for grouped rows, log rows and the Surprise card's idea swap; motion tokens; reduce motion respected.
  - Outside tap unfocuses (`excludeFromSemantics`). 200% text, RTL.
- Don't touch Games, Opinions, Profile, `auth_exports.dart` or `app_router.dart` (the log screen is pushed with `Navigator`, as `_ClosedEntriesScreen` is). Don't update the 3 healing goldens.
- Checklist v3.1 evidence, recorded in the ledger, for:
  - Task 1: `group_by` validation;
  - Task 2: the pin cases;
  - Task 4: Surprise selection and the log's past rule at the local-day boundary;
  - Task 6: `planningItineraryGroups`, `planningCountdownState` and `planningTripRange`.

## Review Focus

1. **Surprise us leaks nothing.**
   - With a fixed `setseed`, Ama's sequence of 50 Surprise replies is byte-identical before and after Kofi likes ideas she hasn't liked.
   - The "no matches" reply is byte-identical whether Kofi liked nothing or everything.
   - A `p_skip` of an idea Kofi liked gives the same reply as a `p_skip` of one nobody liked.
   - Surprise writes nothing (rows, signal, events, queue, seen).
   - Pinned in Task 5: `surprise_sequence_identical`, `surprise_empty_identical` and `surprise_skip_oracle`.
2. **The bank appears once, is never lost, and its creation leaks nothing.**
   - Two calls to `get_planning_date_nights` → one bank, and the second call changes no row.
   - A deleted bank is revived with its ideas and hearts, not duplicated.
   - Its creation records no activity and leaves `last_activity_by` NULL, so there is no "new" dot naming anyone.
   - Pinned in Task 3: `one_bank_ever` and `revive_not_duplicate`.
3. **The countdown counts to the locked dates.** A plan with a Date block "Booked leave" (1 Jun) and a poll locked on 14–18 Mar → the countdown's target is 14 Mar, and its `date_block_id` is the poll block. A countdown already pinned to a live date stays as it is.
   - Pinned in Task 2: `lock_pins_unlinked_countdown` and `lock_keeps_pinned`.
4. **The itinerary groups correctly at the edges.** Rows on the trip's last day; rows before the start and after the end; undated rows; a 40-day range (no empty-day fill); RTL headers; a filter with an empty result; 50-row paging across groups.
   - Pinned in Task 6 (pure) and Task 7 (widget).
5. **Column saves keep `group_by`.** Before this round, the column editor's save sends `{title, columns}` only (`table_block_view.dart` ~L218), which would drop `group_by`. Every table payload write keeps the other keys, and removing the grouped column clears `group_by`.
   - Pinned in Task 7: `column save keeps group_by` and `removing the day column ungroups`.
6. **The log's "past" rule.** A date night is past when `coalesce(date_end, date_start) < the reader's local today`. 23:30 Accra on 14 Mar vs 00:30 → pinned at the boundary. A date night without a date is never in the log. The bank is never in the log.
   - Pinned in Task 4: `log_past_boundary`.

---

## Wave A — Server (Tasks 1–5)

### Task 1: The flag, and itinerary grouping (`group_by`)

**Files:**
- Create: `supabase/migrations/20261211100000_planning_itinerary_days.sql`, `supabase/migrations/20261211100010_planning_itinerary_days_grants.sql`
- Create: `supabase/tests/planning_itinerary_days_contracts.sql`

**Interfaces:**
- Produces the feature flag row `planning_workspace_r7`, enabled.
- Produces `planning_v2_validate_block`, re-created live. Its table branch:
  - The payload keys gain `'group_by'`.
  - `group_by` is JSON null, or a string equal to the `key` of a column in the same payload whose `type` is `'date'`. Otherwise → `invalid_input {"field":"group_by"}`.
  - Nothing else changes.
- Produces the `planning_starter_templates` row `trips`:
  - `version` + 1 (live is 3 → 4);
  - the Itinerary table element (found by position and type, as R6 did) becomes these columns:
    - `{"key":"c4","label":"Day","type":"date"}`;
    - `{"key":"c1","label":"Plan","type":"text","hint":"Beach, then dinner"}`;
    - `{"key":"c2","label":"Where","type":"text","hint":"Old town"}`;
    - `{"key":"c3","label":"Cost","type":"money"}`.
  - Its payload gains `"group_by":"c4"`.
  - Every other block is byte-identical to the live one.
  - If a gallery template `trips` exists by build time, give it the same blocks (R6's S7 invariant). Today the gallery keys are baby, moving_house, next_visit and wedding.
- **No data step:** existing itinerary tables keep their text "Day" column. A couple can add a Date column and turn on grouping (Task 7).
- Grants: restate `planning_v2_validate_block` as live.

- [ ] **Step 1: Failing test.** Cases:
  - A table with a date column `c4` and `group_by: "c4"` saves via `add_planning_block` and `update_planning_block`.
  - `group_by: null` saves.
  - These are refused with `invalid_input {"field":"group_by"}`:
    - `group_by: "c1"`, where c1 is a text column;
    - `group_by: "c9"`, a missing column;
    - `group_by: 4`, a non-string;
    - an update that removes the date column but keeps `group_by`.
  - Rows with `{"c4":"2026-03-14"}` save. `"14/03"` → `invalid_input` (R1 date-cell rule, re-pinned).
  - The trips starter is at its new version with the four columns and `group_by`, and its other blocks equal the old ones.
  - `planning_v2_ensure_starters` re-seeds an unedited trips template to the new blocks.
  - `duplicate_planning_entry` copies `group_by` (the payload is copied).
  - The budget's table source still sums only money cells.
  - The flag row exists and is enabled.
  - `planning_table_choice_contracts.sql`, `planning_table_person_contracts.sql`, `planning_column_hints_contracts.sql`, `planning_setup_contracts.sql` and `planning_personalised_starters_contracts.sql` stay green. If one pins trips v3, update it with a `Ruling:` line.
- [ ] **Step 2: Run** `psql -d attune_spec3a -v ON_ERROR_STOP=1 -f supabase/tests/planning_itinerary_days_contracts.sql`. Expected: FAIL (`group_by` is an unknown key).
- [ ] **Step 3: Dump the live definitions, write the migration and grants, apply both.**
- [ ] **Step 4: Run it and the runner.** Expected: PASS. Record the Checklist v3.1 evidence: the validation table (input → result).
- [ ] **Step 5:** Leave uncommitted; list the files.

### Task 2: Locking a poll pins the countdown

**Files:**
- Create: `supabase/migrations/20261211100100_planning_poll_pins_countdown.sql`, `supabase/migrations/20261211100110_planning_poll_pins_countdown_grants.sql`
- Create: `supabase/tests/planning_countdown_poll_contracts.sql`

**Interfaces:**
- Produces `lock_planning_poll`, re-created live. Keep every live line. Only one addition, after the block becomes `date`:
  - Under `planning.skip_activity = 'on'` (restored after), every live `countdown` block in the same entry whose `payload.date_block_id` is absent, not a uuid, or not a live `date` block of this entry gets `payload || {"date_block_id": p_block_id}`, `version + 1`.
  - A countdown pinned to another live Date block is left alone.
  - The touch and signal are unchanged (one bump).
- **No change** to `planning_v2_block_computed`. The client reads the poll from the loaded plan (Task 8).
- Grants: restate `lock_planning_poll` as live.

- [ ] **Step 1: Failing test.** It uses a Next visit–shaped plan (countdown, poll "When works?", dual clock), built with `planning_v2_instantiate_blocks` from the live `next_visit` starter or gallery blocks.
  - Before the lock: the countdown's `computed.target_date` is null, and `date_block_id` is null.
  - Two options: 14–18 Mar (both vote) and 1–3 Apr (Kofi only).
  - Locking 1–3 Apr → `invalid_input {"field":"votes"}` (unchanged).
  - `lock_pins_unlinked_countdown`:
    - The plan also has a Date block "Booked leave" (1 Jun) sorted **before** the poll. Lock 14–18 Mar.
    - The countdown's `payload.date_block_id` = the poll block id, and `computed.target_date` = 14 Mar. Without the pin, the fallback would give 1 Jun; assert that too, by computing it before the lock with the poll removed.
    - The countdown's `version` + 1.
    - The activity events for the lock are as before (count unchanged vs a lock without a countdown in the plan).
  - `lock_keeps_pinned`: a second countdown pinned to "Booked leave" stays pinned to it.
  - `planning_enqueue_countdown_pushes(p_now)` at 08:30 Accra on 14 Mar queues "Today's the day" once per member. On 1 Jun it queues nothing for the pinned countdown, but does for the second countdown.
  - The poll history is kept in the Date block's payload.
  - `planning_v2_block_item_contracts.sql` and the poll contracts (grep `lock_planning_poll` in `supabase/tests`) stay green.
- [ ] **Step 2: Run it.** Expected: FAIL (the countdown is not pinned).
- [ ] **Step 3: Dump the live definition, write the migration and grants, apply.**
- [ ] **Step 4: Run it and the runner.** Expected: PASS. Record the Checklist v3.1 evidence: the pin table (countdown state before → after).
- [ ] **Step 5:** Leave uncommitted.

### Task 3: The Date ideas bank

**Files:**
- Create: `supabase/migrations/20261211100200_planning_date_ideas.sql`, `supabase/migrations/20261211100210_planning_date_ideas_grants.sql`
- Create: `supabase/tests/planning_date_ideas_contracts.sql`

**Interfaces:**
- Produces the column `planning_entries.purpose text NULL CHECK (purpose IS NULL OR purpose = 'date_ideas')`, the CHECK `planning_purpose_not_template CHECK (purpose IS NULL OR NOT is_template)`, and the index `planning_entries_one_date_bank UNIQUE (category_id) WHERE purpose = 'date_ideas' AND deleted_at IS NULL`.
- Produces `planning_v2_entry_object` and `planning_v2_entry_summary`, re-created live, each gaining `'purpose', e.purpose`.
- Produces helper `planning_v2_date_idea_seeds() RETURNS text[]` (IMMUTABLE): "Picnic in the park", "Cook something new together", "Sunset walk", "Movie night at home", "Try a new restaurant", "Dance class", "Stargazing", "Game night".
- Produces helper `planning_v2_date_bank(p_category_id uuid) RETURNS uuid` (the entry id; SECURITY DEFINER; REVOKEd from authenticated). Under `pg_advisory_xact_lock(hashtext('planning_date_bank'), hashtext(p_category_id::text))`:
  1. The live bank → return it.
  2. Else the most recently deleted bank in the category → `restore_planning_entry(id)` (re-read live; if it refuses, e.g. a time limit, go to 3 and clear the old row's `purpose`) → return it.
  3. Else create it under `planning.skip_activity = 'on'`:
     - an entry `{title 'Date ideas', purpose 'date_ideas', created_by NULL, last_activity_by NULL, currency = the category template's currency or the relationship's planning default; re-read create_planning_entry}`;
     - one `pick_list` block `{"title":"Date ideas","kind":"ideas"}`;
     - one item per seed, written as `save_planning_rich_item` would (`text`, `created_by NULL`, sort keys via `planning_even_keys`).
     It does not bump the signal (the caller's read returns the result; the partner sees the bank on their next read). Ruling if the live code needs a bump for caches.
- Produces the RPC `get_planning_date_nights(p_category_id uuid) RETURNS jsonb`:
  - Member check via `planning_v2_actor`. The category must be live with `seed_key = 'date_nights'`, else `invalid_input {"field":"category"}`; a non-member gets `not_found`.
  - It calls `planning_v2_date_bank`.
  - It returns `{'ideas_entry_id', 'ideas_block_id' (the first live pick_list block of the bank, or null if the couple deleted it), 'has_matches'}`. `has_matches` = any live item in that block with `planning_v2_like_state(id)->>'matched' = 'true'`.
- Produces the `planning_starter_templates` row `date_nights`: `version` + 1 (2 → 3). The `link` block labelled "Ideas" is removed, and every other block is byte-identical.
- Grants:
  - `get_planning_date_nights` to authenticated;
  - the helpers REVOKEd from authenticated;
  - restate both re-created functions as live.

- [ ] **Step 1: Failing test.** Cases:
  - `one_bank_ever`:
    - Kofi calls `get_planning_date_nights` → a bank entry with `purpose 'date_ideas'`, one `pick_list` of kind ideas, and 8 items with `created_by` NULL. `has_matches` false.
    - Ama calls it → the same ids. Snapshot every planning row of the relationship before and after this second call: byte-identical.
  - The bank creation recorded no `planning_activity_events`, no `scheduled_notifications` and no signal bump. `last_activity_by` is NULL.
  - Ama's entry summary for the bank has `has_new` false.
  - `revive_not_duplicate`: Kofi likes an idea and Ama likes it (match). `delete_planning_entry(bank)`. `get_planning_date_nights` → the same entry id, back with its 8 ideas, and the match intact (`has_matches` true).
  - The unique index: a direct second insert of a live bank in the same category fails.
  - A non-date-nights category → `invalid_input {"field":"category"}`. An outsider → `not_found`. anon has no EXECUTE.
  - The entry object and summary carry `purpose` (null on ordinary plans).
  - `duplicate_planning_entry(bank)` → a copy with `purpose` NULL, its ideas, and no likes.
  - `create_planning_entry(…, use_template true)` in Date nights → the new plan has no "Ideas" link block once the template has re-seeded. An existing date-night plan still has its link.
  - The `date_nights` starter is v3 and its other blocks equal the old ones.
  - `planning_pick_list_contracts.sql`, `planning_v2_entry_contracts.sql`, `planning_setup_contracts.sql` and `planning_personalised_starters_contracts.sql` stay green. If a test pins the entry-object or summary key lists, add `purpose` with a `Ruling:` line.
- [ ] **Step 2: Run it.** Expected: FAIL (the function does not exist).
- [ ] **Step 3: Dump the live definitions, write the migration and grants, apply.** Count the `date_nights` categories on attune_spec3a (2 today) and confirm that no bank exists until a call is made.
- [ ] **Step 4: Run it and the runner.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 4: Surprise us and the date-night log

**Files:**
- Create: `supabase/migrations/20261211100300_planning_date_surprise_log.sql`, `supabase/migrations/20261211100310_planning_date_surprise_log_grants.sql`
- Create: `supabase/tests/planning_date_surprise_log_contracts.sql`

**Interfaces:**
- Produces the RPC `surprise_planning_date(p_category_id uuid, p_skip uuid DEFAULT NULL) RETURNS jsonb` (VOLATILE, SECURITY DEFINER):
  - It uses the same category and member checks as `get_planning_date_nights`. It calls **no** ensure: with no live bank, it returns `{'idea': null}`.
  - Candidates are the live items of the bank's live `pick_list` blocks where `planning_v2_like_state(i.id)->>'matched' = 'true'`, ordered by `i.id`.
  - When there is more than one candidate, `p_skip` is removed from them. `p_skip` is otherwise ignored, whatever it is (unknown, unmatched or foreign id): no error, so it is never an oracle.
  - It picks `candidates[1 + floor(random() * n)]` and returns `{'idea': planning_v2_item_object(id)}`, or `{'idea': null}` with none.
  - **It writes nothing**: no row, signal, seen, activity or queue.
- Produces the RPC `list_planning_date_log(p_category_id uuid, p_before_date date, p_before_id uuid, p_limit int) RETURNS jsonb`:
  - It uses the same checks. Both cursor parts are null or both are set, else `invalid_input {"field":"cursor"}`. The limit is clamped to 1–100 (default 30).
  - Rows are the entries in the category that are live, `NOT is_template` and `purpose IS NULL`, any status, whose **first dated Date block** (the same `ORDER BY sort_key, id` rule as `planning_v2_entry_summary`) has `coalesce(date_end, date_start) < planning_v2_local_today(auth.uid())`.
  - They are ordered by `date_start DESC, id DESC`, keyset by `(date_start, id) < (p_before_date, p_before_id)`.
  - Each row is `{'entry_id', 'title', 'status', 'date_start', 'date_end', 'place_name', 'loved'}`:
    - `place_name`: the first live `place` block's `payload->>'name'`, or null;
    - `loved`: the `plain_text` of the first live `text` block whose `plain_text` starts with "What we loved" (case-insensitive), with that first line removed, trimmed, cut to 200 code points; null when empty.
  - It returns `{'rows': [...], 'next_cursor': {'date','id'} | null}`.
  - No counts, no totals, no likes.
- Grants: both RPCs to authenticated.

- [ ] **Step 1: Failing test.** Cases (Accra users):
  - Surprise:
    - With no bank → `{"idea":null}`, and no bank is created.
    - With the bank and no matches → `{"idea":null}`.
    - One match (Esi-style "Picnic") → it is always returned, even with `p_skip` = that id.
    - Three matches, `SELECT setseed(0.42)`, 300 calls → every reply's id is in the match set, and each match appears at least 60 times (a coarse uniformity check, deterministic under the seed).
    - With `p_skip` = match A, 100 calls → never A.
    - Kofi-only liked ideas are never returned to either person (300 calls each).
    - Rows, signal, events, queue and `planning_entry_seen` are byte-identical across 50 calls.
  - The log (local today is computed from `planning_v2_local_today`):
    - Plans dated yesterday, 10 days ago (a range ending yesterday), today, tomorrow and undated, plus the bank → the log lists yesterday, then 10 days ago (by `date_start DESC`). Today, tomorrow, undated and the bank are absent.
    - `log_past_boundary`: a plan dated D. At 23:30 Accra on D (`SET LOCAL` a `now()` seam, as `planning_reminders_job_contracts.sql` does; else read local today and build dates from it) it is absent. On D + 1 it is present.
    - `place_name` and `loved`: "What we loved\nThe jollof" → "The jollof". A renamed heading → `loved` null.
    - Paging: limit 1 → `next_cursor`, and the second page has the next row.
    - A done plan is included. A deleted plan is not.
  - An outsider gets `not_found` from both RPCs. anon has no EXECUTE.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Write the migration and grants, apply.**
- [ ] **Step 4: Run it and the runner.** Expected: PASS. Record the Checklist v3.1 evidence: the per-candidate pick counts under the seed, the skip rule table, and the log boundary table (local time → in/out).
- [ ] **Step 5:** Leave uncommitted.

### Task 5: Privacy proof — Surprise, the bank and the log never reveal an unmatched like

**Files:**
- Create: `supabase/tests/planning_date_nights_privacy_contracts.sql`
- Modify: `supabase/tests/planning_pick_privacy_contracts.sql`. Its `pg_temp.capture` gains `get_planning_date_nights`, `list_planning_date_log` and a seeded `surprise_planning_date` sequence for the fixture's Date nights category (call `get_planning_date_nights` once in setup, before the first capture). Re-read the file after Round 6's fixes first.
- Create, only if a leak is found: `supabase/migrations/20261211100400_planning_date_privacy_fix.sql` and its `…100410_…_grants.sql`. Ledger it.

**Interfaces:**
- Consumes: Tasks 3–4 and R6's like model.
- **The contract.** Ama must not be able to tell, from anything she can call or receive, whether Kofi has liked an idea she hasn't liked, or when.
  - It must hold for Surprise's result, its skip behaviour, its empty state and its effects; for the bank's read, creation and revival; for the log; and for everything R6 already covers.
  - The only things that may change for her are a match (R6) and, through it, `has_matches` and the Surprise candidate set.

- [ ] **Step 1: Write the test.** It should pass at once; if not, fix the leaking function and ledger it. It reuses R6's `capture`/`jdiff` helpers, copied into this file (pg_temp functions don't cross files).
  - Setup: the Date nights category, its bank (8 seeded ideas plus 2 added by Kofi), one past date night (with a place and "What we loved") and one upcoming.
  - `surprise_sequence_identical`: as Ama, `setseed(0.42)` then 50 × `surprise_planning_date(cat, NULL)` → sequence S1, with one match formed beforehand so the sequence is non-null. Kofi then likes 4 ideas Ama hasn't liked, un-likes one, and re-likes it. As Ama, `setseed(0.42)` and 50 calls → S2. S1 = S2, byte for byte.
  - `surprise_empty_identical`: in a fresh bank with no likes, Ama's reply R0 is captured. After Kofi likes every idea → R1. After Ama likes 3 ideas Kofi hasn't → R2. Then R0 = R1 = R2 = `{"idea":null}`.
  - `surprise_skip_oracle`: with one match M and Kofi-only-liked K, compare Ama's reply for `p_skip = K` with `p_skip = U`, an idea nobody liked, under the same seed: equal. A foreign item id and a random uuid also give the same reply and no error.
  - `surprise_never_picks_unmatched`: over 300 calls each for Ama and Kofi, no reply is K or any one-sided idea.
  - `surprise_writes_nothing`: the full R6 capture (rows, signal, events, queue, audit, reminder log) is byte-identical across 50 Surprise calls by each person.
  - `bank_read_identical`: Ama's `get_planning_date_nights` reply is byte-identical before and after Kofi's unmatched likes. `has_matches` changes only when a match forms or breaks.
  - `bank_creation_reveals_nothing`: a bank created by Kofi's call vs one created by Ama's call (two fresh relationships in one transaction) → identical entry/block/item rows apart from ids and timestamps. `created_by`/`last_activity_by` are NULL in both, and there are no events.
  - `log_identical`: Ama's `list_planning_date_log` is byte-identical before and after Kofi's likes. Recursively, no key named `liked_by`, `likes`, `hearts`, `like_count`, `partner_liked`, `liked_at`, `liked_by_me` or `matched` appears in any log row.
  - `export`: after Kofi's likes, Ama's `export_bundle` (minus `generated_at`) is unchanged. Kofi's lists his bank likes under `planning_likes`. `export_relationship` carries the bank's ideas with no like data.
  - The R6 file with the new captures: still PASS (names and ideas kinds).
  - Grants: anon has no EXECUTE on the three new RPCs or the two helpers. authenticated has none on the helpers.
- [ ] **Step 2: Run both files and the runner.** Expected: PASS.
- [ ] **Step 3:** Leave uncommitted.

## Wave B — Client (Tasks 6–9)

### Task 6: Flag, models, repository, fake gateway and the pure helpers

**Files:**
- Modify: `lib/features/planning/presentation/planning_workspace_flag.dart` (R7 providers, the same shape as R6)
- Modify: `lib/features/planning/data/planning_models.dart`:
  - `PlanningEntry.purpose`, `PlanningEntrySummary.purpose` (+ `copyWith`), `PlanningBlock.groupBy` (from `payload.group_by`);
  - new `PlanningDateNights` and `PlanningDateLogRow` / `PlanningDateLogPage`.
- Modify: `lib/features/planning/data/planning_repository.dart`, `lib/features/planning/presentation/planning_providers.dart`
- Create: `lib/features/planning/domain/planning_itinerary.dart`, `lib/features/planning/domain/planning_countdown.dart`
- Modify: `test/features/planning/support/planning_test_app.dart` (`workspaceR7`, default true, in both helpers) and `test/features/planning/support/fake_planning_gateway.dart` (handlers for `get_planning_date_nights`, `surprise_planning_date` and `list_planning_date_log`, each returning a Map)
- Test: `test/features/planning/planning_r7_models_test.dart`, `test/features/planning/planning_itinerary_test.dart`, `test/features/planning/planning_countdown_state_test.dart`

**Interfaces:**
- Produces `kPlanningWorkspaceR7Flag = 'planning_workspace_r7'`, `planningWorkspaceR7Provider` (FutureProvider<bool>) and `planningWorkspaceR7OnProvider` (Provider<bool>).
- Produces `bool PlanningEntry.isDateBank` (`purpose == 'date_ideas'`), and the same on the summary.
- Produces in `planning_itinerary.dart` (pure):
  - `({DateTime start, DateTime end})? planningTripRange(PlanningEntryDetail d)`: the Date block a countdown counts to (`countdownDateBlockId`), else the first Date block with `dateStart` in block order; end = `dateEnd ?? dateStart`.
  - `List<PlanningItineraryDay> planningItineraryGroups(List<PlanningItem> rows, {required String dayKey, ({DateTime start, DateTime end})? trip, bool fillEmptyDays = true})`. `PlanningItineraryDay {DateTime? day, int? dayNumber, List<PlanningItem> rows}`:
    - Groups rows by their `cells[dayKey]` date, ascending. Rows keep list order inside a day.
    - `dayNumber` = days since `trip.start` + 1 when the day is within the trip, else null.
    - When `fillEmptyDays` is set and the trip spans ≤ 31 days, every day of the trip appears, even with no rows.
    - Undated rows (or unparseable dates) form a last group with `day == null`.
  - `String planningItineraryHeader(PlanningItineraryDay g)`: "Day 1 - Sat 14 Mar" (`MyDateFormat.join`), "Sat 14 Mar" outside the trip, or "No day yet".
- Produces in `planning_countdown.dart` (pure): a `sealed class PlanningCountdownState` with:
  - `noDate()`;
  - `pickDates(PlanningBlock poll, PlanningItem? ready, PlanningPollStage stage)`, where `PlanningPollStage {empty, voting, ready}`;
  - `counting(int days, DateTime target)`;
  - `together(int dayNumber, int totalDays)`;
  - `past(int daysAgo, DateTime target)`.
  It is produced by `planningCountdownState(PlanningBlock countdown, PlanningEntryDetail d, List<String> memberIds, DateTime today)`:
  - target null + a live `datePoll` block (first in order) → `pickDates`:
    - `empty` with no options;
    - `ready` with the first option (list order) that every member voted for;
    - else `voting`.
  - target null, no poll → `noDate`.
  - Otherwise, with the counted Date block's range: `today < start` → `counting`; `start ≤ today ≤ end` and `end > start` → `together(today - start + 1, end - start + 1)`; `today == start` with no range → `counting(0)` ("Today", as now); `today > end` → `past`.
  - It never reads who voted beyond "every member", so it is never a per-person count.
- Produces on the repository and providers:
  - `getDateNights(categoryId) → PlanningDateNights`;
  - `surpriseDate(categoryId, {String? skip}) → PlanningItem?`;
  - `listDateLog(categoryId, {cursor, limit}) → PlanningDateLogPage`;
  - `planningDateNightsProvider` (family by category id; invalidated on the change signal like the entries list; re-read how `planningEntriesProvider` listens);
  - `planningDateLogProvider` (paged, with the same load-more shape as entries).
  - Errors map through the existing `_call` mapping.

- [ ] **Step 1: Failing tests.**
  - Models: `purpose` parses on the entry and summary. `groupBy` parses, and is null when absent.
  - `PlanningDateNights` and the log page parse, including a null `loved`/`place_name` and the cursor.
  - `planningItineraryGroups`:
    - trip 14–16 Mar with rows on 14, 16 (×2, order kept), 20 Mar and undated → days 14 (Day 1), 15 (Day 2, empty), 16 (Day 3), 20 (no number), "No day yet";
    - a 40-day trip → no empty days;
    - no trip → dated groups only, with no numbers;
    - `fillEmptyDays: false` → no empty days;
    - a bad date string → undated.
  - `planningItineraryHeader` in RTL is the same string (layout handles direction).
  - `planningCountdownState` (today 10 Mar):
    - no poll and no date → `noDate`;
    - a poll with 0 options → `pickDates/empty`;
    - one option voted by one member → `voting`;
    - one voted by both → `ready` with that option;
    - target 14 Mar single day → `counting(4)`;
    - target 10 Mar single day → `counting(0)`;
    - 8–12 Mar → `together(3, 5)`;
    - 1–5 Mar → `past(5)`;
    - a single day 9 Mar → `past(1)`.
  - `planningTripRange` prefers the countdown's date block over the first Date block.
  - Repository: each RPC sends the right params (`p_category_id`, `p_skip`, the cursor pair, `p_limit`) and parses `{"idea":null}` → null.
  - The R7 providers read the flag (override in `planningOverrides`).
- [ ] **Step 2: Run** `flutter test test/features/planning/planning_r7_models_test.dart test/features/planning/planning_itinerary_test.dart test/features/planning/planning_countdown_state_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement** (format only the new files). Record the Checklist v3.1 evidence for the three pure functions.
- [ ] **Step 4: Run them and `flutter test test/features/planning`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 7: The itinerary grouped by day

**Files:**
- Modify: `lib/features/planning/presentation/widgets/table_block_view.dart`
- Test: `test/features/planning/planning_itinerary_view_test.dart`

**Interfaces:**
- Consumes: Task 6.
- **Payload fix (not flag-gated, a bug fix):** every table payload write (the column editor's save at ~L218, and any title edit; grep `updateBlockPayload` in the file) sends `{...block.payload, 'title': …, 'columns': …}`, so `group_by` and future keys survive.
  - When the new columns no longer contain the `group_by` key as a date column, the write sets `'group_by': null`.
  - Flag off keeps `group_by` too.
- Produces in `_ColumnsEditor` (R7 on): when the table has a `date` column, a "Group by day" switch row (an `InkWell` row with a `Switch`, no ListTile), with a `GlassSelect` of the date columns when there is more than one. It sends `group_by`.
- Produces the grouped grid (R7 on and `block.groupBy` names a live date column):
  - The rows to show (after R6's chip filter and search) go through `planningItineraryGroups`, with `trip: planningTripRange(detail)` and `fillEmptyDays` only when no filter or search is active.
  - Each group gets a header (`titleSmall`, `planningItineraryHeader`, `Semantics(header: true)`) followed by its rows, as in the flat grid.
  - Under each dated group there is an "Add to this day" `TextButton`. It opens the row editor with the day cell prefilled and inserts after that group's last row (`p_after_id`); in an empty group, after the previous non-empty group's last row.
  - Paging (R6's 50-row window) applies to the rows in group order. Headers don't count, and an empty day shows only when it falls inside the window's date span.
  - Headers and rows share one `AnimatedKeyedColumn` (keys `day-<yyyy-mm-dd|none>`, `planning-table-row-<id>`), so a row whose day changes glides to its group.
  - Totals stay all-rows (R6).
- R7 off, or no `group_by` → today's flat grid.

- [ ] **Step 1: Failing widget tests** (`planningOverrides(..., workspaceR7: true)`, fake gateway):
  - A trip with dates 14–16 Mar and rows on 14 and 16 → headers "Day 1 - Sat 14 Mar", "Day 2 - Sun 15 Mar" (empty, with "Add to this day") and "Day 3 - Mon 16 Mar", then the undated "No day yet" group last.
  - "Add to this day" on Day 2 → the row editor's Day shows 15 Mar → Save sends `cells {"c4":"2026-03-15"}` and `p_after_id` = the last row of Day 1.
  - `column save keeps group_by`: rename a column → `update_planning_block` payload still has `group_by: "c4"` (both R7 on and off).
  - `removing the day column ungroups`: delete c4 → the payload has `group_by: null`.
  - "Group by day" on a plain table with a date column → sends `group_by`.
  - R6 search "beach" → only matching rows, with their headers and no empty days.
  - R7 off → a flat grid, with no headers and no switch.
  - `200% text, RTL: headers wrap, Add visible, no overflow`.
  - The `planning_table_*` tests and `test/architecture` stay green.
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run them, `flutter test test/features/planning` and `test/architecture`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 8: The countdown's "Pick your dates" state

**Files:**
- Modify: `lib/features/planning/presentation/widgets/countdown_block_view.dart`
- Modify, only if it has no way to scroll to a block: `lib/features/planning/presentation/widgets/planning_block_motion.dart` or `planning_entry_screen.dart`. Search first for an existing block key or `ensureVisible` helper (`planning_block_motion.dart` L62, `planning_doc_scope.dart`) and reuse it.
- Test: `test/features/planning/planning_countdown_view_test.dart`

**Interfaces:**
- Consumes: Task 6 (`planningCountdownState`).
- Produces `CountdownBlockView` (R7 on), one layout per state:
  - `pickDates/empty`: headline "Pick your dates" (`headlineSmall`, `scheme.outline`), the line "Suggest a few dates in {poll title} and the countdown starts.", and a "Go to {poll title}" `TextButton` that scrolls to the poll.
  - `pickDates/voting`: the same headline, and the line "Mark the dates that work for you in {poll title}." with the same button.
  - `pickDates/ready`: the headline "{range} works for {coupleLabel}" (`formatPlanningRange`), the line "Lock it in and the countdown starts.", and an `AppButton` "Lock it in" that calls the same controller `lockPoll` the poll uses (errors via `showPlanningError`). A light haptic on success; the view then counts.
  - `counting`: today's big number ("Today" on 0), with the date under it via `MyDateFormat` (replacing `DateFormat.yMMMMEEEEd` when R7 is on).
  - `together`: "Together now" (`headlineMedium`, `scheme.primary`) and "Day 2 of 5" under it. No petals; it is calm.
  - `past`: today's "{n} days ago" with its date, and nothing else.
  - `noDate`: today's "Pick a date" / "Add a date…" text.
  - "Counts to" and the date picker row stay as they are.
- Semantics: the whole state is one merged label, e.g. "Countdown. Pick your dates. Mark the dates that work for you in When works?".
- R7 off → the R6 view, byte-for-byte.

- [ ] **Step 1: Failing widget tests.**
  - A Next visit fixture with an empty poll → "Pick your dates" and "Go to When works?". Tapping it scrolls (the poll's title becomes visible in a tall plan).
  - One vote → the voting line.
  - Both voted on 14–18 Mar → "14–18 Mar works for Kofi & Ama" (the `coupleNameProvider` override). "Lock it in" → `lock_planning_poll` with that block and item. With the refetched plan (the poll is now a Date block and the countdown is pinned) → "4 days" "to go".
  - The couple name falls back to the "Couples" placeholder when unset.
  - 8–12 Mar with today 10 Mar → "Together now", "Day 3 of 5".
  - A past single day → "1 day ago" and no other text.
  - There are no digits for votes anywhere on the countdown.
  - R7 off → "Pick a date" / "Lock a date in the poll and the countdown starts.".
  - `200% text, RTL: Lock it in visible, no overflow`.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it, `flutter test test/features/planning` and `test/architecture`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 9: Date nights — the ideas card, Surprise us, the log, and the bank's limits

**Files:**
- Modify: `lib/features/planning/presentation/screens/planning_category_screen.dart`:
  - with R7 on and `seedKey == 'date_nights'`: a header sliver with `_DateIdeasCard` and the "Past date nights" row;
  - bank summaries are filtered out of the list (`isDateBank`);
  - `_DateLogScreen` is pushed with `Navigator`, as `_ClosedEntriesScreen` is.
- Create: `lib/features/planning/presentation/widgets/date_surprise_sheet.dart`
- Modify: `lib/features/planning/presentation/screens/planning_entry_screen.dart`. For a bank (`entry.isDateBank`, R7 on), the entry menu has no Done, Put away or Start next one, and the delete action is hidden (find where delete lives; `planning_entry_actions.dart` has `_EntryAction.delete` for list rows — hide it there too, for bank summaries).
- Modify: `lib/features/planning/presentation/widgets/pick_list_block_view.dart`. In the row sheet, when the entry is the bank and R7 is on: a "Plan this date" button.
- Test: `test/features/planning/planning_date_nights_view_test.dart`

**Interfaces:**
- Consumes: Tasks 6 and 3–4.
- Produces `_DateIdeasCard` (watches `planningDateNightsProvider(category.id)`):
  - Title "Date ideas", and the line "Like ideas privately. Only the ones you both like show as matches." (spec words: "You both liked this" is the match label).
  - Buttons:
    - "Surprise us" (`AppButton`, `Icons.casino_outlined`), enabled only when `hasMatches`. When disabled, the hint reads "When you both like an idea, Surprise us can pick one." The hint is the same whatever the partner has liked: it depends only on `hasMatches`.
    - "See ideas" opens the bank plan (the same route as any entry).
  - Loading uses the existing skeleton style. An error is a quiet inline retry, and the list still shows.
- Produces `showDateSurpriseSheet(context, ref, {categoryId, relationshipId})` (`BottomSheetHeader`, glass, no ListTile):
  - On open it calls `surpriseDate` and shows the idea's label (`headlineSmall`) and its note.
  - "Another" calls `surpriseDate(skip: current.id)`; the idea swaps with list motion (keyed by id, cross-fade under reduce motion).
  - "Plan this date" calls the existing create-entry controller (`create_planning_entry`, `p_use_template true`, title = the idea's label cut to 120, the category's currency as `_newEntry` does; re-read) and opens the new plan.
  - A null reply (matches gone meanwhile) → "No matches right now." and only Close.
  - No push and no "Kofi picked" text: the pick is local to this phone.
- Produces the "Past date nights" row (`InfoRowWidget`, a trailing arrow) → `_DateLogScreen` (`CircleAppBar` titled "Past date nights"):
  - The rows come from `planningDateLogProvider`, paged on scroll like entries.
  - Each row is `InfoRowWidget`: the title, and the subtitle `MyDateFormat.join([formatPlanningRange(start, end), placeName])`. A second line shows `loved` (2 lines, `bodySmall`) when present.
  - A tap opens the plan.
  - The empty state reads "Date nights you've had will show here."
  - No counts, no totals and no "since".
- Produces "Plan this date" in the bank's pick-list row sheet (R7 on): the same create path as the Surprise sheet, offered on every idea row, matched or not (planning is a shared action, not a like).
- The main list (R7 on): the bank never shows as a plan row. Past date nights still show in the list as today (the log is an extra view, not a move).

- [ ] **Step 1: Failing widget tests.**
  - Date nights with `has_matches` false → the card, "Surprise us" disabled with the hint, and no bank row in the list (the fake list includes a summary with `purpose 'date_ideas'`).
  - `has_matches` true → Surprise opens the sheet showing "Picnic in the park".
  - "Another" sends `p_skip` = its id and shows the next.
  - "Plan this date" → `create_planning_entry` with the title "Picnic in the park" and `p_use_template` true, and the new plan opens.
  - A `{"idea":null}` reply → "No matches right now."
  - The log: two rows → "Sat 14 Mar - Osu Night Market" and the loved line. A row with no place → only the date. The empty state copy. Load-more sends the cursor.
  - There are no digits on the card, and none in the log except dates (assert no "date nights" count text).
  - The bank entry screen (R7 on) has no "Start next one", "Done", "Put away" or delete in its menus. R7 off → the ordinary menus.
  - The pick-list row sheet in the bank has "Plan this date". In an ordinary ideas list it doesn't.
  - R7 off: Date nights shows no card and no log row, and a bank summary lists as a plan.
  - Another category (Trips) → no card.
  - `200% text, RTL: card buttons wrap, sheet buttons visible, log rows no overflow`.
  - `test/architecture` stays green (no ListTile in the sheet, no raw TextField). R6's `planning_pick_list_view_test.dart` stays green.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement** (format the new file).
- [ ] **Step 4: Run it, `flutter test test/features/planning` and `test/architecture`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

## Wave C — Docs and the whole round

### Task 10: User manual, flag guard, full suites, report

**Files:**
- Modify: `lib/app/documentations/user_manual/data/planning_docs.dart`. Add a `_restR7` guard like R6's, and a section `planning_rest` with these topics:
  - `planning_date_ideas` (the ideas bank, private likes, Surprise us, Plan this date, Past date nights);
  - `planning_trip_days` (the itinerary by day);
  - `planning_pick_your_dates` (the countdown before and after a poll locks, Together now).
- Modify: `lib/app/documentations/user_manual/data/manual_documentation_registry.dart` (each new topic → `['planning_workspace_r7']`)
- Modify: `test/app/documentations/planning_workspace_docs_test.dart`, and the flags allow-list in `documentation_registry_flags_test.dart` (add `planning_workspace_r7`, as R6 did)

- [ ] **Step 1: Failing test.** The topics declare their flag, and they are hidden with it off and shown with it on (copy the R6 pair).
- [ ] **Step 2: Write the passages.** They cover:
  - likes are private: nobody, including Attune's screens, shows your like to your partner; only ideas you both like show as "You both liked this";
  - Surprise us picks from those matches only, on your phone; a like sends no notification; your likes are in "Download my data";
  - the itinerary groups by day once the trip has dates; empty days show so you can fill them;
  - before your dates are locked, the countdown helps you pick them; once locked it counts down; during the visit it shows the day you're on.
  No counts, no streaks and no "missed".
- [ ] **Step 3: Run the full suites.** Run `flutter test test/features/planning test/app/documentations test/core test/architecture` and the contracts runner. Expected: all PASS (only the 3 healing goldens may fail, and they aren't in these paths).
- [ ] **Step 4: Write the report.** Path: `.superpowers/sdd/2026-12-05-planning-workspace-round7/report.md`. It lists:
  - the migrations in order (`20261211100000/10` through `20261211100300/310`, plus `100400/410` only if Task 5 needed a fix);
  - the flag;
  - the rulings;
  - the owner's to-dos:
    - deploy with the app build;
    - a two-phone check:
      - likes in Date ideas change nothing on the other phone until a match;
      - Surprise us before and after a match;
      - Plan this date;
      - a past date night in the log;
      - a Next visit poll from "Pick your dates" through Lock it in to the count;
      - a trip itinerary at large text in RTL.
- [ ] **Step 5:** Leave uncommitted.

## Overlaps with Rounds 1–6

- **SQL functions re-created again** (always from the live definition, after Round 6's fixes):
  - `planning_v2_validate_block` (R2, R3, R5, R6 ×2);
  - `lock_planning_poll` (P-era; first change since);
  - `planning_v2_entry_object` and `planning_v2_entry_summary` (re-read their writers).
  The starter rows `trips` (v3 → v4) and `date_nights` (v2 → v3) change.
- **New:** `planning_entries.purpose`, `planning_v2_date_idea_seeds`, `planning_v2_date_bank`, `get_planning_date_nights`, `surprise_planning_date` and `list_planning_date_log`.
- **Read only, relied on:**
  - R6's like model (`set_planning_item_like`, `planning_v2_like_state`, `planning_item_likes` and the item-object like keys), unchanged;
  - `planning_activity_item_trg`/`_block_trg` (R1/R5/R6);
  - `create_planning_entry`, `restore_planning_entry`, `delete_planning_entry` and `duplicate_planning_entry`;
  - `planning_v2_countdown_target`/`_date_block`, `planning_enqueue_countdown_pushes` and `vote_planning_poll`;
  - `planning_v2_ensure_starters` and `planning_v2_personalise_blocks`;
  - `export_bundle` (R6's `planning_likes` covers bank likes) and `export_relationship`;
  - `planning_v2_rich_item_fields` (date cells).
- **Test files shared:** `planning_pick_privacy_contracts.sql` (R6) gains three captures.
- **Dart files shared with R1–R6:**
  - `planning_models.dart`, `planning_repository.dart`, `planning_providers.dart` and `planning_workspace_flag.dart`;
  - `table_block_view.dart` (R1, R6: choice, paging, counts, search);
  - `countdown_block_view.dart`;
  - `planning_category_screen.dart` and `planning_entry_screen.dart` (every round);
  - `planning_entry_actions.dart`;
  - `pick_list_block_view.dart` (R6, the row sheet only);
  - `planning_test_app.dart` and the fake gateway;
  - `planning_docs.dart`, `manual_documentation_registry.dart` and the docs tests.
  Not touched: `date_poll_block_view.dart` (the countdown calls the same `lockPoll`), the outbox, the details sheet, the checklist and expense views.

## Rulings on spec ambiguities (made in this plan)

1. **Where the ideas bank lives.** A date night is a plan, so ideas can't live inside one. Each Date nights category gets one shared plan "Date ideas" (`purpose = 'date_ideas'`), created on the first open of the category, the way the starters are ensured. It is shown as a card at the top of Date nights, not as a list row. It is a normal plan otherwise (Recent, export, activity for added ideas).
2. **Reuse, not a second model.** The bank is R6's `pick_list` of kind `ideas`: private likes, "You both liked this", added-by shown. The like model gets no server change.
3. **Seeded ideas.** 8 everyday ideas so the bank isn't empty. They have no adder (`created_by` NULL, so no "Added by"), and their seeding records no activity (owner question 1).
4. **The bank can't be lost.** Its menu has no Delete/Done/Put away/Start next one (R7 on). If it is deleted anyway (flag off, or an old path), it is revived with its ideas and hearts on the next open, never duplicated.
5. **Surprise us** picks uniformly at random among the reader's matches on the server, and writes nothing. "Another" skips the one shown. The pick is local to the phone, with no push and no "Kofi picked" (owner question 2). "Plan this date" creates an ordinary date night from the template, titled with the idea.
6. **Surprise privacy.** The candidates are exactly the matches, a pure function of the two people's mutual likes. Its empty state, its skip handling (an unknown or unmatched id is ignored, never an error) and its button state depend only on matches.
7. **The log** is a read-only view, not a move: date nights whose date (or range end) is before the reader's local today, newest first, showing the date - place, the title and the "What we loved" text (found by the template's heading; renamed → not shown). Done plans are included, undated ones never. No counts, no "since". Photos are not in the log (media signing is out of scope).
8. **The Date nights template drops its "Ideas" link block** (the bank replaces it). Existing plans keep theirs.
9. **The itinerary** uses a generic table `group_by` (a `date` column), so it is no new block. The Trips starter's Day becomes a date. Existing itinerary tables are left as they are, since a text "Mon" can't become a date; the couple can add a date column and turn on "Group by day". Day numbers count from the trip's dates (the countdown's Date block, else the first Date block). Empty days of a trip of 31 days or less are shown so they can be filled. Rows outside the trip show their date without a number. Undated rows come last. Grouping happens after filter and search; empty days show only when unfiltered.
10. **"Pick your dates"** is a client state built from the poll already in the plan: empty / voting / ready. "Ready" offers Lock it in from the countdown. It names the couple (`coupleLabel`), never who voted. It applies to any plan with a poll (Trips too).
11. **"Counts once locked"** is made robust on the server: the lock pins unlinked countdowns to the locked dates, so another Date block in the plan can't steal the count. During a date range the countdown shows "Together now - Day n of m". Afterwards it shows "{n} days ago" and nothing else (no guilt).
12. **Column saves keep every payload key** (a bug fix found in the audit). It is not flag-gated.
13. **Flag off:** the client looks as after Round 6. The server changes (starters, pin, bank RPCs) run either way.

## Owner questions

1. **Seeded date ideas:** start the bank with 8 everyday ideas (planned: "Picnic in the park", "Cook something new together", "Sunset walk", "Movie night at home", "Try a new restaurant", "Dance class", "Stargazing", "Game night"), with your own list, or empty?
2. **Should a Surprise pick be shared?** Planned: no. It stays on the phone that tapped it, until "Plan this date" makes it a shared plan. The alternative shows "Kofi picked Picnic" to the partner (a push or an in-app line).
