# One question when a plan starts from a template — design

Date: 2026-12-06. Owner-approved direction; this document is the design to plan from.

## Intent

When a couple makes a new plan with **Use template**, today they get the
category's template with every block empty: a Goals plan has a "Finish
steps" progress, an empty Target date, an idle countdown and an empty Steps
list. The couple then has to work out what to set and where. The owner wants
the template to ask one short question for the categories where one answer
makes the plan work at once: the countdown counting, the goal's bar showing a
share, the budget showing what's left.

Why: a new plan should open alive, shaped like what the couple is actually
doing, instead of a page of empty blocks to decode.

## Goals

- After Save in the New plan sheet with **Use template** on, nine categories
  ask one question (Goals asks two: the kind, then one detail). Every question
  has **Skip**, which gives exactly today's template.
- The answers are applied by the server in the same call that creates the plan
  from the template, as one transaction (owner chose approach 1).
- **Start blank** is unchanged: a truly empty plan, no question.

## Non-goals

- No question for Notes, Everyday, To-dos, Family, Date nights.
- Not a wizard: one screen per category (Goals: two steps), never more.
- No change to the first-time Planning setup flow (complete_planning_setup).
- No change to how a template is edited, or to plans already made.
- Couples' own templates are never rewritten by an answer; the answer fills
  the new plan only.

## Anti-goals (a failure even if it works)

- Generic filler the couple has to delete. Starter steps exist only for Goals,
  at most 3, specific to the kind.
- A plan left half-filled (a dropped connection between calls). Hence one
  server call.
- Blocks re-added that the couple deleted from their template.
- Asking for something sensitive or private (the app is a couples app with a
  safety floor; these questions are about plans only).

## The questions (owner-approved table)

| Category (seed_key) | Question | Answer fills |
|---|---|---|
| goals | "What are you working toward?" Saving money / Reaching a number / Finishing steps / Building a habit; then: the amount (money), the number (count), nothing for steps, times a week (habit) | The template's first progress block: its kind (payload mode/unit, as "Change kind" sets it) and target. Target date block: today + 3 months for money, count and steps; **none for a habit** (it restarts every Monday; the Target date and countdown stay empty). The countdown then counts to it via the existing link triggers. Steps checklist: up to 3 starter items for the kind (wording is the builder's call, reviewed by the owner) |
| trips | "Do you know your dates?" a date range, or "Not yet" | Dates known: the countdown's own dates (start, end), as the countdown's "A start and an end date" choice saves them. Not yet: unchanged (the date poll stays to choose) |
| next_visit | Same as trips | Same |
| wedding | "When's the day?" a date | The template's first Date block ("The day") gets the date; the countdown follows it |
| baby | "When's the due date?" a date | The first Date block ("Due date") gets the date; the countdown follows it |
| diet | "How many times a week do you want to cook at home?" 1–7 | The habit progress ("Cook at home") target |
| groceries | "What's your budget for the shop?" an amount | The budget block's target (update_planning_block_target semantics) in the plan's currency |
| wishlist | "What's your gift budget?" an amount | The budget block's target |
| home_bills | "What's your monthly budget?" an amount | The budget block's target |

Each answer applies to the **first live block of the right type** in the copied
template. If the couple's template has no such block, that part of the answer
is ignored, silently (never an error, never a re-added block). The app asks
regardless of what the couple's template still holds (edited templates are
rare; knowing the template's blocks first would need new data). Diet: the
answer applies only when the progress block is a habit (the gallery's older
Diet template has a count, which is left alone). (Builder-check calls.)

## Approach

Approaches considered:

1. **Server applies answers in the create call (chosen).** The New plan sheet
   sends `p_answers jsonb` with the title; the server copies the template and
   applies the answers in the same transaction. All-or-nothing, one round trip,
   safe offline/with a partner watching. It follows the precedent of
   `complete_planning_setup`, which already fills a plan from an answer.
   Cost: one migration plus contract tests.
2. App fills blocks after creating the plan: no new server function, but 2–4
   sequential calls; a failure leaves a half-filled plan and the partner may
   see the empty version first. Rejected.
3. A stored template per answer: rigid, multiplies templates, drops couples'
   template edits. Rejected.

## Decided parts of the how

- Server: `create_planning_entry` gains `p_answers jsonb DEFAULT NULL`
  (replace the function with the new signature; drop the old 5-argument
  overload in the same migration, no backward compatibility pre-launch). With
  `p_use_template` false or no template, answers are ignored. Answers are
  validated before anything is written: an object with known keys per
  category; amounts whole minor units 1…1,000,000,000,000 (the planning cap);
  dates `YYYY-MM-DD` within the planning window; times a week 1–7; goal kind
  one of `money|count|steps|habit`. Bad input fails with `invalid_input`
  (field named), never a partial plan.
- The idempotent retry path (same id, same title) returns the existing plan
  unchanged, answers ignored.
- Writes go through the existing internal paths (block payload/date updates,
  target, item inserts) so validation, link triggers, progress snapshots and
  activity rules apply as for any edit. Activity: a new plan's fill-in must not
  produce a "changed this plan" digest line separate from "made a plan" — the
  builder checks the activity trigger and keeps it one event.
- Migration timestamps after 20261214101010, with a `_grants` sibling;
  contracts in `supabase/tests/`, run on local attune_spec3a only.
- App: after Save with Use template on, the same sheet shows the category's
  question as a second step (title "New plan" kept, Back to the title). It uses
  existing widgets: the progress "Change kind" option cards for the goal kind,
  AppTextFormField with planningMoneyHint for amounts, pickPlanningDate /
  showAppDateRangePicker for dates, the wheel picker for times a week. The
  Save/Next action is the sheet header pill; **Skip** creates the plan with no
  answers. The app picks the question from the category's `seed_key`, or its
  `gallery_key` when the category came from the gallery (same keys, same
  templates); the server resolves the category's key the same way. A custom
  category (neither key) never asks. (Builder-check call.)
- Amounts are in the plan's currency (the one already sent).
- Accessibility: every step reachable by screen reader, 48dp targets, large
  text scrolls, Reduce Motion respected, tap outside fields dismisses the
  keyboard (owner rules).
- Copy follows the intent-wording rule: question and answers read as one
  sentence.

## Builder's calls (from the builder check; check these)

- Creating a plan stays online-only, as today.
- Gallery-made categories ask too (seed_key or gallery_key).
- The question shows even if the couple's edited template lost the block it
  fills; that part of the answer is then ignored.
- Diet's answer only sets a habit progress block (the older gallery Diet
  template's count is left alone).
- Owner decision 2026-12-06: no target date for a habit goal.

## Left to the builder

- Exact starter step wording per goal kind (≤3 each), for owner review.
- Whether the date range step for trips opens the range picker directly or a
  small "I know them / Not yet" choice first (owner's table implies the latter).
- Test layout and file split.

## Review focus

- A couple's edited template missing the block an answer targets.
- Retried create (same id) after a timeout: no double fill.
- Answers for the wrong category (goals answer sent to groceries): refused.
- Partner sees the new plan only once, fully filled.
- Offline: creating a plan is online-only today (createEntry is a direct
  call; the outbox queues item changes only). It stays so: offline, the sheet
  shows the same error as now. (Builder-check call.)
