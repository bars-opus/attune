-- Grants for 20261214102700_planning_photo_videos.
REVOKE ALL ON FUNCTION public.planning_v2_photo_files(jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.add_planning_video(uuid, text, integer, integer, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.add_planning_video(uuid, text, integer, integer, integer) TO authenticated;
