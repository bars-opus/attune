# "How this plan works" notes Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** After the last block of a plan made in a template category, show up to four static notes explaining the features the plan actually has.

**Architecture:**
- A pure domain function maps the plan's blocks to features, dedupes them, keeps the four highest-priority ones, and returns them in block order with their copy.
- A small widget renders a "How this plan works" heading plus one `SemanticContainerWidget` per note.
- The plan screen puts the widget in its list footer.
- Nothing is stored anywhere.

**Tech Stack:** Flutter, Riverpod.

**Spec:** docs/superpowers/specs/2026-12-06-plan-how-it-works-notes-design.md

## Global Constraints

- Work on main; no commits unless the owner asks.
- `dart format` only the new files, never the pre-existing ones (planning_entry_screen.dart).
- No server, migration, device storage or dismiss.
- Reuse `SemanticContainerWidget`, in the info tint (`scheme.info`, background `scheme.info.withValues(alpha: 0.1)`, border `scheme.info`), as the goal's "Follows your … checklist" note does (progress_block_view.dart).
- Template entries (`entry.isTemplate`) show no notes. Categories without a template show no notes.
- Copy:
  - plain and short (title ≤ 5 words, body ≤ 2 sentences);
  - every claim true of the current code;
  - no "both of you" (use "you" or the couple's name);
  - no AI or data-training promises.
- Targeted tests per change; the Planning suite at the end.

## Review Focus

1. **A gallery category** (Wedding, Baby, Moving house, Next visit made from the gallery) has `categorySeedKey == null`. Its plans must still show notes: they read the category's `templateKey` from `planningHomeProvider`. → Task 2 test "gallery category: notes shown".
2. **A plan opened from Recent before Planning's home has loaded:**
   - a starter category still shows its notes (from `categorySeedKey`);
   - a gallery one shows them once home loads;
   - neither throws.
   → Task 2 test "home not loaded: starter notes from the seed key".
3. **Large text (2.0):** the notes wrap and nothing is clipped or overflows. → Task 2 test "large text: no overflow".
4. **Duplicate features** (Baby has two checklists; Goals has a checklist and a progress block in steps mode): one note per feature. → Task 1 test "one note per feature".
5. **Unsupported or future block types** never crash and add no note. → Task 1 test "unsupported adds nothing".

---

### Task 1: Feature notes (domain)

**Files:**
- Create: `lib/features/planning/domain/planning_feature_notes.dart`
- Test: `test/features/planning/planning_feature_notes_test.dart`

**Interfaces:**
- Produces:
  - `enum PlanningFeature { shoppingList, checklist, goal, habit, budget, expenses, datePoll, countdown, dualClock, wishlist, pickList, table, place, date, link, photo, text }`
  - `typedef PlanningFeatureNote = ({PlanningFeature feature, String title, String body});`
  - `PlanningFeature? planningFeatureOf(PlanningBlock b)`. Mapping:
    - a checklist with `isGroceries` → shoppingList;
    - a progress block with `progress?.isHabit` → habit;
    - other progress blocks → goal;
    - unsupported → null;
    - every other type maps by its own name.
  - `List<PlanningFeatureNote> planningFeatureNotes(List<PlanningBlock> blocks, {int max = 4})`:
    - dedupe by feature at its first block;
    - when there are more than `max`, keep the `max` with the highest priority;
    - return them in the order of their first block.
  - Priority, high → low (least discoverable actions first): shoppingList, datePoll, wishlist, budget, habit, goal, expenses, dualClock, pickList, countdown, checklist, table, place, link, photo, date, text.

- [ ] **Step 1: Write the failing tests** (build blocks with `PlanningBlock.fromJson(fakeBlockJson(...))` from `support/fake_planning_gateway.dart`):
  - `groceries: shopping list then budget` → features `[shoppingList, budget]`. The shoppingList note's body mentions "I'm at the shop".
  - `one note per feature`: two checklists plus a progress block (`mode: checklist`) → `[checklist, goal]`, in block order.
  - `at most four, highest priority, in block order`: blocks text, date, countdown, datePoll, expenses, dualClock, checklist (the Next visit shape plus text and date) → exactly 4, `[countdown, datePoll, expenses, dualClock]`.
  - `unsupported adds nothing`: an unsupported block → `[]`.
  - `text only` (Notes/Everyday) → `[text]`.
  - `copy rules`: for every `PlanningFeature`:
    - a non-empty title of ≤ 5 words;
    - a body with ≤ 2 sentences;
    - no "both of you" in title or body.

- [ ] **Step 2: Run** `flutter test test/features/planning/planning_feature_notes_test.dart`. Expected: FAIL (file missing).

- [ ] **Step 3: Implement the copy and the functions.** Write each note's copy only after reading that feature's block view, so every sentence is true. Examples:
  - shoppingList: "I'm at the shop" opens the in-store view, items sort by aisle, priced items add up to the Estimated total;
  - budget: what Counts means, Budget vs Breakdown;
  - datePoll: each of you votes and a date is picked;
  - wishlist: what is hidden from whom (check wishlist_block_view for the exact rule).

  The copy stays in this file, one `switch` on `PlanningFeature`. `dart format` the new file.

- [ ] **Step 4: Run** the same command. Expected: PASS.

### Task 2: The section on the plan

**Files:**
- Create: `lib/features/planning/presentation/widgets/planning_feature_notes_section.dart`
- Modify: `lib/features/planning/presentation/screens/planning_entry_screen.dart`, the `ReorderableListView.builder` `footer:` (≈ line 709)
- Test: `test/features/planning/planning_feature_notes_section_test.dart`

**Interfaces:**
- Consumes: `planningFeatureNotes`, `PlanningFeature`.
- Produces: `PlanningFeatureNotesSection({Key? key, required List<PlanningBlock> blocks})`. It renders nothing (`SizedBox.shrink()`) when there are no notes. Otherwise it renders:
  - `Gap(Spacing.lg)`;
  - the heading "How this plan works" (`titleMedium`, `Semantics(header: true)`);
  - `Gap(Spacing.sm)`;
  - each note as `SemanticContainerWidget(title, content: body, icon, …info tint)`, with `Gap(Spacing.sm)` between notes;
  - each note wrapped in `Semantics(container: true, label: '$title. $body', excludeSemantics: true)`.

  Icons are one `switch` in the widget file, using the icons the add-block picker uses for each type where one exists.

- [ ] **Step 1: Write the failing tests**, pumping `planningTestApp` with `PlanningEntryScreen` and the fake gateway (see `planning_groceries_budget_test.dart` for the pattern):
  - `groceries plan: heading and the shop note after the last block`: the heading's top is below the budget block's bottom (scroll to it first).
  - `template entry: no notes`: `fakeEntryDetailJson` with `is_template: true` → no "How this plan works".
  - `custom category: no notes`:
    - `category_seed_key: null`;
    - home lists the category with no `seed_key`, `gallery_key` or `template_key`;
    - → none.
  - `gallery category: notes shown`:
    - `category_seed_key: null`;
    - home lists the category with `gallery_key: 'wedding'`;
    - → the heading shows.
  - `home not loaded: starter notes from the seed key`:
    - `category_seed_key: 'groceries'`;
    - `get_planning_home` never completes (a `Completer`);
    - → the heading shows, and there are no exceptions.
  - `large text: no overflow`: `textScaler` 2.0, Groceries plan, scroll to the end → `tester.takeException()` is null.
  - `a note reads as one sentence`: `find.bySemanticsLabel(RegExp(r"^.+\. .+"))` finds one per note.

- [ ] **Step 2: Run** `flutter test test/features/planning/planning_feature_notes_section_test.dart`. Expected: FAIL.

- [ ] **Step 3: Implement the widget** (new file, `dart format` it). Then add it in the screen. Do not format the screen.
  - `footer:` becomes a `Column(crossAxisAlignment: stretch, children: [if (shows) PlanningFeatureNotesSection(blocks: d.blocks), const SizedBox(height: Spacing.xxl * 2)])`.
  - `shows = !d.entry.isTemplate && templateKey != null`.
  - `templateKey` is `d.entry.categorySeedKey`, else the home category's `templateKey`:
    ```dart
    ref.watch(planningHomeProvider(relationshipId)).valueOrNull
        ?.where((c) => c.id == d.entry.categoryId).firstOrNull?.templateKey
    ```
    Use the relationship id the screen already holds in `_args`.

- [ ] **Step 4: Run** the section test, then `flutter test test/features/planning/`. Expected: all pass.

- [ ] **Step 5: Hand back to the owner.** Report the notes' copy, listed per feature, for the owner to review the wording. No commit.
