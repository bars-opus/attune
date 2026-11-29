#!/usr/bin/env bash
# The game push from the answer tables (20261201100030_game_turn_push_answers.sql)
# under two connections, which the single-transaction contract in
# game_turn_push_answers_contracts.sql cannot do.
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
#          go the skip completes and the answer lands on the new question --
#          not a deadlock (which the push would only turn into a WARNING and a
#          lost push, or a skip that fails with "deadlock detected").
#
# Each forced case waits for the other connection to be IN the state it
# needs by polling pg_stat_activity on application_name, not by a fixed
# sleep.
#
# Usage: ATTUNE_TEST_DB=<db> supabase/tests/game_turn_push_concurrent_test.sh
#   (default attune_test). Fixture rows are committed (another connection has
#   to see them) and deleted again on exit, success or failure.
set -euo pipefail
export PATH="/opt/homebrew/opt/postgresql@17/bin:$PATH"
DB="${ATTUNE_TEST_DB:-attune_test}"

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
OUT=$(mktemp -d)
trap 'kill $(jobs -p) 2>/dev/null || true; wait 2>/dev/null || true; cleanup; rm -rf "$OUT"' EXIT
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

pending() { # $1 session, $2 user: pending game_turn rows
  q "SELECT count(*) FROM public.scheduled_notifications WHERE status = 'pending' AND metadata->>'type' = 'game_turn' AND metadata->>'session_id' = '$1' AND user_id = '$2'"
}
# Neither connection's output may carry an error, a deadlock or the push's
# own WARNING (a push that failed quietly is still a failure here).
clean_out() { # $1 case label
  if grep -E -i -q "error|deadlock|warning" "$OUT"/* 2>/dev/null; then fail "$1: a connection reported an error or warning"; fi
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
rm -f "$OUT"/*

# ---- Case A2: together, five times.
for i in 1 2 3 4 5; do
  read -r SES RND <<<"$(tot_fresh)"
  player tot_a "$A" "SELECT public.submit_this_or_that_answer('$RND', 'a');" >"$OUT/a2_a" 2>&1 & PA=$!
  player tot_b "$B" "SELECT public.submit_this_or_that_answer('$RND', 'b');" >"$OUT/a2_b" 2>&1 & PB=$!
  wait $PA || fail "case A2 ($i): a's pick errored"
  wait $PB || fail "case A2 ($i): b's pick errored"
  tot_check "case A2 ($i)" "$SES" "$RND"
  rm -f "$OUT"/*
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

# ---- Case B1: forced. a's answer is held open; b's waits, then commits.
read -r SES RND <<<"$(tsq_fresh)"
player ts_a "$A" "INSERT INTO public.thirty_six_question_answers (round_id, user_id, answer_text) VALUES ('$RND','$A','a, first');
SELECT pg_sleep(2);" >"$OUT/b1_a" 2>&1 & PA=$!
wait_for ts_a asleep || fail "case B1: a's answer never got under way"
player ts_b "$B" "INSERT INTO public.thirty_six_question_answers (round_id, user_id, answer_text) VALUES ('$RND','$B','b, second');" \
  >"$OUT/b1_b" 2>&1 & PB=$!
wait_for ts_b blocked || fail "case B1: b's answer did not wait for a's open answer (no lock on the session)"
wait $PA || fail "case B1: a's answer errored"
wait $PB || fail "case B1: b's answer errored"
tsq_check "case B1" "$SES" "$RND" "$A" "$B"
rm -f "$OUT"/*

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
  rm -f "$OUT"/*
done

# ---- Case C: the skip, paused between its two locks, against b's fresh answer.
read -r SES RND <<<"$(tsq_fresh)"
PGAPPNAME=ts_holder psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 >"$OUT/c_holder" 2>&1 <<SQL & HC=$!
BEGIN;
SELECT 1 FROM public.game_session_rounds WHERE id = '$RND' FOR NO KEY UPDATE;
SELECT pg_sleep(2);
COMMIT;
SQL
wait_for ts_holder asleep || fail "case C: the holder never got under way"
player ts_skip "$A" "SELECT * FROM public.replace_thirty_six_question('$SES','$RND','en');" >"$OUT/c_skip" 2>&1 & SC=$!
wait_for ts_skip blocked || fail "case C: the skip did not reach its lock on the round"
player ts_b "$B" "INSERT INTO public.thirty_six_question_answers (round_id, user_id, answer_text) VALUES ('$RND','$B','b, during the skip');" \
  >"$OUT/c_answer" 2>&1 & PC=$!
wait_for ts_b blocked || fail "case C: b's answer did not wait"
wait $HC || fail "case C: the holder errored"
wait $SC || fail "case C: the skip failed (a deadlock between the skip and the answer?)"
wait $PC || fail "case C: b's answer errored"
clean_out "case C"
[ "$(q "SELECT skips_used FROM public.game_sessions WHERE id = '$SES'")" = "1" ] \
  || fail "case C: the skip did not replace the question"
[ "$(q "SELECT c.intensity_order FROM public.game_session_rounds r JOIN public.thirty_six_questions_canonical c ON c.id = r.canonical_question_id WHERE r.id = '$RND'")" = "2" ] \
  || fail "case C: the round is not on the new question"
[ "$(q "SELECT answer_text FROM public.thirty_six_question_answers WHERE round_id = '$RND' AND user_id = '$B'")" = "b, during the skip" ] \
  || fail "case C: b's answer did not land"
[ "$(pending "$SES" "$A")" = "1" ] || fail "case C: b's answer queued $(pending "$SES" "$A") pushes for a, expected one"

echo "game_turn_push_concurrent: PASS"
