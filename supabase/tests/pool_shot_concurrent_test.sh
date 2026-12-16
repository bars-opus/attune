#!/usr/bin/env bash
# Pool's shot writer (20270113100910_pool_shots_referee.sql) under two
# connections, which the single-transaction contracts cannot do. Review
# Focus 3 and 9. The shape of chess_move_concurrent_test.sh.
#
#  Case A: two pool_apply_shot calls for shot 0 -> 1 with DIFFERENT
#          recordings. The first holds the session row (uncommitted) when the
#          second starts: the second waits on the row, then answers
#          STALE_SHOT; one row at shot 1, the first's.
#  Case B: the SAME recording twice the same way: the second waits, then
#          answers existing: true with the stored verdict; one row.
#  Case C: pool_resign holds the row when a shot starts: the shot answers
#          GAME_OVER; no row. (Task 17, with pool_resign.)
#
# Shots run as the service role, as the pool-shot function sends them
# (SET LOCAL ROLE service_role, claims {"role": "service_role"}, no sub);
# Case C's resign runs as the signed-in player (authenticated).
#
# Every interleaving is decided by a lock, never by a sleep: the first
# transaction, once it holds the session row, queues behind an advisory lock
# held by a gate connection; the gate lets go only when pg_stat_activity
# shows the second connection waiting on a lock.
#
# Usage: supabase/tests/pool_shot_concurrent_test.sh
#   Runs in a throwaway clone of $ATTUNE_SRC_DB (default attune_spec3a) and
#   drops the clone on exit, success or failure (createdb -T needs no other
#   sessions on the source database). With ATTUNE_TEST_DB set it runs there
#   instead (a database you own and can dirty; never attune_test) and deletes
#   its fixture rows on exit. CASES picks the cases (default "A B C").
#   A passing run prints only its PASS lines.
set -euo pipefail
export PATH="/opt/homebrew/opt/postgresql@17/bin:$PATH"
CASES="${CASES:-A B C}"

OUT=$(mktemp -d)
: "${OUT:?}"
if [ -n "${ATTUNE_TEST_DB:-}" ]; then
  DB="$ATTUNE_TEST_DB"
  CLONE=0
else
  DB="pool_shot_conc_$$"
  createdb -T "${ATTUNE_SRC_DB:-attune_spec3a}" "$DB"
  CLONE=1
fi

A="00000000-0000-0000-0000-0000000b8aa1"
B="00000000-0000-0000-0000-0000000b8ab1"
REL="00000000-0000-0000-0000-0000000b8a01"

q() { psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 -c "$1"; }

cleanup() {
  psql -X -q -d "$DB" -v ON_ERROR_STOP=1 >/dev/null <<SQL
DELETE FROM public.messages WHERE relationship_id = '$REL';
DELETE FROM public.scheduled_notifications WHERE user_id IN ('$A','$B');
DELETE FROM public.session_idempotency_keys
 WHERE session_id IN (SELECT id FROM public.game_sessions WHERE relationship_id = '$REL');
DELETE FROM public.game_sessions WHERE relationship_id = '$REL';
DELETE FROM public.relationships WHERE id = '$REL';
DELETE FROM public.users WHERE id IN ('$A','$B');
DELETE FROM auth.users WHERE id IN ('$A','$B');
SQL
}
finish() {
  kill $(jobs -p) 2>/dev/null || true
  wait 2>/dev/null || true
  if [ "$CLONE" = 1 ]; then
    dropdb --if-exists "$DB" || true
  else
    cleanup || true
  fi
  rm -rf "${OUT:?}"
}
trap finish EXIT
clear_out() { rm -f "${OUT:?}"/*; }

[ "$CLONE" = 1 ] || cleanup
psql -X -q -d "$DB" -v ON_ERROR_STOP=1 >/dev/null <<SQL
INSERT INTO auth.users (id) VALUES ('$A'),('$B');
INSERT INTO public.users (id, phone, display_name) VALUES
  ('$A','+15553658a01','ShotRaceA'),('$B','+15553658a02','ShotRaceB');
INSERT INTO public.relationships (id, user_a, user_b, status) VALUES ('$REL','$A','$B','active');
SQL

fail() { echo "FAIL $1"; for f in "$OUT"/*; do [ -f "$f" ] && { echo "--- $(basename "$f")"; cat "$f"; }; done; exit 1; }

# As a signed-in player, through the authenticated role, as PostgREST runs it.
player() { # $1 app name, $2 user, $3 sql (inside one transaction)
  PGAPPNAME="$1" psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 <<SQL
BEGIN;
SELECT set_config('request.jwt.claims', json_build_object('sub','$2','role','authenticated')::text, true) \gset ignored_
SET LOCAL ROLE authenticated;
$3
COMMIT;
SQL
}
# As the service role, with no signed-in caller (the pool-shot function).
server() { # $1 app name, $2 sql (inside one transaction)
  PGAPPNAME="$1" psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 <<SQL
BEGIN;
SELECT set_config('request.jwt.claims', '{"role":"service_role"}', true) \gset ignored_
SET LOCAL ROLE service_role;
$2
COMMIT;
SQL
}

# Waits until application $1 is waiting on a lock.
wait_blocked() { # $1 app name
  for _ in $(seq 1 100); do
    [ "$(q "SELECT count(*) FROM pg_stat_activity WHERE datname = current_database() AND application_name = '$1' AND wait_event_type = 'Lock'")" = "1" ] && return 0
    sleep 0.1
  done
  return 1
}
# SQL condition: application $1 is waiting on a lock.
waiting() {
  echo "(SELECT count(*) FROM pg_stat_activity WHERE datname = current_database() AND application_name = '$1' AND wait_event_type = 'Lock') = 1"
}
# A gate: a connection that holds advisory lock $1 until the SQL condition
# $2 is true (polled every 5 ms, for at most about 3 s), then lets go.
gate() { # $1 key, $2 condition
  PGAPPNAME="gate_$1" psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 >"$OUT/gate_$1" 2>&1 <<SQL &
SELECT pg_advisory_lock($1);
DO \$\$
DECLARE i int := 0;
BEGIN
  LOOP
    PERFORM pg_stat_clear_snapshot();
    EXIT WHEN ($2) OR i >= 600;
    i := i + 1;
    PERFORM pg_sleep(0.005);
  END LOOP;
END \$\$;
SELECT pg_advisory_unlock($1);
SQL
  GATE=$!
  for _ in $(seq 1 100); do
    [ "$(q "SELECT count(*) FROM pg_locks WHERE locktype = 'advisory' AND objid = $1 AND objsubid = 1 AND granted")" = "1" ] && return 0
    sleep 0.05
  done
  return 1
}
# No connection's output may carry an error, a deadlock or a warning (psql's
# own prefixes: a refusal's JSON carries "error": true, which is an answer).
clean_out() { # $1 case label
  if grep -E -q "ERROR:|WARNING:|FATAL:|deadlock" "$OUT"/* 2>/dev/null; then fail "$1: a connection reported an error or warning"; fi
}

# A fresh pool game b made and a joined: active at shot 0, a to break
# (whoever accepts breaks, Spec §6).
fresh() { # prints the session id
  local s
  q "UPDATE public.game_sessions SET status = 'abandoned', abandoned_at = now(), current_turn_user_id = NULL WHERE relationship_id = '$REL' AND status IN ('invited','active');
     UPDATE public.game_sessions SET created_at = created_at - interval '2 hours' WHERE relationship_id = '$REL';" >/dev/null
  s=$(player setup "$B" "SELECT public.pool_create_session('$REL', 'shot-race-' || gen_random_uuid())->>'session_id';")
  [ -n "$s" ] || fail "fixture: no pool game"
  player setup "$A" "SELECT public.pool_accept_session('$s');" >/dev/null
  [ "$(q "SELECT status || ' ' || pool_shot_no || ' ' || current_turn_user_id FROM public.game_sessions WHERE id = '$s'")" = "active 0 $A" ] \
    || fail "fixture: the game is not active at shot 0 with a to break"
  echo "$s"
}
# One shot: session, actor, expected number, recording text. The verdict
# passes the turn; the table after is a cue ball, the 1 and the 8.
shot() { # $1 session, $2 actor, $3 number, $4 rec
  printf "SELECT public.pool_apply_shot('%s', '%s', %s, '{\"place\": [0, -12000], \"aim\": [0, 1000], \"power\": 900, \"spin\": [0, 0], \"call\": null}'::jsonb, '%s', encode(sha256(convert_to('%s', 'UTF8')), 'hex'), '{\"fouls\": [], \"first_contact\": 1, \"pocketed\": [], \"assigned\": null, \"eight_spotted\": false, \"turn\": \"other\", \"result\": null, \"reason\": null}'::jsonb, 'open', false, '[[0,0,-12000],[1,0,9906],[8,0,11886]]'::jsonb);" "$1" "$2" "$3" "$4" "$4"
}
shots() { q "SELECT count(*) || ' ' || coalesce(string_agg(shot_no || ':' || rec, ',' ORDER BY shot_no), '') FROM public.pool_shots WHERE session_id = '$1'"; }

for CASE in $CASES; do
  case "$CASE" in
  A)
    # ---- Case A: one recording holds the row; another for the same number waits on it.
    SES=$(fresh)
    gate 811 "$(waiting shot_2)" || fail "case A: the gate never closed"
    server shot_1 "$(shot "$SES" "$A" 0 recOne)
SELECT pg_advisory_xact_lock(811);" >"$OUT/a_shot_1" 2>&1 & P1=$!
    wait_blocked shot_1 || fail "case A: the first shot never got under way"
    server shot_2 "$(shot "$SES" "$A" 0 recTwo)" >"$OUT/a_shot_2" 2>&1 & P2=$!
    wait $GATE || fail "case A: the gate errored"
    wait $P1 || fail "case A: the first shot errored"
    wait $P2 || fail "case A: the second shot errored"
    clean_out "case A"
    grep -q '"existing": false' "$OUT/a_shot_1" || fail "case A: the first shot was not taken"
    grep -q '"code": "STALE_SHOT"' "$OUT/a_shot_2" || fail "case A: the second shot did not answer STALE_SHOT"
    [ "$(shots "$SES")" = "1 1:recOne" ] || fail "case A: shots are $(shots "$SES"), not one recOne at 1"
    [ "$(q "SELECT pool_shot_no || ' ' || current_turn_user_id FROM public.game_sessions WHERE id = '$SES'")" = "1 $B" ] \
      || fail "case A: the session is not at shot 1 with b to shoot"
    echo "pool_shot_concurrent: Case A PASS"
    clear_out
    ;;
  B)
    # ---- Case B: the same recording twice; the second waits, then is the stored one.
    SES=$(fresh)
    gate 812 "$(waiting shot_2)" || fail "case B: the gate never closed"
    server shot_1 "$(shot "$SES" "$A" 0 recOne)
SELECT pg_advisory_xact_lock(812);" >"$OUT/b_shot_1" 2>&1 & P1=$!
    wait_blocked shot_1 || fail "case B: the first shot never got under way"
    server shot_2 "$(shot "$SES" "$A" 0 recOne)" >"$OUT/b_shot_2" 2>&1 & P2=$!
    wait $GATE || fail "case B: the gate errored"
    wait $P1 || fail "case B: the first shot errored"
    wait $P2 || fail "case B: the second shot errored"
    clean_out "case B"
    grep -q '"existing": false' "$OUT/b_shot_1" || fail "case B: the first shot was not taken"
    grep -q '"existing": true' "$OUT/b_shot_2" || fail "case B: the resend did not answer existing true"
    grep -q '"shot_no": 1' "$OUT/b_shot_2" || fail "case B: the resend's answer is not the stored shot"
    [ "$(shots "$SES")" = "1 1:recOne" ] || fail "case B: shots are $(shots "$SES"), not one recOne at 1"
    echo "pool_shot_concurrent: Case B PASS"
    clear_out
    ;;
  C)
    # ---- Case C: b resigns and holds the row; a's shot for number 2 waits
    # on it, then answers GAME_OVER and writes nothing (Review Focus 9).
    SES=$(fresh)
    server setup "$(shot "$SES" "$A" 0 recOne)" >/dev/null
    server setup "$(shot "$SES" "$B" 1 recTwo)" >/dev/null
    [ "$(shots "$SES")" = "2 1:recOne,2:recTwo" ] || fail "case C: fixture shots are $(shots "$SES")"
    gate 813 "$(waiting shot_2)" || fail "case C: the gate never closed"
    player resign_1 "$B" "SELECT public.pool_resign('$SES');
SELECT pg_advisory_xact_lock(813);" >"$OUT/c_resign_1" 2>&1 & P1=$!
    wait_blocked resign_1 || fail "case C: the resign never got under way"
    server shot_2 "$(shot "$SES" "$A" 2 recThree)" >"$OUT/c_shot_2" 2>&1 & P2=$!
    wait $GATE || fail "case C: the gate errored"
    wait $P1 || fail "case C: the resign errored"
    wait $P2 || fail "case C: the shot errored"
    clean_out "case C"
    grep -q '"ok": true' "$OUT/c_resign_1" || fail "case C: the resign was not taken"
    grep -q '"code": "GAME_OVER"' "$OUT/c_shot_2" || fail "case C: the shot did not answer GAME_OVER"
    [ "$(shots "$SES")" = "2 1:recOne,2:recTwo" ] || fail "case C: shots are $(shots "$SES"), the shot was written"
    [ "$(q "SELECT status || ' ' || pool_result_reason || ' ' || winner_user_id || ' ' || pool_shot_no || ' ' || coalesce(current_turn_user_id::text, '-') FROM public.game_sessions WHERE id = '$SES'")" = "completed resignation $A 2 -" ] \
      || fail "case C: the session is not resigned to a at shot 2"
    [ "$(q "SELECT count(*) FROM public.scheduled_notifications WHERE metadata->>'session_id' = '$SES' AND metadata->>'kind' = 'ended'")" = "1" ] \
      || fail "case C: not exactly one 'ended' push"
    echo "pool_shot_concurrent: Case C PASS"
    clear_out
    ;;
  *) fail "unknown case $CASE" ;;
  esac
done
