-- Date nights (owner 2026-12-07): a new date night counts down to its When
-- (the countdown under it, as Wedding's), and its Expenses start with Food,
-- Drinks and Transport lines (as Trips' Flights and Stay). New plans only;
-- untouched template copies reseed on the version bump. Data only: no
-- function changes, so no grants twin.
BEGIN;

UPDATE public.planning_starter_templates t
   SET version = t.version + 1,
       blocks = (SELECT jsonb_agg(x.b ORDER BY x.o, x.n) FROM (
                   SELECT CASE WHEN b ->> 'type' = 'expenses' AND NOT b ? 'items'
                               THEN b || '{"items":[{"text":"Food"},{"text":"Drinks"},{"text":"Transport"}]}'::jsonb
                               ELSE b END AS b, o, 0 AS n
                     FROM jsonb_array_elements(t.blocks) WITH ORDINALITY e(b, o)
                   UNION ALL
                   -- Right under When, the first date block.
                   SELECT '{"type":"countdown","payload":{}}'::jsonb, o, 1
                     FROM jsonb_array_elements(t.blocks) WITH ORDINALITY e(b, o)
                    WHERE b ->> 'type' = 'date'
                      AND o = (SELECT min(o2) FROM jsonb_array_elements(t.blocks) WITH ORDINALITY e2(b2, o2)
                                WHERE b2 ->> 'type' = 'date')) x)
 WHERE t.seed_key = 'date_nights'
   AND NOT EXISTS (SELECT 1 FROM jsonb_array_elements(t.blocks) b WHERE b ->> 'type' = 'countdown');

COMMIT;
