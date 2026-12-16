// lib/app/documentations/user_manual/data/truth_or_dare_docs.dart
//
// Documents the Truth or Dare game. Sourced from
// lib/architecture/TRUTH_OR_DARE.md.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class TruthOrDareDocs implements DocumentationModule {
  @override
  int get order => 14;

  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_truthOrDareTitle;

  @override
  String get id => 'truthOrDare';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_truthOrDareSubtitle;

  @override
  IconData get icon => Icons.style_outlined;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'tod_how_it_works',
      title: AppLocalizations.of(context)!.manual_todHowItWorksTitle,
      subtitle: AppLocalizations.of(context)!.manual_todHowItWorksSubtitle,
      icon: Icons.style_outlined,
      category: 'Truth or Dare',
      order: 1,
      contents: [
        ManualContent(
          id: 'tod_intro',
          title: AppLocalizations.of(context)!.manual_todIntroTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_todIntroContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tod_turns',
          title: AppLocalizations.of(context)!.manual_todTurnsTitle,
          content:
              AppLocalizations.of(context)!.manual_todTurnsContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tod_truth',
          title: AppLocalizations.of(context)!.manual_todTruthTitle,
          content:
              AppLocalizations.of(context)!.manual_todTruthContent,
          numberPrefix: '3',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tod_dare',
          title: AppLocalizations.of(context)!.manual_todDareTitle,
          content:
              AppLocalizations.of(context)!.manual_todDareContent,
          numberPrefix: '4',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tod_reading',
          title: AppLocalizations.of(context)!.manual_todReadingTitle,
          content:
              AppLocalizations.of(context)!.manual_todReadingContent,
          numberPrefix: '5',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tod_result',
          title: AppLocalizations.of(context)!.manual_todResultTitle,
          content:
              AppLocalizations.of(context)!.manual_todResultContent,
          numberPrefix: '6',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'tod_landing',
      title: AppLocalizations.of(context)!.manual_todLandingTitle,
      subtitle: AppLocalizations.of(context)!.manual_todLandingSubtitle,
      icon: Icons.tune,
      category: 'Truth or Dare',
      order: 2,
      contents: [
        ManualContent(
          id: 'tod_tones',
          title: AppLocalizations.of(context)!.manual_todTonesTitle,
          content:
              AppLocalizations.of(context)!.manual_todTonesContent,
          numberPrefix: '1',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_todTonesBullet1,
            AppLocalizations.of(context)!.manual_todTonesBullet2,
            AppLocalizations.of(context)!.manual_todTonesBullet3,
            AppLocalizations.of(context)!.manual_todTonesBullet4,
            AppLocalizations.of(context)!.manual_todTonesBullet5,
          ],
        ),
        ManualContent(
          id: 'tod_intimate',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_todIntimateContent,
          type: ManualContentType.important,
        ),
        ManualContent(
          id: 'tod_landing_rows',
          title: AppLocalizations.of(context)!.manual_todLandingRowsTitle,
          content:
              AppLocalizations.of(context)!.manual_todLandingRowsContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'tod_custom',
      title: AppLocalizations.of(context)!.manual_todCustomTitle,
      subtitle: AppLocalizations.of(context)!.manual_todCustomSubtitle,
      icon: Icons.edit_note,
      category: 'Truth or Dare',
      order: 4,
      contents: [
        ManualContent(
          id: 'tod_custom_create',
          title: AppLocalizations.of(context)!.manual_todCustomCreateTitle,
          content:
              AppLocalizations.of(context)!.manual_todCustomCreateContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tod_custom_report',
          title: AppLocalizations.of(context)!.manual_todCustomReportTitle,
          content:
              AppLocalizations.of(context)!.manual_todCustomReportContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'tod_safety_privacy',
      title: AppLocalizations.of(context)!.manual_todSafetyPrivacyTitle,
      subtitle: AppLocalizations.of(context)!.manual_todSafetyPrivacySubtitle,
      icon: Icons.shield_outlined,
      category: 'Truth or Dare',
      order: 5,
      contents: [
        ManualContent(
          id: 'tod_safety_check',
          title: AppLocalizations.of(context)!.manual_todSafetyCheckTitle,
          content:
              AppLocalizations.of(context)!.manual_todSafetyCheckContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tod_history',
          title: AppLocalizations.of(context)!.manual_todHistoryTitle,
          content:
              AppLocalizations.of(context)!.manual_todHistoryContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tod_disclosure',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_todDisclosureContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'tod_leaving',
      title: AppLocalizations.of(context)!.manual_todLeavingTitle,
      subtitle: AppLocalizations.of(context)!.manual_todLeavingSubtitle,
      icon: Icons.logout,
      category: 'Truth or Dare',
      order: 6,
      contents: [
        ManualContent(
          id: 'tod_leave_game',
          title: AppLocalizations.of(context)!.manual_todLeaveGameTitle,
          content:
              AppLocalizations.of(context)!.manual_todLeaveGameContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_tod_choose_type',
        question: AppLocalizations.of(context)!.manual_faqTodChooseTypeQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqTodChooseTypeAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryTruthOrDare,
        order: 1,
      ),
      FAQModel(
        id: 'faq_tod_dare_confirm',
        question: AppLocalizations.of(context)!.manual_faqTodDareConfirmQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqTodDareConfirmAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryTruthOrDare,
        order: 2,
      ),
      FAQModel(
        id: 'faq_tod_next_round',
        question: AppLocalizations.of(context)!.manual_faqTodNextRoundQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqTodNextRoundAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryTruthOrDare,
        order: 3,
      ),
      FAQModel(
        id: 'faq_tod_custom_private',
        question: AppLocalizations.of(context)!.manual_faqTodCustomPrivateQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqTodCustomPrivateAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryTruthOrDare,
        order: 4,
      ),
      FAQModel(
        id: 'faq_tod_dare_proof',
        question: AppLocalizations.of(context)!.manual_faqTodDareProofQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqTodDareProofAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryTruthOrDare,
        order: 5,
      ),
      FAQModel(
        id: 'faq_tod_history_full',
        question: AppLocalizations.of(context)!.manual_faqTodHistoryFullQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqTodHistoryFullAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryTruthOrDare,
        order: 6,
      ),
    ];
  }
}
