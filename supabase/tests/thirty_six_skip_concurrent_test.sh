#!/usr/bin/env bash
# 36 Questions: the skip's round lock and its second partner check
# (20261201100010_thirty_six_skip_keeps_partner_answer.sql), proven with two
# or three connections, which the single-transaction contract in
# thirty_six_skip_contracts.sql cannot do.
#
#  Case A: the partner's fresh answer INSERT is in flight (uncommitted) when
#          the skip runs -> the skip waits on the round lock, then is refused
#          with partner_answered; the answer is there, the question and
#          skips_used are unchanged.
#  Case B: the skip has run and still holds the round (its transaction not
#          yet committed) when the partner's INSERT starts -> the INSERT waits
#          on the round lock until the skip commits, then lands on the NEW
#          question. Nothing is deleted. Nothing in the function can stop
#          this (the skip came first); the app has to notice the question
#          changed.
#  Case C: the partner restores their own removed answer (an upsert onto the
#          existing row, which takes no lock on the round) between the
#          skip's two checks -> the second check refuses the skip. A third
#          connection holding the skipper's own answer row FOR UPDATE pauses
#          the skip at its DELETE, i.e. between the checks, so the
#          interleaving is forced every run instead of depending on timing.
#
# Each case waits for the other connection to be IN the state it needs
# (asleep holding a transaction, or blocked on a lock) by polling
# pg_stat_activity on application_name, not by a fixed sleep.
#
# Usage: ATTUNE_TEST_DB=<db> supabase/tests/thirty_six_skip_concurrent_test.sh
#   (default attune_test). Fixture rows are committed (another connection
#   has to see them) and deleted again on exit, success or failure.
# THIRTY_SIX_SKIP_FN names the function under test; it exists only so a
# mutation check can point the script at a temporary copy. Default:
# public.replace_thirty_six_question.
set -euo pipefail
export PATH="/opt/homebrew/opt/postgresql@17/bin:$PATH"
DB="${ATTUNE_TEST_DB:-attune_test}"
FN="${THIRTY_SIX_SKIP_FN:-public.replace_thirty_six_question}"

A="00000000-0000-0000-0000-00000036c0a1"
B="00000000-0000-0000-0000-00000036c0b1"
REL="00000000-0000-0000-0000-00000036c001"
JOURNEY="00000000-0000-0000-0000-00000036c002"

q() { psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 -c "$1"; }

cleanup() {
  psql -X -q -d "$DB" -v ON_ERROR_STOP=1 >/dev/null <<SQL
DELETE FROM public.messages WHERE relationship_id = '$REL';
DELETE FROM public.scheduled_notifications WHERE user_id IN ('$A','$B');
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
  ('$A','+15553636201','SkipA'),('$B','+15553636202','SkipB');
INSERT INTO public.relationships (id, user_a, user_b, status) VALUES ('$REL','$A','$B','active');
INSERT INTO public.thirty_six_question_journeys (id, relationship_id) VALUES ('$JOURNEY','$REL');
SQL

fail() { echo "FAIL $1"; for f in "$OUT"/*; do [ -f "$f" ] && { echo "--- $(basename "$f")"; cat "$f"; }; done; exit 1; }

# A fresh active Chapter 1 session with one round on the intensity 1
# question; prints "session round".
fresh() {
  local s r
  s=$(q "INSERT INTO public.game_sessions (relationship_id, initiator_id, game_type, status, journey_id, chapter, total_rounds, current_round)
         VALUES ('$REL','$A','36_questions','active','$JOURNEY',1,12,1) RETURNING id")
  r=$(q "INSERT INTO public.game_session_rounds (session_id, round_number, canonical_question_id, question_text_snapshot)
         SELECT '$s', 1, c.id, t.question_text FROM public.thirty_six_questions_canonical c
         JOIN public.thirty_six_questions_translations t ON t.canonical_id = c.id AND t.locale = 'en'
         WHERE c.chapter = 1 AND c.intensity_order = 1 RETURNING id")
  echo "$s $r"
}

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

# Waits up to 10 s for a connection to reach a state: 'asleep' (running
# pg_sleep inside its open transaction) or 'blocked' (waiting on a lock).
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
is_blocked() { [ "$(q "SELECT count(*) FROM pg_stat_activity WHERE datname = current_database() AND application_name = '$1' AND wait_event_type = 'Lock'")" = "1" ]; }

intensity() { q "SELECT c.intensity_order FROM public.game_session_rounds r JOIN public.thirty_six_questions_canonical c ON c.id = r.canonical_question_id WHERE r.id = '$1'"; }
skips() { q "SELECT skips_used FROM public.game_sessions WHERE id = '$1'"; }
answer_of() { q "SELECT answer_text || CASE WHEN is_removed THEN ' (removed)' ELSE '' END FROM public.thirty_six_question_answers WHERE round_id = '$1' AND user_id = '$2'"; }

# ---- Case A: the partner's INSERT is in flight when the skip runs.
read -r SES RND <<<"$(fresh)"
player ts36_partner "$B" "INSERT INTO public.thirty_six_question_answers (round_id, user_id, answer_text) VALUES ('$RND','$B','b, in flight');
SELECT pg_sleep(3);" >"$OUT/a_partner" 2>&1 & PA=$!
wait_for ts36_partner asleep || fail "case A: the partner's insert never got under way"
player ts36_skip "$A" "SELECT * FROM $FN('$SES','$RND','en');" >"$OUT/a_skip" 2>&1 & SA=$!
wait_for ts36_skip blocked \
  || fail "case A: the skip did not wait for the partner's in-flight answer (no lock on the round)"
wait $PA || fail "case A: the partner's insert errored"
if wait $SA; then fail "case A: the skip went through over the partner's in-flight answer"; fi
grep -q "partner_answered" "$OUT/a_skip" || fail "case A: the skip failed, but not with partner_answered"
[ "$(answer_of "$RND" "$B")" = "b, in flight" ] || fail "case A: the partner's answer is not there: '$(answer_of "$RND" "$B")'"
[ "$(intensity "$RND")" = "1" ] && [ "$(skips "$SES")" = "0" ] \
  || fail "case A: a refused skip changed the round (question $(intensity "$RND"), skips $(skips "$SES"))"
rm -f "$OUT"/*

# ---- Case B: the skip holds the round when the partner's INSERT starts.
read -r SES RND <<<"$(fresh)"
player ts36_skip "$A" "SELECT * FROM $FN('$SES','$RND','en');
SELECT pg_sleep(2);" >"$OUT/b_skip" 2>&1 & SB=$!
wait_for ts36_skip asleep || fail "case B: the skip never got under way"
player ts36_partner "$B" "INSERT INTO public.thirty_six_question_answers (round_id, user_id, answer_text) VALUES ('$RND','$B','b, after the skip');" \
  >"$OUT/b_partner" 2>&1 & PB=$!
wait_for ts36_partner blocked \
  || fail "case B: the partner's insert did not wait for the skip holding the round (no lock on the round)"
wait $SB || fail "case B: the skip errored"
wait $PB || fail "case B: the partner's insert errored after the skip committed"
[ "$(intensity "$RND")" = "2" ] && [ "$(skips "$SES")" = "1" ] \
  || fail "case B: the skip did not replace the question (question $(intensity "$RND"), skips $(skips "$SES"))"
[ "$(answer_of "$RND" "$B")" = "b, after the skip" ] \
  || fail "case B: the partner's answer did not land on the new question: '$(answer_of "$RND" "$B")'"
rm -f "$OUT"/*

# ---- Case C: the partner restores their removed answer between the checks.
read -r SES RND <<<"$(fresh)"
q "INSERT INTO public.thirty_six_question_answers (round_id, user_id, answer_text) VALUES ('$RND','$A','a, mine');
   INSERT INTO public.thirty_six_question_answers (round_id, user_id, answer_text, is_removed, removed_at)
   VALUES ('$RND','$B','b, taken back', true, now());" >/dev/null
# The holder pauses the skip at its DELETE of a's own row.
PGAPPNAME=ts36_holder psql -X -q -t -A -d "$DB" -v ON_ERROR_STOP=1 >"$OUT/c_holder" 2>&1 <<SQL & HC=$!
BEGIN;
SELECT 1 FROM public.thirty_six_question_answers WHERE round_id = '$RND' AND user_id = '$A' FOR UPDATE;
SELECT pg_sleep(3);
COMMIT;
SQL
wait_for ts36_holder asleep || fail "case C: the holder never got under way"
player ts36_skip "$A" "SELECT * FROM $FN('$SES','$RND','en');" >"$OUT/c_skip" 2>&1 & SC=$!
wait_for ts36_skip blocked || fail "case C: the skip did not reach its delete of the skipper's answer"
# The skip has passed its first check (b's answer was removed) and holds the
# round. b's upsert onto b's own row changes no key, so it takes no lock on
# the round and commits at once.
player ts36_partner "$B" "INSERT INTO public.thirty_six_question_answers (round_id, user_id, answer_text)
VALUES ('$RND','$B','b, again')
ON CONFLICT (round_id, user_id) DO UPDATE
SET answer_text = EXCLUDED.answer_text, is_removed = false, removed_at = NULL;" >"$OUT/c_partner" 2>&1 \
  || fail "case C: the partner's restore errored"
is_blocked ts36_skip || fail "case C: the skip was no longer paused when the partner's restore committed"
wait $HC || fail "case C: the holder errored"
if wait $SC; then fail "case C: the skip went through over the partner's answer restored between its checks"; fi
grep -q "partner_answered" "$OUT/c_skip" || fail "case C: the skip failed, but not with partner_answered"
[ "$(answer_of "$RND" "$B")" = "b, again" ] && [ "$(answer_of "$RND" "$A")" = "a, mine" ] \
  || fail "case C: the answers changed (b '$(answer_of "$RND" "$B")', a '$(answer_of "$RND" "$A")')"
[ "$(intensity "$RND")" = "1" ] && [ "$(skips "$SES")" = "0" ] \
  || fail "case C: a refused skip changed the round (question $(intensity "$RND"), skips $(skips "$SES"))"

echo "thirty_six_skip_concurrent: PASS"
