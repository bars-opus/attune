-- Grants for 20261214102600_planning_date_nights_memories.
REVOKE ALL ON FUNCTION public.plan_planning_date_idea(uuid, uuid, date, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.plan_planning_date_idea(uuid, uuid, date, text) TO authenticated;
