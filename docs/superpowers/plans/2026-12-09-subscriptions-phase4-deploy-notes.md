# Subscriptions Phase 4 — deploy notes (owner runs these)

Phase 4 adds the free month's two reminders, the lifecycle notes (a plan that lapsed, a Couples cover that ended with the relationship), and a copy and accessibility pass. With `subscriptions_enabled` off, nothing changes: no use is recorded, no reminder is queued, and `notes` is empty.

## Before the app build

1. **Database:** `supabase db push` applies 6 migrations (on top of Phases 1–3 if those aren't pushed yet):
   - `20270110100300_subscription_trial_uses.sql` + `_grants` (`100310`):
     - the `subscription_trial_uses` table: which premium features were used during the free month, names only, one row per person per feature;
     - `note_trial_use`, `premium_allows_noting` (service role) and `note_my_trial_use` (app; only `pulse_history` and `insights`);
     - the two start-lock triggers and the two Planning RPCs re-created to note a use.
   - `20270110100320_subscription_trial_reminders.sql` + `_grants` (`100330`):
     - `trial_feature_labels`, `trial_stage`, `trial_note_body` (the one source of the copy) and `enqueue_trial_reminders`;
     - **a pg_cron job `enqueue-trial-reminders` every 15 minutes.** It skips people with push switched off or in a quiet state (a hard time, a loss);
     - two triggers cancel a reminder still held by quiet hours when the couple ends or pauses, or starts paying, overnight.
   - `20270110100340_subscription_notes.sql` + `_grants` (`100350`):
     - the `subscription_notes` and `subscription_note_dismissals` tables;
     - the trigger `subscription_cover_end_notes` on `relationships` (status change from active/paused to ended/archived);
     - `dismiss_plan_note` (app);
     - `my_subscription_state` re-created with one new key, `notes`.
2. **Functions:** `supabase functions deploy ai-assist ai-understand ai-sessions ai-together`. Each now names its feature to `_shared/premium_gate.ts` (`ask_attune`, `ask_attune`, `ai_sessions` or `ai_sessions_private`, `ai_ideas`), which calls `premium_allows_noting`. A private AI session is its creator's own use and is never named to the partner. The journal function is unchanged: personal AI is never recorded or named.
3. **Push routing:** no function change. `process-scheduled-notifications` already passes `type`; the app opens Settings → Plan for `trial_reminder`.

## Checks after the push (SQL editor)

```sql
-- the cron job exists
select jobname, schedule from cron.job where jobname = 'enqueue-trial-reminders';
-- reminders queued so far (should be none before any couple reaches day 25)
select user_id, source_key, scheduled_for, status, metadata->>'body'
from public.scheduled_notifications where metadata->>'type' = 'trial_reminder' order by created_at desc limit 20;
-- what a couple used (names only)
select * from public.subscription_trial_uses order by first_used_at desc limit 20;
```

## Manual check (flag on, sandbox)

4. **Day 25:** on a test couple, move the trial so day 25 has passed:
   `update public.relationship_trials set started_at = now() - interval '25 days', ends_at = now() + interval '5 days' where relationship_id = '<rel>';`
   - Then run `select public.enqueue_trial_reminders();`. It returns 2: one push each.
   - Each push reads "Your free month of Couples runs until {date}. …".
   - Tapping it opens Settings → Plan, which shows the same words in a note with See plans and Dismiss.
5. **Names:** have A open Ask Attune and B start 36 Questions.
   - A's reminder names both.
   - B's names only 36 Questions.
   - Spicy or Intimate use reads "more game tones" on the push and "Spicy and Intimate games" in the app.
6. **Last day:** `ends_at = now() + interval '6 hours'`, then run the job again. It returns 2, and the note says "ends on …".
7. **Quiet hours:** a reminder queued after 22:00 in the recipient's zone goes out at 08:00, still before the month ends.
8. **Paused couple:** no push. The note still shows in Settings → Plan.
9. **Ending:** with a Couples plan covering the pair, end the relationship.
   - The partner's Me home and Settings → Plan show "The Couples plan that covered you ended with the relationship…" with See Solo.
   - The payer sees "Your Couples plan is for two…" with the store link.
   - There is no push for either.
10. **Plan lapsed:** after a sandbox plan expires, Settings → Plan shows "Your {Solo|Couples} plan ended on {date}. Everything you made stays." for 30 days. There is no pop-up.

## Open items for the owner

- **Couples' in-app note placement:** couples live in the Chat tab, so for them the free-month note shows in Settings → Plan, in the Plan row and through the push. A one-line note in the chat (Quick actions or Chat details) waits for your chat edits to land (`chat_screen.dart`, `chat_moments_row.dart`, `chat_settings_static_rows.dart`).
- **Decisions in the copy** (one SQL function, `trial_note_body`, to change):
  - "Your free month of Couples runs until {date}. You've been using …"
  - "Your free month of Couples ends on {date}. … Everything you made stays."
  - "It includes AI sessions, 36 Questions, Pulse history and more." (when nothing was used)
  - "more game tones" on the lock screen
- **Download my data and the purge:** `subscription_trial_uses` and `subscription_notes` are not yet in the export or the 12-month purge. Say if they should be.
- **No note when a partner's plan simply lapses** (no ending): the covered partner's Plan row just says Free. Say if they should get a note.
- **Not named in reminders:**
  - bills v2 (locked in the app only, so there is no server signal);
  - personal journal AI and Your weeks (personal, never named, by design).
