-- Grants for 20261205100600_planning_todos_item_details.sql.
-- Hosted has no default grants: the To-dos read is for signed-in members.
BEGIN;
REVOKE ALL ON FUNCTION public.list_planning_todos(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.list_planning_todos(uuid) TO authenticated;
COMMIT;
