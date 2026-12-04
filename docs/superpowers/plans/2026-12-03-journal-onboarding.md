# Journal onboarding — Implementation Plan

> Subagent-driven, 3 specs built in order (Spec 2 depends on Spec 1). Each: tests first, independent review, fix pass; final whole-feature review. Checklist v3.1 evidence for Spec 2 (rules choosing questions and plans).

**Goal:** A new couple is asked About us once, wherever they arrive first; the couples journal sets itself up from those answers before anything is created; the personal journal opens with a purpose and a starting point for patterns.

**Owner-approved shape (2026-12-03, in chat):**
- About us is one shared couple profile: any question either partner already answered is never asked again, in any entry point.
- Chat: a gentle card, never a gate. Messaging is never blocked.
- Couples journal: a short setup shown BEFORE the first home read (the first home read seeds starter categories, which are add-only — a long-distance couple seeded before answering would keep Home & bills/Groceries). Max 3 screens. One partner sets it up; the other is not asked again and sees "<Name> set up your journal".
- Personal journal: one-screen purpose choice + a first prompt that fits; quizzes are offered, never required; the Patterns tab shows a "Where you're starting" card offering the ungated quizzes (What feels loving, attachment); a finished quiz becomes the first private insight there.

## Global constraints
- Flutter 3.29.1, Riverpod 2.6, GoRouter. Reuse existing widgets (AppChoiceCard, PathCard, InfoRowWidget, CardInkWell, CircleAppBar/CircleBackButton, SemanticContainerWidget, SchimmerSkeletonLines, AppButton, IntroGuideWidget, About us `_StepFrame`/flow). Never a second version of a widget — extract shared if needed.
- Never `dart format` existing files (new files only). Don't touch Games, Opinions client code, Profile screen, `auth_exports.dart`. Never update the 3 healing journal_list goldens.
- Copy: never "you both"/"both of you" — use the couple's chosen name (coupleNameProvider / coupleLabel) or the partner's first name. Question + answers read as one sentence, intent not status, sentence case. Nothing says "AI". Displayed dates via MyDateFormat.
- Every field screen unfocuses on outside tap (excludeFromSemantics). Reduce Motion respected; 200% text fits; screen-reader labels/headers.
- Self-facing insight rules (permanent): a personal insight never names or implies the partner; nothing combines both partners' personal data.
- Server: new migrations after `20261203400010`, a `_grants.sql` sibling per schema migration, explicit REVOKE PUBLIC/anon + GRANT authenticated for client RPCs (hosted has no default grants). SQL contracts only on `attune_spec3a` or clones you create and drop; never attune_test; never run local_pg_setup.sh / local_pg_grants.sql.
- One flag `journal_onboarding` (feature_flags, seeded ON, cached last value like the dictation flag) gates all three specs; off = today's behaviour exactly.
- l10n keys in lib/i10n/app_en.arb (regen: `flutter gen-l10n --arb-dir=lib/i10n --template-arb-file=app_en.arb --output-dir=lib/i10n/generated --output-localization-file=app_localizations.dart --no-synthetic-package`) for new user-facing strings in new widgets.
- No commits, no deploys.

## Spec 1 — "Ask once" About us + chat card
- `AboutUsQuestionFlow` accepts an ordered subset of questions (e.g. `questions: [stage, living, children]`) besides today's full sequence and `only:` single; the subset shows a step counter over its own length and finishes back to the caller. Keep `only:` and full flows byte-for-byte in behaviour (existing tests stay green).
- Shared helper `aboutUsMissing(CoupleProfile?, {required List<AboutUsQuestion> core})` → the core questions not yet answered by either partner (stage, living, children = "core"). Used by Spec 1 and Spec 2.
- Empty couple chat (`chat_empty_state.dart` / where the manual-topic cards render): an "About us" card first when the flag + `coupleProfileEnabledProvider` are on, the couple is linked, and any core question is missing. Opens the flow with only the missing core questions. "Not now" hides the card for this account on this device (per-account store like MeDeviceStore, cleared on sign-out via device wipes); answering all core questions hides it everywhere. Card copy: title "About us", subtitle "A few quick answers so plans, reminders and ideas fit <couple name>." (couple name via coupleLabel; placeholder "Couples").
- Tests: helper; flow subset (counter, skip, save, finish); card visibility matrix (flag off, not linked, all answered, partner answered, Not now); 200% text; a11y.

## Spec 2 — Couples journal setup
Server (one migration pair):
- `planning_setups(relationship_id PK, state text CHECK in ('completed','skipped'), by_user uuid, at timestamptz)`, RLS on, no client table grants.
- `get_planning_setup(p_relationship_id)` → `{needs_setup bool, by_name text|null, state text|null}`; member check; NEVER seeds. `needs_setup` = no planning_setups row AND the couple has no planning_categories rows at all (existing couples never see setup).
- `complete_planning_setup(p_relationship_id, p_answer jsonb, p_picks text[])`: member check; per-couple advisory lock (same lock as ensure_starters); if a row exists → return `{already: true, by_name}` and create nothing; else insert row (completed, by caller), run `planning_v2_ensure_starters` (profile already saved by the client), then create the plans below, all in one transaction. Idempotent.
- `skip_planning_setup(p_relationship_id)`: records skipped (if no row), returns like get.
- Plans created (titles, categories by seed_key; all via existing internal create/instantiate helpers so templates apply):
  - Step-2 answers: engaged `{"wedding_date": "YYYY-MM-DD"|null}` → Wedding plan "Our wedding" with its date block set when given. long_distance `{"next_visit": "YYYY-MM-DD"|null}` → Next visit plan "Our next visit" with date. living together `{"bills": ["rent","electricity","water","internet","tv","other"]}` → Home & bills plan "This month" whose Bills checklist keeps only the picked bills (in template order). dating `{"date_ideas": [..]}` from a fixed list (Dinner out, Movies, Cooking together, Walks, Live music, Games night, Trying new food) → Date nights plan "Date ideas" with a checklist of the picks. married → no server answer (the client uses About us `only: anniversary`).
  - Step-3 picks (`trip`, `saving`, `moving`, `wedding`, `baby`, `todos`): trip → Trips "Our next trip"; saving → Goals "Saving for something" ; moving → gallery Moving house category (create_from_gallery semantics, once) + plan "Our move"; wedding → Wedding "Our wedding" unless step 2 made it; baby → Baby "Our baby" ; todos → To-dos "This week". A pick whose category doesn't exist (e.g. wedding for a non-engaged couple) creates it the same way the gallery does. Unknown pick → invalid_input.
  - Contracts: needs_setup matrix; no seeding before complete; complete seeds with the profile then creates plans; each answer/pick; race (two completes in parallel → one set, second gets already); skip; grants; existing couple never needs setup.
Client:
- `PlanningHomeScreen` entry: when the flag is on, read `get_planning_setup` first (skeleton while loading; on error fall through to today's home). `needs_setup` → a full-screen setup flow (new screen, route-free push or replacement inside the journal) before the home's first read.
- Screen 1: About us missing core questions (Spec 1 subset flow, embedded or pushed); skipped entirely when none are missing or About us is off.
- Screen 2: one question by profile (stage engaged → wedding date; else living long_distance → next visit date; else living together → bills multi-select; else stage married → About us anniversary single question; else dating → date ideas multi-select; nothing known → skip screen 2). Date pickers via the app's existing date field widget; "Not sure yet" allowed.
- Screen 3: "What's on your minds right now?" multi-select AppChoiceCard list of the six picks, ordered by fit (engaged: wedding first; expecting: baby first; long distance: trip first), omitting what screen 2 already created. Continue with none picked is allowed.
- Finish → complete RPC → home loads (now seeded) with Recent showing the new plans; a small calm confirmation. "Skip setup" on every screen → skip RPC → home. `already` → home with an info line "<Name> set up your journal" once.
- The partner who didn't set up sees, on their first open after it was completed by the other, a one-time line "<Name> set up your journal" (per-account seen store).
- Tests: routing matrix (flag off; needs false; needs true; error), each screen-2 branch, picks ordering/omission, complete/skip/already payloads, offline (error shows calm retry, never seeds), 200% text, reduce motion.

## Spec 3 — Personal journal first-run
- First open of the Reflection journal (per account, flag on, no entries yet): one screen "What would you like this journal for?" with three AppChoiceCards — "To understand myself", "To work through something", "To notice my patterns" (one choice; Skip allowed). Stored per account (server if a per-user settings place for the reflection journal exists; else per-account local store). The first New entry uses a prompt from a small set matching the choice (3 prompts each; random among them), else today's random prompt.
- Patterns tab, while there aren't enough entries: a "Where you're starting" card above the empty state offering "What feels loving" and the attachment quiz (the ungated ones; never the clinical-gated two), each via existing routes. When the user has a completed result (own psych_profiles row), the card shows it as a first private insight in self-facing words (one line per completed quiz, e.g. "What feels loving to you: words and time together." / attachment phrased gently from the existing result copy), with "See more" to the existing result screen. Never mentions a partner.
- Tests: first-run once per account; choice → prompt set; Skip; Patterns card states (none done, one done, both done); clinical-gated quizzes never offered; 200% text; goldens only where intended.
