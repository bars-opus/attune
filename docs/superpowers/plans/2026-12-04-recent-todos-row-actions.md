# Recent + To-dos row actions — Implementation Plan

> One phase, subagent-driven: tests first, independent review, fix pass.

**Goal:** The couples journal's Recent rows and To-do rows get the same hidden-action pattern the personal journal and category plan lists already have (long-press menu, screen-reader custom actions), instead of a visible "more" button.

**Owner-approved (2026-12-04, in chat):**
1. **Recent rows** (lib/features/planning/presentation/widgets/planning_recent.dart; Planning home's Recent section and the Recent screen): long-press → **Pin / Unpin**, **Delete**; swipe right to delete, swipe left to pin/unpin — exactly what plan rows inside a category do (planning_category_screen.dart, the row with `_menu`, `_swipeBackground`, `Dismissible`, `customSemanticsActions`, `_EntryAction`, the Delete-with-Undo snackbar). **Reuse, don't copy:** extract that row behaviour into one shared widget/helper (e.g. `lib/features/planning/presentation/widgets/planning_entry_actions.dart`) used by both the category list and Recent. Category list behaviour must stay byte-for-byte the same (its existing tests stay green).
2. **To-do rows** (lib/features/planning/presentation/widgets/planning_todo_row.dart; used by planning_todos_card.dart on Planning home and planning_todos_screen.dart): long-press → **Open plan**, **Change due date** (the app's existing date picker the checklist uses for due dates; include "No due date" to clear), **Assign to** → `<partner first name>` / `Me` / `No one` (the same choices and wording the checklist's assign control uses; reuse it). No swipe, no delete. Ticking stays on the tick box. Bills (`isBill`) get only **Open plan**.
   - Saving goes through the same path the plan's checklist uses to edit an item (`update_planning_block_item` via the repository/controller — check `PlanningRepository.updateItem` needs `text`, `version`, `section`: find out what passing `section: null` does on the server (supabase/migrations, `update_planning_block_item`) and never clear a section the item has — if the to-do model lacks `section`, carry it from the list read or use a path that leaves it alone; ruling + test required). Conflict (stale version) → the app's existing calm conflict handling, then refresh the list. Afterwards the To-dos list (card + screen) refreshes so a to-do that no longer qualifies (no owner, no date, not in To-dos) leaves calmly.
3. **Screen readers:** every action is also a custom semantics action on the row (as the category rows do), labelled with the same words.
4. Copy: never "you both"/"both of you"; partner by first name.

## Global constraints
- Flutter 3.29.1, Riverpod 2.6. Never `dart format` existing files (only new files). Don't touch Games, Opinions, Profile, auth_exports.dart. Never update the 3 healing journal_list goldens; update other goldens only if this change intentionally alters them (say which).
- No commits, no deploys, no server changes (if a server change seems needed, stop and report).
- Reuse universal widgets (GlassMenu/GlassMenuItem/bottom sheets the category row uses, the checklist's date and assign pickers). Never a second version of a widget.

## Tests
- Recent: long-press shows Pin/Delete; Pin calls the same RPC as the category row and the row shows pinned; Delete removes with Undo; swipe right deletes, swipe left pins; custom semantics actions present; category list tests unchanged and green.
- To-dos (card and screen): long-press shows Open plan / Change due date / Assign to; each saves via update with the right payload and keeps the section; "No due date" clears; Assign to partner/me/no one; a to-do that stops qualifying leaves; bill shows only Open plan; conflict path; custom semantics actions; 200% text menu fits; tick box still ticks; tap still opens.
