-- supabase/tests/app_feedback_contracts.sql
-- Settings -> Send feedback (owner 2026-12-01): sent through the RPC only,
-- 10 a person a day, read by the service role only, only the fixed survey
-- choices, gone with the account. One BEGIN ... ROLLBACK.
-- Run only on attune_spec3a (or a clone of it), after the app_feedback and
-- feedback_screenshots migrations (the RPC has six arguments since then):
--   psql -X -q -v ON_ERROR_STOP=1 -d <db> -f supabase/tests/app_feedback_contracts.sql
BEGIN;

CREATE FUNCTION pg_temp.id(p_n text) RETURNS uuid LANGUAGE sql AS $$
  SELECT ('5fb00000-0000-0000-0000-0000000000' || p_n)::uuid;
$$;

INSERT INTO auth.users (id, phone, phone_confirmed_at)
VALUES (pg_temp.id('01'), '15558499901', now()), (pg_temp.id('02'), '15558499902', now());

-- [p_user]'s feedback: NULL, or the refusal.
CREATE FUNCTION pg_temp.send(
  p_user uuid, p_kind text, p_details text DEFAULT NULL, p_answers jsonb DEFAULT NULL,
  p_version text DEFAULT '2.0.0', p_platform text DEFAULT 'ios') RETURNS text LANGUAGE plpgsql AS $$
DECLARE
  v text;
BEGIN
  PERFORM set_config('request.jwt.claims', json_build_object('sub', p_user, 'role', 'authenticated')::text, true);
  PERFORM set_config('request.jwt.claim.sub', coalesce(p_user::text, ''), true);
  EXECUTE 'SET LOCAL ROLE authenticated';
  BEGIN
    PERFORM public.send_app_feedback(p_kind, p_details, p_answers, p_version, p_platform);
  EXCEPTION WHEN OTHERS THEN
    v := SQLERRM;
  END;
  RESET ROLE;
  RETURN v;
END $$;

CREATE FUNCTION pg_temp.want(p_what text, p_got text, p_want text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  IF p_got IS DISTINCT FROM p_want THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: % (got %, want %)', p_what, p_got, p_want;
  END IF;
END $$;

DO $$
DECLARE
  a constant uuid := pg_temp.id('01');
  b constant uuid := pg_temp.id('02');
  ok constant jsonb := '{"working":"well","without_it":"very","uses_most":"chat","likes_least":"map","least_why":["confusing","not_needed"],"improve":["chat","games"],"improve_how":"Quieter","add_feature":"A widget","recommend":10,"anything_else":"Thanks"}';
  i integer;
BEGIN
  PERFORM pg_temp.want('signed out', pg_temp.send(NULL, 'suggestion', 'x'), 'feedback:not_signed_in');
  PERFORM pg_temp.want('a suggestion', pg_temp.send(a, 'suggestion', E'  \n More quiet \n '), NULL);
  PERFORM pg_temp.want('trimmed', (SELECT details FROM public.app_feedback WHERE user_id = a), 'More quiet');
  PERFORM pg_temp.want('a problem', pg_temp.send(a, 'problem', 'It froze'), NULL);
  PERFORM pg_temp.want('a survey', pg_temp.send(a, 'survey', NULL, ok), NULL);
  PERFORM pg_temp.want('one answer is enough', pg_temp.send(a, 'survey', NULL, '{"recommend":0}'), NULL);
  PERFORM pg_temp.want('exactly 2000', pg_temp.send(a, 'problem', repeat('a', 2000)), NULL);
  PERFORM pg_temp.want('2001', pg_temp.send(a, 'problem', repeat('a', 2001)), 'feedback:invalid');
  PERFORM pg_temp.want('blank', pg_temp.send(a, 'suggestion', E' \n\t '), 'feedback:invalid');
  PERFORM pg_temp.want('no words', pg_temp.send(a, 'suggestion'), 'feedback:invalid');
  PERFORM pg_temp.want('unknown kind', pg_temp.send(a, 'praise', 'x'), 'feedback:invalid');
  PERFORM pg_temp.want('no kind', pg_temp.send(a, NULL, 'x'), 'feedback:invalid');
  PERFORM pg_temp.want('answers on a suggestion', pg_temp.send(a, 'suggestion', 'x', ok), 'feedback:invalid');
  PERFORM pg_temp.want('survey without answers', pg_temp.send(a, 'survey', 'x'), 'feedback:invalid');
  PERFORM pg_temp.want('survey with details', pg_temp.send(a, 'survey', 'x', ok), 'feedback:invalid');
  PERFORM pg_temp.want('an empty survey', pg_temp.send(a, 'survey', NULL, '{}'), 'feedback:invalid');
  PERFORM pg_temp.want('survey: an extra key', pg_temp.send(a, 'survey', NULL, ok || '{"partner":"x"}'), 'feedback:invalid');
  PERFORM pg_temp.want('survey: another choice', pg_temp.send(a, 'survey', NULL, ok || '{"uses_most":"secret"}'), 'feedback:invalid');
  PERFORM pg_temp.want('survey: a null answer', pg_temp.send(a, 'survey', NULL, ok || '{"uses_most":null}'), 'feedback:invalid');
  PERFORM pg_temp.want('survey: a list where one is asked', pg_temp.send(a, 'survey', NULL, ok || '{"uses_most":["chat"]}'), 'feedback:invalid');
  PERFORM pg_temp.want('survey: none as used most', pg_temp.send(a, 'survey', NULL, ok || '{"uses_most":"none"}'), 'feedback:invalid');
  PERFORM pg_temp.want('survey: one where a list is asked', pg_temp.send(a, 'survey', NULL, ok || '{"improve":"chat"}'), 'feedback:invalid');
  PERFORM pg_temp.want('survey: four to improve', pg_temp.send(a, 'survey', NULL, ok || '{"improve":["chat","games","map","pulse"]}'), 'feedback:invalid');
  PERFORM pg_temp.want('survey: the same twice', pg_temp.send(a, 'survey', NULL, ok || '{"improve":["chat","chat"]}'), 'feedback:invalid');
  PERFORM pg_temp.want('survey: an empty list', pg_temp.send(a, 'survey', NULL, ok || '{"improve":[]}'), 'feedback:invalid');
  PERFORM pg_temp.want('survey: a number in a list', pg_temp.send(a, 'survey', NULL, ok || '{"improve":[1]}'), 'feedback:invalid');
  PERFORM pg_temp.want('survey: eleven', pg_temp.send(a, 'survey', NULL, ok || '{"recommend":11}'), 'feedback:invalid');
  PERFORM pg_temp.want('survey: minus one', pg_temp.send(a, 'survey', NULL, ok || '{"recommend":-1}'), 'feedback:invalid');
  PERFORM pg_temp.want('survey: a half', pg_temp.send(a, 'survey', NULL, ok || '{"recommend":7.5}'), 'feedback:invalid');
  PERFORM pg_temp.want('survey: a number as text', pg_temp.send(a, 'survey', NULL, ok || '{"recommend":"7"}'), 'feedback:invalid');
  PERFORM pg_temp.want('survey: blank words', pg_temp.send(a, 'survey', NULL, ok || '{"add_feature":"  "}'), 'feedback:invalid');
  PERFORM pg_temp.want('survey: words as a number', pg_temp.send(a, 'survey', NULL, ok || '{"add_feature":5}'), 'feedback:invalid');
  PERFORM pg_temp.want('survey: words as an object', pg_temp.send(a, 'survey', NULL, ok || '{"anything_else":{"a":1}}'), 'feedback:invalid');
  PERFORM pg_temp.want('survey: 501 characters', pg_temp.send(a, 'survey', NULL, jsonb_build_object('add_feature', repeat('a', 501))), 'feedback:invalid');
  PERFORM pg_temp.want('survey: none liked least', pg_temp.send(b, 'survey', NULL, '{"likes_least":"none","recommend":7}'), NULL);
  PERFORM pg_temp.want('survey: 500 characters', pg_temp.send(b, 'survey', NULL, jsonb_build_object('add_feature', repeat('a', 500))), NULL);
  PERFORM pg_temp.want('answers not an object', pg_temp.send(a, 'survey', NULL, '[]'), 'feedback:invalid');
  PERFORM pg_temp.want('a long version', pg_temp.send(a, 'problem', 'x', NULL, repeat('1', 21)), 'feedback:invalid');
  PERFORM pg_temp.want('an unknown platform', pg_temp.send(a, 'problem', 'x', NULL, '2.0.0', 'web'), 'feedback:invalid');
  PERFORM pg_temp.want('nothing refused was kept', (SELECT count(*)::text FROM public.app_feedback WHERE user_id = a), '5');
  FOR i IN 6..10 LOOP
    PERFORM pg_temp.want('up to ten', pg_temp.send(a, 'problem', 'x' || i), NULL);
  END LOOP;
  PERFORM pg_temp.want('the eleventh', pg_temp.send(a, 'problem', 'x11'), 'feedback:limit');
  PERFORM pg_temp.want('another person', pg_temp.send(b, 'problem', 'x'), NULL);
  UPDATE public.app_feedback SET created_at = now() - interval '25 hours' WHERE user_id = a;
  PERFORM pg_temp.want('the next day', pg_temp.send(a, 'problem', 'again'), NULL);

  IF NOT (SELECT relrowsecurity FROM pg_class WHERE oid = 'public.app_feedback'::regclass)
     OR has_table_privilege('authenticated', 'public.app_feedback', 'SELECT')
     OR has_table_privilege('authenticated', 'public.app_feedback', 'INSERT')
     OR has_table_privilege('anon', 'public.app_feedback', 'SELECT')
     OR has_function_privilege('anon', 'public.send_app_feedback(text,text,jsonb,text,text,text)', 'EXECUTE')
     OR NOT has_function_privilege('authenticated', 'public.send_app_feedback(text,text,jsonb,text,text,text)', 'EXECUTE')
     OR has_function_privilege('authenticated', 'private.feedback_words(jsonb)', 'EXECUTE')
     OR has_function_privilege('authenticated', 'private.feedback_choices(jsonb,text[],integer)', 'EXECUTE')
     OR NOT has_table_privilege('service_role', 'public.app_feedback', 'SELECT') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: app_feedback grants';
  END IF;

  DELETE FROM auth.users WHERE id = a;
  PERFORM pg_temp.want('gone with the account', (SELECT count(*)::text FROM public.app_feedback WHERE user_id = a), '0');
  RAISE NOTICE 'app_feedback contracts: OK';
END $$;

ROLLBACK;
