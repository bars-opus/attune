// lib/app/documentations/user_manual/data/planning_docs.dart
//
// Planning — the couple's shared journal of plans (lib/features/planning).
// Always listed; the Map tab is described in couple_map_docs.dart.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';

class PlanningDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => 'Planning';

  @override
  String get id => 'planning';

  @override
  String getSubtitle(BuildContext context) =>
      'One shared place for trips, lists, money and everything you\'re planning';

  @override
  IconData get icon => Icons.event_note_outlined;

  @override
  int get order => 4;

  /// Dictation (plan 2026-12-03): the mic exists only under its flag.
  static bool _dictation(BuildContext context) =>
      DocumentationRegistry.passageVisible(
        'dictation',
        documentationFlagsOf(context),
      );

  /// Planning workspace Round 1: item details, Ask, hearts, reminders and
  /// reordering exist only under `planning_workspace_r1`.
  static bool _workspace(BuildContext context) =>
      DocumentationRegistry.passageVisible(
        'planningWorkspace',
        documentationFlagsOf(context),
      );

  /// The activity switch also needs the server's `planning_activity_push`.
  static bool _activity(BuildContext context) =>
      DocumentationRegistry.passageVisible(
        'planningActivity',
        documentationFlagsOf(context),
      );

  /// Round 2: the Wishlist block exists only under `planning_workspace_r2`.
  static bool _wishlist(BuildContext context) =>
      DocumentationRegistry.passageVisible(
        'planningWishlist',
        documentationFlagsOf(context),
      );

  /// Round 3: the shopping list exists only under `planning_workspace_r3`.
  static bool _groceries(BuildContext context) =>
      DocumentationRegistry.passageVisible(
        'planningGroceries',
        documentationFlagsOf(context),
      );

  /// Round 4: take turns and the Today / Upcoming views exist only under
  /// `planning_workspace_r4`.
  static bool _todosR4(BuildContext context) =>
      DocumentationRegistry.passageVisible(
        'planningTodosR4',
        documentationFlagsOf(context),
      );

  /// Round 5: Goals (kinds, habits, who and when, the chart, the weekly
  /// check-in, reaching a goal) exist only under `planning_workspace_r5`.
  static bool _goalsR5(BuildContext context) =>
      DocumentationRegistry.passageVisible(
        'planningGoalsR5',
        documentationFlagsOf(context),
      );

  /// Round 6: bills that repeat, the percentage split, the guest list and
  /// private hearts exist only under `planning_workspace_r6`.
  static bool _moneyR6(BuildContext context) =>
      DocumentationRegistry.passageVisible(
        'planningMoneyR6',
        documentationFlagsOf(context),
      );

  /// Round 7: date ideas, the itinerary by day and the countdown's "Pick
  /// your dates" exist only under `planning_workspace_r7`.
  static bool _restR7(BuildContext context) =>
      DocumentationRegistry.passageVisible(
        'planningRestR7',
        documentationFlagsOf(context),
      );

  /// Home & bills v2: what's due first, bills every 3 months or year, the
  /// amount each time, top-ups and Spent exist only under
  /// `planning_bills_v2` (with Round 6).
  static bool _billsV2(BuildContext context) =>
      DocumentationRegistry.passageVisible(
        'planningBillsV2',
        documentationFlagsOf(context),
      );

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'planning_what',
      title: 'What Planning is',
      subtitle: 'Shared between the two of you',
      icon: Icons.event_note_outlined,
      category: 'Planning',
      order: 1,
      contents: [
        ManualContent(
          id: 'planning_shared',
          title: 'Your couple\'s journal',
          numberPrefix: '1',
          content:
              'Planning is shared: either of you can add, change or delete anything in it. It carries the name you chose for your chat.',
        ),
        ManualContent(
          id: 'planning_tabs',
          title: 'Three tabs',
          numberPrefix: '2',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            '**Planning:** your to-dos, then your categories and plans, with what you worked on recently.',
            '**Calendar:** your Together calendar — dates, rituals, plans and memories.',
            '**Map:** where each of you roughly is, and the stories you pinned (when available).',
          ],
        ),
      ],
    ),
    ManualSection(
      id: 'planning_plans',
      title: 'Categories and plans',
      subtitle: 'Start blank or from an idea',
      icon: Icons.folder_open_outlined,
      category: 'Planning',
      order: 2,
      contents: [
        ManualContent(
          id: 'planning_categories',
          title: 'Categories',
          numberPrefix: '1',
          content:
              'Group your plans into categories like Trips or Home. Create one from scratch or start from an idea, then reorder, hide or rename it from its menu.',
        ),
        ManualContent(
          id: 'planning_entries',
          title: 'Plans',
          numberPrefix: '2',
          content:
              'Inside a category, swipe a plan right to delete it (with Undo) or left to pin it. In a plan\'s menu you can mark it done, reopen it, or start the next one.',
        ),
        ManualContent(
          id: 'planning_new_dot',
          title: 'New from your partner',
          numberPrefix: '3',
          content:
              'A dot on a plan means your partner changed it since you last opened it; its category and Recent show one too. Opening the plan clears them.',
        ),
        ManualContent(
          id: 'planning_put_away',
          title: 'Put away gently',
          numberPrefix: '4',
          content:
              'For a plan you no longer want in front of you, choose "Put away gently" in its menu. It moves to Done & archived without a sound: no notice to anyone, its countdown reminders stop, and it leaves Recent and the calendar. Reopen it any time.',
        ),
        ManualContent(
          id: 'planning_template',
          title: '',
          content:
              'Each category can have a template, so every new plan in it starts with the same blocks.',
          type: ManualContentType.tip,
        ),
        ManualContent(
          id: 'planning_template_question',
          title: '',
          content:
              'Some templates ask one question when you start a plan: Goals asks what you\'re working toward, Trips and Next visit your dates, Events what you\'re celebrating and when, Baby the due date, Diet how often you\'ll cook at home, and Groceries, Wishlist and Home & bills your budget. Your answer fills the plan so it\'s ready to use. Tap Skip to start from the template as it is.',
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'planning_blocks',
      title: 'Building a plan',
      subtitle: 'Add the blocks you need',
      icon: Icons.view_agenda_outlined,
      category: 'Planning',
      order: 3,
      contents: [
        ManualContent(
          id: 'planning_blocks_list',
          title: 'Blocks',
          numberPrefix: '1',
          content: 'A plan is made of blocks you add and arrange:',
          type: ManualContentType.bulletList,
          bulletPoints: [
            'Text, Checklist, Table, Photos, Link and Place.',
            'Date, Date poll, Countdown and Dual clock.',
            'Expenses, Budget and Progress.',
          ],
        ),
        ManualContent(
          id: 'planning_todos',
          title: 'To-dos nobody has taken',
          numberPrefix: '2',
          content:
              'A checklist item with no owner, due within a week, shows for each of you under "Needs you" in Calendar until someone takes it on.',
        ),
        ManualContent(
          id: 'planning_polls',
          title: 'Date polls',
          numberPrefix: '3',
          content:
              'Offer a few dates and each pick the ones that work. Until you vote, the poll waits for you under "Needs you".',
        ),
        ManualContent(
          id: 'planning_links',
          title: '',
          content:
              'A countdown counts to one date and a progress bar tracks one checklist, due by one date. Each says which ("Counts to", "Tracks", "By"); with more than one to choose from, tap it to pick another. Adding or moving blocks never changes it.',
          type: ManualContentType.tip,
        ),
        ManualContent(
          id: 'planning_money',
          title: 'Money, without a scoreboard',
          numberPrefix: '4',
          content:
              'Expenses can be split, and "Settle up?" helps you even out — but Attune never ranks who paid more.',
        ),
        ManualContent(
          id: 'planning_budget',
          title: 'Budgets',
          numberPrefix: '5',
          content:
              'A budget counts all of the plan\'s expenses, or just one Expenses block or table — tap "Counts" to choose. A new budget follows the plan\'s only expenses or money table by itself, so a plan can have one budget for flights and another for food. Its Breakdown tab shows what it counts as a chart: paid, not yet paid, and what\'s left.',
        ),
        ManualContent(
          id: 'planning_bills',
          title: 'Bills',
          numberPrefix: '6',
          content:
              _moneyR6(context)
                  ? 'Give an expense a due date and it shows on the Calendar that day, marked as a bill. In Home & bills a bill repeats every month by itself: mark it paid and it moves on to next month.'
                  : 'Give an expense a due date and it shows on the Calendar that day, marked as a bill. "Start the next one" carries your bills into a new plan, unpaid, with past due dates moved to the next month.',
        ),
        ManualContent(
          id: 'planning_table_total',
          title: '',
          content:
              'A table with a money column shows its total in a row underneath. With two or more money columns, a total of all of them follows.',
          type: ManualContentType.tip,
        ),
        if (_dictation(context)) ...[
          const ManualContent(
            id: 'planning_dictation',
            title: 'Talk instead of typing',
            numberPrefix: '7',
            content:
                'Tap the mic in a plan\'s title, a checklist item, a table cell, an expense or a note, or in the bar above the keyboard while you write, and say what you want to write. Your words appear lighter as you speak, then settle where the cursor is. Tap the mic again, tap Done, or pause, and it stops. Nothing is saved until the plan saves it, just as with typing.',
            type: ManualContentType.text,
          ),
          const ManualContent(
            id: 'planning_dictation_privacy',
            title: '',
            type: ManualContentType.tip,
            content:
                'Attune doesn\'t record or keep anything you say. Your phone\'s own speech recognition turns it into text, on the phone itself where it can; where it can\'t, your phone may use Apple\'s or Google\'s speech service, as the keyboard\'s own dictation does.',
          ),
        ],
      ],
    ),
    // Planning to-dos plan 2026-12-03, Task 12. No flag: To-dos ships
    // without a client flag (the server's planning_reminders flag only
    // stops the pushes).
    ManualSection(
      id: 'planning_todos_reminders',
      title: 'To-dos and reminders',
      subtitle: 'What\'s yours, and a nudge on the day',
      icon: Icons.checklist_rounded,
      category: 'Planning',
      order: 4,
      contents: [
        ManualContent(
          id: 'planning_todos_view',
          title: 'To-dos',
          numberPrefix: '1',
          content:
              'Every checklist item with an owner or a due date, from every plan, in one list at the top of Planning. Show yours, everything in your journal, or what\'s overdue, and tick things off right there. Bills with a due date in Home & bills are listed too; tap one to open its plan.',
        ),
        ManualContent(
          id: 'planning_todo_reminders',
          title: 'A reminder on the day',
          numberPrefix: '2',
          content:
              'On the morning a to-do is due, its owner gets one reminder; with no owner, each of you does. In Home & bills it comes the day before. Several on one day arrive as one. A to-do that goes past its day gets one more reminder within the week.',
        ),
        ManualContent(
          id: 'planning_goal_nudges',
          title: 'Goal nudges',
          numberPrefix: '3',
          content:
              'Turn on Goal nudges in Settings → Notifications to hear, at most once a week, about a goal that\'s behind its pace.',
        ),
        if (_todosR4(context)) ...const [
          ManualContent(
            id: 'planning_todos_turns',
            title: 'Take turns',
            numberPrefix: '4',
            content:
                'Give a repeating to-do an owner and turn on Take turns in its details. Each time it\'s done it goes to the other of you, and its reminder follows. Undo puts it back. Choose your couple as the owner to stop taking turns.',
          ),
          ManualContent(
            id: 'planning_todos_today_upcoming',
            title: 'Today and Upcoming',
            numberPrefix: '5',
            content:
                'Today shows everything due today, yours and your partner\'s, bills included. Upcoming shows what\'s next, grouped by day. The tab with your couple\'s name shows everything.',
          ),
        ],
        ManualContent(
          id: 'planning_reminders_quiet',
          title: '',
          type: ManualContentType.tip,
          content:
              'Reminders come in your own morning, and stop while you\'re in a quiet patch. Turn them off any time in Settings → Notifications.',
        ),
      ],
    ),
    // Personalised starters plan 2026-12-03: the starter categories fit
    // About us. Copy shares About us's cultural review before production.
    ManualSection(
      id: 'planning_starters',
      title: 'Starter categories',
      subtitle: 'Fitted to what you shared in About us',
      icon: Icons.auto_awesome_outlined,
      category: 'Planning',
      order: 5,
      contents: [
        ManualContent(
          id: 'planning_starters_fit',
          title: 'Fitted to About us',
          numberPrefix: '1',
          content:
              'Planning adds categories when it fits what you shared in About us: your relationship, how you live, and whether there are children in your life together. Every couple gets Events, expecting couples get Baby, long-distance couples get Next visit, and couples with children get Family. Home & bills, Groceries and Diet are added unless you\'ve said you live apart, and journals that have them keep them. A category isn\'t added if your journal already has one like it.',
        ),
        ManualContent(
          id: 'planning_starters_todos',
          title: 'To-dos',
          numberPrefix: '2',
          content:
              'Your journal gets a To-dos category. Its template, This week, starts with three to five to-dos picked for where you are, like a wedding budget, the next visit, or the kids\' check-ups. Anything open in a To-dos plan shows in the To-dos list at the top of Planning, even without an owner or a date.',
        ),
        ManualContent(
          id: 'planning_starters_events',
          title: 'Events',
          numberPrefix: '3',
          content:
              'Events holds your big days: a wedding, a birthday, an anniversary, an engagement, a baby shower, a graduation, a party or something else. When you start one, pick what you\'re celebrating and, if you know it, the day. The plan opens on a cover in that event\'s colour, with a countdown, a budget, the usual costs for that kind of day ready for your amounts, and a list of what to book. A wedding\'s list includes the customary rites for engaged couples. Tap the name on the cover to rename it, or the kind under it to change it.',
        ),
        ManualContent(
          id: 'planning_starters_changes',
          title: 'When your answers change',
          numberPrefix: '4',
          content:
              'A category that newly fits appears the next time you open Planning. Nothing is ever removed, hidden or moved for you. If life changes, Events, Baby, Family and Next visit can be deleted, and they won\'t come back. A template nobody has edited updates to fit; one you\'ve edited stays as you left it.',
        ),
        ManualContent(
          id: 'planning_starters_ideas',
          title: '',
          type: ManualContentType.tip,
          content:
              'Under New category, ideas that fit you are listed first, under Suggested for you. Ideas already in your journal aren\'t shown again.',
        ),
      ],
    ),
    if (_workspace(context))
      ManualSection(
        id: 'planning_item_details',
        title: 'Details on an item',
        subtitle: 'Who, when, how often, and a little nudge',
        icon: Icons.tune_rounded,
        category: 'Planning',
        order: 6,
        contents: [
          const ManualContent(
            id: 'planning_details_edit',
            title: 'Edit details',
            numberPrefix: '1',
            content:
                'Open a checklist item or a to-do and choose Edit details. Add a quantity and unit, star it as Important (it moves to the top of its section), pick its section, and say who\'s on it: you, your partner, or the two of you. Give it a due date, a repeat (every day, week, month or chosen days), a few steps (up to 20) and notes. The details come in groups (The item, Where it goes, Who\'s on it, When, Steps and Notes), each with a line saying how it works.',
          ),
          const ManualContent(
            id: 'planning_details_seen',
            title: 'What a row shows',
            numberPrefix: '2',
            content:
                'A row shows who ticked it and when, how many steps are done (1/3), and small marks for notes and repeats.',
          ),
          const ManualContent(
            id: 'planning_ask',
            title: 'Ask your partner',
            numberPrefix: '3',
            content:
                'Choose Ask on an item to hand it to your partner. They can Accept it, or Hand it back with a note if they like.',
          ),
          const ManualContent(
            id: 'planning_hearts',
            title: 'Send a heart',
            numberPrefix: '4',
            content:
                'When your partner ticks something off, send a heart. It\'s just a small thank-you; nothing is counted.',
          ),
          const ManualContent(
            id: 'planning_item_reminders',
            title: 'Reminders',
            numberPrefix: '5',
            content:
                'Choose the morning of the day, a time on the day, or a time the day before, or no reminder. When a reminder arrives, tap it to be reminded again in an hour or tomorrow morning.',
          ),
          if (_activity(context))
            const ManualContent(
              id: 'planning_activity_switch',
              title: 'Hear when your partner changes a plan',
              numberPrefix: '6',
              content:
                  'In a plan\'s menu, turn on "Tell me when your partner changes this plan". You\'ll hear about it at most once every three hours, with changes gathered together.',
            ),
          const ManualContent(
            id: 'planning_reorder',
            title: 'Put things in order',
            numberPrefix: '7',
            content:
                'Press and drag an item to move it. With a screen reader, use Move up and Move down.',
          ),
          const ManualContent(
            id: 'planning_offline_conflict',
            title: 'If you both changed the same item',
            numberPrefix: '8',
            content:
                'Edits, deletes, moves and expense lines you make offline are kept and sent later. If your partner changed the same item meanwhile, you choose Keep mine or Use theirs.',
          ),
        ],
      ),
    if (_wishlist(context))
      const ManualSection(
        id: 'planning_wishlist',
        title: 'Wishlist and gifts',
        subtitle: 'What you would love, and the surprises you plan',
        icon: Icons.card_giftcard_rounded,
        category: 'Planning',
        order: 7,
        contents: [
          ManualContent(
            id: 'planning_wish_add',
            title: 'Add your wishes',
            numberPrefix: '1',
            content:
                'In a Wishlist, choose Add a wish. Give it a name, and if you like a link, a price, a size or colour, and a star for Most wanted. A link shows a small picture of the item. Things you listed together sit under Ours — to sort until one of you moves them to your own wishes or your partner\'s.',
          ),
          ManualContent(
            id: 'planning_wish_secret',
            title: 'Getting a gift stays a surprise',
            numberPrefix: '2',
            content:
                'On your partner\'s wishes, choose I\'ll get this. They never see who is getting what, or that anyone is. When you have given it, choose Mark as given and it shows to them as received. If they remove a wish you were getting, it moves into your Ideas and you get a short note.',
          ),
          ManualContent(
            id: 'planning_wish_ideas',
            title: 'Your private ideas',
            numberPrefix: '3',
            content:
                'Ideas for your partner are only for you: they never see them. A budget can follow a Wishlist; it then counts only your own gifts and ideas, so each of you sees your own.',
          ),
          ManualContent(
            id: 'planning_wish_got',
            title: 'When you get it yourself',
            numberPrefix: '4',
            content:
                'Bought one of your own wishes? Choose I got it. It moves to the bottom as Got it, and your partner sees you got it, so nobody buys it twice. If they were getting it, only they are told, with a short note. Changed your mind? Choose Not yet in the wish\'s menu. On things you listed together, either of you can choose We got it.',
          ),
        ],
      ),
    if (_groceries(context))
      const ManualSection(
        id: 'planning_groceries',
        title: 'Groceries',
        subtitle: 'One shared shopping list, sorted by aisle',
        icon: Icons.shopping_cart_outlined,
        category: 'Planning',
        order: 8,
        contents: [
          ManualContent(
            id: 'planning_groceries_prices',
            title: 'Prices and the Estimated total',
            numberPrefix: '1',
            content:
                'Tap an item to add how many and a price each (or per kilo, per pack). The list shows an Estimated total of what is still to buy. A budget can follow the list and count that estimate.',
          ),
          ManualContent(
            id: 'planning_groceries_aisles',
            title: 'Aisles sort themselves',
            numberPrefix: '2',
            content:
                'New items go under the aisle they belong to, like Produce or Dairy. If one lands in the wrong aisle, move it or pick its aisle in the item details. The plan remembers, so next time it goes where you put it.',
          ),
          ManualContent(
            id: 'planning_groceries_again',
            title: 'Bought before',
            numberPrefix: '3',
            content:
                'Ticked items gather under Bought before. Choose Add again to put one back on the list, with its amount and price.',
          ),
          ManualContent(
            id: 'planning_groceries_shop',
            title: "I'm at the shop",
            numberPrefix: '4',
            content:
                "Choose I'm at the shop when you get there. Your partner gets one note asking if there is anything to add, and what they add shows up on your screen straight away, marked New. The shop view has large rows, sorted by aisle; tick as you go, and tap again to untick.",
          ),
          ManualContent(
            id: 'planning_groceries_done',
            title: 'Done shopping',
            numberPrefix: '5',
            content:
                'When you are done, type what it came to. You can log it as a shared expense: it goes to Home & bills if you have that plan, or to this plan\'s expenses.',
          ),
        ],
      ),
    if (_goalsR5(context))
      const ManualSection(
        id: 'planning_goals',
        title: 'Goals',
        subtitle: 'Reach a number, finish steps, or build a habit',
        icon: Icons.flag_outlined,
        category: 'Planning',
        order: 9,
        contents: [
          ManualContent(
            id: 'planning_goals_kinds',
            title: 'Kinds of goal',
            numberPrefix: '1',
            content:
                'When you add a Progress block, choose what kind of goal it is: reach an amount of money, reach a number, finish the steps in a checklist, or build a habit. Change kind in the block\'s menu switches it later; once something has been added, money and counted goals can\'t swap with each other.',
          ),
          ManualContent(
            id: 'planning_goals_habits',
            title: 'Habits',
            numberPrefix: '2',
            content:
                'A habit counts days: choose how many times a week, from 1 to 7, and tap Did it today. One mark a day for your couple, whoever taps it, and Another day lets you add one from the last week. The week starts fresh every Monday. Diet\'s Cook at home is a habit.',
          ),
          ManualContent(
            id: 'planning_goals_who_when',
            title: 'Who and when',
            numberPrefix: '3',
            content:
                'Each contribution says who added it and when, so you can see how it came together. Nothing is added up by person.',
          ),
          ManualContent(
            id: 'planning_goals_chart',
            title: 'Progress over time',
            numberPrefix: '4',
            content:
                'Under the bar, a chart shows how the goal has moved since it started. A habit shows its recent weeks as bars.',
          ),
          ManualContent(
            id: 'planning_goals_checkin',
            title: 'A weekly check-in',
            numberPrefix: '5',
            content:
                'Turn on Weekly check-in in a goal\'s menu, and each of you can add one line and a feeling about the week. They\'re kept as the goal\'s story under How it\'s been going. It\'s off until you turn it on, nothing is counted, and there are no reminders.',
          ),
          ManualContent(
            id: 'planning_goals_reached',
            title: 'Reaching a goal',
            numberPrefix: '6',
            content:
                'When a goal is reached, each of you sees it celebrated once, on your own phone. From there you can Share a win.',
          ),
        ],
      ),
    if (_moneyR6(context))
      const ManualSection(
        id: 'planning_money_big_days',
        title: 'Money and big days',
        subtitle: 'Bills that repeat, fair splits, guests and names',
        icon: Icons.celebration_outlined,
        category: 'Planning',
        order: 10,
        contents: [
          ManualContent(
            id: 'planning_bills_repeat',
            title: 'Bills that repeat',
            numberPrefix: '1',
            content:
                'In Home & bills, a bill with a due date repeats every month. Mark it paid and that month is kept, and the bill moves on to the same day next month. You\'re reminded the day before it is due. Paid by mistake? Undo takes it back for a few minutes. "Repeats every month" in the bill turns it on or off, in any plan.',
          ),
          ManualContent(
            id: 'planning_split_percent',
            title: 'Splitting a bill',
            numberPrefix: '2',
            content:
                'With split on, each expense can be shared equally, by an amount, or by a percentage: say what share the other person owes, and you see what that comes to.',
          ),
          ManualContent(
            id: 'planning_guest_list',
            title: 'The guest list',
            numberPrefix: '3',
            content:
                'An event\'s guest list holds up to 500 guests, each with an RSVP and a meal. The answers are counted above the list: tap one to see just those guests, and tap it again to see everyone. With a long list you can search too. Any table can have a choice column like these.',
          ),
          ManualContent(
            id: 'planning_private_hearts',
            title: 'Private hearts',
            numberPrefix: '4',
            content:
                'In a list of names (or ideas), each of you can heart the ones you like. Your hearts are private: nothing in Attune shows your heart to your partner. Only a name you both heart shows, under "You both love this". A heart sends no notification. Your own hearts are included in Download my data.',
          ),
        ],
      ),
    if (_restR7(context))
      const ManualSection(
        id: 'planning_rest',
        title: 'Date nights, trips and visits',
        subtitle: 'Ideas to share, days to fill, dates to pick',
        icon: Icons.favorite_border_rounded,
        category: 'Planning',
        order: 11,
        contents: [
          ManualContent(
            id: 'planning_date_ideas',
            title: 'Date ideas',
            numberPrefix: '1',
            content: '',
            type: ManualContentType.bulletList,
            bulletPoints: [
              '**Ideas:** Date nights starts with a few everyday ideas, plus any you picked when you set up Planning. Either of you can add, change or remove them. Browse ideas opens the list, and Surprise us picks one for you.',
              '**By kind:** under "You both liked this", your ideas and over a hundred more sit in their kinds: outdoors, active, games, at home, creative, food, culture, relax and outings (your own wording first, as Your own ideas). Show all opens every idea of a kind. Filter by Free, At home, Daytime, Evening or Rainy day, or search with the magnifier at the top. Tap one to see what it is and things to do; like it or add it and it joins your ideas.',
              '**Likes are private:** nothing in Attune shows your like to your partner. Only an idea you both like shows, as "You both liked this". A like sends no notification, and your own likes are in Download my data.',
              '**A link on an idea:** add a link (a post, a venue\'s page) and it shows a preview, as a wish does.',
              '**Surprise us:** picks a date idea at random from every kind, the library\'s and your own, on your phone only. If it\'s one you both liked, it says so. It leaves out ideas you planned in the last 30 days. Another picks again, without repeating until it has shown them all.',
              '**Plan this date:** asks "When\'s the date?" (or Not yet), then makes a plan you both see, with the idea\'s note under "The plan" and its address in the Idea link. A new Date nights plan asks the same.',
              '**New plan (+):** as you type the title, matching ideas from the library show up. Pick one and what it is about, with things to try, goes into The plan. Not sure yet? Tap "Need an idea? Browse ideas" to look through them first.',
              '**Last time:** an idea you\'ve done shows the month you last did it. No counts.',
              '**Each plan:** a countdown to the date, When, Where, The plan, an Idea link, a Budget with its Expenses (Food, Drinks and Transport to start), What we loved and Memories (photos and videos you took together, or the link if you already posted them; videos up to 3 minutes).',
              '**On your calendar and map:** a date night shows on its day in the calendar, and on the map at its Where with a heart pin. A trip shows on its days once it has its dates (given when you start it, or locked in with Pick dates), and at its Destination with a plane pin. Tap any of them to open the plan.',
              '**A date\'s page:** opens on the idea\'s icon in its own colour, with the date\'s name under it. Tap the name to rename it. Once the date is over, the first photo in its Memories takes the icon\'s place.',
              '**Previous dates:** the date nights you\'ve had, newest first, with where you went, what you loved and your first memory photo. Tap one to open it.',
              '**What we loved:** for a few days after a date, Date nights asks "How was it?" until you write what you loved. Not now hides it on your phone. It never sends a notification.',
            ],
          ),
          ManualContent(
            id: 'planning_trip_days',
            title: 'A trip, day by day',
            numberPrefix: '2',
            content:
                'A trip\'s itinerary groups its plans by day. Once the trip has its dates, every day shows, empty ones too, so you can fill them: Add to this day starts a row on that day. Plans with no day yet sit at the end. "Group by day" in Edit columns turns it on or off for any table with a date column.',
          ),
          ManualContent(
            id: 'planning_pick_your_dates',
            title: 'Pick your dates',
            numberPrefix: '3',
            content:
                'Before your dates are locked, a visit\'s countdown helps you pick them: suggest a few dates in the poll, mark the ones that work for you, and when you both chose the same dates, Lock it in. Then it counts down. During the visit it shows the day you\'re on, and afterwards how long ago it was.',
          ),
        ],
      ),
    if (_billsV2(context))
      const ManualSection(
        id: 'planning_bills_spent',
        title: 'Bills and what you spent',
        subtitle: 'What\'s due, top-ups, and where the money went',
        icon: Icons.receipt_long_outlined,
        category: 'Planning',
        order: 12,
        contents: [
          ManualContent(
            id: 'planning_bills_due',
            title: 'What\'s due first',
            numberPrefix: '1',
            content:
                'In a block with bills, what\'s overdue comes first, then what\'s due soonest, then the rest. A bill due within a week says so: Overdue, Due today, or Due in a few days. Another order is in the block\'s menu.',
          ),
          ManualContent(
            id: 'planning_bills_kinds',
            title: 'Bills, top-ups and one-offs',
            numberPrefix: '2',
            content: '',
            type: ManualContentType.bulletList,
            bulletPoints: [
              '**Bill:** repeats every month, every 3 months or every year. When you mark it paid, you\'re asked how much it was this time; that amount is kept, and next time starts from it.',
              '**Top-up:** for prepaid electricity, data and the like. It has no due date. Swipe it and tap Top up to say how much and who paid; the line shows your last top-up.',
              '**One-off:** paid once, then struck through.',
            ],
          ),
          ManualContent(
            id: 'planning_bills_spent_tab',
            title: 'What you spent',
            numberPrefix: '3',
            content:
                'Spent shows what your bills and top-ups came to this month, this quarter or this year, and Previous goes back further. You see the total, each bill from the most to the least, and how it compares with the period before. With split on, it shows who paid what.',
          ),
        ],
      ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => const [
    FAQModel(
      id: 'faq_planning_partner_edit',
      question: 'Can my partner change a plan I made?',
      answer:
          'Yes. Planning is shared, so either of you can add, edit or delete anything in it.',
      category: 'Planning',
      order: 1,
    ),
    FAQModel(
      id: 'faq_planning_offline',
      question: 'What if I edit while offline?',
      answer:
          'Your changes are kept and sent when you\'re back online. A plan shows when a change is still waiting, with a way to retry.',
      category: 'Planning',
      order: 2,
    ),
  ];
}
