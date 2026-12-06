-- Grants for 20261214100200_game_sessions_one_open.sql.
-- No function is added. The table's privileges are unchanged: DELETE stays
-- granted to authenticated at the table level, as for every RLS table here,
-- and row security (no DELETE policy any more) refuses every row.
ALTER TABLE public.game_sessions ENABLE ROW LEVEL SECURITY;
