# Planning template guides — draft

Draft, fact-checked against the code (Opus, 2026-12-10). Written in the plain-language rules of
`2026-12-10-planning-template-guides-design.md`.

Conventions in this draft:
- `[feature · flag]` tags the block's `PlanningFeature` enum name and the flag that hides it.
- A step, tip, FAQ or "What it's for" line that only works with a flag on ends with
  ` [flag: …]`. `r1`–`r7` = `planning_workspace_r1`–`r7`; `billsV2` = `planning_bills_v2`.
  **Several flags in one tag (`[flag: r6, r7]`) mean the line needs all of them.**
- "Parts hidden by a flag" lines say what to hide when the flag is off.
- Block lists are each template's current starter (final state across the migrations).

## Fact-check changes

Checked every line against the block views, screens, domain files and the final migration state.
`planning_docs.dart` was not trusted; every fact was confirmed in code.

**Corrected or deleted:**
1. **Trips, calendar + itinerary (FAQ, tip):** false for dates given at the start. Those dates go
   on the countdown only (`planning_v2_apply_starter_answers`, 20261214103000). The calendar lists
   only Date blocks (`list_together_agenda`, 20261214103500). The itinerary reads only Date blocks
   (`planningTripRange`). Reworded: only dates locked in with Pick dates fill both.
2. **To-dos, overdue FAQ:** "never reminded again" was false. The reminder job sends one overdue
   follow-up, up to 7 days late (`planning_enqueue_reminders`, 20261209100100). Corrected.
3. **To-dos step 1:** "Open the plan called This week" was false. "This week" is the template's own
   title, not a plan. Rewritten as "Start a plan in To-dos".
4. **To-dos "What it's for":** "Every item from every plan" shows in To-dos was false. The list
   holds items with an owner or a due date, plus every open item in a To-dos plan and dated
   Home & bills lines (`list_planning_todos`). Corrected.
5. **Events tip + FAQ on kind:** changing the kind later changes only the label and cover
   (`set_planning_event_type`). The lists stay. Said so.
6. **Events anniversary FAQ:** the Guests table goes only when Anniversary is picked at the start.
7. **Diet, Goals habit lines:** Did it today, Another day, Times a week, the weekly reset and the
   chart need R5. Without R5 a habit shows as a plain count (`progress_block_view.dart:606`).
   Marked r5. Another day offers the last 7 days.
8. **Goals step 2/3:** rewritten to match the New plan sheet. A target date is always asked
   (it defaults to 3 months out). A steps goal has no Add. A habit asks times a week.
9. **Goals "Change kind" FAQ:** the rule is that money cannot swap with a number or a habit once
   something is added (`planningGoalKindsAllowed`). Reworded.
10. **Goals "reached" FAQ:** Share a win shows only when the wins feature is on (`winsEnabledProvider`).
    Replaced it with the Goal reached card.
11. **Goals tip "chart under the bar":** a money or number goal has no bar. Renamed to
    Progress over time (its on-screen title).
12. **Everyday offline FAQ:** deleted. The offline queue covers list items, ticks and expense
    lines, not typed text (`planning_outbox.dart`). Text only retries while the page is open.
13. **Everyday "Put away" FAQ:** made exact: the plan moves to Done & archived; Reopen brings it back.
14. **Home & bills + Own plans "who paid more" FAQs:** deleted. Unproven, and the split card does
    show who owes whom.
15. **Home & bills "Undo works for a few minutes":** Undo shows only for repeating bills. Reworded to
    "swipe it left again soon after", which works for every line.
16. **Home & bills split tip:** without R6 the split is Equal or An amount. Percentage needs R6.
    Split costs is in the plan's menu.
17. **Home & bills step 5:** "Check the Budget to see what is paid and what is left" was wrong;
    paid and left are Expenses totals. Replaced with Add expense.
18. **Groceries:** aisles, the shop, Done shopping and Bought before need R3. Price and quantity
    are R1 fields of the item sheet and only show for a shopping list with R3
    (`planning_item_details_sheet.dart:887`), so `[flag: r1, r3]`. Units are pcs, kg, g, L, ml and
    pack. The aisle comes from a word list, else Other. The partner's message is
    "{name}'s at the shop. Anything to add?". The "without R1 it reads as a plain checklist"
    hidden-parts line was wrong: the list view needs only R3.
19. **Date nights:** Surprise us and Browse ideas sit on the Date nights page (category screen),
    not "in the date ideas". Moved to a tip. Private likes need R6 and R7. "Videos you took
    together" was unproven; now just "Add a video, up to 3 minutes".
20. **Map FAQs:** heart and plane pins are the category's icon, not fixed. Now say "a pin on the
    Map tab". Plan-pin taps open the plan (`onPlanTapped`).
21. **Wishlist:** "Ours - to sort" is "Ours — to sort" on screen. "Things you listed together" was
    unproven: they are wishes with no owner. Mark as given is in the wish's menu; the partner sees
    Received. A link shows a picture only when the link has one.
22. **Trips Pick dates:** the button is Suggest dates. Lock it in shows only when you and your
    partner both tapped Works for me.
23. **Own plans:** step 1 was wrong (the title is set in the New plan sheet, from +). The
    countdown FAQ ("adding blocks never changes it") was unproven and deleted. Added two proven
    FAQs: Edit template, and the block menu (Move up, Move down, Delete).
24. **Own plans one-line note:** Insert is a tab in the Home | Insert bar. That bar is always
    docked at the bottom of the plan, and rises above the keyboard when typing
    (`planning_entry_screen.dart:1090`, `planning_ribbon.dart:284`). Insert offers Wishlist only
    with R2 and Heart privately only with R6.
25. **Wording:** all "we/us/both of you" removed from prose and questions. Button names checked
    (Did it today, Another day, Times a week, Works for me, Lock it in, Suggest dates, Add a wish,
    I'll get this, I got it, Not yet, Mark as given, Add an idea, I'm at the shop, Done shopping,
    Add again, Add expense, Split costs, Put away gently, Change kind, Weekly check-in, Edit link,
    Edit template, See all). Long sentences split.

## Notes for Opus

**`planning_feature_notes.dart` (live text): no outright false lines found.** Minor gaps:
- `:145-146` expenses: with Bills v2, swiping a top-up left opens Top up, not "paid". A repeating
  bill also asks "How much this time?" first.
- `:197-198` date: a put-away plan's dates are left off the calendar. With R7, a lone Date beside a
  countdown is hidden and shown inside the countdown, so "with a countdown under it" does not match.
- `:151` datePoll: "Once everyone's in on one" is true but not plain couple wording. Suggest
  "Once you and your partner pick the same one".

**Other findings for you:**
- **Possible product bug (Trips):** dates given in the starter question never reach the calendar
  or the itinerary's day list. Only Date blocks feed both, and the starter writes the countdown.
- **Plus gating:** a plan from a template needs Couples (`premiumAllows(PremiumNeed.couples)`,
  `planning_category_screen.dart:168`). Without it, Start blank is the default and no question is
  asked. Every guide's step 1 assumes Use template. Decide whether guides should say so.
- **Flags outside the tag set:** the Map tab (`coupleMapEnabledProvider`) and Share a win
  (`winsEnabledProvider`). Map FAQs are left untagged.
- **Manual (`planning_docs.dart`) is wrong in places:** `:305` "an overdue to-do is never reminded
  again" (false: one follow-up); `:656` and `:667` imply trip dates always reach the calendar and
  itinerary (see the Trips bug); `:238` "never ranks who paid more" is unproven.

---

## Date nights (date_nights)

**One-line note:** Plan a night out, count down to it, and keep your memories.

**What it's for:** Date nights helps you plan a night out. Afterwards, it keeps what you loved and
your photos.

**How to use it well:**
1. When you start a plan, answer "When's the date?". Not sure yet? Tap Skip.
2. Fill in Where. Then write your plan in The plan.
3. Have a link for the idea? Add it in Idea link.
4. Add what you expect to spend in Expenses. It starts with Food, Drinks and Transport.
5. After the night, write what you loved. Add photos or videos to Memories.

**The blocks in it:**
- **Countdown** `[countdown · R7]` Counts the days to the date. Tap it to pick which date it counts to.
- **When** (Date) `[date]` The day of the night out. It shows in the Calendar tab. Pick one day, or a start and an end.
- **Where** (Place) `[place]` The place for the night. Tap Open in Maps to get there. The pencil changes the place.
- **The plan** (Text) `[text]` Write the plan in your own way. Use Home for headings, colours and lists.
- **Idea link** (Link) `[link]` A link shows a preview. YouTube links play in the plan. Change it with Edit link in the block's menu.
- **Budget** `[budget]` Adds up what you count. Tap Counts to choose which expenses. Breakdown shows where the money goes.
- **Expenses** `[expenses]` Swipe left to mark an expense paid. Swipe right to delete it. The totals show what is paid and what is left to pay.
- **What we loved** (Text) `[text]` A place to write what you loved about the night.
- **Memories** (Photos) `[photo]` Add up to 10 photos or videos. Location details are taken out of photos before they are saved. Swipe the pile to browse. Tap one to open it.

**Tips:**
- Not sure what to do? On the Date nights page, tap Browse ideas or Surprise us. [flag: r7]
- Add the date as soon as you know it. The countdown then starts.
- Write what you loved soon after the night. Small things are easy to forget.

**FAQs:**
- **Can I plan a date night without a date yet?** Yes. Tap Skip when the plan asks for the date. You can add the date later.
- **Will the date show on my calendar?** Yes. The date in When shows in the Calendar tab.
- **Does the date night show on the map?** Yes, once Where has a place. It shows as a pin on the Map tab. Tap the pin to open the plan.
- **Does my partner see the ideas I like?** No. Your likes are private. An idea shows as liked only when your partner likes it too. [flag: r6, r7]
- **What does Surprise us do?** It picks a date idea at random. It skips ideas you planned in the last 30 days. Tap Another to pick again. [flag: r7]
- **Can I add a video to Memories?** Yes. Tap Add a video. A video can be up to 3 minutes.

*Parts hidden by a flag:* Browse ideas, Surprise us, Previous dates and the ideas page (R7); private
likes on the ideas page (R6 and R7); the Countdown's tap to pick a date (R7).

---

## Diet (diet)

**One-line note:** Plan your meals for the week and cook at home more.

**What it's for:** Diet helps you plan meals for the week. It also counts how often you cook at home.

**How to use it well:**
1. When you start a plan, pick how many times a week to cook at home. You can pick 1 to 7.
2. Fill in the Meal plan table for each day.
3. Add what you need to buy to Shopping.
4. Each time you cook at home, tap Did it today on Cook at home. [flag: r5]
5. Forgot a day? Tap Another day and pick it. [flag: r5]

**The blocks in it:**
- **Meal plan** (Table) `[table]` A table with a row for each day. Tap the columns button to add money, dates, yes or no, and more. Tap a row to edit it. Swipe it right to delete it.
- **Shopping** (Checklist) `[checklist · R1]` Tap an item to give it a due date, a reminder, a repeat or someone who is on it. Swipe right to remove one.
- **Cook at home** (Progress, a habit) `[habit · R5]` Tap Did it today each time. Tap Another day for one you missed. The week starts again every Monday.

**Tips:**
- Pick a number you can keep. Tap Times a week to change it. [flag: r5]
- A new week starts every Monday. Last week does not carry over. [flag: r5]

**FAQs:**
- **How many times a week can I choose?** From once a week up to 7 times a week.
- **Can my partner mark a day too?** Yes. You or your partner can tap Did it today. Each day counts once. [flag: r5]
- **I forgot to tap yesterday. Can I fix it?** Yes. Tap Another day. You can pick any of the last 7 days. [flag: r5]
- **When does the week start again?** Every Monday. [flag: r5]
- **Can I see how it has been going?** Yes. Progress over time shows each past week as a bar. [flag: r5]

*Parts hidden by a flag:* Cook at home as a habit (R5; without it, a plain count); item details on
Shopping beyond due date and who is on it (R1).

---

## Events (events)

**One-line note:** Plan a big day, such as a wedding or a birthday.

**What it's for:** Events is for big days you plan with your partner. It keeps the date, costs,
bookings and guests in one plan.

**How to use it well:**
1. When you start a plan, pick what you are celebrating. Then add the day, if you know it.
2. On the cover, tap the name to rename the event.
3. Add your amounts in Expenses. Its lines start with no amounts.
4. Work through To book. Tick each thing once it is booked.
5. Add your guests to the Guests table.

**The blocks in it:**
- **The day** (Date) `[date]` The day of the event. It shows in the Calendar tab.
- **Countdown** `[countdown · R7]` Counts the days to the day. It shows how many days are left.
- **Budget** `[budget]` Adds up what you count. Tap Counts to choose which expenses. Breakdown shows where the money goes.
- **Expenses** `[expenses]` The usual costs for that kind of day, ready for your amounts. Swipe left to mark one paid. Swipe right to delete it.
- **To book** (Checklist) `[checklist · R1]` A list of what to book. Tap an item to give it a due date, a reminder or someone who is on it. Swipe right to remove one.
- **Guests** (Table) `[table]` Up to 500 guests. Each has an RSVP, a meal and a Plus one box. Tap a row to edit it.
- **Inspiration** (Link) `[link]` A link shows a preview. YouTube links play in the plan. Change it with Edit link in the block's menu.

**Tips:**
- Pick the kind when you start. The To book list and costs are made for that kind.
- Tap a count above the guest list, such as Coming, to see just those guests. [flag: r6]

**FAQs:**
- **What kinds of event can I pick?** Wedding, Birthday, Anniversary, Engagement, Baby shower, Graduation, Party or Something else.
- **Can I change the kind later?** Yes. Tap the kind under the name on the cover. Your lists stay as they are.
- **Does an anniversary have a guest list?** No. If you pick Anniversary when you start, the plan has no Guests table.
- **How many guests can I add?** Up to 500.
- **How do I see only the guests who are coming?** Tap Coming above the list. Tap it again to see everyone. [flag: r6]
- **Can I skip the questions?** Yes. Tap Skip. The plan then starts from the template as it is.

*Parts hidden by a flag:* the Countdown's tap (R7); item details on To book beyond due date and who
is on it (R1); choice columns and the counts on Guests (R6).

---

## Everyday (everyday)

**One-line note:** A blank page for small notes and things you want to remember.

**What it's for:** Everyday starts as one blank page. Use it for anything that does not fit another
category.

**How to use it well:**
1. Tap + and give your plan a title.
2. Write straight into the page.
3. Tap Home to add headings, colours and lists.
4. Tap Insert to add a block, such as a checklist or a date. It goes where your cursor is.

**The blocks in it:**
- **Text** `[text]` Tap into the text and use Home for headings, colours and lists. Insert adds a checklist, a date or more where your cursor is.

**Tips:**
- Start with words only. Add blocks when you need them.

**FAQs:**
- **Can I add a checklist later?** Yes. Tap Insert, then Checklist. It goes where your cursor is.
- **Can my partner write in it too?** Yes. Plans are shared. Your partner can add, change or delete things in it.
- **Can I put a plan away without deleting it?** Yes. Tap Put away gently in the plan's menu. It moves to Done & archived. Open it there and tap Reopen to bring it back.

*Parts hidden by a flag:* none.

---

## Goals (goals)

**One-line note:** Pick something to work toward and track it with your partner.

**What it's for:** Goals helps you work toward something with your partner. It can be money, a
number, a list of steps or a habit.

**How to use it well:**
1. When you start a plan, pick a kind: Reach an amount, Reach a number, Finish steps or Build a habit.
2. Next, pick a target date. Money and number goals also ask for a target. A habit asks how many times a week.
3. Each time you put money or a number toward it, tap Add.
4. Tick off items in Steps. A Finish steps goal moves with each tick.
5. Write why it matters to you under Why this matters to us.

**The blocks in it:**
- **Countdown** `[countdown · R7]` Counts the days to your goal's date. A habit has no target date.
- **Goal** (Progress) `[goal]` Tap Add each time you put something toward it. Once there is a target and a date, the line above says how you are pacing. Swipe a contribution right to take it back. For a steps goal, `[steps]`: each item ticked on the checklist moves the goal along.
- **Habit** (a Progress kind) `[habit · R5]` Tap Did it today each time, or Another day for one you missed. The week starts again every Monday.
- **Steps** (Checklist) `[checklist · R1]` Tap an item to give it a due date, a reminder, a repeat or someone who is on it. Swipe right to remove one.
- **Why this matters to us** (Text) `[text]` A place to write why this goal matters to you.

**Tips:**
- Building a habit? Tap Did it today each time you do it. [flag: r5]
- Look at Progress over time to see how your goal has moved. [flag: r5]
- Start small. A small step each week still counts.

**FAQs:**
- **What kinds of goal are there?** Reach an amount, Reach a number, Finish steps and Build a habit.
- **Can I change the kind later?** Yes. Tap Change kind in the goal's menu. After you add something, money cannot swap with a number or a habit. [flag: r5]
- **Does it show who added what?** Yes. Each entry shows who added it and when. Nothing is added up per person. [flag: r5]
- **What happens when the goal is reached?** You and your partner each see a small celebration once. A Goal reached card then shows at the top of the plan. [flag: r5]
- **Can I add a weekly check-in?** Yes. Turn on Weekly check-in in the goal's menu. You and your partner can each add one line and a feeling. It is off until you turn it on. [flag: r5]
- **Can I take back an amount I added?** Yes. Swipe it right. Tap Undo if you change your mind.

*Parts hidden by a flag:* Change kind, who and when, the chart, the weekly check-in and the reached
celebration (R5); a habit's Did it today view (R5); the Countdown's tap (R7); item details on Steps
beyond due date and who is on it (R1).

---

## Groceries (groceries)

**One-line note:** A shopping list you share with your partner.

**What it's for:** Groceries is a shopping list you share. It can sort items by aisle and show what
the shop may cost. [flag: r3]

**How to use it well:**
1. When you start a plan, say your budget for the shop.
2. Add what you need. Each item goes under its aisle, such as Produce or Dairy. [flag: r3]
3. Tap an item to add how many and a price. The list then shows an Estimated total. [flag: r1, r3]
4. At the shop, tap I'm at the shop. Your partner gets a message asking what to add. [flag: r3]
5. When you finish, tap Done shopping. Type what it came to. [flag: r3]

**The blocks in it:**
- **Shopping list** (Checklist) `[shoppingList · R3]` Tap I'm at the shop to let your partner know and shop aisle by aisle. Add prices to see an Estimated total before you go. Ticked items gather under Bought before. Tap Add again to put one back.
- **Estimated total** (Budget) `[budget]` Counts the estimate from your list. Tap Counts to choose what it adds up. Breakdown shows where the money goes.

**Tips:**
- Item in the wrong aisle? Tap it and pick its aisle. The list remembers it next time. [flag: r3]
- Buy the same things often? Open Bought before and tap Add again. [flag: r3]

**FAQs:**
- **What does my partner get when I'm at the shop?** A message asking if there is anything to add. What they add shows in your shop view, marked New. [flag: r3]
- **Can I untick something I ticked by mistake?** Yes. In the shop view, tap the item again. [flag: r3]
- **Where do the aisles come from?** The app picks one from the item's name, such as Produce or Dairy. Anything it does not know goes under Other. [flag: r3]
- **Can I log what I spent?** Yes. In Done shopping, turn on Log it as a shared expense. It goes to Home & bills if you have that plan. If not, it goes to this plan's expenses. [flag: r3]
- **Can I price an item by the kilo?** Yes. Pick a unit, such as kg or pack. The price is then per unit. [flag: r1, r3]

*Parts hidden by a flag:* aisles, I'm at the shop, Done shopping, Bought before and the Estimated
total source (R3; without it, a plain checklist). Quantity and price in the item sheet (R1, and
only on a shopping list with R3).

---

## Home & bills (home_bills)

**One-line note:** Keep track of the bills you share each month.

**What it's for:** Home & bills keeps the bills for your home in one place. You can see what is due,
what is paid and what is left.

**How to use it well:**
1. When you start a plan, say your monthly budget.
2. Bills starts with Rent, Electricity, Water, Internet and TV. Tap a bill to add its amount.
3. Give each bill a due date. It then shows in the Calendar tab.
4. When you pay a bill, swipe it left to mark it paid.
5. Tap Add expense for any other bill.

**The blocks in it:**
- **Bills** (Expenses) `[expenses]` Swipe left to mark an expense paid. Swipe right to delete it. The totals show what is paid and what is left to pay.
- **Monthly budget** (Budget) `[budget]` Tap Counts to choose what it adds up. Breakdown shows where the money goes.
- **Notes** (Text) `[text]` Write anything about your home costs. Use Home for headings, colours and lists.

**Tips:**
- Give each bill a due date. You get a reminder the day before it is due.
- Tap Split costs in the plan's menu to share costs. Split each line equally or by an amount.
- You can also split a line by a percentage. [flag: r6]

**FAQs:**
- **Does a bill repeat?** Yes. Here, a bill with a due date repeats every month. Once you pay it, it moves to its next due date. [flag: r6]
- **Can a bill repeat every 3 months or every year?** Yes. Open the bill and pick one under Repeats. [flag: r6, billsV2]
- **I marked a bill paid by mistake. Can I take it back?** Yes. Swipe it left again soon after to mark it unpaid.
- **Will I get a reminder?** Yes. It comes on the morning of the day before a bill is due.
- **What is a top-up?** A top-up is for things you pay ahead, such as electricity or data. It has no due date. Swipe it left to top it up, then say how much and who paid. [flag: r6, billsV2]

*Parts hidden by a flag:* bills that repeat and the percentage split (R6); every 3 months or year,
due order, How much this time?, top-ups and Spent (R6 and BillsV2).

---

## Notes (notes)

**One-line note:** A blank page to write on, with room to add more.

**What it's for:** Notes is a blank page you share. Write what you want, and add blocks when you need
them.

**How to use it well:**
1. Tap + to start a new note.
2. Write straight into the page.
3. Tap Home to add headings, colours and lists.
4. Tap Insert to add a checklist, a table, a date or more. It goes where your cursor is.

**The blocks in it:**
- **Text** `[text]` Tap into the text and use Home for headings, colours and lists. Insert adds a checklist, a date or more where your cursor is.

**Tips:**
- Add blocks only when you need them. A blank page is fine.
- Your partner can add to your notes too.

**FAQs:**
- **Can my partner change my note?** Yes. Notes are shared. Your partner can add, change or delete things in it.
- **Can I add a checklist or a photo?** Yes. Tap Insert, then Checklist or Photos.
- **How many photos can one Photos block hold?** Up to 10.
- **I deleted a note by mistake. Can I get it back?** Yes. Right after you swipe it away, tap Undo.

*Parts hidden by a flag:* none.

---

## To-dos (todos)

**One-line note:** A short list of things to do this week.

**What it's for:** To-dos is a short list of things to do. Its items also show in the To-dos list on
the Planning page.

**How to use it well:**
1. Start a plan in To-dos. Its list starts with 3 to 5 to-dos picked from your About us answers.
2. Tap an item to give it a due date or say who is on it.
3. You can also give it a reminder or a repeat. [flag: r1]
4. Tick an item when it is done. Swipe it right to remove it.
5. On the Planning page, tap See all on To-dos to see every to-do.

**The blocks in it:**
- **To do** (Checklist) `[checklist · R1]` Tap an item to give it a due date, a reminder, a repeat or someone who is on it. Swipe right to remove one.

**Tips:**
- Say who is on an item. Then only that person gets its reminder.
- Remove starter to-dos that do not fit you. Swipe them right.

**FAQs:**
- **Where do I see all my to-dos?** On the Planning page, tap See all on To-dos. It lists open items that have a due date or someone on them. Bills with a due date show too.
- **Does an item in a To-dos plan need a date to show there?** No. Every open item in a To-dos plan shows in the list.
- **When do reminders come?** On the morning a to-do is due. The person on it gets one. If nobody is on it, you and your partner each get one.
- **Will I be reminded again if it is overdue?** Once. An overdue to-do gets one more reminder within a week. After that, it is not reminded again.
- **What if nobody has taken an item?** If it is due within a week, it shows under Needs you in the Calendar tab.
- **Can I turn reminders off?** Yes. Go to Settings, then Notifications. Turn off To-do reminders.

*Parts hidden by a flag:* reminder, repeat, steps, notes and reordering in item details (R1);
Take turns, Today and Upcoming (R4).

---

## Trips (trips)

**One-line note:** Plan a trip: dates, places, costs and what to pack.

**What it's for:** Trips keeps everything for a trip in one plan. It holds the dates, the places, the
costs and the packing list.

**How to use it well:**
1. When you start a plan, say if you know your dates. You can also say where you are going.
2. Add photos to the Cover. They show at the top of the plan.
3. No dates yet? Tap Suggest dates in Pick dates. Then tap Works for me on the ones you can do.
4. Add what the trip costs to Expenses. It starts with Flights and Stay.
5. Plan each day in the Itinerary. Tick off the Packing list before you go.

**The blocks in it:**
- **Cover** (Photos) `[photo]` Add up to 10 photos. Location details are taken out before they are saved. Swipe the pile to browse. Tap one to open it.
- **Countdown** `[countdown · R7]` Counts the days to your trip. Before the dates are locked, it helps you pick them. During the trip it shows the day you are on.
- **Pick dates** (Date poll) `[datePoll]` Suggest a few dates. Tap Works for me on the ones you can do. When you and your partner pick the same one, tap Lock it in. It then becomes the plan's date.
- **Destination** (Place) `[place]` Tap Open in Maps to get there. The pencil changes the place.
- **Budget** `[budget]` Adds up what you count. Tap Counts to choose which expenses. Breakdown shows where the money goes.
- **Expenses** `[expenses]` Starts with Flights and Stay. Swipe left to mark one paid. Swipe right to delete it.
- **Places to stay** (Link) `[link]` A link shows a preview. YouTube links play in the plan. Change it with Edit link in the block's menu.
- **Itinerary** (Table) `[table]` A table with Day, Plan, Where and Cost. Tap a row to edit it. Swipe it right to delete it.
- **Packing** (Checklist) `[checklist · R1]` Starts with Passports, Chargers and Toiletries. Tap an item to give it a due date, a reminder or someone who is on it.
- **Notes** (Text) `[text]` Write anything else about the trip.

**Tips:**
- Lock in your dates with Pick dates. The Itinerary then shows each day of the trip. [flag: r7]
- Tap Add to this day to add a plan to that day. [flag: r7]

**FAQs:**
- **What if I do not know the dates yet?** Tap Not yet. The plan keeps Pick dates, so you can choose dates later.
- **Why is there no Pick dates?** You gave your dates when you started the plan. So the plan has no poll. Your dates are on the countdown.
- **Can my partner pick dates too?** Yes. You each tap Works for me on the dates you can do. When you both pick the same one, tap Lock it in. It becomes the plan's date.
- **Does the itinerary group by day?** Yes. Rows sit under their day. Rows with no day sit at the end. Dates you lock in with Pick dates also show the empty days, for trips up to 31 days. [flag: r7]
- **Does the trip show on the calendar and map?** Dates you lock in with Pick dates show in the Calendar tab. A trip with a Destination shows as a pin on the Map tab.
- **Do my photos keep their location?** No. Location details are taken out before photos are saved.

*Parts hidden by a flag:* the Countdown's "Pick your dates" and trip-day states (R7); the itinerary
grouped by day and Add to this day (R7); item details on Packing beyond due date and who is on it (R1).

---

## Wishlist (wishlist)

**One-line note:** Share what you would love, so gifts are easy to choose.

**What it's for:** Wishlist is a place for things you would love to have, and gift ideas for your
partner.

**How to use it well:**
1. When you start a plan, say your gift budget.
2. Tap Add a wish and give it a name. Add a link, a price or notes if you like. [flag: r2]
3. On your partner's wishes, tap I'll get this when you plan to buy one. Your partner will not see it. [flag: r2]
4. Keep gift ideas for your partner with Add an idea. Only you can see them. [flag: r2]
5. Bought one of your own wishes? Tap I got it. [flag: r2]

**The blocks in it:**
- **Wishlist** `[wishlist · R2]` Tap I'll get this on your partner's wish (a surprise until it is marked given), or I got it on your own wish once you have bought it yourself. Ideas for your partner are gifts you are thinking of getting them, and only you can see them.
- **Gift budget** (Budget) `[budget]` A budget can follow a Wishlist. It then counts only your own gifts and ideas, so each of you sees your own. Tap Counts to choose.

**Tips:**
- Add a link to a wish. It can show a picture of the item. [flag: r2]
- Turn on Most wanted for the wishes you want most. They show a star. [flag: r2]

**FAQs:**
- **Will my partner know I am getting a gift?** No. Your partner does not see that anyone is getting it. [flag: r2]
- **How does my partner find out I gave it?** Open the wish's menu and tap Mark as given. Your partner then sees it as Received. [flag: r2]
- **What if my partner removes a wish I was getting?** It moves to your Ideas. You also see a short note about it. [flag: r2]
- **Can my partner see my Ideas?** No. Only you can see them. [flag: r2]
- **I bought my own wish. What do I do?** Tap I got it. It moves to the bottom, marked Got it. Your partner sees you got it, so nobody buys it twice. Changed your mind? Tap Not yet in the wish's menu. [flag: r2]
- **What is Ours — to sort?** Wishes that belong to nobody yet sit there. Move each one to My wishes or to your partner's wishes. [flag: r2]

*Parts hidden by a flag:* the Wishlist's sides, claims, ideas and totals, and the Wishlist budget
source (R2). Without R2 a Wishlist reads as a plain list of names.

---

## Your own plans (no template)

**One-line note:** Add blocks with Insert, at the bottom of the plan. Read more about each block.

**What it's for:** A plan in a category you made starts blank. You choose the blocks it needs.

**How to use it well:**
1. Tap + on the category page and give your plan a title.
2. In the plan, tap Insert in the bar at the bottom.
3. Tap a block, such as Checklist, Date, Place or Budget. It goes where your cursor is.
4. Add more blocks as the plan grows.
5. Come back any time. Your partner can add and change things too.

**The blocks you can add with Insert:**
- **Text** `[text]` Use Home for headings, colours and lists. Insert adds a checklist, a date or more where your cursor is.
- **Checklist** `[checklist · R1]` Tap an item to give it a due date, a reminder, a repeat or someone who is on it. Swipe right to remove one.
- **Date** `[date]` A date set here shows in the Calendar tab, with a countdown under it. Pick one day, or a start and an end.
- **Table** `[table]` Tap the columns button to add money, dates, yes or no, and more. Tap a row to edit it. Swipe it right to delete it.
- **Photos** `[photo]` Add up to 10 photos. Location details are taken out before they are saved. Swipe the pile to browse. Tap one to open it.
- **Link** `[link]` A link shows a preview. YouTube links play in the plan. Change it with Edit link in the block's menu.
- **Place** `[place]` Tap Open in Maps to get there. The pencil changes the place.
- **Expenses** `[expenses]` Swipe left to mark an expense paid. Swipe right to delete it. The totals show what is paid and what is left to pay.
- **Budget** `[budget]` Tap Counts to choose what it adds up, from every expense in the plan to a single list. Breakdown shows where the money goes.
- **Date poll** `[datePoll]` Suggest a few dates and tap Works for me on the ones you can do. When you and your partner pick the same one, Lock it in makes it the plan's date.
- **Countdown** `[countdown · R7]` Tap the countdown to count to one of the plan's dates or a date of its own. It shows how many days are left.
- **Progress** `[goal]` or `[steps]` or `[habit · R5]` Track an amount, a number, the steps in a checklist, or a habit. Tap Add each time you put money or a number toward it.
- **Dual clock** `[dualClock]` Shows your time and your partner's, with their city. It fills in when your partner shares their location.
- **Wishlist** `[wishlist · R2]` Tap I'll get this on your partner's wish, or I got it on your own. Ideas for your partner are only for you.
- **Heart privately** `[pickList · R6]` What you heart or like stays private until you and your partner pick the same one. Then it shows as a match.

**Tips:**
- Start with the one or two blocks you need. Add more later.
- A countdown counts to one date. With more than one date in the plan, tap it to pick which.

**FAQs:**
- **Can every new plan start with the same blocks?** Yes. Tap Edit template in the category's menu. New plans can then start from it.
- **Where does a new block go?** Where your cursor is. With no cursor, it goes after the block you last tapped, or at the end.
- **Does a date show on my calendar?** Yes. A date set in a Date block shows in the Calendar tab.
- **Can I move or delete a block?** Yes. Open the block's menu. Tap Move up, Move down or Delete.

*Parts hidden by a flag:* each block's own flag as tagged above. Insert offers Wishlist only with R2
and Heart privately only with R6 (`block_tool_tray.dart:22-35`, `planning_entry_screen.dart:1093`).
