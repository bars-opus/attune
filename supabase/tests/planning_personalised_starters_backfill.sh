#!/usr/bin/env bash
# Planning personalised starters: the one-time gallery backfill
# (docs/superpowers/plans/2026-12-03-planning-personalised-starters.md, Phase 1).
# Needs a database WITHOUT 20261203400000 (e.g. attune_spec3a before it was
# applied, or any pre-migration clone): it clones $ATTUNE_PRE_DB, writes
# pre-migration categories, applies 20261203400000 + 400010, then checks:
#  B1 a live, non-starter category named like a gallery idea (any case) gets
#     that gallery_key (Wedding, Baby, Next visit, Moving house);
#  B2 deleted, renamed ("Our wedding") and starter categories are not tagged;
#     other names are not tagged;
#  B3 an engaged couple with a backfilled Wedding gets no Wedding starter, and
#     the per-couple gallery hides the backfilled Wedding and Moving house;
#  B4 the offers ledger is backfilled from every category (seed_key,
#     gallery_key, same name; deleted included): a deleted "Baby" blocks the
#     Baby starter (fix round 1, I1/M2), while the gallery offers Baby again.
#  B5 pre-existing couples' ledger rows are exactly what B4 says.
# The clone is dropped on exit. createdb -T needs no other sessions on the source.
set -euo pipefail
export PATH="/opt/homebrew/opt/postgresql@17/bin:$PATH"
PRE="${ATTUNE_PRE_DB:?set ATTUNE_PRE_DB to a database without 20261203400000}"
DIR="$(cd "$(dirname "$0")/../migrations" && pwd)"
DB="pps_backfill_$$"
createdb -T "$PRE" "$DB"
trap 'dropdb --if-exists "$DB"' EXIT

HAS=$(psql -q -d "$DB" -t -A -c "SELECT count(*) FROM information_schema.columns WHERE table_name='planning_categories' AND column_name='gallery_key'")
[ "$HAS" = "0" ] || { echo "SKIP: $PRE already has 20261203400000; give a pre-migration database"; exit 2; }

R1="c0f30000-0000-0000-0000-000000000001"   # engaged, together: Wedding + moving house + deleted Baby
R2="c0f30000-0000-0000-0000-000000000002"   # no profile: 'Our wedding', 'NEXT VISIT'
psql -q -d "$DB" -v ON_ERROR_STOP=1 >/dev/null <<SQL
INSERT INTO auth.users (id) VALUES
  ('c0f30000-0000-0000-0000-0000000001a1'),('c0f30000-0000-0000-0000-0000000001b1'),
  ('c0f30000-0000-0000-0000-0000000002a1'),('c0f30000-0000-0000-0000-0000000002b1');
INSERT INTO public.users (id, phone, display_name) VALUES
  ('c0f30000-0000-0000-0000-0000000001a1','+15559930001','A'),('c0f30000-0000-0000-0000-0000000001b1','+15559930002','B'),
  ('c0f30000-0000-0000-0000-0000000002a1','+15559930003','C'),('c0f30000-0000-0000-0000-0000000002b1','+15559930004','D');
INSERT INTO public.relationships (id, user_a, user_b, status) VALUES
  ('$R1','c0f30000-0000-0000-0000-0000000001a1','c0f30000-0000-0000-0000-0000000001b1','active'),
  ('$R2','c0f30000-0000-0000-0000-0000000002a1','c0f30000-0000-0000-0000-0000000002b1','active');
BEGIN;
SELECT set_config('request.jwt.claims', '{"sub":"c0f30000-0000-0000-0000-0000000001a1"}', true);
SELECT public.get_planning_home('$R1') IS NOT NULL;                 -- the old starter set
SELECT public.create_planning_category_from_gallery('c0f30000-0000-0000-0000-00000000c101', '$R1', 'wedding') IS NOT NULL;
SELECT public.create_planning_category('c0f30000-0000-0000-0000-00000000c102', '$R1', 'moving house', 'box', 'amber') IS NOT NULL;
SELECT public.create_planning_category('c0f30000-0000-0000-0000-00000000c103', '$R1', 'Baby', 'baby', 'teal') IS NOT NULL;
SELECT public.delete_planning_category('c0f30000-0000-0000-0000-00000000c103') IS NOT NULL;
SELECT set_config('request.jwt.claims', '{"sub":"c0f30000-0000-0000-0000-0000000002a1"}', true);
SELECT public.get_planning_home('$R2') IS NOT NULL;
SELECT public.create_planning_category('c0f30000-0000-0000-0000-00000000c201', '$R2', 'Our wedding', 'ring', 'violet') IS NOT NULL;
SELECT public.create_planning_category('c0f30000-0000-0000-0000-00000000c202', '$R2', 'NEXT VISIT', 'plane', 'indigo') IS NOT NULL;
SELECT public.create_planning_category('c0f30000-0000-0000-0000-00000000c203', '$R2', 'Trips', 'plane', 'teal') IS NOT NULL;
COMMIT;
INSERT INTO public.couple_profiles (relationship_id, stage, living, children)
VALUES ('$R1', 'engaged', 'apart_nearby', 'expecting');
SQL

psql -q -d "$DB" -v ON_ERROR_STOP=1 -f "$DIR/20261203400000_planning_personalised_starters.sql"
psql -q -d "$DB" -v ON_ERROR_STOP=1 -f "$DIR/20261203400010_planning_personalised_starters_grants.sql"

q() { psql -q -d "$DB" -t -A -v ON_ERROR_STOP=1 -c "$1"; }
fail() { echo "FAIL $1"; exit 1; }

TAGS=$(q "SELECT string_agg(name || '=' || coalesce(gallery_key, '-'), ',' ORDER BY name)
          FROM public.planning_categories WHERE relationship_id IN ('$R1','$R2') AND seed_key IS NULL")
[ "$TAGS" = "Baby=-,moving house=moving_house,NEXT VISIT=next_visit,Our wedding=-,Trips=-,Wedding=wedding" ] \
  || fail "B1/B2 tags: $TAGS"
STARTERS=$(q "SELECT count(*) FROM public.planning_categories WHERE relationship_id IN ('$R1','$R2') AND seed_key IS NOT NULL AND gallery_key IS NOT NULL")
[ "$STARTERS" = "0" ] || fail "B2 a starter was tagged"
L1=$(q "SELECT string_agg(seed_key, ',' ORDER BY seed_key) FROM public.planning_starter_offers WHERE relationship_id = '$R1'")
L2=$(q "SELECT string_agg(seed_key, ',' ORDER BY seed_key) FROM public.planning_starter_offers WHERE relationship_id = '$R2'")
[ "$L1" = "baby,date_nights,diet,everyday,goals,groceries,home_bills,notes,trips,wedding,wishlist" ] || fail "B5 ledger R1: $L1"
[ "$L2" = "date_nights,diet,everyday,goals,groceries,home_bills,next_visit,notes,trips,wishlist" ] || fail "B5 ledger R2: $L2"

OUT=$(psql -q -d "$DB" -t -A -v ON_ERROR_STOP=1 <<SQL
BEGIN;
SELECT set_config('request.jwt.claims', '{"sub":"c0f30000-0000-0000-0000-0000000001a1"}', true);
SELECT public.get_planning_home('$R1') IS NOT NULL;
SELECT 'starters=' || string_agg(seed_key, ',' ORDER BY sort_key) FROM public.planning_categories WHERE relationship_id = '$R1' AND seed_key IS NOT NULL;
SELECT 'gallery=' || coalesce(string_agg((x ->> 'key') || ':' || (x ->> 'suggested'), ',' ORDER BY n), '')
FROM jsonb_array_elements(public.list_planning_gallery('$R1')) WITH ORDINALITY t(x, n);
COMMIT;
SQL
)
echo "$OUT" | grep -qx "starters=notes,goals,trips,date_nights,home_bills,groceries,wishlist,diet,everyday,todos" \
  || fail "B3/B4 starters: $OUT"
echo "$OUT" | grep -qx "gallery=baby:true,next_visit:false" || fail "B3/B4 gallery: $OUT"

echo "planning_personalised_starters_backfill: PASS"
