-- Grants for 20261214102400_planning_date_ideas_v2.
REVOKE ALL ON FUNCTION public.plan_planning_date_idea(uuid, uuid, date, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.plan_planning_date_idea(uuid, uuid, date, text) TO authenticated;
REVOKE ALL ON FUNCTION public.list_planning_idea_last_dates(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.list_planning_idea_last_dates(uuid) TO authenticated;
