#!/usr/bin/env bash
# Word Hunt's end (word_hunt_end_session, 20261201100040_snakes_word_hunt_rules.sql)
# under two connections, which the single-transaction contracts cannot do.
#
#  Case D: the partner's Join is in flight (uncommitted, holding the session
#          row) when word_hunt_end_session(.., 'invited') runs: the end waits
#          on the row, then answers STATE_CHANGED; the hunt is active, with no
#          attempt.
#  Case E: the partner's Start is in flight (its attempt inserted, the
#          session row held) when word_hunt_end_session(.., 'active') runs:
#          the end waits, then answers GAME_IN_PROGRESS; the hunt is active
#          with the partner's attempt in progress.
#
# Every interleaving is decided by a lock, never by a sleep: the first
# transaction, once it holds the session row, queues behind an advisory lock
# held by a gate connection; the gate lets go only when pg_stat_activity
# shows the second connection waiting on a lock. The polls on
# pg_stat_activity (application_name) only wait for a state; none decides it.
#
# WORD_HUNT_END_FN names the function under test (default
# public.word_hunt_end_session). A name ending in decline_session is called
# with the session id alone. The old word_hunt_decline_session passes both
# cases (it refuses an active hunt outright). The probe the fix round ran:
# with the decline restated as the first draft of 20261201100040 had it (an
# active hunt with no attempt accepted), WORD_HUNT_END_FN=
# public.word_hunt_decline_session fails case D: the hunt the partner
# joined is ended.
# CASES picks the cases to run (default "D E").
#
# Usage: ATTUNE_TEST_DB=<db> supabase/tests/word_hunt_end_concurrent_test.sh
#   (default attune_test). Fixture rows are committed (another connection has
#   to see them) and deleted again on exit, success or failure. A passing run
#   prints only its PASS lines.
set -euo pipefail
export PATH="/opt/homebrew/opt/postgresql@17/bin:$PATH"
DB="${ATTUNE_TEST_DB:-attune_test}"
FN="${WORD_HUNT_END_FN:-public.word_hunt_end_session}"
CASES="${CASES:-D E}"

A="00000000-0000-0000-0000-0000005e1da1"
B="00000000-0000-0000-0000-0000005e1db1"
REL="00000000-0000-0000-0000-0000005e1d01"

q() { psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 -c "$1"; }

cleanup() {
  psql -X -q -d "$DB" -v ON_ERROR_STOP=1 >/dev/null <<SQL
DELETE FROM public.messages WHERE relationship_id = '$REL';
DELETE FROM public.scheduled_notifications WHERE user_id IN ('$A','$B');
DELETE FROM public.session_idempotency_keys
 WHERE session_id IN (SELECT id FROM public.game_sessions WHERE relationship_id = '$REL');
DELETE FROM public.word_hunt_attempts
 WHERE session_id IN (SELECT id FROM public.game_sessions WHERE relationship_id = '$REL');
DELETE FROM public.word_hunt_puzzles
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
  ('$A','+15553657401','HuntRaceA'),('$B','+15553657402','HuntRaceB');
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
# A fresh Word Hunt a made: invited, or active when b accepts.
fresh() { # $1 invited|active; prints the session id
  local s
  q "UPDATE public.word_hunt_attempts SET status = 'timed_out', finished_at = GREATEST(clock_timestamp(), started_at)
      WHERE status = 'in_progress' AND session_id IN (SELECT id FROM public.game_sessions WHERE relationship_id = '$REL');
     UPDATE public.game_sessions SET status = 'abandoned', abandoned_at = now() WHERE relationship_id = '$REL' AND status IN ('invited','active');
     UPDATE public.game_sessions SET created_at = created_at - interval '2 hours' WHERE relationship_id = '$REL';" >/dev/null
  s=$(player setup "$A" "SELECT public.word_hunt_create_session('$REL', 'hunt-end-race-' || gen_random_uuid())->>'session_id';")
  [ -n "$s" ] || fail "fixture: no Word Hunt"
  if [ "$1" = active ]; then
    player setup "$B" "SELECT public.word_hunt_accept_session('$s');" >/dev/null
  fi
  [ "$(q "SELECT status FROM public.game_sessions WHERE id = '$s'")" = "$1" ] || fail "fixture: the hunt is not $1"
  echo "$s"
}
field() { q "SELECT $2 FROM public.game_sessions WHERE id = '$1'"; }
attempts() { q "SELECT coalesce(string_agg(user_id::text || ':' || status, ','), '') FROM public.word_hunt_attempts WHERE session_id = '$1'"; }

for CASE in $CASES; do
  case "$CASE" in
  D)
    # ---- Case D: the Join holds the row; the end ('invited') waits on it.
    SES=$(fresh invited)
    gate 711 "$(waiting end_a)" || fail "case D: the gate never closed"
    player join_b "$B" "SELECT public.word_hunt_accept_session('$SES');
SELECT pg_advisory_xact_lock(711);" >"$OUT/d_join" 2>&1 & PJ=$!
    wait_blocked join_b || fail "case D: the Join never got under way"
    player end_a "$A" "$(end_sql "$SES" invited)" >"$OUT/d_end" 2>&1 & PE=$!
    wait $GATE || fail "case D: the gate errored"
    wait $PJ || fail "case D: the Join errored"
    wait $PE || fail "case D: the end errored"
    clean_out "case D"
    grep -q '"ok": true' "$OUT/d_join" || fail "case D: the Join did not land"
    [ "$(field "$SES" status)" = "active" ] || fail "case D: the hunt the partner joined is $(field "$SES" status), not active"
    [ "$(attempts "$SES")" = "" ] || fail "case D: the joined hunt has attempts"
    if [ "$FN" = public.word_hunt_end_session ]; then
      grep -q '"code": "STATE_CHANGED"' "$OUT/d_end" || fail "case D: the end did not answer STATE_CHANGED"
    fi
    echo "word_hunt_end_concurrent: case D PASS"
    clear_out
    ;;
  E)
    # ---- Case E: b's Start holds the row (attempt inserted); the end ('active') waits.
    SES=$(fresh active)
    gate 712 "$(waiting end_a)" || fail "case E: the gate never closed"
    player start_b "$B" "SELECT public.word_hunt_start('$SES') ? 'error';
SELECT pg_advisory_xact_lock(712);" >"$OUT/e_start" 2>&1 & PS=$!
    wait_blocked start_b || fail "case E: the Start never got under way"
    player end_a "$A" "$(end_sql "$SES" active)" >"$OUT/e_end" 2>&1 & PE=$!
    wait $GATE || fail "case E: the gate errored"
    wait $PS || fail "case E: the Start errored"
    wait $PE || fail "case E: the end errored"
    clean_out "case E"
    [ "$(head -1 "$OUT/e_start")" = "f" ] || fail "case E: the Start was refused"
    grep -q '"code": "GAME_IN_PROGRESS"' "$OUT/e_end" || fail "case E: the end did not answer GAME_IN_PROGRESS"
    [ "$(field "$SES" status)" = "active" ] || fail "case E: the hunt is $(field "$SES" status), not active"
    [ "$(attempts "$SES")" = "$B:in_progress" ] || fail "case E: the partner's attempt is '$(attempts "$SES")', not in progress"
    echo "word_hunt_end_concurrent: case E PASS"
    clear_out
    ;;
  *) fail "unknown case $CASE" ;;
  esac
done
