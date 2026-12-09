# Plan starter questions Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** When a plan is made with Use template, nine categories ask one question (Goals: kind, then one detail) and the server fills the new plan from the answer in the same create call.

**Architecture:** `create_planning_entry` gains `p_answers jsonb`; after copying the template it calls a new internal `planning_v2_apply_starter_answers(entry, key, answers, actor)` inside the same transaction, with activity recording off. The app learns each category's `template_key` (seed or gallery) from `get_planning_home`, picks the question from a pure Dart table, and shows it as a second step of the New plan sheet.

**Tech Stack:** Flutter, Riverpod, Supabase plpgsql (SECURITY DEFINER RPCs), flutter_test, SQL contract files.

**Spec:** docs/superpowers/specs/2026-12-06-plan-starter-questions-design.md

## Global Constraints

- Work on main; no commits unless the owner asks (commit steps below are "stage only").
- Never `dart format` a pre-existing file; new files may be formatted.
- SQL runs only on local `psql -d attune_spec3a`; never attune_test, never hosted.
- Migrations: timestamps after `20261214101010`, each with a `_grants` sibling; functions copied from the live definition (`pg_get_functiondef`) before editing.
- No backward compatibility (pre-launch): drop the old 5-argument `create_planning_entry`.
- Every question has **Skip** = today's template exactly. Start blank never asks.
- Answers fill the first live block of the right type; a missing block = that part ignored, never an error, never a re-added block.
- Habit goals get no target date (owner 2026-12-06). Money, count, steps: target date = actor's local today + 3 months.
- Amounts: whole minor units 1…1,000,000,000,000, in the plan's currency. Times a week: 1–7. Dates `YYYY-MM-DD`, between local today − 5 years and + 10 years.
- Copy: question and answers read as one sentence (intent wording rule); 48dp targets; large text scrolls; Reduce Motion; tap outside a field unfocuses (excludeFromSemantics).
- Targeted tests per task; full `flutter test` once at the end (the 3 healing goldens are known failures).

## Review Focus

1. A couple's edited template missing the target block (e.g. Groceries with its budget deleted) → plan created, answer ignored. Test in Task 1.
2. Retried create with the same id after a timeout → existing plan returned, not filled twice (no duplicate starter steps). Test in Task 1.
3. An answer for another category (a goals answer to Groceries) or an unknown key → `invalid_input` `{"field":"answers"}`, nothing created. Test in Task 1.
4. The partner never gets a "changed this plan" activity line for the fill-in. Test in Task 1.
5. A gallery-made category (seed_key NULL, gallery_key 'wedding') asks and fills like a starter. Tests in Tasks 1 and 3.

---

### Task 1: Server — answers in create_planning_entry

**Files:**
- Create: `supabase/migrations/20261214101100_planning_starter_answers.sql`
- Create: `supabase/migrations/20261214101110_planning_starter_answers_grants.sql`
- Create: `supabase/tests/planning_starter_answers_contracts.sql`
- Modify (contracts calling the old signature, if any break): `supabase/tests/planning_*_contracts.sql`

**Interfaces:**
- Produces: `public.create_planning_entry(p_id uuid, p_category_id uuid, p_title text, p_use_template boolean, p_currency text, p_answers jsonb DEFAULT NULL) RETURNS jsonb` (old 5-arg overload dropped; existing 5-arg callers keep working through the default).
- Produces: internal `public.planning_v2_apply_starter_answers(p_entry uuid, p_key text, p_answers jsonb, p_actor uuid) RETURNS void` and `public.planning_v2_check_starter_answers(p_key text, p_answers jsonb) RETURNS void` (raises `invalid_input` `{"field":"answers"}`).
- Produces: `get_planning_home` category objects gain `'template_key', coalesce(c.seed_key, c.gallery_key)`.
- Answer shapes (one object, exactly these keys per template key):
  - `goals`: `{"kind": "money"|"count"|"steps"|"habit", "target": int|null}` (target required null for steps; 1–7 for habit; 1…cap otherwise, null allowed = skip the detail)
  - `trips`, `next_visit`: `{"start": "YYYY-MM-DD", "end": "YYYY-MM-DD"|null}` (end ≥ start)
  - `wedding`, `baby`: `{"date": "YYYY-MM-DD"}`
  - `diet`: `{"per_week": 1..7}`
  - `groceries`, `wishlist`, `home_bills`: `{"budget": int}`
  - Any other key, or answers for a key not in this list: `invalid_input` answers. `p_answers` NULL or `{}` = no fill.

What the fill does (in a block with `set_config('planning.skip_activity','on',true)`, reset after):
- goals: first progress block → payload = existing payload minus mode/unit/checklist_block_id merged with the kind's payload (`money` → mode numeric unit money; `count` → numeric count; `steps` → mode checklist; `habit` → mode habit); `target_minor` = target, `target_currency` = entry currency when money. Unless habit: first date block → `date_start` = `planning_v2_local_today(actor) + interval '3 months'`. First checklist block, only if it has no live items → insert the kind's starter steps (below) with `planning_even_keys`.
- trips/next_visit: first countdown → `date_start`, `date_end`, payload minus `date_block_id`.
- wedding/baby: first date block → `date_start`.
- diet: first progress block with mode habit → `target_minor` = per_week.
- groceries/wishlist/home_bills: first budget block → `target_minor` = budget, `target_currency` = entry currency.
- Every touched block: `version = version + 1`, then `planning_v2_validate_block` must accept its payload/dates (call it; it raises on bad input).

Starter steps (owner reviews wording; ≤3):
- money: "Agree on the amount", "Decide where the savings live", "Set a monthly amount"
- count: "Decide what counts", "Pick a time to log it"
- steps: "Write the first step", "Do one step this week"
- habit: "Pick the days", "Decide what counts as done"

- [ ] **Step 1: Write the contract file** with one `DO` block per case, fixtures in the style of `planning_goal_take_out_contracts.sql` (own uuids prefix `7c6…`), `planning_v2_ensure_starters` to get the couple's starter categories, then `create_planning_entry(…, p_answers)`:
  - goals money 50000 → progress payload unit money, target 50000 GHS; Target date = today+3 months; countdown target_date = that date; Steps has the 3 money steps.
  - goals habit 4 → mode habit, target 4; Target date still NULL.
  - goals steps null → mode checklist; no target.
  - trips `{start, end}` → countdown own dates set, no date_block_id; date poll untouched.
  - wedding date → "The day" set; countdown target = it.
  - diet 5 → Cook at home target 5.
  - groceries 20000 → budget target 20000.
  - Review Focus 1: delete the Groceries template's budget block, then create with budget → succeeds, no budget block in the plan.
  - Review Focus 2: create twice with the same id and answers → one set of starter steps.
  - Review Focus 3: goals answer to groceries; `{"kind":"x"}`; habit target 9; budget 0; date "2027-13-40" → each raises, and no entry row with that id exists.
  - Review Focus 4: `planning_activity` (the table `planning_activity_record` writes) has no row for the new entry from the fill.
  - Review Focus 5: a category made with `create_planning_category_from_gallery(… 'wedding' …)` + answer date → filled.
  - `get_planning_home` returns `template_key` 'goals' for the goals starter.
  - EXPLOIT checks: `planning_v2_apply_starter_answers` and `planning_v2_check_starter_answers` not executable by anon/authenticated; `create_planning_entry(uuid,uuid,text,boolean,text,jsonb)` executable by authenticated only; the 5-arg overload no longer exists.
- [ ] **Step 2: Run it** — `psql -d attune_spec3a -v ON_ERROR_STOP=1 -q -f supabase/tests/planning_starter_answers_contracts.sql`. Expected: ERROR (function signature does not exist).
- [ ] **Step 3: Write the migration** (copy `create_planning_entry`, `get_planning_home` live; validate answers before the INSERT; call apply after `planning_v2_copy_blocks` only when a template was copied) and the grants file (REVOKE internal helpers from PUBLIC, anon, authenticated; `create_planning_entry` REVOKE PUBLIC, anon + GRANT authenticated; `get_planning_home` grants as its last grants file).
- [ ] **Step 4: Apply and run** — apply both files, then the new contracts. Expected: no output (ROLLBACK, green).
- [ ] **Step 5: Run every planning contract** — loop over `supabase/tests/planning*_contracts.sql`. Expected: all pass (fix callers of the old signature if any fail).
- [ ] **Step 6: Stage only** (no commit).

### Task 2: App data — template key, answers, the question table

**Files:**
- Modify: `lib/features/planning/data/planning_models.dart` (PlanningCategory: `final String? templateKey;` parsed from `template_key`, kept in `copyWith`)
- Modify: `lib/features/planning/data/planning_repository.dart:226` (createEntry: `Map<String, dynamic>? answers` → `'p_answers': answers` only when non-null)
- Create: `lib/features/planning/domain/planning_starter_questions.dart`
- Test: `test/features/planning/planning_starter_questions_test.dart`

**Interfaces:**
- Consumes: Task 1 answer shapes.
- Produces:
  - `sealed class PlanningStarterQuestion` with `GoalQuestion`, `DatesQuestion`, `DateQuestion({required String prompt, required String label})`, `TimesAWeekQuestion({required String prompt})`, `BudgetQuestion({required String prompt})`.
  - `PlanningStarterQuestion? planningStarterQuestion(String? templateKey)` — null for any key not in the nine.
  - Answer builders returning the exact Task 1 maps: `Map<String,dynamic> planningGoalAnswer(String kind, int? target)`, `planningDatesAnswer(DateTime start, DateTime? end)`, `planningDateAnswer(DateTime d)`, `planningTimesAWeekAnswer(int n)`, `planningBudgetAnswer(int minor)`.
  - Prompts (copy): goals "What are you working toward?"; trips/next_visit "Do you know your dates?"; wedding "When's the day?"; baby "When's the due date?"; diet "How many times a week do you want to cook at home?"; groceries "What's your budget for the shop?"; wishlist "What's your gift budget?"; home_bills "What's your monthly budget?".

- [ ] **Step 1: Write the failing tests**: each of the nine keys maps to its question type and prompt; `notes`, `todos`, `null` → null; builders produce `{'kind':'money','target':50000}`, `{'start':'2027-03-01','end':null}`, `{'date':'2027-06-01'}`, `{'per_week':4}`, `{'budget':20000}`; `PlanningCategory.fromJson({... 'template_key':'wedding'})).templateKey == 'wedding'`; `createEntry(answers: {...})` sends `p_answers` (FakePlanningGateway `callsTo('create_planning_entry')`), and without answers sends no `p_answers` key.
- [ ] **Step 2: Run** `flutter test test/features/planning/planning_starter_questions_test.dart`. Expected: compile FAIL (file missing).
- [ ] **Step 3: Implement** the domain file (new, may be dart-formatted), the model field and the repository parameter.
- [ ] **Step 4: Run** the test. Expected: all pass.
- [ ] **Step 5: Stage only.**

### Task 3: App UI — the question step in the New plan sheet

**Files:**
- Create: `lib/features/planning/presentation/widgets/planning_starter_question_step.dart`
- Modify: `lib/features/planning/presentation/screens/planning_category_screen.dart` (`_NewEntrySheet`, `_newEntry`)
- Modify: `lib/features/planning/presentation/widgets/progress_block_view.dart` (export the four kinds as `planningGoalKinds`, no behaviour change)
- Test: `test/features/planning/planning_starter_question_sheet_test.dart`

**Interfaces:**
- Consumes: `planningStarterQuestion`, the answer builders, `PlanningCategory.templateKey`, `createEntry(answers:)`.
- Produces: the sheet result type becomes `({String title, bool useTemplate, Map<String, dynamic>? answers})`; `_NewEntrySheet({String? templateKey})`.
- `PlanningStarterQuestionStep({required PlanningStarterQuestion question, required String currency, required ValueChanged<Map<String,dynamic>?> onDone})` — `onDone(null)` = Skip.

Behaviour:
- Save with a title and Use template on, and a question for the key → the sheet shows the step (header title kept "New plan", a back arrow returns to the title; header pill **Create**; a **Skip** text button under the content). Otherwise Save pops as today.
- Goal: the four kinds as rows on one flat CardInkWell (elevation 0, vertical padding Spacing.lg, as the countdown picker), then for money an amount field (`planningMoneyHint`, suffix currency), count a number field, habit the wheel of 1–7 (`showWheelPickerSheet` style or an inline `CupertinoPicker`), steps none. The app maps its `checklist` kind to the answer value `steps` (spec wording). Create is enabled once a kind is chosen; an empty detail sends `target: null`.
- Dates: two rows "I know them" (opens `showAppDateRangePicker`; a single day sends end null) / "Not yet" (= Skip).
- Date: a row opening `pickPlanningDate`; the chosen date shows in the row.
- Times a week: inline wheel 1–7, default 3.
- Budget: amount field with `planningMoneyHint(currency, 100)`.
- The step is scrollable at large text; the whole sheet unfocuses on outside tap.

- [ ] **Step 1: Write the failing widget tests** (pump the category screen with a FakePlanningGateway whose home has a category `template_key` X; open New plan; enter a title; Save):
  - goals: step shows "What are you working toward?"; tap "Reach an amount", type 500 → Create → `create_planning_entry` called once with `p_answers == {'kind':'money','target':50000}` (currency 2 digits) and `p_use_template` true.
  - goals habit: choose "Build a habit", wheel default 3 → `{'kind':'habit','target':3}`.
  - Skip → `create_planning_entry` without `p_answers`.
  - groceries: "What's your budget for the shop?" → 200 → `{'budget':20000}`.
  - trips "Not yet" → no `p_answers`.
  - Start blank → no step; `p_use_template` false.
  - a category with `template_key` 'notes' and one with null → no step.
  - gallery category (`seed_key` null, `template_key` 'wedding') → "When's the day?" step.
  - 200% text: the step doesn't overflow (`takeException` null).
- [ ] **Step 2: Run** `flutter test test/features/planning/planning_starter_question_sheet_test.dart`. Expected: FAIL (no step).
- [ ] **Step 3: Implement** the step widget (new file) and wire `_NewEntrySheet`/`_newEntry` (pass `_category.templateKey`; send `answers`).
- [ ] **Step 4: Run** the test, then `flutter test test/features/planning/` . Expected: all pass (update any test that typed the old sheet result).
- [ ] **Step 5: Stage only.**

### Task 4: Manual, memory, full suite

**Files:**
- Modify: `lib/app/documentations/user_manual/data/planning_docs.dart` (one paragraph: "Starting from a template asks one question…", per the existing topic style)
- Test: existing documentation guard tests.

- [ ] **Step 1:** Add the manual paragraph; run `flutter test test/app/documentations` (or the guard test that covers DocumentationRegistry). Expected: pass.
- [ ] **Step 2:** Run the full suite `flutter test` (redirect to a file; read the tail). Expected: only the 3 healing goldens fail.
- [ ] **Step 3:** Update the memory status file with the 2 new migrations to deploy (20261214101100/101110). Stage only; report to the owner.
