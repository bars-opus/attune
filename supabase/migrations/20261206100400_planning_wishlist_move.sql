-- Planning workspace Round 2, Task 5: the Wishlist starter v3, and existing
-- Wishlist tables moved into wishes "to sort"
-- (docs/superpowers/plans/2026-12-05-planning-workspace-round2.md, spec call 5).
--
-- Starter v3: a Wishlist block and a gift budget that follows it (Task 3's
-- trigger links it). Unedited templates re-seed on the next Planning open
-- (planning_v2_ensure_starters); edited ones are moved below.
-- planning_v2_move_wishlist_tables(): every live table with a text column
-- in a Wishlist-category plan or template becomes a Wishlist block IN PLACE
-- (same id, so a budget following it keeps following it). Each row becomes
-- a wish "Ours — to sort" (owner NULL): name = the first non-empty text
-- cell, price = the first money cell (the plan's currency), link = the first
-- other text cell that is a web address, Given when any yes/no cell was
-- ticked ("Got it"); every other typed cell goes into the notes as
-- "Label: value", so nothing typed is lost. A row with nothing typed is
-- deleted (soft; restorable for 30 days by the purge's rules). Re-runnable:
-- a moved block is no longer a table.
-- Grants in 20261206100410_planning_wishlist_move_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

UPDATE public.planning_starter_templates
   SET version = 3,
       blocks = '[{"type":"wishlist","payload":{"title":"Wishlist"}},{"type":"budget","payload":{"title":"Gift budget"}}]'::jsonb
 WHERE seed_key = 'wishlist';

CREATE OR REPLACE FUNCTION public.planning_v2_move_wishlist_tables()
RETURNS int LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_b      record;
  v_i      public.planning_block_items;
  v_col    jsonb;
  v_val    jsonb;
  v_s      text;
  v_name   text;
  v_price  bigint;
  v_url    text;
  v_given  boolean;
  v_notes  text[];
  v_any    boolean;
  v_moved  int := 0;
  v_digits int;
BEGIN
  FOR v_b IN
    SELECT b.*, e.currency AS plan_currency
    FROM public.planning_blocks b
    JOIN public.planning_entries e ON e.id = b.entry_id
    JOIN public.planning_categories c ON c.id = e.category_id
    WHERE (c.seed_key = 'wishlist' OR c.gallery_key = 'wishlist')
      AND b.block_type = 'table' AND b.deleted_at IS NULL
      AND EXISTS (SELECT 1 FROM jsonb_array_elements(b.payload -> 'columns') x WHERE x ->> 'type' = 'text')
    FOR UPDATE OF b
  LOOP
    v_digits := CASE WHEN v_b.plan_currency IN ('JPY','KRW','VND','UGX','RWF','XOF','XAF','CLP','ISK','PYG','GNF')
                     THEN 0 ELSE 2 END;
    FOR v_i IN SELECT * FROM public.planning_block_items WHERE block_id = v_b.id AND deleted_at IS NULL LOOP
      v_name := NULL; v_price := NULL; v_url := NULL; v_given := false; v_notes := '{}'; v_any := false;
      -- Name first: the first non-empty text cell.
      FOR v_col IN SELECT value FROM jsonb_array_elements(v_b.payload -> 'columns') LOOP
        v_val := coalesce(v_i.cells, '{}'::jsonb) -> (v_col ->> 'key');
        IF v_name IS NULL AND v_col ->> 'type' = 'text' AND jsonb_typeof(v_val) = 'string'
           AND btrim(v_val #>> '{}') <> '' THEN
          v_name := left(btrim(v_val #>> '{}'), 500);
          v_any := true;
          v_i.cells := v_i.cells - (v_col ->> 'key');
        END IF;
      END LOOP;
      FOR v_col IN SELECT value FROM jsonb_array_elements(v_b.payload -> 'columns') LOOP
        v_val := coalesce(v_i.cells, '{}'::jsonb) -> (v_col ->> 'key');
        CONTINUE WHEN v_val IS NULL OR jsonb_typeof(v_val) = 'null';
        IF v_col ->> 'type' = 'check' THEN
          IF v_val = 'true'::jsonb THEN v_given := true; v_any := true; END IF;
          CONTINUE;
        END IF;
        IF v_col ->> 'type' = 'money' AND jsonb_typeof(v_val) = 'number' THEN
          v_any := true;
          IF v_price IS NULL THEN v_price := (v_val #>> '{}')::numeric::bigint; CONTINUE; END IF;
          v_s := CASE WHEN v_digits = 0 THEN (v_val #>> '{}')::numeric::bigint::text
                      ELSE to_char((v_val #>> '{}')::numeric / 100, 'FM999999999990.00') END;
        ELSE
          v_s := btrim(v_val #>> '{}');
          CONTINUE WHEN v_s = '';
          v_any := true;
          IF v_col ->> 'type' = 'text' AND v_url IS NULL AND char_length(v_s) <= 2048
             AND v_s ~* '^https?://[^[:space:]]+$' THEN
            v_url := v_s; CONTINUE;
          END IF;
          IF v_col ->> 'type' = 'person' AND public.planning_v2_is_uuid(v_val) THEN
            v_s := public.planning_v2_first_name((v_val #>> '{}')::uuid);
          END IF;
        END IF;
        v_notes := v_notes || (btrim(coalesce(v_col ->> 'label', '')) || ': ' || v_s);
      END LOOP;
      IF NOT v_any THEN
        UPDATE public.planning_block_items SET deleted_at = now() WHERE id = v_i.id;
      ELSE
        UPDATE public.planning_block_items SET
          text = coalesce(v_name, 'Wish'),
          amount_minor = v_price,
          currency = CASE WHEN v_price IS NOT NULL THEN v_b.plan_currency ELSE currency END,
          url = v_url,
          notes = nullif(left(array_to_string(v_notes, E'\n'), 2000), ''),
          wish_given_at = CASE WHEN v_given THEN coalesce(v_i.updated_at, now()) END,
          wish_owner = NULL,
          cells = NULL,
          version = version + 1
        WHERE id = v_i.id;
      END IF;
    END LOOP;
    UPDATE public.planning_blocks
       SET block_type = 'wishlist',
           payload = jsonb_build_object('title', coalesce(nullif(btrim(payload ->> 'title'), ''), 'Wishlist')),
           plain_text = NULL,
           version = version + 1
     WHERE id = v_b.id;
    v_moved := v_moved + 1;
  END LOOP;
  RETURN v_moved;
END;
$$;

SELECT public.planning_v2_move_wishlist_tables();

-- A budget beside a moved Wishlist (and no Expenses) that followed nothing
-- now follows it, as Task 3 did for the Wishlists that existed then.
UPDATE public.planning_blocks bud
SET payload = bud.payload || jsonb_build_object('source_block_id', w.id), version = bud.version + 1
FROM public.planning_blocks w
WHERE bud.block_type = 'budget' AND bud.deleted_at IS NULL AND NOT (bud.payload ? 'source_block_id')
  AND w.entry_id = bud.entry_id AND w.block_type = 'wishlist' AND w.deleted_at IS NULL
  AND NOT EXISTS (SELECT 1 FROM public.planning_blocks x
                  WHERE x.entry_id = bud.entry_id AND x.block_type = 'expenses' AND x.deleted_at IS NULL)
  AND (SELECT count(*) FROM public.planning_blocks y
       WHERE y.entry_id = bud.entry_id AND y.block_type = 'wishlist' AND y.deleted_at IS NULL) = 1;

COMMIT;
