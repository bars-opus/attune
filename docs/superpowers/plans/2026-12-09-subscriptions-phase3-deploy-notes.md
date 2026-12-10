# Subscriptions Phase 3 — deploy notes (owner runs these)

Phase 3 adds the locks. With `subscriptions_enabled` off, nothing changes: every check allows, no Plus mark shows, the manual's Plans topic and its two "With a plan" lines stay hidden.

What is locked is only **starting** something new. Accepting a partner's invitation, carrying on a journey under way, reading, and anything already made stay open. Safety is never locked.

## Before the app build

1. **Database:** `supabase db push` applies 4 new migrations (on top of Phases 1–2 if those aren't pushed yet):
   - `20270110100200_premium_allows.sql` + `20270110100210_premium_allows_grants.sql`: `premium_allows(user, need)` and `require_premium(user, need)`.
   - `20270110100220_premium_start_locks.sql` + `20270110100230_premium_start_locks_grants.sql`:
     - the `game_sessions` trigger: inserting a Spicy or Intimate session, or changing a session's tone to one, needs Couples (moving between Spicy and Intimate stays open);
     - the `thirty_six_question_journeys` trigger: a new journey, or re-opening a finished one, needs Couples;
     - `create_planning_entry` and `create_planning_category_from_gallery` now lock and call two internal cores (`planning_create_entry_core`, `planning_create_category_from_gallery_core`, no client grant);
     - `planning_setup_category`, `planning_setup_plan` and `plan_planning_date_idea` are re-created to call the cores unlocked: couples journal setup, new notes and date-idea plans stay free.
2. **Functions:** `supabase functions deploy ai-assist ai-understand ai-sessions ai-together analyse-journal-entry`. All five now use `_shared/premium_gate.ts`. A refusal is HTTP 402 `{code: "PREMIUM_REQUIRED", need}`; the journal answers 200 `{status: "premium"}`.
   - `generate-thirty-six-reflection` is **not** redeployed. Reflections finish a journey and stay free; only starting a journey is locked.
3. **CI:** `.github/workflows/tests.yml` now also runs `_shared/premium_gate.test.ts` in the deno-w9 job.

## What each plan opens (flag on)

| Without a plan | Couples adds | Solo adds |
|---|---|---|
| Chat, check-in, this week's Pulse, Planning core and calendar, blank plans, journal writing and search, Connecting / Romantic / Playful tones, Word Hunt, Snakes and Ladders, all safety | New 36 Questions journeys, Spicy and Intimate tones, Ask Attune and AI sessions, Together AI (Get 3 ideas, Fill in), new insights, Pulse history, plan templates and gallery, Home & bills v2 | Journal reflections and Patterns, Your weeks (`/pulse/mine`) |

## Manual check (flag on, a pair with no plan and no trial)

4. **Games:** Spicy and Intimate rows show the Plus mark. A tap opens the paywall, and closing it starts nothing. Connecting starts. The 36 Questions hub tile shows the mark; a new journey opens the paywall, and the next chapter of a journey under way still sends the invitation.
5. **Chat:** long-press a message → Ask Attune is marked and its sheet opens. "Get ideas" opens the paywall. "Possible ways to read this" still goes to the server, whose safety check runs first; a plain message then shows the Plus card. A chat invite to a new 36 Questions journey says "Starting a new 36 Questions journey is part of Plus. See Settings > Plan."
6. **Pulse:** this week's score and the check-in show. The history card reads "Pulse history is part of Plus." and See plans opens the paywall. "Your weeks" under Your week (shown only while subscriptions are on) is marked and opens the **Solo** paywall.
7. **Planning:** couples journal setup (first open) finishes without a plan. New plan starts on "Start blank". "Use template" is marked and opens the paywall. A new note and a date-idea plan still work. Bills made with v2 show in the v1 view.
8. **Journal:** a new entry shows "Reflections are part of Solo." under any reflection already there. Patterns reads "Patterns are part of Solo." Buying Solo from that card removes it, asks for the reflection again and reloads Patterns.
9. **Flag off:** no marks anywhere, no "Your weeks" row, everything starts as before.

## Open items for the owner

- **Ask Attune tray mark, and the chat game picker's mark:** not added. Both live in `chat_screen.dart` / `chat_moments_row.dart`, which you are editing on main. Both locks already work (the tray goes through the session sheet's guard; the server refuses the invite). The marks are a small follow-up once your chat edits land.
- **Decisions:**
  - "Richer views" and the calendar month: not locked. Planning core and the calendar are daily, shared use (spec §4.3), and "richer views" is not defined. Say if any view should be Plus.
  - The Plus copy: "This is part of Plus.", "Pulse history is part of Plus.", "New insights are part of Plus.", "Reflections are part of Solo.", "Patterns are part of Solo.", "Your weeks are part of Solo.", and the invite line above.
  - The tone list: Spicy and Intimate need Couples; Connecting, Romantic and Playful stay free (spec §4.3).
  - Date-idea plans and the plan gallery: date-idea plans are free (Date nights core flow); the gallery is locked like templates. Either is one line to flip.
- **Client-only locks:** held insights, Pulse history and Your weeks are hidden in the app, but the rows stay readable through RLS (the reader's own or the couple's data). A server read lock is a later option.
