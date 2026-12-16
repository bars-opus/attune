-- supabase/tests/planning_contacts_contracts.sql
-- Contacts phase 2 (docs/superpowers/specs/2026-12-11-contacts-design.md;
-- migration 20270110100900): the Contacts block. A 'contacts' block holds
-- a title only; each contact is an item saved through
-- save_planning_rich_item with {"contact": {...}}, checked by the one shared
-- rule (public.contact_card_ok) and stored trimmed. Its text is the name
-- and its notes the role, so search never reaches a number or an address.
-- Undo, copies (a duplicated plan) and Download my data carry the contact.
-- Phase 3 (migration 20270110101000): a Contact table column and a contact
-- on a checklist item, through the same rule; neither is ever searched.
-- One BEGIN ... ROLLBACK. attune_spec3a only.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.try(p_user uuid, p_sql text) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v_m text;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  EXECUTE p_sql;
  PERFORM pg_temp.no_user();
  RETURN '';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_m = MESSAGE_TEXT;
  PERFORM pg_temp.no_user();
  RETURN v_m;
END $$;
CREATE FUNCTION pg_temp.save(p_user uuid, p_id uuid, p_blk uuid, p_fields jsonb) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb; v_ver int;
BEGIN
  SELECT version INTO v_ver FROM public.planning_block_items WHERE id = p_id AND deleted_at IS NULL;
  PERFORM pg_temp.as_user(p_user);
  v := public.save_planning_rich_item(p_id, p_blk, v_ver, p_fields, NULL);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.refused(p_user uuid, p_blk uuid, p_fields jsonb) RETURNS text LANGUAGE sql AS $$
  SELECT (pg_temp.try(p_user, format('SELECT public.save_planning_rich_item(%L,%L,NULL,%L::jsonb,NULL)',
    gen_random_uuid(), p_blk, p_fields)) LIKE '%invalid_input%')::text $$;

DO $$
DECLARE v_rel uuid := pg_temp.couple('ct1'); v_a uuid; v_b uuid; v_e uuid; v_blk uuid := pg_temp.id('ct1 contacts');
        v_kofi uuid := pg_temp.id('ct1 kofi'); v_o jsonb; v_r jsonb; v_copy uuid := gen_random_uuid(); v_x jsonb;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'ct1 events'), 'ct1 plan');

  -- The block: a title only.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.add_planning_block(v_blk, v_e, 'contacts', '{"title":"Suppliers"}', NULL, NULL, NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('block type', (SELECT block_type FROM public.planning_blocks WHERE id = v_blk), 'contacts');
  PERFORM pg_temp.want('no other payload key', (pg_temp.try(v_a, format(
    'SELECT public.add_planning_block(%L,%L,%L,%L::jsonb,NULL,NULL,NULL)',
    gen_random_uuid(), v_e, 'contacts', '{"title":"x","people":[]}')) LIKE '%invalid_input%')::text, 'true');
  PERFORM pg_temp.want('no date', (pg_temp.try(v_a, format(
    'SELECT public.add_planning_block(%L,%L,%L,%L::jsonb,%L,NULL,NULL)',
    gen_random_uuid(), v_e, 'contacts', '{}', '2027-01-01')) LIKE '%invalid_input%')::text, 'true');

  -- A valid contact, stored trimmed; text = name, notes = role.
  v_o := pg_temp.save(v_a, v_kofi, v_blk, '{"contact":{"name":"  Kofi Mensah ","role":" Caterer ",
    "phones":["+233 24 123 4567 "],"emails":["kofi@example.com"]}}');
  PERFORM pg_temp.want('text is the name', v_o ->> 'text', 'Kofi Mensah');
  PERFORM pg_temp.want('notes is the role', v_o ->> 'notes', 'Caterer');
  PERFORM pg_temp.want('card trimmed', (v_o -> 'contact')::text,
    '{"name": "Kofi Mensah", "role": "Caterer", "emails": ["kofi@example.com"], "phones": ["+233 24 123 4567"]}');
  -- An edit replaces the card; no role clears the notes.
  v_o := pg_temp.save(v_b, v_kofi, v_blk, '{"contact":{"name":"Kofi M","phones":["024 123 4567"]}}');
  PERFORM pg_temp.want('edit name', v_o ->> 'text', 'Kofi M');
  PERFORM pg_temp.want('edit clears role', v_o ->> 'notes', NULL);
  PERFORM pg_temp.want('edit card', (v_o -> 'contact')::text, '{"name": "Kofi M", "phones": ["024 123 4567"]}');
  PERFORM pg_temp.want('partner edit versioned', v_o ->> 'version', '2');

  -- Refused: every shape contact_card_ok refuses, and anything else.
  PERFORM pg_temp.want('no contact', pg_temp.refused(v_a, v_blk, '{}'), 'true');
  PERFORM pg_temp.want('label instead', pg_temp.refused(v_a, v_blk, '{"label":"Kofi"}'), 'true');
  PERFORM pg_temp.want('extra field', pg_temp.refused(v_a, v_blk,
    '{"contact":{"name":"Kofi","phones":["0241234567"]},"note":"x"}'), 'true');
  PERFORM pg_temp.want('no phone or email', pg_temp.refused(v_a, v_blk, '{"contact":{"name":"Kofi"}}'), 'true');
  PERFORM pg_temp.want('4 phones', pg_temp.refused(v_a, v_blk,
    '{"contact":{"name":"Kofi","phones":["111","222","333","444"]}}'), 'true');
  PERFORM pg_temp.want('letters in a phone', pg_temp.refused(v_a, v_blk,
    '{"contact":{"name":"Kofi","phones":["12a3"]}}'), 'true');
  PERFORM pg_temp.want('bad email', pg_temp.refused(v_a, v_blk, '{"contact":{"name":"Kofi","emails":["kofi"]}}'), 'true');
  PERFORM pg_temp.want('extra card key', pg_temp.refused(v_a, v_blk,
    '{"contact":{"name":"Kofi","phones":["0241234567"],"note":"x"}}'), 'true');
  PERFORM pg_temp.want('long name', pg_temp.refused(v_a, v_blk,
    jsonb_build_object('contact', jsonb_build_object('name', repeat('x', 81), 'phones', '["0241234567"]'::jsonb))), 'true');
  PERFORM pg_temp.want('control char', pg_temp.refused(v_a, v_blk,
    jsonb_build_object('contact', jsonb_build_object('name', 'Ko' || chr(7), 'phones', '["0241234567"]'::jsonb))), 'true');
  PERFORM pg_temp.want('the CHECK holds for direct writes', (pg_temp.err(format(
    'UPDATE public.planning_block_items SET contact = %L::jsonb WHERE id = %L', '{"name":"x"}', v_kofi))
    LIKE '%planning_items_contact_ok%')::text, 'true');
  -- Another block's items never take a contact.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.add_planning_block(pg_temp.id('ct1 picks'), v_e, 'pick_list', '{"title":"Ideas","kind":"ideas"}', NULL, NULL, NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('pick list refuses a contact', pg_temp.refused(v_a, pg_temp.id('ct1 picks'),
    '{"label":"x","contact":{"name":"Kofi","phones":["0241234567"]}}'), 'true');

  -- Search: name and role find it; a number never does.
  PERFORM pg_temp.save(v_a, v_kofi, v_blk, '{"contact":{"name":"Kofi Mensah","role":"Caterer",
    "phones":["+233 24 123 4567"],"emails":["kofi@example.com"]}}');
  PERFORM pg_temp.as_user(v_b);
  v_r := public.search_planning_entries(v_rel, 'Mensah');
  PERFORM pg_temp.want('search by name', jsonb_array_length(v_r -> 'results')::text, '1');
  PERFORM pg_temp.want('excerpt is name and role', ((v_r -> 'results' -> 0 ->> 'excerpt') LIKE '%Kofi Mensah — Caterer%')::text, 'true');
  PERFORM pg_temp.want('search by role', jsonb_array_length(public.search_planning_entries(v_rel, 'caterer') -> 'results')::text, '1');
  PERFORM pg_temp.want('no search by number', jsonb_array_length(public.search_planning_entries(v_rel, '4567') -> 'results')::text, '0');
  PERFORM pg_temp.want('no search by email', jsonb_array_length(public.search_planning_entries(v_rel, 'example.com') -> 'results')::text, '0');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('no digits in the search text', (SELECT (text || coalesce(notes, '')) ~ '[0-9]'
    FROM public.planning_block_items WHERE id = v_kofi)::text, 'false');

  -- The block's read carries the card.
  PERFORM pg_temp.as_user(v_b);
  v_o := public.planning_v2_block_object(v_blk);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('block read', v_o -> 'items' -> 0 -> 'contact' ->> 'name', 'Kofi Mensah');

  -- Remove, then Undo.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.delete_planning_block_item(v_kofi);
  v_o := public.restore_planning_block_item(v_kofi);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('undo keeps the card', v_o -> 'contact' ->> 'role', 'Caterer');

  -- Reorder like a checklist.
  PERFORM pg_temp.save(v_a, pg_temp.id('ct1 esi'), v_blk, '{"contact":{"name":"Esi","emails":["esi@example.com"]}}');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.move_planning_block_item(pg_temp.id('ct1 esi'), NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('moved first', (SELECT text FROM public.planning_block_items WHERE block_id = v_blk
    AND deleted_at IS NULL ORDER BY sort_key, id LIMIT 1), 'Esi');

  -- A copy (Duplicate) keeps the contacts.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.duplicate_planning_entry(v_e, v_copy, 'ct1 copy');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('copied contacts', (SELECT string_agg(i.contact ->> 'name' || '/' || coalesce(i.notes, '-'), ',' ORDER BY i.sort_key)
    FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
    WHERE b.entry_id = v_copy AND b.block_type = 'contacts' AND i.deleted_at IS NULL), 'Esi/-,Kofi Mensah/Caterer');

  -- Download my data: the whole card.
  v_x := public.export_relationship(v_a, v_rel);
  PERFORM pg_temp.want('export has the card', (SELECT it -> 'contact' ->> 'phones' FROM
    jsonb_array_elements(v_x -> 'planning') e, jsonb_array_elements(e -> 'blocks') bl, jsonb_array_elements(bl -> 'items') it
    WHERE e ->> 'title' = 'ct1 plan' AND bl ->> 'type' = 'contacts' AND it ->> 'text' = 'Kofi Mensah'), '["+233 24 123 4567"]');
  PERFORM pg_temp.want('export: other items carry no contact key', (SELECT count(*) FROM
    jsonb_array_elements(v_x -> 'planning') e, jsonb_array_elements(e -> 'blocks') bl, jsonb_array_elements(bl -> 'items') it
    WHERE bl ->> 'type' <> 'contacts' AND it ? 'contact')::text, '0');
END $$;

-- Contacts phase 3 (20270110101000): a Contact table column and a contact
-- on a checklist item (a to-do). Its own couple, so phase 2's export check
-- ("no other item carries a contact key") stays exact.
DO $$
DECLARE v_rel uuid := pg_temp.couple('ct3'); v_a uuid; v_b uuid; v_e uuid; v_tbl uuid := pg_temp.id('ct3 table');
        v_row uuid := pg_temp.id('ct3 row'); v_list uuid := pg_temp.id('ct3 list'); v_todo uuid := pg_temp.id('ct3 todo');
        v_o jsonb; v_x jsonb; v_copy uuid := gen_random_uuid(); v_ver int;
        v_card jsonb := '{"name":" Ama Boateng ","role":" Florist ","phones":[" +233 20 765 4321"],"emails":["ama@flowers.example"]}';
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'ct3 events'), 'ct3 plan');

  -- Table: the column type is accepted; an unknown one still is not.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.add_planning_block(v_tbl, v_e, 'table', '{"title":"Suppliers","columns":[
    {"key":"c0","label":"What","type":"text"},{"key":"c1","label":"Who","type":"contact"}]}', NULL, NULL, NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('contact column saved', (SELECT payload -> 'columns' -> 1 ->> 'type' FROM public.planning_blocks WHERE id = v_tbl), 'contact');
  PERFORM pg_temp.want('unknown column type refused', (pg_temp.try(v_a, format(
    'SELECT public.add_planning_block(%L,%L,%L,%L::jsonb,NULL,NULL,NULL)', gen_random_uuid(), v_e, 'table',
    '{"columns":[{"key":"c0","label":"Who","type":"vcard"}]}')) LIKE '%invalid_input%')::text, 'true');

  -- A valid contact cell saves, trimmed; the other cells as sent.
  v_o := pg_temp.save(v_a, v_row, v_tbl, jsonb_build_object('cells', jsonb_build_object('c0', 'Flowers ', 'c1', v_card)));
  PERFORM pg_temp.want('cell trimmed', (v_o -> 'cells' -> 'c1')::text,
    '{"name": "Ama Boateng", "role": "Florist", "emails": ["ama@flowers.example"], "phones": ["+233 20 765 4321"]}');
  PERFORM pg_temp.want('text cell as sent', v_o -> 'cells' ->> 'c0', 'Flowers ');
  PERFORM pg_temp.want('a row has no text', v_o ->> 'text', NULL);
  -- Refused: not a card, a card the shared rule refuses, a contact in a text column.
  PERFORM pg_temp.want('string in a contact cell', pg_temp.refused(v_a, v_tbl, '{"cells":{"c1":"Ama"}}'), 'true');
  PERFORM pg_temp.want('cell with no phone or email', pg_temp.refused(v_a, v_tbl, '{"cells":{"c1":{"name":"Ama"}}}'), 'true');
  PERFORM pg_temp.want('cell with an extra key', pg_temp.refused(v_a, v_tbl,
    '{"cells":{"c1":{"name":"Ama","phones":["0201234567"],"note":"x"}}}'), 'true');
  PERFORM pg_temp.want('cell with letters in a phone', pg_temp.refused(v_a, v_tbl,
    '{"cells":{"c1":{"name":"Ama","phones":["12a3"]}}}'), 'true');
  PERFORM pg_temp.want('a card in a text column', pg_temp.refused(v_a, v_tbl,
    '{"cells":{"c0":{"name":"Ama","phones":["0201234567"]}}}'), 'true');
  -- The partner edits only the cell; null clears it.
  v_o := pg_temp.save(v_b, v_row, v_tbl, '{"cells":{"c1":{"name":"Ama B","phones":["020 765 4321"]}}}');
  PERFORM pg_temp.want('cell edit keeps the other cell', v_o -> 'cells' ->> 'c0', 'Flowers ');
  PERFORM pg_temp.want('cell edit', v_o -> 'cells' -> 'c1' ->> 'name', 'Ama B');
  v_o := pg_temp.save(v_b, v_row, v_tbl, '{"cells":{"c1":null}}');
  PERFORM pg_temp.want('cell cleared', jsonb_typeof(v_o -> 'cells' -> 'c1'), 'null');
  PERFORM pg_temp.save(v_a, v_row, v_tbl, jsonb_build_object('cells', jsonb_build_object('c1', v_card)));

  -- Search never reaches a cell's numbers or address (rows feed no search text).
  PERFORM pg_temp.as_user(v_b);
  PERFORM pg_temp.want('no search by a cell number', jsonb_array_length(public.search_planning_entries(v_rel, '7654') -> 'results')::text, '0');
  PERFORM pg_temp.want('no search by a cell address', jsonb_array_length(public.search_planning_entries(v_rel, 'flowers.example') -> 'results')::text, '0');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('no digits in any searched text', (SELECT count(*) FROM public.planning_block_items i
    WHERE i.relationship_id = v_rel AND (coalesce(i.text, '') || coalesce(i.notes, '')) ~ '[0-9]')::text, '0');
  PERFORM pg_temp.want('no digits in the block text', (SELECT count(*) FROM public.planning_blocks b
    WHERE b.relationship_id = v_rel AND coalesce(b.plain_text, '') ~ '[0-9]')::text, '0');

  -- A copied plan keeps the cell.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.duplicate_planning_entry(v_e, v_copy, 'ct3 copy');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('copy keeps the contact cell', (SELECT i.cells -> 'c1' ->> 'name'
    FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
    WHERE b.entry_id = v_copy AND b.block_type = 'table' AND i.deleted_at IS NULL), 'Ama Boateng');

  -- Item: a to-do on a checklist takes a contact through its details.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.add_planning_block(v_list, v_e, 'checklist', '{"title":"To do"}', NULL, NULL, NULL);
  PERFORM public.add_planning_block_item(v_todo, v_list, 'Order the flowers', NULL, v_a, current_date + 3, NULL);
  v_o := public.update_planning_block_item(v_todo, 1, 'Order the flowers', NULL, v_a, current_date + 3,
    jsonb_build_object('contact', v_card));
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('item contact trimmed', (v_o -> 'contact')::text,
    '{"name": "Ama Boateng", "role": "Florist", "emails": ["ama@flowers.example"], "phones": ["+233 20 765 4321"]}');
  PERFORM pg_temp.want('item text unchanged', v_o ->> 'text', 'Order the flowers');
  PERFORM pg_temp.want('item notes untouched', v_o ->> 'notes', NULL);
  -- Other details leave it alone.
  PERFORM pg_temp.as_user(v_b);
  v_o := public.update_planning_block_item(v_todo, 2, 'Order the flowers', NULL, v_a, current_date + 3, '{"notes":"Roses"}');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('other details keep it', v_o -> 'contact' ->> 'name', 'Ama Boateng');
  -- Refused: every shape the shared rule refuses.
  FOR v_x IN SELECT * FROM jsonb_array_elements('[
      {"name":"Ama"}, {"name":"Ama","phones":["111","222","333","444"]}, {"name":"Ama","emails":["ama"]},
      {"name":"Ama","phones":["0201234567"],"note":"x"}, "Ama", ["Ama"], {"name":"","phones":["0201234567"]}]'::jsonb) LOOP
    PERFORM pg_temp.want('item contact refused: ' || v_x::text, (pg_temp.try(v_a, format(
      'SELECT public.update_planning_block_item(%L,3,%L,NULL,%L,%L,%L::jsonb)', v_todo, 'Order the flowers', v_a,
      current_date + 3, jsonb_build_object('contact', v_x))) LIKE '%invalid_input%')::text, 'true');
  END LOOP;
  PERFORM pg_temp.want('refusals changed nothing', (SELECT version FROM public.planning_block_items WHERE id = v_todo)::text, '3');

  -- The To-dos list and the item read carry it.
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('to-dos list carries it', (SELECT t -> 'contact' ->> 'name'
    FROM jsonb_array_elements(public.list_planning_todos(v_rel) -> 'todos') t WHERE t ->> 'id' = v_todo::text), 'Ama Boateng');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('item read carries it', public.planning_v2_item_object(v_todo) -> 'contact' -> 'phones' ->> 0, '+233 20 765 4321');

  -- Remove + Undo, Duplicate and Download my data keep it.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.delete_planning_block_item(v_todo);
  v_o := public.restore_planning_block_item(v_todo);
  PERFORM public.duplicate_planning_entry(v_e, gen_random_uuid(), 'ct3 copy 2');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('undo keeps the item contact', v_o -> 'contact' ->> 'role', 'Florist');
  PERFORM pg_temp.want('copy keeps the item contact', (SELECT i.contact ->> 'name'
    FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
    JOIN public.planning_entries e ON e.id = b.entry_id
    WHERE e.title = 'ct3 copy 2' AND b.block_type = 'checklist' AND i.deleted_at IS NULL), 'Ama Boateng');
  v_x := public.export_relationship(v_a, v_rel);
  PERFORM pg_temp.want('export has the item contact', (SELECT it -> 'contact' ->> 'emails' FROM
    jsonb_array_elements(v_x -> 'planning') e, jsonb_array_elements(e -> 'blocks') bl, jsonb_array_elements(bl -> 'items') it
    WHERE e ->> 'title' = 'ct3 plan' AND bl ->> 'type' = 'checklist'), '["ama@flowers.example"]');

  -- Null takes it off.
  SELECT version INTO v_ver FROM public.planning_block_items WHERE id = v_todo;
  PERFORM pg_temp.as_user(v_a);
  v_o := public.update_planning_block_item(v_todo, v_ver, 'Order the flowers', NULL, v_a, current_date + 3, '{"contact":null}');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('null clears the item contact', jsonb_typeof(v_o -> 'contact'), 'null');

  -- Retyping the column clears its cells (no number stays behind).
  SELECT version INTO v_ver FROM public.planning_blocks WHERE id = v_tbl;
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.update_planning_block(v_tbl, v_ver, '{"title":"Suppliers","columns":[
    {"key":"c0","label":"What","type":"text"},{"key":"c1","label":"Who","type":"text"}]}', NULL, NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('retype clears the contact cells', (SELECT cells ? 'c1' FROM public.planning_block_items WHERE id = v_row)::text, 'false');
END $$;

-- Final review I-2 (fix round): Download my data carries a table row's
-- cells (all of them; it is the couple's own plan) and the table's columns,
-- so a contact kept in a Contact column is in data.json.
DO $$
DECLARE v_rel uuid := pg_temp.couple('ct4'); v_a uuid; v_e uuid; v_tbl uuid := pg_temp.id('ct4 table');
        v_x jsonb; v_bl jsonb;
BEGIN
  v_a := pg_temp.a(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'ct4 events'), 'ct4 plan');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.add_planning_block(v_tbl, v_e, 'table', '{"title":"Suppliers","columns":[
    {"key":"c0","label":"What","type":"text"},{"key":"c1","label":"Who","type":"contact"}]}', NULL, NULL, NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.save(v_a, pg_temp.id('ct4 row'), v_tbl, '{"cells":{"c0":"Flowers","c1":{"name":"Ama","phones":["+233 20 765 4321"]}}}');
  v_x := public.export_relationship(v_a, v_rel);
  SELECT bl INTO v_bl FROM jsonb_array_elements(v_x -> 'planning') e, jsonb_array_elements(e -> 'blocks') bl
    WHERE e ->> 'title' = 'ct4 plan' AND bl ->> 'type' = 'table';
  PERFORM pg_temp.want('export: table row has the contact cell', v_bl -> 'items' -> 0 -> 'cells' -> 'c1' -> 'phones' ->> 0, '+233 20 765 4321');
  PERFORM pg_temp.want('export: table row has its other cells', v_bl -> 'items' -> 0 -> 'cells' ->> 'c0', 'Flowers');
  PERFORM pg_temp.want('export: the table has its column labels', v_bl -> 'columns' -> 1 ->> 'label', 'Who');
  PERFORM pg_temp.want('export: no cells key on a cell-less item', (SELECT count(*) FROM
    jsonb_array_elements(v_x -> 'planning') e, jsonb_array_elements(e -> 'blocks') bl, jsonb_array_elements(bl -> 'items') it
    WHERE bl ->> 'type' <> 'table' AND it ? 'cells')::text, '0');
END $$;

-- Final review M-7 (fix round): at most 3 Contact columns in one table, so
-- a row of full cards stays inside the 4096-byte cells cap.
DO $$
DECLARE v_rel uuid := pg_temp.couple('ct5'); v_a uuid; v_e uuid;
BEGIN
  v_a := pg_temp.a(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'ct5 events'), 'ct5 plan');
  PERFORM pg_temp.want('3 contact columns accepted', pg_temp.try(v_a, format(
    'SELECT public.add_planning_block(%L,%L,%L,%L::jsonb,NULL,NULL,NULL)', gen_random_uuid(), v_e, 'table',
    '{"columns":[{"key":"c0","label":"A","type":"contact"},{"key":"c1","label":"B","type":"contact"},
      {"key":"c2","label":"C","type":"contact"}]}')), '');
  PERFORM pg_temp.want('4 contact columns refused', (pg_temp.try(v_a, format(
    'SELECT public.add_planning_block(%L,%L,%L,%L::jsonb,NULL,NULL,NULL)', gen_random_uuid(), v_e, 'table',
    '{"columns":[{"key":"c0","label":"A","type":"contact"},{"key":"c1","label":"B","type":"contact"},
      {"key":"c2","label":"C","type":"contact"},{"key":"c3","label":"D","type":"contact"}]}')) LIKE '%invalid_input%')::text, 'true');
END $$;

-- Final review I-1 + M-4 (fix round): a shared contact or plan never reaches
-- the AI message analysis (the trigger sets message_analysis_skipped; the
-- client's false does not survive), and a contact is never view-once.
DO $$
DECLARE v_rel uuid := pg_temp.couple('ct6'); v_a uuid; v_e uuid; v_c uuid := gen_random_uuid(); v_p uuid := gen_random_uuid();
        v_rows jsonb;
BEGIN
  v_a := pg_temp.a(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'ct6 events'), 'ct6 plan');
  INSERT INTO public.messages (id, relationship_id, sender_id, client_message_id, content, source,
                               media_type, contact_card, message_analysis_skipped, is_view_once)
  VALUES (v_c, v_rel, v_a, gen_random_uuid(), 'x', 'native', 'contact',
          '{"name":"Kofi Mensah","phones":["024 123 4567"]}', false, true);
  INSERT INTO public.messages (id, relationship_id, sender_id, client_message_id, content, source,
                               media_type, planning_entry_id, message_analysis_skipped)
  VALUES (v_p, v_rel, v_a, gen_random_uuid(), 'x', 'native', 'plan', v_e, false);
  PERFORM pg_temp.want('contact row set aside from AI', (SELECT message_analysis_skipped FROM public.messages WHERE id = v_c)::text, 'true');
  -- 20270110101200: a plan's text is the sender's caption ('x' here), so
  -- it is analysed like any text; the title lives in the card.
  PERFORM pg_temp.want('a captioned plan is analysed', (SELECT message_analysis_skipped FROM public.messages WHERE id = v_p)::text, 'false');
  PERFORM pg_temp.want('a contact is never view-once', (SELECT is_view_once FROM public.messages WHERE id = v_c)::text, 'false');
  -- The export hides a view-once row's card like its text, should one exist.
  UPDATE public.messages SET is_view_once = true WHERE id = v_c;
  SELECT p.rows INTO v_rows FROM public.export_chat_page(v_a, v_rel, NULL, NULL, 100) p;
  PERFORM pg_temp.want('export: no card on a view-once row', (SELECT count(*) FROM jsonb_array_elements(v_rows) r
    WHERE r ? 'contact' AND r -> 'contact' <> 'null'::jsonb)::text, '0');
END $$;

-- A caption on a shared plan (20270110101200): the caption is the text,
-- the title is the server's and lives in the card; no caption is a valid
-- row with NULL text, set aside from the AI; the caption edits, a contact
-- doesn't; the export carries the title as plan_title.
DO $$
DECLARE v_rel uuid := pg_temp.couple('ct7'); v_a uuid; v_e uuid; v_p uuid := gen_random_uuid(); v_q uuid := gen_random_uuid();
        v_c uuid := gen_random_uuid(); v_rows jsonb;
BEGIN
  v_a := pg_temp.a(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'ct7 trips'), 'ct7 Trip to Accra');
  INSERT INTO public.messages (id, relationship_id, sender_id, client_message_id, content, source, media_type, planning_entry_id)
  VALUES (v_p, v_rel, v_a, gen_random_uuid(), '  Shall we book this?  ', 'native', 'plan', v_e);
  INSERT INTO public.messages (id, relationship_id, sender_id, client_message_id, content, source, media_type, planning_entry_id,
                               plan_card)
  VALUES (v_q, v_rel, v_a, gen_random_uuid(), '   ', 'native', 'plan', v_e, '{"title":"Forged"}');
  PERFORM pg_temp.want('caption kept, trimmed', (SELECT content FROM public.messages WHERE id = v_p), 'Shall we book this?');
  PERFORM pg_temp.want('title in the card', (SELECT plan_card ->> 'title' FROM public.messages WHERE id = v_p), 'ct7 Trip to Accra');
  PERFORM pg_temp.want('no caption: NULL text', coalesce((SELECT content FROM public.messages WHERE id = v_q), '<null>'), '<null>');
  PERFORM pg_temp.want('the card is the server''s', (SELECT plan_card ->> 'title' FROM public.messages WHERE id = v_q), 'ct7 Trip to Accra');
  PERFORM pg_temp.want('no caption: set aside from AI', (SELECT message_analysis_skipped FROM public.messages WHERE id = v_q)::text, 'true');
  PERFORM pg_temp.want('caption edits', pg_temp.try(v_a, format('SELECT public.edit_message(%L, %L)', v_p, 'This weekend?')), '');
  PERFORM pg_temp.want('edited caption', (SELECT content FROM public.messages WHERE id = v_p), 'This weekend?');
  PERFORM pg_temp.want('the card is unchanged by an edit', (SELECT plan_card ->> 'title' FROM public.messages WHERE id = v_p), 'ct7 Trip to Accra');
  PERFORM pg_temp.want('no caption: nothing to edit', (pg_temp.try(v_a, format('SELECT public.edit_message(%L, %L)', v_q, 'Hi'))
    LIKE '%not_editable%')::text, 'true');
  INSERT INTO public.messages (id, relationship_id, sender_id, client_message_id, content, source, media_type, contact_card)
  VALUES (v_c, v_rel, v_a, gen_random_uuid(), 'x', 'native', 'contact', '{"name":"Kofi Mensah","phones":["024 123 4567"]}');
  PERFORM pg_temp.want('a contact still does not edit', (pg_temp.try(v_a, format('SELECT public.edit_message(%L, %L)', v_c, 'Ama'))
    LIKE '%not_editable%')::text, 'true');
  SELECT p.rows INTO v_rows FROM public.export_chat_page(v_a, v_rel, NULL, NULL, 100) p;
  PERFORM pg_temp.want('export: plan_title', (SELECT r ->> 'plan_title' FROM jsonb_array_elements(v_rows) r
    WHERE r ->> 'text' = 'This weekend?'), 'ct7 Trip to Accra');
END $$;

SELECT 'planning_contacts_contracts: all held' AS result;
ROLLBACK;
