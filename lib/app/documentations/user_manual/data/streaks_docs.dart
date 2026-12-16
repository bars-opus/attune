// lib/app/documentations/user_manual/data/streaks_docs.dart
//
// Streaks: press-and-hold camera clips that are seen once (or up to three
// times) and then gone. Listed only while streak capture is on
// (DocumentationRegistry).

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class StreaksDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_streaksTitle;

  @override
  String get id => 'streaks';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_streaksSubtitle;

  @override
  IconData get icon => Icons.photo_camera_outlined;

  @override
  int get order => 6;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'streak_send',
      title: AppLocalizations.of(context)!.manual_streakSendTitle,
      subtitle: AppLocalizations.of(context)!.manual_streakSendSubtitle,
      icon: Icons.photo_camera_outlined,
      category: 'In the moment',
      order: 1,
      contents: [
        ManualContent(
          id: 'streak_where',
          title: AppLocalizations.of(context)!.manual_streakWhereTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_streakWhereContent,
        ),
        ManualContent(
          id: 'streak_review',
          title: AppLocalizations.of(context)!.manual_streakReviewTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_streakReviewContent,
        ),
        ManualContent(
          id: 'streak_not_sent',
          title: AppLocalizations.of(context)!.manual_streakNotSentTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_streakNotSentContent,
        ),
      ],
    ),
    ManualSection(
      id: 'streak_view',
      title: AppLocalizations.of(context)!.manual_streakViewTitle,
      subtitle: AppLocalizations.of(context)!.manual_streakViewSubtitle,
      icon: Icons.visibility_outlined,
      category: 'In the moment',
      order: 2,
      contents: [
        ManualContent(
          id: 'streak_once',
          title: AppLocalizations.of(context)!.manual_streakOnceTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_streakOnceContent,
        ),
        ManualContent(
          id: 'streak_replays',
          title: AppLocalizations.of(context)!.manual_streakReplaysTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_streakReplaysContent,
        ),
        ManualContent(
          id: 'streak_window',
          title: AppLocalizations.of(context)!.manual_streakWindowTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_streakWindowContent,
        ),
        ManualContent(
          id: 'streak_gone',
          title: AppLocalizations.of(context)!.manual_streakGoneTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_streakGoneContent,
        ),
        ManualContent(
          id: 'streak_tip',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_streakTipContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
    FAQModel(
      id: 'faq_streak_expired',
      question: AppLocalizations.of(context)!.manual_faqStreakExpiredQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqStreakExpiredAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryInTheMoment,
      order: 1,
    ),
    FAQModel(
      id: 'faq_streak_rewatch',
      question: AppLocalizations.of(context)!.manual_faqStreakRewatchQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqStreakRewatchAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryInTheMoment,
      order: 2,
    ),
  ];
}
