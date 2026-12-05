# Planning Workspace Round 4 (To-dos) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A repeating to-do can **take turns**: each time an occurrence is done, the item moves to its next date *and* to the other person. The reminder for the next occurrence then reaches whoever's turn it is. Undo puts back the date, the person and any open ask. Nothing ever counts whose turns were done. The To-dos screen gains **Today** and **Upcoming** views next to the existing tabs. The "Both of us" tab takes the couple's chosen name.

**Architecture:**
- **Server:**
  - "Take turns" is a modifier on any repeat rule: `repeat_rule` gains `"turns": true`. It is allowed on checklist items only, and it needs an assignee who is a member while the couple has two members.
  - `update_planning_block_item` normalises the rule: `turns:false` is dropped. A save that *sends* turns with no member assignee is refused. A save that *keeps* turns but moves the item to Us/no one ends take turns (the assignment wins).
  - `set_planning_block_item_checked`: a repeat tick with `turns` also sets `assigned_to` to the partner of the current assignee and clears any ask. The occurrence row remembers the assignee, who it turned to, and the ask it cleared. Undo restores all three while the item is still with the person it turned to. A guard stops two members' near-simultaneous ticks of one occurrence from advancing it twice (one occurrence, one turn).
  - No push and no activity event on a turn (the reminder job, unchanged, sends the next occurrence's reminder to the new assignee).
  - `list_planning_todos` and `planning_enqueue_reminders` are **not** changed. The item object already carries `repeat_rule`, and the job reads `assigned_to`.
- **Client:**
  - `PlanningItemDetails.takeTurns` (read from `repeat_rule.turns`, sent inside `repeat`).
  - A "Take turns" switch under Repeat in the shared details sheet.
  - "Your turn" / "{First}'s turn" on rows instead of the plain owner.
  - Today and Upcoming filters in `planning_todos.dart`. The To-dos screen shows Mine · {Couple name} · Today · Upcoming · Overdue · Done, and Upcoming groups by day.
  - Everything new is behind `planning_workspace_r4`.

**Tech Stack:** Flutter 3.29 / Dart 3.7, Riverpod 2.6, Supabase (Postgres plpgsql), l10n via `lib/i10n/app_en.arb` + `flutter gen-l10n`.

**Spec:** `docs/superpowers/specs/2026-12-04-planning-workspace-upgrade-design.md` (Round 4, Round 1's Repeat and Reminders, Anti-goals, Constraints, "Calls made after the builder check"). Standing brief: `.superpowers/sdd/rounds-2-7-brief.md`.

## Global Constraints

- Work on `main` in the owner's working tree, on top of uncommitted Rounds 1–3. **No git commit/push/stash/reset/checkout**. Every "Commit" step means: leave it uncommitted and list the files. Ledger: `.superpowers/sdd/2026-12-05-planning-workspace-round4/progress.md`.
- Never `dart format` a pre-existing file. New files may be formatted.
- Migration timestamps are `20261208100000`+. Each migration has a `…10` `_grants` sibling:
  - REVOKE from PUBLIC and anon.
  - GRANT EXECUTE to authenticated only on client RPCs.
  - Helpers also REVOKE from authenticated.
  - New columns need no grants (the tables have RLS on and no client grants already; restate nothing that isn't changed).
- **Re-create every function from its LIVE definition** (`SELECT pg_get_functiondef('public.<name>'::regproc)` on attune_spec3a) at build time, never from an older migration file or from this plan's description of the body. Round 3's review fix pass may still change these. The functions this round re-creates are:
  - `planning_v2_check_repeat` (R1 `20261205100300`);
  - `update_planning_block_item` (R1 `100300`/`100400`/`100700`, R3 `20261207100000`);
  - `set_planning_block_item_checked` (R1 `100300`, review fix `100700` with the I5 undo).
  Also read live, without changing them, and confirm the assumption written next to each:
  - `list_planning_todos`: the item object is merged in, so `repeat_rule` reaches the client;
  - `planning_enqueue_reminders`: the recipient is the member assignee, or both;
  - `planning_activity_item_trg`: it returns early under `planning.skip_activity = 'on'`;
  - `planning_v2_copy_blocks`: it doesn't copy `repeat_rule`.
  If any assumption no longer holds, stop, write a `Ruling:` line and adapt.
- Re-read the Dart files at build time too. Round 3's fix pass edits `planning_item_details.dart`, `planning_item_details_sheet.dart`, `checklist_block_view.dart` and `planning_providers.dart`.
- SQL runs only on local `attune_spec3a` (`psql -d attune_spec3a`).
  - Contracts: `supabase/tests/planning_*contracts.sql`.
  - Fixtures: `supabase/tests/support/planning_r1_fixtures.sql`. Copy the `tick` / `move_due` helpers from `planning_r1_review_fixes_contracts.sql`.
  - Runner: `bash .superpowers/sdd/2026-12-04-planning-workspace-round1/contracts.sh`.
- Pre-launch: RPCs may change shape, and existing dev data migrates without loss. The new occurrence columns are nullable, so there is no backfill.
- Flag `planning_workspace_r4`: seeded `enabled = true` (like `planning_workspace_r3` in `20261207100000`), read like `planning_workspace_flag.dart`. **With the flag off, the client looks exactly as after Round 3:**
  - no Take turns switch, though a stored `turns` is carried through any save unchanged;
  - no turn labels;
  - the To-dos tabs are Mine / Both of us / Overdue / Done;
  - no Upcoming headers.
  The server's rotation runs either way (server additive).
- **No scorecards (permanent constraint 1):**
  - Nothing counts or lists turns: no "Kofi did it 4 times", no history of whose turn was done, no balancing.
  - Alternation is strict, from the current assignee. Balancing would need a tally.
  - The details footer keeps only Round 1's "Last done by {name} - {date}".
- **No guilt:** a missed occurrence doesn't flip turns. Only a done occurrence does, and there is no "it was your turn" copy.
- **No noise:** a turn sends no push and records no activity. The existing reminder for the next occurrence is the only nudge.
- Copy rules:
  - The partner by first name (`planningFirstName`; on the server, `planning_v2_first_name`).
  - The couple by `coupleLabel(coupleNameProvider)` (placeholder "Couples"), never "both of you".
  - Dates via `MyDateFormat`, joined with `MyDateFormat.join`.
  - To-dos screen strings go in `lib/i10n/app_en.arb` with `@` descriptions. Regenerate with `flutter gen-l10n --arb-dir=lib/i10n --template-arb-file=app_en.arb --output-dir=lib/i10n/generated --output-localization-file=app_localizations.dart --no-synthetic-package`. The sheet and meta line stay inline English, as Round 1 did.
- UI rules:
  - `GlassSelect`, `AppTextFormField`, `CircleAppBar`, `BottomSheetHeader`, the existing `TabsWithContent`/`AppTabItem`. No `ListTile` in sheets; a switch row copies `_importantRow`.
  - `AnimatedKeyedColumn` for lists, and the day headers are keyed children of it.
  - Outside tap unfocuses (`excludeFromSemantics`).
  - 200% text, RTL, reduce motion.
- Don't touch Games, Opinions, Profile, `auth_exports.dart` or `app_router.dart`. Don't update the 3 healing goldens.
- Checklist v3.1 evidence for Task 2 (rotation, undo, double-tick guard) and Task 6 (Today/Upcoming date maths), recorded in the ledger.

## Review Focus

1. **Undo after a turn.** Kofi ticks "Bins" (weekly, take turns, his turn), then taps Undo. Expected: the due date, `assigned_to = Kofi` and the occurrence are all back as before, with no push. If Ama re-assigned it in between, Undo puts back the date only and leaves her choice. Pinned in Task 2 (`undo_restores_assignee`, `undo_keeps_a_later_reassign`) and Task 7 (`Undo puts the row back as Your turn`).
2. **Both partners tick the same occurrence** (stale screens, offline replay). Expected: one occurrence, one turn, one date step. Pinned in Task 2 (`both_tick_same_occurrence_one_turn`).
3. **Take turns with no member assignee.** Expected:
   - sent with Us → `invalid_input {"field":"turns"}`;
   - a kept rule whose item is moved to Us → turns dropped, the repeat kept;
   - a couple whose partner left → rotation leaves the assignee as is.
   Pinned in Task 1 (`turns_needs_a_member`, `us_ends_turns`) and Task 2 (`no_partner_no_turn`).
4. **No scorecard anywhere.** Expected: no number near a turn, in the item object, the row or the sheet. The item object gains no turn count, and the footer has no turn history. Pinned in Task 2 (`item_object_has_no_turn_tally`) and Task 4/5 widget tests (`no digit in the turn line`).
5. **Today / Upcoming at a day boundary and across time zones.** Expected:
   - due today shows in Today, never in Upcoming;
   - due yesterday only in Overdue;
   - Upcoming's first header is "Tomorrow";
   - a repeat ticked in Today leaves it (its next date is later);
   - the device's calendar date decides (`planningTodayProvider`), as Overdue does.
   Pinned in Task 6 (`today and upcoming split at midnight`) and Task 7 (`ticking a daily repeat in Today moves it to Upcoming`).

---

## Wave A — Server (Tasks 1–2)

### Task 1: The Take turns rule and saving it

**Files:**
- Create: `supabase/migrations/20261208100000_planning_take_turns.sql`, `supabase/migrations/20261208100010_planning_take_turns_grants.sql`
- Create: `supabase/tests/planning_take_turns_contracts.sql`

**Interfaces:**
- Produces: `planning_v2_check_repeat`, re-created live.
  - The allowed keys become `['freq','days','anchor_day','turns']`.
  - `turns`, when present, must be a JSON boolean; anything else gives `invalid_input {"field":"repeat"}`.
  - Every other rule is unchanged.
- Produces: `update_planning_block_item`, re-created live. After the existing `v_rule` resolution (sent or kept, then the monthly re-anchor):
  1. `v_rule := v_rule - 'turns'` when `v_rule->'turns'` is not `true` (a stored rule never holds `turns:false`).
  2. When `v_rule ? 'turns'`:
     - Non-checklist block: `invalid_input {"field":"turns"}` if turns was sent in this save (`v_d ? 'repeat' AND v_d->'repeat'->>'turns' = 'true'`), else drop it.
     - Then require `p_assigned_to IN (user_a, user_b)` and `planning_v2_partner_of(rel, p_assigned_to) IS NOT NULL`. If either fails: `invalid_input {"field":"turns"}` when turns was sent, otherwise `v_rule := v_rule - 'turns'` (`us_ends_turns`: an explicit Us / "No one" ends take turns, and the repeat stays).
  - The assignment push, ask clearing, snooze clearing and price handling are unchanged.
- Produces: the feature flag row `planning_workspace_r4`, enabled (`ON CONFLICT (key) DO UPDATE SET enabled = true`, as R3).
- Grants sibling: restates both functions' grants exactly as live (`update_planning_block_item` EXECUTE to authenticated; `planning_v2_check_repeat` revoked from authenticated if it is a helper today, so check `\df+` / `has_function_privilege` first and copy).

- [ ] **Step 1: Write the failing contract test** (`BEGIN … ROLLBACK`, the fixtures, `SET LOCAL TIME ZONE 'UTC'`, users in `Africa/Accra`). Cases:
  - `{"repeat":{"freq":"weekly","turns":true}}` with assignee A saves, and `repeat_rule = {"freq":"weekly","turns":true}`.
  - `turns:false` saves as `{"freq":"weekly"}` (key gone).
  - `turns:"yes"` → `invalid_input` (`repeat`).
  - `turns` with `freq:"weekdays"` and `"monthly"` both save. Monthly still gets `anchor_day` and keeps `turns`.
  - `turns_needs_a_member`: turns sent with `p_assigned_to NULL` → `invalid_input {"field":"turns"}`, and with an outsider's id → the existing validate error (`planning_v2_validate_item` still runs first).
  - `us_ends_turns`: a saved turns item re-saved with `p_assigned_to NULL` and `p_details '{}'` → succeeds; `repeat_rule = {"freq":"weekly"}`.
  - A re-save that keeps the assignee and sends `{}` keeps `turns`.
  - Turns on an expenses line → `invalid_input {"field":"turns"}`.
  - A couple with one member (`user_b` NULL, built the way `planning_item_ask_contracts.sql` builds a solo couple; if none exists, update `relationships.user_b` to NULL inside the transaction) → `invalid_input {"field":"turns"}`.
  - The flag row exists and is enabled.
  - Grants: anon has no EXECUTE on either function, and authenticated's privileges match the live ones read before the migration.
  - `planning_item_repeat_contracts.sql`, `planning_item_details_contracts.sql`, `planning_r1_review_fixes_contracts.sql` and `planning_groceries_contracts.sql` stay green.
- [ ] **Step 2: Run** `psql -d attune_spec3a -v ON_ERROR_STOP=1 -f supabase/tests/planning_take_turns_contracts.sql`. Expected: FAIL (`turns` refused as an unknown key).
- [ ] **Step 3: Dump the live definitions** of `planning_v2_check_repeat` and `update_planning_block_item` to `/private/tmp/claude-501/r4-live-*.sql`. Write the migration from them, then the grants. Apply both.
- [ ] **Step 4: Run the test and the runner.** Expected: all PASS.
- [ ] **Step 5:** Leave uncommitted; list the files.

### Task 2: A turn on each done occurrence; Undo restores it; one turn per occurrence

**Files:**
- Create: `supabase/migrations/20261208100100_planning_take_turns_tick.sql`, `supabase/migrations/20261208100110_planning_take_turns_tick_grants.sql`
- Create: `supabase/tests/planning_take_turns_tick_contracts.sql`

**Interfaces:**
- Consumes: Task 1.
- Produces: new nullable columns on `planning_item_occurrences`:
  - `assigned_to uuid REFERENCES auth.users ON DELETE SET NULL`: who the occurrence was for;
  - `turned_to uuid REFERENCES auth.users ON DELETE SET NULL`: set only when this tick took a turn;
  - `prev_ask jsonb`: `{asked_by, ask_state, ask_note}` cleared by the turn, else NULL.
  These are bookkeeping for Undo only. `planning_v2_item_object` is **not** changed (`last_done` stays `{by, at}`), so no client read can count turns.
- Produces: `set_planning_block_item_checked`, re-created live. Inside the existing repeat branch (`p_checked AND repeat_rule IS NOT NULL AND due_date IS NOT NULL AND checked_at IS NULL`):
  1. **Double-tick guard:** if an occurrence of this item was recorded by **another** member in the last 2 minutes (`done_by IS DISTINCT FROM v_actor AND done_at > clock_timestamp() - interval '2 minutes'`), record nothing and change nothing. The function then returns the item object (it still touches the entry and bumps the signal, as the replayed-op path does). The same member ticking twice keeps Round 1's behaviour.
  2. `v_turn := CASE WHEN v_row.repeat_rule->>'turns' = 'true' AND v_row.assigned_to IN (user_a, user_b) THEN planning_v2_partner_of(rel, v_row.assigned_to) END`. It is NULL when the partner is gone (`no_partner_no_turn`).
  3. The occurrence insert also writes `assigned_to = v_row.assigned_to`, `turned_to = v_turn`, and `prev_ask` = the ask fields when `v_turn IS NOT NULL AND v_row.ask_state IS NOT NULL`.
  4. The item update also sets:
     - `assigned_to = coalesce(v_turn, assigned_to)`;
     - when `v_turn IS NOT NULL`: `asked_by`, `ask_state`, `ask_note` = NULL (an ask belonged to the occurrence just done);
     - otherwise Round 1's `returned` clearing.
     It stays under `planning.skip_activity = 'on'`: no activity event and no `planning_v2_item_push`.
- Produces: the undo branch (`NOT p_checked AND repeat_rule IS NOT NULL AND checked_at IS NULL`, the caller's own occurrence within 10 minutes) also restores, when `v_occ.turned_to IS NOT NULL AND assigned_to IS NOT DISTINCT FROM v_occ.turned_to`:
  - `assigned_to = v_occ.assigned_to`;
  - `asked_by` / `ask_state` / `ask_note` from `v_occ.prev_ask` (NULLs when it is NULL).
  When someone re-assigned it in between, only the date goes back (`undo_keeps_a_later_reassign`). The occurrence is deleted as before.
- Produces nothing for reminders: `planning_enqueue_reminders` is unchanged. The test proves the next occurrence's reminder goes to the new assignee.

- [ ] **Step 1: Failing test.** Cases (A = Kofi, B = Ama, `Africa/Accra`):
  - **Rotation:** a weekly take-turns item due today, assigned A. A ticks it. Then:
    - `due_date = today + 7`, `assigned_to = B`, `checked_at` NULL;
    - one occurrence with `assigned_to = A`, `turned_to = B`;
    - no `scheduled_notifications` row with source key `planning_assign:%` for this item;
    - no new `planning_activity_events` row.
  - B ticks the next occurrence (after moving `done_at` of A's occurrence back 3 minutes): `assigned_to = A`, `due_date = today + 14`.
  - **Not your turn still counts once:** B ticks when it is A's turn → it goes to B (strict alternation from the assignee, not "the one who didn't do it").
  - **Plain repeat unchanged:** without `turns`, a tick leaves `assigned_to` as is, and `turned_to` is NULL.
  - **Ask cleared and restored:** A asks B (`ask_planning_item`), so it's assigned B, pending. B ticks → assigned A, ask fields NULL, `prev_ask.ask_state = 'pending'`. B undoes → assigned B, `ask_state 'pending'`, `asked_by A`.
  - `undo_restores_assignee`: A ticks, then A unticks within 10 minutes → `due_date = today`, `assigned_to = A`, occurrence count 0.
  - `undo_keeps_a_later_reassign`: A ticks (now B's), A re-assigns it to A via `update_planning_block_item` (turns kept), then A unticks → date restored, `assigned_to` stays A, occurrence gone.
  - `both_tick_same_occurrence_one_turn`: A ticks, then B ticks with a new op id within 2 minutes → one occurrence, `due_date = today + 7`, `assigned_to = B`. A second tick by A himself (new op id) advances again, as in Round 1.
  - `no_partner_no_turn`: in a solo couple whose turns rule was written directly (bypassing the RPC), the tick advances the date and leaves `assigned_to`.
  - **Missed occurrences don't flip twice:** a daily take-turns item due 3 days ago, assigned A. B ticks → next due today (Round 1's catch-up), `assigned_to = B`, exactly one occurrence.
  - **Reminder follows the turn:** after A's tick, set the next due to today and call `planning_enqueue_reminders(<B's local 08:30 today>)` → B gets the morning reminder for it, and A gets nothing for it (read `planning_reminder_log` for the item).
  - `item_object_has_no_turn_tally`: `planning_v2_item_object` keys equal the pre-migration key set (captured at the top of the test), and `last_done` keys are exactly `{at, by}`.
  - `planning_item_repeat_contracts.sql`, `planning_r1_review_fixes_contracts.sql` (I5 undo), `planning_reminders_v2_contracts.sql`, `planning_activity_push_contracts.sql` and `planning_item_ask_contracts.sql` stay green.
- [ ] **Step 2: Run it.** Expected: FAIL (assignee unchanged after the tick).
- [ ] **Step 3: Dump the live `set_planning_block_item_checked`. Write the migration (columns + function) and its grants; apply.**
- [ ] **Step 4: Run it and the runner.** Expected: PASS. Record the Checklist v3.1 evidence for rotation, undo and the double-tick guard: the inputs, the expected rows, the observed rows.
- [ ] **Step 5:** Leave uncommitted.

## Wave B — Client (Tasks 3–7)

### Task 3: Flag, the takeTurns detail, test overrides

**Files:**
- Modify: `lib/features/planning/presentation/planning_workspace_flag.dart` (R4 providers, same shape as R3)
- Modify: `lib/features/planning/domain/planning_item_details.dart`
- Modify: `test/features/planning/support/planning_test_app.dart` (`workspaceR4`, default true, in both helpers)
- Test: `test/features/planning/planning_take_turns_model_test.dart`

**Interfaces:**
- Produces: `kPlanningWorkspaceR4Flag = 'planning_workspace_r4'`, `planningWorkspaceR4Provider` (FutureProvider<bool>) and `planningWorkspaceR4OnProvider` (Provider<bool>).
- Produces on `PlanningItemDetails`:
  - `final bool takeTurns` (default false);
  - `fromJson` reads `(j['repeat_rule'] as Map?)?['turns'] == true`, and only when `repeat` parses;
  - `copyWith(takeTurns:)`; and `clearRepeat: true` also clears it;
  - `withPatch`: the `repeat` patch already maps to `repeat_rule`, so `turns` rides inside it (assert that in the test);
  - `diffJson`: `if (repeat != base.repeat || takeTurns != base.takeTurns) 'repeat': repeat == null ? null : {...repeat!.toJson(), if (takeTurns) 'turns': true}`;
  - `PlanningRepeat` equality is unchanged (it ignores `turns`).
- Invariant: `takeTurns` is only ever true with a non-null `repeat`. The constructor asserts it.

- [ ] **Step 1: Failing tests.**
  - `fromJson` with `{"repeat_rule":{"freq":"weekly","turns":true}}` → `takeTurns` true; without → false; with an unknown freq → repeat null, `takeTurns` false.
  - Diff: turning it on sends `{'repeat': {'freq':'weekly','turns':true}}`. Turning it off sends `{'repeat': {'freq':'weekly'}}`. Changing weekly→daily with turns on keeps `turns`. Clearing the repeat sends `{'repeat': null}`. An unchanged item sends `{}`.
  - `withPatch({'repeat': {'freq':'daily','turns':true}})` → daily + `takeTurns`.
  - The R4 providers read the flag (override in `planningOverrides`).
- [ ] **Step 2: Run** `flutter test test/features/planning/planning_take_turns_model_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it, `test/features/planning/planning_item_details_model_test.dart` and `flutter test test/features/planning`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 4: "Take turns" in the details sheet

**Files:**
- Modify: `lib/features/planning/presentation/widgets/planning_item_details_sheet.dart`
- Test: `test/features/planning/planning_take_turns_sheet_test.dart`

**Interfaces:**
- Consumes: Task 3.
- Produces: in `_repeatField()`, when `ref.watch(planningWorkspaceR4OnProvider)`, `_repeat != never`, `_partner != null` and the block is a checklist, a switch row under the repeat select. The sheet is only opened for checklist items (Call 2), so no type check is needed.
  - The row copies `_importantRow`: `MergeSemantics` + `InkWell`, icon `Icons.swap_horiz_rounded`, label "Take turns", and a `Switch`. Key `planning-item-take-turns`.
  - The helper line under it when on: "Swaps between {you|First} and {First|you} each time it's done". It names the current `_assignee` first ("You" when it is me). No numbers.
  - State `late bool _turns = _base.takeTurns`.
  - Turning it on while `_assignee` is null (Us) or not a member sets `_assignee = widget.meId`, and the helper says so.
  - Choosing the couple segment (Us) in `_who` while `_turns` is on sets `_turns = false` (mirrors the server's `us_ends_turns`).
  - Choosing Never in Repeat sets `_turns = false`.
  - The "Ask {name}" path keeps `_turns` (an ask is a one-off hand-over; the server clears it on the next turn).
  - `_details(on)`: `takeTurns: r4 ? (_turns && _repeatValue() != null) : (_base.takeTurns && _repeatValue() != null)`. With the flag off, a stored rule is carried through unchanged.
- The footer is unchanged: "Last done by {name} - {date}" only, no turn history.

- [ ] **Step 1: Failing widget tests** (`planningOverrides(..., workspaceR4: true)`, two members):
  - Repeat Never → no Take turns row. Weekly → the row shows.
  - With no partner in `members` → no row.
  - Switching on with Us selected → the Me segment is selected, and the helper names "You" then the partner.
  - Save sends `p_details {'repeat': {'freq':'weekly','turns':true}}` and `p_assigned_to` = me.
  - Choosing the couple segment turns the switch off; Save sends `turns` absent.
  - An item loaded with `turns` shows the switch on; switching it off sends `{'repeat': {'freq':'weekly'}}`.
  - R4 off: no row. Changing weekly → daily on a turns item still sends `turns: true`.
  - `no digit in the turn line`: the helper text has no digit.
  - `200% text, RTL: Take turns row no overflow, Save visible` (`ensureVisible` before taps; the sheet is tall).
  - The guard tests (no ListTile in sheets, dictation field count) stay green.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it, `test/features/planning/planning_item_details_sheet_test.dart`, `test/features/planning/planning_groceries_details_test.dart`, `test/features/planning` and `test/architecture`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 5: "Your turn" / "{First}'s turn" on rows

**Files:**
- Modify: `lib/features/planning/presentation/widgets/planning_item_meta.dart`, `lib/features/planning/domain/planning_todos.dart` (`planningTodoAssignee`), `lib/features/planning/presentation/widgets/planning_todo_row.dart`, `lib/features/planning/presentation/widgets/checklist_block_view.dart`, `lib/features/planning/presentation/screens/planning_todos_screen.dart` and `lib/features/planning/presentation/widgets/planning_todos_card.dart` (pass the labels)
- Modify: `lib/i10n/app_en.arb` (+ regen): `todos_yourTurn` "Your turn", `todos_partnerTurn` "{name}'s turn"
- Test: `test/features/planning/planning_take_turns_rows_test.dart`

**Interfaces:**
- Produces: `planningTodoAssignee(..., {String? yourTurn, String Function(String name)? partnerTurn})`. When both are given, `t.item?.details.takeTurns == true` and the owner is a member:
  - me → `yourTurn`;
  - the partner → `partnerTurn(first name, or the partner fallback)`.
  Otherwise the result is unchanged. Callers pass them only when R4 is on.
- Produces: `PlanningItemMeta(showTurns: bool = false)`. When `showTurns && item.details.takeTurns && item.assignedTo != null`, the repeat glyph becomes `Icons.swap_horiz_rounded` with the text "Your turn" / "{First}'s turn". Semantics: "Repeats, taking turns, {Your turn|Ama's turn}". `shows()` gains the same `showTurns` parameter.
  - `checklist_block_view.dart` passes `showTurns: ref.watch(planningWorkspaceR4OnProvider)`.
  - `PlanningTodoRow` passes `showTurns: false`, since its info line already says it through `planningTodoAssignee` (no double label).
- Nothing shows a count, and the avatar in the checklist row is unchanged (it already follows `assigned_to`).

- [ ] **Step 1: Failing tests.**
  - Domain: a turns to-do assigned to me → "Your turn"; to Ama → "Ama's turn"; to Ama with a blank name → "Your partner's turn" (the `todos_partnerTurn` fallback name is `todos_assigneePartner`); without the labels → "You" / "Ama" (unchanged); not turns → unchanged.
  - Checklist row with R4 on: "Ama's turn" and the swap glyph; with R4 off: only the repeat glyph.
  - To-dos row info line: `MyDateFormat.join([date, 'Your turn'])`.
  - After a tick, the refetched item (assigned to Ama) reads "Ama's turn" (FakePlanningGateway returns the rotated item).
  - `no digit in the turn line`.
  - RTL and 200%: the meta line wraps without overflow.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement**, then run the regen command.
- [ ] **Step 4: Run it and `flutter test test/features/planning`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 6: Today and Upcoming (domain)

**Files:**
- Modify: `lib/features/planning/domain/planning_todos.dart`
- Test: `test/features/planning/planning_todos_views_test.dart`; update `test/features/planning/planning_todos_test.dart` where it iterates `PlanningTodoFilter.values` (keep the loop; it must still pass for the new values)

**Interfaces:**
- Produces: `enum PlanningTodoFilter { mine, couple, today, upcoming, overdue }`. The doc comment names the views.
- Produces: `planningTodosFor` cases:
  - `today`: `dueDate` on `today`'s calendar day (via `_day`), bills included, the whole couple;
  - `upcoming`: `dueDate` after today, bills included, the whole couple.
  The existing sort (dated soonest first, stable in server order) applies.
- Produces: `List<PlanningTodoFilter> planningTodoFiltersShown({required bool r4})`:
  - R4 on: `[mine, couple, today, upcoming, overdue]`;
  - R4 off: `[mine, couple, overdue]`.
- Produces: `List<({DateTime day, List<PlanningTodo> todos})> planningTodosByDay(List<PlanningTodo> upcoming)`. It groups consecutive equal `_day(dueDate)`s, in order. Undated items never reach it.
- Produces: `String planningUpcomingDayLabel(DateTime day, {required DateTime today, required String tomorrow})`:
  - `tomorrow` for today + 1;
  - else `MyDateFormat.toDateShort(day)` this year, `MyDateFormat.toDate(day)` another year (the row's own rule).
  It moves to `planning_todos_screen.dart` instead if `planning_todos.dart` must stay free of `MyDateFormat`; keep it pure and testable either way.

- [ ] **Step 1: Failing tests.**
  - `today and upcoming split at midnight`: items due yesterday, today, tomorrow, in 10 days and undated, with `today = DateTime(2026,12,5,23,59)`:
    - Today = [today];
    - Upcoming = [tomorrow, +10];
    - Overdue = [yesterday];
    - undated in neither.
  - A UTC-midnight `dueDate` (`DateTime.utc(2026,12,5)`) with a device `today` of `DateTime(2026,12,5,0,30)` counts as today.
  - Bills are in Today and Upcoming; an assigned-to-partner item is in Today (whole couple).
  - `planningTodosByDay`: three days → three groups in order, and items keep server order within a day.
  - Labels: "Tomorrow", "Mon, 8 Dec" (this year), the full date for next year.
  - `planningTodoFiltersShown` for both flag values.
  - Record the Checklist v3.1 evidence (boundary table) in the ledger.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it and `flutter test test/features/planning`.** Expected: the domain tests PASS. Screen tests that build tabs from `PlanningTodoFilter.values` may now fail. They are fixed in Task 7, so note them in the ledger.
- [ ] **Step 5:** Leave uncommitted.

### Task 7: The To-dos screen: Today, Upcoming and the couple's name

**Files:**
- Modify: `lib/features/planning/presentation/screens/planning_todos_screen.dart`
- Modify: `lib/i10n/app_en.arb` (+ regen):
  - `todos_filterToday` "Today";
  - `todos_filterUpcoming` "Upcoming";
  - `todos_emptyToday` "Nothing due today";
  - `todos_emptyUpcoming` "Nothing coming up";
  - `todos_emptyDatedDetail` "Give a to-do a due date and it shows here.";
  - `todos_tomorrow` "Tomorrow".
- Modify (intended changes, each with a `Ruling:` line): `test/features/planning/planning_todos_screen_test.dart` (the enum length test → 5; pass `workspaceR4: false` in tests that pin the three-chip bar), `test/features/planning/planning_todos_tab_bar_test.dart` and `test/features/planning/planning_todos_done_test.dart` (the `['Mine','Both of us','Overdue','Done']` lists run with `workspaceR4: false`, plus one new R4-on expectation each)
- Test: `test/features/planning/planning_todos_views_screen_test.dart`

**Interfaces:**
- Consumes: Tasks 5–6.
- Produces, in `build`:
  - `final r4 = ref.watch(planningWorkspaceR4OnProvider)` and `final filters = planningTodoFiltersShown(r4: r4)`.
  - The tabs are `for (final f in filters)`, then Done.
  - `initialIndex: math.max(0, filters.indexOf(widget.initialFilter))`, so an initial filter that is hidden falls back to Mine (it used to index `PlanningTodoFilter.values`, which is now wrong).
- `_label(l, f, coupleName, r4)`:
  - couple → `r4 ? coupleName : l.todos_filterCouple`. `coupleName` comes from `coupleLabel(ref.watch(coupleNameProvider(rel)).valueOrNull)`, "Couples" until it loads;
  - today → `todos_filterToday`;
  - upcoming → `todos_filterUpcoming`.
- `_icon`: today `Icons.today_rounded`, upcoming `Icons.date_range_rounded`, couple unchanged.
- `_list` for `upcoming` when R4 is on: one `AnimatedKeyedColumn`. Each day group adds a header child, then its rows.
  - The header has key `ValueKey('upcoming-day-${yyyy-mm-dd}')` and shows the label from `planningUpcomingDayLabel(..., tomorrow: l.todos_tomorrow)`. It is styled `labelLarge` in `onSurfaceVariant`, with `Spacing.md` horizontal and `Spacing.sm` top padding, and `Semantics(header: true)`.
  - Rows keep `ValueKey('todo-<id>')`, so ticks, holds and Undo work unchanged.
  - The rows' own date stays: the header groups, and the row line is unchanged for consistency with the other tabs.
- Empty states: Today → `todos_emptyToday` + `todos_emptyDatedDetail`; Upcoming → `todos_emptyUpcoming` + `todos_emptyDatedDetail`.
- Rows pass the turn labels (Task 5) when R4 is on.
- Ticking in Today/Upcoming uses the same `tickPlanningTodo` (petals, holds, Undo). A repeating to-do comes back on the refetch with its next date (and, with turns, the other person) and lands in the right tab.
- The Planning home card (`planning_todos_card.dart`) keeps Mine → couple fallback. It is not changed beyond Task 5's labels.

- [ ] **Step 1: Failing widget tests** (R4 on, couple name "The Harolds"):
  - The tab labels are exactly `['Mine','The Harolds','Today','Upcoming','Overdue','Done']`. With the couple name not loaded: "Couples".
  - R4 off: `['Mine','Both of us','Overdue','Done']`.
  - Today shows only today's items, including the partner's and a bill.
  - Upcoming shows the headers "Tomorrow" and "Mon, 8 Dec" (with `planningTodayProvider` overridden to 2026-12-05), with the rows under the right header.
  - `ticking a daily repeat in Today moves it to Upcoming`: the gateway's next `list_planning_todos` returns it due tomorrow.
  - `Undo puts the row back as Your turn`: a turns item ticked and undone shows "Your turn" again before and after the refetch, and `set_planning_block_item_checked` is called with `p_checked false`.
  - `initialFilter: overdue` opens Overdue with R4 on and with it off.
  - Empty Today and empty Upcoming show their messages.
  - `200% text, RTL: six tabs scroll, headers no overflow` (the tab bar is already `scrollable: true`).
  - Reduce motion: a tick in Upcoming removes the row with no animation (the `AnimatedKeyedColumn` rule).
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement**, run the regen, and update the listed legacy tests as described (`Ruling:` lines).
- [ ] **Step 4: Run it, `flutter test test/features/planning` and `test/architecture`.** Expected: PASS, including the Task 6 leftovers.
- [ ] **Step 5:** Leave uncommitted.

## Wave C — Docs and the whole round

### Task 8: User manual, flag guard, full suites, report

**Files:**
- Modify: `lib/app/documentations/user_manual/data/planning_docs.dart`. Add a `_todosR4` guard like `_groceries`, and a "Take turns, Today and Upcoming" passage `planningTodosR4` in the `planning_todos_reminders` section (number prefix after the existing ones).
- Modify: `lib/app/documentations/user_manual/data/manual_documentation_registry.dart` (`'planningTodosR4': ['planning_workspace_r4']`)
- Modify: `test/app/documentations/planning_workspace_docs_test.dart`

- [ ] **Step 1: Failing test.** The passage declares its flag, and it is hidden with the flag off and shown with it on (copy the Groceries pair). Run it and watch it fail.
- [ ] **Step 2: Write the passage.** It covers:
  - a repeating to-do can take turns: each time it's done it goes to the other of you, and its reminder follows;
  - Undo puts it back;
  - choosing your couple (Us) ends taking turns;
  - Today shows what's due today for {couple}, and Upcoming shows what's next, by day;
  - the tab with your couple's name shows everything.
  No counts, no "whose turn was missed".
- [ ] **Step 3: Run the full suites.** Run `flutter test test/features/planning test/app/documentations test/core test/architecture` and the contracts runner. Expected: all PASS (only the 3 healing goldens may fail, and they aren't in these paths).
- [ ] **Step 4: Write the report.** Path: `.superpowers/sdd/2026-12-05-planning-workspace-round4/report.md`. It lists:
  - the migrations in order (`20261208100000/10`, `20261208100100/110`);
  - the flag `planning_workspace_r4`;
  - the rulings;
  - the owner's to-dos: deploy the 4 migrations with the app build; a two-phone device check of a take-turns tick, Undo, the next morning's reminder reaching the other phone, and the six-tab bar at large text.
- [ ] **Step 5:** Leave uncommitted.

## Rulings on spec ambiguities (made in this plan)

1. **What "Take turns" is.** A modifier on any repeat frequency (`turns: true` in `repeat_rule`), not a fifth frequency. That way "every Tuesday, take turns" works. Checklist items only.
2. **Who's next.** Strict alternation from the current assignee, whoever ticked. "Give it to whoever didn't do it" or any balancing would need a tally, which is a scorecard.
3. **Missed occurrences.** Only a done occurrence flips the turn. Round 1's catch-up moves the date past missed days with one flip (no guilt, no double flip).
4. **Starting and ending.** Take turns needs a member assignee and a linked partner. The sheet picks Me when Us was chosen. Later choosing Us or "No one" ends take turns, and the repeat stays (server and sheet agree). A sent rule with no member assignee is refused.
5. **Telling people.** A turn sends no push and no activity event (Call 3: ticks never reach the digest, and an automatic hand-over isn't an "assigned to you" request). The next occurrence's normal reminder reaches the new assignee.
6. **Asks.** A pending or returned ask is cleared by a turn (it belonged to that occurrence). Undo restores it with the assignee.
7. **Undo.** It restores date, assignee and ask while the item is still with the person it turned to. A re-assignment made in between wins (only the date goes back).
8. **Both tick at once.** A tick within 2 minutes of the other member's occurrence of the same item is a no-op (one occurrence, one turn). This also fixes a latent Round 1 double-advance for all repeats.
9. **Tab names.** The spec's "Ours" is read through the couple-name rule: the "Both of us" tab becomes the couple's chosen name ("Couples" placeholder) under R4. It still shows everything.
10. **Tab order.** Mine · {Couple} · Today · Upcoming · Overdue · Done. Mine stays first and the default; Today sits next to Overdue's time-based neighbours.
11. **Today / Upcoming scope.** Both are couple-wide (each row says whose), bills included. Today is due today only (overdue keeps its own tab). Upcoming is everything dated after today, unbounded, grouped by day. The server's 200 cap (overdue first) is unchanged.
12. **No turn history.** The details footer keeps Round 1's single "Last done by" line, and the item object gains no turn data beyond `repeat_rule.turns` and `assigned_to`.
13. **Flag off.** The UI is as after Round 3, a stored `turns` survives every save, and the server keeps rotating.
