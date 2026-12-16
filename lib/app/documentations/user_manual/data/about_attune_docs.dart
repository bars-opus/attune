// lib/app/documentations/user_manual/data/about_attune_docs.dart
//
// Documents what Attune is and why it exists, distilled for users from
// lib/architecture/attune/ATTUNE_THESIS.md (Sections 1, 2, and 3.7) and the
// one-line soul statement quoted throughout the governing specs. Deliberately
// excludes everything in the thesis that is founder/investor-facing —
// business strategy, competitive moats, unit economics, and risk tripwires
// have no place in a user-facing doc and are omitted entirely, not softened.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class AboutAttuneDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_aboutAttuneTitle;

  @override
  String get id => 'aboutAttune';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_aboutAttuneSubtitle;

  @override
  IconData get icon => Icons.lightbulb_outline;

  @override
  int get order => 1;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'about_the_bet',
      title: AppLocalizations.of(context)!.manual_aboutTheBetTitle,
      subtitle: AppLocalizations.of(context)!.manual_aboutTheBetSubtitle,
      icon: Icons.lightbulb_outline,
      category: 'About Attune',
      order: 1,
      contents: [
        ManualContent(
          id: 'about_pattern_blindness',
          title: AppLocalizations.of(context)!.manual_aboutPatternBlindnessTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_aboutPatternBlindnessContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'about_the_bet_itself',
          title: AppLocalizations.of(context)!.manual_aboutTheBetItselfTitle,
          content:
              AppLocalizations.of(context)!.manual_aboutTheBetItselfContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'about_beyond_couples',
      title: AppLocalizations.of(context)!.manual_aboutBeyondCouplesTitle,
      subtitle: AppLocalizations.of(context)!.manual_aboutBeyondCouplesSubtitle,
      icon: Icons.all_inclusive,
      category: 'About Attune',
      order: 2,
      contents: [
        ManualContent(
          id: 'about_lifecycle',
          title: AppLocalizations.of(context)!.manual_aboutLifecycleTitle,
          content:
              AppLocalizations.of(context)!.manual_aboutLifecycleContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'about_help_scarce',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_aboutHelpScarceContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'about_never_do',
      title: AppLocalizations.of(context)!.manual_aboutNeverDoTitle,
      subtitle: AppLocalizations.of(context)!.manual_aboutNeverDoSubtitle,
      icon: Icons.gpp_good_outlined,
      category: 'About Attune',
      order: 3,
      contents: [
        ManualContent(
          id: 'about_never_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_aboutNeverListBullet1,
            AppLocalizations.of(context)!.manual_aboutNeverListBullet2,
            AppLocalizations.of(context)!.manual_aboutNeverListBullet3,
            AppLocalizations.of(context)!.manual_aboutNeverListBullet4,
            AppLocalizations.of(context)!.manual_aboutNeverListBullet5,
            AppLocalizations.of(context)!.manual_aboutNeverListBullet6,
          ],
        ),
        ManualContent(
          id: 'about_architecture_not_marketing',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_aboutArchitectureNotMarketingContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'about_soul',
      title: AppLocalizations.of(context)!.manual_aboutSoulTitle,
      subtitle: '',
      icon: Icons.favorite_border,
      category: 'About Attune',
      order: 4,
      contents: [
        ManualContent(
          id: 'about_soul_line',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_aboutSoulLineContent,
          type: ManualContentType.important,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_about_therapy',
        question: AppLocalizations.of(context)!.manual_faqAboutTherapyQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqAboutTherapyAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryAboutAttune,
        order: 1,
      ),
      FAQModel(
        id: 'faq_about_data_sold',
        question: AppLocalizations.of(context)!.manual_faqAboutDataSoldQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqAboutDataSoldAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryAboutAttune,
        order: 2,
      ),
      FAQModel(
        id: 'faq_about_gamification',
        question: AppLocalizations.of(context)!.manual_faqAboutGamificationQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqAboutGamificationAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryAboutAttune,
        order: 3,
      ),
      FAQModel(
        id: 'faq_about_tell_decide',
        question: AppLocalizations.of(context)!.manual_faqAboutTellDecideQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqAboutTellDecideAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryAboutAttune,
        order: 4,
      ),
      FAQModel(
        id: 'faq_about_delete_account',
        question: AppLocalizations.of(context)!.manual_faqAboutDeleteAccountQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqAboutDeleteAccountAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryAboutAttune,
        order: 5,
      ),
      FAQModel(
        id: 'faq_about_download_data',
        question: AppLocalizations.of(context)!.manual_faqAboutDownloadDataQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqAboutDownloadDataAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryAboutAttune,
        order: 6,
      ),
    ];
  }
}
