-- Personal journal: never lose writing (plan docs/superpowers/plans/2026-12-05-journal-offline-search.md, Task 1).
--
-- * Entry creation is safe to repeat with ids made on the phone (an entry
--   written offline is created once, whenever its queue drains).
-- * A save recognises its own text that already landed (a lost response is
--   not a conflict).
-- * The title gets a version, like text blocks (save_journal_title), and an
--   auto-title never replaces a title set elsewhere (p_if_untitled).
-- * split_journal_block: one atomic call splits a text block (insert at the
--   cursor; long text continued in a new block).
-- * The 'journal_offline_search' flag, seeded on.
-- Every function below was re-created from its live definition
-- (pg_get_functiondef on attune_spec3a, 2026-12-05).
-- Rollback (flag): UPDATE public.feature_flags SET enabled = false WHERE key = 'journal_offline_search';

ALTER TABLE public.reflection_journal_entries
  ADD COLUMN IF NOT EXISTS title_version integer NOT NULL DEFAULT 1;

DROP FUNCTION IF EXISTS public.create_journal_entry_v2(text);

CREATE OR REPLACE FUNCTION public.create_journal_entry_v2(
  p_prompt_used text DEFAULT NULL,
  p_entry_id uuid DEFAULT NULL,
  p_block_id uuid DEFAULT NULL,
  p_created_at timestamptz DEFAULT NULL)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE v_uid uuid := auth.uid(); v_id uuid; v_at timestamptz;
BEGIN
  IF v_uid IS NULL THEN PERFORM public.journal_fail('unauthenticated'); END IF;
  IF p_entry_id IS NOT NULL THEN
    -- A replay of a create that already landed hands back the entry.
    IF EXISTS (SELECT 1 FROM public.reflection_journal_entries
                WHERE id = p_entry_id AND user_id = v_uid AND deleted_at IS NULL) THEN
      RETURN public.get_journal_entry(p_entry_id);
    END IF;
    -- Anyone else's id, or an entry deleted since: never (re)created.
    IF EXISTS (SELECT 1 FROM public.reflection_journal_entries WHERE id = p_entry_id) THEN
      PERFORM public.journal_fail('not_found');
    END IF;
  END IF;
  IF p_block_id IS NOT NULL AND EXISTS (SELECT 1 FROM public.reflection_journal_blocks WHERE id = p_block_id) THEN
    PERFORM public.journal_fail('invalid_input');
  END IF;
  -- Written offline: dated when it was written (never in the future, at
  -- most 30 days back).
  v_at := least(now(), greatest(coalesce(p_created_at, now()), now() - interval '30 days'));
  INSERT INTO public.reflection_journal_entries (id, user_id, content, prompt_used, created_at, updated_at)
  VALUES (coalesce(p_entry_id, gen_random_uuid()), v_uid, '', nullif(btrim(p_prompt_used), ''), v_at, v_at)
  RETURNING id INTO v_id;
  INSERT INTO public.reflection_journal_blocks (id, entry_id, user_id, position, kind, payload, plain_text)
  VALUES (coalesce(p_block_id, gen_random_uuid()), v_id, v_uid, 0, 'text', '{"delta":[{"insert":"\n"}]}'::jsonb, '');
  RETURN public.get_journal_entry(v_id);
END $function$;

CREATE OR REPLACE FUNCTION public.save_journal_text(p_block_id uuid, p_version integer, p_delta jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE v_uid uuid := auth.uid(); b public.reflection_journal_blocks; e public.reflection_journal_entries; c record;
BEGIN
  IF v_uid IS NULL THEN PERFORM public.journal_fail('unauthenticated'); END IF;
  SELECT * INTO b FROM public.reflection_journal_blocks
   WHERE id = p_block_id AND user_id = v_uid AND kind = 'text';
  IF NOT FOUND THEN PERFORM public.journal_fail('not_found'); END IF;
  e := public.journal_lock_entry(b.entry_id);
  SELECT * INTO b FROM public.reflection_journal_blocks WHERE id = p_block_id FOR UPDATE;
  c := public.journal_clean_payload(e, 'text', jsonb_build_object('delta', p_delta));
  IF b.version <> p_version THEN
    -- The same words already stored (a save whose answer was lost, sent
    -- again): saved, not a conflict.
    IF b.payload = c.payload THEN
      RETURN jsonb_build_object('status', 'saved', 'block', to_jsonb(b) - 'user_id');
    END IF;
    RETURN jsonb_build_object('status', 'conflict', 'block', to_jsonb(b) - 'user_id');
  END IF;
  UPDATE public.reflection_journal_blocks
     SET payload = c.payload, plain_text = c.plain_text, version = version + 1
   WHERE id = b.id RETURNING * INTO b;
  PERFORM public.journal_refresh_content(e.id);
  RETURN jsonb_build_object('status', 'saved', 'block', to_jsonb(b) - 'user_id');
END $function$;

CREATE OR REPLACE FUNCTION public.rename_journal_entry(p_entry_id uuid, p_title text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE v_title text := nullif(btrim(p_title), ''); e public.reflection_journal_entries;
BEGIN
  e := public.journal_lock_entry(p_entry_id);
  IF char_length(v_title) > 120 THEN PERFORM public.journal_fail('too_long'); END IF;
  UPDATE public.reflection_journal_entries
     SET title = v_title,
         title_version = CASE WHEN title IS DISTINCT FROM v_title THEN title_version + 1 ELSE title_version END
   WHERE id = e.id RETURNING * INTO e;
  RETURN to_jsonb(e) - 'deleted_at';
END $function$;

-- The title, version-checked like a text block.
CREATE OR REPLACE FUNCTION public.save_journal_title(
  p_entry_id uuid, p_version integer, p_title text, p_if_untitled boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE v_title text := nullif(btrim(p_title), ''); e public.reflection_journal_entries;
BEGIN
  e := public.journal_lock_entry(p_entry_id);
  IF char_length(v_title) > 120 THEN PERFORM public.journal_fail('too_long'); END IF;
  -- An auto-title (from the first line) never replaces a title set elsewhere.
  IF coalesce(p_if_untitled, false) AND e.title IS NOT NULL THEN
    RETURN jsonb_build_object('status', 'kept', 'entry', to_jsonb(e) - 'deleted_at');
  END IF;
  IF e.title IS NOT DISTINCT FROM v_title THEN
    RETURN jsonb_build_object('status', 'saved', 'entry', to_jsonb(e) - 'deleted_at');
  END IF;
  IF e.title_version <> p_version AND NOT coalesce(p_if_untitled, false) THEN
    RETURN jsonb_build_object('status', 'conflict', 'entry', to_jsonb(e) - 'deleted_at');
  END IF;
  UPDATE public.reflection_journal_entries SET title = v_title, title_version = title_version + 1
   WHERE id = e.id RETURNING * INTO e;
  RETURN jsonb_build_object('status', 'saved', 'entry', to_jsonb(e) - 'deleted_at');
END $function$;

-- One step: the text block keeps p_before, then an optional middle block,
-- then p_after as a new text block. Safe to repeat (p_after_id).
CREATE OR REPLACE FUNCTION public.split_journal_block(
  p_block_id uuid, p_version integer, p_before jsonb, p_after jsonb, p_after_id uuid,
  p_mid_kind text DEFAULT NULL, p_mid_payload jsonb DEFAULT NULL, p_mid_id uuid DEFAULT NULL)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE
  v_uid uuid := auth.uid();
  b public.reflection_journal_blocks;
  e public.reflection_journal_entries;
  c record; m record; t record;
  v_new int := CASE WHEN p_mid_kind IS NULL THEN 1 ELSE 2 END;
BEGIN
  IF v_uid IS NULL THEN PERFORM public.journal_fail('unauthenticated'); END IF;
  IF p_after_id IS NULL OR p_after_id = p_mid_id THEN PERFORM public.journal_fail('invalid_input'); END IF;
  SELECT * INTO b FROM public.reflection_journal_blocks
   WHERE id = p_block_id AND user_id = v_uid AND kind = 'text';
  IF NOT FOUND THEN PERFORM public.journal_fail('not_found'); END IF;
  e := public.journal_lock_entry(b.entry_id);
  SELECT * INTO b FROM public.reflection_journal_blocks WHERE id = p_block_id FOR UPDATE;
  -- Already landed (an answer lost on the way back): the entry as it is.
  IF EXISTS (SELECT 1 FROM public.reflection_journal_blocks WHERE id = p_after_id AND entry_id = e.id) THEN
    RETURN jsonb_build_object('status', 'saved', 'detail', public.get_journal_entry(e.id));
  END IF;
  IF EXISTS (SELECT 1 FROM public.reflection_journal_blocks WHERE id IN (p_after_id, p_mid_id)) THEN
    PERFORM public.journal_fail('invalid_input');
  END IF;
  IF b.version <> p_version THEN
    RETURN jsonb_build_object('status', 'conflict', 'block', to_jsonb(b) - 'user_id');
  END IF;
  IF (SELECT count(*) FROM public.reflection_journal_blocks WHERE entry_id = e.id) + v_new > 50 THEN
    PERFORM public.journal_fail('limit');
  END IF;
  IF p_mid_kind = 'photo' AND (SELECT count(*) FROM public.reflection_journal_blocks
                                WHERE entry_id = e.id AND kind = 'photo') >= 10 THEN
    PERFORM public.journal_fail('limit');
  END IF;
  c := public.journal_clean_payload(e, 'text', jsonb_build_object('delta', p_before));
  t := public.journal_clean_payload(e, 'text', jsonb_build_object('delta', p_after));
  IF p_mid_kind IS NOT NULL THEN
    IF p_mid_id IS NULL THEN PERFORM public.journal_fail('invalid_input'); END IF;
    m := public.journal_clean_payload(e, p_mid_kind, p_mid_payload);
  END IF;
  UPDATE public.reflection_journal_blocks SET position = position + v_new
   WHERE entry_id = e.id AND position > b.position;
  UPDATE public.reflection_journal_blocks
     SET payload = c.payload, plain_text = c.plain_text, version = version + 1
   WHERE id = b.id;
  IF p_mid_kind IS NOT NULL THEN
    INSERT INTO public.reflection_journal_blocks (id, entry_id, user_id, position, kind, payload, plain_text)
    VALUES (p_mid_id, e.id, e.user_id, b.position + 1, p_mid_kind, m.payload, m.plain_text);
  END IF;
  INSERT INTO public.reflection_journal_blocks (id, entry_id, user_id, position, kind, payload, plain_text)
  VALUES (p_after_id, e.id, e.user_id, b.position + v_new, 'text', t.payload, t.plain_text);
  PERFORM public.journal_refresh_content(e.id);
  RETURN jsonb_build_object('status', 'saved', 'detail', public.get_journal_entry(e.id));
END $function$;

BEGIN;
INSERT INTO public.feature_flags (key, enabled) VALUES ('journal_offline_search', true)
  ON CONFLICT (key) DO UPDATE SET enabled = true;
COMMIT;
