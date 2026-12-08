#!/usr/bin/env bash
# Planning personalised starters: concurrency
# (docs/superpowers/plans/2026-12-03-planning-personalised-starters.md, Phase 1).
#  Case 1: both partners of an engaged, living-together, expecting couple open
#          Planning for the first time at once -> one personalised set
#          (12 categories, 12 templates, To-dos built once with 5 items).
#  Case 2: About us changes, then both partners open Planning at once -> the
#          new starters are added once and the unedited To-dos is rebuilt
#          exactly once (one soft-deleted block, one live block, 5 items).
#  Case 3: one partner adds Baby from the gallery while the other opens
#          Planning as an expecting couple -> exactly one Baby (the seeding
#          waits for the gallery add's lock, then sees it as had). Was
#          Wedding; since 20261214103000 Events is every couple's starter.
# Runs in a throwaway clone of $ATTUNE_SRC_DB (default attune_spec3a, which
# must already have 20261203400000/400010 applied); the clone is dropped on
# exit. createdb -T needs no other sessions on the source database.
set -euo pipefail
export PATH="/opt/homebrew/opt/postgresql@17/bin:$PATH"
SRC="${ATTUNE_SRC_DB:-attune_spec3a}"
DB="pps_conc_$$"
createdb -T "$SRC" "$DB"
trap 'dropdb --if-exists "$DB"' EXIT

HAS=$(psql -q -d "$DB" -t -A -c "SELECT count(*) FROM information_schema.columns WHERE table_name='planning_entries' AND column_name='seed_variant'")
[ "$HAS" = "1" ] || { echo "FAIL: $SRC lacks 20261203400000 (apply the migration first)"; exit 1; }

REL="c0f20000-0000-0000-0000-000000000001"
A="c0f20000-0000-0000-0000-0000000000a1"
B="c0f20000-0000-0000-0000-0000000000b1"
REL3="c0f20000-0000-0000-0000-000000000003"
A3="c0f20000-0000-0000-0000-0000000003a1"
B3="c0f20000-0000-0000-0000-0000000003b1"
BABY="c0f20000-0000-0000-0000-00000000ba01"

psql -q -d "$DB" -v ON_ERROR_STOP=1 <<SQL
INSERT INTO auth.users (id) VALUES ('$A'),('$B'),('$A3'),('$B3');
INSERT INTO public.users (id, phone, display_name) VALUES
  ('$A','+15559920001','A'),('$B','+15559920002','B'),('$A3','+15559920003','C'),('$B3','+15559920004','D');
INSERT INTO public.relationships (id, user_a, user_b, status) VALUES
  ('$REL','$A','$B','active'),('$REL3','$A3','$B3','active');
INSERT INTO public.couple_profiles (relationship_id, stage, living, children)
VALUES ('$REL','engaged','together','expecting'), ('$REL3','dating','together','none');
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
TODOS_TPL="(SELECT e.id FROM public.planning_entries e JOIN public.planning_categories c ON c.id = e.category_id WHERE c.relationship_id='$REL' AND c.seed_key='todos' AND e.is_template AND e.deleted_at IS NULL)"

# Case 1
as_user "$A" "SELECT public.get_planning_home('$REL') IS NOT NULL;" >/dev/null & P1=$!
as_user "$B" "SELECT public.get_planning_home('$REL') IS NOT NULL;" >/dev/null & P2=$!
wait $P1 || { echo "FAIL case 1: partner A's first open errored"; exit 1; }
wait $P2 || { echo "FAIL case 1: partner B's first open errored"; exit 1; }
CATS=$(q "SELECT count(*) FROM public.planning_categories WHERE relationship_id='$REL'")
TPLS=$(q "SELECT count(*) FROM public.planning_entries WHERE relationship_id='$REL' AND is_template")
SET1=$(q "SELECT string_agg(seed_key, ',' ORDER BY sort_key) FROM public.planning_categories WHERE relationship_id='$REL'")
TBLK=$(q "SELECT count(*) FROM public.planning_blocks WHERE entry_id=$TODOS_TPL")
TITM=$(q "SELECT count(*) FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id=i.block_id WHERE b.entry_id=$TODOS_TPL AND i.deleted_at IS NULL")
[ "$CATS" = "12" ] && [ "$TPLS" = "12" ] && [ "$TBLK" = "1" ] && [ "$TITM" = "5" ] \
  && [ "$SET1" = "notes,goals,todos,trips,date_nights,home_bills,groceries,wishlist,diet,events,baby,everyday" ] \
  || { echo "FAIL case 1: $CATS categories, $TPLS templates, todos $TBLK blocks/$TITM items, set $SET1"; exit 1; }

# Case 2
q "UPDATE public.couple_profiles SET stage='married', living='long_distance', children='yes' WHERE relationship_id='$REL'" >/dev/null
as_user "$A" "SELECT public.get_planning_home('$REL') IS NOT NULL;" >/dev/null & P1=$!
as_user "$B" "SELECT public.get_planning_home('$REL') IS NOT NULL;" >/dev/null & P2=$!
wait $P1 || { echo "FAIL case 2: partner A's open errored"; exit 1; }
wait $P2 || { echo "FAIL case 2: partner B's open errored"; exit 1; }
CATS=$(q "SELECT count(*) FROM public.planning_categories WHERE relationship_id='$REL'")
LIVE=$(q "SELECT count(*) FROM public.planning_blocks WHERE entry_id=$TODOS_TPL AND deleted_at IS NULL")
GONE=$(q "SELECT count(*) FROM public.planning_blocks WHERE entry_id=$TODOS_TPL AND deleted_at IS NOT NULL")
ITEMS=$(q "SELECT string_agg(i.text, '|' ORDER BY i.sort_key) FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id=i.block_id WHERE b.entry_id=$TODOS_TPL AND b.deleted_at IS NULL AND i.deleted_at IS NULL")
[ "$CATS" = "14" ] && [ "$LIVE" = "1" ] && [ "$GONE" = "1" ] \
  && [ "$ITEMS" = "Review our budget together|Plan our anniversary|Book the next visit|Set our call times|Book the kids' check-ups" ] \
  || { echo "FAIL case 2: $CATS categories, todos live=$LIVE rebuilt=$GONE items=$ITEMS"; exit 1; }

# Case 3: the gallery add takes the per-couple lock first and holds it; the
# home read (expecting by then) waits, then must see the gallery Baby.
q "UPDATE public.couple_profiles SET children='expecting' WHERE relationship_id='$REL3'" >/dev/null
OUT=$(mktemp -d)
( as_user "$A3" "SELECT public.create_planning_category_from_gallery('$BABY', '$REL3', 'baby') IS NOT NULL;" >"$OUT/a" 2>&1 ) & P1=$!
( sleep 0.3; as_user "$B3" "SELECT public.get_planning_home('$REL3') IS NOT NULL;" >"$OUT/b" 2>&1 ) & P2=$!
wait $P1 || { echo "FAIL case 3: gallery add errored"; cat "$OUT/a"; exit 1; }
wait $P2 || { echo "FAIL case 3: home read errored"; cat "$OUT/b"; exit 1; }
BABIES=$(q "SELECT count(*) FROM public.planning_categories WHERE relationship_id='$REL3' AND deleted_at IS NULL AND (seed_key='baby' OR gallery_key='baby' OR name='Baby')")
OTHERS=$(q "SELECT count(*) FROM public.planning_categories WHERE relationship_id='$REL3' AND seed_key IS NOT NULL")
[ "$BABIES" = "1" ] && [ "$OTHERS" = "11" ] || { echo "FAIL case 3: $BABIES Babies, $OTHERS starters"; exit 1; }

echo "planning_personalised_starters_concurrency: PASS"
