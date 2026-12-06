#!/usr/bin/env bash
# The game push (20261201100020_game_turn_push.sql and
# 20261201100030_game_turn_push_answers.sql) under two or three connections,
# which the single-transaction contracts cannot do.
#
#  Case A: This or That, the two first picks of a round committed at once.
#          A1 forces the interleaving (the first pick's transaction is held
#          open while the second starts, which must wait); A2 starts both
#          together, five times over. Every time: both picks land, the round
#          is revealed, neither transaction fails or deadlocks, and at most
#          one game_turn push is pending per recipient -- none for the player
#          who picked last, and only the next card's chooser (user_a) can
#          hold one.
#  Case B: 36 Questions, the two answers to one question committed at once.
#          B1 forced, B2 together five times. Every time: both answers land,
#          neither fails or deadlocks, exactly one push is pending, for the
#          player who answered first, and none for the one who answered last.
#  Case C: 36 Questions, the skip against the partner's fresh answer. The
#          skip locks the session, then the round; an answer's foreign key
#          takes KEY SHARE on the round. A third connection holds the round
#          (FOR NO KEY UPDATE, which a KEY SHARE does not wait for) so the
#          skip is paused between its two locks; the partner's answer then
#          starts. It must wait on the session BEFORE it takes the round
#          (game_push_lock_on_thirty_six_answer), so that when the holder lets
#          go the skip completes and the answer lands on the new question.
#          Without that order: a cycle, which the push's lock_timeout turns
#          into a WARNING, a lost push and a skip refused as partner_answered.
#  Case D: Truth or Dare, the answer that completes a card against the
#          partner's Leave (D1) and against the expiry sweep (D2). The submit
#          locks the round, then (game_push_lock_on_round_answer) the session,
#          then the chat card; the Leave and the sweep lock the session, then
#          the queue, then the card. A third connection holds the card so both
#          are under way at once. Both land, no warning.
#          D3 is the safety valve alone: the order trigger is dropped for the
#          case (restored after it, and on exit). The orders are then
#          opposite, and the submit's wait for the session inside push code
#          gives up at the push functions' lock_timeout, well before the
#          deadlock detector could pick the Leave. Both land; at most a
#          WARNING; no error.
#  Case E: a lock push code cannot have (the session held past the valve):
#          a fresh 36 Questions answer and a Truth or Dare submit both land,
#          with WARNINGs and without their push, while the holder still holds
#          the session (the lock-only triggers' handlers).
#  Case F: 36 Questions' mark_thirty_six_round_complete never waits on the
#          session (the round trigger does nothing for 36 Questions): with the
#          session held it lands at once, with no warning.
#  Case G: Task 1's lock on its own: two direct game_queue_turn_push calls for
#          one recipient from two connections (as the table owner; nothing
#          else holds the session) leave exactly one pending row.
#  Case H: the valve measured: game_cancel_turn_push and game_queue_turn_push
#          called while the session is held give up with 55P03 after about
#          their lock_timeout, and the caller's own lock_timeout is what it
#          was afterwards.
#  Case I: the result seen (20261201100070) while the session is held past
#          the valve: game_result_seen, called by the recipient as the phone
#          calls it, fails with 55P03 after about its lock_timeout and the
#          'ended' row stays pending (the push is sent). A row already
#          claimed by the worker ('processing') is not touched by the call;
#          the same row pending again is cancelled by it (the control).
#
# A wait that must stay short (inside push code, under its lock_timeout) is
# released by a gate: a connection holding an advisory lock that the paused
# transaction queues behind, let go the moment pg_stat_activity shows the
# other connection waiting -- no fixed sleep decides those interleavings.
# The other forced cases poll pg_stat_activity on application_name.
#
# Usage: [VERBOSE=1] ATTUNE_TEST_DB=<db> supabase/tests/game_turn_push_concurrent_test.sh
#   (default attune_test). Fixture rows are committed (another connection has
#   to see them) and deleted again on exit, success or failure.
set -euo pipefail
export PATH="/opt/homebrew/opt/postgresql@17/bin:$PATH"
DB="${ATTUNE_TEST_DB:-attune_test}"
# VERBOSE=1 also prints the warnings a case allows and case H's timings.
VERBOSE="${VERBOSE:-0}"

A="00000000-0000-0000-0000-0000005c0ca1"
B="00000000-0000-0000-0000-0000005c0cb1"
REL="00000000-0000-0000-0000-0000005c0c01"
JOURNEY="00000000-0000-0000-0000-0000005c0c02"

q() { psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 -c "$1"; }

cleanup() {
  psql -X -q -d "$DB" -v ON_ERROR_STOP=1 >/dev/null <<SQL
DELETE FROM public.messages WHERE relationship_id = '$REL';
DELETE FROM public.scheduled_notifications WHERE user_id IN ('$A','$B');
DELETE FROM public.game_questions_seen WHERE relationship_id = '$REL';
DELETE FROM public.truth_answer_safety_outbox WHERE relationship_id = '$REL';
DELETE FROM public.thirty_six_questions_seen WHERE relationship_id = '$REL';
DELETE FROM public.session_idempotency_keys
 WHERE session_id IN (SELECT id FROM public.game_sessions WHERE relationship_id = '$REL');
DELETE FROM public.game_sessions WHERE relationship_id = '$REL';
DELETE FROM public.thirty_six_question_journeys WHERE relationship_id = '$REL';
DELETE FROM public.relationships WHERE id = '$REL';
DELETE FROM public.users WHERE id IN ('$A','$B');
DELETE FROM auth.users WHERE id IN ('$A','$B');
SQL
}
restore_order_trigger() {
  psql -X -q -d "$DB" -v ON_ERROR_STOP=1 >/dev/null <<SQL
SET client_min_messages = warning;
DROP TRIGGER IF EXISTS game_push_lock_on_round_answer ON public.game_session_rounds;
CREATE TRIGGER game_push_lock_on_round_answer
  BEFORE UPDATE OF answer_a, answer_b, both_answered ON public.game_session_rounds
  FOR EACH ROW WHEN (OLD.answer_a IS DISTINCT FROM NEW.answer_a
     OR OLD.answer_b IS DISTINCT FROM NEW.answer_b
     OR OLD.both_answered IS DISTINCT FROM NEW.both_answered)
  EXECUTE FUNCTION public.game_push_lock_on_round_answer();
SQL
}
ORDER_DROPPED=0
OUT=$(mktemp -d)
: "${OUT:?}"
clear_out() { rm -f "${OUT:?}"/*; }
trap 'kill $(jobs -p) 2>/dev/null || true; wait 2>/dev/null || true; if [ "$ORDER_DROPPED" = 1 ]; then restore_order_trigger; fi; cleanup; rm -rf "${OUT:?}"' EXIT
cleanup

psql -X -q -d "$DB" -v ON_ERROR_STOP=1 >/dev/null <<SQL
INSERT INTO auth.users (id) VALUES ('$A'),('$B');
INSERT INTO public.users (id, phone, display_name) VALUES
  ('$A','+15553656201','RaceA'),('$B','+15553656202','RaceB');
INSERT INTO public.relationships (id, user_a, user_b, status) VALUES ('$REL','$A','$B','active');
INSERT INTO public.thirty_six_question_journeys (id, relationship_id) VALUES ('$JOURNEY','$REL');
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
# As the table owner, with a caller set (the push functions are not granted
# to any client).
owner_as() { # $1 app name, $2 user, $3 sql (inside one transaction)
  PGAPPNAME="$1" psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 <<SQL
BEGIN;
SELECT set_config('request.jwt.claims', json_build_object('sub','$2','role','authenticated')::text, true) \gset ignored_
$3
COMMIT;
SQL
}

wait_for() { # $1 app name, $2 asleep|blocked
  local cond
  case "$2" in
    asleep) cond="query LIKE '%pg_sleep%' AND state = 'active'" ;;
    blocked) cond="wait_event_type = 'Lock'" ;;
  esac
  for _ in $(seq 1 100); do
    [ "$(q "SELECT count(*) FROM pg_stat_activity WHERE datname = current_database() AND application_name = '$1' AND $cond")" = "1" ] && return 0
    sleep 0.1
  done
  return 1
}
still_asleep() { # $1 app name
  [ "$(q "SELECT count(*) FROM pg_stat_activity WHERE datname = current_database() AND application_name = '$1' AND query LIKE '%pg_sleep%' AND state = 'active'")" = "1" ]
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

pending() { # $1 session, $2 user: pending game_turn rows
  q "SELECT count(*) FROM public.scheduled_notifications WHERE status = 'pending' AND metadata->>'type' = 'game_turn' AND metadata->>'session_id' = '$1' AND user_id = '$2'"
}
# Neither connection's output may carry an error, a deadlock or the push's
# own WARNING (a push that failed quietly is still a failure here).
clean_out() { # $1 case label
  if grep -E -i -q "error|deadlock|warning" "$OUT"/* 2>/dev/null; then fail "$1: a connection reported an error or warning"; fi
}
# Errors and deadlocks fail the case; the push's own WARNINGs are allowed.
no_errors() { # $1 case label
  if grep -E -i -q "error|deadlock" "$OUT"/* 2>/dev/null; then fail "$1: a connection reported an error"; fi
}

# ---- This or That fixtures
tot_fresh() { # prints "session round1"
  local s r
  q "UPDATE public.game_sessions SET status = 'abandoned' WHERE relationship_id = '$REL' AND status IN ('invited','active');
     UPDATE public.game_sessions SET created_at = created_at - interval '2 hours' WHERE relationship_id = '$REL';" >/dev/null
  s=$(player tot_setup "$A" "SELECT public.create_this_or_that_session('$REL', 'playful', 'race-' || gen_random_uuid())->>'id';")
  player tot_setup "$B" "SELECT public.accept_this_or_that_session('$s', false, NULL);" >/dev/null
  r=$(q "SELECT id FROM public.game_session_rounds WHERE session_id = '$s' AND round_number = 1")
  [ -n "$s" ] && [ -n "$r" ] || fail "fixture: no This or That game"
  echo "$s $r"
}
tot_check() { # $1 label, $2 session, $3 round
  [ "$(q "SELECT both_answered FROM public.game_session_rounds WHERE id = '$3'")" = "t" ] \
    || fail "$1: the round is not revealed after both picks"
  [ "$(q "SELECT count(*) FROM public.this_or_that_round_answers WHERE round_id = '$3'")" = "2" ] \
    || fail "$1: the two picks did not both land"
  [ "$(pending "$2" "$A")" -le 1 ] && [ "$(pending "$2" "$B")" -le 1 ] \
    || fail "$1: more than one pending push for one recipient (a $(pending "$2" "$A"), b $(pending "$2" "$B"))"
  [ "$(pending "$2" "$B")" = "0" ] \
    || fail "$1: a push is pending for b, who is not the next card's chooser"
  clean_out "$1"
}

# ---- Case A1: forced. a's pick is held open; b's waits, then commits.
# (b waits in submit_this_or_that_answer's own first lock, outside push code.)
read -r SES RND <<<"$(tot_fresh)"
player tot_a "$A" "SELECT public.submit_this_or_that_answer('$RND', 'a');
SELECT pg_sleep(2);" >"$OUT/a1_a" 2>&1 & PA=$!
wait_for tot_a asleep || fail "case A1: a's pick never got under way"
player tot_b "$B" "SELECT public.submit_this_or_that_answer('$RND', 'b');" >"$OUT/a1_b" 2>&1 & PB=$!
wait_for tot_b blocked || fail "case A1: b's pick did not wait for a's open pick"
wait $PA || fail "case A1: a's pick errored"
wait $PB || fail "case A1: b's pick errored"
tot_check "case A1" "$SES" "$RND"
# b picked last: the round is complete and a (user_a) chooses round 2.
[ "$(pending "$SES" "$A")" = "1" ] || fail "case A1: the chooser (a) has $(pending "$SES" "$A") pending pushes, expected one"
clear_out

# ---- Case A2: together, five times.
for i in 1 2 3 4 5; do
  read -r SES RND <<<"$(tot_fresh)"
  player tot_a "$A" "SELECT public.submit_this_or_that_answer('$RND', 'a');" >"$OUT/a2_a" 2>&1 & PA=$!
  player tot_b "$B" "SELECT public.submit_this_or_that_answer('$RND', 'b');" >"$OUT/a2_b" 2>&1 & PB=$!
  wait $PA || fail "case A2 ($i): a's pick errored"
  wait $PB || fail "case A2 ($i): b's pick errored"
  tot_check "case A2 ($i)" "$SES" "$RND"
  clear_out
done

# ---- 36 Questions fixtures
tsq_fresh() { # prints "session round1"
  local s r
  q "UPDATE public.game_sessions SET status = 'abandoned' WHERE relationship_id = '$REL' AND status IN ('invited','active');" >/dev/null
  s=$(q "INSERT INTO public.game_sessions (relationship_id, initiator_id, game_type, status, journey_id, chapter, total_rounds, current_round)
         VALUES ('$REL','$A','36_questions','active','$JOURNEY',1,12,1) RETURNING id")
  r=$(q "INSERT INTO public.game_session_rounds (session_id, round_number, canonical_question_id, question_text_snapshot)
         SELECT '$s', 1, c.id, t.question_text FROM public.thirty_six_questions_canonical c
         JOIN public.thirty_six_questions_translations t ON t.canonical_id = c.id AND t.locale = 'en'
         WHERE c.chapter = 1 AND c.intensity_order = 1 RETURNING id")
  echo "$s $r"
}
answers() { q "SELECT count(*) FROM public.thirty_six_question_answers WHERE round_id = '$1'"; }
tsq_check() { # $1 label, $2 session, $3 round, $4 who answered first, $5 who answered last
  [ "$(answers "$3")" = "2" ] || fail "$1: the two answers did not both land"
  [ "$(pending "$2" "$4")" = "1" ] || fail "$1: the first to answer has $(pending "$2" "$4") pending pushes, expected one"
  [ "$(pending "$2" "$5")" = "0" ] || fail "$1: the last to answer has $(pending "$2" "$5") pending pushes, expected none"
  clean_out "$1"
}

# ---- Case B1: forced. a's answer is held open until b's is waiting on it.
read -r SES RND <<<"$(tsq_fresh)"
gate 501 "$(waiting ts_b)" || fail "case B1: the gate never closed"
player ts_a "$A" "INSERT INTO public.thirty_six_question_answers (round_id, user_id, answer_text) VALUES ('$RND','$A','a, first');
SELECT pg_advisory_xact_lock(501);" >"$OUT/b1_a" 2>&1 & PA=$!
wait_for ts_a blocked || fail "case B1: a's answer never got under way"
player ts_b "$B" "INSERT INTO public.thirty_six_question_answers (round_id, user_id, answer_text) VALUES ('$RND','$B','b, second');" \
  >"$OUT/b1_b" 2>&1 & PB=$!
wait $GATE || fail "case B1: the gate errored"
wait $PA || fail "case B1: a's answer errored"
wait $PB || fail "case B1: b's answer errored"
tsq_check "case B1" "$SES" "$RND" "$A" "$B"
clear_out

# ---- Case B2: together, five times.
for i in 1 2 3 4 5; do
  read -r SES RND <<<"$(tsq_fresh)"
  player ts_a "$A" "INSERT INTO public.thirty_six_question_answers (round_id, user_id, answer_text) VALUES ('$RND','$A','a');" >"$OUT/b2_a" 2>&1 & PA=$!
  player ts_b "$B" "INSERT INTO public.thirty_six_question_answers (round_id, user_id, answer_text) VALUES ('$RND','$B','b');" >"$OUT/b2_b" 2>&1 & PB=$!
  wait $PA || fail "case B2 ($i): a's answer errored"
  wait $PB || fail "case B2 ($i): b's answer errored"
  [ "$(answers "$RND")" = "2" ] || fail "case B2 ($i): the two answers did not both land"
  [ $(( $(pending "$SES" "$A") + $(pending "$SES" "$B") )) = "1" ] \
    || fail "case B2 ($i): $(pending "$SES" "$A") + $(pending "$SES" "$B") pending pushes, expected exactly one"
  clean_out "case B2 ($i)"
  clear_out
done

# ---- Case C: the skip, paused between its two locks, against b's fresh answer.
read -r SES RND <<<"$(tsq_fresh)"
gate 502 "$(waiting ts_b)" || fail "case C: the gate never closed"
PGAPPNAME=ts_holder psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 >"$OUT/c_holder" 2>&1 <<SQL & HC=$!
BEGIN;
SELECT 1 FROM public.game_session_rounds WHERE id = '$RND' FOR NO KEY UPDATE;
SELECT pg_advisory_xact_lock(502);
COMMIT;
SQL
wait_for ts_holder blocked || fail "case C: the holder never got under way"
player ts_skip "$A" "SELECT * FROM public.replace_thirty_six_question('$SES','$RND','en');" >"$OUT/c_skip" 2>&1 & SC=$!
wait_for ts_skip blocked || fail "case C: the skip did not reach its lock on the round"
player ts_b "$B" "INSERT INTO public.thirty_six_question_answers (round_id, user_id, answer_text) VALUES ('$RND','$B','b, during the skip');" \
  >"$OUT/c_answer" 2>&1 & PC=$!
wait $GATE || fail "case C: the gate errored"
wait $HC || fail "case C: the holder errored"
wait $SC || fail "case C: the skip failed (the answer took the round before the session?)"
wait $PC || fail "case C: b's answer errored"
clean_out "case C"
[ "$(q "SELECT skips_used FROM public.game_sessions WHERE id = '$SES'")" = "1" ] \
  || fail "case C: the skip did not replace the question"
[ "$(q "SELECT c.intensity_order FROM public.game_session_rounds r JOIN public.thirty_six_questions_canonical c ON c.id = r.canonical_question_id WHERE r.id = '$RND'")" = "2" ] \
  || fail "case C: the round is not on the new question"
[ "$(q "SELECT answer_text FROM public.thirty_six_question_answers WHERE round_id = '$RND' AND user_id = '$B'")" = "b, during the skip" ] \
  || fail "case C: b's answer did not land"
[ "$(pending "$SES" "$A")" = "1" ] || fail "case C: b's answer queued $(pending "$SES" "$A") pushes for a, expected one"
clear_out

# ---- Truth or Dare fixtures
tod_fresh() { # $1 days old; prints "session round1" (a's card, not yet answered)
  local s r
  q "UPDATE public.game_sessions SET status = 'abandoned' WHERE relationship_id = '$REL' AND status IN ('invited','active');" >/dev/null
  s=$(q "INSERT INTO public.game_sessions (relationship_id, initiator_id, game_type, tone, status, total_rounds, current_round, created_at, started_at)
         VALUES ('$REL','$A','truth_or_dare','playful','active',5,1, now() - interval '$1 days', now() - interval '$1 days') RETURNING id")
  r=$(q "INSERT INTO public.game_session_rounds (session_id, round_number, active_partner_id, created_at)
         VALUES ('$s', 1, '$A', now() - interval '$1 days') RETURNING id")
  [ "$(q "SELECT count(*) FROM public.messages WHERE game_session_id = '$s'")" = "1" ] || fail "fixture: the Truth or Dare game has no chat card"
  echo "$s $r"
}
# Holds the game's chat card until the gate opens.
card_holder() { # $1 session, $2 gate key
  PGAPPNAME=card_holder psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 >"$OUT/card_holder" 2>&1 <<SQL &
BEGIN;
SELECT 1 FROM public.messages WHERE game_session_id = '$1' FOR UPDATE;
SELECT pg_advisory_xact_lock($2);
COMMIT;
SQL
  HOLDER=$!
  wait_for card_holder blocked || fail "the card holder never got under way"
}
tod_case() { # $1 label, $2 gate key, $3 ender (leave|sweep), $4 warnings (none|allowed)
  local ses rnd days=0
  [ "$3" = sweep ] && days=8
  read -r ses rnd <<<"$(tod_fresh "$days")"
  gate "$2" "$(waiting tod_a) AND $(waiting tod_end)" || fail "$1: the gate never closed"
  card_holder "$ses" "$2"
  player tod_a "$A" "SELECT public.submit_truth_or_dare_answer('$rnd', 'Done.');" >"$OUT/submit" 2>&1 & PA=$!
  wait_for tod_a blocked || fail "$1: the submit never got under way"
  if [ "$3" = leave ]; then
    player tod_end "$B" "UPDATE public.game_sessions SET status = 'abandoned', abandoned_at = now() WHERE id = '$ses';" >"$OUT/end" 2>&1 & PE=$!
  else
    PGAPPNAME=tod_end psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 -c "SELECT public.expire_stale_session_games();" >"$OUT/end" 2>&1 & PE=$!
  fi
  wait $GATE || fail "$1: the gate errored"
  wait $HOLDER || fail "$1: the card holder errored"
  wait $PA || fail "$1: the submit failed"
  wait $PE || fail "$1: the $3 failed"
  if [ "$4" = none ]; then clean_out "$1"; else no_errors "$1"; fi
  [ "$(q "SELECT both_answered FROM public.game_session_rounds WHERE id = '$rnd'")" = "t" ] || fail "$1: the answer did not land"
  [ "$(q "SELECT status FROM public.game_sessions WHERE id = '$ses'")" = "abandoned" ] || fail "$1: the $3 did not land"
  [ "$(( $(pending "$ses" "$A") + $(pending "$ses" "$B") ))" = "0" ] || fail "$1: a push is pending for an abandoned game"
  if [ "$VERBOSE" = 1 ]; then grep -h "WARNING" "$OUT"/* 2>/dev/null | sed "s|^|  $1: |" || true; fi
  clear_out
}

# ---- Case G: two direct helper calls; the helper's own lock serialises them.
read -r SES RND <<<"$(tod_fresh 0)"
gate 506 "$(waiting g_two)" || fail "case G: the gate never closed"
owner_as g_one "$A" "SELECT public.game_queue_turn_push('$SES', '$B', 'turn');
SELECT pg_advisory_xact_lock(506);" >"$OUT/g_one" 2>&1 & P1=$!
wait_for g_one blocked || fail "case G: the first call never got under way"
owner_as g_two "$A" "SELECT public.game_queue_turn_push('$SES', '$B', 'turn');" >"$OUT/g_two" 2>&1 & P2=$!
wait $GATE || fail "case G: the gate errored"
wait $P1 || fail "case G: the first call failed"
wait $P2 || fail "case G: the second call failed"
clean_out "case G"
[ "$(pending "$SES" "$B")" = "1" ] || fail "case G: two helper calls left $(pending "$SES" "$B") pending pushes for one recipient"
clear_out

# ---- Case D1, D2: in order.
tod_case "case D1 (submit vs Leave)" 503 leave none
tod_case "case D2 (submit vs the sweep)" 504 sweep none

# ---- Case D3: the valve alone (the order trigger dropped for the case).
ORDER_DROPPED=1
q "DROP TRIGGER game_push_lock_on_round_answer ON public.game_session_rounds" >/dev/null
tod_case "case D3 (submit vs Leave, order trigger dropped)" 505 leave allowed
restore_order_trigger; ORDER_DROPPED=0
[ "$(q "SELECT count(*) FROM pg_trigger WHERE tgname = 'game_push_lock_on_round_answer'")" = "1" ] || fail "case D3: the order trigger was not restored"

# ---- Case E: the session held past the valve; the answer and the submit land.
read -r TSES TRND <<<"$(tod_fresh 0)"
read -r SES RND <<<"$(tsq_fresh)"
q "UPDATE public.game_sessions SET status = 'active' WHERE id = '$TSES'" >/dev/null
PGAPPNAME=e_holder psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 >"$OUT/e_holder" 2>&1 <<SQL & HE=$!
BEGIN;
-- As a session UPDATE holds it (an insert that references the session,
-- such as the card's trail message, does not wait for this mode).
SELECT 1 FROM public.game_sessions WHERE id IN ('$SES', '$TSES') FOR NO KEY UPDATE;
SELECT pg_sleep(4);
COMMIT;
SQL
wait_for e_holder asleep || fail "case E: the holder never got under way"
player e_b "$B" "INSERT INTO public.thirty_six_question_answers (round_id, user_id, answer_text) VALUES ('$RND','$B','b, session held');" >"$OUT/e_answer" 2>&1 & PEA=$!
player e_a "$A" "SELECT public.submit_truth_or_dare_answer('$TRND', 'Done.');" >"$OUT/e_submit" 2>&1 & PES=$!
wait $PEA || fail "case E: the answer failed while push code could not have the session"
wait $PES || fail "case E: the submit failed while push code could not have the session"
still_asleep e_holder || fail "case E: the writes waited for the holder instead of giving up the push"
no_errors "case E"
grep -q "game_push_lock_on_thirty_six_answer: canceling statement due to lock timeout" "$OUT/e_answer" \
  || fail "case E: the 36 Questions lock trigger did not give up (no warning)"
grep -q "game_push_lock_on_round_answer: canceling statement due to lock timeout" "$OUT/e_submit" \
  || fail "case E: the Truth or Dare lock trigger did not give up (no warning)"
wait $HE || fail "case E: the holder errored"
[ "$(answers "$RND")" = "1" ] || fail "case E: the 36 Questions answer did not land"
[ "$(q "SELECT both_answered FROM public.game_session_rounds WHERE id = '$TRND'")" = "t" ] || fail "case E: the submit did not land"
clear_out

# ---- Case F: mark_thirty_six_round_complete never waits on the session.
read -r SES RND <<<"$(tsq_fresh)"
q "INSERT INTO public.thirty_six_question_answers (round_id, user_id, answer_text) VALUES ('$RND','$A','a'),('$RND','$B','b')" >/dev/null
PGAPPNAME=f_holder psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 >"$OUT/f_holder" 2>&1 <<SQL & HF=$!
BEGIN;
SELECT 1 FROM public.game_sessions WHERE id = '$SES' FOR UPDATE;
SELECT pg_sleep(3);
COMMIT;
SQL
wait_for f_holder asleep || fail "case F: the holder never got under way"
player f_a "$A" "SELECT public.mark_thirty_six_round_complete('$RND');" >"$OUT/f_mark" 2>&1 || fail "case F: the mark failed"
still_asleep f_holder || fail "case F: the mark waited for the session"
clean_out "case F"
wait $HF || fail "case F: the holder errored"
[ "$(q "SELECT both_answered FROM public.game_session_rounds WHERE id = '$RND'")" = "t" ] || fail "case F: the mark did not land"
clear_out

# ---- Case H: the valve, measured.
PGAPPNAME=h_holder psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 >"$OUT/h_holder" 2>&1 <<SQL & HH=$!
BEGIN;
SELECT 1 FROM public.game_sessions WHERE id = '$SES' FOR UPDATE;
SELECT pg_sleep(3);
COMMIT;
SQL
wait_for h_holder asleep || fail "case H: the holder never got under way"
H_OUT=$(psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 2>&1 <<SQL
BEGIN;
SET LOCAL lock_timeout = '5s';
SELECT set_config('request.jwt.claims', json_build_object('sub','$A','role','authenticated')::text, true) \gset ignored_
DO \$\$
DECLARE
  t0 timestamptz;
  v_cancel_ms int; v_cancel_state text;
  v_queue_ms int; v_queue_state text;
BEGIN
  t0 := clock_timestamp();
  BEGIN
    PERFORM public.game_cancel_turn_push('$SES', '$A');
  EXCEPTION WHEN OTHERS THEN v_cancel_state := SQLSTATE;
  END;
  v_cancel_ms := extract(epoch FROM clock_timestamp() - t0) * 1000;
  t0 := clock_timestamp();
  BEGIN
    PERFORM public.game_queue_turn_push('$SES', '$B', 'turn');
  EXCEPTION WHEN OTHERS THEN v_queue_state := SQLSTATE;
  END;
  v_queue_ms := extract(epoch FROM clock_timestamp() - t0) * 1000;
  RAISE NOTICE 'H: cancel % after % ms; queue % after % ms; lock_timeout afterwards %',
    v_cancel_state, v_cancel_ms, v_queue_state, v_queue_ms, current_setting('lock_timeout');
  IF v_cancel_state IS DISTINCT FROM '55P03' OR v_queue_state IS DISTINCT FROM '55P03' THEN
    RAISE EXCEPTION 'case H: push code did not give up with lock_not_available (cancel %, queue %)', v_cancel_state, v_queue_state;
  END IF;
  IF v_cancel_ms NOT BETWEEN 150 AND 700 OR v_queue_ms NOT BETWEEN 150 AND 700 THEN
    RAISE EXCEPTION 'case H: push code waited % ms / % ms, not about its lock_timeout', v_cancel_ms, v_queue_ms;
  END IF;
  IF current_setting('lock_timeout') IS DISTINCT FROM '5s' THEN
    RAISE EXCEPTION 'case H: the caller''s lock_timeout is % after push code, not 5s', current_setting('lock_timeout');
  END IF;
END \$\$;
COMMIT;
SQL
) || fail "case H: $H_OUT"
if [ "$VERBOSE" = 1 ]; then echo "$H_OUT" | grep "NOTICE:  H:" || true; fi
still_asleep h_holder || fail "case H: push code waited for the holder"
wait $HH || fail "case H: the holder errored"

# ---- Case I: the result seen while the session is held; a claimed row.
read -r SES RND <<<"$(tod_fresh 0)"
owner_as i_end "$A" "UPDATE public.game_sessions SET status = 'completed', completed_at = now() WHERE id = '$SES';" >/dev/null
[ "$(pending "$SES" "$B")" = "1" ] || fail "case I: the end left $(pending "$SES" "$B") pending pushes for b, expected one"
I_ROW=$(q "SELECT id FROM public.scheduled_notifications WHERE status = 'pending' AND metadata->>'type' = 'game_turn' AND metadata->>'kind' = 'ended' AND metadata->>'session_id' = '$SES' AND user_id = '$B'")
[ -n "$I_ROW" ] || fail "case I: no ended row is pending for b"
PGAPPNAME=i_holder psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 >"$OUT/i_holder" 2>&1 <<SQL & HI=$!
BEGIN;
SELECT 1 FROM public.game_sessions WHERE id = '$SES' FOR UPDATE;
SELECT pg_sleep(3);
COMMIT;
SQL
wait_for i_holder asleep || fail "case I: the holder never got under way"
I_OUT=$(player i_seen "$B" "DO \$\$
DECLARE
  t0 timestamptz := clock_timestamp();
  v_ms int;
  v_state text;
BEGIN
  BEGIN
    PERFORM public.game_result_seen('$SES');
  EXCEPTION WHEN OTHERS THEN v_state := SQLSTATE;
  END;
  v_ms := extract(epoch FROM clock_timestamp() - t0) * 1000;
  RAISE NOTICE 'I: result seen % after % ms', v_state, v_ms;
  IF v_state IS DISTINCT FROM '55P03' THEN
    RAISE EXCEPTION 'case I: the report did not give up with lock_not_available (%)', v_state;
  END IF;
  IF v_ms NOT BETWEEN 150 AND 700 THEN
    RAISE EXCEPTION 'case I: the report waited % ms, not about its lock_timeout', v_ms;
  END IF;
END \$\$;" 2>&1) || fail "case I: $I_OUT"
if [ "$VERBOSE" = 1 ]; then echo "$I_OUT" | grep "NOTICE:  I:" || true; fi
still_asleep i_holder || fail "case I: the report waited for the holder"
[ "$(q "SELECT status FROM public.scheduled_notifications WHERE id = '$I_ROW'")" = "pending" ] \
  || fail "case I: a report that gave up still changed b's ended row"
wait $HI || fail "case I: the holder errored"
# Claimed by the worker: the report leaves it to the worker.
q "UPDATE public.scheduled_notifications SET status = 'processing' WHERE id = '$I_ROW'" >/dev/null
player i_seen "$B" "SELECT public.game_result_seen('$SES');" >"$OUT/i_seen" 2>&1 || fail "case I: the report on a claimed row failed"
[ "$(q "SELECT status FROM public.scheduled_notifications WHERE id = '$I_ROW'")" = "processing" ] \
  || fail "case I: the report touched a row the worker had claimed"
# The control: the same row pending again is cancelled by the same report.
q "UPDATE public.scheduled_notifications SET status = 'pending' WHERE id = '$I_ROW'" >/dev/null
player i_seen "$B" "SELECT public.game_result_seen('$SES');" >"$OUT/i_seen" 2>&1 || fail "case I: the control report failed"
[ "$(q "SELECT status FROM public.scheduled_notifications WHERE id = '$I_ROW'")" = "cancelled" ] \
  || fail "case I (control): b's report did not cancel b's pending ended row"
clean_out "case I"
clear_out

echo "game_turn_push_concurrent: PASS"
