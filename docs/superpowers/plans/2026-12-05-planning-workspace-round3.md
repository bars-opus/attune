# Planning Workspace Round 3 (Groceries) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The Groceries shopping list gets a price per item and an "Estimated total" that really counts (Σ price × quantity of open items). Items sort into aisles by themselves, and a move to another aisle is remembered for the plan. Ticked items go to "Bought before", where one tap adds them again. "I'm at the shop" sends the partner one calm push and opens a large, live, aisle-sorted tick view. "Done shopping" ends the trip and can log the total as a shared expense (in Home & bills if there is one, else in this plan).

**Architecture:**
- **Server:**
  - A shopping list is a `checklist` block whose payload has `"mode":"groceries"`. The server keeps `mode` on every update, the way it keeps a photo block's `paths`. The Groceries starter v3 and a backfill set it.
  - The aisle is the item's existing `section`.
  - The price per unit reuses `amount_minor`/`currency`, written through a new `price_minor` details key on `update_planning_block_item`.
  - A per-plan memory table `planning_grocery_aisles` is filled by a trigger whenever an item's section changes in a groceries list. The block object returns it as `aisle_memory`.
  - A budget can count a groceries list (`source = 'groceries'`).
  - Trips live in `planning_shop_trips` and are run by two RPCs. The push goes on the existing `scheduled_notifications` queue, with the activity job's drop rules (mute, quiet hours, inactive couple).
- **Client:**
  - A pure domain file holds the fixed English aisle word list, the classifier, grouping, the estimate and "Bought before".
  - `ChecklistBlockView` gains a groceries mode: aisle groups, price on the row, Bought before, a trip banner and "I'm at the shop". This is not a second checklist widget.
  - The shared details sheet gains Aisle (a GlassSelect) and Price.
  - A new `PlanningShopScreen` and `DoneShoppingSheet`.
  - The budget view gets labels and an aisle chart for a groceries source.
  - Everything is behind `planning_workspace_r3`.

**Tech Stack:** Flutter 3.29 / Dart 3.7, Riverpod 2.6, Supabase (Postgres plpgsql), OneSignal via `process-scheduled-notifications` (unchanged).

**Spec:** `docs/superpowers/specs/2026-12-04-planning-workspace-upgrade-design.md` (Round 3, Anti-goals, Constraints, "Calls made after the builder check"). Standing brief: `.superpowers/sdd/rounds-2-7-brief.md`.

## Global Constraints

- Work on `main` in the owner's working tree, on top of uncommitted Rounds 1–2. **No git commit/push/stash/reset/checkout**. Every "Commit" step means: leave it uncommitted and list the files. Ledger: `.superpowers/sdd/2026-12-05-planning-workspace-round3/progress.md`.
- Never `dart format` a pre-existing file. New files may be formatted.
- Migration timestamps are `20261207100000`+. Each migration has a `…10` `_grants` sibling:
  - REVOKE from PUBLIC and anon.
  - GRANT EXECUTE to authenticated only on client RPCs.
  - Helpers and trigger functions also REVOKE from authenticated.
  - New tables: RLS on, no policies, REVOKE ALL from PUBLIC/anon/authenticated.
- **Re-create every function from its LIVE definition** (`pg_get_functiondef` on attune_spec3a) at build time, never from an older migration file. Round 2's fix pass may have changed these: `planning_v2_validate_block`, `update_planning_block`, `planning_v2_block_object`, `planning_v2_block_computed`, `planning_v2_copy_blocks`, `update_planning_block_item`, `planning_v2_details_keys`, `planning_v2_check_details`.
- SQL runs only on local `attune_spec3a` (`psql -d attune_spec3a`).
  - Contracts: `supabase/tests/planning_*contracts.sql`.
  - Fixtures: `supabase/tests/support/planning_r1_fixtures.sql`.
  - Runner: `bash .superpowers/sdd/2026-12-04-planning-workspace-round1/contracts.sh`.
- Pre-launch: RPCs may change shape, and existing dev data migrates without loss.
- Flag `planning_workspace_r3`: seeded `enabled = true`, read like `planning_workspace_flag.dart`. **With the flag off, a groceries list renders exactly as today's checklist:**
  - stored sections only;
  - no price, aisle select, Bought before, shop button or trip banner;
  - no groceries budget source;
  - no classification on add.
- **No noise:**
  - At most one shop push per trip.
  - At most one per shopper per plan per 3 hours.
  - Never during the recipient's quiet hours: the push is dropped, not delayed.
  - Muted by the per-plan "Tell me when {name} changes this plan" switch.
  - Ticks and unticks never reach the activity digest (unchanged, Call 3).
- **No scorecards:** nothing counts what the partner bought or ticked. Totals are money for the list, never per person.
- Copy rules:
  - The partner by first name (`planningFirstName`; on the server, `planning_v2_first_name`).
  - Times and dates via `MyDateFormat`, joined with `MyDateFormat.join`.
  - Push copy never contains item text or a typed plan title.
- UI rules:
  - `GlassSelect`/`GlassMenuButton`, `AppTextFormField`, `AppButton`, `CircleAppBar`, `BottomSheetHeader`. No `ListTile` in sheets.
  - `AnimatedKeyedColumn` for lists.
  - Outside tap unfocuses (`excludeFromSemantics`).
  - 200% text, RTL, reduce motion.
  - Full-screen pages open with `planningRoute(page)` (`planning_ui.dart`). `app_router.dart` is not touched.
- Don't touch Games, Opinions, Profile or `auth_exports.dart`. Don't update the 3 healing goldens.
- Checklist v3.1 evidence for Tasks 2 (estimate maths) and 3 (trip/push rules), recorded in the ledger.

## Review Focus

1. **The same item typed differently** (`"Milk"`, `"  milk "`, `"MILK"`, `"Fresh   milk"`). Expected: one memory key, and the SQL and Dart keys agree, so a remembered aisle always applies. Pinned in Task 1 (`aisle_key_normalises`) and Task 4 (`planningAisleKey matches the SQL examples`).
2. **"I'm at the shop" tapped twice, or both partners tapping it.** Expected: one open trip and at most one push. A second trip by the same shopper within 3 h sends nothing. Pinned in Task 3 (`one_trip_one_push`, `second_trip_within_3h_silent`).
3. **"Done shopping" retried after a network flake.** Expected: exactly one expense line, and the same return both times. Pinned in Task 3 (`end_twice_one_expense`).
4. **Estimate edge cases.** Expected:
   - 0.5 kg at 399 counts as 200 (per-item round half away from zero, same in Dart);
   - no quantity counts ×1;
   - ticked and deleted items don't count;
   - a different currency goes to `other_currencies`.

   Pinned in Task 2 (`estimate_fractional_rounding`) and Task 4 (`planningItemEstimate rounds like SQL`).
5. **Shop view at 200% text and RTL, with the signal dropping.** The view has long names, "New" badges, ticked rows and Done. Expected: no overflow, and Done stays reachable. A tick while offline queues (outbox) and shows ticked. Pinned in Task 7 (`200% text, RTL: no overflow, Done visible`, `offline tick queues and stays ticked`).

---

## Wave A — Server (Tasks 1–3)

### Task 1: Groceries mode, price, aisle memory, starter v3

**Files:**
- Create: `supabase/migrations/20261207100000_planning_groceries.sql`, `supabase/migrations/20261207100010_planning_groceries_grants.sql`
- Create: `supabase/tests/planning_groceries_contracts.sql`

**Interfaces:**
- Produces: `planning_v2_validate_block`, where `checklist` gets its own branch:
  - payload keys must be within `['title','mode']`;
  - `mode`, when present, must be the string `'groceries'`;
  - anything else gives `invalid_input {"field":"payload"}`.
- Produces: `update_planning_block`. For a checklist it drops any sent `mode` and keeps the stored one (`v_payload := (v_payload - 'mode') || <old mode if present>`).
- Produces: details key `price_minor`.
  - `planning_v2_details_keys()` gains it.
  - `planning_v2_check_details` accepts null, or an integer 0..100000000000. Anything else gives `invalid_input {"field":"price_minor"}`.
  - `update_planning_block_item` accepts it only on checklist blocks (other types give `invalid_input {"field":"price_minor"}`). It sets `amount_minor` and `currency` (the entry's currency; null when the price is null).
- Produces: `planning_v2_aisle_key(p_text text) RETURNS text`, IMMUTABLE: `left(lower(btrim(regexp_replace(coalesce(p_text,''), '\s+', ' ', 'g'))), 200)`.
- Produces: the table `planning_grocery_aisles`.
  - Columns: `entry_id uuid`, `relationship_id uuid`, `item_key text CHECK 1..200`, `aisle text CHECK 1..40`, `updated_at timestamptz NOT NULL DEFAULT now()`.
  - `PRIMARY KEY (entry_id, item_key)`, `FOREIGN KEY (entry_id, relationship_id) REFERENCES planning_entries(id, relationship_id) ON DELETE CASCADE`.
  - RLS on, no grants.
- Produces: the trigger `planning_block_items_aisle_memory`, AFTER UPDATE OF section ON `planning_block_items`, with SECURITY DEFINER function `planning_v2_remember_aisle()`.
  - It runs when NEW.section is not null and differs from OLD.section, `deleted_at IS NULL`, and the block is a checklist with `payload->>'mode' = 'groceries'`.
  - It upserts `(entry, planning_v2_aisle_key(NEW.text), NEW.section)`.
  - Then it deletes that entry's rows beyond the 500 newest by `updated_at`.
- Produces: `planning_v2_block_object` adds `aisle_memory` for groceries checklists: a jsonb object `{item_key: aisle}`, `'{}'` when empty. Other blocks don't get the key.
- Produces: `planning_v2_copy_blocks` changes.
  - For groceries checklists it also copies `quantity` and `unit` (`amount_minor`/`currency` are already copied).
  - After the loop, it copies `planning_grocery_aisles` rows from `p_src` to `p_dst`.
- Produces: `planning_starter_templates` row `groceries`, now version 3. It is the same blocks with the checklist payload `{"title":"Shopping list","mode":"groceries"}`. The section names stay Produce / Dairy / Meat & fish / Pantry / Household, which match the aisle list.
- Produces: a backfill. Every live checklist block in an entry whose category has `seed_key = 'groceries'` (template or not) gets `mode = 'groceries'`, with `version + 1`.
- Produces: the feature flag row `planning_workspace_r3`, enabled.

- [ ] **Step 1: Write the failing contract test.** It runs inside `BEGIN … ROLLBACK`, with the fixtures. Assertions:
  - `add_planning_block` checklist `{"title":"Shopping list","mode":"groceries"}` succeeds; `{"mode":"other"}` → `planning:invalid_input`;
  - `update_planning_block` with `{"title":"Weekly"}` keeps `mode`;
  - `price_minor 250` round-trips as `amount_minor 250` with the entry currency, and `null` clears both;
  - `price_minor -1` and `1.5` → `invalid_input`;
  - `price_minor` on an expenses line → `invalid_input`;
  - `aisle_key_normalises`: `planning_v2_aisle_key('  Fresh   MILK ') = 'fresh milk'` and `planning_v2_aisle_key('Milk') = planning_v2_aisle_key(' milk')`;
  - changing an item's section to `Dairy` in a groceries list writes one memory row, which `get_planning_entry` shows as `aisle_memory.milk = 'Dairy'`;
  - the same change in a plain checklist writes nothing;
  - 501 distinct section changes keep 500 rows;
  - `duplicate_planning_entry` copies quantity, unit, price and the memory;
  - the starter row is version 3 with `mode`;
  - `planning_v2_ensure_starters` re-seeds an unedited groceries template with `mode`;
  - grants: anon and authenticated have no privilege on `planning_grocery_aisles`, and RLS is on.
- [ ] **Step 2: Run** `psql -d attune_spec3a -v ON_ERROR_STOP=1 -f supabase/tests/planning_groceries_contracts.sql`. Expected: FAIL (mode refused).
- [ ] **Step 3: Write the migration and its grants; apply both.** Before applying, count the live checklist blocks in groceries-category entries. After applying, confirm that the same number have `mode`.
- [ ] **Step 4: Run the test and the runner.** Expected: all PASS. Starter, category or personalised contracts that pin groceries v2 are updated as an intended change, with a `Ruling:` line in the ledger.
- [ ] **Step 5:** Leave uncommitted; list the files.

### Task 2: Estimated total (budget counts a groceries list)

**Files:**
- Create: `supabase/migrations/20261207100100_planning_groceries_estimate.sql`, `…100110_planning_groceries_estimate_grants.sql`
- Create: `supabase/tests/planning_groceries_estimate_contracts.sql`

**Interfaces:**
- Consumes: Task 1 (`mode`, `price_minor`).
- Produces: `planning_v2_block_computed`, re-created live. The budget `src` also accepts a live checklist block in this plan with `payload->>'mode' = 'groceries'`.
  - Its `spent` rows are `SELECT i.currency, sum(round(i.amount_minor * coalesce(i.quantity, 1)))`, grouped by currency.
  - They count only live, unchecked items with `amount_minor IS NOT NULL`.
  - `source` reports `'groceries'` for such a source (not `'checklist'`). Other sources are unchanged.
- Produces: the trigger `planning_v2_link_budget_to_groceries`, BEFORE INSERT ON `planning_blocks`. A budget without `source_block_id`, in an entry with exactly one live groceries checklist and no live expenses block, is linked to that list. It is a separate trigger; Round 2's wishlist trigger is left untouched.
- Produces: a backfill. Live budgets without a source in such entries are linked (`version + 1`).

- [ ] **Step 1: Failing test.** Cases:
  - `estimate_fractional_rounding`:
    - items (399 × 0.5) + (250 × no quantity) + (100 × 3) count as 200 + 250 + 300 = `spent_minor 750`;
    - a ticked item doesn't count, and neither does a deleted one;
    - an item with no price adds nothing;
    - an item whose currency differs from the budget's goes to `other_currencies`.
  - The `source` key is `'groceries'`, and `source_block_id` is the list.
  - A new budget in a plan with one groceries list is linked.
  - A plan with an expenses block is not linked.
  - The backfill links an existing Groceries "Estimated total".
  - `planning_budget_source_contracts.sql` and the wishlist totals contracts stay green.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Write the migration and its grants; apply.**
- [ ] **Step 4: Run it and the runner.** Expected: PASS. Record the Checklist v3.1 evidence for the rounding rule.
- [ ] **Step 5:** Leave uncommitted.

### Task 3: Shop trips, the one push, Done shopping and the expense

**Files:**
- Create: `supabase/migrations/20261207100200_planning_shop_trips.sql`, `…100210_planning_shop_trips_grants.sql`
- Create: `supabase/tests/planning_shop_trips_contracts.sql`

**Interfaces:**
- Consumes: Task 1 (groceries mode). Also consumes `save_planning_rich_item` (expense lines, audited), `planning_reminder_person_ok(uuid, timestamptz)`, `planning_activity_mutes`, `planning_v2_first_name`, `planning_v2_partner_of`, `planning_v2_key_after_block`.
- Produces: the table `planning_shop_trips`.
  - Columns: `id uuid PK DEFAULT gen_random_uuid()`, `relationship_id uuid NOT NULL`, `entry_id uuid NOT NULL`, `block_id uuid NOT NULL`, `shopper uuid NOT NULL REFERENCES auth.users ON DELETE CASCADE`, `started_at timestamptz NOT NULL DEFAULT now()`, `ended_at timestamptz NULL`, `ended_by uuid NULL`, `total_minor bigint NULL`, `expense_entry_id uuid NULL`, `expense_item_id uuid NULL`, `pushed boolean NOT NULL DEFAULT false`.
  - `FOREIGN KEY (block_id, relationship_id) REFERENCES planning_blocks(id, relationship_id) ON DELETE CASCADE`.
  - A unique partial index on `(block_id) WHERE ended_at IS NULL`.
  - RLS on, no grants.
  - A trip counts as open only while `ended_at IS NULL AND started_at > now() - interval '6 hours'`.
- Produces: `planning_v2_shop_expense_target(p_entry_id uuid) RETURNS jsonb` (helper). It returns `{entry_id, block_id, title, home_bills boolean}`:
  - First choice: the most recent (`last_activity_at`) live, non-template entry with `status = 'active'` in the same relationship whose category has `seed_key = 'home_bills'` and which has a live expenses block (its first by `sort_key`).
  - Otherwise: this plan's first live expenses block.
  - Otherwise: `{entry_id: p_entry_id, block_id: null, title: <this plan's title>, home_bills: false}`. The end RPC then creates the block.
- Produces: `planning_v2_shop_trip_object(p_block_id uuid) RETURNS jsonb` (helper). It returns the open trip `{id, block_id, shopper, started_at, expense_target}`, or JSON null.
- Produces: `planning_v2_block_object` adds `shop_trip` for groceries checklists.
- Produces: `start_planning_shop_trip(p_block_id uuid) RETURNS jsonb` (the trip object).
  - Membership comes through `planning_v2_lock_block`. Templates give `invalid_input {"field":"template"}`; a block that isn't a groceries list gives `invalid_input {"field":"block_type"}`.
  - It first closes any stale open trip on the block (`ended_at = started_at + interval '6 hours'`).
  - If a trip is open, it returns that trip (whoever started it) with no push.
  - Otherwise it inserts a trip with `shopper = caller` and bumps the signal. It doesn't touch the entry, and it records no activity.
  - It queues a push only when all of these hold:
    - the partner exists, and the relationship is active and not chat-archived;
    - the partner hasn't muted this entry;
    - `planning_reminder_person_ok(partner, now())`;
    - there is no trip on this entry with the same shopper, `pushed = true` and `started_at > now() - interval '3 hours'`.
  - When it queues, it sets `pushed = true`.
  - The push row:
    - `scheduled_notifications`, `'immediate'`, source key `planning_shop:<trip id>`;
    - metadata `{'type':'planning_entry','relationship_id','entry_id','block_id','title': <the newest starter template's name for the entry's category seed_key, else 'Planning'>, 'body': planning_v2_first_name(caller) || '''s at the shop. Anything to add?'}`.
- Produces: `end_planning_shop_trip(p_trip_id uuid, p_total_minor bigint, p_log boolean) RETURNS jsonb`. It returns `{"ended":true,"expense_entry_id":uuid|null,"expense_item_id":uuid|null}`.
  - Either member may call it. A non-member or an unknown trip gives `not_found`.
  - An already-ended trip returns its stored result unchanged (idempotent).
  - When `p_log` is true, `p_total_minor` must be 1..1000000000000; otherwise it gives `invalid_input {"field":"total"}`.
  - When logging, it resolves the target. With no block, it creates an expenses block `{"title":"Shopping"}` at the end of the grocery plan.
  - It then calls `save_planning_rich_item(gen_random_uuid(), target_block, NULL, {"label": <grocery plan title, left 120>, "amount_minor": total, "currency": <grocery plan currency>, "paid_by": caller}, NULL)`.
  - It stores `ended_at`, `ended_by`, `total_minor`, `expense_entry_id` and `expense_item_id`, and bumps the signal.

- [ ] **Step 1: Failing test.** Cases:
  - Kofi starts a trip: there is one trip and one queued push to Ama, with title `Groceries` and body exactly `Kofi's at the shop. Anything to add?`, and no item text.
  - `one_trip_one_push`: Kofi starts again, then Ama starts; both get the same trip id, and there is still one push.
  - Kofi ends the trip and starts again: a new trip, but `second_trip_within_3h_silent` (no second push).
  - When Ama has muted the plan, there is no push, and the trip still starts.
  - During Ama's quiet hours (set via her notification settings, as the activity contracts do), there is no push.
  - A trip started 7 h ago counts as closed: `shop_trip` is null, and a new start replaces it.
  - The start doesn't change `last_activity_at` or `planning_activity_events`.
  - Ending with a log while a Home & bills plan exists with an expenses block: the line lands there, with `paid_by` Kofi, the total and the audit row.
  - Ending with a log when there is no Home & bills plan: the line lands in the grocery plan's own expenses block, or a "Shopping" block is created.
  - `end_twice_one_expense`: a second end returns identical JSON, and the line count is unchanged.
  - Ending with `p_log false` creates no line.
  - A total of 0 with a log gives `invalid_input`.
  - On a template or a plain checklist, start gives `invalid_input`.
  - An outsider gets `not_found`.
  - Grants: anon has no EXECUTE, authenticated can't run the helpers, and the table has no privileges.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Write the migration and its grants; apply.** Confirm `test/core/notifications/planning_reminder_tap_test.dart` still routes `type: planning_entry` to the plan, so the extra `block_id` key is harmless.
- [ ] **Step 4: Run it and the runner.** Expected: PASS. Record the Checklist v3.1 evidence for the push rules.
- [ ] **Step 5:** Leave uncommitted.

## Wave B — Client (Tasks 4–8)

### Task 4: Flag, groceries domain, models, repository, controller

**Files:**
- Create: `lib/features/planning/domain/planning_groceries.dart`
- Modify: `lib/features/planning/presentation/planning_workspace_flag.dart` (R3 providers), `lib/features/planning/domain/planning_item_details.dart` (price), `lib/features/planning/data/planning_models.dart`, `lib/features/planning/data/planning_repository.dart`, `lib/features/planning/presentation/planning_providers.dart`
- Modify: `test/features/planning/support/planning_test_app.dart` (the `workspaceR3` override, default true)
- Test: `test/features/planning/planning_groceries_domain_test.dart`, `test/features/planning/planning_groceries_model_test.dart`

**Interfaces:**
- Produces: `kPlanningWorkspaceR3Flag = 'planning_workspace_r3'`, `planningWorkspaceR3Provider` (FutureProvider<bool>) and `planningWorkspaceR3OnProvider` (Provider<bool>).
- Produces, in `planning_groceries.dart`:
  - `const kPlanningAisles = ['Produce','Bakery','Dairy','Meat & fish','Frozen','Pantry','Snacks','Drinks','Household','Personal care','Baby','Pets','Other']`.
  - `const kPlanningOtherAisle = 'Other'`.
  - `String planningAisleKey(String text)`: trim, lowercase, collapse whitespace to one space, at most 200 chars. It must match `planning_v2_aisle_key`.
  - `String planningClassifyAisle(String text, {Map<String, String> memory = const {}})`. The order is:
    1. `memory[key]`;
    2. multi-word phrases from the word list (e.g. `ice cream` → Frozen, `peanut butter` → Pantry, `palm oil` → Pantry, `garden eggs` → Produce, `toilet paper` → Household);
    3. each word, as typed, then singularised (strip `es`, then `s`);
    4. `Other`.
  - The word list is English only. Every aisle except Other has at least 10 words. Required examples: milk/cheese/yoghurt/butter/eggs → Dairy; tomato/onion/plantain/yam/cassava/okra/kontomire/pepper/banana → Produce; bread/rolls → Bakery; chicken/beef/tilapia/fish/goat → Meat & fish; rice/gari/flour/beans/sugar/salt/oil/shito → Pantry; soap/detergent/bleach/sponge → Household; toothpaste/shampoo/deodorant → Personal care; nappies/diapers/formula → Baby; water/juice/soda/beer/milo → Drinks.
  - `List<({String aisle, List<PlanningItem> items})> planningAisleGroups(List<PlanningItem> open, Map<String, String> memory)`.
    - An item's aisle is `item.section ?? planningClassifyAisle(item.text, memory: memory)`.
    - Groups are ordered as in `kPlanningAisles` (without Other), then custom sections in order of first appearance, then Other.
    - Items keep the given order inside each group. Empty groups are omitted.
  - `int planningItemEstimate(PlanningItem i)`: 0 with no price, else `(priceMinor * (quantity ?? 1)).round()`.
  - `int planningEstimatedTotal(Iterable<PlanningItem> items)`: unchecked items only.
  - `List<PlanningItem> planningBoughtBefore(List<PlanningItem> items)`: checked items, newest `checkedAt` first, one per `planningAisleKey(text)`, leaving out keys that an open item already has.
- Produces: `PlanningItemDetails.priceMinor` (`int?`).
  - `fromJson` reads `amount_minor`.
  - `diffJson` emits `price_minor`.
  - `withPatch` maps `price_minor` → `amount_minor`.
  - `copyWith(priceMinor:, clearPriceMinor:)`.
- Produces on `PlanningBlock`:
  - `bool get isGroceries` (checklist with `payload['mode'] == 'groceries'`);
  - `Map<String, String> aisleMemory` (from `aisle_memory`);
  - `PlanningShopTrip? shopTrip` (from `shop_trip`);
  - `copyWith(shopTrip:, clearShopTrip:)`.
- Produces: the classes `PlanningShopTrip {String id; String blockId; String shopper; DateTime startedAt; PlanningShopTarget? target;}` and `PlanningShopTarget {String entryId; String? blockId; String title; bool homeBills;}`, each with `fromJson`.
- Produces: `PlanningBudgetSource.groceries` (wire `'groceries'`).
- Produces in the repository (names added to `rpcNames`):
  - `startShopTrip(String blockId) → Future<PlanningShopTrip>`;
  - `endShopTrip({required String tripId, int? totalMinor, required bool log}) → Future<String?>` (the expense entry id).
  - `updateItem` already sends `details.diffJson`, so the price rides along.
- Produces on `PlanningEntryController`:
  - `startShop(String blockId) → Future<PlanningShopTrip>`. It sets the block's `shopTrip`.
  - `endShop(String blockId, {int? totalMinor, required bool log}) → Future<String?>`. It clears `shopTrip` and refreshes computed quietly.
  - `addItem`: when R3 is on, the block `isGroceries` and `section == null`, it sends `section = planningClassifyAisle(text, memory: block.aisleMemory)`. The outbox `AddItemOp` already carries the section.
  - `_feedsBudget`: true for a groceries list when `_hasBudget`. `setChecked`, `addItem` and `updateItem` call `_refreshComputedQuietly()` when it feeds a budget, because ticks change the estimate.
  - `isBudgetSource`: includes groceries lists. The picker filters by flag in Task 8.

- [ ] **Step 1: Failing tests.**
  - Domain:
    - `planningAisleKey matches the SQL examples` (`'  Fresh   MILK '` → `'fresh milk'`);
    - classification of each required example, plus a plural (`tomatoes` → Produce), a phrase (`ice cream` → Frozen), an unknown word → Other, and memory beating the word list;
    - group order: known aisles, then a custom "Market" section, then Other;
    - `planningItemEstimate rounds like SQL` (399 × 0.5 = 200; 333 × 1.5 = 500; no quantity counts ×1);
    - the estimate ignores ticked items;
    - Bought before: newest first, deduped, and hiding a key that is open.
  - Models: details price fromJson, diff and patch; block `isGroceries`/`aisleMemory`/`shopTrip`; budget source `groceries`.
  - Repository: exact params for both RPCs (FakePlanningGateway).
  - Controller:
    - adding "Milk" to a groceries list sends `p_section 'Dairy'`;
    - with R3 off it sends null;
    - with memory `{'milk':'Drinks'}` it sends `Drinks`;
    - `startShop` sets `shopTrip`, and `endShop` clears it.
- [ ] **Step 2: Run** `flutter test test/features/planning/planning_groceries_domain_test.dart test/features/planning/planning_groceries_model_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run them and `flutter test test/features/planning`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 5: The groceries list (ChecklistBlockView groceries mode)

**Files:**
- Modify: `lib/features/planning/presentation/widgets/checklist_block_view.dart`
- Test: `test/features/planning/planning_groceries_list_test.dart`

**Interfaces:**
- Consumes: Task 4.
- Produces: when `ref.watch(planningWorkspaceR3OnProvider) && block.isGroceries`, the view changes as follows. Otherwise it is unchanged.
  1. Open items are grouped by `planningAisleGroups` (Important first within each group, as R1 does). The header is the aisle name. Reorder stays within a group (same `_sectionRun` rule on the computed aisle).
  2. Row: `"2 × Milk"` as today. A trailing price shows `formatPlanningMoney(planningItemEstimate(i), currency)` when the item has a price. Semantics: "{shown}, {price}".
  3. Below the add field: "Estimated total: {money}" when `planningEstimatedTotal > 0`.
  4. The done toggle reads "Bought before" (no count shown) and lists `planningBoughtBefore`. Each row has a trailing `TextButton` "Add again", which calls `setChecked(..., false)`. Semantics: "Add {text} again". It shows at most 30 rows, then a "Show all" button.
  5. Above the list (not in a template):
     - no open trip: an `AppButton` "I'm at the shop" with a cart icon. It calls `startShop`, then pushes `PlanningShopScreen` (Task 7) with `planningRoute`.
     - an open trip by the partner: a banner, `MyDateFormat.join(['{First}'s at the shop', 'since {MyDateFormat time}'])`, with "Open shop view".
     - an open trip by me: "You're at the shop" with "Open shop view".
  6. A start failure shows `showPlanningError`. A `PlanningNetwork` failure still opens the shop view, with the snackbar "You're offline, so {First} wasn't told."
- The `currency` comes from the entry (`planningEntryProvider(args)` detail currency), not from an item.

- [ ] **Step 1: Failing widget tests.**
  - Groups render in aisle order, and "Bananas" (no section) appears under Produce.
  - A row with 2 × 150 shows the price 3.00.
  - The Estimated total line appears.
  - Ticking moves the item into Bought before. "Add again" calls `set_planning_block_item_checked` with `p_checked false`.
  - Bought before hides a key that is open.
  - "I'm at the shop" calls `start_planning_shop_trip` and opens the shop screen.
  - The partner-trip banner uses the first name.
  - A template shows no shop button.
  - R3 off: plain checklist (stored sections, "N done" toggle, no price, no shop button).
  - `200% text, RTL: groceries list no overflow`.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement.** Add private helpers inside the file. The existing `_row` is reused, with an optional `trailing` for the price and the Add-again button. Don't copy the row.
- [ ] **Step 4: Run it, `test/features/planning` and `test/architecture`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 6: Aisle and price in the details sheet

**Files:**
- Modify: `lib/features/planning/presentation/widgets/planning_item_details_sheet.dart`, `checklist_block_view.dart` (passes the new arguments)
- Test: `test/features/planning/planning_groceries_details_test.dart`

**Interfaces:**
- Produces: `showPlanningItemDetails(..., List<String>? aisles, String? currency)` and the matching `PlanningItemDetailsSheet` fields. Both default to null, and the To-dos caller is unchanged.
  - `aisles != null` replaces the "Section (optional)" field with a `GlassSelect<String>` labelled "Aisle".
    - Choices: `kPlanningAisles`, plus the list's custom sections, plus the item's current section if it is missing.
    - Initial value: `item.section ?? planningClassifyAisle(item.text, memory: block.aisleMemory)`. The checklist passes the classified value via the item's current aisle.
    - The chosen value returns as `section`.
  - `currency != null` adds a "Price each" money field after quantity/unit. When a unit is set, it reads "Price per {unit}". It parses with `parsePlanningMoney(text, currency)` and has the currency suffix. "Type a price" shows on a bad value. Empty clears. The value maps to `details.priceMinor`.
- The checklist passes `aisles`/`currency` only in groceries mode with R3 on. The R1 sheet is otherwise unchanged.

- [ ] **Step 1: Failing tests.**
  - The groceries sheet shows Aisle (not Section), preselected with the classified aisle.
  - Choosing Dairy saves `p_section 'Dairy'`.
  - Price "1.50" saves `p_details {'price_minor':150}`.
  - Clearing the price sends `{'price_minor': null}`.
  - "abc" shows "Type a price" and doesn't save.
  - With a unit `kg` the label is "Price per kg".
  - The To-dos sheet has no Aisle or Price.
  - `200% text, groceries sheet: no overflow, Save visible`.
  - Outside tap unfocuses.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it, `test/features/planning` and `test/architecture`.** The dictation-field count and the no-ListTile guards stay green. Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 7: The shop view and Done shopping

**Files:**
- Create: `lib/features/planning/presentation/screens/planning_shop_screen.dart`, `lib/features/planning/presentation/widgets/done_shopping_sheet.dart`
- Test: `test/features/planning/planning_shop_screen_test.dart`

**Interfaces:**
- Consumes: Tasks 4–5.
- Produces: `PlanningShopScreen({required PlanningEntryArgs args, required String blockId})`.
  - It watches `planningEntryProvider(args)`, so it updates live through the existing change signal.
  - `CircleAppBar` title: block title or "Shopping list". Back leaves the trip open.
  - Body: aisle groups (`planningAisleGroups`). It shows the open items, plus the items ticked since `trip.startedAt`, which stay in place struck through so they can be unticked. Items ticked before the trip are hidden.
  - Large rows: min height 64, `titleMedium` text, and the whole row is the tick target, via `setChecked` (so an offline tick goes through the outbox).
  - A "New" chip sits on items with `createdBy != me && createdAt > trip.startedAt`. Semantics: "new from {First}".
  - An add field at the bottom (`AppTextFormField`, dictation on) calls `addItem`.
  - The footer is pinned: "Estimated total {money}" (open items), and the `AppButton` "Done shopping".
  - With reduce motion, ticks don't animate. `AnimatedKeyedColumn` is used per group.
  - Empty: "Everything's ticked off."
- Produces: `showDoneShoppingSheet(BuildContext, {required int suggestedMinor, required String currency, required PlanningShopTarget? target}) → Future<({int? totalMinor, bool log})?>`.
  - `BottomSheetHeader(title: 'Done shopping', actionLabel: 'Done')`.
  - A money field "What it came to", prefilled with `suggestedMinor` = Σ `planningItemEstimate` of the items ticked during the trip (empty when 0).
  - A `Row` with a `Switch`: "Log it as a shared expense", default on when a total is typed.
  - A line under it: "Goes to {target.title} in Home & bills" when `homeBills`, else "Goes to this plan's expenses".
  - Done with the switch on and an empty or zero total shows "Type the total". Outside tap unfocuses.
- After the sheet, the screen calls `endShop(blockId, totalMinor:, log:)` and pops.
  - On success with a log: snackbar "Logged {money} in {target.title}".
  - On a network failure: snackbar "You're offline. The trip stays open until you're back." The screen stays.

- [ ] **Step 1: Failing widget tests.**
  - Items appear by aisle.
  - Tapping a row calls `set_planning_block_item_checked`, and the row stays visible, struck through.
  - An item ticked before the trip is not shown.
  - A partner item added after the start shows "New".
  - A refetch with a new item shows it (live).
  - Done shopping prefills the sum of the ticked items' estimates.
  - Logging calls `end_planning_shop_trip` with `p_total_minor` and `p_log true`, and the snackbar names the target.
  - Switch off → `p_log false`.
  - An empty total with the switch on shows "Type the total".
  - `offline tick queues and stays ticked` (the gateway throws a network error; the outbox gets a CheckItemOp).
  - `200% text, RTL: no overflow, Done visible`.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it, `test/features/planning` and `test/architecture`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 8: Budget reads an Estimated total

**Files:**
- Modify: `lib/features/planning/presentation/widgets/budget_block_view.dart`, `lib/features/planning/domain/expense_view.dart` (`planningBudgetChart`)
- Test: `test/features/planning/planning_groceries_budget_test.dart`

**Interfaces:**
- Consumes: Task 4 (`PlanningBudgetSource.groceries`, `planningAisleGroups`, `planningItemEstimate`).
- Produces: the source picker lists groceries lists (R3 on only) as "{title} - estimated total", with a cart icon. `planningBudgetSourceLabel` gives "{title} (estimate)".
- For a groceries source, the copy changes:
  - "No budget set. Estimated total: " instead of "No budget set. Spent so far: ";
  - " estimated" instead of " spent";
  - "Also estimated … (not counted)" instead of "Also spent … (not counted)".
- `planningBudgetChart`: for a groceries source, one slice per aisle of the open priced items (Σ `planningItemEstimate`), from the list's own items. Other sources are unchanged.

- [ ] **Step 1: Failing tests.**
  - The groceries list is offered as a source with R3 on, and not with it off.
  - Choosing it sends `source_block_id`.
  - The estimated copy appears for a groceries source.
  - The chart has Produce and Dairy slices and leaves out ticked items.
  - The existing expenses and wishlist budget tests stay green.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run `test/features/planning`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

## Wave C — Docs and the whole round

### Task 9: User manual, flag guard, full suites, report

**Files:**
- Modify: `lib/app/documentations/user_manual/data/planning_docs.dart` (a "Groceries" passage, guarded like `_wishlist`), `lib/app/documentations/user_manual/data/manual_documentation_registry.dart` (`'planningGroceries': ['planning_workspace_r3']`)
- Modify: `test/app/documentations/planning_workspace_docs_test.dart`

- [ ] **Step 1: Failing test.** The passage `planningGroceries` is hidden without the flag and shown with it, and the same goes for section `planning_groceries`. Run it and watch it fail.
- [ ] **Step 2: Write the topic.** It covers:
  - price and the Estimated total;
  - aisles sort themselves, and a move is remembered for this plan;
  - Bought before and Add again;
  - "I'm at the shop" tells {partner} once, and the view updates live;
  - Done shopping can log the total, in Home & bills if you have it.
- [ ] **Step 3: Run the full suites.** Run `flutter test test/features/planning test/app/documentations test/core test/architecture` and the contracts runner. Expected: all PASS (only the 3 healing goldens may fail, and they aren't in these paths).
- [ ] **Step 4: Write the report.** Path: `.superpowers/sdd/2026-12-05-planning-workspace-round3/report.md`. It lists the migrations in order (`20261207100000/10`, `100100/110`, `100200/210`), the flag, the rulings and the owner's to-dos (deploy the 6 migrations with the app build; device check of the shop push and the live view on two phones).
- [ ] **Step 5:** Leave uncommitted.
