-- Planning workspace Round 2, Task 2: the wish RPCs
-- (docs/superpowers/plans/2026-12-05-planning-workspace-round2.md).
--
-- save_planning_wish: add one of your wishes (owner = caller) or edit one;
--   only the wisher edits a wish, either of you edits one still "to sort".
-- set_planning_wish_owner: "Move to my wishes / {partner}'s wishes", once,
--   only while the wish is to sort.
-- delete_planning_wish: the wisher deletes freely. A claimed, ungiven wish
--   moves into the claimer's private Ideas with a private notice; the
--   wisher's answer is the same either way (nothing reveals a claim).
-- claim_planning_wish / give_planning_wish: "I'll get this" on the partner's
--   wish, secret (planning_wish_claims; never touches the item row, the plan,
--   the activity feed or the change signal); Given sets wish_given_at, which
--   both see. Unclaim until Given.
-- save/delete_planning_wish_idea: "Ideas for {name}", read and written only
--   by its author. dismiss_planning_wish_notice: the claimer's own notice.
-- Every function that changes a wish row sets planning.wish_rpc for its
-- transaction (the Task 1 guard lets only these through).
-- Grants in 20261206100110_planning_wishes_rpc_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

-- The wishlist block an RPC acts on: locked, in a plan (not a template).
CREATE OR REPLACE FUNCTION public.planning_v2_lock_wishlist(p_block_id uuid)
RETURNS public.planning_blocks LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_block public.planning_blocks := public.planning_v2_lock_block(p_block_id);
BEGIN
  IF v_block.block_type <> 'wishlist' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"block_type"}');
  END IF;
  IF (SELECT is_template FROM public.planning_entries WHERE id = v_block.entry_id) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"template"}');
  END IF;
  RETURN v_block;
END;
$$;

-- Validates a wish's or idea's fields (keys within p_keys) and returns them
-- cleaned: text trimmed, empty notes as null.
CREATE OR REPLACE FUNCTION public.planning_v2_wish_fields(p_fields jsonb, p_keys text[])
RETURNS jsonb LANGUAGE plpgsql IMMUTABLE AS $$
DECLARE v jsonb := '{}'::jsonb; v_text text; v_notes text;
BEGIN
  IF p_fields IS NULL OR jsonb_typeof(p_fields) <> 'object' OR NOT public.planning_v2_keys_within(p_fields, p_keys) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"fields"}');
  END IF;
  IF p_fields ? 'text' THEN
    v_text := CASE WHEN jsonb_typeof(p_fields -> 'text') = 'string' THEN btrim(p_fields ->> 'text') END;
    IF v_text IS NULL OR char_length(v_text) NOT BETWEEN 1 AND 500 THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"text"}');
    END IF;
    v := v || jsonb_build_object('text', v_text);
  END IF;
  IF p_fields ? 'url' THEN
    IF jsonb_typeof(p_fields -> 'url') NOT IN ('null', 'string')
       OR (jsonb_typeof(p_fields -> 'url') = 'string'
           AND (char_length(p_fields ->> 'url') > 2048 OR (p_fields ->> 'url') !~* '^https?://[^[:space:]]+$')) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"url"}');
    END IF;
    v := v || jsonb_build_object('url', p_fields -> 'url');
  END IF;
  IF p_fields ? 'amount_minor' THEN
    IF jsonb_typeof(p_fields -> 'amount_minor') <> 'null'
       AND (NOT public.planning_v2_is_int(p_fields -> 'amount_minor')
            OR (p_fields ->> 'amount_minor')::numeric NOT BETWEEN 0 AND 100000000000) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"amount_minor"}');
    END IF;
    v := v || jsonb_build_object('amount_minor', p_fields -> 'amount_minor');
  END IF;
  IF p_fields ? 'notes' THEN
    IF jsonb_typeof(p_fields -> 'notes') NOT IN ('null', 'string') THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"notes"}');
    END IF;
    v_notes := nullif(btrim(p_fields ->> 'notes'), '');
    IF char_length(v_notes) > 2000 THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"notes"}'); END IF;
    v := v || jsonb_build_object('notes', v_notes);
  END IF;
  IF p_fields ? 'important' THEN
    IF jsonb_typeof(p_fields -> 'important') <> 'boolean' THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"important"}');
    END IF;
    v := v || jsonb_build_object('important', p_fields -> 'important');
  END IF;
  RETURN v;
END;
$$;

-- A live wish, its block locked; the caller may change it (the wisher, or
-- either of you while it is to sort).
CREATE OR REPLACE FUNCTION public.planning_v2_lock_wish(p_id uuid, p_edit boolean)
RETURNS public.planning_block_items LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_block_id uuid; v_row public.planning_block_items;
BEGIN
  SELECT block_id INTO v_block_id FROM public.planning_block_items WHERE id = p_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  PERFORM public.planning_v2_lock_wishlist(v_block_id);
  SELECT * INTO v_row FROM public.planning_block_items WHERE id = p_id FOR UPDATE;
  IF v_row.deleted_at IS NOT NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF p_edit AND v_row.wish_owner IS NOT NULL AND v_row.wish_owner <> auth.uid() THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"wish"}');
  END IF;
  RETURN v_row;
END;
$$;

CREATE OR REPLACE FUNCTION public.save_planning_wish(p_id uuid, p_block_id uuid, p_version int, p_fields jsonb, p_after_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_block public.planning_blocks := public.planning_v2_lock_wishlist(p_block_id);
  v_actor uuid := auth.uid();
  v_row   public.planning_block_items;
  v_f     jsonb;
  v_count int;
BEGIN
  v_f := public.planning_v2_wish_fields(p_fields, ARRAY['text','url','amount_minor','notes','important']);
  PERFORM set_config('planning.wish_rpc', 'on', true);
  SELECT * INTO v_row FROM public.planning_block_items WHERE id = p_id FOR UPDATE;
  IF p_version IS NULL THEN
    IF FOUND THEN
      IF v_row.block_id = p_block_id AND v_row.deleted_at IS NULL AND v_row.wish_owner = v_actor THEN
        RETURN public.planning_v2_item_object(p_id);       -- create retried
      END IF;
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"id"}');
    END IF;
    IF NOT v_f ? 'text' THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"text"}'); END IF;
    SELECT count(*) INTO v_count FROM public.planning_block_items WHERE block_id = p_block_id AND deleted_at IS NULL;
    IF v_count >= 500 THEN PERFORM public.planning_v2_fail('limit_reached', '{"limit":"items_per_block"}'); END IF;
    INSERT INTO public.planning_block_items (id, relationship_id, block_id, created_by, sort_key, created_at,
      text, url, amount_minor, currency, notes, important, wish_owner)
    VALUES (p_id, v_block.relationship_id, p_block_id, v_actor,
      public.planning_v2_key_after_item(p_block_id, p_after_id, p_id), clock_timestamp(),
      v_f ->> 'text', v_f ->> 'url', (v_f ->> 'amount_minor')::bigint,
      (SELECT currency FROM public.planning_entries WHERE id = v_block.entry_id),
      v_f ->> 'notes', coalesce((v_f ->> 'important')::boolean, false), v_actor)
    RETURNING * INTO v_row;
    IF char_length(v_row.sort_key) > 32 THEN PERFORM public.planning_v2_rebalance_items(p_block_id); END IF;
  ELSE
    IF NOT FOUND OR v_row.block_id <> p_block_id OR v_row.deleted_at IS NOT NULL THEN
      PERFORM public.planning_v2_fail('not_found');
    END IF;
    IF v_row.wish_owner IS NOT NULL AND v_row.wish_owner <> v_actor THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"wish"}');
    END IF;
    IF p_version <> v_row.version THEN
      PERFORM public.planning_v2_fail('stale_version', jsonb_build_object('current', public.planning_v2_item_object(p_id)));
    END IF;
    UPDATE public.planning_block_items SET
      text = CASE WHEN v_f ? 'text' THEN v_f ->> 'text' ELSE text END,
      url = CASE WHEN v_f ? 'url' THEN v_f ->> 'url' ELSE url END,
      -- A new address needs a new preview (the app asks for one).
      link_preview = CASE WHEN v_f ? 'url' AND (v_f ->> 'url') IS DISTINCT FROM url THEN NULL ELSE link_preview END,
      amount_minor = CASE WHEN v_f ? 'amount_minor' THEN (v_f ->> 'amount_minor')::bigint ELSE amount_minor END,
      currency = CASE WHEN v_f ? 'amount_minor' AND currency IS NULL
                      THEN (SELECT currency FROM public.planning_entries WHERE id = v_block.entry_id) ELSE currency END,
      notes = CASE WHEN v_f ? 'notes' THEN v_f ->> 'notes' ELSE notes END,
      important = CASE WHEN v_f ? 'important' THEN (v_f ->> 'important')::boolean ELSE important END,
      version = version + 1
    WHERE id = p_id;
  END IF;
  PERFORM public.planning_v2_touch_entry(v_block.entry_id, v_actor);
  PERFORM public.bump_planning_signal(v_block.relationship_id);
  RETURN public.planning_v2_item_object(p_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.set_planning_wish_owner(p_id uuid, p_version int, p_owner uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_row public.planning_block_items := public.planning_v2_lock_wish(p_id, true);
BEGIN
  IF v_row.wish_owner IS NOT NULL OR p_owner IS NULL
     OR NOT public.planning_v2_is_member(v_row.relationship_id, p_owner) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"owner"}');
  END IF;
  IF p_version <> v_row.version THEN
    PERFORM public.planning_v2_fail('stale_version', jsonb_build_object('current', public.planning_v2_item_object(p_id)));
  END IF;
  PERFORM set_config('planning.wish_rpc', 'on', true);
  UPDATE public.planning_block_items SET wish_owner = p_owner, version = version + 1 WHERE id = p_id;
  PERFORM public.planning_v2_touch_entry((SELECT entry_id FROM public.planning_blocks WHERE id = v_row.block_id), auth.uid());
  PERFORM public.bump_planning_signal(v_row.relationship_id);
  RETURN public.planning_v2_item_object(p_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.delete_planning_wish(p_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_row public.planning_block_items := public.planning_v2_lock_wish(p_id, true); v_claim public.planning_wish_claims;
BEGIN
  SELECT * INTO v_claim FROM public.planning_wish_claims WHERE item_id = p_id;
  IF FOUND AND v_row.wish_given_at IS NULL THEN
    -- The claimer keeps the thought: it moves to their private Ideas, and
    -- only they are told.
    INSERT INTO public.planning_wish_ideas (id, relationship_id, block_id, author, text, url, amount_minor, notes, from_wish)
    VALUES (gen_random_uuid(), v_row.relationship_id, v_row.block_id, v_claim.claimer,
            left(coalesce(nullif(btrim(v_row.text), ''), 'Wish'), 500), v_row.url, v_row.amount_minor, v_row.notes, true);
    INSERT INTO public.planning_wish_notices (relationship_id, block_id, user_id, wisher, wish_text)
    VALUES (v_row.relationship_id, v_row.block_id, v_claim.claimer, auth.uid(), coalesce(v_row.text, ''));
    DELETE FROM public.planning_wish_claims WHERE item_id = p_id;
  END IF;
  PERFORM set_config('planning.wish_rpc', 'on', true);
  UPDATE public.planning_block_items SET deleted_at = now() WHERE id = p_id;
  PERFORM public.planning_v2_touch_entry((SELECT entry_id FROM public.planning_blocks WHERE id = v_row.block_id), auth.uid());
  PERFORM public.bump_planning_signal(v_row.relationship_id);
  RETURN jsonb_build_object('deleted', true);
END;
$$;

-- Secret: no touch, no signal, no activity (the item row is not written).
CREATE OR REPLACE FUNCTION public.claim_planning_wish(p_id uuid, p_on boolean)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_row public.planning_block_items := public.planning_v2_lock_wish(p_id, false);
BEGIN
  IF v_row.wish_owner IS NULL OR v_row.wish_owner = auth.uid() OR v_row.wish_given_at IS NOT NULL THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"claim"}');
  END IF;
  IF p_on THEN
    INSERT INTO public.planning_wish_claims (item_id, claimer) VALUES (p_id, auth.uid()) ON CONFLICT (item_id) DO NOTHING;
  ELSE
    DELETE FROM public.planning_wish_claims WHERE item_id = p_id AND claimer = auth.uid();
  END IF;
  RETURN public.planning_v2_item_object(p_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.give_planning_wish(p_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_row public.planning_block_items := public.planning_v2_lock_wish(p_id, false);
BEGIN
  IF v_row.wish_given_at IS NOT NULL THEN RETURN public.planning_v2_item_object(p_id); END IF;
  IF NOT EXISTS (SELECT 1 FROM public.planning_wish_claims WHERE item_id = p_id AND claimer = auth.uid()) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"claim"}');
  END IF;
  PERFORM set_config('planning.wish_rpc', 'on', true);
  UPDATE public.planning_block_items SET wish_given_at = now(), version = version + 1 WHERE id = p_id;
  PERFORM public.bump_planning_signal(v_row.relationship_id);
  RETURN public.planning_v2_item_object(p_id);
END;
$$;

-- Private: no touch, no signal.
CREATE OR REPLACE FUNCTION public.save_planning_wish_idea(p_id uuid, p_block_id uuid, p_version int, p_fields jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_block public.planning_blocks := public.planning_v2_lock_wishlist(p_block_id);
  v_f     jsonb := public.planning_v2_wish_fields(p_fields, ARRAY['text','url','amount_minor','notes']);
  v_row   public.planning_wish_ideas;
BEGIN
  SELECT * INTO v_row FROM public.planning_wish_ideas WHERE id = p_id AND author = auth.uid() AND block_id = p_block_id FOR UPDATE;
  IF p_version IS NULL THEN
    IF FOUND THEN RETURN public.planning_v2_wish_idea_object(v_row); END IF;   -- create retried
    IF EXISTS (SELECT 1 FROM public.planning_wish_ideas WHERE id = p_id) THEN PERFORM public.planning_v2_fail('not_found'); END IF;
    IF NOT v_f ? 'text' THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"text"}'); END IF;
    IF (SELECT count(*) FROM public.planning_wish_ideas WHERE block_id = p_block_id AND author = auth.uid()) >= 200 THEN
      PERFORM public.planning_v2_fail('limit_reached', '{"limit":"ideas"}');
    END IF;
    INSERT INTO public.planning_wish_ideas (id, relationship_id, block_id, author, text, url, amount_minor, notes)
    VALUES (p_id, v_block.relationship_id, p_block_id, auth.uid(), v_f ->> 'text', v_f ->> 'url',
            (v_f ->> 'amount_minor')::bigint, v_f ->> 'notes')
    RETURNING * INTO v_row;
  ELSE
    IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
    IF p_version <> v_row.version THEN
      PERFORM public.planning_v2_fail('stale_version', jsonb_build_object('current', public.planning_v2_wish_idea_object(v_row)));
    END IF;
    UPDATE public.planning_wish_ideas SET
      text = CASE WHEN v_f ? 'text' THEN v_f ->> 'text' ELSE text END,
      url = CASE WHEN v_f ? 'url' THEN v_f ->> 'url' ELSE url END,
      amount_minor = CASE WHEN v_f ? 'amount_minor' THEN (v_f ->> 'amount_minor')::bigint ELSE amount_minor END,
      notes = CASE WHEN v_f ? 'notes' THEN v_f ->> 'notes' ELSE notes END,
      version = version + 1, updated_at = now()
    WHERE id = p_id
    RETURNING * INTO v_row;
  END IF;
  RETURN public.planning_v2_wish_idea_object(v_row);
END;
$$;

CREATE OR REPLACE FUNCTION public.delete_planning_wish_idea(p_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_block uuid;
BEGIN
  SELECT block_id INTO v_block FROM public.planning_wish_ideas WHERE id = p_id AND author = auth.uid();
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  PERFORM public.planning_v2_lock_block(v_block);
  DELETE FROM public.planning_wish_ideas WHERE id = p_id AND author = auth.uid();
  RETURN jsonb_build_object('deleted', true);
END;
$$;

CREATE OR REPLACE FUNCTION public.dismiss_planning_wish_notice(p_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_block uuid;
BEGIN
  SELECT block_id INTO v_block FROM public.planning_wish_notices WHERE id = p_id AND user_id = auth.uid();
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  PERFORM public.planning_v2_lock_block(v_block);
  DELETE FROM public.planning_wish_notices WHERE id = p_id AND user_id = auth.uid();
  RETURN jsonb_build_object('dismissed', true);
END;
$$;

COMMIT;
