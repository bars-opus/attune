#!/usr/bin/env bash
# Couples journal setup: concurrency
# (docs/superpowers/plans/2026-12-03-journal-onboarding.md, Spec 2).
#  Case 1: both partners finish setup at the same moment -> one row, one
#          set of starters, one set of plans; one call made them, the other
#          answered already (and made nothing).
#  Case 2: one partner finishes setup while the other opens Planning (an
#          older build: the home read seeds) -> one set of starters, every
#          plan made, nothing twice.
#  Case 3: one partner finishes while the other skips -> exactly one row;
#          plans exist only if "completed" won.
# Runs in a throwaway clone of $ATTUNE_SRC_DB (default attune_spec3a, which
# must already have 20261203500100/500110 applied); the clone is dropped on
# exit. createdb -T needs no other sessions on the source database.
set -euo pipefail
export PATH="/opt/homebrew/opt/postgresql@17/bin:$PATH"
SRC="${ATTUNE_SRC_DB:-attune_spec3a}"
DB="pset_conc_$$"
createdb -T "$SRC" "$DB"
trap 'dropdb --if-exists "$DB"' EXIT

HAS=$(psql -q -d "$DB" -t -A -c "SELECT count(*) FROM pg_proc WHERE proname='complete_planning_setup'")
[ "$HAS" = "1" ] || { echo "FAIL: $SRC lacks 20261203500100 (apply the migration first)"; exit 1; }

REL1="c0f40000-0000-0000-0000-000000000001"; A1="c0f40000-0000-0000-0000-0000000001a1"; B1="c0f40000-0000-0000-0000-0000000001b1"
REL2="c0f40000-0000-0000-0000-000000000002"; A2="c0f40000-0000-0000-0000-0000000002a1"; B2="c0f40000-0000-0000-0000-0000000002b1"
REL3="c0f40000-0000-0000-0000-000000000003"; A3="c0f40000-0000-0000-0000-0000000003a1"; B3="c0f40000-0000-0000-0000-0000000003b1"

psql -q -d "$DB" -v ON_ERROR_STOP=1 <<SQL
INSERT INTO auth.users (id) VALUES ('$A1'),('$B1'),('$A2'),('$B2'),('$A3'),('$B3');
INSERT INTO public.users (id, phone, display_name) VALUES
  ('$A1','+15559930001','Ama'),('$B1','+15559930002','Kofi'),
  ('$A2','+15559930003','Esi'),('$B2','+15559930004','Kwame'),
  ('$A3','+15559930005','Akosua'),('$B3','+15559930006','Yaw');
INSERT INTO public.relationships (id, user_a, user_b, status) VALUES
  ('$REL1','$A1','$B1','active'),('$REL2','$A2','$B2','active'),('$REL3','$A3','$B3','active');
INSERT INTO public.couple_profiles (relationship_id, stage, living, children) VALUES
  ('$REL1','engaged','together','expecting'),('$REL2','engaged','together','none'),('$REL3','dating','together','none');
SQL

as_user() { # $1 user, $2 sql; holds the transaction open 1s so calls overlap
  psql -q -d "$DB" -t -A -v ON_ERROR_STOP=1 <<SQL
BEGIN;
SELECT set_config('request.jwt.claims', '{"sub":"$1"}', true);
$2
SELECT pg_sleep(1);
COMMIT;
SQL
}
q() { psql -q -d "$DB" -t -A -c "$1"; }
plans() { q "SELECT coalesce(string_agg(e.title, ',' ORDER BY e.title), '') FROM public.planning_entries e WHERE e.relationship_id='$1' AND NOT e.is_template AND e.deleted_at IS NULL"; }
OUT=$(mktemp -d)

# Case 1
COMPLETE1="SELECT public.complete_planning_setup('$REL1', '{\"wedding_date\": \"2027-06-12\"}', ARRAY['baby','trip'], 'GHS') ->> 'already';"
as_user "$A1" "$COMPLETE1" >"$OUT/a1" 2>&1 & P1=$!
as_user "$B1" "$COMPLETE1" >"$OUT/b1" 2>&1 & P2=$!
wait $P1 || { echo "FAIL case 1: partner A's complete errored"; cat "$OUT/a1"; exit 1; }
wait $P2 || { echo "FAIL case 1: partner B's complete errored"; cat "$OUT/b1"; exit 1; }
ANSWERS=$(cat "$OUT/a1" "$OUT/b1" | grep -E '^(true|false)$' | sort | tr '\n' ',')
ROWS=$(q "SELECT count(*) FROM public.planning_setups WHERE relationship_id='$REL1'")
CATS=$(q "SELECT count(*) FROM public.planning_categories WHERE relationship_id='$REL1'")
PLANS=$(plans "$REL1")
[ "$ANSWERS" = "false,true," ] && [ "$ROWS" = "1" ] && [ "$CATS" = "12" ] \
  && [ "$PLANS" = "Our baby,Our next trip,Our wedding" ] \
  || { echo "FAIL case 1: already=$ANSWERS rows=$ROWS categories=$CATS plans=$PLANS"; exit 1; }

# Case 2: the setup takes the lock first; the partner's home read waits,
# then finds the starters already there.
( as_user "$A2" "SELECT public.complete_planning_setup('$REL2', '{\"bills\": [\"rent\"]}', ARRAY['wedding','todos'], 'GHS') ->> 'already';" >"$OUT/a2" 2>&1 ) & P1=$!
( sleep 0.3; as_user "$B2" "SELECT public.get_planning_home('$REL2') IS NOT NULL;" >"$OUT/b2" 2>&1 ) & P2=$!
wait $P1 || { echo "FAIL case 2: complete errored"; cat "$OUT/a2"; exit 1; }
wait $P2 || { echo "FAIL case 2: home read errored"; cat "$OUT/b2"; exit 1; }
CATS=$(q "SELECT count(*) FROM public.planning_categories WHERE relationship_id='$REL2'")
DUPES=$(q "SELECT count(*) FROM (SELECT seed_key FROM public.planning_categories WHERE relationship_id='$REL2' AND seed_key IS NOT NULL GROUP BY seed_key HAVING count(*) > 1) d")
PLANS=$(plans "$REL2")
[ "$CATS" = "11" ] && [ "$DUPES" = "0" ] && [ "$PLANS" = "Our wedding,This month,This week" ] \
  || { echo "FAIL case 2: categories=$CATS dupes=$DUPES plans=$PLANS"; exit 1; }
# And the other way round: the home read first, then the setup still makes its plans.
q "DELETE FROM public.planning_setups WHERE relationship_id='$REL2'" >/dev/null
q "UPDATE public.planning_entries SET deleted_at = now() WHERE relationship_id='$REL2' AND NOT is_template" >/dev/null
( as_user "$B2" "SELECT public.get_planning_home('$REL2') IS NOT NULL;" >"$OUT/b2" 2>&1 ) & P1=$!
( sleep 0.3; as_user "$A2" "SELECT public.complete_planning_setup('$REL2', '{}', ARRAY['trip'], 'GHS') ->> 'already';" >"$OUT/a2" 2>&1 ) & P2=$!
wait $P1 || { echo "FAIL case 2b: home read errored"; cat "$OUT/b2"; exit 1; }
wait $P2 || { echo "FAIL case 2b: complete errored"; cat "$OUT/a2"; exit 1; }
CATS=$(q "SELECT count(*) FROM public.planning_categories WHERE relationship_id='$REL2'")
PLANS=$(plans "$REL2")
[ "$CATS" = "11" ] && [ "$PLANS" = "Our next trip" ] || { echo "FAIL case 2b: categories=$CATS plans=$PLANS"; exit 1; }

# Case 3
as_user "$A3" "SELECT public.complete_planning_setup('$REL3', '{}', ARRAY['trip','todos'], 'GHS') ->> 'already';" >"$OUT/a3" 2>&1 & P1=$!
as_user "$B3" "SELECT public.skip_planning_setup('$REL3') ->> 'state';" >"$OUT/b3" 2>&1 & P2=$!
wait $P1 || { echo "FAIL case 3: complete errored"; cat "$OUT/a3"; exit 1; }
wait $P2 || { echo "FAIL case 3: skip errored"; cat "$OUT/b3"; exit 1; }
ROWS=$(q "SELECT count(*) FROM public.planning_setups WHERE relationship_id='$REL3'")
STATE=$(q "SELECT state FROM public.planning_setups WHERE relationship_id='$REL3'")
PLANS=$(plans "$REL3")
if [ "$STATE" = "completed" ]; then WANT="Our next trip,This week"; else WANT=""; fi
[ "$ROWS" = "1" ] && [ "$PLANS" = "$WANT" ] || { echo "FAIL case 3: rows=$ROWS state=$STATE plans=$PLANS"; exit 1; }

echo "planning_setup_concurrency: PASS (case 3 winner: $STATE)"
