-- Round 7 Task 3 (docs/superpowers/plans/2026-12-05-planning-workspace-round7.md):
-- each Date nights category gets one shared ideas bank: a plan with
-- purpose 'date_ideas' holding one Round 6 pick list of kind 'ideas'
-- (private likes; only matches show). get_planning_date_nights ensures it,
-- the way get_planning_home ensures the starters: it finds the live bank,
-- else revives the newest deleted one (ideas and hearts come back), else
-- creates it with 8 everyday ideas (owner ruling 2026-12-05) that name no
-- adder and record no activity. The Date nights starter (v3) drops its
-- "Ideas" link block: the bank replaces it.
-- Re-created from live definitions: planning_v2_entry_object,
-- planning_v2_entry_summary.
BEGIN;

ALTER TABLE public.planning_entries ADD COLUMN IF NOT EXISTS purpose text;
ALTER TABLE public.planning_entries DROP CONSTRAINT IF EXISTS planning_entries_purpose_check;
ALTER TABLE public.planning_entries ADD CONSTRAINT planning_entries_purpose_check
  CHECK (purpose IS NULL OR purpose = 'date_ideas');
ALTER TABLE public.planning_entries DROP CONSTRAINT IF EXISTS planning_purpose_not_template;
ALTER TABLE public.planning_entries ADD CONSTRAINT planning_purpose_not_template
  CHECK (purpose IS NULL OR NOT is_template);
CREATE UNIQUE INDEX IF NOT EXISTS planning_entries_one_date_bank ON public.planning_entries (category_id)
  WHERE purpose = 'date_ideas' AND deleted_at IS NULL;

CREATE OR REPLACE FUNCTION public.planning_v2_entry_object(p_entry_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT jsonb_build_object(
    'id', e.id, 'category_id', e.category_id, 'category_name', c.name,
    'category_seed_key', c.seed_key, 'is_template', e.is_template, 'title', e.title,
    'status', e.status, 'currency', e.currency, 'cover_path', e.cover_path,
    'pinned_at', e.pinned_at,
    'split', CASE WHEN e.split_enabled THEN jsonb_build_object(
               'settled_at', e.split_settled_at,
               'balances', public.planning_v2_split_balances(e.id))
             ELSE 'null'::jsonb END,
    -- Round 5: a reached goal, and whether the reader has seen it celebrated.
    'celebrated_at', e.celebrated_at,
    'celebration_seen', EXISTS (SELECT 1 FROM public.planning_goal_celebration_seen s
                                WHERE s.entry_id = e.id AND s.user_id = auth.uid()),
    'last_activity_at', e.last_activity_at, 'created_at', e.created_at, 'updated_at', e.updated_at,
    -- Round 7: 'date_ideas' marks a Date nights category's shared ideas bank.
    'purpose', e.purpose)
  FROM public.planning_entries e JOIN public.planning_categories c ON c.id = e.category_id
  WHERE e.id = p_entry_id;
$function$;

CREATE OR REPLACE FUNCTION public.planning_v2_entry_summary(p_entry_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT jsonb_build_object(
    'id', e.id, 'title', e.title, 'status', e.status, 'last_activity_at', e.last_activity_at,
    'pinned', e.pinned_at IS NOT NULL, 'purpose', e.purpose,
    'date_start', d.date_start, 'date_end', d.date_end,
    'checklist_done', coalesce(cl.done, 0), 'checklist_total', coalesce(cl.total, 0),
    -- New to the caller: their partner changed it after they last opened it.
    'has_new', coalesce(e.last_activity_by <> auth.uid()
                        AND e.last_activity_at > coalesce(sn.seen_at, '-infinity'::timestamptz), false))
  FROM public.planning_entries e
  LEFT JOIN public.planning_entry_seen sn ON sn.entry_id = e.id AND sn.user_id = auth.uid()
  LEFT JOIN LATERAL (
    SELECT b.date_start, b.date_end FROM public.planning_blocks b
    WHERE b.entry_id = e.id AND b.deleted_at IS NULL AND b.block_type = 'date' AND b.date_start IS NOT NULL
    ORDER BY b.sort_key, b.id LIMIT 1) d ON true
  LEFT JOIN LATERAL (
    SELECT count(*) FILTER (WHERE i.checked_at IS NOT NULL) AS done, count(*) AS total
    FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
    WHERE b.entry_id = e.id AND b.block_type = 'checklist' AND b.deleted_at IS NULL AND i.deleted_at IS NULL) cl ON true
  WHERE e.id = p_entry_id;
$function$;

CREATE OR REPLACE FUNCTION public.planning_v2_date_idea_seeds()
RETURNS text[] LANGUAGE sql IMMUTABLE SET search_path = public AS $$
  SELECT ARRAY['Picnic in the park', 'Cook something new together', 'Sunset walk', 'Movie night at home',
               'Try a new restaurant', 'Dance class', 'Stargazing', 'Game night'];
$$;

-- The category's bank (entry id). The caller has checked membership and
-- that the category is a live Date nights one.
CREATE OR REPLACE FUNCTION public.planning_v2_date_bank(p_category_id uuid)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_cat   public.planning_categories;
  v_id    uuid;
  v_old   uuid;
  v_blk   uuid := gen_random_uuid();
  v_cur   text;
  v_keys  text[];
  v_seeds text[] := public.planning_v2_date_idea_seeds();
  v_skip  text;
BEGIN
  PERFORM pg_advisory_xact_lock(hashtext('planning_date_bank'), hashtext(p_category_id::text));
  SELECT * INTO v_cat FROM public.planning_categories WHERE id = p_category_id;
  SELECT id INTO v_id FROM public.planning_entries
   WHERE category_id = p_category_id AND purpose = 'date_ideas' AND deleted_at IS NULL;
  IF FOUND THEN RETURN v_id; END IF;
  -- A deleted bank comes back with its ideas and hearts, never a second one.
  SELECT id INTO v_old FROM public.planning_entries
   WHERE category_id = p_category_id AND purpose = 'date_ideas' AND deleted_at IS NOT NULL
   ORDER BY deleted_at DESC, id LIMIT 1;
  IF v_old IS NOT NULL THEN
    BEGIN
      PERFORM public.restore_planning_entry(v_old);
      RETURN v_old;
    EXCEPTION WHEN OTHERS THEN
      -- Not restorable: it stops being the bank, and a new one is made.
      UPDATE public.planning_entries SET purpose = NULL WHERE id = v_old;
    END;
  END IF;
  -- The plan's money: the category's newest plan, else the couple's newest, else USD.
  SELECT currency INTO v_cur FROM public.planning_entries
   WHERE category_id = p_category_id AND NOT is_template AND deleted_at IS NULL
   ORDER BY created_at DESC, id LIMIT 1;
  IF v_cur IS NULL THEN
    SELECT currency INTO v_cur FROM public.planning_entries
     WHERE relationship_id = v_cat.relationship_id AND NOT is_template AND deleted_at IS NULL
     ORDER BY created_at DESC, id LIMIT 1;
  END IF;
  v_skip := current_setting('planning.skip_activity', true);
  PERFORM set_config('planning.skip_activity', 'on', true);
  v_id := gen_random_uuid();
  INSERT INTO public.planning_entries (id, relationship_id, category_id, created_by, title, currency, purpose,
                                       last_activity_at, last_activity_by)
  VALUES (v_id, v_cat.relationship_id, p_category_id, NULL, 'Ideas bank', coalesce(v_cur, 'USD'), 'date_ideas',
          clock_timestamp(), NULL);
  INSERT INTO public.planning_blocks (id, relationship_id, entry_id, created_by, block_type, sort_key, payload)
  VALUES (v_blk, v_cat.relationship_id, v_id, NULL, 'pick_list', 'V', '{"title":"Date ideas","kind":"ideas"}');
  v_keys := public.planning_even_keys(cardinality(v_seeds));
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text, created_by)
  SELECT gen_random_uuid(), v_cat.relationship_id, v_blk, v_keys[n], v_seeds[n], NULL
    FROM generate_series(1, cardinality(v_seeds)) n;
  PERFORM set_config('planning.skip_activity', coalesce(v_skip, ''), true);
  RETURN v_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.get_planning_date_nights(p_category_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_cat public.planning_categories; v_bank uuid; v_blk uuid;
BEGIN
  SELECT * INTO v_cat FROM public.planning_categories WHERE id = p_category_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  PERFORM public.planning_v2_actor(v_cat.relationship_id);
  IF v_cat.seed_key IS DISTINCT FROM 'date_nights' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"category"}');
  END IF;
  v_bank := public.planning_v2_date_bank(p_category_id);
  SELECT id INTO v_blk FROM public.planning_blocks
   WHERE entry_id = v_bank AND block_type = 'pick_list' AND deleted_at IS NULL
   ORDER BY sort_key, id LIMIT 1;
  RETURN jsonb_build_object(
    'ideas_entry_id', v_bank,
    'ideas_block_id', v_blk,
    -- Matches only: both people's current hearts (Round 6's like state).
    'has_matches', coalesce((
      SELECT bool_or((public.planning_v2_like_state(i.id) ->> 'matched')::boolean)
        FROM public.planning_block_items i WHERE i.block_id = v_blk AND i.deleted_at IS NULL), false));
END;
$$;

-- Date nights starter v3: the "Ideas" link block goes (the bank replaces it).
UPDATE public.planning_starter_templates t
   SET version = t.version + 1,
       blocks = (SELECT jsonb_agg(b ORDER BY o) FROM jsonb_array_elements(t.blocks) WITH ORDINALITY x(b, o)
                  WHERE NOT (b ->> 'type' = 'link' AND b -> 'payload' ->> 'label' = 'Ideas'))
 WHERE t.seed_key = 'date_nights'
   AND EXISTS (SELECT 1 FROM jsonb_array_elements(t.blocks) b
               WHERE b ->> 'type' = 'link' AND b -> 'payload' ->> 'label' = 'Ideas');

COMMIT;
