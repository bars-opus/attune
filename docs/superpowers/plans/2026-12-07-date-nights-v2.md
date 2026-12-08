# Date nights v2 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans (owner: native build on main, no commits, one final Opus review).

**Goal:** Date nights plans that count their spend, keep photos, start from the idea's details, and a log that remembers.

**Architecture:** Server RPCs/migrations on attune_spec3a (owner deploys), Riverpod providers + existing Planning widgets; no new flag (Round 7's `planning_workspace_r7` gates Date nights).

**Tech Stack:** Flutter, Riverpod, Supabase plpgsql.

**Spec:** docs/superpowers/specs/2026-12-07-date-nights-v2-design.md

## Global Constraints

- Migrations 20261214102300… with `_grants` twins; SQL only on attune_spec3a; never dart format pre-existing files.
- Copy: "When's the date?" (label "The date"); "How was {title}? Add what you loved."; "Not now"; "Last time: {Month YYYY}"; Photos block title "Photos".
- No counts in Date nights; the nudge is in-app only.
- Targeted tests per change; Planning folder + contracts at the end.

## Review Focus

1. Plan this date retried after a dropped answer: one plan (idempotent by p_id), note/link not doubled.
2. An idea from another couple / a names list / a non-idea passed to plan_planning_date_idea → refused.
3. Surprise us when every match was planned recently → still picks (no empty result).
4. The nudge never shows for a date with "What we loved" written, a future date, or after "Not now".
5. Link previews: an idea's url changing clears its old preview; other couples can't request it.

---

### Task 1: Template + starter question (Phase 1, migration 102300)

**Files:** `supabase/migrations/20261214102300_planning_date_nights_v2_template.sql` (+102310), contract `supabase/tests/planning_date_nights_v2_contracts.sql`; `lib/features/planning/domain/planning_starter_questions.dart`; test `test/features/planning/planning_date_nights_v2_test.dart`.

- Template blocks: expenses after budget, photo "Photos" after "What we loved"; version+1; idempotent (skip when already present).
- `planning_v2_check_starter_answers` / `planning_v2_apply_starter_answers`: `date_nights` with wedding/baby.
- App: `'date_nights' => DateQuestion(prompt: "When's the date?", label: 'The date')`.
- [ ] contract red → migration → green; Dart test (question for date_nights) red → green.

### Task 2: Ideas carry over (Phase 2, migration 102400)

**Files:** migration `20261214102400_planning_date_ideas_v2.sql` (+102410); contract (same file, section 2); models/repository/providers; `pick_list_block_view.dart`, `date_surprise_sheet.dart`.

**Interfaces:**
- Column `planning_entries.source_idea_id uuid REFERENCES planning_block_items(id) ON DELETE SET NULL`.
- Pick list fields accept `url` (http(s), ≤2048, or null; a changed url clears `link_preview`); `planning_wish_preview_target` / `set_planning_wish_preview` accept a pick_list `ideas` item.
- `plan_planning_date_idea(p_id uuid, p_idea_id uuid, p_date date, p_currency text) RETURNS jsonb` (the entry detail, as create_planning_entry): idea must be a live item of an `ideas` pick list in the caller's Date nights bank; creates via create_planning_entry(p_id, bank's category, idea text, true, currency, date answer or NULL); writes the note under "The plan" (text block payload delta + plain_text); inserts a Link block `{"url", "label":"Link"}` after "The plan" when the idea has a url; sets source_idea_id. Retried p_id → the existing plan, untouched.
- `surprise_planning_date`: drop ideas with a live plan from them created in the last 30 days, unless that leaves none.
- `list_planning_idea_last_dates(p_block_id uuid) RETURNS jsonb` `{"<item_id>":"YYYY-MM-DD"}`: latest past When date (else created day) of live plans made from each idea.
- App: `PlanningRepository.planDateIdea(...)`, `savePick(... url)`, `ideaLastDates(blockId)`; the idea sheet gets a Link field; rows show the wish link card and "Last time: March 2026"; `planDateFromIdea` asks "When's the date?" (date sheet, dismiss = no date) then calls planDateIdea.
- [ ] contract cases (carry note+link, retry once, foreign idea refused, names list refused, surprise skip + fallback, last dates, url on idea + preview target) red → green; widget tests (link field saves url, Plan this date sends p_idea_id + p_date, "Last time") red → green.

### Task 3: Nudge + photo log (Phase 3, migration 102500) + manual

**Files:** migration `20261214102500_planning_date_log_photo.sql` (+102510); `planning_category_screen.dart`; `planning_models.dart` (`PlanningDateLogRow.photoPath`); `planning_docs.dart`.

- `list_planning_date_log` rows gain `photo_path` (first path of the first Photos block).
- Nudge: `bool planningLovedNudge(PlanningDateLogRow r, DateTime today)` — date end (or start) 1..3 days before today and `loved` empty. Header shows a card for the newest such row unless dismissed (SharedPreferences key `planning_loved_nudge_dismissed`, a set of entry ids). Tap → open plan; "Not now" → dismiss.
- Log row shows a 40px rounded thumbnail (signed URL) when photo_path.
- Manual: Date ideas topic text gains link, Last time, When's the date, Photos.
- [ ] contract (photo_path) red → green; domain + widget tests (nudge window, dismissed, thumbnail) red → green.

### Final

- [ ] `flutter test test/features/planning test/app/documentations`; all planning_* contracts.
- [ ] Fresh Opus review; fix Critical/Important (and minors, owner preference) test-first.
- [ ] Memory status + MEMORY.md line.
