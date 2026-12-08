-- Grants for 20261214102100_planning_bill_spend.sql (hosted has no default
-- grants).
BEGIN;
REVOKE ALL ON FUNCTION public.get_planning_bill_spend(uuid, date, date) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_planning_bill_spend(uuid, date, date) TO authenticated;
COMMIT;
