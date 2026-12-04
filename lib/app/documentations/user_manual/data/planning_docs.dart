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
              'Give an expense a due date and it shows on the Calendar that day, marked as a bill. "Start the next one" carries your bills into a new plan, unpaid, with past due dates moved to the next month.',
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
              'On the morning a to-do is due, its owner gets one reminder; with no owner, each of you does. In Home & bills it comes the day before. Several on one day arrive as one, and an overdue to-do is never reminded again.',
        ),
        ManualContent(
          id: 'planning_goal_nudges',
          title: 'Goal nudges',
          numberPrefix: '3',
          content:
              'Turn on Goal nudges in Settings → Notifications to hear, at most once a week, about a goal that\'s behind its pace.',
        ),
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
              'Planning adds categories when it fits what you shared in About us: your relationship, how you live, and whether there are children in your life together. Engaged couples get Wedding, expecting couples get Baby, long-distance couples get Next visit, and couples with children get Family. Home & bills, Groceries and Diet are added unless you\'ve said you live apart, and journals that have them keep them. A category isn\'t added if your journal already has one like it.',
        ),
        ManualContent(
          id: 'planning_starters_todos',
          title: 'To-dos',
          numberPrefix: '2',
          content:
              'Your journal gets a To-dos category. Its template, This week, starts with three to five to-dos picked for where you are, like a wedding budget, the next visit, or the kids\' check-ups. Anything open in a To-dos plan shows in the To-dos list at the top of Planning, even without an owner or a date.',
        ),
        ManualContent(
          id: 'planning_starters_changes',
          title: 'When your answers change',
          numberPrefix: '3',
          content:
              'A category that newly fits appears the next time you open Planning. Nothing is ever removed, hidden or moved for you. If life changes, Wedding, Baby, Family and Next visit can be deleted, and they won\'t come back. A template nobody has edited updates to fit; one you\'ve edited stays as you left it.',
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
