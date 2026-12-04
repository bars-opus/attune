#!/usr/bin/env bash
# Planning reminders concurrency (plan 2026-12-03, Task 5; checklist 1.6 /
# 2.16 / 6.3). Two overlapping runs of planning_enqueue_reminders for the
# same morning:
#  Case 1: as shipped (advisory lock) -> both sessions succeed, one of them
#          queues nothing; exactly 1 planning_todo push per person and 5
#          ledger rows per person.
#  Case 2: the lock removed (a lock-less copy made in the clone) -> still
#          exactly 1 push per person and 5 ledger rows per person: the
#          source key's unique index alone holds.
# Clones attune_spec3a into a throwaway database and drops it on exit; never
# touches attune_spec3a's data. createdb -T needs no other connections to
# attune_spec3a, so close other psql sessions first.
# Run from the repo root: bash supabase/tests/planning_reminders_concurrency.sh
set -euo pipefail
export PATH="/opt/homebrew/opt/postgresql@17/bin:$PATH"
DB="attune_planrem_cc_$$"
createdb -T attune_spec3a "$DB"
trap 'dropdb --if-exists "$DB"' EXIT

REL="3e410000-0000-0000-0000-000000000001"
A="3e410000-0000-0000-0000-0000000000a1"
B="3e410000-0000-0000-0000-0000000000b1"
CAT="3e410000-0000-0000-0000-00000000c001"
ENTRY="3e410000-0000-0000-0000-00000000e001"
LIST="3e410000-0000-0000-0000-00000000b001"
NOW="2026-12-10 08:30Z"

q() { psql -q -X -d "$DB" -t -A -v ON_ERROR_STOP=1 "$@"; }

# Setup (committed in the clone): the couple in Accra, five unassigned items
# due on NOW's day.
q <<SQL
INSERT INTO auth.users (id, phone, phone_confirmed_at) VALUES
  ('$A', '+15558850001', now()), ('$B', '+15558850002', now());
INSERT INTO public.users (id, phone, display_name, timezone) VALUES
  ('$A', '+15558850001', 'A', 'Africa/Accra'), ('$B', '+15558850002', 'B', 'Africa/Accra');
INSERT INTO public.relationships (id, user_a, user_b, status, started_at, created_at)
VALUES ('$REL', '$A', '$B', 'active', now(), now());
SELECT set_config('request.jwt.claims', '{"sub":"$A","role":"authenticated"}', false);
SELECT public.create_planning_category('$CAT', '$REL', 'Trips',
  (public.planning_v2_icons())[1], (public.planning_v2_colors())[1]) IS NOT NULL;
SELECT public.create_planning_entry('$ENTRY', '$CAT', 'Lisbon', false, 'GHS') IS NOT NULL;
SELECT public.add_planning_block('$LIST', '$ENTRY', 'checklist', '{}', NULL, NULL, NULL) IS NOT NULL;
SELECT set_config('request.jwt.claims', '', false);
INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text, due_date)
SELECT gen_random_uuid(), '$REL', '$LIST', 'k' || g, 'Task ' || g, DATE '2026-12-10'
FROM generate_series(1, 5) g;
SQL

run() { # holds the transaction open 1s so the two runs overlap
  q <<SQL
BEGIN;
SELECT public.planning_enqueue_reminders('$NOW');
SELECT pg_sleep(1);
COMMIT;
SQL
}

check() { # $1 case label
  local pushes ledger
  for U in "$A" "$B"; do
    pushes=$(q -c "SELECT count(*) FROM public.scheduled_notifications WHERE user_id = '$U' AND source_key LIKE 'planning_todo:%'")
    ledger=$(q -c "SELECT count(*) FROM public.planning_reminder_log WHERE user_id = '$U' AND kind = 'todo'")
    [ "$pushes" = "1" ] || { echo "FAIL $1: $pushes pushes for $U"; exit 1; }
    [ "$ledger" = "5" ] || { echo "FAIL $1: $ledger ledger rows for $U"; exit 1; }
  done
}

OUT=$(mktemp -d)
trap 'rm -rf "$OUT"; dropdb --if-exists "$DB"' EXIT

# Case 1: as shipped.
run >"$OUT/1a" & P1=$!
run >"$OUT/1b" & P2=$!
wait $P1 || { echo "FAIL case 1: session 1 errored"; exit 1; }
wait $P2 || { echo "FAIL case 1: session 2 errored"; exit 1; }
check "case 1"
N1=$(head -1 "$OUT/1a"); N2=$(head -1 "$OUT/1b")
[ $((N1 + N2)) = "2" ] && { [ "$N1" = "0" ] || [ "$N2" = "0" ]; } \
  || { echo "FAIL case 1: the runs queued $N1 and $N2 (want 2 and 0)"; exit 1; }

# Case 2: the advisory lock removed; the source key alone must hold.
q <<'SQL'
DELETE FROM public.scheduled_notifications WHERE source_key LIKE 'planning_todo:%';
DELETE FROM public.planning_reminder_log;
DO $$
DECLARE d text;
BEGIN
  d := pg_get_functiondef('public.planning_enqueue_reminders(timestamptz)'::regprocedure);
  d := replace(d, 'IF NOT pg_try_advisory_xact_lock(hashtext(''planning_enqueue_reminders'')) THEN RETURN 0; END IF;', '');
  IF position('pg_try_advisory_xact_lock' IN d) > 0 THEN RAISE EXCEPTION 'lock not removed'; END IF;
  EXECUTE d;
END $$;
SQL
run >"$OUT/2a" & P1=$!
run >"$OUT/2b" & P2=$!
wait $P1 || { echo "FAIL case 2: session 1 errored"; exit 1; }
wait $P2 || { echo "FAIL case 2: session 2 errored"; exit 1; }
check "case 2"

echo "planning reminders concurrency: PASS (case 1 runs queued $N1 and $N2; case 2 runs queued $(head -1 "$OUT/2a") and $(head -1 "$OUT/2b"))"
