-- supabase/migrations/20270110100200_premium_allows.sql
-- Subscriptions phase 3: the one question every lock asks. Couples
-- includes Solo; Solo never unlocks couple features (design §4.2). With
-- subscriptions_enabled off premium_tier answers 'couples', so everything
-- is allowed, exactly as Attune behaves today.
CREATE OR REPLACE FUNCTION public.premium_allows(p_user uuid, p_need text)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT CASE
    WHEN p_user IS NULL OR p_need IS NULL THEN false
    WHEN p_need = 'couples' THEN public.premium_tier(p_user) = 'couples'
    WHEN p_need = 'solo' THEN public.premium_tier(p_user) IN ('solo', 'couples')
    ELSE false END;
$$;

-- The caller's own answer, for the app.
CREATE OR REPLACE FUNCTION public.my_premium_allows(p_need text)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT public.premium_allows(auth.uid(), p_need);
$$;

-- Raises subscriptions:premium_required:<need> unless p_user may start
-- something needing p_need. For locks inside RPCs and triggers.
CREATE OR REPLACE FUNCTION public.require_premium(p_user uuid, p_need text)
RETURNS void LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF NOT public.premium_allows(p_user, p_need) THEN
    RAISE EXCEPTION 'subscriptions:premium_required:%', p_need USING ERRCODE = 'P0001';
  END IF;
END;
$$;
