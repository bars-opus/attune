-- Planning: personalised starters + To-dos category, the server
-- (docs/superpowers/plans/2026-12-03-planning-personalised-starters.md, Phase 1).
--
-- Starters now fit the couple's About us answers (couple_profiles: stage,
-- living, children, ceremonies):
--   * planning_starter_templates.fit (NULL = everyone) + when_unknown (seed
--     when a fit field is unanswered). New starters: To-dos (everyone),
--     Family (children yes), Wedding (engaged), Baby (expecting), Next visit
--     (long distance). Home & bills, Groceries and Diet fit living together
--     but still seed while living is unanswered (today's behaviour).
--   * Item-level fit inside blocks jsonb ({"text":..,"fit":{"stage":[..]}}),
--     a checklist payload "max_items" cap and a "fallback":true group used
--     only when no fit-tagged item matched; filtered by the pure helper
--     planning_v2_personalise_blocks before instantiation.
--   * planning_entries.seed_variant: the profile inputs an unedited template
--     was built from (only the fields and values its blocks reference). An
--     unedited template (seed_version NOT NULL) is rebuilt when its version
--     rises OR its variant changes; an edited one is never touched.
--   * Add-only: a profile change can add newly fitting starters on the next
--     home read. Nothing is hidden, deleted or moved automatically, and a
--     starter row that exists (hidden or not) is never re-added.
--   * planning_starter_offers: a per-couple ledger of starter keys that were
--     seeded, skipped because the couple already had them (gallery_key or
--     same name, deleted included), or made from the gallery. The 30-day
--     purge never touches it, so a purged, renamed or deleted category can
--     never spawn an undeletable starter later. Rows go with the
--     relationship (FK cascade: purge_relationship / account deletion).
--   * Starters are not added while the couple has 50 live categories (the
--     create_planning_category limit); they are added once below it.
--
-- Gallery ideas made into categories are remembered in a NEW column
-- planning_categories.gallery_key, NOT seed_key (design ruling, phase-1
-- report): seed_key marks a starter, and every app build hides "Delete
-- category" and offers "Reset template" for starters, and the server refuses
-- to delete them (planning_category_starter_never_deleted). Tagging gallery
-- categories with seed_key would take Delete away from categories couples
-- made themselves and break Reset for Moving house (no starter row).
--
-- list_planning_gallery(p_relationship_id): per couple, hides ideas the
-- couple already has (a live category with that seed_key or gallery_key, or
-- the same name), marks fitting ideas suggested and lists them first. The
-- no-arg list_planning_gallery() is unchanged for older app builds.
-- Grants in 20261203400010_planning_personalised_starters_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

-- 1. Columns ---------------------------------------------------------------

ALTER TABLE public.planning_starter_templates
  ADD COLUMN fit jsonb NULL CHECK (fit IS NULL OR jsonb_typeof(fit) = 'object'),
  ADD COLUMN when_unknown boolean NOT NULL DEFAULT true,
  -- The conditional (life-event) starters a couple may delete when life
  -- changes (final fix pass I2); the offers ledger stops them coming back.
  ADD COLUMN deletable boolean NOT NULL DEFAULT false;

ALTER TABLE public.planning_gallery_templates
  ADD COLUMN fit jsonb NULL CHECK (fit IS NULL OR jsonb_typeof(fit) = 'object');

ALTER TABLE public.planning_entries
  ADD COLUMN seed_variant text NULL CHECK (seed_variant IS NULL OR char_length(seed_variant) <= 200);

ALTER TABLE public.planning_categories
  ADD COLUMN gallery_key text NULL CHECK (gallery_key IS NULL OR char_length(gallery_key) BETWEEN 1 AND 32);

CREATE TABLE public.planning_starter_offers (
  relationship_id uuid NOT NULL REFERENCES public.relationships(id) ON DELETE CASCADE,
  seed_key        text NOT NULL CHECK (char_length(seed_key) BETWEEN 1 AND 32),
  created_at      timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (relationship_id, seed_key)
);
ALTER TABLE public.planning_starter_offers ENABLE ROW LEVEL SECURITY;   -- server-only, no policies

-- Starters stay undeletable except the conditional ones (mirrors
-- planning_starter_templates.deletable; checked by a guard below).
ALTER TABLE public.planning_categories DROP CONSTRAINT planning_category_starter_never_deleted;
ALTER TABLE public.planning_categories ADD CONSTRAINT planning_category_starter_never_deleted
  CHECK (seed_key IS NULL OR deleted_at IS NULL OR seed_key IN ('wedding', 'baby', 'family', 'next_visit'));

ALTER TABLE public.planning_categories DROP CONSTRAINT planning_categories_seed_key_check;
ALTER TABLE public.planning_categories ADD CONSTRAINT planning_categories_seed_key_check
  CHECK (seed_key IN ('notes','goals','todos','trips','date_nights','home_bills','groceries','wishlist',
                      'diet','family','wedding','baby','next_visit','everyday'));

-- 2. Icons: To-dos and Family -----------------------------------------------

CREATE OR REPLACE FUNCTION public.planning_v2_icons()
RETURNS text[] LANGUAGE sql IMMUTABLE AS $$
  SELECT ARRAY['flag','plane','heart','home','cart','sun','star','gift','book',
               'dumbbell','utensils','baby','ring','box','music','paw','note',
               'check','family'];
$$;

-- 3. Pure helpers -------------------------------------------------------------

-- Does a fit object match a profile? fit NULL matches everyone. Every field
-- in the fit must match (AND); a field matches when the profile value is in
-- the fit's list (for ceremonies, an array of labels: when any label is).
-- An unanswered field (missing or JSON null) matches only when p_when_unknown.
CREATE OR REPLACE FUNCTION public.planning_v2_fit_matches(p_fit jsonb, p_profile jsonb, p_when_unknown boolean)
RETURNS boolean LANGUAGE plpgsql IMMUTABLE SET search_path = public AS $$
DECLARE
  v_field   text;
  v_allowed jsonb;
  v_value   jsonb;
BEGIN
  IF p_fit IS NULL OR jsonb_typeof(p_fit) <> 'object' THEN RETURN true; END IF;
  FOR v_field, v_allowed IN SELECT key, value FROM jsonb_each(p_fit) LOOP
    v_value := p_profile -> v_field;
    IF v_value IS NULL OR jsonb_typeof(v_value) = 'null' THEN
      IF NOT coalesce(p_when_unknown, false) THEN RETURN false; END IF;
    ELSIF jsonb_typeof(v_value) = 'array' THEN
      IF NOT EXISTS (SELECT 1 FROM jsonb_array_elements_text(v_value) x WHERE v_allowed ? x) THEN
        RETURN false;
      END IF;
    ELSIF NOT (v_allowed ? (v_value #>> '{}')) THEN
      RETURN false;
    END IF;
  END LOOP;
  RETURN true;
END;
$$;

-- Filters a template's blocks for a profile. Per block with items: keeps
-- items without fit, items whose fit matches (unanswered = no match), and the
-- "fallback":true group only when no fit-tagged item matched; then, when
-- payload.min_items is set and fewer items were kept, tops up from the
-- fallback group in order, skipping texts already kept; then caps at
-- payload.max_items. Strips fit, fallback, min_items and max_items so the
-- result is plain block definitions for planning_v2_instantiate_blocks.
CREATE OR REPLACE FUNCTION public.planning_v2_personalise_blocks(p_blocks jsonb, p_profile jsonb)
RETURNS jsonb LANGUAGE plpgsql IMMUTABLE SET search_path = public AS $$
DECLARE
  v_out     jsonb := '[]'::jsonb;
  v_block   jsonb;
  v_items   jsonb;
  v_item    jsonb;
  v_list    jsonb[];
  v_kept    jsonb;
  v_matched boolean;
  v_min     int;
  v_max     int;
BEGIN
  IF p_blocks IS NULL OR jsonb_typeof(p_blocks) <> 'array' THEN RETURN p_blocks; END IF;
  FOR v_block IN SELECT t.value FROM jsonb_array_elements(p_blocks) WITH ORDINALITY t(value, ord) ORDER BY t.ord LOOP
    v_items := v_block -> 'items';
    IF v_items IS NOT NULL AND jsonb_typeof(v_items) = 'array' THEN
      SELECT coalesce(bool_or(public.planning_v2_fit_matches(i.value -> 'fit', p_profile, false)), false)
        INTO v_matched
      FROM jsonb_array_elements(v_items) i
      WHERE i.value ? 'fit' AND NOT coalesce((i.value ->> 'fallback')::boolean, false);
      v_min := CASE WHEN jsonb_typeof(v_block -> 'payload' -> 'min_items') = 'number'
                    THEN (v_block -> 'payload' ->> 'min_items')::int END;
      v_max := CASE WHEN jsonb_typeof(v_block -> 'payload' -> 'max_items') = 'number'
                    THEN (v_block -> 'payload' ->> 'max_items')::int END;
      SELECT coalesce(array_agg(i.value ORDER BY i.ord), '{}')
        INTO v_list
      FROM jsonb_array_elements(v_items) WITH ORDINALITY i(value, ord)
      WHERE CASE
              WHEN coalesce((i.value ->> 'fallback')::boolean, false) THEN NOT v_matched
              WHEN i.value ? 'fit' THEN public.planning_v2_fit_matches(i.value -> 'fit', p_profile, false)
              ELSE true
            END;
      IF v_min IS NOT NULL AND coalesce(array_length(v_list, 1), 0) < v_min THEN
        FOR v_item IN SELECT i.value FROM jsonb_array_elements(v_items) WITH ORDINALITY i(value, ord)
                      WHERE coalesce((i.value ->> 'fallback')::boolean, false) ORDER BY i.ord LOOP
          EXIT WHEN coalesce(array_length(v_list, 1), 0) >= v_min;
          IF NOT EXISTS (SELECT 1 FROM unnest(v_list) k WHERE k ->> 'text' IS NOT DISTINCT FROM v_item ->> 'text') THEN
            v_list := v_list || v_item;
          END IF;
        END LOOP;
      END IF;
      IF v_max IS NOT NULL THEN v_list := v_list[1:v_max]; END IF;
      SELECT coalesce(jsonb_agg(k.item - 'fit' - 'fallback' ORDER BY k.n), '[]'::jsonb)
        INTO v_kept
      FROM unnest(v_list) WITH ORDINALITY k(item, n);
      v_block := jsonb_set(v_block, '{items}', v_kept);
    END IF;
    IF jsonb_typeof(v_block -> 'payload') = 'object' THEN
      v_block := jsonb_set(v_block, '{payload}', (v_block -> 'payload') - 'max_items' - 'min_items');
    END IF;
    v_out := v_out || jsonb_build_array(v_block);
  END LOOP;
  RETURN v_out;
END;
$$;

-- The canonical profile inputs a template's blocks depend on, e.g.
-- 'stage=engaged;living=together;children=' (fields in a fixed order, only
-- those its item fits reference; a value the blocks never name, or an
-- unanswered field, reads as empty; ceremonies = the referenced labels the
-- couple has, sorted). NULL when no item has a fit. Two profiles with the
-- same variant always produce the same personalised blocks.
CREATE OR REPLACE FUNCTION public.planning_v2_seed_variant(p_blocks jsonb, p_profile jsonb)
RETURNS text LANGUAGE sql IMMUTABLE SET search_path = public AS $$
  WITH refs AS (
    SELECT f.key AS field, v.value AS val
    FROM jsonb_array_elements(CASE WHEN jsonb_typeof(p_blocks) = 'array' THEN p_blocks ELSE '[]'::jsonb END) b,
         jsonb_array_elements(CASE WHEN jsonb_typeof(b.value -> 'items') = 'array'
                                   THEN b.value -> 'items' ELSE '[]'::jsonb END) i,
         jsonb_each(CASE WHEN jsonb_typeof(i.value -> 'fit') = 'object'
                         THEN i.value -> 'fit' ELSE '{}'::jsonb END) f,
         jsonb_array_elements_text(CASE WHEN jsonb_typeof(f.value) = 'array'
                                        THEN f.value ELSE '[]'::jsonb END) v
  ), fields AS (
    SELECT field, array_agg(DISTINCT val) AS vals,
           array_position(ARRAY['stage','living','children','ceremonies'], field) AS pos
    FROM refs GROUP BY field
  )
  SELECT string_agg(
           f.field || '=' || coalesce((
             SELECT string_agg(x, ',' ORDER BY x)
             FROM (SELECT DISTINCT x FROM jsonb_array_elements_text(
                     CASE jsonb_typeof(p_profile -> f.field)
                       WHEN 'array' THEN p_profile -> f.field
                       WHEN 'string' THEN jsonb_build_array(p_profile -> f.field)
                       ELSE '[]'::jsonb END) x
                   WHERE x = ANY (f.vals)) s), ''),
           ';' ORDER BY f.pos NULLS LAST, f.field)
  FROM fields f;
$$;

-- The couple's About us inputs for personalisation, or '{}' (all unanswered).
CREATE OR REPLACE FUNCTION public.planning_v2_couple_profile(p_rel uuid)
RETURNS jsonb LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT coalesce((
    SELECT jsonb_build_object(
             'stage', cp.stage, 'living', cp.living, 'children', cp.children,
             'ceremonies', (SELECT coalesce(jsonb_agg(DISTINCT c.value ->> 'label')
                                              FILTER (WHERE c.value ->> 'label' IS NOT NULL), '[]'::jsonb)
                            FROM jsonb_array_elements(CASE WHEN jsonb_typeof(cp.ceremonies) = 'array'
                                                           THEN cp.ceremonies ELSE '[]'::jsonb END) c))
    FROM public.couple_profiles cp WHERE cp.relationship_id = p_rel), '{}'::jsonb);
$$;

-- 4. Content ----------------------------------------------------------------

-- Wedding (gallery and starter): customary items LAST in "To book" (after
-- the general, unsectioned items, so the section heading covers only them;
-- final fix pass I1), in a "Customary rites" section so they read as
-- optional, for engaged couples
-- (owner ruling, fix round 1: couple_profiles only allows ceremonies once
-- married, so a ceremonies fit could never reach couples planning one).
UPDATE public.planning_gallery_templates g
   SET version = g.version + 1,
       blocks = (
         SELECT jsonb_agg(
                  CASE WHEN b.value ->> 'type' = 'checklist' AND b.value -> 'payload' ->> 'title' = 'To book'
                       THEN jsonb_set(b.value, '{items}',
                              coalesce(b.value -> 'items', '[]'::jsonb) ||
                              $j$[{"text": "Knocking ceremony", "section": "Customary rites", "fit": {"stage": ["engaged"]}},
                                  {"text": "The list from the family", "section": "Customary rites", "fit": {"stage": ["engaged"]}},
                                  {"text": "Customary rites venue", "section": "Customary rites", "fit": {"stage": ["engaged"]}}]$j$::jsonb)
                       ELSE b.value END
                  ORDER BY b.ord)
         FROM jsonb_array_elements(g.blocks) WITH ORDINALITY b(value, ord))
 WHERE g.key = 'wedding';

UPDATE public.planning_gallery_templates SET fit = '{"living": ["apart_nearby"], "stage": ["dating", "engaged"]}'
 WHERE key = 'moving_house';
UPDATE public.planning_gallery_templates SET fit = '{"stage": ["engaged"]}' WHERE key = 'wedding';
UPDATE public.planning_gallery_templates SET fit = '{"children": ["expecting"]}' WHERE key = 'baby';
UPDATE public.planning_gallery_templates SET fit = '{"living": ["long_distance"]}' WHERE key = 'next_visit';

-- Renumber starter ranks (UNIQUE: move out of the way first).
UPDATE public.planning_starter_templates SET rank = rank + 1000;
UPDATE public.planning_starter_templates s SET rank = r.rank
  FROM (VALUES ('notes', 0), ('goals', 1), ('trips', 3), ('date_nights', 4), ('home_bills', 5),
               ('groceries', 6), ('wishlist', 7), ('diet', 8), ('everyday', 20)) r(seed_key, rank)
 WHERE s.seed_key = r.seed_key;

UPDATE public.planning_starter_templates
   SET fit = '{"living": ["together"]}', when_unknown = true
 WHERE seed_key IN ('home_bills', 'groceries', 'diet');

INSERT INTO public.planning_starter_templates
  (seed_key, version, name, icon, color, rank, template_title, blocks, fit, when_unknown)
VALUES
  ('todos', 1, 'To-dos', 'check', 'green', 2, 'This week',
   $j$[{"type": "checklist", "payload": {"title": "To do", "min_items": 3, "max_items": 5}, "items": [
        {"text": "Plan our next date", "fit": {"stage": ["dating"]}},
        {"text": "Book a weekend away", "fit": {"stage": ["dating"]}},
        {"text": "Agree a wedding budget", "fit": {"stage": ["engaged"]}},
        {"text": "Meet both families", "fit": {"stage": ["engaged"]}},
        {"text": "Review our budget together", "fit": {"stage": ["married"]}},
        {"text": "Plan our anniversary", "fit": {"stage": ["married"]}},
        {"text": "Restock the basics", "fit": {"living": ["together"]}},
        {"text": "Pay the rent", "fit": {"living": ["together"]}},
        {"text": "Book the next visit", "fit": {"living": ["long_distance"]}},
        {"text": "Set our call times", "fit": {"living": ["long_distance"]}},
        {"text": "Plan a weekend together", "fit": {"living": ["apart_nearby"]}},
        {"text": "Book the kids' check-ups", "fit": {"children": ["yes"]}},
        {"text": "School fees", "fit": {"children": ["yes"]}},
        {"text": "Book the next scan", "fit": {"children": ["expecting"]}},
        {"text": "Plan our next date", "fallback": true},
        {"text": "Restock the basics", "fallback": true},
        {"text": "Call family this week", "fallback": true}]}]$j$::jsonb,
   NULL, true),
  ('family', 1, 'Family', 'family', 'indigo', 9, 'This term',
   $j$[{"type": "checklist", "payload": {"title": "Kids"}, "items": [
        {"text": "Doctor and dentist visits"}, {"text": "School fees"},
        {"text": "Uniforms and books"}, {"text": "Activities"}]},
       {"type": "date", "payload": {"title": "Next appointment"}},
       {"type": "text", "payload": {"delta": [{"insert": "Notes"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "\n"}]}}]$j$::jsonb,
   '{"children": ["yes"]}', false);
UPDATE public.planning_starter_templates SET deletable = true WHERE seed_key = 'family';

INSERT INTO public.planning_starter_templates
  (seed_key, version, name, icon, color, rank, template_title, blocks, fit, when_unknown, deletable)
SELECT g.key, 1, g.name, g.icon, g.color, r.rank, g.name, g.blocks, r.fit::jsonb, false, true
FROM public.planning_gallery_templates g
JOIN (VALUES ('wedding', 10, '{"stage": ["engaged"]}'),
             ('baby', 11, '{"children": ["expecting"]}'),
             ('next_visit', 12, '{"living": ["long_distance"]}')) r(key, rank, fit) ON r.key = g.key;

DO $$
BEGIN
  IF (SELECT count(*) FROM public.planning_starter_templates) <> 14
     OR EXISTS (SELECT 1 FROM public.planning_starter_templates WHERE rank >= 1000)
     OR (SELECT array_agg(seed_key ORDER BY seed_key) FROM public.planning_starter_templates WHERE deletable)
        IS DISTINCT FROM ARRAY['baby', 'family', 'next_visit', 'wedding'] THEN
    RAISE EXCEPTION 'planning_personalised_starters: starter rows wrong';
  END IF;
END $$;

-- 5. Backfill: gallery-made categories from before gallery_key existed ------
-- A live, non-starter category named like a gallery idea counts as made from
-- it (Wedding, Baby, Next visit, Moving house), unless the couple already has
-- a category with that key.
UPDATE public.planning_categories c
   SET gallery_key = g.key
  FROM public.planning_gallery_templates g
 WHERE g.key IN ('wedding', 'baby', 'next_visit', 'moving_house')
   AND c.deleted_at IS NULL AND c.seed_key IS NULL AND c.gallery_key IS NULL
   AND lower(btrim(c.name)) = lower(g.name)
   AND NOT EXISTS (SELECT 1 FROM public.planning_categories o
                   WHERE o.relationship_id = c.relationship_id
                     AND (o.seed_key = g.key OR o.gallery_key = g.key));

-- Offers ledger backfill: every existing couple, from every category it has
-- or had (deleted included): its starters, gallery-made ones and same-named
-- ones (Notes and Everyday by seed_key only, as in seeding).
INSERT INTO public.planning_starter_offers (relationship_id, seed_key)
SELECT DISTINCT c.relationship_id, s.seed_key
FROM public.planning_categories c
JOIN public.planning_starter_templates s
  ON c.seed_key = s.seed_key OR c.gallery_key = s.seed_key
  OR (s.seed_key NOT IN ('notes', 'everyday') AND lower(btrim(c.name)) = lower(s.name))
ON CONFLICT DO NOTHING;

-- 6. Seeding ------------------------------------------------------------------

-- Lazily seeds the starters that fit the couple and rebuilds unedited
-- templates. Serialized per couple (advisory lock), so two partners opening
-- Planning at the same moment produce one set. Add-only: a starter row that
-- exists (hidden included; starters cannot be deleted) is never re-added.
-- A missing starter is added only when (in order): it is not in the offers
-- ledger; it fits; the couple does not already have it from the gallery
-- (gallery_key) or, except Notes and Everyday which the app relies on, as a
-- same-named category (deleted included; such a skip is written to the
-- ledger); and the couple has fewer than 50 live categories (no ledger row,
-- so it is added once below the limit). A seeded starter is written to the
-- ledger.
CREATE OR REPLACE FUNCTION public.planning_v2_ensure_starters(p_rel uuid)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  s          public.planning_starter_templates;
  v_profile  jsonb;
  v_cat      uuid;
  v_tpl      public.planning_entries;
  v_new      uuid;
  v_key      text;
  v_min_rank int;
  v_variant  text;
BEGIN
  PERFORM pg_advisory_xact_lock(hashtext('planning_v2_categories'), hashtext(p_rel::text));
  v_profile := public.planning_v2_couple_profile(p_rel);
  FOR s IN SELECT * FROM public.planning_starter_templates ORDER BY rank LOOP
    SELECT id INTO v_cat FROM public.planning_categories
    WHERE relationship_id = p_rel AND seed_key = s.seed_key;
    IF NOT FOUND THEN
      CONTINUE WHEN EXISTS (SELECT 1 FROM public.planning_starter_offers o
                            WHERE o.relationship_id = p_rel AND o.seed_key = s.seed_key);
      CONTINUE WHEN NOT public.planning_v2_fit_matches(s.fit, v_profile, s.when_unknown);
      IF EXISTS (
        SELECT 1 FROM public.planning_categories c
        WHERE c.relationship_id = p_rel
          AND (c.gallery_key = s.seed_key
               OR (s.seed_key NOT IN ('notes', 'everyday') AND lower(btrim(c.name)) = lower(s.name)))) THEN
        INSERT INTO public.planning_starter_offers (relationship_id, seed_key)
        VALUES (p_rel, s.seed_key) ON CONFLICT DO NOTHING;
        CONTINUE;
      END IF;
      CONTINUE WHEN (SELECT count(*) FROM public.planning_categories
                     WHERE relationship_id = p_rel AND deleted_at IS NULL) >= 50;
      SELECT min(t.rank) INTO v_min_rank
      FROM public.planning_categories c
      JOIN public.planning_starter_templates t ON t.seed_key = c.seed_key
      WHERE c.relationship_id = p_rel;
      IF v_min_rank IS NOT NULL AND s.rank < v_min_rank THEN
        v_key := public.planning_key_between(NULL,
          (SELECT min(sort_key) FROM public.planning_categories
           WHERE relationship_id = p_rel AND deleted_at IS NULL));
      ELSE
        v_key := public.planning_key_between(
          (SELECT max(sort_key) FROM public.planning_categories
           WHERE relationship_id = p_rel AND deleted_at IS NULL), NULL);
      END IF;
      v_cat := gen_random_uuid();
      INSERT INTO public.planning_categories (id, relationship_id, seed_key, name, icon, color, sort_key)
      VALUES (v_cat, p_rel, s.seed_key, s.name, s.icon, s.color, v_key);
      IF char_length(v_key) > 32 THEN PERFORM public.planning_v2_rebalance_categories(p_rel); END IF;
      v_new := gen_random_uuid();
      INSERT INTO public.planning_entries (id, relationship_id, category_id, is_template, seed_version,
                                           seed_variant, title)
      VALUES (v_new, p_rel, v_cat, true, s.version,
              public.planning_v2_seed_variant(s.blocks, v_profile), s.template_title);
      PERFORM public.planning_v2_instantiate_blocks(p_rel, v_new, NULL,
                public.planning_v2_personalise_blocks(s.blocks, v_profile));
      INSERT INTO public.planning_starter_offers (relationship_id, seed_key)
      VALUES (p_rel, s.seed_key) ON CONFLICT DO NOTHING;
    ELSE
      SELECT * INTO v_tpl FROM public.planning_entries
      WHERE category_id = v_cat AND is_template AND deleted_at IS NULL FOR UPDATE;
      IF FOUND AND v_tpl.seed_version IS NOT NULL THEN
        v_variant := public.planning_v2_seed_variant(s.blocks, v_profile);
        IF v_tpl.seed_version < s.version OR v_tpl.seed_variant IS DISTINCT FROM v_variant THEN
          UPDATE public.planning_block_items SET deleted_at = now()
          WHERE deleted_at IS NULL
            AND block_id IN (SELECT id FROM public.planning_blocks WHERE entry_id = v_tpl.id);
          UPDATE public.planning_blocks SET deleted_at = now()
          WHERE entry_id = v_tpl.id AND deleted_at IS NULL;
          PERFORM public.planning_v2_instantiate_blocks(p_rel, v_tpl.id, NULL,
                    public.planning_v2_personalise_blocks(s.blocks, v_profile));
          UPDATE public.planning_entries
             SET seed_version = s.version, seed_variant = v_variant, title = s.template_title
           WHERE id = v_tpl.id;
        END IF;
      END IF;
    END IF;
  END LOOP;
END;
$$;

-- Reset template: personalised the same way as seeding.
CREATE OR REPLACE FUNCTION public.reset_planning_template(p_category_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_rel     uuid;
  v_actor   uuid;
  v_cat     public.planning_categories;
  v_tpl     public.planning_entries;
  s         public.planning_starter_templates;
  v_profile jsonb;
BEGIN
  SELECT relationship_id INTO v_rel FROM public.planning_categories WHERE id = p_category_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_actor := public.planning_v2_actor(v_rel);
  SELECT * INTO v_cat FROM public.planning_categories WHERE id = p_category_id FOR SHARE;
  IF v_cat.seed_key IS NULL THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"starter"}'); END IF;
  SELECT * INTO s FROM public.planning_starter_templates WHERE seed_key = v_cat.seed_key;
  v_profile := public.planning_v2_couple_profile(v_rel);
  SELECT * INTO v_tpl FROM public.planning_entries
  WHERE category_id = p_category_id AND is_template AND deleted_at IS NULL FOR UPDATE;
  UPDATE public.planning_block_items SET deleted_at = now()
  WHERE deleted_at IS NULL AND block_id IN (SELECT id FROM public.planning_blocks WHERE entry_id = v_tpl.id);
  UPDATE public.planning_blocks SET deleted_at = now() WHERE entry_id = v_tpl.id AND deleted_at IS NULL;
  PERFORM public.planning_v2_instantiate_blocks(v_rel, v_tpl.id, v_actor,
            public.planning_v2_personalise_blocks(s.blocks, v_profile));
  UPDATE public.planning_entries
     SET seed_version = s.version, seed_variant = public.planning_v2_seed_variant(s.blocks, v_profile),
         title = s.template_title,
         last_activity_at = clock_timestamp(), last_activity_by = v_actor
   WHERE id = v_tpl.id;
  PERFORM public.bump_planning_signal(v_rel);
  RETURN public.planning_v2_entry_detail(v_tpl.id);
END;
$$;

-- 7. Gallery --------------------------------------------------------------------

-- A category made from a gallery idea remembers the idea (gallery_key), and
-- its blocks are personalised like a starter's. An idea that is also a
-- starter (Wedding, Baby, Next visit) goes in the offers ledger, so that
-- starter is never seeded later, even after this category is deleted and
-- purged.
CREATE OR REPLACE FUNCTION public.create_planning_category_from_gallery(p_id uuid, p_relationship_id uuid, p_gallery_key text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_actor uuid := public.planning_v2_actor(p_relationship_id);
  g       public.planning_gallery_templates;
  v_cat   jsonb;
  v_tpl   uuid;
BEGIN
  SELECT * INTO g FROM public.planning_gallery_templates WHERE key = p_gallery_key;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"gallery_key"}'); END IF;
  IF EXISTS (SELECT 1 FROM public.planning_categories WHERE id = p_id) THEN
    RETURN public.create_planning_category(p_id, p_relationship_id, g.name, g.icon, g.color);
  END IF;
  PERFORM public.create_planning_category(p_id, p_relationship_id, g.name, g.icon, g.color);
  UPDATE public.planning_categories SET gallery_key = g.key WHERE id = p_id
  RETURNING to_jsonb(planning_categories.*) INTO v_cat;
  INSERT INTO public.planning_starter_offers (relationship_id, seed_key)
  SELECT p_relationship_id, s.seed_key FROM public.planning_starter_templates s WHERE s.seed_key = g.key
  ON CONFLICT DO NOTHING;
  SELECT id INTO v_tpl FROM public.planning_entries WHERE category_id = p_id AND is_template AND deleted_at IS NULL;
  PERFORM public.planning_v2_instantiate_blocks(p_relationship_id, v_tpl, v_actor,
            public.planning_v2_personalise_blocks(g.blocks, public.planning_v2_couple_profile(p_relationship_id)));
  RETURN v_cat;
END;
$$;

-- Per couple: ideas the couple already has (a live category with that
-- seed_key or gallery_key, or the same name; hidden still counts) are left
-- out; ideas that fit About us carry suggested = true and come first.
CREATE OR REPLACE FUNCTION public.list_planning_gallery(p_relationship_id uuid)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_profile jsonb;
BEGIN
  PERFORM public.planning_v2_actor(p_relationship_id);
  v_profile := public.planning_v2_couple_profile(p_relationship_id);
  RETURN (
    SELECT coalesce(jsonb_agg(jsonb_build_object(
             'key', x.key, 'name', x.name, 'icon', x.icon, 'color', x.color, 'description', x.description,
             'block_types', (SELECT jsonb_agg(b ->> 'type') FROM jsonb_array_elements(x.blocks) b),
             'suggested', x.suggested)
           ORDER BY x.suggested DESC, x.rank), '[]'::jsonb)
    FROM (
      SELECT g.*, (g.fit IS NOT NULL AND public.planning_v2_fit_matches(g.fit, v_profile, false)) AS suggested
      FROM public.planning_gallery_templates g
      WHERE NOT EXISTS (
        SELECT 1 FROM public.planning_categories c
        WHERE c.relationship_id = p_relationship_id AND c.deleted_at IS NULL
          AND (c.seed_key = g.key OR c.gallery_key = g.key OR lower(btrim(c.name)) = lower(g.name)))
    ) x);
END;
$$;

-- 8. Deleting conditional starters (final fix pass I2) -----------------------

-- A starter whose template row says deletable (Wedding, Baby, Family, Next
-- visit) can be deleted like any category; the others still cannot. Its
-- offers-ledger row (written when it was seeded) keeps it from coming back.
CREATE OR REPLACE FUNCTION public.delete_planning_category(p_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_rel uuid; v_row public.planning_categories; v_n int; v_now timestamptz := now();
BEGIN
  SELECT relationship_id INTO v_rel FROM public.planning_categories WHERE id = p_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  PERFORM public.planning_v2_actor(v_rel);
  SELECT * INTO v_row FROM public.planning_categories WHERE id = p_id FOR UPDATE;
  IF v_row.deleted_at IS NOT NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF v_row.seed_key IS NOT NULL AND NOT coalesce(
       (SELECT deletable FROM public.planning_starter_templates WHERE seed_key = v_row.seed_key), false) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"starter"}');
  END IF;
  IF v_row.seed_key IS NOT NULL THEN
    INSERT INTO public.planning_starter_offers (relationship_id, seed_key)
    VALUES (v_rel, v_row.seed_key) ON CONFLICT DO NOTHING;
  END IF;
  -- Lock order is category -> entry -> block -> item. Every block and item
  -- RPC locks its ENTRY first, so take the entries here before touching any
  -- block or item row; updating items/blocks first deadlocked against a
  -- partner's concurrent save (final review I1).
  PERFORM 1 FROM public.planning_entries WHERE category_id = p_id ORDER BY id FOR UPDATE;
  SELECT count(*) INTO v_n FROM public.planning_entries
  WHERE category_id = p_id AND NOT is_template AND deleted_at IS NULL;
  UPDATE public.planning_block_items SET deleted_at = v_now
  WHERE deleted_at IS NULL AND block_id IN (
    SELECT b.id FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
    WHERE e.category_id = p_id);
  UPDATE public.planning_blocks SET deleted_at = v_now
  WHERE deleted_at IS NULL AND entry_id IN (SELECT id FROM public.planning_entries WHERE category_id = p_id);
  UPDATE public.planning_entries SET deleted_at = v_now WHERE category_id = p_id AND deleted_at IS NULL;
  UPDATE public.planning_categories SET deleted_at = v_now WHERE id = p_id;
  PERFORM public.bump_planning_signal(v_rel);
  RETURN jsonb_build_object('deleted_entries', v_n);
END;
$$;

-- Home read: unchanged, plus "deletable" per category (custom categories and
-- deletable starters), so the app offers Delete for exactly those.
CREATE OR REPLACE FUNCTION public.get_planning_home(p_relationship_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_actor  uuid := public.planning_v2_actor(p_relationship_id);
  v_result jsonb;
BEGIN
  PERFORM public.planning_v2_ensure_starters(p_relationship_id);
  SELECT coalesce(jsonb_agg(jsonb_build_object(
           'id', c.id, 'seed_key', c.seed_key, 'name', c.name, 'icon', c.icon,
           'color', c.color, 'sort_key', c.sort_key, 'hidden', c.hidden_at IS NOT NULL,
           'template_entry_id', t.id,
           'entry_count', coalesce(e.cnt, 0),
           'has_new', coalesce(e.any_new, false),
           'deletable', c.seed_key IS NULL OR coalesce(st.deletable, false)
         ) ORDER BY c.sort_key, c.id), '[]'::jsonb)
    INTO v_result
  FROM public.planning_categories c
  LEFT JOIN public.planning_starter_templates st ON st.seed_key = c.seed_key
  LEFT JOIN public.planning_entries t
         ON t.category_id = c.id AND t.is_template AND t.deleted_at IS NULL
  LEFT JOIN LATERAL (
    SELECT count(*) AS cnt,
           -- A plan in here is new to the caller; put-away plans stay quiet.
           bool_or(x.status <> 'archived'
                   AND x.last_activity_by <> v_actor
                   AND x.last_activity_at > coalesce(sn.seen_at, '-infinity'::timestamptz)) AS any_new
    FROM public.planning_entries x
    LEFT JOIN public.planning_entry_seen sn ON sn.entry_id = x.id AND sn.user_id = v_actor
    WHERE x.category_id = c.id AND NOT x.is_template AND x.deleted_at IS NULL
  ) e ON true
  WHERE c.relationship_id = p_relationship_id AND c.deleted_at IS NULL
    AND (c.seed_key IS DISTINCT FROM 'everyday' OR coalesce(e.cnt, 0) > 0);
  RETURN jsonb_build_object('categories', v_result);
END;
$$;

-- 9. To-dos read: the To-dos category's items (final fix pass I3) -----------

-- As 20261203100500, plus: every open checklist item in a live plan of the
-- couple's To-dos starter category (seed_key 'todos') is a to-do even with
-- no owner and no date, and every row says in_todos_category. Two disjoint
-- branches: the indexed owner/date rule outside the To-dos category
-- (planning_block_items_todo_idx), and every open checklist item inside it.
-- Order and cap unchanged. The reminders job still needs a due date.
CREATE OR REPLACE FUNCTION public.list_planning_todos(p_relationship_id uuid)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
DECLARE
  c_cap constant int := 200;
  v_todos jsonb;
  v_n int;
  v_members jsonb;
BEGIN
  PERFORM public.planning_v2_actor(p_relationship_id);

  WITH cand AS (
    SELECT i.id, i.text, i.assigned_to AS raw_assigned, i.due_date, i.version, i.block_id, i.sort_key,
           b.block_type, e.id AS entry_id, e.title AS entry_title,
           c.id AS category_id, c.name, c.icon, c.color, c.seed_key, false AS in_todos_category
    FROM public.planning_block_items i
    JOIN public.relationships r ON r.id = i.relationship_id
    JOIN public.planning_blocks b
      ON b.id = i.block_id AND b.deleted_at IS NULL AND b.block_type IN ('checklist', 'expenses')
    JOIN public.planning_entries e
      ON e.id = b.entry_id AND e.deleted_at IS NULL AND NOT e.is_template AND e.status = 'active'
    JOIN public.planning_categories c
      ON c.id = e.category_id AND c.deleted_at IS NULL AND c.hidden_at IS NULL
    WHERE i.relationship_id = p_relationship_id
      AND i.deleted_at IS NULL AND i.checked_at IS NULL
      AND (i.assigned_to IS NOT NULL OR i.due_date IS NOT NULL)   -- planning_block_items_todo_idx
      AND CASE WHEN b.block_type = 'checklist'
               THEN i.assigned_to IN (r.user_a, r.user_b) OR i.due_date IS NOT NULL
               ELSE c.seed_key = 'home_bills' AND i.due_date IS NOT NULL END
      AND NOT (b.block_type = 'checklist' AND c.seed_key IS NOT DISTINCT FROM 'todos')
    UNION ALL
    SELECT i.id, i.text, i.assigned_to, i.due_date, i.version, i.block_id, i.sort_key,
           b.block_type, e.id, e.title,
           c.id, c.name, c.icon, c.color, c.seed_key, true
    FROM public.planning_categories c
    JOIN public.planning_entries e
      ON e.category_id = c.id AND e.deleted_at IS NULL AND NOT e.is_template AND e.status = 'active'
    JOIN public.planning_blocks b
      ON b.entry_id = e.id AND b.deleted_at IS NULL AND b.block_type = 'checklist'
    JOIN public.planning_block_items i
      ON i.block_id = b.id AND i.deleted_at IS NULL AND i.checked_at IS NULL
    WHERE c.relationship_id = p_relationship_id AND c.seed_key = 'todos'
      AND c.deleted_at IS NULL AND c.hidden_at IS NULL
  ), page AS (
    SELECT x.id, x.text,
           -- The job's recipient rule: a member, else both (unassigned).
           CASE WHEN x.raw_assigned IN (r.user_a, r.user_b) THEN x.raw_assigned END AS assigned_to,
           x.due_date, x.version, x.block_id, x.sort_key,
           CASE WHEN x.block_type = 'expenses' THEN 'bill' ELSE 'todo' END AS kind,
           x.entry_id, x.entry_title, x.category_id, x.name, x.icon, x.color, x.seed_key,
           x.in_todos_category
    FROM cand x JOIN public.relationships r ON r.id = p_relationship_id
    ORDER BY x.due_date ASC NULLS LAST, x.entry_title, x.sort_key, x.id
    LIMIT c_cap + 1
  ), numbered AS (
    SELECT p.*, row_number() OVER (
             ORDER BY p.due_date ASC NULLS LAST, p.entry_title, p.sort_key, p.id) AS rn
    FROM page p
  )
  SELECT
    coalesce(jsonb_agg(jsonb_build_object(
      'id', n.id, 'kind', n.kind, 'text', n.text, 'assigned_to', n.assigned_to,
      'due_date', n.due_date, 'version', n.version, 'block_id', n.block_id,
      'entry_id', n.entry_id, 'entry_title', n.entry_title,
      'in_todos_category', n.in_todos_category,
      'category', jsonb_build_object('id', n.category_id, 'name', n.name, 'icon', n.icon,
                                     'color', n.color, 'seed_key', n.seed_key))
      ORDER BY n.rn) FILTER (WHERE n.rn <= c_cap), '[]'::jsonb),
    count(*)
  INTO v_todos, v_n
  FROM numbered n;

  SELECT jsonb_agg(jsonb_build_object('id', u.id, 'display_name', u.display_name) ORDER BY u.id)
  INTO v_members
  FROM public.relationships r JOIN public.users u ON u.id IN (r.user_a, r.user_b)
  WHERE r.id = p_relationship_id;

  RETURN jsonb_build_object(
    'members', coalesce(v_members, '[]'::jsonb),
    'todos', v_todos,
    'truncated', v_n > c_cap);
END;
$$;

COMMIT;
