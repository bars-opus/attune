# Planning Workspace Round 2 (Wishlist and gifts) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The Wishlist plan gets two sides ("My wishes" / "{Ama}'s wishes"), wishes with a link preview, price, size/colour notes and Most wanted, a secret "I'll get this" claim the wisher can never read, "Given", a private "Ideas for {Ama}" list, totals that count only the viewer's own claims and ideas, and the existing Wishlist tables moved into an "Ours — to sort" section.

**Architecture:**
- **Server:** a new block type `wishlist`. A wish is a `planning_block_items` row with four new columns (`wish_owner`, `url`, `link_preview`, `wish_given_at`) and reuses `text` (name), `amount_minor`/`currency` (price), `notes` (size/colour) and `important` (Most wanted). Secret data lives in three RLS-on, grant-less side tables: `planning_wish_claims`, `planning_wish_ideas`, `planning_wish_notices`. Every read goes through SECURITY DEFINER functions that filter by `auth.uid()`: the item object carries only `claimed_by_me`; the block object carries only the caller's ideas and notices; the wishlist/budget computed figures count only the caller's claims and ideas. A claim or idea never touches the item row, the entry, the activity feed or the change signal.
- **Writes:** dedicated wish RPCs. A BEFORE UPDATE guard trigger refuses any other path (the generic item RPCs) on non-template wishlist items, so the wisher-only rules can't be bypassed.
- **Client:** `WishlistBlockView` (sections, rows, claim actions, totals, notices), a wish sheet and an idea sheet, budget source support, all behind `planning_workspace_r2`.

**Tech Stack:** Flutter 3.29 / Dart 3.7, Riverpod 2.6, Supabase (Postgres plpgsql), Deno edge function `planning-link-preview`.

**Spec:** `docs/superpowers/specs/2026-12-04-planning-workspace-upgrade-design.md` (Round 2, "Calls made after the builder check" item 5, Anti-goals, Constraints). Standing brief: `.superpowers/sdd/rounds-2-7-brief.md`.

## Global Constraints

- Work on `main` in the owner's working tree on top of uncommitted Round 1. **No git commit/push/stash/reset/checkout**; "Commit" steps = leave uncommitted, list the files.
- Never `dart format` a pre-existing file; new files may be formatted.
- Migration timestamps `20261206100000`+, each with a `…10` `_grants` sibling: REVOKE from PUBLIC and anon; GRANT EXECUTE to authenticated only on client RPCs; helpers/triggers also REVOKE from authenticated; service-only functions GRANT to service_role. New tables: RLS on, no policies, REVOKE ALL from PUBLIC/anon/authenticated.
- SQL only on local `attune_spec3a` (`psql -d attune_spec3a`). Contracts: `supabase/tests/planning_*contracts.sql`, fixtures `supabase/tests/support/planning_r1_fixtures.sql`, runner `bash .superpowers/sdd/2026-12-04-planning-workspace-round1/contracts.sh`.
- Pre-launch: RPCs may change shape; existing dev data migrates without loss.
- Flag `planning_workspace_r2`, seeded `enabled = true`, read like `planning_workspace_flag.dart`. Off hides the round's new UI (wishlist block renders as a plain read-only list of wish names; no Wishlist in the block picker; no wishlist budget source option).
- **No leaks (spec anti-goal):** a claim or an idea is hidden by the server. The wisher's reads never include claim data; ideas are read only by their author; a non-member reads nothing.
- **No scorecards:** totals count only the viewer's own claims and ideas; never a count of what the partner claimed/gave.
- **No noise:** no push for claims, gives, ideas or notices. The private "removed" notice is in-app only.
- Copy: partner by first name (`planningFirstName`); dates via `MyDateFormat`; push copy never contains item text.
- UI: glass menus (`GlassMenuButton`), `AppTextFormField`, `BottomSheetHeader`, `BottomSheetUtils.showDocumentationBottomSheet`, `AnimatedKeyedColumn` for lists, outside tap unfocuses (`excludeFromSemantics`), 200% text, RTL, reduce motion; no `ListTile` in sheets.
- Don't touch Games, Opinions, Profile, `auth_exports.dart`; don't update the 3 healing goldens.

## Review Focus

1. **A claim leaking through a read that isn't get_planning_entry** (Recent, home, summary, to-dos, partner ticks, calendar, entries list, budget, change signal, activity events, version/updated_at). Expected: every wisher read is byte-identical before and after the partner claims, adds an idea, or gets a notice. Pinned in Task 6: `wisher_reads_identical_after_claim`.
2. **The partner bypassing wisher-only rules via the generic item RPCs** (update/delete/check/move/restore on a wish). Expected: refused. Pinned in Task 1: `generic_rpcs_refused_on_wishes`.
3. **The wisher deleting a claimed wish at the same time as the claimer unclaims/gives.** Expected: one outcome, consistent (both lock the block); a deleted claimed, ungiven wish lands in the claimer's Ideas with exactly one notice; the delete's return is identical whether or not it was claimed. Pinned in Task 2: `delete_claimed_moves_to_ideas`, `delete_return_same_shape`.
4. **Existing Wishlist data with odd shapes** (renamed columns, empty rows, extra columns, a URL in "Where", several tables). Expected: nothing typed is lost (unmapped cells land in notes as "Label: value"), "Got it" rows become Given, budgets keep counting the converted block. Pinned in Task 5: `move_keeps_every_cell`.
5. **Wishlist screen at 200% text / RTL with every field set** (long name, price, notes, preview, claimed state, to-sort buttons). Expected: no overflow; the to-sort buttons wrap. Pinned in Task 8: `200% text, every state: no overflow`.

---

## Wave A — Server (Tasks 1–6)

### Task 1: Schema, reads and the guard

**Files:**
- Create: `supabase/migrations/20261206100000_planning_wishlist.sql`, `supabase/migrations/20261206100010_planning_wishlist_grants.sql`
- Create: `supabase/tests/planning_wishlist_schema_contracts.sql`

**Interfaces:**
- Produces: `planning_blocks.block_type` CHECK gains `'wishlist'`; `planning_v2_validate_block` (re-created from the live definition) accepts `wishlist` with payload keys within `['title']`.
- Produces columns on `planning_block_items`: `wish_owner uuid NULL REFERENCES auth.users ON DELETE SET NULL`; `url text NULL CHECK (url IS NULL OR (char_length(url) <= 2048 AND url ~* '^https?://[^[:space:]]+$'))`; `link_preview jsonb NULL CHECK (link_preview IS NULL OR jsonb_typeof(link_preview)='object')`; `wish_given_at timestamptz NULL`.
- Produces tables (RLS on, no policies, no grants):
  - `planning_wish_claims(item_id uuid PK REFERENCES planning_block_items ON DELETE CASCADE, claimer uuid NOT NULL REFERENCES auth.users ON DELETE CASCADE, claimed_at timestamptz NOT NULL DEFAULT now())`
  - `planning_wish_ideas(id uuid PK, relationship_id uuid NOT NULL, block_id uuid NOT NULL, author uuid NOT NULL REFERENCES auth.users ON DELETE CASCADE, text text NOT NULL CHECK 1..500, url text NULL (same check as items), amount_minor bigint NULL CHECK >= 0, notes text NULL CHECK 1..2000, from_wish boolean NOT NULL DEFAULT false, version int NOT NULL DEFAULT 1, created_at, updated_at, FOREIGN KEY (block_id, relationship_id) REFERENCES planning_blocks(id, relationship_id) ON DELETE CASCADE)`, index `(block_id, author)`.
  - `planning_wish_notices(id uuid PK DEFAULT gen_random_uuid(), relationship_id uuid NOT NULL, block_id uuid NOT NULL (same composite FK cascade), user_id uuid NOT NULL REFERENCES auth.users ON DELETE CASCADE, wisher uuid NULL, wish_text text NOT NULL, created_at timestamptz NOT NULL DEFAULT now())`.
- Produces `planning_v2_item_object` additionally returning `url, link_preview, wish_owner, wish_given_at, claimed_by_me boolean` (`EXISTS claim WHERE item_id = i.id AND claimer = auth.uid()`). No other claim field.
- Produces `planning_v2_block_object` returning, for wishlist blocks only, `ideas` (the caller's ideas, ordered by created_at, each `{id, text, url, amount_minor, notes, from_wish, version, created_at}`) and `wish_notices` (the caller's, each `{id, wisher, text, created_at}`).
- Produces guard trigger `planning_wish_guard` BEFORE UPDATE ON `planning_block_items`: when the item's block is `wishlist`, its entry is not a template, `auth.uid()` is not null and `current_setting('planning.wish_rpc', true)` is not `'on'` → `planning_v2_fail('invalid_input','{"field":"wish"}')`.
- Produces `planning_activity_item_trg` re-created with `wish_given_at` and `link_preview` added to its ignore list.
- Produces `planning_v2_copy_blocks` re-created: for wishlist blocks it also copies `wish_owner, url, link_preview - 'image_path', notes, important`; never `wish_given_at`, claims, ideas or notices.
- Produces feature flag row `planning_workspace_r2` (enabled).

- [ ] **Step 1: Write the failing contract test** (`BEGIN … ROLLBACK`, fixtures): a wishlist block validates via `add_planning_block`; a `{"title":"x","columns":[]}` payload gives `invalid_input`; item object has the five keys and `claimed_by_me = false`; after a direct claim insert by Kofi, Kofi's item object says true and Ama's false; block object lists only the caller's ideas and notices (insert one idea and one notice for each partner directly); `ideas` key absent on a checklist block; `generic_rpcs_refused_on_wishes`: as either partner `update_planning_block_item`, `delete_planning_block_item`, `set_planning_block_item_checked`, `move_planning_block_item` on a wish → `planning:invalid_input`; `restore_planning_block_item` → `invalid_input` or `not_found`; a template's wishlist item can still be soft-deleted by `reset_planning_template`'s path (direct UPDATE as a user with the entry `is_template`); `duplicate_planning_entry` copies a wish with owner/url/notes/important, given cleared, no claim; grants: anon/authenticated have no privilege on the three tables; RLS on.
- [ ] **Step 2: Run** `psql -d attune_spec3a -v ON_ERROR_STOP=1 -f supabase/tests/planning_wishlist_schema_contracts.sql`. Expected: FAIL (block type check).
- [ ] **Step 3: Write the migration + grants; apply both.**
- [ ] **Step 4: Run it and the contracts runner.** Expected: all PASS.
- [ ] **Step 5:** Leave uncommitted; list files.

### Task 2: Wish, claim, give, ideas and notices RPCs

**Files:**
- Create: `supabase/migrations/20261206100100_planning_wishes_rpc.sql`, `…100110_planning_wishes_rpc_grants.sql`
- Create: `supabase/tests/planning_wishes_rpc_contracts.sql`

**Interfaces:**
- Consumes: Task 1 schema and guard (`set_config('planning.wish_rpc','on',true)` inside each RPC that updates items).
- Produces (all `SECURITY DEFINER`, membership via `planning_v2_lock_block` → actor; refuse templates with `invalid_input {"field":"template"}`; non-wishlist block → `invalid_input {"field":"block_type"}`):
  - `save_planning_wish(p_id uuid, p_block_id uuid, p_version int, p_fields jsonb, p_after_id uuid) RETURNS jsonb` (item object). Field keys within `text, url, amount_minor, notes, important`. `text` 1..500 after trim (required on create); `url` null or `^https?://` ≤ 2048; `amount_minor` null or int 0..100000000000; `notes` null or 1..2000; `important` bool. Create (`p_version` NULL): owner = caller, currency = entry currency, idempotent by id (same block + owner → return object; else `invalid_input {"field":"id"}`), item limit 500. Edit: only the owner, or either member when owner is NULL; else `invalid_input {"field":"wish"}`; stale → `stale_version` with `current`. A changed url clears `link_preview`. Touches entry, bumps signal.
  - `set_planning_wish_owner(p_id uuid, p_version int, p_owner uuid) RETURNS jsonb`: only while `wish_owner IS NULL`; `p_owner` must be a member; else `invalid_input {"field":"owner"}`.
  - `delete_planning_wish(p_id uuid) RETURNS jsonb` → `{"deleted":true}`: owner only (either when NULL). If a claim exists and `wish_given_at IS NULL`: insert an idea for the claimer (`text, url, amount_minor, notes, from_wish = true`, same block) and one notice (`user_id = claimer, wisher = caller, wish_text = text`), delete the claim. Soft-deletes the item. Same return either way.
  - `claim_planning_wish(p_id uuid, p_on boolean) RETURNS jsonb` (item object): wish must have an owner ≠ caller and not be given (`invalid_input {"field":"claim"}`); on = insert ON CONFLICT DO NOTHING; off = delete the caller's claim. No touch, no signal, no activity.
  - `give_planning_wish(p_id uuid) RETURNS jsonb` (item object): caller must hold the claim; sets `wish_given_at = now()`, `version + 1`. No activity (ignored column), signal bumped.
  - `save_planning_wish_idea(p_id uuid, p_block_id uuid, p_version int, p_fields jsonb) RETURNS jsonb` (the idea object): keys within `text, url, amount_minor, notes`; author = caller; edit by anyone else → `not_found`; stale → `stale_version` with `current`; at most 200 ideas per author per block (`limit_reached {"limit":"ideas"}`). No touch, no signal.
  - `delete_planning_wish_idea(p_id uuid) RETURNS jsonb` → `{"deleted":true}`; author only else `not_found`.
  - `dismiss_planning_wish_notice(p_id uuid) RETURNS jsonb` → `{"dismissed":true}`; own only else `not_found`.

- [ ] **Step 1: Failing test.** Cases: Ama creates a wish (owner Ama, currency = entry's); Kofi editing it → `invalid_input`; to-sort wish (owner NULL, written directly) editable by both, then `set_planning_wish_owner` to Kofi; a second owner change → `invalid_input`; Ama claiming her own wish → `invalid_input`; Kofi claims (twice ok), unclaims, claims again; Kofi gives → `wish_given_at` set, version bumped; unclaim after given → `invalid_input`; claim on a given wish → `invalid_input`; claim does not change the item's `version`, `updated_at`, the entry's `last_activity_at`, `planning_change_signals`, or `planning_activity_events`; `delete_claimed_moves_to_ideas`: Kofi claims, Ama deletes → Kofi has one idea `from_wish` with the name/price/notes/url and one notice with Ama as wisher; Ama has none; `delete_return_same_shape`: deleting an unclaimed wish returns the identical JSON; deleting a given wish moves nothing; ideas: Kofi saves/edits/deletes; Ama editing Kofi's idea → `not_found`; notice dismiss by Ama → `not_found`, by Kofi works; stale versions; outsider → `not_found`; grants.
- [ ] **Step 2: Run it.** Expected: FAIL (functions missing).
- [ ] **Step 3: Write the migration + grants; apply.**
- [ ] **Step 4: Run it + runner.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 3: Totals and the budget

**Files:**
- Create: `supabase/migrations/20261206100200_planning_wishlist_totals.sql`, `…100210_…_grants.sql`
- Create: `supabase/tests/planning_wishlist_totals_contracts.sql`

**Interfaces:**
- Produces `planning_v2_block_computed` (re-created from the live definition):
  - `wishlist` → `{"currency": entry currency, "gifts_minor": Σ amount_minor of live wishes in this block the caller claimed (given included) + Σ amount_minor of the caller's ideas in this block}`.
  - `budget` with `source_block_id` pointing at a live wishlist block in the same plan → `spent_minor` = that same caller-only figure, `source = 'wishlist'`. Other sources unchanged.
- Produces trigger `planning_v2_link_budget_to_wishlist` BEFORE INSERT ON `planning_blocks`: a budget without `source_block_id` in an entry with exactly one live wishlist block and no live expenses block gets linked to it.
- Produces backfill: live budgets without a source in such entries are linked (version + 1).

- [ ] **Step 1: Failing test.** Kofi claims Ama's 5000 wish and has a 2000 idea → Kofi's wishlist computed `gifts_minor 7000`, Ama's `0`; Ama claims Kofi's 300 wish → Ama's `300`; budget sourced to the wishlist: Kofi `spent_minor 7000`, Ama `300` (never Kofi's claim on her wish); a deleted wish stops counting; a new budget in a plan with one wishlist gets linked; a plan with an expenses block is not auto-linked; existing table/expenses sources unchanged (`planning_budget_source_contracts.sql` stays green).
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Migration + grants; apply.**
- [ ] **Step 4: Run it + runner.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 4: Wish link previews (reusing the Link block machinery)

**Files:**
- Create: `supabase/migrations/20261206100300_planning_wish_previews.sql`, `…100310_…_grants.sql`
- Modify: `supabase/functions/planning-link-preview/index.ts` (accepts `item_id` as well as `block_id`)
- Create: `supabase/tests/planning_wish_previews_contracts.sql`

**Interfaces:**
- Produces `planning_wish_preview_target(p_item_id uuid) RETURNS jsonb` (authenticated): a live wish with a url in a non-template plan; same 30/min limit table and lock as `planning_link_preview_target`; returns `{item_id, url, relationship_id, entry_id}`.
- Produces `set_planning_wish_preview(p_item_id uuid, p_url text, p_preview jsonb) RETURNS boolean` (service_role only): same cleaning and image-path rule as `set_planning_link_preview`, writes `link_preview` without a version bump, queues the old image for deletion, bumps signal (wishes are shared, not secret).
- Produces `planning_v2_purge` (re-created from the live definition): items' `link_preview.image_path` counts as referenced, and purged items' preview images are queued for deletion.
- Edge function: body `{item_id}` → calls the two wish functions instead of the block ones; everything else (cache, guard, image store) shared.

- [ ] **Step 1: Failing test.** Target for a wish with a url returns the shape; without url / on a checklist item → `invalid_input`; outsider → `not_found`; set preview with matching url writes it and leaves version unchanged; mismatched url → false; a foreign image path is dropped; authenticated cannot execute the setter; purge treats the preview image as referenced (orphan query excludes it).
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Migration + grants; apply; edit index.ts; `deno check supabase/functions/planning-link-preview/index.ts` and its existing `deno test`.**
- [ ] **Step 4: Run it + runner.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 5: Starter v3 and moving existing Wishlist plans

**Files:**
- Create: `supabase/migrations/20261206100400_planning_wishlist_move.sql`, `…100410_…_grants.sql`
- Create: `supabase/tests/planning_wishlist_move_contracts.sql`

**Interfaces:**
- Produces `planning_starter_templates` row `wishlist` → version 3, blocks `[{"type":"wishlist","payload":{"title":"Wishlist"}},{"type":"budget","payload":{"title":"Gift budget"}}]` (unedited templates re-seed on next open via `planning_v2_ensure_starters`).
- Produces a one-time move, as a re-runnable function `planning_v2_move_wishlist_tables() RETURNS int` (service/migration only), run in the migration: for every live `table` block that has at least one text column, in an entry (template or not) whose category has `seed_key = 'wishlist'` or `gallery_key = 'wishlist'`, convert in place (same block id, `version + 1`, payload `{"title": old title or "Wishlist"}`). Each live row: `text` = first non-empty text cell in column order; `amount_minor` = first money cell (`currency` = entry currency); `url` = the first other text cell that is a valid http(s) url; `notes` = every remaining non-empty, non-check cell as `Label: value` lines (money formatted as minor/10^2, person cells as the member's first name), capped at 2000; `wish_given_at` = `updated_at` when any check cell is true; `wish_owner` NULL; `cells` NULL; rows with no non-empty cells are soft-deleted; a row with no text cell but other cells gets text `Wish`.
- Budgets keep their `source_block_id` (now a wishlist).

- [ ] **Step 1: Failing test.** `move_keeps_every_cell`: a template-shaped table (Item/Price/Where to buy/Got it) with rows (one with a url in Where, one Got it, one empty, one with only a price) plus an extra column → after `planning_v2_move_wishlist_tables()`: block type wishlist, same id; row 1 name/price/url; Got-it row given; empty row deleted; price-only row text `Wish`; extra column in notes as `Label: value`; owner NULL; budget still points at it and counts per viewer (0 for both: nothing claimed); a table in a non-wishlist category untouched; a table with no text column untouched; running it again changes nothing; starter row is version 3 with the new blocks; `planning_v2_ensure_starters` re-seeds an unedited wishlist template to the new blocks.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Migration + grants; apply.** Before applying, count live wishlist-category table rows on attune_spec3a; after, confirm the same number of wishes plus deleted empties.
- [ ] **Step 4: Run it + runner (the starter/personalised contracts may pin wishlist v2 blocks — update those expectations as an intended change).** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 6: Privacy proof across every read

**Files:**
- Create: `supabase/tests/planning_wishlist_privacy_contracts.sql`

**Interfaces:**
- Consumes: Tasks 1–5.

- [ ] **Step 1: Write the test** (it should pass at once; if not, fix the leaking function in a new migration `20261206100500_planning_wishlist_privacy_fix.sql` and ledger it). `wisher_reads_identical_after_claim`: as Ama (the wisher) capture the text of `get_planning_entry`, `get_planning_home`, `list_planning_entries`, `list_planning_recent`, `get_planning_summary`, `list_planning_todos`, `list_planning_done_todos`, `list_planning_partner_ticks`, `list_planning_calendar_entries`, plus her `planning_change_signals` row and the count of `planning_activity_events`/`scheduled_notifications`; Kofi claims, adds an idea, gets a notice (inserted directly), unclaims and claims again; Ama's captures are byte-identical. Ideas: Kofi's idea text appears in no Ama read. A non-member calling `get_planning_entry` and every wish RPC gets `not_found`. Given: after `give_planning_wish`, Ama's entry shows `wish_given_at` and still no claimer. anon has no EXECUTE on any wish RPC; authenticated has no table privilege on the three tables.
- [ ] **Step 2: Run it + runner.** Expected: PASS.
- [ ] **Step 3:** Leave uncommitted.

## Wave B — Client (Tasks 7–10)

### Task 7: Flag, models, repository, controller

**Files:**
- Modify: `lib/features/planning/presentation/planning_workspace_flag.dart` (R2 providers), `lib/features/planning/data/planning_models.dart`, `lib/features/planning/data/planning_repository.dart`, `lib/features/planning/data/planning_media.dart`, `lib/features/planning/presentation/planning_providers.dart`
- Modify: `test/features/planning/support/planning_test_app.dart` (`workspaceR2` override), `fake_planning_gateway.dart` (`requestWishPreview`)
- Test: `test/features/planning/planning_wishlist_model_test.dart`

**Interfaces:**
- Produces: `kPlanningWorkspaceR2Flag = 'planning_workspace_r2'`, `planningWorkspaceR2Provider` (FutureProvider<bool>), `planningWorkspaceR2OnProvider` (Provider<bool>).
- Produces: `PlanningBlockType.wishlist` (wire `wishlist`); `PlanningBudgetSource.wishlist`.
- Produces on `PlanningItem`: `String? url`, `PlanningLinkPreview? linkPreview`, `String? wishOwner`, `DateTime? wishGivenAt`, `bool claimedByMe` (copyWith gains `claimedByMe`, `wishGivenAt`).
- Produces: `class PlanningWishIdea {String id; String text; String? url; int? amountMinor; String? notes; bool fromWish; int version; DateTime createdAt;}` with `fromJson`; `class PlanningWishNotice {String id; String? wisher; String text;}`; on `PlanningBlock`: `List<PlanningWishIdea> ideas`, `List<PlanningWishNotice> wishNotices`, `int giftsMinor` (from computed), `copyWith(ideas:, wishNotices:)`.
- Produces in the repository (names added to `rpcNames`): `saveWish({required String id, required String blockId, int? version, required Map<String,dynamic> fields, String? afterId}) → PlanningItem`, `setWishOwner(String id, int version, String owner) → PlanningItem`, `deleteWish(String id)`, `claimWish(String id, bool on) → PlanningItem`, `giveWish(String id) → PlanningItem`, `saveWishIdea({required String id, required String blockId, int? version, required Map<String,dynamic> fields}) → PlanningWishIdea`, `deleteWishIdea(String id)`, `dismissWishNotice(String id)`.
- Produces in `PlanningMediaGateway`: `Future<void> requestWishPreview(String itemId)` (invokes `planning-link-preview` with `{'item_id': id}`).
- Produces controller methods on `PlanningEntryController`: `saveWish(String blockId, {PlanningItem? existing, String? id, required Map<String,dynamic> fields})`, `setWishOwner(String blockId, PlanningItem item, String owner)`, `deleteWish(String blockId, PlanningItem item)`, `claimWish(String blockId, PlanningItem item, bool on)`, `giveWish(String blockId, PlanningItem item)`, `saveWishIdea(String blockId, {PlanningWishIdea? existing, required Map<String,dynamic> fields})`, `deleteWishIdea(String blockId, PlanningWishIdea idea)`, `dismissWishNotice(String blockId, String noticeId)`. Optimistic where the result is local-only (claim, idea delete, notice dismiss) with rollback; after claim/give/idea changes, re-read computed quietly (totals and budgets). A saved wish with a new/changed url asks for its preview.
- `isBudgetSource` includes wishlist blocks (only when R2 is on is not decidable statically: the picker filters by flag in Task 10).

- [ ] **Step 1: Failing tests.** fromJson for a wish item (all five fields; missing → defaults); idea and notice fromJson; block `ideas`/`wishNotices`/`giftsMinor`; budget computed `source: 'wishlist'` → `PlanningBudgetSource.wishlist`; repository sends exact params for each new RPC (FakePlanningGateway); controller `claimWish` optimistic then rolls back on error; `deleteWish` removes the row; `saveWish` with a url calls `requestWishPreview`.
- [ ] **Step 2: Run** `flutter test test/features/planning/planning_wishlist_model_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it and `flutter test test/features/planning`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 8: The Wishlist block view

**Files:**
- Create: `lib/features/planning/presentation/widgets/wishlist_block_view.dart`
- Modify: `planning_entry_screen.dart` (dispatch; menu in heading), `block_tool_tray.dart` (Wishlist entry when R2 on), `link_block_view.dart` (make the preview image public as `PlanningPreviewImage` for reuse)
- Test: `test/features/planning/planning_wishlist_view_test.dart`

**Interfaces:**
- Consumes: Task 7.
- Produces: `WishlistBlockView({required PlanningEntryArgs args, required PlanningBlock block, required List<PlanningMember> members, required String currency, Widget? menu})`.
- Layout (each section an `AnimatedKeyedColumn`, keyed by id; empty sections hidden except My wishes):
  1. Title row (block title or "Wishlist") with the menu.
  2. Notices (caller's): "{Ama} removed '{Scarf}' — it's in your Ideas for {Ama}." with a close button "Dismiss".
  3. **Ours — to sort** (owner NULL): row + buttons "Move to my wishes" / "Move to {Ama}'s wishes" (`Wrap`). Given rows show "Given".
  4. **My wishes**: rows; tap edits (Task 9); "Received" when given; never any claim info. Button "Add a wish".
  5. **{Ama}'s wishes**: rows; trailing state: not claimed → `TextButton` "I'll get this"; claimed by me → label "You're getting this" + `GlassMenuButton` (Mark as given / Not getting it after all); given → "Given" ("You gave this" when claimedByMe). Tapping the row opens its link when it has one.
  6. **Ideas for {Ama}** with a lock icon and "Only you can see this." Rows (tap edits, menu Delete); button "Add an idea".
  7. Totals: when `giftsMinor > 0`, "Your gifts for {Ama}: {money}" (formatPlanningMoney with `currency`).
- Row: name (star icon + semantics "Most wanted" when important), price, notes (2 lines), small preview picture (48×48 `PlanningPreviewImage` with `aspectRatio: 1`) or link host.
- "Mark as given" confirms first: "Mark as given? {Ama} will see it as received."
- Flag off: the title and a plain list of wish names (no sections, no actions).
- A template plan: "Wishes are added in each plan, not the template." and no actions.

- [ ] **Step 1: Failing widget tests.** Sections by owner and their titles use first names; claim button calls `claim_planning_wish` with `p_on true`; claimed-by-me row shows "You're getting this" and its menu gives/unclaims (give after confirm); my given wish shows "Received"; to-sort buttons call `set_planning_wish_owner` with me / partner id; ideas section shows the lock line; notice dismiss calls `dismiss_planning_wish_notice`; totals line only when > 0; flag off shows names only and no "I'll get this"; `200% text, every state: no overflow`; RTL renders; the Wishlist tool appears in the tray only with R2 on.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it + `test/features/planning`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 9: Wish and idea sheets

**Files:**
- Create: `lib/features/planning/presentation/widgets/wish_editor_sheet.dart`
- Modify: `wishlist_block_view.dart` (open them; row menus Edit/Delete for my and to-sort wishes)
- Test: `test/features/planning/planning_wish_sheet_test.dart`

**Interfaces:**
- Produces: `WishEditor({PlanningItem? wish, PlanningWishIdea? idea, required bool isIdea, required String currency, required String? partnerName, required Future<String?> Function(Map<String,dynamic> fields, String id) save})`, opened with `BottomSheetUtils.showDocumentationBottomSheet`. Fields: Name (`AppTextFormField`, dictation on, 500), Link (url keyboard, `planningUrlError`, normalised with `normalizePlanningUrl`), Price (money, `parsePlanningMoney`, currency suffix text), Size, colour or notes (multi-line, dictation on, 2000), Most wanted switch (wishes only; a `Row` with `Switch`, not a ListTile). Header `BottomSheetHeader(title: 'Add a wish' | 'Edit wish' | 'Add an idea for {Ama}' | 'Edit idea', actionLabel: 'Save')`. Fields map to `{text, url, amount_minor, notes, important}` (ideas without `important`). The sheet stays open on error with the message; outside tap unfocuses.
- Delete: confirm "Remove this wish?" (wish) / "Remove this idea?" via `planningConfirm`.

- [ ] **Step 1: Failing tests.** Save round-trips every field to `save_planning_wish` params; empty name shows "Name the wish" and doesn't save; a bad link shows the url error; price "12.50" → 1250; idea sheet has no Most wanted and calls `save_planning_wish_idea`; delete confirms then calls `delete_planning_wish`; outside tap unfocuses; 200% text no overflow with Save visible.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it + `test/features/planning` + `test/architecture`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

### Task 10: Budget follows a Wishlist

**Files:**
- Modify: `budget_block_view.dart` (source option + label), `planning_providers.dart` (`_feedsBudget` includes wishlist), the budget chart builder where it reads the source's items
- Test: `test/features/planning/planning_wishlist_budget_test.dart`

**Interfaces:**
- Consumes: Task 7 (`PlanningBudgetSource.wishlist`, `giftsMinor`).
- Produces: the "What it counts" sheet lists wishlist blocks (R2 on only) as "{title} - your gifts and ideas"; Counts row label "{title} (your gifts)"; spent shows the server figure; the breakdown chart for a wishlist source is built only from the caller's claimed wishes and ideas (never other wishes).

- [ ] **Step 1: Failing tests.** Wishlist appears as a source with R2 on, not with it off; choosing it sends `source_block_id`; Counts label; chart built from claimed + ideas only (an unclaimed priced wish is not in it).
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run `test/features/planning`.** Expected: PASS.
- [ ] **Step 5:** Leave uncommitted.

## Wave C — Docs and the whole round

### Task 11: User manual, flag guard, full suites

**Files:**
- Modify: `lib/app/documentations/user_manual/data/planning_docs.dart` (a "Wishlist and gifts" section under `_wishlist(context)`), `manual_documentation_registry.dart` (`'planningWishlist': ['planning_workspace_r2']`)
- Modify: `test/app/documentations/planning_workspace_docs_test.dart`

- [ ] **Step 1: Failing test:** passage `planningWishlist` hidden without the flag, shown with it; section `planning_wishlist` absent/present accordingly. Run, watch it fail, then write the topic (two sides, I'll get this is secret, Given, Ideas only you see, Ours — to sort, totals count only yours; and "the wish's owner edits it").
- [ ] **Step 2: Run** `flutter test test/features/planning test/app/documentations test/core test/architecture` and the contracts runner. Expected: all PASS (only the 3 healing goldens may fail, and they're not in these paths).
- [ ] **Step 3:** Write the report (`.superpowers/sdd/2026-12-05-planning-workspace-round2/report.md`): migrations in order, the edge function redeploy, flag, rulings, owner to-dos.
- [ ] **Step 4:** Leave uncommitted.
