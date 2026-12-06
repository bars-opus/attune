-- Game pushes never name the game (owner, 2026-12-06): a lock screen is
-- seen by whoever holds the phone, and "Truth or Dare: your turn" says
-- what the couple is doing. The game type rides in the push's data for the
-- tap; the title and body stay neutral. Runtime copy is pinned in
-- game_turn_push_contracts; this guards every writer's source.
-- Run on attune_spec3a only.
BEGIN;
DO $$
DECLARE r record; v_bad text := '';
BEGIN
  FOR r IN
    SELECT p.proname, p.prosrc FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
     WHERE n.nspname = 'public'
       AND p.proname IN ('game_queue_turn_push', 'notify_game_invite', 'paint_ball_resolve_penalty')
  LOOP
    IF r.prosrc ~* 'game_type_display_name'
       OR r.prosrc ~* '''(paint ball|snakes and ladders|word hunt|this or that|truth or dare|36 questions|mirror|sliding scale|scenario)[^'']*'''
    THEN
      v_bad := v_bad || E'\n  ' || r.proname;
    END IF;
  END LOOP;
  IF v_bad <> '' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a game push names the game:%', v_bad;
  END IF;
  IF (SELECT count(*) FROM pg_proc WHERE proname IN
       ('game_queue_turn_push', 'notify_game_invite', 'paint_ball_resolve_penalty')) <> 3 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a game push writer moved; the guard reads nothing';
  END IF;
END $$;
ROLLBACK;
