// lib/app/documentations/user_manual/data/share_a_win_docs.dart
//
// "Share a win" (Spec 7, research 06 B2). Listed only while share_a_win is
// on (DocumentationRegistry).

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class ShareAWinDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_shareAWinTitle;

  @override
  String get id => 'shareAWin';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_shareAWinSubtitle;

  @override
  IconData get icon => Icons.emoji_events_outlined;

  @override
  int get order => 5;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'win_how',
      title: AppLocalizations.of(context)!.manual_winHowTitle,
      subtitle: AppLocalizations.of(context)!.manual_winHowSubtitle,
      icon: Icons.emoji_events_outlined,
      category: 'Good things',
      order: 1,
      contents: [
        ManualContent(
          id: 'win_where',
          title: AppLocalizations.of(context)!.manual_winWhereTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_winWhereContent,
        ),
        ManualContent(
          id: 'win_partner',
          title: AppLocalizations.of(context)!.manual_winPartnerTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_winPartnerContent,
        ),
        ManualContent(
          id: 'win_moment',
          title: AppLocalizations.of(context)!.manual_winMomentTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_winMomentContent,
        ),
        ManualContent(
          id: 'win_tip',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_winTipContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
    FAQModel(
      id: 'faq_win_quiet',
      question: AppLocalizations.of(context)!.manual_faqWinQuietQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqWinQuietAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryGoodThings,
      order: 1,
    ),
  ];
}
