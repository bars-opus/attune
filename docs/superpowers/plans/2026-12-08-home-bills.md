# Home & bills v2 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Bills ordered by what's due, bills that repeat every 3 months or every year, the real amount each payment, prepaid top-ups, and a Spent tab totalling bills by month, quarter and year.

**Architecture:** Builds on Round 6's occurrence history (`planning_item_occurrences` already stores every paid month with its money). A paid bill and a top-up each write one occurrence; Spent is one server read over occurrences plus paid one-off lines. All new UI sits behind the flag `planning_bills_v2`.

**Tech Stack:** Flutter + Riverpod, Supabase (plpgsql SECURITY DEFINER RPCs + grants files), flutter_test, psql contracts.

**Spec:** docs/superpowers/specs/2026-12-08-home-bills-design.md

## Global Constraints

- Work on main; no commits unless the owner asks; never `dart format` a pre-existing file (only new files).
- Reuse shared widgets (AppTabItem tabs as in the Budget block, PlanningSpendChart, PlanningRollingMoney, BottomSheetUtils sheets, the app's money field); never a second version.
- Live function bodies come from `psql -d attune_spec3a -Atc "select pg_get_functiondef(...)"` (attune_spec3a only); every restated function keeps its grants in a `_grants.sql` twin.
- Migrations: `20261214101800`… (+`…10` grants); none deployed by me.
- Flag key exactly `planning_bills_v2`, inserted `true`; client provider pattern as `planningWorkspaceR6Provider`.
- Repeat wire: `{"freq":"monthly"}`, `{"freq":"quarterly"}`, `{"freq":"yearly"}` (expense lines only). Top-up wire: item field `topup: true`.
- Copy (exact): "Overdue", "Due today", "Due in N days" (N ≤ 7, "Due in 1 day"), "How much this time?", "Top up", "Last top-up {when} - {amount}", tabs "Bills" | "Spent", periods "Month" | "Quarter" | "Year".
- Periods are calendar periods: month; quarters Jan–Mar, Apr–Jun, Jul–Sep, Oct–Dec; calendar year.
- Targeted tests per task (Planning folder + new SQL contract); no full suite/analyzer until the owner says.

## Review Focus

1. A quarterly bill paid early or late reads paid for its whole period and never skips one — pinned in Task 1/2 tests (`planningBillPaidNow` quarterly cases; contract: late payment rolls exactly 3 months).
2. A due date on the 31st rolls to month end in short months for quarterly/yearly (Feb 28/29) — contract case in Task 1.
3. Undo after "How much this time?" restores the payment state (occurrence removed, due date back) — Task 3 test.
4. Top-ups never read overdue/paid and are left out of "left to pay" totals — Task 4 tests.
5. Spent with mixed currencies shows each currency, plan's first, and periods with nothing paid show an empty state, not a crash — Task 6 tests.

---

### Task 1: Server — quarterly/yearly bill repeats + flag (Phase 1, migration 101800)

**Files:**
- Create: `supabase/migrations/20261214101800_planning_bills_v2_repeats.sql`, `…101810_planning_bills_v2_repeats_grants.sql`
- Create: `supabase/tests/planning_bills_v2_repeats_contracts.sql`

**Interfaces:**
- Produces: `planning_next_due` and `planning_v2_bill_next` understand `quarterly` (3 months) and `yearly` (12 months), anchored to `anchor_day` (month-end clamp as monthly). The rich-item validator accepts repeat `{"freq":"monthly"|"quarterly"|"yearly"}` (else `invalid_input` field `repeat`); `save_planning_rich_item` anchors all three to the due date as it does monthly. `planning_v2_bill_roll` / the tick path roll any of the three (the `= 'monthly'` filters become `IN (...)`). Feature flag row `planning_bills_v2` = true.

- [ ] Step 1: Contract test: quarterly due 2027-01-31 paid → next 2027-04-30; paid late (today 2027-06-01) → still 2027-04-30 (never skips); yearly due 2028-02-29 → 2029-02-28; validator refuses `{"freq":"weekly"}` on an expense line; monthly unchanged; flag row exists.
- [ ] Step 2: Run on attune_spec3a — fails.
- [ ] Step 3: Restate the four live functions (next_due, bill_next, rich_item_fields, save_planning_rich_item, set_planning_block_item_checked, bill_roll where the filter lives) with the new freqs; flag insert `ON CONFLICT DO NOTHING`.
- [ ] Step 4: Apply 101800/101810, run the new contract + `planning_bill_repeat*` / `planning_take_turns_tick_contracts.sql` — pass.

### Task 2: App — repeats, due order, due tags (Phase 1)

**Files:**
- Modify: `lib/features/planning/domain/planning_item_details.dart` (PlanningRepeatQuarterly, PlanningRepeatYearly + fromJson/toJson)
- Modify: `lib/features/planning/domain/planning_bills.dart`
- Modify: `lib/features/planning/domain/expense_view.dart` (sort `due`)
- Modify: `lib/features/planning/presentation/planning_workspace_flag.dart` (flag)
- Modify: `lib/features/planning/presentation/widgets/expenses_block_view.dart` (tag, editor repeat choice, default sort)
- Test: `test/features/planning/planning_bills_v2_test.dart` (new)

**Interfaces:**
- Produces:
  - `kPlanningBillsV2Flag = 'planning_bills_v2'`, `planningBillsV2Provider`, `planningBillsV2OnProvider` (bool, off until known).
  - `bool planningIsRepeatingBill(PlanningItem i)` — monthly, quarterly or yearly.
  - `int planningBillMonths(PlanningItem i)` — 1, 3 or 12 (0 for none).
  - `bool planningBillPaidNow(PlanningItem i, DateTime today)` — replaces `planningBillPaidThisMonth` (keep the old name delegating): paid when `lastDone.dueDate` ≥ first day of the month `months-1` before today's month.
  - `String? planningBillDueTag(PlanningItem i, DateTime today)` — null when paid now, no due date, or > 7 days away; else the exact copy.
  - `PlanningExpenseSort.due` — unpaid with due date first by date (overdue earliest first), then paid-now / no-date lines in added order.
  - `bool planningBlockHasBills(PlanningBlock b)` — any repeating bill or top-up.
- Behaviour (flag on): blocks with bills default to `due`; the editor's "Repeats every month" row becomes a GlassSelect "Repeats": Never / Every month / Every 3 months / Every year (sends the wire above); the row shows the tag beside the due text (error colour for Overdue, tertiary otherwise). Flag off: exactly as today.

- [ ] Step 1: Tests: quarterly paid in Jan reads paid in Feb/Mar, unpaid in Apr; yearly paid; tags for −1, 0, 1, 3, 8 days; `due` order; editor sends `{"freq":"quarterly"}`; flag off shows "Repeats every month" toggle as before.
- [ ] Step 2: Run — fail.
- [ ] Step 3: Implement.
- [ ] Step 4: `flutter test test/features/planning` — pass.

### Task 3: How much this time? (Phase 2, migration 101900)

**Files:**
- Create: `supabase/migrations/20261214101900_planning_bill_amount.sql` (+101910 grants), contract `supabase/tests/planning_bill_amount_contracts.sql`
- Modify: `planning_repository.dart`, `planning_providers.dart` (setChecked passes amount), `expenses_block_view.dart`
- Create: `lib/features/planning/presentation/widgets/bill_amount_sheet.dart`
- Test: `test/features/planning/planning_bill_amount_test.dart`

**Interfaces:**
- Produces: `set_planning_block_item_checked(p_id uuid, p_checked boolean, p_op_id uuid, p_due_date date DEFAULT NULL, p_amount_minor bigint DEFAULT NULL)` (old 4-arg signature dropped): paying a repeating expense line with `p_amount_minor` (≥ 0) sets the line's `amount_minor` before the occurrence is written; ignored otherwise; negative → `invalid_input`.
- `Future<int?> showPlanningBillAmountSheet(BuildContext, {required String title, required int? lastMinor, required String currency})` — "How much this time?", money field pre-filled, Save returns minor units, dismiss returns null (payment cancelled).
- `PlanningEntryController.setChecked(blockId, item, checked, {int? amountMinor})`.
- Flag on: swipe-left / the a11y action on an unpaid repeating bill opens the sheet first; Undo as today (line keeps the new amount — ruling: the amount is a fact about the bill, not the payment).

- [ ] Steps: contract (amount set, occurrence carries it, negative refused, non-bill ignores it) → red → migration → green; widget tests (sheet pre-filled, Save sends `p_amount_minor`, dismiss sends nothing, Undo unpays) → red → implement → green.

### Task 4: Prepaid top-ups (Phase 3, migration 102000)

**Files:**
- Create: `supabase/migrations/20261214102000_planning_topups.sql` (+102010), contract `supabase/tests/planning_topups_contracts.sql`
- Modify: models (`PlanningItem.topup`), repository/providers (`addTopup`), `planning_bills.dart`, `expense_view.dart`, `expenses_block_view.dart`
- Test: `test/features/planning/planning_topups_test.dart`

**Interfaces:**
- Server: column `planning_block_items.topup boolean NOT NULL DEFAULT false`; rich-item field `topup` (bool; a top-up has no repeat and no due date — `invalid_input` otherwise); item object gains `topup` and `last_done.amount_minor`; `add_planning_topup(p_id uuid, p_amount_minor bigint, p_paid_by uuid, p_op_id uuid) RETURNS jsonb` (item object): writes an occurrence dated the actor's local today with amount/currency/paid_by/split, sets the line's amount, no activity event, signal bump; idempotent per `p_op_id`.
- App: `PlanningItem.topup`, `lastDone.amountMinor`; `String planningTopupLabel(PlanningItem, DateTime now, {required String currency})` → "Last top-up 3 days ago - GH₵200" (or no text before the first); `planningExpenseTotals` skips top-ups; editor "Kind": Bill / Top-up / One-off (Top-up hides repeat and due date); a top-up's swipe-left / action is **Top up** → `showPlanningBillAmountSheet` (title "Top up") + who paid (existing payer picker), then `addTopup`; never struck through.

- [ ] Steps: contract → red → migration → green; tests (label, totals skip, Top up sends RPC, editor Kind) → red → implement → green.

### Task 5: Server — Spent read (Phase 4, migration 102100)

**Files:**
- Create: `supabase/migrations/20261214102100_planning_bill_spend.sql` (+102110), contract `supabase/tests/planning_bill_spend_contracts.sql`

**Interfaces:**
- `get_planning_bill_spend(p_block_id uuid, p_from date, p_to date) RETURNS jsonb`: `{"lines":[{"item_id","text","currency","minor","by":{"<uid>":minor}}]}` over occurrences of the block's lines with `due_date` in [p_from, p_to] plus non-repeating non-top-up lines checked in range (`checked_at` local date) with an amount; member-only via `planning_v2_actor`; expenses blocks only (`not_found` otherwise); deleted lines' past payments still count.

- [ ] Steps: contract (bill months in/out of range, top-ups, one-off paid/unpaid, other couple refused, wrong block type) → red → migration → green.

### Task 6: App — Bills | Spent tabs (Phase 4) + manual

**Files:**
- Create: `lib/features/planning/domain/bill_spend.dart` (periods, model, chart lines), `lib/features/planning/presentation/widgets/bill_spend_view.dart`
- Modify: repository (`billSpend`), `expenses_block_view.dart` (tabs when flag on and block has bills), `expense_view.dart` (public `planningSpendChartFrom(lines)` over `_chart`), `planning_docs.dart` (topic "Bills and what you spent", flag-declared)
- Test: `test/features/planning/planning_bill_spend_test.dart`

**Interfaces:**
- `enum PlanningSpendPeriod { month, quarter, year }`; `({DateTime from, DateTime to}) planningSpendRange(PlanningSpendPeriod p, DateTime day)`; `DateTime planningSpendStep(PlanningSpendPeriod p, DateTime day, int by)`; `String planningSpendLabel(...)` ("December 2026", "Oct–Dec 2026", "2026").
- `PlanningBillSpend.fromJson`, totals per currency (plan's first), change % vs previous (null when previous is 0).
- View: Month/Quarter/Year switch, ‹ period › stepping (no future), total (PlanningRollingMoney), chart, per-bill rows highest first with "up 18%" / "down 5%" vs previous period, who paid (when split on); empty "Nothing paid in this period."

- [ ] Steps: domain tests (ranges incl. quarter boundaries, labels, change) → red → green; widget tests (tabs only with flag + bills, switch reloads with the right range, mixed currencies, empty) → red → green; manual guard test passes.

### Final

- [ ] `flutter test test/features/planning` + all new contracts + `planning_*bill*`/`take_turns_tick`/export contracts on attune_spec3a.
- [ ] One fresh Opus review of the whole change; fix Critical/Important with a failing test first.
- [ ] Memory: status file + MEMORY.md line (migrations 101800…102110 to deploy, flag).
