#!/usr/bin/env bash
# Chess's move writer (20270113100810_chess_moves_referee.sql) under two
# connections, which the single-transaction contracts cannot do. Review
# Focus 1 and 2.
#
#  Case A: two chess_apply_move calls for ply 0 -> 1 with DIFFERENT moves
#          (e2e4, d2d4). The first holds the session row (uncommitted) when
#          the second starts: the second waits on the row, then answers
#          STALE_MOVE; one row at ply 1, the first's.
#  Case B: the SAME move twice the same way: the second waits, then answers
#          existing: true with the stored move; one row.
#  Case C: chess_resign holds the row when a move starts: the move answers
#          GAME_OVER; no row. (Added by Task 8, with chess_resign.)
#
# Moves run as the service role, as the chess-move function sends them
# (SET LOCAL ROLE service_role, claims {"role": "service_role"}, no sub);
# Case C's resign runs as the signed-in player (authenticated).
#
# Every interleaving is decided by a lock, never by a sleep: the first
# transaction, once it holds the session row, queues behind an advisory lock
# held by a gate connection; the gate lets go only when pg_stat_activity
# shows the second connection waiting on a lock. The polls on
# pg_stat_activity (application_name) only wait for a state; none decides it.
#
# Usage: supabase/tests/chess_move_concurrent_test.sh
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
  DB="chess_move_conc_$$"
  createdb -T "${ATTUNE_SRC_DB:-attune_spec3a}" "$DB"
  CLONE=1
fi

A="00000000-0000-0000-0000-0000000c58a1"
B="00000000-0000-0000-0000-0000000c58b1"
REL="00000000-0000-0000-0000-0000000c5801"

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
  ('$A','+15553658801','MoveRaceA'),('$B','+15553658802','MoveRaceB');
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
# As the service role, with no signed-in caller (the chess-move function).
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

# A fresh chess game b made and a joined: active at ply 0, a White (whoever
# accepts is White, Decision 6, 20270113100830).
fresh() { # prints the session id
  local s
  q "UPDATE public.game_sessions SET status = 'abandoned', abandoned_at = now(), current_turn_user_id = NULL WHERE relationship_id = '$REL' AND status IN ('invited','active');
     UPDATE public.game_sessions SET created_at = created_at - interval '2 hours' WHERE relationship_id = '$REL';" >/dev/null
  s=$(player setup "$B" "SELECT public.chess_create_session('$REL', 'move-race-' || gen_random_uuid())->>'session_id';")
  [ -n "$s" ] || fail "fixture: no chess game"
  player setup "$A" "SELECT public.chess_accept_session('$s');" >/dev/null
  [ "$(q "SELECT status || ' ' || chess_ply || ' ' || current_turn_user_id FROM public.game_sessions WHERE id = '$s'")" = "active 0 $A" ] \
    || fail "fixture: the game is not active at ply 0 with a to move"
  echo "$s"
}
E4="SELECT public.chess_apply_move('%s', '$A', 0, 'e2e4', 'e4', 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1', 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq -', NULL);"
D4="SELECT public.chess_apply_move('%s', '$A', 0, 'd2d4', 'd4', 'rnbqkbnr/pppppppp/8/8/3P4/8/PPP1PPPP/RNBQKBNR b KQkq - 0 1', 'rnbqkbnr/pppppppp/8/8/3P4/8/PPP1PPPP/RNBQKBNR b KQkq -', NULL);"
E5="SELECT public.chess_apply_move('%s', '$B', 1, 'e7e5', 'e5', 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2', 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq -', NULL);"
NF3="SELECT public.chess_apply_move('%s', '$A', 2, 'g1f3', 'Nf3', 'rnbqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq - 1 2', 'rnbqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq -', NULL);"
moves() { q "SELECT count(*) || ' ' || coalesce(string_agg(ply || ':' || uci, ',' ORDER BY ply), '') FROM public.chess_moves WHERE session_id = '$1'"; }

for CASE in $CASES; do
  case "$CASE" in
  A)
    # ---- Case A: e2e4 holds the row; d2d4 for the same ply waits on it.
    SES=$(fresh)
    gate 801 "$(waiting move_2)" || fail "case A: the gate never closed"
    server move_1 "$(printf "$E4" "$SES")
SELECT pg_advisory_xact_lock(801);" >"$OUT/a_move_1" 2>&1 & P1=$!
    wait_blocked move_1 || fail "case A: the first move never got under way"
    server move_2 "$(printf "$D4" "$SES")" >"$OUT/a_move_2" 2>&1 & P2=$!
    wait $GATE || fail "case A: the gate errored"
    wait $P1 || fail "case A: the first move errored"
    wait $P2 || fail "case A: the second move errored"
    clean_out "case A"
    grep -q '"existing": false' "$OUT/a_move_1" || fail "case A: the first move was not taken"
    grep -q '"code": "STALE_MOVE"' "$OUT/a_move_2" || fail "case A: the second move did not answer STALE_MOVE"
    [ "$(moves "$SES")" = "1 1:e2e4" ] || fail "case A: moves are $(moves "$SES"), not one e2e4 at ply 1"
    [ "$(q "SELECT chess_ply || ' ' || current_turn_user_id FROM public.game_sessions WHERE id = '$SES'")" = "1 $B" ] \
      || fail "case A: the session is not at ply 1 with b to move"
    echo "chess_move_concurrent: case A PASS"
    clear_out
    ;;
  B)
    # ---- Case B: the same move twice; the second waits, then is the stored one.
    SES=$(fresh)
    gate 802 "$(waiting move_2)" || fail "case B: the gate never closed"
    server move_1 "$(printf "$E4" "$SES")
SELECT pg_advisory_xact_lock(802);" >"$OUT/b_move_1" 2>&1 & P1=$!
    wait_blocked move_1 || fail "case B: the first move never got under way"
    server move_2 "$(printf "$E4" "$SES")" >"$OUT/b_move_2" 2>&1 & P2=$!
    wait $GATE || fail "case B: the gate errored"
    wait $P1 || fail "case B: the first move errored"
    wait $P2 || fail "case B: the second move errored"
    clean_out "case B"
    grep -q '"existing": false' "$OUT/b_move_1" || fail "case B: the first move was not taken"
    grep -q '"existing": true' "$OUT/b_move_2" || fail "case B: the resend did not answer existing true"
    grep -q '"uci": "e2e4"' "$OUT/b_move_2" || fail "case B: the resend's answer is not the stored move"
    [ "$(moves "$SES")" = "1 1:e2e4" ] || fail "case B: moves are $(moves "$SES"), not one e2e4 at ply 1"
    echo "chess_move_concurrent: case B PASS"
    clear_out
    ;;
  C)
    # ---- Case C: b resigns and holds the row; a's move for ply 2 waits on
    # it, then answers GAME_OVER and writes nothing (Review Focus 3).
    SES=$(fresh)
    server setup "$(printf "$E4" "$SES")" >/dev/null
    server setup "$(printf "$E5" "$SES")" >/dev/null
    [ "$(moves "$SES")" = "2 1:e2e4,2:e7e5" ] || fail "case C: fixture moves are $(moves "$SES")"
    gate 803 "$(waiting move_2)" || fail "case C: the gate never closed"
    player resign_1 "$B" "SELECT public.chess_resign('$SES');
SELECT pg_advisory_xact_lock(803);" >"$OUT/c_resign_1" 2>&1 & P1=$!
    wait_blocked resign_1 || fail "case C: the resign never got under way"
    server move_2 "$(printf "$NF3" "$SES")" >"$OUT/c_move_2" 2>&1 & P2=$!
    wait $GATE || fail "case C: the gate errored"
    wait $P1 || fail "case C: the resign errored"
    wait $P2 || fail "case C: the move errored"
    clean_out "case C"
    grep -q '"ok": true' "$OUT/c_resign_1" || fail "case C: the resign was not taken"
    grep -q '"code": "GAME_OVER"' "$OUT/c_move_2" || fail "case C: the move did not answer GAME_OVER"
    [ "$(moves "$SES")" = "2 1:e2e4,2:e7e5" ] || fail "case C: moves are $(moves "$SES"), the move was written"
    [ "$(q "SELECT status || ' ' || chess_result || ' ' || chess_result_reason || ' ' || winner_user_id || ' ' || chess_ply || ' ' || coalesce(current_turn_user_id::text, '-') FROM public.game_sessions WHERE id = '$SES'")" = "completed white resignation $A 2 -" ] \
      || fail "case C: the session is not resigned to a at ply 2"
    [ "$(q "SELECT count(*) FROM public.scheduled_notifications WHERE metadata->>'session_id' = '$SES' AND metadata->>'kind' = 'ended'")" = "1" ] \
      || fail "case C: not exactly one 'ended' push"
    echo "chess_move_concurrent: case C PASS"
    clear_out
    ;;
  *) fail "unknown case $CASE" ;;
  esac
done
