// lib/app/documentations/user_manual/data/conflict_style_quiz_docs.dart
//
// Documents the Conflict Style Quiz. Sourced from
// lib/architecture/CONFLICT_STYLE_QUIZ_SPEC.md.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class ConflictStyleQuizDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_conflictStyleQuizTitle;

  @override
  String get id => 'conflictStyleQuiz';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_conflictStyleQuizSubtitle;

  @override
  IconData get icon => Icons.balance_outlined;

  @override
  int get order => 11;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'conflict_what_it_is',
      title: AppLocalizations.of(context)!.manual_conflictWhatItIsTitle,
      subtitle: AppLocalizations.of(context)!.manual_conflictWhatItIsSubtitle,
      icon: Icons.balance_outlined,
      category: 'Conflict Style Quiz',
      order: 1,
      contents: [
        ManualContent(
          id: 'conflict_intro',
          title: AppLocalizations.of(context)!.manual_conflictIntroTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_conflictIntroContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'conflict_no_good_bad',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_conflictNoGoodBadContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'conflict_result',
      title: AppLocalizations.of(context)!.manual_conflictResultTitle,
      subtitle: AppLocalizations.of(context)!.manual_conflictResultSubtitle,
      icon: Icons.insights_outlined,
      category: 'Conflict Style Quiz',
      order: 2,
      contents: [
        ManualContent(
          id: 'conflict_five_scores',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_conflictFiveScoresContent,
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'conflict_scope',
      title: AppLocalizations.of(context)!.manual_conflictScopeTitle,
      subtitle: AppLocalizations.of(context)!.manual_conflictScopeSubtitle,
      icon: Icons.rule_outlined,
      category: 'Conflict Style Quiz',
      order: 3,
      contents: [
        ManualContent(
          id: 'conflict_not_used',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_conflictNotUsedContent,
          type: ManualContentType.important,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_conflict_bad_style',
        question: AppLocalizations.of(context)!.manual_faqConflictBadStyleQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqConflictBadStyleAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryConflictStyleQuiz,
        order: 1,
      ),
      FAQModel(
        id: 'faq_conflict_pulse',
        question: AppLocalizations.of(context)!.manual_faqConflictPulseQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqConflictPulseAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryConflictStyleQuiz,
        order: 2,
      ),
      FAQModel(
        id: 'faq_conflict_tki',
        question: AppLocalizations.of(context)!.manual_faqConflictTkiQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqConflictTkiAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryConflictStyleQuiz,
        order: 3,
      ),
      FAQModel(
        id: 'faq_conflict_private',
        question: AppLocalizations.of(context)!.manual_faqConflictPrivateQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqConflictPrivateAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryConflictStyleQuiz,
        order: 4,
      ),
    ];
  }
}
