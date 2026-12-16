// lib/app/documentations/user_manual/data/pool_docs.dart
//
// Documents Pool (8-ball) as built. Sourced from the game's strings
// (lib/features/games/pool/domain/pool_strings.dart: How to play, the rules
// sheet, the foul sentences, the settings and the step controls) and the
// referee's migrations (supabase/migrations/2027011310090*_pool_*.sql). The
// How to play lines and the foul sentences are compared with PoolStrings,
// and the 14 days, the 200 shots and the 48 hours with the migrations, by
// test/app/documentations/pool_docs_test.dart.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class PoolDocs implements DocumentationModule {
  @override
  int get order => 22;

  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_poolTitle;

  @override
  String get id => 'pool';

  @override
  String getSubtitle(BuildContext context) => AppLocalizations.of(context)!.manual_poolSubtitle;

  @override
  IconData get icon => Icons.circle_outlined;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'pool_playing',
      title: AppLocalizations.of(context)!.manual_poolPlayingTitle,
      subtitle: AppLocalizations.of(context)!.manual_poolPlayingSubtitle,
      icon: Icons.circle_outlined,
      category: 'Pool',
      order: 1,
      contents: [
        ManualContent(
          id: 'pool_turns',
          title: AppLocalizations.of(context)!.manual_poolTurnsTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_poolTurnsContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_breaker',
          title: AppLocalizations.of(context)!.manual_poolBreakerTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_poolBreakerContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_no_clock',
          title: AppLocalizations.of(context)!.manual_poolNoClockTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_poolNoClockContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_notifications',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_poolNotificationsContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'pool_shot',
      title: AppLocalizations.of(context)!.manual_poolShotTitle,
      subtitle: AppLocalizations.of(context)!.manual_poolShotSubtitle,
      icon: Icons.ads_click_outlined,
      category: 'Pool',
      order: 2,
      contents: [
        ManualContent(
          id: 'pool_aim',
          title: AppLocalizations.of(context)!.manual_poolAimTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_poolAimContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_pull',
          title: AppLocalizations.of(context)!.manual_poolPullTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_poolPullContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_spin',
          title: AppLocalizations.of(context)!.manual_poolSpinTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_poolSpinContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_in_hand',
          title: AppLocalizations.of(context)!.manual_poolInHandTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_poolInHandContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_how_to_play',
          title: AppLocalizations.of(context)!.manual_poolHowToPlayTitle,
          numberPrefix: '5',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_poolHowToPlayBullet1,
            AppLocalizations.of(context)!.manual_poolHowToPlayBullet2,
            AppLocalizations.of(context)!.manual_poolHowToPlayBullet3,
            AppLocalizations.of(context)!.manual_poolHowToPlayBullet4,
            AppLocalizations.of(context)!.manual_poolHowToPlayBullet5,
          ],
        ),
        ManualContent(
          id: 'pool_settings',
          title: AppLocalizations.of(context)!.manual_poolSettingsTitle,
          numberPrefix: '6',
          content:
              AppLocalizations.of(context)!.manual_poolSettingsContent,
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'pool_rules',
      title: AppLocalizations.of(context)!.manual_poolRulesTitle,
      subtitle: AppLocalizations.of(context)!.manual_poolRulesSubtitle,
      icon: Icons.menu_book_outlined,
      category: 'Pool',
      order: 3,
      contents: [
        ManualContent(
          id: 'pool_break',
          title: AppLocalizations.of(context)!.manual_poolBreakTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_poolBreakContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_groups',
          title: AppLocalizations.of(context)!.manual_poolGroupsTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_poolGroupsContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_good_shot',
          title: AppLocalizations.of(context)!.manual_poolGoodShotTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_poolGoodShotContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_eight',
          title: AppLocalizations.of(context)!.manual_poolEightTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_poolEightContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_rules_sheet',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_poolRulesSheetContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'pool_fouls',
      title: AppLocalizations.of(context)!.manual_poolFoulsTitle,
      subtitle: AppLocalizations.of(context)!.manual_poolFoulsSubtitle,
      icon: Icons.error_outline,
      category: 'Pool',
      order: 4,
      contents: [
        ManualContent(
          id: 'pool_foul_list',
          title: AppLocalizations.of(context)!.manual_poolFoulListTitle,
          numberPrefix: '1',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_poolFoulListBullet1,
            AppLocalizations.of(context)!.manual_poolFoulListBullet2,
            AppLocalizations.of(context)!.manual_poolFoulListBullet3,
            AppLocalizations.of(context)!.manual_poolFoulListBullet4,
            AppLocalizations.of(context)!.manual_poolFoulListBullet5,
            AppLocalizations.of(context)!.manual_poolFoulListBullet6,
            AppLocalizations.of(context)!.manual_poolFoulListBullet7,
          ],
        ),
        ManualContent(
          id: 'pool_foul_after',
          title: AppLocalizations.of(context)!.manual_poolFoulAfterTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_poolFoulAfterContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_foul_why',
          title: AppLocalizations.of(context)!.manual_poolFoulWhyTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_poolFoulWhyContent,
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'pool_ending',
      title: AppLocalizations.of(context)!.manual_poolEndingTitle,
      subtitle: AppLocalizations.of(context)!.manual_poolEndingSubtitle,
      icon: Icons.flag_outlined,
      category: 'Pool',
      order: 5,
      contents: [
        ManualContent(
          id: 'pool_win_lose',
          title: AppLocalizations.of(context)!.manual_poolWinLoseTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_poolWinLoseContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_draw',
          title: AppLocalizations.of(context)!.manual_poolDrawTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_poolDrawContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_resign',
          title: AppLocalizations.of(context)!.manual_poolResignTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_poolResignContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_left',
          title: AppLocalizations.of(context)!.manual_poolLeftTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_poolLeftContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_before_begun',
          title: AppLocalizations.of(context)!.manual_poolBeforeBegunTitle,
          numberPrefix: '5',
          content:
              AppLocalizations.of(context)!.manual_poolBeforeBegunContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_pause',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_poolPauseContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'pool_history',
      title: AppLocalizations.of(context)!.manual_poolHistoryTitle,
      subtitle: AppLocalizations.of(context)!.manual_poolHistorySubtitle,
      icon: Icons.history,
      category: 'Pool',
      order: 6,
      contents: [
        ManualContent(
          id: 'pool_replay',
          title: AppLocalizations.of(context)!.manual_poolReplayTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_poolReplayContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_past',
          title: AppLocalizations.of(context)!.manual_poolPastTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_poolPastContent,
          type: ManualContentType.text,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_pool_take_back',
        question: AppLocalizations.of(context)!.manual_faqPoolTakeBackQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqPoolTakeBackAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryPool,
        order: 1,
      ),
      FAQModel(
        id: 'faq_pool_not_sent',
        question: AppLocalizations.of(context)!.manual_faqPoolNotSentQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqPoolNotSentAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryPool,
        order: 2,
      ),
      FAQModel(
        id: 'faq_pool_call',
        question: AppLocalizations.of(context)!.manual_faqPoolCallQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqPoolCallAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryPool,
        order: 3,
      ),
    ];
  }
}
