# Planning Workspace Round 1 (Foundation) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Every checklist item (plans and the To-dos list) gets a details sheet (notes, quantity, Important, sub-steps, repeat, reminder), Me / {partner} / {couple name} + Ask, who-and-when, cheers and reordering. Reminders become per item, partner activity sends one calm grouped push, offline edits survive, and tables hold 500 rows.

**Architecture:**
- **Server:** new columns on `planning_block_items` plus small side tables (cheers, occurrences, snoozes, activity events, mutes). Every item read already goes through `planning_v2_item_object`, so extending it reaches the entry, To-dos and Recent reads.
- **Jobs:** the reminder job is rewritten in place. A new activity job sits on the same `scheduled_notifications` queue, and its quiet-hours and copy guards apply.
- **Client:** one shared `PlanningItemDetailsSheet` replaces the checklist `_ItemEditor` and the To-dos long-press editor. The outbox gains edit, delete and move operations.

**Tech Stack:** Flutter 3.29 / Dart 3.7, Riverpod 2.6, Supabase (Postgres plpgsql, pg_cron), OneSignal via `process-scheduled-notifications`.

**Spec:** `docs/superpowers/specs/2026-12-04-planning-workspace-upgrade-design.md` (Round 1, plus "Calls made after the builder check").

## Global Constraints

- Work on `main` in the owner's working tree, on top of their uncommitted edits. **No commits** unless the owner asks; the "Commit" steps below are replaced by "leave uncommitted, list the files".
- Never `dart format` a pre-existing file. New files may be formatted.
- Migration timestamps start at `20261205100000` (later than every existing migration). Each migration has a `…10` grants sibling: the hosted database has no default grants. Grant `authenticated` only on client RPCs, and `service_role` only on job functions.
- SQL contract tests run only on local `attune_spec3a`: `psql -d attune_spec3a -f <file>`. Apply the migrations there first. Never use `attune_test`.
- **Pre-launch: no backward compatibility.** Replace RPC signatures; drop the old ones in the same migration.
- Don't touch Games, Opinions, Profile or `auth_exports.dart`.
- Copy rules:
  - Partner by first name.
  - The couple's chosen name from `coupleNameProvider` (placeholder "Couples"), never "both of you / us".
  - Dates via `MyDateFormat`, joined with `MyDateFormat.join`.
  - Push copy never contains item text or a user-typed plan title.
- UI rules:
  - Glass menus and selects (`GlassMenuButton`, `GlassSelect`), `AppTextFormField`, `BottomSheetHeader`, shared widgets only.
  - Lists animate changes (`AnimatedKeyedColumn` / list motion).
  - Outside tap dismisses the keyboard (`excludeFromSemantics` on that detector).
  - Every new UI works at 200% text, in RTL and with reduce motion.
- **No scorecards:** no counts of what the partner did, anywhere (permanent constraint 1). The activity push never mentions ticks.
- Feature flag `planning_workspace_r1`: seeded `enabled = true` and read like `journal_ai_insights`. Off hides the new client UI only. Rollback switch for the activity job: `planning_activity_push` (seeded true).
- Checklist v3.1 evidence for Tasks 4, 5 and 6 (repeat maths, reminders, digest), recorded in the task report.

## Review Focus

1. **Repeat with a long-overdue item.** A weekly item 5 weeks overdue, ticked today, moves to the next date on or after today, not 4 weeks in the past. Pinned in Task 4: `test_repeat_skips_missed`.
2. **The digest leaking a scorecard or private text.** The body never counts ticks and never includes item text or a non-starter plan title. Pinned in Task 6: `ticks_never_digest`, `custom_title_not_in_push`.
3. **Ask races.** The partner answers an Ask after the asker has already reassigned the item. That answer must fail with `stale_version`, not overwrite. Pinned in Task 2: `answer_after_reassign_is_stale`.
4. **Offline edit replayed after the partner deleted the item.** It is dropped and reported once, with no endless retry and no crash. Pinned in Task 11: `replay of an edit to a deleted item drops it with one message`.
5. **Details sheet at 200% text with every field set.** It scrolls; nothing overflows. Save stays reachable (pinned header). Pinned in Task 8: `200% text, all fields: no overflow, Save visible`.

---

## Wave A — Server (Tasks 1–6)

### Task 1: Item details columns, the one update RPC, the read

**Files:**
- Create: `supabase/migrations/20261205100000_planning_item_details.sql`, `…100010_planning_item_details_grants.sql`
- Create: `supabase/tests/planning_item_details_contracts.sql`

**Interfaces:**
- Produces: these columns on `planning_block_items`:
  - `notes text` (≤ 2000 code points)
  - `quantity numeric(10,2)` (> 0)
  - `unit text` (≤ 12)
  - `important boolean NOT NULL DEFAULT false`
  - `subitems jsonb NOT NULL DEFAULT '[]'`, an array of `{id uuid, text ≤ 200, done bool}`, ≤ 20 entries
  - `created_at timestamptz NOT NULL DEFAULT now()` (backfill existing rows with `now()`)
- Produces: `update_planning_block_item(p_id uuid, p_version int, p_text text, p_section text, p_assigned_to uuid, p_due_date date, p_details jsonb) RETURNS jsonb`.
  - `p_details` keys are limited to `notes, quantity, unit, important, subitems` (via `planning_v2_keys_within`).
  - Missing keys are left unchanged; JSON null clears.
  - The old 6-argument signature is dropped.
  - Details are validated only for checklist items. On other block types any details key fails with `invalid_input {"field":"details"}`.
- Produces: `planning_v2_item_object` additionally returns `notes, quantity, unit, important, subitems, created_at` (`created_by` is already there).
- Produces: feature flag rows `planning_workspace_r1` and `planning_activity_push`, both enabled.
- Produces: `planning_v2_limit` table rows raised from 50 to 500. Change both the limits JSON (`"table_rows":500`) and the `CASE` in `planning_v2_item_limit`, `20261012200900_planning_couple_blocks.sql:58,64`, re-created here.

- [ ] **Step 1: Write the failing contract test.** Use the pattern of `supabase/tests/planning_recent_pinned_contracts.sql`: `pg_temp.as_user`, `pg_temp.want`, one `BEGIN … ROLLBACK`. Assertions:
  - details round-trip: notes, `quantity 2.5`, `unit 'kg'`, important, 2 subitems;
  - a missing key keeps the old value, and JSON null clears;
  - `notes` of 2001 code points gives `invalid_input`;
  - 21 subitems gives `invalid_input`;
  - `quantity 0` gives `invalid_input`;
  - details on a table row give `invalid_input`;
  - a stale version gives `stale_version` with `current`;
  - `created_at` is present;
  - a table accepts its 500th row and refuses the 501st;
  - an outsider gets `not_found`/forbidden as the existing RPCs do;
  - grants: `authenticated` can execute, `anon` cannot.
- [ ] **Step 2: Run** `psql -d attune_spec3a -f supabase/tests/planning_item_details_contracts.sql`. Expected: FAIL (function signature does not exist).
- [ ] **Step 3: Write the migration and its grants file; apply both to attune_spec3a.**
- [ ] **Step 4: Run the test again, and every `supabase/tests/planning_*_contracts.sql`.** Expected: all PASS. Older contract tests that call the 6-argument `update_planning_block_item` are updated to pass `'{}'::jsonb`.
- [ ] **Step 5:** Leave uncommitted; list the files.

### Task 2: Me / partner / couple, Ask, and assignment pushes

**Files:**
- Create: `supabase/migrations/20261205100100_planning_item_ask.sql`, `…100110_…_grants.sql`
- Create: `supabase/tests/planning_item_ask_contracts.sql`

**Interfaces:**
- Consumes: Task 1's `update_planning_block_item`.
- Produces: columns:
  - `asked_by uuid NULL`;
  - `ask_state text NULL CHECK (ask_state IN ('pending','returned'))`;
  - `ask_note text NULL` (≤ 120).
- Produces: `ask_planning_item(p_id uuid, p_version int) RETURNS jsonb`. It sets `assigned_to = partner`, `asked_by = caller` and `ask_state = 'pending'`, and queues an immediate push to the partner.
- Produces: `answer_planning_item_ask(p_id uuid, p_version int, p_accept boolean, p_note text) RETURNS jsonb`. Only the asked person may call it, and only while `ask_state = 'pending'`.
  - Accept: `ask_state = NULL`, `asked_by` kept.
  - Hand back: `assigned_to = asked_by`, `ask_state = 'returned'`, `ask_note = p_note`; push to the asker.
- Produces: when `update_planning_block_item` sets `assigned_to` to the partner (not the caller, not NULL), it clears any `ask_state` and queues an immediate push to the partner.
- Produces: `planning_v2_item_object` returns `asked_by, ask_state, ask_note`.
- Push copy (server, exact), title `To-dos`:
  - assigned: `{First} gave you something to do.`
  - asked: `{First} asked you to take something on.`
  - handed back: `{First} handed something back.`

  `{First}` = the first word of the caller's display name (use the existing profile name source; builder picks the helper). The metadata is `{'type':'planning_entry','relationship_id','entry_id','item_id'}`. Source key: `planning_assign:<item>:<version>`. The worker's quiet-hours guard applies. The per-plan mute (Task 6) never silences these.

- [ ] **Step 1: Failing contract test.** Cases:
  - Ask: the partner is assigned, `ask_state = 'pending'`, one queued push with the exact body.
  - The asker cannot answer: `forbidden`.
  - Accept clears `ask_state`; no push.
  - Hand back reassigns to the asker with the note and pushes the asker.
  - `answer_after_reassign_is_stale`: the asker reassigns, then the partner's answer with the old version gives `stale_version`.
  - Assigning to self or NULL sends no push.
  - Assigning to the partner sends exactly one push per version.
  - `ask_note` of 121 code points gives `invalid_input`.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Write the migration and grants; apply them.**
- [ ] **Step 4: Run it.** Expected: PASS, plus the Task 1 test.
- [ ] **Step 5:** Leave uncommitted.

### Task 3: Cheers

**Files:**
- Create: `supabase/migrations/20261205100200_planning_item_cheers.sql`, `…100210_…_grants.sql`
- Create: `supabase/tests/planning_item_cheers_contracts.sql`

**Interfaces:**
- Produces: table `planning_item_cheers(item_id uuid REFERENCES planning_block_items ON DELETE CASCADE, user_id uuid, created_at timestamptz, PRIMARY KEY (item_id, user_id))`. RLS is on with no direct grants; access is only through the RPC and the read.
- Produces: `set_planning_item_cheer(p_id uuid, p_on boolean) RETURNS jsonb`, returning the item object. It is refused with `invalid_input {"field":"cheer"}` unless the item is ticked and `checked_by` is the partner.
- Produces: `planning_v2_item_object` returns `cheered_by uuid[]`. No count field exists.
- No push. The finisher sees it in the app (Task 9).

- [ ] **Step 1: Failing test.** Cases: a cheer on the partner's ticked item works; on my own tick it is refused; on an open item it is refused; on is idempotent; off removes it; unticking the item deletes its cheers. Use a trigger or the tick RPC for that last one; builder's choice, and the test pins it.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Write the migration and grants; apply them.**
- [ ] **Step 4: Run it.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 4: Repeat

**Files:**
- Create: `supabase/migrations/20261205100300_planning_item_repeat.sql`, `…100310_…_grants.sql`
- Create: `supabase/tests/planning_item_repeat_contracts.sql`

**Interfaces:**
- Produces: column `repeat_rule jsonb NULL`, one of:
  - `{"freq":"daily"}`
  - `{"freq":"weekly"}`
  - `{"freq":"monthly"}`
  - `{"freq":"weekdays","days":[1..7]}` (ISO weekday, 1 = Monday, non-empty, unique)

  It is accepted through `p_details.repeat` (Task 1's key list is extended with `repeat`). A repeat needs a due date: saving a repeat with no due date sets `due_date` to the caller's local today, using `notification_recipient_tz`, or UTC.
- Produces: table `planning_item_occurrences(id uuid PK, item_id uuid REFERENCES … ON DELETE CASCADE, due_date date, done_by uuid, done_at timestamptz)`.
- Produces: the pure function `planning_next_due(p_rule jsonb, p_from date, p_today date) RETURNS date`. It is the first date after `p_from` that matches the rule; if that is before `p_today`, it advances to the first matching date on or after `p_today`. Monthly keeps the day of month and clamps to the month's last day (Jan 31 → Feb 28/29 → Mar 31, using the original day from `p_from`'s rule anchor). Store `repeat_rule.anchor_day` when the rule is saved.
- Produces: `set_planning_block_item_checked`, on ticking an item with a `repeat_rule`, inserts an occurrence, sets `due_date = planning_next_due(...)`, leaves the item unticked and bumps `version`. Its reminder-log entries for the old date stay, and the new date is a new period (Task 5).
- Produces: `planning_v2_item_object` returns `repeat_rule` and `last_done {by, at}` (latest occurrence or null).

- [ ] **Step 1: Failing test, pure function first.**
  - daily from 2026-12-05 with today 2026-12-05 → 2026-12-06;
  - weekly from 2026-12-01 with today 2026-12-03 → 2026-12-08;
  - `test_repeat_skips_missed`: weekly from 2026-10-27 with today 2026-12-04 → 2026-12-08;
  - weekdays `[1,3]` from Mon 2026-12-07 → Wed 2026-12-09;
  - monthly with anchor 31 from 2027-01-31 → 2027-02-28, then → 2027-03-31;
  - leap year 2028-02-29.

  Then the RPC: a tick moves the date, stays unticked and logs one occurrence with done_by; the same `op_id` replayed does not advance twice; a non-repeating tick behaves as today; a repeat saved with no due date gets today.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Write the migration and grants; apply them.**
- [ ] **Step 4: Run it.** Expected: PASS, plus Tasks 1–3 and `planning_partner_ticks_contracts.sql` and `planning_done_todos_contracts.sql`. A repeating tick is not a "done to-do"; record the decision in the report.
- [ ] **Step 5:** Leave uncommitted; Checklist v3.1 notes in the report.

### Task 5: Reminders v2 (per item, overdue follow-up, snooze)

**Files:**
- Create: `supabase/migrations/20261205100400_planning_reminders_v2.sql`, `…100410_…_grants.sql`
- Modify (new file re-creating the function): `planning_enqueue_reminders`
- Create: `supabase/tests/planning_reminders_v2_contracts.sql`; update `supabase/tests/planning_reminders_job_contracts.sql` where its expectations change.

**Interfaces:**
- Produces: columns `reminder text NOT NULL DEFAULT 'default' CHECK (reminder IN ('default','none','day_of','day_before'))` and `reminder_time time NULL`, set through `p_details.reminder` and `p_details.reminder_time`. Default time 09:00 when `day_of`/`day_before` is saved without a time.
- Produces: table `planning_reminder_snoozes(item_id, user_id, until timestamptz, PRIMARY KEY (item_id, user_id))` and `snooze_planning_item_reminder(p_id uuid, p_until timestamptz) RETURNS void`. `p_until` must be within 7 days. The caller must be a recipient of the item's reminder.
- Job rules (one statement per branch, one transaction, advisory lock kept):
  1. `default`: exactly today's behaviour. It joins the grouped morning push in `[08:00, 11:00)` on the due day; bills are reminded the day before.
  2. `day_of` / `day_before`: due when local time ≥ `reminder_time` on that day. All timed items due for the same person in the same 15-minute tick are grouped into one push, with source key `planning_todo_t:<user>:<local day>:<HH:MM of the tick>`.
  3. `none`: never reminded.
  4. Overdue: an open item whose due date is before local today, and whose follow-up was never sent, gets one follow-up in the next morning window. These are grouped with that morning's default push for the person. Body: count copy from `planning_todo_reminder_body` extended with overdue: `"1 thing is overdue."` / `"{n} things are overdue."`, joined with today's text by a space. Log kind `todo_overdue`, never resent.
  5. Snoozed: no reminder before `until`; then it is reminded on the next tick, grouped, and the snooze row is deleted.
  6. Ledger `planning_reminder_log.period` = the item's `due_date` (YYYY-MM-DD) instead of `''`, so a repeating item is reminded once per occurrence.
  7. Recipients are unchanged: the assignee, or both partners when NULL.
- Push metadata gains `'reminder': true`, which the client uses for snooze (Task 12).

- [ ] **Step 1: Failing contract tests**, using the existing job test's fixtures (fixed `p_now`, zones):
  - default is unchanged (re-run the old expectations);
  - `day_of 18:30` is not sent at 18:15 and is sent at 18:30;
  - two timed items at the same time make one push;
  - `day_before` is sent the previous day at its time;
  - `none` is never sent;
  - overdue is sent once the next morning, never again;
  - a snooze until 10:00 is held at 09:45 and sent at 10:00;
  - a repeating item, after advancing, is reminded again for its new date;
  - quiet states and holds still block.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Write the migration and grants; apply them.**
- [ ] **Step 4: Run it, plus `planning_reminders_job_contracts.sql` and `planning_reminders_concurrency.sh`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted; Checklist v3.1 notes.

### Task 6: Partner activity digest and per-plan mute

**Files:**
- Create: `supabase/migrations/20261205100500_planning_activity_push.sql`, `…100510_…_grants.sql`
- Create: `supabase/tests/planning_activity_push_contracts.sql`

**Interfaces:**
- Produces: table `planning_activity_events(id bigserial, relationship_id, entry_id, actor uuid, kind text CHECK (kind IN ('add','edit','delete')), created_at, sent_at timestamptz NULL)`. Triggers write to it:
  - on item insert (`add`);
  - on an item update that changes the text, details, section, due date, assignee or order (`edit`), but never on `checked_at`/`checked_by`-only changes, version-only changes, repeat advances or cheers;
  - on item soft delete (`delete`);
  - on block insert, update or delete (`add`/`edit`/`delete`).

  Plan title/status changes are out of scope.
- Produces: table `planning_activity_mutes(user_id, entry_id, PRIMARY KEY)` and `set_planning_activity_muted(p_entry_id uuid, p_muted boolean) RETURNS void`. `get_planning_entry` returns `activity_muted boolean` for the caller.
- Produces: `planning_enqueue_activity(p_now timestamptz DEFAULT now()) RETURNS int` (service_role), pg_cron `planning_activity` every 15 min, gated by `feature_flag_on('planning_activity_push')`. Per (recipient = the partner of the actor, entry):
  - send when the newest unsent event is ≥ 10 minutes old (a burst settles);
  - and no activity push for that recipient and entry in the last 3 hours;
  - and the recipient hasn't muted the entry;
  - the usual zone, quiet and hold guards apply.

  All unsent events for the pair are marked sent in the same statement.
- Copy (exact). `{Plan}` is the category's starter name (`planning_starter_templates.name` via `seed_key`) when the category is a starter, else the literal `a plan`:
  - adds > 0: `{First} added 1 thing to {Plan}.` / `{First} added {n} things to {Plan}.`
  - else: `{First} made changes to {Plan}.`

  Title `Planning`. Metadata `{'type':'planning_entry', relationship_id, entry_id}`. Source key `planning_activity:<recipient>:<entry>:<newest event id>`.

- [ ] **Step 1: Failing test.** Cases:
  - 3 adds, then 10 minutes pass: one push, "added 3 things to Groceries";
  - `ticks_never_digest`: 5 ticks produce no event and no push;
  - a second burst within 3 hours is held, then sent after 3 hours;
  - an event 5 minutes old is held;
  - a muted plan sends nothing, and its events are marked sent, so unmuting doesn't flood;
  - `custom_title_not_in_push`: a user-made category gives "a plan" and the plan title appears nowhere in the metadata body;
  - the actor never gets their own activity;
  - an edit-only burst gives "made changes to".
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Write the migration (with cron schedule) and grants; apply them.**
- [ ] **Step 4: Run it, plus Tasks 1–5.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted; Checklist v3.1 notes.

## Wave B — Client (Tasks 7–12)

### Task 7: Models and repository

**Files:**
- Modify: `lib/features/planning/data/planning_models.dart` (`PlanningItem`), `lib/features/planning/data/planning_repository.dart`, `lib/features/planning/presentation/planning_providers.dart` (controller methods)
- Create: `lib/features/planning/domain/planning_item_details.dart`
- Test: `test/features/planning/planning_item_details_model_test.dart`

**Interfaces:**
- Produces in `planning_item_details.dart`:
  - `class PlanningSubitem {String id; String text; bool done;}`
  - `sealed class PlanningRepeat` with `daily`, `weekly`, `monthly(anchorDay)`, `weekdays(Set<int> days)`, plus `toJson`/`fromJson`
  - `enum PlanningReminder { byDefault, none, dayOf, dayBefore }`
  - `class PlanningItemDetails { String? notes; double? quantity; String? unit; bool important; List<PlanningSubitem> subitems; PlanningRepeat? repeat; PlanningReminder reminder; TimeOfDay? reminderTime; Map<String,dynamic> diffJson(PlanningItemDetails base); }`. `diffJson` emits only the changed keys, with null for cleared values.
- Produces on `PlanningItem`:
  - `PlanningItemDetails details`
  - `DateTime createdAt`, `String? createdBy`
  - `String? askedBy`, `PlanningAskState? askState` (`pending`, `returned`), `String? askNote`
  - `List<String> cheeredBy`
  - `({String by, DateTime at})? lastDone`
- Produces in the repository:
  - `updateItem(..., PlanningItemDetails? details)`: sends `p_details` as `diffJson` against the item's current details.
  - `askItem(String id, int version)`
  - `answerAsk(String id, int version, {required bool accept, String? note})`
  - `setCheer(String id, bool on)`
  - `snoozeReminder(String id, DateTime until)`
  - `setActivityMuted(String entryId, bool muted)`

  The controller in `planning_providers.dart` mirrors each with optimistic update and rollback, following `updateItem`'s existing pattern.

- [ ] **Step 1: Failing tests.**
  - `fromJson` round-trips every new field;
  - a missing field gives a default (`important false`, `reminder byDefault`, `subitems []`);
  - `diffJson` sends only changed keys and null for cleared ones;
  - `PlanningRepeat` JSON matches Task 4's wire shapes exactly (`{"freq":"weekdays","days":[1,3]}`).
- [ ] **Step 2: Run** `flutter test test/features/planning/planning_item_details_model_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it and `flutter test test/features/planning`.** Expected: PASS. Fake gateways in `test/features/planning/support/` are updated for the new RPCs and fields.
- [ ] **Step 5:** Leave uncommitted.

### Task 8: The details sheet (shared)

**Files:**
- Create: `lib/features/planning/presentation/widgets/planning_item_details_sheet.dart`
- Modify: `lib/features/planning/presentation/widgets/checklist_block_view.dart` (the `_edit` call; delete `_ItemEditor`); `lib/features/planning/presentation/screens/planning_todos_screen.dart` and `widgets/planning_todos_card.dart` (the To-dos long-press opens the same sheet instead of its own date/owner editor)
- Test: `test/features/planning/planning_item_details_sheet_test.dart`

**Interfaces:**
- Consumes: Task 7.
- Produces: `Future<PlanningItemEdit?> showPlanningItemDetails(BuildContext context, {required PlanningItem item, required List<PlanningMember> members, required String meId, required bool asks})`, where `PlanningItemEdit = ({String text, String? section, String? assignedTo, DateTime? dueDate, PlanningItemDetails details, bool askPartner})`.
- Layout, top to bottom:
  1. `BottomSheetHeader(title: '', actionLabel: 'Save')`, pinned.
  2. Item field (dictation on).
  3. Quantity (number) and Unit (`GlassSelect` with: none, pcs, kg, g, L, ml, pack, plus the item's current unit if it's another).
  4. An "Important" switch row (star icon).
  5. Section field.
  6. "Who's on it": `SegmentedButton` with Me / {partner first name} / {couple name}, and below it a text button "Ask {partner first name}". The button is shown only when the partner is not already the assignee and `asks` is true. Choosing it sets `askPartner`, and the segment shows the partner with the hint "Ama will be asked".
  7. Due date row (existing `InfoRowWidget` pattern).
  8. Repeat: a `GlassSelect` with Never / Every day / Every week / Every month / Chosen days, and weekday chips when Chosen days. Choosing a repeat with no due date sets today and says so under the field.
  9. Reminder: a `GlassSelect` with "Morning of the day" (default) / "On the day at…" / "The day before at…" / "No reminder", plus a time row that uses the existing wheel picker sheet.
  10. Sub-steps: an inline mini checklist (add/remove/tick, at most 20, 200 chars each).
  11. Notes (multi-line, 2000, dictation on).
  12. Footer, read only: "Added by {name} · {date}" and, if repeating, "Last done by {name}, {date}".
- When `planning_workspace_r1` is off, the sheet shows only today's fields: item, section, assignee (Me / {partner} / {couple name}, no Ask) and due date.

- [ ] **Step 1: Failing widget tests.**
  - Every field round-trips through Save into `PlanningItemEdit`.
  - Empty item text shows "Type the item" and doesn't pop.
  - Choosing weekly with no date sets today.
  - Ask is hidden when the partner is the assignee.
  - The couple-name segment label comes from `coupleNameProvider`.
  - Flag off: only the 4 old fields are shown.
  - Outside tap unfocuses.
  - `200% text, all fields: no overflow, Save visible`.
  - RTL renders.
  - Accessibility: each control is labelled, and the weekday chips say "Monday, selected".
- [ ] **Step 2: Run** `flutter test test/features/planning/planning_item_details_sheet_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement the sheet;** swap both callers. `_edit` calls `updateItem` with the details, then `askItem` when `askPartner` is set. The existing stale-version snackbar handling stays.
- [ ] **Step 4: Run it, plus `test/features/planning`.** Expected: PASS. Update existing tests that drove `_ItemEditor` or the To-dos editor.
- [ ] **Step 5:** Leave uncommitted.

### Task 9: The row says it (decorations, who/when, Ask, cheers, Important first)

**Files:**
- Modify: `checklist_block_view.dart` (`_row`), `planning_todo_row.dart`
- Create: `lib/features/planning/presentation/widgets/planning_item_meta.dart` (one shared meta line used by both rows)
- Test: `test/features/planning/planning_item_row_meta_test.dart`

**Interfaces:**
- Consumes: Task 7.
- Produces: `PlanningItemMeta(item:, members:, meId:)`, the line under the item text. It shows only what is set, in this order:
  - due, with ↻ when repeating;
  - `2 × ` before the text (rendered as a text prefix, not in the meta line);
  - a notes glyph;
  - `1/3` sub-steps;
  - for done items: "{First} ticked this · {relative time}";
  - for `askState pending`, the asked person sees "Kofi asked you" with **Accept** and **Hand back** buttons (Hand back opens a 120-character optional note sheet), and the asker sees "Asked Ama";
  - for `returned`, the asker sees "Ama handed this back: {note}" until they edit or tick it.
- Ordering: Important items first within each section, then `sort_key`, computed in the view.
- Cheers: on a done item the partner ticked, a heart `IconButton` (tooltip "Send a heart" / "Heart sent"). On my own done item that the partner hearted, a filled heart and "Ama sent a heart". No numbers.
- With the flag off, rows look as they do today.

- [ ] **Step 1: Failing tests.**
  - Each decoration appears only when its field is set.
  - Important sorts first within its section.
  - The ticked-by line uses the first name and a relative time.
  - Accept and Hand back call the controller with the right version.
  - The heart shows only on the partner's ticks and toggles.
  - No digit appears next to the heart (`find.textContaining(RegExp(r'\d'))` within the heart's semantics is empty).
  - Flag off shows today's row.
  - Large text: the meta line wraps without overflow.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run `test/features/planning` and `test/accessibility`.** Expected: PASS, except the 3 known healing goldens. Never update those.
- [ ] **Step 5:** Leave uncommitted.

### Task 10: Reorder items

**Files:**
- Modify: `checklist_block_view.dart`
- Test: `test/features/planning/planning_item_reorder_test.dart`

**Interfaces:**
- Consumes: the existing `moveItem(String id, {required String? afterId})` (repository) and a new controller `moveItem(blockId, item, afterId)` with optimistic reorder and rollback.
- Open items get a trailing drag handle (`Icons.drag_indicator_rounded`, tooltip "Reorder"). Dragging works within the open items of one section. Done items never reorder.
- Each row also gets the semantics custom actions "Move up" / "Move down".
- Motion follows the list motion rule, and is instant with reduce motion.
- The outer block `ReorderableListView` must not steal the drag. Use a nested `ReorderableListView` with `buildDefaultDragHandles: false` and `ReorderableDragStartListener` on the handle.

- [ ] **Step 1: Failing tests.**
  - Dragging the 3rd item above the 1st calls `moveItem` with `afterId: null`.
  - "Move down" on the 1st item calls it with `afterId` = the 2nd item's id.
  - A failure rolls back the order and shows the error.
  - The block's own drag still works (the existing block-motion test stays green).
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run `test/features/planning`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 11: Offline edits and the clash choice

**Files:**
- Modify: `lib/features/planning/domain/planning_outbox.dart`, `planning_providers.dart` (replay)
- Create: `lib/features/planning/presentation/widgets/planning_item_conflict_sheet.dart`
- Test: `test/features/planning/planning_outbox_edits_test.dart`

**Interfaces:**
- Produces outbox ops, persisted the same way as `CheckItemOp`/`AddItemOp` (kinds `'edit'`, `'delete'`, `'move'`, `'rich'`):
  - `EditItemOp {itemId, baseVersion, text, section, assignedTo, dueDate, detailsJson}`
  - `DeleteItemOp {itemId}`
  - `MoveItemOp {itemId, afterId}`
  - `SaveRichItemOp {blockId, itemId?, baseVersion?, fieldsJson}`: expense lines, through the existing `save_planning_rich_item` (spec: "and expense lines")
- When offline (the existing connectivity check), `updateItem`, `deleteItem` and `moveItem` enqueue the op and apply it optimistically.
- On replay:
  - `stale_version` on an edit puts a `PlanningItemConflict {mine: EditItemOp, theirs: PlanningItem}` into `planningItemConflictsProvider` (keyed by entry). When that plan is visible, or next opened, `PlanningItemConflictSheet` asks "Ama changed this too", with **Keep mine** (re-send with theirs' version) and **Use theirs** (drop mine).
  - `not_found` drops the op and shows the snackbar `"Something you changed offline was removed by {First}."` once per replay batch.
  - Other permanent errors are handled as today.
- Bound (200), backoff and dedupe are unchanged.

- [ ] **Step 1: Failing tests.**
  - An edit, delete, move and an expense line made offline survive an app restart (prefs) and replay in order.
  - Stale gives a conflict entry; "Keep mine" re-sends with the new base version; "Use theirs" drops it.
  - `replay of an edit to a deleted item drops it with one message`.
  - The bound still holds at 200.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run `test/features/planning`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 12: Snooze from a reminder, and the per-plan activity switch

**Files:**
- Modify: `lib/core/notifications/config/notification_config.dart` (the `planning_entry` case: pass `reminder=1` in the query when `data['reminder'] == true`); the planning entry route/screen (reads `reminder` and shows the snooze sheet once, after the reveal); `planning_entry_screen.dart` app-bar menu
- Create: `lib/features/planning/presentation/widgets/planning_snooze_sheet.dart`
- Test: `test/features/planning/planning_snooze_and_mute_test.dart`

**Interfaces:**
- Consumes: Task 7's `snoozeReminder` and `setActivityMuted`; `get_planning_entry.activity_muted`.
- Snooze sheet. Title "Remind me again", rows "In 1 hour" and "Tomorrow morning" (09:00 local tomorrow), and "Not now" to close. It appears only when opened from a single-item reminder push, and only if that item is still open.
- The plan ⋮ menu (GlassMenuItem, checked) gets "Tell me when {First} changes this plan", default on.

- [ ] **Step 1: Failing tests.**
  - Opening the entry route with `item=X&reminder=1` shows the sheet; without `reminder` it doesn't.
  - "In 1 hour" calls `snoozeReminder(X, now + 1h)`; "Tomorrow morning" calls it with 09:00 tomorrow.
  - A ticked item shows no sheet.
  - The menu row is ticked by default; tapping it calls `setActivityMuted(entry, true)`, and the tick updates.
  - A notification-config test: `reminder: true` data adds `reminder=1`.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run `test/features/planning test/core`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

## Wave C — Docs and the whole round

### Task 13: User manual, flag guard, full suites

**Files:**
- Modify: the planning topics in `lib/app/documentations/user_manual/data/` (item details, Ask, reminders, the activity switch, cheers), declared under the `planning_workspace_r1` flag in `DocumentationRegistry`, as flagged topics do.
- Test: the existing documentation guard test, plus full runs.

- [ ] **Step 1:** Update the docs topics. The guard test must fail first if a topic names the flag-gated feature without declaring the flag. Run it and watch it fail, then fix.
- [ ] **Step 2: Run** `flutter test test/features/planning test/core test/accessibility test/architecture test/app` and every `supabase/tests/planning_*` contract on attune_spec3a. Expected: all PASS, except the 3 known healing goldens.
- [ ] **Step 3:** Write the owner's deploy list into the task report:
  - 12 migrations: `20261205100000` … `100510`, in order;
  - the `planning_activity` cron is in the migration;
  - no new edge functions; the worker is unchanged.
- [ ] **Step 4:** Leave uncommitted.
