# To-dos: Done tab + sequential tick — Implementation Plan

> Subagent-driven, 2 phases in parallel against the fixed contract below; tests first, independent review, fix pass. Checklist v3.1 evidence for the selection rule.

**Owner request (2026-12-04, in chat):** On the To-dos See all screen, add a **Done** tab to the right of Overdue so people can see completed to-dos. And ticking a to-do should be sequential: the box ticks, then the petals, then — once the petals finish — the row animates out with the same removal animation the notes/journal/checklist lists use (`AnimatedKeyedColumn`, lib/core/ui/motion/animated_keyed_column.dart), instead of vanishing while the petals play.

**Defaults I set (owner may adjust):**
- Done shows to-dos ticked in the **last 30 days**, newest first, up to 100 ("Older ones stay in their plans" line when truncated).
- Each Done row: ticked box, the to-do, its plan, and "Ticked by Ama - 3 Dec" / "Ticked by you - 3 Dec" (MyDateFormat, joined with MyDateFormat.join). Partner by first name; never "you both".
- Unticking in Done puts it back (the existing un-check path + Undo snackbar); it animates out of Done the same way (no petals for unticking).
- Done is a shared view (both partners' ticks), no Mine/Both split.
- Bills never appear in Done.

## Contract
Migration `supabase/migrations/20261204200000_planning_done_todos.sql` + `20261204200010_planning_done_todos_grants.sql`.

`list_planning_done_todos(p_relationship_id uuid) RETURNS jsonb` — STABLE SECURITY DEFINER, `planning_v2_actor` member check, never writes. Same to-do rule and joins as the latest `list_planning_todos` (supabase/migrations/20261203400000_planning_personalised_starters.sql section 9: live plan/category, not template, status active, checklist items with a member owner or a due date, or any checklist item in the To-dos starter category) **but** `checked_at IS NOT NULL AND checked_at > now() - interval '30 days'`, checklist only (no expenses/bills), item not deleted. Order `checked_at DESC, id`; cap 100 with `truncated`. Returns
```json
{"todos": [{"id","kind":"todo","text","assigned_to","due_date","version","block_id","entry_id","entry_title","in_todos_category","checked_at","checked_by","category":{"id","name","icon","color","seed_key"}}],
 "members": [{"id","display_name"}], "truncated": false}
```
(`assigned_to` normalised as list_planning_todos does; `checked_by` null if not a member.) Grants: REVOKE PUBLIC/anon, GRANT EXECUTE authenticated. Add an index only if the plan shows it's needed (ticked items by relationship + checked_at; `planning_block_items_checked_idx` may already exist from 20261204100000 — check).

Older server (PGRST202/42883) → the client hides the Done tab.

## Global constraints
- SQL only on local `attune_spec3a` (or a clone you create and drop); never attune_test; never run local_pg_setup.sh / local_pg_grants.sql (you may add one line to local_pg_grants.sql).
- Never `dart format` existing files. Don't touch Games, Opinions, Profile, auth_exports.dart. Never update the 3 healing journal_list goldens (they already fail).
- No commits, no deploys. l10n in lib/i10n/app_en.arb + regen (command in earlier plans: `flutter gen-l10n --arb-dir=lib/i10n --template-arb-file=app_en.arb --output-dir=lib/i10n/generated --output-localization-file=app_localizations.dart --no-synthetic-package`).
- Reuse: TabsWithContent/AppTabItem (the screen already uses it), PlanningTodoRow, AnimatedKeyedColumn, showPetalBloom, hapticsProvider, isQuietProvider (ref.watch), the existing tick/untick + Undo path (`tickPlanningTodo`, `PlanningTodosController.tick/undo`, outbox CheckItemOp), PlanningEmptyState, PlanningEntriesSkeleton.

## Phase 1 — server
Migration pair + `supabase/tests/planning_done_todos_contracts.sql` (BEGIN…ROLLBACK): ticked owner/due/To-dos-category items listed; open items not; plain checklist line not; bills not; older than 30 days not; deleted item/plan/category, hidden category, template, non-active plan not; order newest first; cap 100 + truncated; checked_by/assigned_to normalisation; non-member refused; anon no EXECUTE. Apply to attune_spec3a and run.

## Phase 2 — client
1. **Done tab** (right of Overdue, icon `Icons.task_alt_rounded`, label "Done"): its own provider/repository call (`listDoneTodos`), loads when the screen opens; skeleton while loading; calm error state with Retry; empty state "Nothing ticked off in the last 30 days." Missing RPC → no Done tab. Pull to refresh. Rows show ticked; tap opens the plan; long-press menu: Open plan only (no due/assign edits on done items). Untick → un-check + Undo snackbar, row animates out of Done; the open lists refresh. Ticking anywhere refreshes Done.
2. **Sequential tick** (home To-dos card AND every open tab of the screen): tap → the box shows ticked at once + medium haptic → petals from the box (unless quiet/reduce motion) → when the petals finish (PetalBloom's own end; expose an onDone/Future from showPetalBloom without changing its look) the row is removed and AnimatedKeyedColumn animates it out. No petals (quiet): hold ~400 ms then animate out. Reduce motion: hold briefly, then it simply goes (AnimatedKeyedColumn already lands at once). The server call and Undo snackbar happen at tap time as now; Undo before removal keeps the row (box unticks); Undo after brings it back. A failed tick: the box unticks and the row stays (existing calm error). Ticking several quickly: each follows its own sequence; no row jumps.
3. Tests: Done tab order/labels/icons; rows and "Ticked by" copy; empty/loading/error/missing-RPC; untick from Done; sequence timing (box ticked immediately, row still present while petals play, gone after); quiet hold; reduce motion; Undo during the sequence; failure; two quick ticks; home card same sequence; 200% text; tap targets.
