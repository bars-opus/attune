-- Grants for 20261214102500_planning_date_log_photo (unchanged signature;
-- restated so the function stays members-only).
REVOKE ALL ON FUNCTION public.list_planning_date_log(uuid, date, uuid, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.list_planning_date_log(uuid, date, uuid, integer) TO authenticated;
