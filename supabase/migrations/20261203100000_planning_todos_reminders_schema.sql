-- Planning to-dos and reminders, schema
-- (docs/superpowers/plans/2026-12-03-planning-todos-reminders.md, Task 1).
--   * notification_settings gains two opt-ins: planning_todo_reminders
--     (on by default: a morning push on an item's due day) and
--     planning_goal_nudges (off by default: a weekly push when a goal falls
--     behind its pace). A missing row reads as these defaults (coalesce).
--   * planning_reminder_log: the private ledger behind "once per item,
--     ever" (kind 'todo', period '') and "once per goal per ISO week"
--     (kind 'goal', period 'IYYY-IW'). UUIDs and a week string only. RLS on,
--     no policies; no client grants (20261203100010).
--   * Two partial indexes on planning_block_items: the couple's open to-dos
--     (list_planning_todos) and open dated items by due date (the job).
--   * A partial index on the people who opted into goal nudges.
--   * feature_flags 'planning_reminders', seeded on (owner 2026-12-03): the
--     rollback switch for every reminder push.
BEGIN;
SET LOCAL lock_timeout = '5s';

ALTER TABLE public.notification_settings
  ADD COLUMN IF NOT EXISTS planning_todo_reminders boolean NOT NULL DEFAULT true;
ALTER TABLE public.notification_settings
  ADD COLUMN IF NOT EXISTS planning_goal_nudges boolean NOT NULL DEFAULT false;

CREATE TABLE IF NOT EXISTS public.planning_reminder_log (
  kind text NOT NULL CHECK (kind IN ('todo', 'goal')),
  subject_id uuid NOT NULL,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  period text NOT NULL DEFAULT '',
  sent_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (kind, subject_id, user_id, period)
);
ALTER TABLE public.planning_reminder_log ENABLE ROW LEVEL SECURITY;

CREATE INDEX IF NOT EXISTS planning_block_items_todo_idx
  ON public.planning_block_items (relationship_id)
  WHERE deleted_at IS NULL AND checked_at IS NULL
    AND (assigned_to IS NOT NULL OR due_date IS NOT NULL);

CREATE INDEX IF NOT EXISTS planning_block_items_due_open_idx
  ON public.planning_block_items (due_date)
  WHERE deleted_at IS NULL AND checked_at IS NULL AND due_date IS NOT NULL;

CREATE INDEX IF NOT EXISTS notification_settings_goal_nudges_idx
  ON public.notification_settings (user_id)
  WHERE planning_goal_nudges;

INSERT INTO public.feature_flags (key, enabled) VALUES ('planning_reminders', true)
ON CONFLICT (key) DO NOTHING;

COMMIT;
