# Planning: personalised starters + To-dos category — Implementation Plan

> For agentic workers: subagent-driven, 2 phases, each with tests first, an independent review and a fix pass. Checklist v3.1 evidence in each phase report.

**Goal:** The couples journal's starter categories fit the couple: a new To-dos starter, starters chosen by About us (stage, living, children, ceremonies), stage-aware starter items, and "Start from an idea" sorted by fit with already-added ideas hidden.

**Owner-approved design (2026-12-03, in chat):**
1. New starter **To-dos** (icon `check`, colour `green`): template title "This week", one checklist "To do" whose items come from the profile, max 5 (see Content).
2. Starter set by profile. Everyone: Notes, Goals, Date nights, Trips, Wishlist, To-dos, Everyday. Living together: + Home & bills, Groceries, Diet. Long distance: + Next visit. Engaged: + Wedding. Expecting: + Baby. Children yes: + **Family** (new, icon `family`, colour `indigo`). Profile not answered (field null): exactly today's behaviour for that field (Home & bills, Groceries, Diet still seeded when `living` is null; conditional ones not seeded).
3. Add-only: a profile change adds newly fitting starters on the next home read. Never hide, delete or move anything automatically. An **unedited** template (`seed_version IS NOT NULL`) re-personalises when the profile inputs it depends on change; an edited one is never touched.
4. Gallery: per couple, ideas the couple already has (not deleted) are hidden; fitting ideas come first and carry `suggested: true` (Moving house for `apart_nearby` while dating or engaged; Wedding engaged; Baby expecting; Next visit long distance). A Wedding/Baby/Next visit added from the gallery earlier counts as had, so becoming engaged never adds a second Wedding.
5. Copy gated on the same cultural review as About us before production (owner gate, not a build task).

## Global constraints
- Migrations: new files only, timestamps after `20261203300000`. One schema migration + one grants migration (repo convention `_grants.sql`), REVOKE from PUBLIC/anon, GRANT authenticated only for public RPCs. Hosted has NO default grants.
- SQL contracts only on local `attune_spec3a` (or a clone you create and drop). Never attune_test; never run local_pg_setup.sh or local_pg_grants.sql.
- Never `dart format` existing files; new files may be formatted. Don't touch Games, Opinions, Profile, auth_exports.dart.
- No commits, no deploys. Never update the 3 healing journal_list goldens.
- Never write "you both"/"both of you" in copy.
- Old app builds must keep working: keep `list_planning_gallery()` (no args) as is; add a new overload. Unknown icon keys already fall back to a folder icon client-side.

## Content (starter items; `fit` keys: stage, living, children, ceremonies)
To-dos checklist "To do" — take items in this order, matching rows only, stop at 5:
| fit | items |
|---|---|
| stage dating | Plan our next date · Book a weekend away |
| stage engaged | Agree a wedding budget · Meet both families |
| stage married | Review our budget together · Plan our anniversary |
| living together | Restock the basics · Pay the rent |
| living long_distance | Book the next visit · Set our call times |
| living apart_nearby | Plan a weekend together |
| children yes | Book the kids' check-ups · School fees |
| children expecting | Book the next scan |
| (no profile at all / nothing matched) | Plan our next date · Restock the basics · Call family this week |

Family starter (template "This term"): checklist "Kids" items: Doctor and dentist visits · School fees · Uniforms and books · Activities; date block "Next appointment"; text "Notes".
Wedding: when `ceremonies` contains `customary`, add to the "To book" checklist: Knocking ceremony · The list from the family · Customary rites venue (before the existing items).

## Phase 1 — server (one migration pair + contracts)
- `planning_starter_templates`: add `fit jsonb` (null = everyone) and `when_unknown boolean NOT NULL DEFAULT true` (seed when the fit field is null). Renumber `rank` (UNIQUE: update via offset) to: notes 0, goals 1, todos 2, trips 3, date_nights 4, home_bills 5, groceries 6, wishlist 7, diet 8, family 9, wedding 10, baby 11, next_visit 12, everyday 20. home_bills/groceries/diet: fit living=[together], when_unknown true. wedding/baby/next_visit/family: fit as design, when_unknown false; their blocks = the gallery's current blocks (wedding with fit-tagged customary items; family as Content).
- Item-level `fit` inside blocks jsonb (`{"text":..,"fit":{"stage":["dating"]}}`), filtered at instantiation by a new helper `planning_v2_personalise_blocks(p_blocks jsonb, p_profile jsonb) RETURNS jsonb` (pure, IMMUTABLE): keeps items whose fit matches; a checklist payload `"max_items":5` caps; a `"fallback":true` item group is used only when no fit-tagged item matched. `fit` key stripped before instantiate.
- `planning_entries.seed_variant text`: the canonical profile inputs a template used (e.g. `stage=engaged;living=together;children=;ceremonies=customary`, only the fields its blocks reference). `planning_v2_ensure_starters` reads `couple_profiles` once, seeds fitting starters (seed_key lookup ignores deleted_at, as now, so a deleted starter never returns), and re-instantiates an unedited template when version is higher OR seed_variant differs. Keep the advisory lock and sort-key placement logic.
- Gallery-created categories: `create_planning_category_from_gallery` sets `seed_key = gallery key` when the couple has no category with that seed_key; one-time backfill in the migration: for gallery keys wedding/baby/next_visit/moving_house, a couple's non-deleted category with seed_key NULL and lower(name) = lower(gallery name) gets that seed_key (only if no row with that seed_key exists for the couple).
- `list_planning_gallery(p_relationship_id uuid)`: actor check (planning_v2_actor), excludes keys the couple has as a non-deleted category seed_key, adds `suggested` bool, orders suggested first then rank.
- Contracts: `supabase/tests/planning_personalised_starters_contracts.sql` covering: each profile shape seeds the right set; null profile = today's set + To-dos; add-only on change (engaged adds Wedding; living→apart hides nothing); hidden/deleted starter never re-added; unedited template re-personalises, edited not; To-dos item cap/order/fallback; customary items; gallery hide + suggested + order; gallery-added Wedding blocks the starter; backfill; grants (anon denied, non-member denied); concurrency: two ensure_starters in parallel produce one set (extend planning_v2_concurrency.sh pattern or new .sh).

## Phase 2 — client
- `planning_ui.dart` icons: `check` → Icons.checklist_rounded, `family` → Icons.family_restroom_rounded (add to the picker key list too).
- Repository `listGallery(relationshipId)` → new overload; `PlanningGalleryTemplate.suggested`; `planningGalleryProvider` becomes a family on relationshipId; `_NewCategoryChooser` gets relationshipId; a "Suggested for you" heading above suggested ideas, "More ideas" above the rest; empty rest hides its heading. Invalidate the gallery after creating a category.
- Manual: planning_docs.dart gains a short section on starters fitting About us and the To-dos category (no "you both").
- Tests: chooser shows Suggested first and hides had ideas; icons map; repo passes p_relationship_id; text scale 200%; goldens only where intended.
