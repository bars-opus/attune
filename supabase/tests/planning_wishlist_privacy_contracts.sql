-- supabase/tests/planning_wishlist_privacy_contracts.sql
-- Round 2 Task 6: no read anywhere tells the wisher about a claim, an idea
-- or a notice. Every Planning read Ama (the wisher) can make is captured,
-- Kofi claims / unclaims / claims, adds and edits an idea and gets a
-- notice, and every capture is byte-identical. A non-member reads nothing.
-- One BEGIN ... ROLLBACK. attune_spec3a only, after Round 2's migrations.
\set ON_ERROR_STOP on
BEGIN;
\ir support/planning_r1_fixtures.sql

CREATE TEMP TABLE caps (k text PRIMARY KEY, v text);

-- Every read, as p_user, into one text per read.
CREATE FUNCTION pg_temp.capture(p_user uuid, p_rel uuid, p_entry uuid, p_cat uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE r jsonb := '{}'; v text;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  r := r || jsonb_build_object('entry', public.get_planning_entry(p_entry)::text);
  r := r || jsonb_build_object('home', public.get_planning_home(p_rel)::text);
  SELECT coalesce(jsonb_agg(to_jsonb(x))::text, '') INTO v FROM public.list_planning_entries(p_cat, 'open', NULL, NULL, 50) x;
  r := r || jsonb_build_object('entries', v);
  SELECT coalesce(jsonb_agg(to_jsonb(x))::text, '') INTO v FROM public.list_planning_recent(p_rel, NULL, NULL, 50) x;
  r := r || jsonb_build_object('recent', v);
  SELECT coalesce(jsonb_agg(to_jsonb(x))::text, '') INTO v FROM public.get_planning_summary(p_rel, current_date) x;
  r := r || jsonb_build_object('summary', v);
  SELECT coalesce(jsonb_agg(to_jsonb(x))::text, '') INTO v FROM public.list_planning_todos(p_rel) x;
  r := r || jsonb_build_object('todos', v);
  SELECT coalesce(jsonb_agg(to_jsonb(x))::text, '') INTO v FROM public.list_planning_done_todos(p_rel) x;
  r := r || jsonb_build_object('done', v);
  SELECT coalesce(jsonb_agg(to_jsonb(x))::text, '') INTO v FROM public.list_planning_partner_ticks(p_rel) x;
  r := r || jsonb_build_object('ticks', v);
  SELECT coalesce(jsonb_agg(to_jsonb(x))::text, '') INTO v
    FROM public.list_planning_calendar_entries(p_rel, current_date - 20, current_date + 20) x;
  r := r || jsonb_build_object('calendar', v);
  PERFORM pg_temp.no_user();
  r := r || jsonb_build_object(
    'signal', coalesce((SELECT to_jsonb(s)::text FROM public.planning_change_signals s WHERE s.relationship_id = p_rel), ''),
    'events', (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = p_rel)::text,
    'pushes', (SELECT count(*) FROM public.scheduled_notifications)::text,
    'item_rows', (SELECT jsonb_agg(to_jsonb(i) ORDER BY i.id)::text FROM public.planning_block_items i WHERE i.relationship_id = p_rel),
    'entry_row', (SELECT to_jsonb(e)::text FROM public.planning_entries e WHERE e.id = p_entry));
  RETURN r;
END $$;

DO $$
DECLARE
  v_rel uuid := pg_temp.couple('pv'); v_out uuid := pg_temp.couple('pvo');
  v_a uuid; v_b uuid; v_cat uuid; v_e uuid; v_blk uuid; v_w uuid; v_bud uuid;
  v_before jsonb; v_after jsonb; k text; v jsonb; v_idea uuid := gen_random_uuid(); f text;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_cat := pg_temp.cat(v_rel, 'pv cat', 'wishlist');
  v_e := pg_temp.entry(v_rel, v_cat, 'pv plan');
  v_blk := pg_temp.block(v_rel, v_e, 'pv wl', 'wishlist');
  v_bud := pg_temp.block(v_rel, v_e, 'pv bud', 'budget', jsonb_build_object('source_block_id', v_blk));
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.save_planning_wish(pg_temp.id('pv w'), v_blk, NULL, '{"text":"Necklace","amount_minor":12000}', NULL);
  PERFORM public.save_planning_wish(pg_temp.id('pv w2'), v_blk, NULL, '{"text":"Scarf","amount_minor":3000}', NULL);
  PERFORM pg_temp.no_user();
  v_w := pg_temp.id('pv w');
  -- Settle first-read side effects (starters) before capturing.
  PERFORM pg_temp.capture(v_a, v_rel, v_e, v_cat);

  -- wisher_reads_identical_after_claim
  v_before := pg_temp.capture(v_a, v_rel, v_e, v_cat);
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.claim_planning_wish(v_w, true);
  PERFORM public.claim_planning_wish(v_w, false);
  PERFORM public.claim_planning_wish(v_w, true);
  PERFORM public.claim_planning_wish(pg_temp.id('pv w2'), true);
  PERFORM public.save_planning_wish_idea(v_idea, v_blk, NULL, '{"text":"SecretPerfume","amount_minor":4000,"notes":"SecretNote"}');
  PERFORM public.save_planning_wish_idea(v_idea, v_blk, 1, '{"notes":"SecretNote2"}');
  PERFORM pg_temp.no_user();
  INSERT INTO public.planning_wish_notices (relationship_id, block_id, user_id, wisher, wish_text)
  VALUES (v_rel, v_blk, v_b, v_a, 'SecretNotice');
  v_after := pg_temp.capture(v_a, v_rel, v_e, v_cat);
  FOR k IN SELECT jsonb_object_keys(v_before) LOOP
    PERFORM pg_temp.want('wisher read unchanged: ' || k, v_after ->> k, v_before ->> k);
  END LOOP;
  PERFORM pg_temp.want('no secret in any read', (v_after::text LIKE '%Secret%')::text, 'false');

  -- Kofi does see his own side.
  PERFORM pg_temp.as_user(v_b);
  v := public.get_planning_entry(v_e);
  PERFORM pg_temp.want('kofi sees his idea', (v::text LIKE '%SecretPerfume%')::text, 'true');
  PERFORM pg_temp.want('kofi sees his notice', (v::text LIKE '%SecretNotice%')::text, 'true');
  PERFORM pg_temp.no_user();

  -- Given: then (and only then) Ama sees it, as received, still with no claimer.
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.give_planning_wish(v_w);
  PERFORM pg_temp.as_user(v_a);
  v := public.get_planning_entry(v_e);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('ama sees received', (SELECT (it ->> 'wish_given_at') IS NOT NULL FROM jsonb_array_elements(v -> 'blocks') b,
     jsonb_array_elements(b -> 'items') it WHERE it ->> 'id' = v_w::text)::text, 'true');
  PERFORM pg_temp.want('still no claim field but claimed_by_me', (v::text ~ '"claim(er|ed_at|s)"')::text, 'false');
  PERFORM pg_temp.want('ama budget counts only her own (none)', (SELECT b -> 'computed' ->> 'spent_minor'
     FROM jsonb_array_elements(v -> 'blocks') b WHERE b ->> 'id' = v_bud::text), '0');

  -- A non-member reads nothing and writes nothing.
  PERFORM pg_temp.as_user(pg_temp.a(v_out));
  PERFORM pg_temp.want('outsider entry', pg_temp.err(format('SELECT public.get_planning_entry(%L)', v_e)), 'planning:not_found');
  PERFORM pg_temp.want('outsider claim', pg_temp.err(format('SELECT public.claim_planning_wish(%L, false)', pg_temp.id('pv w2'))), 'planning:not_found');
  PERFORM pg_temp.want('outsider give', pg_temp.err(format('SELECT public.give_planning_wish(%L)', pg_temp.id('pv w2'))), 'planning:not_found');
  PERFORM pg_temp.want('outsider idea edit', pg_temp.err(format('SELECT public.save_planning_wish_idea(%L, %L, 2, ''{"text":"x"}'')', v_idea, v_blk)), 'planning:not_found');
  PERFORM pg_temp.want('outsider idea delete', pg_temp.err(format('SELECT public.delete_planning_wish_idea(%L)', v_idea)), 'planning:not_found');
  PERFORM pg_temp.want('outsider preview', pg_temp.err(format('SELECT public.planning_wish_preview_target(%L)', v_w)), 'planning:not_found');
  PERFORM pg_temp.want('outsider delete', pg_temp.err(format('SELECT public.delete_planning_wish(%L)', pg_temp.id('pv w2'))), 'planning:not_found');
  PERFORM pg_temp.no_user();
  -- Signed out: nothing.
  PERFORM pg_temp.want('signed out entry', (pg_temp.err(format('SELECT public.get_planning_entry(%L)', v_e)) <> '')::text, 'true');
END $$;

-- Grants: anon executes no wish RPC; no role reads the secret tables.
DO $$
DECLARE f text; t text;
BEGIN
  FOR f IN SELECT p.oid::regprocedure::text FROM pg_proc p
           WHERE p.pronamespace = 'public'::regnamespace AND p.proname ~ 'wish' LOOP
    PERFORM pg_temp.want(f || ' not anon', has_function_privilege('anon', f, 'EXECUTE')::text, 'false');
  END LOOP;
  FOREACH t IN ARRAY ARRAY['planning_wish_claims', 'planning_wish_ideas', 'planning_wish_notices'] LOOP
    PERFORM pg_temp.want(t || ' authenticated', has_table_privilege('authenticated', 'public.' || t, 'SELECT')::text, 'false');
    PERFORM pg_temp.want(t || ' anon', has_table_privilege('anon', 'public.' || t, 'SELECT')::text, 'false');
  END LOOP;
END $$;
ROLLBACK;
