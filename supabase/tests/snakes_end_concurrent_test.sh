#!/usr/bin/env bash
# Snakes and Ladders' end (20261201100040_snakes_word_hunt_rules.sql) under
# two connections, which the single-transaction contracts cannot do.
#
#  Case A: the partner's Join is in flight (uncommitted, holding the session
#          row) when snakes_end_session(.., 'invited') runs: the end waits on
#          the row, then answers STATE_CHANGED; the game is active, the
#          joiner holding the opening roll.
#  Case B: the end holds the row when the Join starts: the Join waits, then
#          is refused (SESSION_EXPIRED); the game is abandoned, by its user.
#  Case C: a winning roll's own session update (status 'completed',
#          winner_user_id, made by hand under SELECT ... FOR UPDATE, as
#          snakes_roll_die makes it) is in flight when
#          snakes_end_session(.., 'active') runs: the end waits, then answers
#          STATE_CHANGED; the game is completed with its winner.
#  Case F: two ends at once on one active game (a's holds the row, b's
#          waits on it): a's answers existing false, b's existing true; the
#          game is abandoned once, at a's time, by its user.
#
# Every interleaving is decided by a lock, never by a sleep: the first
# transaction, once it holds the session row, queues behind an advisory lock
# held by a gate connection; the gate lets go only when pg_stat_activity
# shows the second connection waiting on a lock. The polls on
# pg_stat_activity (application_name) only wait for a state; none decides it.
#
# SNAKES_END_FN names the function under test (default
# public.snakes_end_session). A name ending in decline_session is called
# with the session id alone, so the old function can be put in its place:
#   SNAKES_END_FN=public.snakes_decline_session  -> case A fails (the old
#   decline ends the game the partner just joined). Cases B and C pass under
#   it: after its wait, the old decline's FOR UPDATE reads the committed row
#   (completed) and its own guard answers {ok, existing: true}, so a finished
#   game is never abandoned; case C then checks only the game, not the answer.
# CASES picks the cases to run (default "A B C F").
#
# Usage: ATTUNE_TEST_DB=<db> supabase/tests/snakes_end_concurrent_test.sh
#   (default attune_test). Fixture rows are committed (another connection has
#   to see them) and deleted again on exit, success or failure. A passing run
#   prints only its PASS lines.
set -euo pipefail
export PATH="/opt/homebrew/opt/postgresql@17/bin:$PATH"
DB="${ATTUNE_TEST_DB:-attune_test}"
FN="${SNAKES_END_FN:-public.snakes_end_session}"
CASES="${CASES:-A B C F}"

A="00000000-0000-0000-0000-0000005e0da1"
B="00000000-0000-0000-0000-0000005e0db1"
REL="00000000-0000-0000-0000-0000005e0d01"

q() { psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 -c "$1"; }

cleanup() {
  psql -X -q -d "$DB" -v ON_ERROR_STOP=1 >/dev/null <<SQL
DELETE FROM public.messages WHERE relationship_id = '$REL';
DELETE FROM public.scheduled_notifications WHERE user_id IN ('$A','$B');
DELETE FROM public.session_idempotency_keys
 WHERE session_id IN (SELECT id FROM public.game_sessions WHERE relationship_id = '$REL');
DELETE FROM public.game_session_rounds
 WHERE session_id IN (SELECT id FROM public.game_sessions WHERE relationship_id = '$REL');
DELETE FROM public.game_sessions WHERE relationship_id = '$REL';
DELETE FROM public.relationships WHERE id = '$REL';
DELETE FROM public.users WHERE id IN ('$A','$B');
DELETE FROM auth.users WHERE id IN ('$A','$B');
SQL
}
OUT=$(mktemp -d)
: "${OUT:?}"
clear_out() { rm -f "${OUT:?}"/*; }
trap 'kill $(jobs -p) 2>/dev/null || true; wait 2>/dev/null || true; cleanup; rm -rf "${OUT:?}"' EXIT
cleanup

psql -X -q -d "$DB" -v ON_ERROR_STOP=1 >/dev/null <<SQL
INSERT INTO auth.users (id) VALUES ('$A'),('$B');
INSERT INTO public.users (id, phone, display_name) VALUES
  ('$A','+15553657301','EndRaceA'),('$B','+15553657302','EndRaceB');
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
# As the table owner, with a caller set (the winning roll's update by hand).
owner_as() { # $1 app name, $2 user, $3 sql (inside one transaction)
  PGAPPNAME="$1" psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 <<SQL
BEGIN;
SELECT set_config('request.jwt.claims', json_build_object('sub','$2','role','authenticated')::text, true) \gset ignored_
$3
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

# The end under test, for session $1 drawn as state $2.
end_sql() { # $1 session, $2 expected status
  case "$FN" in
    *decline_session) echo "SELECT $FN('$1');" ;;
    *) echo "SELECT $FN('$1', '$2');" ;;
  esac
}
# A fresh Snakes and Ladders game a made: invited, or active when b joins.
fresh() { # $1 invited|active; prints the session id
  local s
  q "UPDATE public.game_sessions SET status = 'abandoned', abandoned_at = now() WHERE relationship_id = '$REL' AND status IN ('invited','active');
     UPDATE public.game_sessions SET created_at = created_at - interval '2 hours' WHERE relationship_id = '$REL';" >/dev/null
  s=$(player setup "$A" "SELECT public.snakes_create_session('$REL', 'end-race-' || gen_random_uuid())->>'session_id';")
  [ -n "$s" ] || fail "fixture: no Snakes and Ladders game"
  if [ "$1" = active ]; then
    player setup "$B" "SELECT public.snakes_accept_session('$s');" >/dev/null
  fi
  [ "$(q "SELECT status FROM public.game_sessions WHERE id = '$s'")" = "$1" ] || fail "fixture: the game is not $1"
  echo "$s"
}
field() { q "SELECT $2 FROM public.game_sessions WHERE id = '$1'"; }

for CASE in $CASES; do
  case "$CASE" in
  A)
    # ---- Case A: the Join holds the row; the end ('invited') waits on it.
    SES=$(fresh invited)
    gate 701 "$(waiting end_a)" || fail "case A: the gate never closed"
    player join_b "$B" "SELECT public.snakes_accept_session('$SES');
SELECT pg_advisory_xact_lock(701);" >"$OUT/a_join" 2>&1 & PJ=$!
    wait_blocked join_b || fail "case A: the Join never got under way"
    player end_a "$A" "$(end_sql "$SES" invited)" >"$OUT/a_end" 2>&1 & PE=$!
    wait $GATE || fail "case A: the gate errored"
    wait $PJ || fail "case A: the Join errored"
    wait $PE || fail "case A: the end errored"
    clean_out "case A"
    [ "$(field "$SES" status)" = "active" ] || fail "case A: the game the partner joined is $(field "$SES" status), not active"
    [ "$(field "$SES" current_turn_user_id)" = "$B" ] || fail "case A: the joiner does not hold the opening roll"
    grep -q '"code": "STATE_CHANGED"' "$OUT/a_end" || fail "case A: the end did not answer STATE_CHANGED"
    echo "snakes_end_concurrent: case A PASS"
    clear_out
    ;;
  B)
    # ---- Case B: the end ('invited') holds the row; the Join waits on it.
    SES=$(fresh invited)
    gate 702 "$(waiting join_b)" || fail "case B: the gate never closed"
    player end_a "$A" "$(end_sql "$SES" invited)
SELECT pg_advisory_xact_lock(702);" >"$OUT/b_end" 2>&1 & PE=$!
    wait_blocked end_a || fail "case B: the end never got under way"
    player join_b "$B" "SELECT public.snakes_accept_session('$SES');" >"$OUT/b_join" 2>&1 & PJ=$!
    wait $GATE || fail "case B: the gate errored"
    wait $PE || fail "case B: the end errored"
    wait $PJ || fail "case B: the Join errored"
    clean_out "case B"
    grep -q '"existing": false' "$OUT/b_end" || fail "case B: the end did not end the invitation"
    grep -q '"code": "SESSION_EXPIRED"' "$OUT/b_join" || fail "case B: the Join was not refused"
    [ "$(field "$SES" status)" = "abandoned" ] || fail "case B: the game is $(field "$SES" status), not abandoned"
    [ "$(field "$SES" current_turn_user_id)" = "" ] || fail "case B: the ended game still has a turn"
    if [ "$FN" = public.snakes_end_session ]; then
      [ "$(field "$SES" abandon_reason)" = "user_initiated" ] || fail "case B: the end wrote no reason"
    fi
    echo "snakes_end_concurrent: case B PASS"
    clear_out
    ;;
  C)
    # ---- Case C: the winning roll's update holds the row; the end ('active') waits.
    SES=$(fresh active)
    gate 703 "$(waiting end_a)" || fail "case C: the gate never closed"
    owner_as win_b "$B" "SELECT 1 FROM public.game_sessions WHERE id = '$SES' FOR UPDATE;
UPDATE public.game_sessions
   SET status = 'completed', completed_at = now(), winner_user_id = '$B',
       current_turn_user_id = NULL, board_position_b = 100
 WHERE id = '$SES';
SELECT pg_advisory_xact_lock(703);" >"$OUT/c_win" 2>&1 & PW=$!
    wait_blocked win_b || fail "case C: the winning roll never got under way"
    player end_a "$A" "$(end_sql "$SES" active)" >"$OUT/c_end" 2>&1 & PE=$!
    wait $GATE || fail "case C: the gate errored"
    wait $PW || fail "case C: the winning roll errored"
    wait $PE || fail "case C: the end errored"
    clean_out "case C"
    if [ "$FN" = public.snakes_end_session ]; then
      grep -q '"code": "STATE_CHANGED"' "$OUT/c_end" || fail "case C: the end did not answer STATE_CHANGED"
    fi
    [ "$(field "$SES" status)" = "completed" ] || fail "case C: the finished game is $(field "$SES" status), not completed"
    [ "$(field "$SES" winner_user_id)" = "$B" ] || fail "case C: the finished game lost its winner"
    echo "snakes_end_concurrent: case C PASS"
    clear_out
    ;;
  F)
    # ---- Case F: two ends at once; a's holds the row, b's waits on it.
    SES=$(fresh active)
    gate 704 "$(waiting end_b)" || fail "case F: the gate never closed"
    player end_a "$A" "$(end_sql "$SES" active)
SELECT 'at ' || now()::text;
SELECT pg_advisory_xact_lock(704);" >"$OUT/f_end_a" 2>&1 & PA=$!
    wait_blocked end_a || fail "case F: a's end never got under way"
    player end_b "$B" "$(end_sql "$SES" active)" >"$OUT/f_end_b" 2>&1 & PB=$!
    wait $GATE || fail "case F: the gate errored"
    wait $PA || fail "case F: a's end errored"
    wait $PB || fail "case F: b's end errored"
    clean_out "case F"
    grep -q '"existing": false' "$OUT/f_end_a" || fail "case F: the first end did not end the game"
    grep -q '"existing": true' "$OUT/f_end_b" || fail "case F: the second end did not answer existing true"
    [ "$(field "$SES" status)" = "abandoned" ] || fail "case F: the game is $(field "$SES" status), not abandoned"
    [ "at $(field "$SES" abandoned_at)" = "$(grep '^at ' "$OUT/f_end_a")" ] \
      || fail "case F: the game was abandoned again, not once at the first end's time"
    if [ "$FN" = public.snakes_end_session ]; then
      [ "$(field "$SES" abandon_reason)" = "user_initiated" ] || fail "case F: the end wrote no reason"
    fi
    echo "snakes_end_concurrent: case F PASS"
    clear_out
    ;;
  *) fail "unknown case $CASE" ;;
  esac
done
