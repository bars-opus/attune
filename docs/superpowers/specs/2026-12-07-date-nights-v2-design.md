# Date nights v2: a fuller plan, ideas that carry over, a memory book

Status: approved by owner 2026-12-07 ("yes go ahead with all 7")

## Why

Date nights (Round 7) helps a couple pick a date from ideas they both like,
then makes a plan. Three things fall short: the plan's Budget has nothing to
count, the idea's details are lost when the plan is made, and Past date
nights is only as rich as "What we loved", which nothing prompts. Ideas often
come from Instagram, TikTok or a venue's site, and couples want the photos
from the night kept with it.

## Goals (the 7 agreed)

1. **Expenses in the template**, under the Budget, so the Budget counts it.
2. **Plan this date carries the idea:** its note goes under "The plan", its
   link into a Link block.
3. **"What we loved" nudge:** in the app only (no push), on the Date nights
   screen, for a date 1–3 days past with nothing written yet: "How was
   {title}? Add what you loved." Tapping opens the plan; "Not now" hides it
   for that date on this phone.
4. **Surprise us skips recent dates:** an idea planned in the last 30 days is
   left out unless it is the only match. An idea shows when it was last
   done ("Last time: March 2026").
5. **A link on an idea**, with the same preview card as a wish.
6. **Photos:** a Photos block in the template after "What we loved" (up to
   10, as any photo block); Past date nights shows the first photo beside
   each date.
7. **"When's the date?"** asked when a Date nights plan starts (the starter
   question, Skip allowed), and when Plan this date makes one.

## Non-goals / anti-goals

- No counts ("Done 2 times"): Round 7's "No scorecards" and "No counts
  anywhere" for Date nights stand — the idea shows only when it was last
  done (my call; owner may override).
- No push for the nudge ("No noise", "No guilt"); no star ratings.
- No place on an idea (the plan's Where covers it); no cost/at-home tags.
- Existing plans keep their blocks (templates change new plans only).

## Approach

Server-first, as the rest of Planning:
- Template: `planning_starter_templates` date_nights gains
  `{"type":"expenses","payload":{}}` after the budget and
  `{"type":"photo","payload":{"title":"Photos"}}` after "What we loved";
  version + 1.
- Starter answers: `date_nights` joins wedding/baby (`{"date": "YYYY-MM-DD"}`
  fills the first Date block).
- New `planning_entries.source_idea_id` (the idea a plan came from) and
  `plan_planning_date_idea(p_id, p_idea_id, p_date, p_currency)`: makes the
  plan from the template (with the date when given), writes the note under
  "The plan", adds a Link block with the idea's link, records the idea.
- `surprise_planning_date` leaves out ideas with a plan made from them in
  the last 30 days, unless none would be left.
- `list_planning_idea_last_dates(p_block_id)`: per idea, the latest past
  date of a plan made from it.
- Pick list ideas accept `url`; the wish preview functions accept an idea,
  so the existing `planning-link-preview` function (no redeploy) fills it.
- `list_planning_date_log` rows gain `photo_path` (first photo).

Rejected: client-side filling after createEntry (several calls, half-made
plans on a dropped connection); a push for the nudge (anti-goal).

## Phases (3)

1. Template + starter question (goals 1, 6 template part, 7).
2. Ideas: link + preview, Plan this date carrying it, Surprise us skipping
   recent, "Last time" (goals 2, 4, 5).
3. Nudge + photo in Past date nights; manual (goals 3, 6).

## Left to the builder

Exact layout of the nudge card and thumbnail; the copy beyond the strings
above; RPC shapes beyond the names.
