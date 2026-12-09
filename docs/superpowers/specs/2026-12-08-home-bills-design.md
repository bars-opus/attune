# Home & bills: due order, longer repeats, real amounts, top-ups, spend summary

Status: draft for owner approval (2026-12-08)

## Why

A couple sets up a Bills block (e.g. "Utilities": electricity, water,
internet, TV). Bills recur, so the list itself should never need rebuilding.
What's missing is (a) seeing what's due next at a glance, (b) bills that
don't come monthly, (c) the real amount each time (utilities vary),
(d) prepaid top-ups (very common in Ghana for electricity and data), and
(e) looking back: how much went on bills this month, this quarter, this year,
and on what.

## What exists (Round 6)

- An expense line can repeat **monthly**, with a due date and a reminder the
  day before (`repeat_rule`, `due_date`).
- Marking a repeating bill paid writes that month to
  `planning_item_occurrences` (amount, currency, who paid, split) and rolls
  the line to its next due date, unpaid (`planning_v2_bill_roll`).
- Paid months are stored but never shown or totalled.
- Sort options: Added, Lowest, Highest.

## Goals

1. **Due order.** In a block that holds bills, lines are ordered: overdue,
   then soonest due, then lines with no due date. Each bill shows a tag:
   "Overdue", "Due today", "Due in N days" (within 7 days), else its date.
2. **Longer repeats for bills.** Expense lines can repeat monthly,
   **every 3 months** or **every year**. Each repeat rolls exactly one
   period on, never skipping one (as monthly does today).
3. **How much this time.** Marking a repeating bill paid asks
   "How much this time?", pre-filled with the last amount. That amount goes
   into the paid history and becomes the line's amount for next time.
   Undo still works.
4. **Prepaid top-ups.** A new kind of line, "Top-up": no due date, never
   overdue, no reminder. Its action is **Top up**: amount (pre-filled with
   the last one) and who paid. Each top-up goes into the same history. The
   line reads e.g. "Last top-up 3 days ago - GH₵200".
5. **Spent on bills.** The block gets two tabs, **Bills | Spent**, like the
   Budget's Budget | Breakdown. Spent has a Month / Quarter / Year switch,
   and shows:
   - the total for the period (per currency, the plan's first);
   - one line per bill, highest first (Electricity, Water, ...), reusing
     the breakdown chart;
   - a change against the previous period, per bill and overall
     ("Electricity up 18% on last quarter");
   - who paid what, when split is on.

## Non-goals

- Weekly or daily bills.
- Reminders for top-ups ("remind me every N days" can come later).
- Bank or mobile-money imports; budget alerts.
- Changing checklists' repeat options: the new repeats are offered on
  expense lines only.

## Approach (recommended, one sensible way)

Build on Round 6's occurrence history: it already stores every paid month
with its money. A paid bill and a top-up both write one occurrence; Spent
is a server total over occurrences (plus one-off expense lines paid in the
period), grouped by line and period. No second store of payments.

Rejected: a separate "bill payments" table (duplicates the history) and
totalling on the phone (the history isn't sent to the app, and the server
already guards who sees what).

## Decisions (my calls; correct any)

- **Periods are calendar periods:** this month; quarters Jan–Mar, Apr–Jun,
  Jul–Sep, Oct–Dec; the calendar year. The switch steps back with
  "Previous" to earlier periods.
- **What counts in Spent:** paid bill occurrences and top-ups, dated by the
  due date they were for (a bill) or the day of the top-up; plus one-off
  lines in the block once paid, dated by when they were paid. Unpaid lines
  never count.
- **Due order is the default** for a block with any repeating bill or
  top-up; the other sorts stay in the ⋮ menu. Other Expenses blocks keep
  "Added" as their default.
- **Wire:** repeat `freq` gains `"quarterly"` and `"yearly"`; a top-up is an
  expense line with `kind: "topup"`. The server's next-due and reminder jobs
  learn the new repeats.
- **Flag:** all of this sits behind a new flag, `planning_bills_v2`, set
  on for manual testing, as with the other rounds.
- **Template:** Home & bills' setup lines stay as they are. The line editor
  offers Bill / Top-up / One-off. Electricity and Internet keep "Bill" by
  default; the couple switches a line to Top-up if it's prepaid.

## Phases (4)

1. **Due order + longer repeats:** sort, due tags, quarterly and yearly
   (server next-due, roll, reminder; one migration).
2. **How much this time:** the amount sheet when paying a repeating bill;
   the occurrence and the line take the amount.
3. **Prepaid top-ups:** line kind, Top up action, history, the line's
   "Last top-up" text (one migration).
4. **Spent tab:** server total RPC (one migration), Month / Quarter / Year,
   per-bill lines and chart, change against the last period, who paid.

Each phase: tests first, Planning folder green, SQL contracts on
attune_spec3a; the user manual gets a Bills topic in phase 4.

## Left to the builder

Exact copy beyond the strings above, the tag colours (from the theme's
error/tertiary roles), the amount sheet's layout (the app's money field and
sheet header), and the RPC's name and shape.
