-- Applied AFTER all migrations, reproducing the privileges Supabase
-- applies platform-side.
--
-- service_role is deliberately NOT blanket-granted here any more.
--
-- It used to be, and that hid a real production fault for the project's
-- entire life: 103 public tables had no service_role grant at all,
-- because Supabase grants privileges when a table is created through its
-- API and a table created by a migration gets only whatever default
-- privileges happen to exist. Every Edge Function worker read empty
-- queues through PostgREST -- a missing SELECT returns NO ROWS rather
-- than an error -- while this harness showed every table reachable.
--
-- 20260931140000 now grants service_role explicitly and sets default
-- privileges for tables added later. Leaving service_role out of the
-- blanket below is what makes that migration load-bearing here: if it is
-- ever dropped or a table escapes it, the contract tests fail locally
-- instead of the queue silently draining nothing in production.
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public
  TO authenticated;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO anon;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public
  TO authenticated, anon;
-- Then re-apply the table REVOKEs migrations make deliberately.
--
-- Same hazard as the function note below, one level up: the blanket grant
-- above runs AFTER migrations, so it silently re-grants write access to
-- tables a migration explicitly revoked. In production Supabase applies
-- its grant at CREATE time and never again, so a later REVOKE stands —
-- here it was being undone, and games_contracts' "clients cannot write the
-- question catalogue" assertion failed against a schema that was correct.
--
-- Sourced from the migration itself rather than duplicated by hand, so
-- the two cannot drift.
\i supabase/migrations/20260930190000_game_table_grants.sql

-- Same replay for Word Hunt's three private tables, which have no RLS
-- policy at all: the table privilege is their only gate, so the blanket
-- grant above would open the puzzle and both players' attempts.
\i supabase/migrations/20260936150000_word_hunt_table_grants.sql

-- Same replay for Stories. story_items and story_change_signals have
-- RLS policies, but Postgres checks the table privilege first -- the
-- blanket grant above would still hand authenticated UPDATE/DELETE on
-- story_items (rewrite expires_at, occurred_on, media_key -- all
-- server-owned, per spec §3.3) despite the policy only ever having
-- covered SELECT. story_views and story_media_upload_intents have NO
-- policy at all by design, so for them the table privilege is the only
-- gate that exists, exactly like Word Hunt's tables above.
\i supabase/migrations/20260938100000_stories_table_grants.sql

-- And the messages column allowlist for story replies. messages is a
-- shared core table: the blanket grant above hands authenticated
-- table-level INSERT, which silently overrides the column allowlist
-- 20260939020000 sets. Replaying it keeps local behaviour identical to
-- production, where the REVOKE stands. Without this replay the harness
-- cannot catch a column dropped from the allowlist -- which is exactly
-- how the media_*/is_view_once/streak_views_remaining loss reached review.
\i supabase/migrations/20260939020000_story_reply_grants.sql

-- Same replay for Planning's change signal (the v1 Planning tables it
-- used to share a grants file with are dropped): without it the blanket
-- GRANT above would hand authenticated write access to a table that must
-- stay SELECT-only.
\i supabase/migrations/20261012200710_planning_change_signals_grants.sql

-- Same replay for the AI Assistant tables: the blanket GRANT above would
-- otherwise silently hand authenticated direct write access to
-- ai_assist_drafts/ai_assistant_usage/ai_processing_consent_events (which
-- must have NO authenticated grant at all) and direct write access to
-- ai_assist_planning_links (SELECT-only for authenticated) -- masking
-- exactly the kind of security bug this replay pattern exists to catch.
\i supabase/migrations/20260950030000_ai_assistant_table_grants.sql

-- Same replay for the AI Sessions tables: the blanket GRANT above would
-- otherwise silently hand authenticated direct access to ai_sessions,
-- ai_session_approvals, and ai_session_sources (which must have NO
-- authenticated grant at all) -- all access goes through SECURITY DEFINER
-- RPCs built in later tasks. Task 1's contract test enforces this.
\i supabase/migrations/20260953010100_ai_sessions_table_grants.sql

-- Same replay for the AI Session requests, turns, staging, and publications
-- tables: the blanket GRANT above would otherwise silently hand authenticated
-- direct access to all four tables (which must have NO authenticated grant at
-- all) -- all access goes through SECURITY DEFINER RPCs built in later tasks.
-- Task 2's contract test enforces this.
\i supabase/migrations/20260953020100_ai_session_requests_turns_staging_publications_table_grants.sql

-- Same replay for feature_flags, the rollout table. 20260705190000 shipped
-- `REVOKE ALL ... FROM anon, authenticated` + `GRANT SELECT TO authenticated`
-- when it created the table, but the blanket grant above was re-granting
-- INSERT/UPDATE/DELETE to authenticated locally -- measured as
-- `authenticated=arwd` in relacl -- so the harness could not catch a client
-- write privilege on the table that carries every capability kill switch.
-- Replaying it makes local behaviour match production, where the migration's
-- REVOKE stands. 20260953200100 re-asserts the pair for exactly this replay;
-- see its header for the measurement and why RLS alone was holding.
\i supabase/migrations/20260953200100_feature_flags_table_grants.sql

-- Deliberately NOT granting EXECUTE on all functions.
--
-- Supabase's default is EXECUTE for PUBLIC on new functions, and the
-- migrations then REVOKE it from the SECURITY DEFINER RPCs that must not be
-- callable by clients. A blanket GRANT here would re-grant exactly those and
-- silently defeat every function-privilege contract -- dating_mode_contracts
-- asserts, for instance, that `authenticated` cannot execute
-- block_dating_user(text,uuid), which a blanket grant would make false.
--
-- So function privileges are left exactly as the migrations leave them.

-- Planning v2 (P1): no client privileges on any v2 table; every read and
-- write is a SECURITY DEFINER RPC. Without this the blanket grant above
-- would hand authenticated full DML on them locally.
\i supabase/migrations/20261012200010_planning_v2_table_grants.sql

-- Planning v2 (P1): starter-template definitions are server-only.
\i supabase/migrations/20261012200210_planning_v2_starter_template_grants.sql

-- Planning P3: the expense audit and the link-preview cache are server-only.
\i supabase/migrations/20261012200810_planning_rich_blocks_grants.sql

-- Planning P4: votes, member settings and the gallery are server-only.
\i supabase/migrations/20261012200910_planning_couple_blocks_grants.sql

-- Spec 1a (Task 1): relationships are read/insert only for clients; every
-- write is an RPC or the service role. Replayed so the blanket grant above
-- cannot hand UPDATE back locally.
\i supabase/migrations/20261017110000_relationships_write_lockdown_grants.sql

-- Spec 1a (Task 2): the seen-receipts votes are RPC-only.
\i supabase/migrations/20261017120100_seen_receipts_table_grants.sql

-- Spec 1a (Task 3): messages SELECT allowlist (no read_at, no analysis
-- columns), no UPDATE/DELETE; message_reads RPC-only. Must come after the
-- story-reply replay above, which only touches INSERT.
\i supabase/migrations/20261017130100_messages_column_grants.sql

-- Spec 1a (final review I2): the read watermark table is server-only.
\i supabase/migrations/20261017130300_read_marks_grants.sql

-- Spec 1a (Task 4): story_items SELECT allowlist (no has_been_viewed, no
-- seen_shown). After the stories replay above, which grants the whole table.
\i supabase/migrations/20261017140100_story_items_column_grants.sql

-- Stories Wave 5 (05 #8): story_places is SELECT-only for clients. Replayed
-- after the blanket grant above, which would otherwise hand authenticated
-- INSERT/UPDATE/DELETE and anon SELECT, and turn story_places_contracts red.
\i supabase/migrations/20261024100000_story_places_grants.sql

-- Spec 1a (Task 7): private Pulse scores are SELECT-only for their author;
-- the recompute limit table is server-only.
\i supabase/migrations/20261017150100_pulse_privacy_table_grants.sql

-- Spec 2 (Task 1): session_devices is RPC-only.
\i supabase/migrations/20261017200100_session_devices_grants.sql

-- Spec 3a (Task 1): lifecycle RPCs, seals and Healing snapshots.
\i supabase/migrations/20261018100100_relationship_lifecycle_grants.sql

-- Spec 3b (Task 1): deletion and purge are service-role only.
\i supabase/migrations/20261018110100_chapters_deletion_grants.sql

-- Security lockdown (Spec 3b review C3, I4): analysis_sessions, tag tables, 36Q/import functions.
-- Spec 3 W3: inlined from supabase/migrations/20261017195000_security_lockdown.sql
-- (an applied migration, never edited) without public.forum_topic_tags, which
-- W3 drops; an \i of that file would stop this script after W3.
ALTER TABLE public.analysis_sessions ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.analysis_sessions FROM anon, authenticated;
REVOKE INSERT, UPDATE, DELETE ON public.opinion_tags, public.tags -- Spec 3 W3
  FROM anon, authenticated;
REVOKE ALL ON FUNCTION public.get_thirty_six_seen_map(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.mark_thirty_six_questions_seen(uuid, uuid[]) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.mark_thirty_six_round_complete(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.complete_thirty_six_chapter(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.replace_thirty_six_question(uuid, uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_thirty_six_seen_map(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.mark_thirty_six_questions_seen(uuid, uuid[]) TO authenticated;
GRANT EXECUTE ON FUNCTION public.mark_thirty_six_round_complete(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.complete_thirty_six_chapter(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.replace_thirty_six_question(uuid, uuid, text) TO authenticated;
REVOKE ALL ON FUNCTION public.remove_import_derived_evidence(uuid) FROM PUBLIC, anon, authenticated;

-- Spec 3b final review M-2: chapter gate helpers.
\i supabase/migrations/20261018110300_chapter_reads_grants.sql

-- Spec 3c (Task 1): export jobs and functions.

-- Spec 3c (Task 1): export jobs and functions.
\i supabase/migrations/20261018120100_data_export_grants.sql

-- Spec 5 (Task 1): the pairing cache is closed to clients.
\i supabase/migrations/20261018130100_retire_attachment_pairing_grants.sql

-- Spec 5 (Task 2): what feels loving is saved through its RPC.
\i supabase/migrations/20261018130310_save_loving_now_grants.sql

-- Spec 5 (Task 3): the invite clock and withdraw.
\i supabase/migrations/20261018130610_invite_age_grants.sql

-- Spec 7 (Task 1): quiet states.
\i supabase/migrations/20261018140010_quiet_states_grants.sql

-- Spec 7 (Task 2): hidden periods.
\i supabase/migrations/20261018140110_quiet_effects_grants.sql

-- Spec 7 (Task 3): appreciation notes and the jar.
\i supabase/migrations/20261018140210_appreciation_grants.sql

-- Spec 7 (Task 4): Share a win.
\i supabase/migrations/20261018140310_share_a_win_grants.sql

-- Spec 7 (Task 5): put a plan away gently.
\i supabase/migrations/20261018140410_put_away_gently_grants.sql

-- Spec 8 (Task 1): the private safety check.
\i supabase/migrations/20261018150010_safety_self_check_grants.sql

-- Spec 8 (Task 4): Take a pause.
\i supabase/migrations/20261018150110_pause_messages_grants.sql

-- Spec 8 (Task 5): AI gates and the provider-call ledger.
\i supabase/migrations/20261018150310_ai_gates_grants.sql

-- Spec 8 (Task 3): the translator's daily limit.
\i supabase/migrations/20261018150210_translator_limit_grants.sql

-- Cross-spec sync audit fixes.
\i supabase/migrations/20261018160010_sync_fixes_grants.sql

-- Per-plan "new from your partner" seen marks.
\i supabase/migrations/20261018170010_planning_entry_seen_grants.sql

-- Chat review #7/#8: sync cursor column grant (messages.updated_at).
\i supabase/migrations/20261019100010_chat_sync_cursor_grants.sql

-- Chat review #9: per-message counter table, read-only to members.
\i supabase/migrations/20261019100110_chat_message_counters_grants.sql

-- Chat review #18: push subscriptions are written through RPCs only.
\i supabase/migrations/20261019110210_push_subscriptions_grants.sql

-- Chat review #18 (fix I2): "sign out other devices" stops their pushes.
\i supabase/migrations/20261019110225_deactivate_other_push_subscriptions_grants.sql

-- Chat review #19: system notices are server-only; the screenshot notice RPC.
\i supabase/migrations/20261019110310_system_notice_server_only_grants.sql

-- Plan 1b final review I1: an offline sign-out's owed push release (anon).
\i supabase/migrations/20261019110335_release_push_subscription_grants.sql

-- Chat review: push-once-per-job RPC grants.
\i supabase/migrations/20261019120115_chat_push_once_per_job_grants.sql

-- Chat W4 (#40/M-8): streak replay window read gate.
\i supabase/migrations/20261019140010_streak_replay_window_read_gate_grants.sql

-- Chat W4 Task 5b: view-once streak hardening (spend ledger is server-only).
\i supabase/migrations/20261019140110_streak_view_once_hardening_grants.sql

-- Spec 1 W1a: users column grants (no client INSERT; UPDATE of name, avatar
-- and time zone only) and migration 1's function grants.
\i supabase/migrations/20261025100010_identity_users_lockdown_grants.sql

-- Spec 1 W1b: metric tables and the report are closed to clients.
\i supabase/migrations/20261025100110_metric_counters_grants.sql

-- Spec 1 W1b: birth dates and holds are server-only; the sign-up RPCs.
\i supabase/migrations/20261025100210_account_birthdates_and_holds_grants.sql

-- Spec 1 W1b: the path writer and both seams are server-only; the home RPCs.
\i supabase/migrations/20261025100310_paths_and_home_state_grants.sql

-- Spec 1 W1c: the environment helpers and the flag gate are server-only;
-- get_public_app_config is the one anon read.
\i supabase/migrations/20261025100410_spec1_flags_and_public_config_grants.sql

-- Spec 1 W1c: identity health and the unfinished sign-up list, service role only.
\i supabase/migrations/20261025100510_identity_health_grants.sql

-- Spec 1 W2c: phone-code delivery is server-only; the two decisions are the
-- edge functions' (service role).
\i supabase/migrations/20261025110010_otp_delivery_grants.sql

-- Spec 1 W3c: the journal reminder: own row read, RPC writes, the enqueue is
-- the cron's.
\i supabase/migrations/20261026100010_journal_reminders_grants.sql

-- Spec 1 W4a: the accept and the eligibility check are the invite edge
-- functions' (service role); the preview is the app's.
\i supabase/migrations/20261102100010_accept_invite_v2_grants.sql

-- Spec 1 W5: About us: the profile and the draft read under RLS and
-- through their RPCs; the adoption, the anniversary sync and the helpers
-- are server-only.
\i supabase/migrations/20261102110010_couple_profiles_grants.sql

-- Spec 1 W5: the four re-created functions keep their grants.
\i supabase/migrations/20261102110110_couple_profiles_links_grants.sql

-- Spec 1 W6a: the home state keeps its grant; no client deletes a users row.
\i supabase/migrations/20261103100010_holds_enforced_grants.sql

-- Spec 1 W6a: the access-token hook is supabase_auth_admin's only; the
-- activity and challenge tables are the service role's.
\i supabase/migrations/20261103100110_access_token_hook_grants.sql

-- Spec 1 W6a: the fresh start, the purge list and the alerts are the edge
-- functions' (service role).
\i supabase/migrations/20261103100210_fresh_start_grants.sql

-- Spec 1 W6b: the correction and its status are the signed-in app's.
\i supabase/migrations/20261103110010_birth_date_correction_grants.sql

-- Spec 1 W6c: a child-safety report is sent through the RPC and read by
-- the service role only.
\i supabase/migrations/20261103120010_child_safety_reports_grants.sql

-- Spec 1 W7a: anyone reads the support directory through
-- get_support_resources; only the service role loads it.
\i supabase/migrations/20261103130010_support_resources_v2_grants.sql

-- Spec 1 W7b: image safety is the service role's (scan-media, Spec 2's
-- inline pipeline) and the database's own (the enqueue); no client.
\i supabase/migrations/20261103140010_media_scan_grants.sql
\i supabase/migrations/20261103140110_media_scan_enqueue_grants.sql

-- Spec 1 W9a: the content filter is the database's own; the six Opinion
-- writers keep their grants (signed-in only).
\i supabase/migrations/20261104100010_opinion_content_filter_grants.sql

-- Spec 1 W9b: the report RPCs keep their grants; review queue v0 is the
-- service role's; increment_opinion_report_count loses its client EXECUTE
-- (batch-6 ruling; the revoke is in the twin below).
\i supabase/migrations/20261104110010_opinion_at_risk_and_review_queue_grants.sql

-- Spec 1 W9b: admin_confirm_content_removal stays the service role's.
\i supabase/migrations/20261104120010_opinion_moderation_notices_grants.sql

-- Spec 1 W9b: removing your own opinion or comment, signed in only.
\i supabase/migrations/20261104130010_opinion_remove_own_grants.sql

-- Spec 2 W1a: the Dating HMAC helpers are the database's own; the
-- exclusion recorder and backfill stay the service role's.
\i supabase/migrations/20261106100010_dating_v2_phone_hmac_grants.sql

-- Spec 2 W5 final (final server review M-1): four twins replayed below
-- (20261106110010, 20261106190010, 20261107120010, 20261119100010) name
-- objects later migrations dropped: W2's get_dating_eligibility(), W3a's
-- get_my_dating_matches(integer), W4a's verify_dating_age,
-- resolve_dating_verification_review and revoke_dating_age_verification,
-- and W5's v1 trait snapshots and generator and
-- get_my_dating_introductions(integer). Applied in migration order (CI's
-- supabase start) each statement is valid; replayed after every migration
-- it is not, and ON_ERROR_STOP ended the harness here. An applied
-- migration is never edited, so each missing object gets an empty
-- stand-in while those twins replay; the block after the last one drops
-- only the stand-ins made here (an object a later migration re-creates is
-- its own and stays).
CREATE TEMP TABLE harness_stubs (kind text NOT NULL, name text NOT NULL);
DO $$
DECLARE
  v_sig text;
BEGIN
  IF to_regclass('public.dating_feature_snapshots') IS NULL THEN
    CREATE TABLE public.dating_feature_snapshots (stub boolean);
    INSERT INTO pg_temp.harness_stubs (kind, name) VALUES ('table', 'public.dating_feature_snapshots');
  END IF;
  FOREACH v_sig IN ARRAY ARRAY[
    'public.build_dating_feature_snapshot(uuid, text)',
    'public.dating_alignment_reasons(jsonb, jsonb)',
    'public.dating_alignment_score(jsonb, jsonb, jsonb)',
    'public.dating_component_similarity(numeric, numeric)',
    'public.dating_has_historical_consent(uuid)',
    'public.dating_healing_gates_hold(uuid)',
    'public.dating_normalize_scalar(numeric, numeric, numeric)',
    'public.dating_set_similarity(jsonb, jsonb)',
    'public.generate_dating_candidates_for_user(uuid, text, text, text)',
    'public.get_dating_eligibility()',
    'public.get_my_dating_introductions(integer)',
    'public.get_my_dating_matches(integer)',
    'public.resolve_dating_verification_review(uuid, text)',
    'public.revoke_dating_age_verification(uuid)',
    'public.run_dating_candidate_generation(text)',
    'public.verify_dating_age(uuid, date, text, uuid, timestamp with time zone)',
    -- Spec 2 W6 final server fix (M-10, W6 T2 N-5/O-1): dropped by W6a, named
    -- by the W5a, W5b and W5c twins (20261119100010, 20261119110010, 20261119120010).
    'private.dating_pair_new(uuid, uuid)',
    'private.dating_caption_has_contact(text)',
    'private.dating_first_messages(uuid, timestamp with time zone)',
    -- Spec 2 W7 final server fix (final server review I-8): dropped by W7a
    -- (20261121100000, the v2 report RPCs take p_also_block), named by the
    -- W1a twin (20261106110010).
    'public.report_dating_match(text, uuid, text, text)',
    'public.report_dating_introduction(text, uuid, text, text)',
    'public.submit_dating_report(text, uuid, text, text)',
    -- Spec 2 W8b Task 5 (R-T5-1): re-created by W8b with p_show_same_gender
    -- (the old signatures dropped), named by the W1a, W5b and W6a twins
    -- (20261106110010, 20261119110010, 20261120100010).
    'public.get_my_dating_today()',
    'public.get_my_dating_introductions()',
    'public.act_on_dating_introduction(text, uuid, text)',
    'public.get_my_dating_matches(boolean)',
    'public.get_dating_messages(uuid, timestamp with time zone, integer)'] LOOP
    IF to_regprocedure(v_sig) IS NULL THEN
      EXECUTE format('CREATE FUNCTION %s RETURNS void LANGUAGE plpgsql AS %L', v_sig, 'BEGIN RETURN; END');
      INSERT INTO pg_temp.harness_stubs (kind, name) VALUES ('function', v_sig);
    END IF;
  END LOOP;
END $$;

-- Spec 2 W1a: every Dating table's and function's client grants re-asserted;
-- introductions, interest actions and matches revoked from the service role (S-5).
\i supabase/migrations/20261106110010_dating_v2_enforcement_survival_grants.sql

-- Spec 2 W1a: prepare_account_deletion stays the service role's.
\i supabase/migrations/20261106120010_dating_v2_account_deletion_grants.sql

-- Spec 2 W1b: anyone reads the open countries; publishing and the session
-- context are the service role's; the tables are no client's.
\i supabase/migrations/20261106130010_dating_v2_country_config_grants.sql

-- Spec 2 W1b: eligibility and the home-summary seam are the database's own.
\i supabase/migrations/20261106140010_dating_v2_eligibility_base_grants.sql

-- Spec 2 W1c: the encrypted answers are no API role's, the service role's
-- included; prompts and settings are the service role's; the key helpers are
-- the database's own.
\i supabase/migrations/20261106150010_dating_v2_profile_fields_grants.sql

-- Spec 2 W1c: the D2-D8 writers are the signed-in app's; their helpers are
-- the database's own.
\i supabase/migrations/20261106160010_dating_v2_setup_writers_grants.sql

-- Spec 2 W1c: the remaining writers and the own-profile readers are the
-- signed-in app's.
\i supabase/migrations/20261106170010_dating_v2_profile_readers_grants.sql

-- Spec 2 W1d: never-introduce is reached through its three RPCs; the
-- filter helper is the database's own.
\i supabase/migrations/20261106180010_dating_v2_never_introduce_grants.sql

-- Spec 2 W1d: the lifecycle RPCs are the signed-in app's; the hard delete,
-- readiness and the parked trigger are the database's own.
\i supabase/migrations/20261106190010_dating_v2_lifecycle_grants.sql

-- Spec 2 W1d: the kill switch, its helpers and its flag trigger are the
-- database's own; publishing and health stay the service role's.
\i supabase/migrations/20261106200010_dating_v2_kill_switch_grants.sql

-- Spec 1 W9d: admin_confirm_content_removal and prepare_account_deletion stay
-- the service role's; the Opinions carry-over's stamps and helpers are no API
-- role's.
\i supabase/migrations/20261107100010_opinion_enforcement_records_grants.sql

-- Spec 1 W9d: complete_sign_up stays the signed-in app's; the restore helper
-- is no API role's.
\i supabase/migrations/20261107110010_opinion_enforcement_restore_grants.sql

-- Spec 2 W2: the open date, eligibility, the candidate check and the gate cron are the database's own; the shim and begin stay the app's.
\i supabase/migrations/20261107120010_dating_v2_gentle_wait_grants.sql

-- Spec 2 W2: the users.path trigger function is no API role's.
\i supabase/migrations/20261107130010_dating_v2_path_pause_grants.sql

-- Spec 2 W2: the reflection table is no API role's; the home and the two reflection RPCs are the app's.
\i supabase/migrations/20261107140010_dating_v2_home_grants.sql

-- Spec 2 W3a: the four owner-read grants revoked (R11); the notice RPCs are the app's; the push helpers are the database's own.
\i supabase/migrations/20261107150010_dating_v2_client_reads_grants.sql

-- Spec 2 W3b: the setup lists RPC is the app's.
\i supabase/migrations/20261107160010_dating_v2_setup_lists_grants.sql

-- Spec 2 W3c: the photo and intent tables lose the client SELECT (R11); the photo RPCs and the storage predicates are the app's; the CSAM recorder and the orphan sweep are the service role's.
\i supabase/migrations/20261107170010_dating_v2_photos_grants.sql

-- Spec 2 W4a: the verification sessions and the service writers are the service role's; the status read and the review-upload predicate are the app's.
\i supabase/migrations/20261109100010_dating_v2_age_assurance_grants.sql

-- Spec 2 W4b: trusted devices are the service role's to write (trust_dating_device); the device check stays the app's.
\i supabase/migrations/20261109110010_dating_v2_trusted_devices_grants.sql

-- Spec 2 W5a: matching (twin of 20261119100000)
\i supabase/migrations/20261119100010_dating_v2_matching_grants.sql


-- Spec 2 W5b: Today (twin of 20261119110000)
\i supabase/migrations/20261119110010_dating_v2_today_grants.sql

-- Spec 2 W5b Task 7b: Block on the card (twin of 20261119115000)
\i supabase/migrations/20261119115010_dating_v2_block_grants.sql

-- Spec 2 W5c: signals (twin of 20261119120000)
\i supabase/migrations/20261119120010_dating_v2_signals_grants.sql

-- Spec 2 W5 final (M-1): the stand-ins made above go (only those).
-- Spec 2 W6 final server fix (M-10): after the last twin that names one (W5c's).
-- Spec 2 W6a: the chat (twin of 20261120100000). Spec 2 W8b Task 5: above
-- the stand-ins' drop, as it names two W8b re-created reads' old signatures.
\i supabase/migrations/20261120100010_dating_v2_chat_grants.sql

DO $$
DECLARE
  r record;
BEGIN
  FOR r IN SELECT s.kind, s.name FROM pg_temp.harness_stubs AS s LOOP
    EXECUTE format(CASE r.kind WHEN 'table' THEN 'DROP TABLE %s' ELSE 'DROP FUNCTION %s' END, r.name);
  END LOOP;
END $$;
DROP TABLE pg_temp.harness_stubs;

-- Spec 2 W6b: the chat safety pipeline (twin of 20261120110000)
\i supabase/migrations/20261120110010_dating_v2_chat_safety_grants.sql

-- Spec 2 W6c: the guided conversation, the check-in, the purge (twin of 20261120120000)
\i supabase/migrations/20261120120010_dating_v2_chat_guided_grants.sql

-- Spec 2 W7a: reports, restrictions, appeals (twin of 20261121100000)
\i supabase/migrations/20261121100010_dating_v2_reports_grants.sql

-- Spec 2 W7b: the moderation console (twin of 20261121110000)
\i supabase/migrations/20261121110010_dating_v2_moderation_console_grants.sql

-- Spec 2 W7c: escalations, the law-enforcement log (twin of 20261121120000)
\i supabase/migrations/20261121120010_dating_v2_escalations_grants.sql

-- Spec 2 W8b: the traveller (twin of 20261122100000)
\i supabase/migrations/20261122100010_dating_v2_traveller_grants.sql

-- Spec 2 W9: the couple link (twin of 20261123100000)
\i supabase/migrations/20261123100010_dating_v2_couple_link_grants.sql

-- Spec 2 W10: the launch guards (twin of 20261124100000)
\i supabase/migrations/20261124100010_dating_v2_launch_guards_grants.sql

-- Planning personalised starters: the offers ledger is server-only (twin of 20261203400000)
\i supabase/migrations/20261203400010_planning_personalised_starters_grants.sql

-- Journal onboarding Spec 2: planning_setups is server-only (twin of 20261203500100)
\i supabase/migrations/20261203500110_planning_setup_grants.sql

-- Planning partner ticks: planning_tick_seen is server-only (twin of 20261204100000)
\i supabase/migrations/20261204100010_planning_partner_ticks_grants.sql

-- Subscriptions phase 1: flags and AI fair use.
\i supabase/migrations/20270110100010_subscriptions_flags_fair_use_grants.sql

-- Subscriptions phase 1: entitlements and premium_tier.
\i supabase/migrations/20270110100030_subscription_entitlements_grants.sql

-- Subscriptions phase 1: the trial.
\i supabase/migrations/20270110100050_subscription_trials_grants.sql

-- Subscriptions phase 1: RevenueCat sync.
\i supabase/migrations/20270110100070_subscription_sync_grants.sql

-- Subscriptions phase 2: state names.
\i supabase/migrations/20270110100110_subscription_state_names_grants.sql

-- Subscriptions phase 3: premium_allows.
\i supabase/migrations/20270110100210_premium_allows_grants.sql
-- Subscriptions phase 3: premium start locks.
\i supabase/migrations/20270110100230_premium_start_locks_grants.sql
-- Chat notices that open what they are about.
\i supabase/migrations/20270110100510_chat_notice_targets_grants.sql

-- Chat file sharing: file_name insert + both columns readable.
\i supabase/migrations/20270110100610_chat_files_grants.sql

-- Plans shared in the chat: the plan link insert + link and card readable.
\i supabase/migrations/20270110100710_chat_plan_shares_grants.sql

-- Contacts shared in the chat: the card insert + readable.
\i supabase/migrations/20270110100810_contacts_chat_grants.sql

-- Contacts phase 3: a table contact column and a checklist item contact.
\i supabase/migrations/20270110101010_planning_contacts_tables_items_grants.sql

-- Send location phase 2: live shares are RPC-written; members read the times
-- only (never a point from the table).
\i supabase/migrations/20270110101410_live_location_grants.sql

-- Send location phase 3: the location request ledger is readable by no
-- client; the RPCs answer the hour and the private check.
\i supabase/migrations/20270110101510_location_request_grants.sql
