-- Subscriptions phase 4 (design §7): which premium features a couple used
-- during the free month, by name only, so the day-25 and last-day reminders
-- can say "You've been using AI sessions and 36 Questions". One row per
-- person per feature (first use); nothing is counted. Grants in 100310.
--
-- Shared features (both partners see them by nature) are named to both;
-- own features only to the person who used them (trial_feature_labels,
-- 100320). A private AI session is its creator's own use: its existence is
-- never disclosed to the partner (AI sessions design), so it has its own
-- key. Personal journal AI and Solo-only features are never noted.
BEGIN;

CREATE TABLE IF NOT EXISTS public.subscription_trial_uses (
  relationship_id uuid NOT NULL REFERENCES public.relationships(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  feature text NOT NULL CHECK (feature IN (
    'ai_sessions', 'ai_sessions_private', 'thirty_six', 'game_tones', 'planning_templates',
    'ask_attune', 'ai_ideas', 'insights', 'pulse_history')),
  first_used_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (relationship_id, user_id, feature)
);
ALTER TABLE public.subscription_trial_uses ENABLE ROW LEVEL SECURITY;

-- Notes a use only while the flag is on and the person's current couple is
-- on its free month with no paid cover. Never raises: a reminder's wording
-- must never break the thing being started.
CREATE OR REPLACE FUNCTION public.note_trial_use(p_user uuid, p_feature text)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_rel public.relationships;
BEGIN
  IF p_user IS NULL OR NOT public.feature_flag_on('subscriptions_enabled') THEN RETURN; END IF;
  v_rel := public.current_relationship_of(p_user);
  IF v_rel.id IS NULL
     OR NOT EXISTS (SELECT 1 FROM public.relationship_trials t
                    WHERE t.relationship_id = v_rel.id AND t.ends_at > now())
     OR public.couples_coverer(v_rel.id) IS NOT NULL THEN
    RETURN;
  END IF;
  INSERT INTO public.subscription_trial_uses (relationship_id, user_id, feature)
  VALUES (v_rel.id, p_user, p_feature)
  ON CONFLICT DO NOTHING;
EXCEPTION WHEN OTHERS THEN
  RAISE WARNING 'subscription_trial_use_failed %', SQLSTATE;
END;
$$;

-- premium_allows, for the AI edge functions: the same answer, and a use is
-- noted when the start is allowed.
CREATE OR REPLACE FUNCTION public.premium_allows_noting(p_user uuid, p_need text, p_feature text)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_ok boolean := public.premium_allows(p_user, p_need);
BEGIN
  IF v_ok THEN PERFORM public.note_trial_use(p_user, p_feature); END IF;
  RETURN v_ok;
END;
$$;

-- For the two premium views the app shows without a server call (Pulse
-- history, insights). Anything else is ignored: a client can only claim a
-- view, never an AI use.
CREATE OR REPLACE FUNCTION public.note_my_trial_use(p_feature text)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF p_feature IN ('pulse_history', 'insights') THEN
    PERFORM public.note_trial_use(auth.uid(), p_feature);
  END IF;
END;
$$;

-- The start locks from 20270110100220, unchanged, plus the note after the
-- lock has let the start through.
CREATE OR REPLACE FUNCTION public.premium_game_session_start_lock()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF auth.uid() IS NULL OR coalesce(auth.role(), '') = 'service_role' THEN
    RETURN NEW;
  END IF;
  -- An UPDATE into a premium tone is a start too; moving between the two
  -- premium tones (the intimate -> spicy decline fallback) is not.
  IF NEW.game_type IN ('truth_or_dare', 'this_or_that') AND NEW.tone IN ('spicy', 'intimate')
     AND (TG_OP = 'INSERT' OR OLD.tone IS NULL OR OLD.tone NOT IN ('spicy', 'intimate')) THEN
    PERFORM public.require_premium(auth.uid(), 'couples');
    PERFORM public.note_trial_use(auth.uid(), 'game_tones');
  END IF;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.premium_journey_start_lock()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF auth.uid() IS NULL OR coalesce(auth.role(), '') = 'service_role' THEN
    RETURN NEW;
  END IF;
  -- Re-opening a finished or ended journey is a new journey too.
  IF TG_OP = 'INSERT' OR (NEW.status = 'in_progress' AND OLD.status IS DISTINCT FROM 'in_progress') THEN
    PERFORM public.require_premium(auth.uid(), 'couples');
    PERFORM public.note_trial_use(auth.uid(), 'thirty_six');
  END IF;
  RETURN NEW;
END;
$$;

-- The two Planning RPCs from 20270110100220, noting a template use after the
-- core (which holds the lock) returns. New notes always open from the notes
-- template with no choice offered, so they are not a template use.
CREATE OR REPLACE FUNCTION public.create_planning_entry(p_id uuid, p_category_id uuid, p_title text, p_use_template boolean, p_currency text,
                                                 p_answers jsonb DEFAULT NULL)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_result jsonb;
BEGIN
  v_result := public.planning_create_entry_core(p_id, p_category_id, p_title, p_use_template, p_currency, p_answers, true);
  IF coalesce(p_use_template, false)
     AND (SELECT c.seed_key FROM public.planning_categories c WHERE c.id = p_category_id) IS DISTINCT FROM 'notes' THEN
    PERFORM public.note_trial_use(auth.uid(), 'planning_templates');
  END IF;
  RETURN v_result;
END;
$function$;

CREATE OR REPLACE FUNCTION public.create_planning_category_from_gallery(p_id uuid, p_relationship_id uuid, p_gallery_key text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_result jsonb;
BEGIN
  v_result := public.planning_create_category_from_gallery_core(p_id, p_relationship_id, p_gallery_key, true);
  PERFORM public.note_trial_use(auth.uid(), 'planning_templates');
  RETURN v_result;
END;
$$;

COMMIT;
