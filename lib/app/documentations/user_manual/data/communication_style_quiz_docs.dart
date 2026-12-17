// lib/app/documentations/user_manual/data/communication_style_quiz_docs.dart
//
// Documents the Communication Style Quiz. Sourced from
// lib/architecture/COMMUNICATION_STYLE_QUIZ_SPEC.md.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class CommunicationStyleQuizDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_communicationQuizTitle;

  @override
  String get id => 'communicationQuiz';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_communicationQuizSubtitle;

  @override
  IconData get icon => Icons.record_voice_over_outlined;

  @override
  int get order => 10;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'comm_what_it_is',
      title: AppLocalizations.of(context)!.manual_commWhatItIsTitle,
      subtitle: AppLocalizations.of(context)!.manual_commWhatItIsSubtitle,
      icon: Icons.record_voice_over_outlined,
      category: 'Communication Quiz',
      order: 1,
      contents: [
        ManualContent(
          id: 'comm_intro',
          title: AppLocalizations.of(context)!.manual_commIntroTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_commIntroContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'comm_self_report',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_commSelfReportContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'comm_result',
      title: AppLocalizations.of(context)!.manual_commResultTitle,
      subtitle: AppLocalizations.of(context)!.manual_commResultSubtitle,
      icon: Icons.bar_chart_outlined,
      category: 'Communication Quiz',
      order: 2,
      contents: [
        ManualContent(
          id: 'comm_result_shape',
          title: AppLocalizations.of(context)!.manual_commResultShapeTitle,
          content:
              AppLocalizations.of(context)!.manual_commResultShapeContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'comm_no_accusation',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_commNoAccusationContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'comm_where_used',
      title: AppLocalizations.of(context)!.manual_commWhereUsedTitle,
      subtitle: AppLocalizations.of(context)!.manual_commWhereUsedSubtitle,
      icon: Icons.rule_outlined,
      category: 'Communication Quiz',
      order: 3,
      contents: [
        ManualContent(
          id: 'comm_translator_use',
          title: AppLocalizations.of(context)!.manual_commTranslatorUseTitle,
          content:
              AppLocalizations.of(context)!.manual_commTranslatorUseContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'comm_not_used_elsewhere',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_commNotUsedElsewhereContent,
          type: ManualContentType.important,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_comm_add_up',
        question: AppLocalizations.of(context)!.manual_faqCommAddUpQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqCommAddUpAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryCommunicationQuiz,
        order: 1,
      ),
      FAQModel(
        id: 'faq_comm_pulse',
        question: AppLocalizations.of(context)!.manual_faqCommPulseQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqCommPulseAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryCommunicationQuiz,
        order: 2,
      ),
      FAQModel(
        id: 'faq_comm_accusation',
        question: AppLocalizations.of(context)!.manual_faqCommAccusationQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqCommAccusationAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryCommunicationQuiz,
        order: 3,
      ),
      FAQModel(
        id: 'faq_comm_translator_required',
        question:
            AppLocalizations.of(context)!.manual_faqCommTranslatorRequiredQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqCommTranslatorRequiredAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryCommunicationQuiz,
        order: 4,
      ),
    ];
  }
}
