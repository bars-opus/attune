// lib/app/documentations/user_manual/data/about_us_docs.dart
//
// "About us" (Spec 1 §3.8, W5). Listed only while flow_signin_v2,
// flow_paths_v2, flow_couples_v2 and couple_profile are on
// (DocumentationRegistry).

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class AboutUsDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_aboutUsTitle;

  @override
  String get id => 'aboutUs';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_aboutUsSubtitle;

  @override
  IconData get icon => Icons.favorite_border_rounded;

  @override
  int get order => 3;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'about_us_what',
      title: AppLocalizations.of(context)!.manual_aboutUsWhatTitle,
      subtitle: AppLocalizations.of(context)!.manual_aboutUsWhatSubtitle,
      icon: Icons.favorite_border_rounded,
      category: 'About us',
      order: 1,
      contents: [
        ManualContent(
          id: 'about_us_questions',
          title: AppLocalizations.of(context)!.manual_aboutUsQuestionsTitle,
          numberPrefix: '1',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_aboutUsQuestionsBullet1,
            AppLocalizations.of(context)!.manual_aboutUsQuestionsBullet2,
            AppLocalizations.of(context)!.manual_aboutUsQuestionsBullet3,
            AppLocalizations.of(context)!.manual_aboutUsQuestionsBullet4,
            AppLocalizations.of(context)!.manual_aboutUsQuestionsBullet5,
          ],
        ),
        ManualContent(
          id: 'about_us_never_scored',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_aboutUsNeverScoredContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'about_us_where',
      title: AppLocalizations.of(context)!.manual_aboutUsWhereTitle,
      subtitle: AppLocalizations.of(context)!.manual_aboutUsWhereSubtitle,
      icon: Icons.place_outlined,
      category: 'About us',
      order: 2,
      contents: [
        ManualContent(
          id: 'about_us_before',
          title: AppLocalizations.of(context)!.manual_aboutUsBeforeTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_aboutUsBeforeContent,
        ),
        ManualContent(
          id: 'about_us_after',
          title: AppLocalizations.of(context)!.manual_aboutUsAfterTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_aboutUsAfterContent,
        ),
        ManualContent(
          id: 'about_us_anniversary',
          title: AppLocalizations.of(context)!.manual_aboutUsAnniversaryTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_aboutUsAnniversaryContent,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
    FAQModel(
      id: 'faq_about_us_told',
      question: AppLocalizations.of(context)!.manual_faqAboutUsToldQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqAboutUsToldAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryAboutUs,
      order: 1,
    ),
  ];
}
