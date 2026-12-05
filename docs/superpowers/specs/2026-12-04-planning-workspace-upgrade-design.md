# Planning workspace upgrade — design

Date: 2026-12-04 · Status: approved in conversation by the owner (approaches, Round 1, Rounds 2–7, Wishlist two sides, Baby names private until match, no backward compatibility pre-launch); approved by the owner 2026-12-04.

## Intent and the why

The plan page ("the workspace": the page of blocks behind every Planning plan) should be the best set of tools a couple can get — not a notes page with widgets. Each starter template should do its job as well as a dedicated single-purpose app (a goal tracker, a shopping list, a to-do app), and better where two people share it. The owner's words: lead with what only a couple's app can do, and bring in the single-app basics wherever they fit naturally ("both together"). Dictation (2026-12-03) was the first step in this direction.

The personal journal (text + photo only today) is a **separate project after this one**: it needs journalling tools (prompts, mood, on this day), not checklists.

## What exists today (audit 2026-12-04, summarised)

- Blocks: text, checklist, date, table, photo, link, place, expenses, budget, date poll, countdown, progress, dual clock (`lib/features/planning/data/planning_models.dart`).
- Item row (`supabase/migrations/20261012200000_planning_v2_schema.sql:105-140`): text, section, checked_at/by, assigned_to, due_date, version, money fields, cells, votes. No notes, priority, recurrence, quantity, sub-items, reminder time. `created_by` is sent but never parsed; `moveItem` exists in the repository but no UI calls it.
- Realtime is a refetch signal; item edits are version-checked (a clash keeps the partner's edit, mine is dropped with a snackbar). The offline outbox covers only ticks and item adds (`domain/planning_outbox.dart`).
- Reminders: one push per person per local day, 08:00–11:00, for items due that day; once per item, ever; assignee or both if unassigned (`20261203100300_planning_reminders_job.sql`). No push when a partner adds, edits or assigns.
- Template gaps: Groceries has no quantity/price and its budget always shows 0; Wishlist is a shared table (no secret claim; budget 0 for newer couples); To-dos is a plain checklist; Goals shows only the current value (no history, contributions lack who/when); Diet's "Cook at home" never resets; bills repeat only via manual "Start next one"; Wedding guests cap at 50 rows; Baby names has one shared "We both love it" box; Next visit's countdown is blank until a poll locks.

## Goals

1. Every list item can carry the single-app basics (notes, quantity, important, repeat, sub-steps, reorder) without making a plain checklist look busy.
2. Every item says who and when, and can be shared as Me / partner / Us or asked of the partner.
3. Reminders and partner activity are useful and calm.
4. Each template does its job end to end, couple-native first (Rounds 2–7).
5. Robust: offline edits survive, clashes don't silently lose work, limits fit real use.

## Non-goals

- The personal journal (next project).
- Currency conversion, bank connections, barcode scanning, recipe import.
- AI anywhere in this project (aisle sorting is a fixed word list).
- Games, Opinions, Profile — untouched (standing rule).

## Anti-goals (a failure even if it works)

- **No scorecards.** No "who does more" view, tallies, points or partner leaderboards (permanent constraint 1). Each person sees their own things; nobody sees a count of the partner's.
- **No guilt.** No streaks that break, no "you missed" pushes, no repeated nagging. One gentle overdue follow-up at most.
- **No leaks.** A secret gift claim or a private ideas list is hidden by the server (RLS / RPC), never only by the screen.
- **No noise.** No push per item.

## Constraints

- Flutter 3.29 / Dart 3.7, Riverpod 2.6, Supabase, GoRouter (existing stack); glass kit for menus/selects (GlassMenuButton, GlassSelect), AppTextFormField, CircleAppBar, shared widgets only (no second versions).
- Hosted DB has no default grants: every migration has a grants sibling. SQL contracts run only on local `attune_spec3a`.
- **Pre-launch: no older app builds to support** (owner 2026-12-04). RPCs, payloads and tables may change shape freely; the app and server ship together. Existing data in development/test still migrates cleanly (no data loss).
- Dates shown with MyDateFormat; the couple's chosen name (coupleNameProvider), never "both of you"; the partner by first name.
- Lists animate changes (list motion rule); every field screen dismisses the keyboard on outside tap; large text to 200%; RTL; reduce motion.
- Never `dart format` existing files; no commits without the owner's say; the owner runs deploys.
- Checklist v3.1 evidence per round (algorithmic features: recurrence, reminders, digest).

## Approaches considered

1. **Template by template** — a finished template each round, but shared upgrades (item details, reminders) arrive piecemeal and get built twice.
2. **Foundation first** — coherent, but nothing new visible for a long time.
3. **Small foundation, then templates** — one round on what three or more templates share, then one round per template, couple features first. **Chosen by the owner** (best balance of coherence and visible progress).

## The design

### Round 1 — Foundation (all lists and templates)

**Item details sheet.** Tapping an item opens a sheet (BottomSheetHeader, glass) with: notes (multi-line, ~2,000 chars), quantity (number + optional unit; shows as "2 × Milk"), Important (star; important items sort first within their section), repeat (daily / weekly / monthly / chosen weekdays; "take turns" arrives in Round 4), sub-steps (a small checklist inside the item; ticking all does not auto-tick the parent), due date + reminder (below), assignee. The row stays plain unless a field is used (star, "2 ×", a notes glyph, "1/3" sub-steps, repeat glyph).

**Me / partner / Us, and "Ask".** Assignee choices: Me, {partner first name}, Us. "Ask {name}" sends a request: the item shows "Asked Ama" until she accepts (becomes hers) or hands it back (returns to the asker, with an optional one-line reason). An ask notifies at once (see activity).

**Who and when.** Done items show "{name} ticked this · 2h ago"; the details sheet shows "Added by {name} · {date}". Parse `created_by`; add `created_at` to the item read.

**Cheers.** A small heart on an item the partner finished; the finisher sees "Ama sent a heart". One heart per person per item, removable. No counts anywhere.

**Reorder.** Drag to reorder items within a block (wires the existing `moveItem`), with list motion.

**Reminders.** Per item: none / on the day at a chosen time (default 09:00) / the day before at a chosen time. Overdue: one gentle follow-up the next morning, never more. Snooze from the push: 1 hour / tomorrow morning. Recipient: the assignee; both for Us or unassigned. Quiet hours respected (existing journal reminder rules). Replaces the fixed 08:00–11:00 window while keeping the once-per-occurrence rule; a repeating item is reminded once per occurrence.

**Repeat.** Ticking a repeating item records the done occurrence (who/when) and moves the item to its next due date, unticked. History is kept for the details sheet ("Last done by Kofi, Tue").

**Partner activity.** No push per item. A grouped, calm push — "Ama added 3 things to Groceries" — at most once every few hours per plan (owner: "feels right"); a push straight away only when something is assigned or asked of you; quiet hours respected; a per-plan switch "Tell me when {name} changes this plan" (default on).

**Offline.** The outbox extends to item edits (text, details fields, assign, reorder, delete) and expense lines; replay in order; a version clash on replay opens the same keep mine / use theirs choice the text block uses, instead of silently dropping.

**Limits.** Raise table rows 50 → 500 (Round 6 needs it) and check render/scroll at that size.

### Round 2 — Wishlist and gifts (two sides, owner-chosen)

- One Wishlist plan with two sides: "{Kofi}'s wishes" and "{Ama}'s wishes" (a new wishlist block, or table + owner column — builder's call, but the hiding below must be server-side).
- A wish: name, link (with preview picture), price, size/colour notes, Most wanted.
- **Secret claim.** On the partner's side, "I'll get this". The wisher's reads never include claim data (RLS/RPC); the claimer sees "You're getting this". "Given" marks it received and only then is it visible to the wisher as received. Unclaim is allowed until Given.
- **"Ideas for {name}"** — a private list only its author ever reads (server-enforced).
- Totals count only the viewer's own claims and ideas. The existing budget block must not sum hidden claims for the wisher.
- Existing Wishlist plans: moved in the Round 2 migration (see call 5); nothing is lost.

### Round 3 — Groceries

- Quantity + optional price per item (Round 1 fields); "Estimated total" = Σ price × quantity of open items (the budget source fixed for groceries).
- Items sort into aisles automatically from a fixed word list (en first; unknown → "Other"); the couple can move an item to another aisle and that choice is remembered for the plan.
- "Bought before": ticked items go to a list to re-add with one tap.
- **"I'm at the shop".** Sends the partner "{Kofi}'s at the shop. Anything to add?" (one push per trip); opens a large, aisle-sorted tick view that updates live. "Done shopping" ends the trip and can log the total as a shared expense (to Home & bills if it exists, else into the plan).

### Round 4 — To-dos

- Round 1 covers most of it. Adds **"Take turns"** repeat: each occurrence alternates the assignee between the two of you.
- Views: Today / Upcoming, alongside the existing Mine / Ours / Overdue / Done tabs (names per the couple-name rule).

### Round 5 — Goals

- Three kinds: reach a number (count or money), finish steps (checklist), build a habit ("n times a week"; resets weekly; fixes Diet's "Cook at home").
- Contributions show who and when; a progress-over-time chart (snapshots per contribution/tick; habits as weeks).
- Optional weekly "How's it going?" check-in for both: one line + a feeling, kept as the goal's story; off by default; never a streak.
- Completing a goal celebrates for both (existing petal motion) and offers "Share a win" (existing Spec 7 feature).

### Round 6 — Money and big days

- Bills repeat monthly automatically (Round 1 repeat on expense lines), reminded the day before; split by percentage as well as equal / amount.
- Wedding guests up to 500 rows with RSVP (Invited / Coming / Not coming / No reply) and meal columns, and counts.
- Baby names (owner 2026-12-04): **private until it matches.** Each of you hearts names on your own; the server never shows one person's heart to the other. Only names you both heart show, as "You both love this". This uses the same private-like model as Round 7's Date nights ideas (build it once, in Round 6).

### Round 7 — The rest

- Date nights: an ideas bank where each person likes ideas privately and only matches show ("You both liked this"), "Surprise us" picks a match, and a log of past date nights.
- Trips: itinerary grouped by day.
- Next visit: the countdown shows a "pick your dates" state before a poll locks and counts once locked.

## Calls made after the builder check (author's calls, owner to check)

1. **Reminder default keeps today's behaviour.** An item with a due date and no reminder choice is still reminded on the day, in the one grouped morning push per person (today's job). A chosen time or "day before" is per item; items landing at the same time are grouped into one push. Bills (day before) and the weekly goal nudge are unchanged. "None" is an explicit choice. No backfill needed.
2. **Details sheet scope (Round 1): checklist items only** (this covers To-dos and Groceries). Expense lines get repeat in Round 6; table rows and poll options get nothing in Round 1. Tapping the text still edits it inline; a small trailing "details" control opens the sheet (and long-press too).
3. **The activity push covers adds, edits and deletes — never ticks** ("Ama updated Groceries", "Ama added 3 things to Groceries"). A count of the partner's finished things would be a scorecard. The in-app "Ama ticked off …" message (23081cf8) stays as it is. The per-plan switch silences the grouped push only; an assignment or Ask always notifies (it needs an answer).
4. **No backward compatibility (owner: not launched yet).** Each round's migrations change the server directly and ship with that round's app build. The new reminder job replaces the old one at deploy. The Wishlist moves to two sides in the Round 2 migration itself. A flag per round only hides that round's screens while it's being tested.
5. **Wishlist edits and the move.**
   - The wisher can edit or delete any wish freely; nothing reveals a claim. If a claimed wish is deleted, the claimer is told privately ("Ama removed 'Scarf' — it's in your Ideas for Ama") and the wish moves into their private Ideas list.
   - Existing rows go to an "Ours — to sort" section with one-tap "Move to my wishes / Ama's wishes" (the typist isn't always the wisher).
   - Rows already ticked "Got it" become Given.
6. **Snooze works by tapping the push** and choosing in a small in-app sheet. Notification action buttons (iOS categories, background handling) are out of scope for now.

## Left to the builder

Data model shapes (new columns vs tables, block vs column for wishlist sides), RPC names/versions, digest timing within "every few hours", aisle word list contents, chart widget, exact copy within the rules above, the order of tasks inside a round. Each round is planned and reviewed on its own (writing-plans per round).

## Rollout

Each round has its own feature flag (feature_flags table), on in development for the owner's manual testing; migrations + grants per round, listed for the owner to deploy together with that round's app build. No older builds to support (pre-launch).
