# Planning: "Ama ticked off …" — Implementation Plan

> Subagent-driven, 2 phases run in parallel against the fixed contract below. Each: tests first, independent review, fix pass. Checklist v3.1 evidence in each phase report (the tick-selection rule is algorithmic).

**Goal:** When one partner ticks off a to-do, the other partner, the next time they open the couples journal's Planning home, sees a snackbar naming it (or how many) and the app's petals — once per tick, on any phone.

**Owner-approved rules (2026-12-04, in chat):**
1. Only to-dos: checklist items that were to-dos (an owner who is a member, or a due date, or in the To-dos starter category). Never bills (expenses lines), never plain checklist lines.
2. One snackbar however many: one tick → `Ama ticked off "Pay the rent".`; several → `Ama ticked off 3 to-dos.` Petals with it.
3. Once per tick per person across phones: a server "last seen" marker per person per relationship.
4. Not shown: the viewer's own ticks; items unticked since; deleted items / plans / categories (deleted or hidden), templates, archived plans; ticks older than 14 days.
5. Once, the first time Planning home opens (after the setup gate, after its first home read). Quiet for a while and reduce motion: no petals, the snackbar still shows.
6. Partner's first name; never "your partner" unless the name is unknown (then `Your partner ticked off …`); never "you both".

## Contract (both phases build to this exactly)

Migration `supabase/migrations/20261204100000_planning_partner_ticks.sql` + `20261204100010_planning_partner_ticks_grants.sql`.

Table `planning_tick_seen(relationship_id uuid, user_id uuid REFERENCES auth.users ON DELETE CASCADE, seen_at timestamptz NOT NULL, PRIMARY KEY (relationship_id, user_id))`, FK to relationships(id) ON DELETE CASCADE, RLS on, no policies, no client grants (service_role full, as `_grants.sql` siblings do). Backfill at deploy: one row per member of every relationship row, `seen_at = now()` (no flood of old ticks on the first open after deploy). A missing row (new couple later) means "since 14 days ago".

`list_planning_partner_ticks(p_relationship_id uuid) RETURNS jsonb` — STABLE, SECURITY DEFINER, `planning_v2_actor` member check, never writes. Returns:
```json
{"ticks": [{"id": "<item uuid>", "text": "Pay the rent", "entry_id": "<uuid>", "entry_title": "This month", "checked_at": "<timestamptz>"}],
 "count": 3, "partner_name": "Ama Mensah" | null, "until": "<max checked_at>" | null}
```
Ticks: `planning_block_items` with `checked_at IS NOT NULL`, `checked_by` = the other member of the relationship (not the caller, and a member), `checked_at > greatest(coalesce(seen_at, '-infinity'), now() - interval '14 days')`, item not deleted, block a live `checklist`, plan live (`deleted_at IS NULL`, `NOT is_template`, `status = 'active'`), category live (not deleted, not hidden), and the item is a to-do: `assigned_to IN (user_a, user_b) OR due_date IS NOT NULL OR category.seed_key = 'todos'`. Order `checked_at DESC, id`; `ticks` capped at 20, `count` = all matching; `until` = max checked_at over all matching (null when none). `partner_name` = the partner's `users.display_name`.

`mark_planning_partner_ticks_seen(p_relationship_id uuid, p_until timestamptz) RETURNS void` — member check; upsert `seen_at = greatest(existing, least(p_until, now()))` (never moves back, never into the future); null p_until → no-op.

Grants: REVOKE PUBLIC/anon, GRANT EXECUTE authenticated on both RPCs; table REVOKE ALL from PUBLIC/anon/authenticated, GRANT ALL to service_role.

Older server (RPC missing: PostgrestException code PGRST202 or 42883) → the client shows nothing, silently. Any other error → nothing, silently (it's a nicety; never an error state).

## Global constraints
- SQL contracts only on local `attune_spec3a` (or a clone you create and drop). Never attune_test; never run local_pg_setup.sh / local_pg_grants.sql (you may add a line to scripts/local_pg_grants.sql, not run it).
- Never `dart format` existing files (new files only). Don't touch Games, Opinions client code, Profile, auth_exports.dart. Never update the 3 healing journal_list goldens.
- No commits, no deploys.
- l10n in lib/i10n/app_en.arb, regen: `flutter gen-l10n --arb-dir=lib/i10n --template-arb-file=app_en.arb --output-dir=lib/i10n/generated --output-localization-file=app_localizations.dart --no-synthetic-package`.
- Reuse: `showPetalBloom` (lib/core/ui/motion/petal_bloom.dart), `isQuietProvider` (must be `ref.watch`ed), `hapticsProvider` (FakeHaptics in tests), `context.showInfoSnackbar(message, actionLabel:, onAction:)`, `openPlanningTodo`/plan-opening helpers already in planning.

## Phase 1 — server
- The migration pair above + `supabase/tests/planning_partner_ticks_contracts.sql` (BEGIN … ROLLBACK, runnable with psql on attune_spec3a) covering: partner tick returned; own tick not; plain checklist line (no owner, no date, not in To-dos) not; owner tick, due-date tick, To-dos-category tick returned; bill (expenses) not; unticked not; deleted item/plan/category, hidden category, template, archived plan not; older than 14 days not; after mark-seen not, newer tick after mark-seen yes; mark never moves back / never future / null no-op; missing seen row = 14-day window; backfill row exists for existing members; cap 20 with true count; `until` = max; partner_name; non-member refused; anon has no EXECUTE; authenticated has no table access.
- Apply both migrations to attune_spec3a, run the contracts, report output.

## Phase 2 — client
- `lib/features/planning/data/planning_partner_ticks.dart` (new): model `PlanningPartnerTicks {ticks, count, partnerName, until}` + `PlanningPartnerTick {id, text, entryId, entryTitle, checkedAt}`; repository methods `listPartnerTicks(relationshipId)` / `markPartnerTicksSeen(relationshipId, until)` on the existing planning repository (follow its RPC style) — missing RPC → empty.
- `PlanningHomeScreen`: once per screen visit, after the setup gate is open and the first home read has data, read the ticks; if `count > 0`: medium haptic, petals unless quiet (watched) or reduce motion (showPetalBloom already skips), snackbar, then mark seen with `until`. Never twice in one visit; a failed read or mark is silent. Never shown with the setup flow on screen.
- Copy (arb, sentence case): `partnerTicks_one` = `{name} ticked off "{task}".`; `partnerTicks_many` = `{name} ticked off {count} to-dos.` (ICU plural not needed: count ≥ 2); name = the partner's first name (first word of display_name, trimmed); unknown → `partnerTicks_oneUnnamed` `Your partner ticked off "{task}".` / `partnerTicks_manyUnnamed` `Your partner ticked off {count} to-dos.` A very long task name is shortened with an ellipsis at 40 characters.
- Snackbar action `See` (`partnerTicks_see`): when every tick is in one plan, opens that plan the way Recent rows open a plan; otherwise no action.
- Screen reader: the snackbar text is announced (showInfoSnackbar does, verify).
- Tests (widget, with a fake gateway): one tick → text + petals + haptic + mark called with until; several → count text; several plans → no See; one plan → See opens it; quiet → no petals, snackbar yes; reduce motion → no petals; count 0 → nothing, no mark; RPC missing → nothing; RPC error → nothing, no error UI; shown once per visit (rebuild/refresh doesn't repeat); not while setup flow shows; no name → "Your partner"; long task name shortened; 200% text snackbar fits.
