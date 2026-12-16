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
import 'package:attune/i10n/generated/app_localizations.dart';

class PlanningDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_planningTitle;

  @override
  String get id => 'planning';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_planningSubtitle;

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
      title: AppLocalizations.of(context)!.manual_planningWhatTitle,
      subtitle: AppLocalizations.of(context)!.manual_planningWhatSubtitle,
      icon: Icons.event_note_outlined,
      category: 'Planning',
      order: 1,
      contents: [
        ManualContent(
          id: 'planning_shared',
          title: AppLocalizations.of(context)!.manual_planningSharedTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_planningSharedContent,
        ),
        ManualContent(
          id: 'planning_tabs',
          title: AppLocalizations.of(context)!.manual_planningTabsTitle,
          numberPrefix: '2',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_planningTabsBullet1,
            AppLocalizations.of(context)!.manual_planningTabsBullet2,
            AppLocalizations.of(context)!.manual_planningTabsBullet3,
          ],
        ),
      ],
    ),
    ManualSection(
      id: 'planning_plans',
      title: AppLocalizations.of(context)!.manual_planningPlansTitle,
      subtitle: AppLocalizations.of(context)!.manual_planningPlansSubtitle,
      icon: Icons.folder_open_outlined,
      category: 'Planning',
      order: 2,
      contents: [
        ManualContent(
          id: 'planning_categories',
          title: AppLocalizations.of(context)!.manual_planningCategoriesTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_planningCategoriesContent,
        ),
        ManualContent(
          id: 'planning_entries',
          title: AppLocalizations.of(context)!.manual_planningEntriesTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_planningEntriesContent,
        ),
        ManualContent(
          id: 'planning_new_dot',
          title: AppLocalizations.of(context)!.manual_planningNewDotTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_planningNewDotContent,
        ),
        ManualContent(
          id: 'planning_put_away',
          title: AppLocalizations.of(context)!.manual_planningPutAwayTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_planningPutAwayContent,
        ),
        ManualContent(
          id: 'planning_template',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_planningTemplateContent,
          type: ManualContentType.tip,
        ),
        ManualContent(
          id: 'planning_template_question',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_planningTemplateQuestionContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'planning_blocks',
      title: AppLocalizations.of(context)!.manual_planningBlocksTitle,
      subtitle: AppLocalizations.of(context)!.manual_planningBlocksSubtitle,
      icon: Icons.view_agenda_outlined,
      category: 'Planning',
      order: 3,
      contents: [
        ManualContent(
          id: 'planning_blocks_list',
          title: AppLocalizations.of(context)!.manual_planningBlocksListTitle,
          numberPrefix: '1',
          content: AppLocalizations.of(context)!.manual_planningBlocksListContent,
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_planningBlocksListBullet1,
            AppLocalizations.of(context)!.manual_planningBlocksListBullet2,
            AppLocalizations.of(context)!.manual_planningBlocksListBullet3,
          ],
        ),
        ManualContent(
          id: 'planning_todos',
          title: AppLocalizations.of(context)!.manual_planningTodosTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_planningTodosContent,
        ),
        ManualContent(
          id: 'planning_polls',
          title: AppLocalizations.of(context)!.manual_planningPollsTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_planningPollsContent,
        ),
        ManualContent(
          id: 'planning_links',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_planningLinksContent,
          type: ManualContentType.tip,
        ),
        ManualContent(
          id: 'planning_money',
          title: AppLocalizations.of(context)!.manual_planningMoneyTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_planningMoneyContent,
        ),
        ManualContent(
          id: 'planning_budget',
          title: AppLocalizations.of(context)!.manual_planningBudgetTitle,
          numberPrefix: '5',
          content:
              AppLocalizations.of(context)!.manual_planningBudgetContent,
        ),
        ManualContent(
          id: 'planning_bills',
          title: AppLocalizations.of(context)!.manual_planningBillsTitle,
          numberPrefix: '6',
          content:
              _moneyR6(context)
                  ? AppLocalizations.of(context)!.manual_planningBillsContentOn
                  : AppLocalizations.of(context)!.manual_planningBillsContentOff,
        ),
        ManualContent(
          id: 'planning_table_total',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_planningTableTotalContent,
          type: ManualContentType.tip,
        ),
        if (_dictation(context)) ...[
          ManualContent(
            id: 'planning_dictation',
            title: AppLocalizations.of(context)!.manual_planningDictationTitle,
            numberPrefix: '7',
            content:
                AppLocalizations.of(context)!.manual_planningDictationContent,
            type: ManualContentType.text,
          ),
          ManualContent(
            id: 'planning_dictation_privacy',
            title: '',
            type: ManualContentType.tip,
            content:
                AppLocalizations.of(context)!.manual_planningDictationPrivacyContent,
          ),
        ],
      ],
    ),
    // Planning to-dos plan 2026-12-03, Task 12. No flag: To-dos ships
    // without a client flag (the server's planning_reminders flag only
    // stops the pushes).
    ManualSection(
      id: 'planning_todos_reminders',
      title: AppLocalizations.of(context)!.manual_planningTodosRemindersTitle,
      subtitle: AppLocalizations.of(context)!.manual_planningTodosRemindersSubtitle,
      icon: Icons.checklist_rounded,
      category: 'Planning',
      order: 4,
      contents: [
        ManualContent(
          id: 'planning_todos_view',
          title: AppLocalizations.of(context)!.manual_planningTodosViewTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_planningTodosViewContent,
        ),
        ManualContent(
          id: 'planning_todo_reminders',
          title: AppLocalizations.of(context)!.manual_planningTodoRemindersTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_planningTodoRemindersContent,
        ),
        ManualContent(
          id: 'planning_goal_nudges',
          title: AppLocalizations.of(context)!.manual_planningGoalNudgesTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_planningGoalNudgesContent,
        ),
        if (_todosR4(context)) ...[
          ManualContent(
            id: 'planning_todos_turns',
            title: AppLocalizations.of(context)!.manual_planningTodosTurnsTitle,
            numberPrefix: '4',
            content:
                AppLocalizations.of(context)!.manual_planningTodosTurnsContent,
          ),
          ManualContent(
            id: 'planning_todos_today_upcoming',
            title: AppLocalizations.of(context)!.manual_planningTodosTodayUpcomingTitle,
            numberPrefix: '5',
            content:
                AppLocalizations.of(context)!.manual_planningTodosTodayUpcomingContent,
          ),
        ],
        ManualContent(
          id: 'planning_reminders_quiet',
          title: '',
          type: ManualContentType.tip,
          content:
              AppLocalizations.of(context)!.manual_planningRemindersQuietContent,
        ),
      ],
    ),
    // Personalised starters plan 2026-12-03: the starter categories fit
    // About us. Copy shares About us's cultural review before production.
    ManualSection(
      id: 'planning_starters',
      title: AppLocalizations.of(context)!.manual_planningStartersTitle,
      subtitle: AppLocalizations.of(context)!.manual_planningStartersSubtitle,
      icon: Icons.auto_awesome_outlined,
      category: 'Planning',
      order: 5,
      contents: [
        ManualContent(
          id: 'planning_starters_fit',
          title: AppLocalizations.of(context)!.manual_planningStartersFitTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_planningStartersFitContent,
        ),
        ManualContent(
          id: 'planning_starters_todos',
          title: AppLocalizations.of(context)!.manual_planningStartersTodosTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_planningStartersTodosContent,
        ),
        ManualContent(
          id: 'planning_starters_events',
          title: AppLocalizations.of(context)!.manual_planningStartersEventsTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_planningStartersEventsContent,
        ),
        ManualContent(
          id: 'planning_starters_changes',
          title: AppLocalizations.of(context)!.manual_planningStartersChangesTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_planningStartersChangesContent,
        ),
        ManualContent(
          id: 'planning_starters_ideas',
          title: '',
          type: ManualContentType.tip,
          content:
              AppLocalizations.of(context)!.manual_planningStartersIdeasContent,
        ),
      ],
    ),
    if (_workspace(context))
      ManualSection(
        id: 'planning_item_details',
        title: AppLocalizations.of(context)!.manual_planningItemDetailsTitle,
        subtitle: AppLocalizations.of(context)!.manual_planningItemDetailsSubtitle,
        icon: Icons.tune_rounded,
        category: 'Planning',
        order: 6,
        contents: [
          ManualContent(
            id: 'planning_details_edit',
            title: AppLocalizations.of(context)!.manual_planningDetailsEditTitle,
            numberPrefix: '1',
            content:
                AppLocalizations.of(context)!.manual_planningDetailsEditContent,
          ),
          ManualContent(
            id: 'planning_details_seen',
            title: AppLocalizations.of(context)!.manual_planningDetailsSeenTitle,
            numberPrefix: '2',
            content:
                AppLocalizations.of(context)!.manual_planningDetailsSeenContent,
          ),
          ManualContent(
            id: 'planning_ask',
            title: AppLocalizations.of(context)!.manual_planningAskTitle,
            numberPrefix: '3',
            content:
                AppLocalizations.of(context)!.manual_planningAskContent,
          ),
          ManualContent(
            id: 'planning_hearts',
            title: AppLocalizations.of(context)!.manual_planningHeartsTitle,
            numberPrefix: '4',
            content:
                AppLocalizations.of(context)!.manual_planningHeartsContent,
          ),
          ManualContent(
            id: 'planning_item_reminders',
            title: AppLocalizations.of(context)!.manual_planningItemRemindersTitle,
            numberPrefix: '5',
            content:
                AppLocalizations.of(context)!.manual_planningItemRemindersContent,
          ),
          if (_activity(context))
            ManualContent(
              id: 'planning_activity_switch',
              title: AppLocalizations.of(context)!.manual_planningActivitySwitchTitle,
              numberPrefix: '6',
              content:
                  AppLocalizations.of(context)!.manual_planningActivitySwitchContent,
            ),
          ManualContent(
            id: 'planning_reorder',
            title: AppLocalizations.of(context)!.manual_planningReorderTitle,
            numberPrefix: '7',
            content:
                AppLocalizations.of(context)!.manual_planningReorderContent,
          ),
          ManualContent(
            id: 'planning_offline_conflict',
            title: AppLocalizations.of(context)!.manual_planningOfflineConflictTitle,
            numberPrefix: '8',
            content:
                AppLocalizations.of(context)!.manual_planningOfflineConflictContent,
          ),
        ],
      ),
    if (_wishlist(context))
      ManualSection(
        id: 'planning_wishlist',
        title: AppLocalizations.of(context)!.manual_planningWishlistTitle,
        subtitle: AppLocalizations.of(context)!.manual_planningWishlistSubtitle,
        icon: Icons.card_giftcard_rounded,
        category: 'Planning',
        order: 7,
        contents: [
          ManualContent(
            id: 'planning_wish_add',
            title: AppLocalizations.of(context)!.manual_planningWishAddTitle,
            numberPrefix: '1',
            content:
                AppLocalizations.of(context)!.manual_planningWishAddContent,
          ),
          ManualContent(
            id: 'planning_wish_secret',
            title: AppLocalizations.of(context)!.manual_planningWishSecretTitle,
            numberPrefix: '2',
            content:
                AppLocalizations.of(context)!.manual_planningWishSecretContent,
          ),
          ManualContent(
            id: 'planning_wish_ideas',
            title: AppLocalizations.of(context)!.manual_planningWishIdeasTitle,
            numberPrefix: '3',
            content:
                AppLocalizations.of(context)!.manual_planningWishIdeasContent,
          ),
          ManualContent(
            id: 'planning_wish_got',
            title: AppLocalizations.of(context)!.manual_planningWishGotTitle,
            numberPrefix: '4',
            content:
                AppLocalizations.of(context)!.manual_planningWishGotContent,
          ),
        ],
      ),
    if (_groceries(context))
      ManualSection(
        id: 'planning_groceries',
        title: AppLocalizations.of(context)!.manual_planningGroceriesTitle,
        subtitle: AppLocalizations.of(context)!.manual_planningGroceriesSubtitle,
        icon: Icons.shopping_cart_outlined,
        category: 'Planning',
        order: 8,
        contents: [
          ManualContent(
            id: 'planning_groceries_prices',
            title: AppLocalizations.of(context)!.manual_planningGroceriesPricesTitle,
            numberPrefix: '1',
            content:
                AppLocalizations.of(context)!.manual_planningGroceriesPricesContent,
          ),
          ManualContent(
            id: 'planning_groceries_aisles',
            title: AppLocalizations.of(context)!.manual_planningGroceriesAislesTitle,
            numberPrefix: '2',
            content:
                AppLocalizations.of(context)!.manual_planningGroceriesAislesContent,
          ),
          ManualContent(
            id: 'planning_groceries_again',
            title: AppLocalizations.of(context)!.manual_planningGroceriesAgainTitle,
            numberPrefix: '3',
            content:
                AppLocalizations.of(context)!.manual_planningGroceriesAgainContent,
          ),
          ManualContent(
            id: 'planning_groceries_shop',
            title: AppLocalizations.of(context)!.manual_planningGroceriesShopTitle,
            numberPrefix: '4',
            content:
                AppLocalizations.of(context)!.manual_planningGroceriesShopContent,
          ),
          ManualContent(
            id: 'planning_groceries_done',
            title: AppLocalizations.of(context)!.manual_planningGroceriesDoneTitle,
            numberPrefix: '5',
            content:
                AppLocalizations.of(context)!.manual_planningGroceriesDoneContent,
          ),
        ],
      ),
    if (_goalsR5(context))
      ManualSection(
        id: 'planning_goals',
        title: AppLocalizations.of(context)!.manual_planningGoalsTitle,
        subtitle: AppLocalizations.of(context)!.manual_planningGoalsSubtitle,
        icon: Icons.flag_outlined,
        category: 'Planning',
        order: 9,
        contents: [
          ManualContent(
            id: 'planning_goals_kinds',
            title: AppLocalizations.of(context)!.manual_planningGoalsKindsTitle,
            numberPrefix: '1',
            content:
                AppLocalizations.of(context)!.manual_planningGoalsKindsContent,
          ),
          ManualContent(
            id: 'planning_goals_habits',
            title: AppLocalizations.of(context)!.manual_planningGoalsHabitsTitle,
            numberPrefix: '2',
            content:
                AppLocalizations.of(context)!.manual_planningGoalsHabitsContent,
          ),
          ManualContent(
            id: 'planning_goals_who_when',
            title: AppLocalizations.of(context)!.manual_planningGoalsWhoWhenTitle,
            numberPrefix: '3',
            content:
                AppLocalizations.of(context)!.manual_planningGoalsWhoWhenContent,
          ),
          ManualContent(
            id: 'planning_goals_chart',
            title: AppLocalizations.of(context)!.manual_planningGoalsChartTitle,
            numberPrefix: '4',
            content:
                AppLocalizations.of(context)!.manual_planningGoalsChartContent,
          ),
          ManualContent(
            id: 'planning_goals_checkin',
            title: AppLocalizations.of(context)!.manual_planningGoalsCheckinTitle,
            numberPrefix: '5',
            content:
                AppLocalizations.of(context)!.manual_planningGoalsCheckinContent,
          ),
          ManualContent(
            id: 'planning_goals_reached',
            title: AppLocalizations.of(context)!.manual_planningGoalsReachedTitle,
            numberPrefix: '6',
            content:
                AppLocalizations.of(context)!.manual_planningGoalsReachedContent,
          ),
        ],
      ),
    if (_moneyR6(context))
      ManualSection(
        id: 'planning_money_big_days',
        title: AppLocalizations.of(context)!.manual_planningMoneyBigDaysTitle,
        subtitle: AppLocalizations.of(context)!.manual_planningMoneyBigDaysSubtitle,
        icon: Icons.celebration_outlined,
        category: 'Planning',
        order: 10,
        contents: [
          ManualContent(
            id: 'planning_bills_repeat',
            title: AppLocalizations.of(context)!.manual_planningBillsRepeatTitle,
            numberPrefix: '1',
            content:
                AppLocalizations.of(context)!.manual_planningBillsRepeatContent,
          ),
          ManualContent(
            id: 'planning_split_percent',
            title: AppLocalizations.of(context)!.manual_planningSplitPercentTitle,
            numberPrefix: '2',
            content:
                AppLocalizations.of(context)!.manual_planningSplitPercentContent,
          ),
          ManualContent(
            id: 'planning_guest_list',
            title: AppLocalizations.of(context)!.manual_planningGuestListTitle,
            numberPrefix: '3',
            content:
                AppLocalizations.of(context)!.manual_planningGuestListContent,
          ),
          ManualContent(
            id: 'planning_private_hearts',
            title: AppLocalizations.of(context)!.manual_planningPrivateHeartsTitle,
            numberPrefix: '4',
            content:
                AppLocalizations.of(context)!.manual_planningPrivateHeartsContent,
          ),
        ],
      ),
    if (_restR7(context))
      ManualSection(
        id: 'planning_rest',
        title: AppLocalizations.of(context)!.manual_planningRestTitle,
        subtitle: AppLocalizations.of(context)!.manual_planningRestSubtitle,
        icon: Icons.favorite_border_rounded,
        category: 'Planning',
        order: 11,
        contents: [
          ManualContent(
            id: 'planning_date_ideas',
            title: AppLocalizations.of(context)!.manual_planningDateIdeasTitle,
            numberPrefix: '1',
            content: '',
            type: ManualContentType.bulletList,
            bulletPoints: [
              AppLocalizations.of(context)!.manual_planningDateIdeasBullet1,
              AppLocalizations.of(context)!.manual_planningDateIdeasBullet2,
              AppLocalizations.of(context)!.manual_planningDateIdeasBullet3,
              AppLocalizations.of(context)!.manual_planningDateIdeasBullet4,
              AppLocalizations.of(context)!.manual_planningDateIdeasBullet5,
              AppLocalizations.of(context)!.manual_planningDateIdeasBullet6,
              AppLocalizations.of(context)!.manual_planningDateIdeasBullet7,
              AppLocalizations.of(context)!.manual_planningDateIdeasBullet8,
              AppLocalizations.of(context)!.manual_planningDateIdeasBullet9,
              AppLocalizations.of(context)!.manual_planningDateIdeasBullet10,
              AppLocalizations.of(context)!.manual_planningDateIdeasBullet11,
              AppLocalizations.of(context)!.manual_planningDateIdeasBullet12,
              AppLocalizations.of(context)!.manual_planningDateIdeasBullet13,
            ],
          ),
          ManualContent(
            id: 'planning_trip_days',
            title: AppLocalizations.of(context)!.manual_planningTripDaysTitle,
            numberPrefix: '2',
            content:
                AppLocalizations.of(context)!.manual_planningTripDaysContent,
          ),
          ManualContent(
            id: 'planning_pick_your_dates',
            title: AppLocalizations.of(context)!.manual_planningPickYourDatesTitle,
            numberPrefix: '3',
            content:
                AppLocalizations.of(context)!.manual_planningPickYourDatesContent,
          ),
        ],
      ),
    if (_billsV2(context))
      ManualSection(
        id: 'planning_bills_spent',
        title: AppLocalizations.of(context)!.manual_planningBillsSpentTitle,
        subtitle: AppLocalizations.of(context)!.manual_planningBillsSpentSubtitle,
        icon: Icons.receipt_long_outlined,
        category: 'Planning',
        order: 12,
        contents: [
          ManualContent(
            id: 'planning_bills_due',
            title: AppLocalizations.of(context)!.manual_planningBillsDueTitle,
            numberPrefix: '1',
            content:
                AppLocalizations.of(context)!.manual_planningBillsDueContent,
          ),
          ManualContent(
            id: 'planning_bills_kinds',
            title: AppLocalizations.of(context)!.manual_planningBillsKindsTitle,
            numberPrefix: '2',
            content: '',
            type: ManualContentType.bulletList,
            bulletPoints: [
              AppLocalizations.of(context)!.manual_planningBillsKindsBullet1,
              AppLocalizations.of(context)!.manual_planningBillsKindsBullet2,
              AppLocalizations.of(context)!.manual_planningBillsKindsBullet3,
            ],
          ),
          ManualContent(
            id: 'planning_bills_spent_tab',
            title: AppLocalizations.of(context)!.manual_planningBillsSpentTabTitle,
            numberPrefix: '3',
            content:
                AppLocalizations.of(context)!.manual_planningBillsSpentTabContent,
          ),
        ],
      ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
    FAQModel(
      id: 'faq_planning_partner_edit',
      question: AppLocalizations.of(context)!.manual_faqPlanningPartnerEditQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqPlanningPartnerEditAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryPlanning,
      order: 1,
    ),
    FAQModel(
      id: 'faq_planning_offline',
      question: AppLocalizations.of(context)!.manual_faqPlanningOfflineQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqPlanningOfflineAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryPlanning,
      order: 2,
    ),
  ];
}
