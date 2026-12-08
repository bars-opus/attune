-- Grants for 20261214101900_planning_bill_amount.sql (hosted has no
-- default grants): the signed-in user only.
BEGIN;
REVOKE ALL ON FUNCTION public.set_planning_block_item_checked(uuid, boolean, uuid, date, bigint) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_planning_block_item_checked(uuid, boolean, uuid, date, bigint) TO authenticated;
COMMIT;
