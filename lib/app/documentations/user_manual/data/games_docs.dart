// lib/app/documentations/user_manual/data/games_docs.dart
//
// Documents Games as built: the seven games, the hub, a page for each game,
// the settings, leaving and the notifications. Sourced from the games
// platform plans (phases 2 to 5) and the games' own strings. The individual
// games (This or That, Truth or Dare, 36 Questions, Word Hunt, Snakes and
// Ladders) have their own docs elsewhere in this registry with the full
// play-by-play.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class GamesDocs implements DocumentationModule {
  @override
  int get order => 13;

  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_gamesTitle;

  @override
  String get id => 'games';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_gamesSubtitle;

  @override
  IconData get icon => Icons.sports_esports_outlined;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'games_overview',
      title: AppLocalizations.of(context)!.manual_gamesOverviewTitle,
      subtitle: AppLocalizations.of(context)!.manual_gamesOverviewSubtitle,
      icon: Icons.sports_esports_outlined,
      category: 'Games',
      order: 1,
      contents: [
        ManualContent(
          id: 'games_purpose',
          title: AppLocalizations.of(context)!.manual_gamesPurposeTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_gamesPurposeContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'games_list',
          title: AppLocalizations.of(context)!.manual_gamesListTitle,
          content: '',
          numberPrefix: '2',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_gamesListBullet1,
            AppLocalizations.of(context)!.manual_gamesListBullet2,
            AppLocalizations.of(context)!.manual_gamesListBullet3,
            AppLocalizations.of(context)!.manual_gamesListBullet4,
            AppLocalizations.of(context)!.manual_gamesListBullet5,
            AppLocalizations.of(context)!.manual_gamesListBullet6,
            AppLocalizations.of(context)!.manual_gamesListBullet7,
          ],
        ),
        ManualContent(
          id: 'games_coming_soon',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_gamesComingSoonContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'games_hub',
      title: AppLocalizations.of(context)!.manual_gamesHubTitle,
      subtitle: AppLocalizations.of(context)!.manual_gamesHubSubtitle,
      icon: Icons.grid_view_outlined,
      category: 'Games',
      order: 2,
      contents: [
        ManualContent(
          id: 'games_open_hub',
          title: AppLocalizations.of(context)!.manual_gamesOpenHubTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_gamesOpenHubContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'games_page',
          title: AppLocalizations.of(context)!.manual_gamesPageTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_gamesPageContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'games_play_invites',
          title: AppLocalizations.of(context)!.manual_gamesPlayInvitesTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_gamesPlayInvitesContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'games_settings',
          title: AppLocalizations.of(context)!.manual_gamesSettingsTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_gamesSettingsContent,
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'games_leaving',
      title: AppLocalizations.of(context)!.manual_gamesLeavingTitle,
      subtitle: AppLocalizations.of(context)!.manual_gamesLeavingSubtitle,
      icon: Icons.logout,
      category: 'Games',
      order: 3,
      contents: [
        ManualContent(
          id: 'games_leave_by_game',
          title: AppLocalizations.of(context)!.manual_gamesLeaveByGameTitle,
          content:
              AppLocalizations.of(context)!.manual_gamesLeaveByGameContent,
          numberPrefix: '1',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_gamesLeaveByGameBullet1,
            AppLocalizations.of(context)!.manual_gamesLeaveByGameBullet2,
            AppLocalizations.of(context)!.manual_gamesLeaveByGameBullet3,
            AppLocalizations.of(context)!.manual_gamesLeaveByGameBullet4,
            AppLocalizations.of(context)!.manual_gamesLeaveByGameBullet5,
            AppLocalizations.of(context)!.manual_gamesLeaveByGameBullet6,
            AppLocalizations.of(context)!.manual_gamesLeaveByGameBullet7,
          ],
        ),
      ],
    ),
    ManualSection(
      id: 'games_pausing',
      title: AppLocalizations.of(context)!.manual_gamesPausingTitle,
      subtitle: AppLocalizations.of(context)!.manual_gamesPausingSubtitle,
      icon: Icons.pause_circle_outline,
      category: 'Games',
      order: 4,
      contents: [
        ManualContent(
          id: 'games_resume',
          title: AppLocalizations.of(context)!.manual_gamesResumeTitle,
          content:
              AppLocalizations.of(context)!.manual_gamesResumeContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'games_history',
          title: AppLocalizations.of(context)!.manual_gamesHistoryTitle,
          content:
              AppLocalizations.of(context)!.manual_gamesHistoryContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'games_notifications',
      title: AppLocalizations.of(context)!.manual_gamesNotificationsTitle,
      subtitle: AppLocalizations.of(context)!.manual_gamesNotificationsSubtitle,
      icon: Icons.notifications_none_outlined,
      category: 'Games',
      order: 5,
      contents: [
        ManualContent(
          id: 'games_push_when',
          title: AppLocalizations.of(context)!.manual_gamesPushWhenTitle,
          content: AppLocalizations.of(context)!.manual_gamesPushWhenContent,
          numberPrefix: '1',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_gamesPushWhenBullet1,
            AppLocalizations.of(context)!.manual_gamesPushWhenBullet2,
            AppLocalizations.of(context)!.manual_gamesPushWhenBullet3,
            AppLocalizations.of(context)!.manual_gamesPushWhenBullet4,
            AppLocalizations.of(context)!.manual_gamesPushWhenBullet5,
          ],
        ),
        ManualContent(
          id: 'games_push_timing',
          title: AppLocalizations.of(context)!.manual_gamesPushTimingTitle,
          content:
              AppLocalizations.of(context)!.manual_gamesPushTimingContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'games_push_private',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_gamesPushPrivateContent,
          type: ManualContentType.important,
        ),
        ManualContent(
          id: 'games_push_tap',
          title: AppLocalizations.of(context)!.manual_gamesPushTapTitle,
          content:
              AppLocalizations.of(context)!.manual_gamesPushTapContent,
          numberPrefix: '3',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'games_push_off',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_gamesPushOffContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_games_score',
        question: AppLocalizations.of(context)!.manual_faqGamesScoreQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqGamesScoreAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryGames,
        order: 1,
      ),
      FAQModel(
        id: 'faq_games_coming_soon',
        question: AppLocalizations.of(context)!.manual_faqGamesComingSoonQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqGamesComingSoonAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryGames,
        order: 2,
      ),
      FAQModel(
        id: 'faq_games_see_partner_first',
        question: AppLocalizations.of(context)!.manual_faqGamesSeePartnerFirstQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqGamesSeePartnerFirstAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryGames,
        order: 3,
      ),
      FAQModel(
        id: 'faq_games_left_mid_game',
        question: AppLocalizations.of(context)!.manual_faqGamesLeftMidGameQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqGamesLeftMidGameAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryGames,
        order: 4,
      ),
      FAQModel(
        id: 'faq_games_push_delay',
        question: AppLocalizations.of(context)!.manual_faqGamesPushDelayQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqGamesPushDelayAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryGames,
        order: 5,
      ),
      FAQModel(
        id: 'faq_games_push_lock_screen',
        question: AppLocalizations.of(context)!.manual_faqGamesPushLockScreenQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqGamesPushLockScreenAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryGames,
        order: 6,
      ),
    ];
  }
}
