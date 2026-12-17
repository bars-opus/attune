// lib/app/documentations/user_manual/data/thirty_six_questions_docs.dart
//
// Documents the 36 Questions Journey. Sourced from
// lib/architecture/36_QUESTIONS.md.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class ThirtySixQuestionsDocs implements DocumentationModule {
  @override
  int get order => 16;

  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_thirtySixQuestionsTitle;

  @override
  String get id => 'thirtySixQuestions';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_thirtySixQuestionsSubtitle;

  @override
  IconData get icon => Icons.diversity_1_outlined;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'tsq_what_it_is',
      title: AppLocalizations.of(context)!.manual_tsqWhatItIsTitle,
      subtitle: AppLocalizations.of(context)!.manual_tsqWhatItIsSubtitle,
      icon: Icons.diversity_1_outlined,
      category: '36 Questions',
      order: 1,
      contents: [
        ManualContent(
          id: 'tsq_intro',
          title: AppLocalizations.of(context)!.manual_tsqIntroTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_tsqIntroContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tsq_chapters',
          title: AppLocalizations.of(context)!.manual_tsqChaptersTitle,
          content: '',
          numberPrefix: '2',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_tsqChaptersBullet1,
            AppLocalizations.of(context)!.manual_tsqChaptersBullet2,
            AppLocalizations.of(context)!.manual_tsqChaptersBullet3,
          ],
        ),
        ManualContent(
          id: 'tsq_boundaries',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_tsqBoundariesContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'tsq_playing',
      title: AppLocalizations.of(context)!.manual_tsqPlayingTitle,
      subtitle: AppLocalizations.of(context)!.manual_tsqPlayingSubtitle,
      icon: Icons.forum_outlined,
      category: '36 Questions',
      order: 2,
      contents: [
        ManualContent(
          id: 'tsq_answering',
          title: AppLocalizations.of(context)!.manual_tsqAnsweringTitle,
          content:
              AppLocalizations.of(context)!.manual_tsqAnsweringContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tsq_waiting',
          title: AppLocalizations.of(context)!.manual_tsqWaitingTitle,
          content:
              AppLocalizations.of(context)!.manual_tsqWaitingContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tsq_skip',
          title: AppLocalizations.of(context)!.manual_tsqSkipTitle,
          content:
              AppLocalizations.of(context)!.manual_tsqSkipContent,
          numberPrefix: '3',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tsq_ceremony',
          title: AppLocalizations.of(context)!.manual_tsqCeremonyTitle,
          content:
              AppLocalizations.of(context)!.manual_tsqCeremonyContent,
          numberPrefix: '4',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'tsq_opt_in',
      title: AppLocalizations.of(context)!.manual_tsqOptInTitle,
      subtitle: AppLocalizations.of(context)!.manual_tsqOptInSubtitle,
      icon: Icons.handshake_outlined,
      category: '36 Questions',
      order: 3,
      contents: [
        ManualContent(
          id: 'tsq_mutual_optin',
          title: AppLocalizations.of(context)!.manual_tsqMutualOptinTitle,
          content:
              AppLocalizations.of(context)!.manual_tsqMutualOptinContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tsq_order',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_tsqOrderContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'tsq_reflection',
      title: AppLocalizations.of(context)!.manual_tsqReflectionTitle,
      subtitle: AppLocalizations.of(context)!.manual_tsqReflectionSubtitle,
      icon: Icons.auto_awesome_outlined,
      category: '36 Questions',
      order: 4,
      contents: [
        ManualContent(
          id: 'tsq_reflection_what',
          title: AppLocalizations.of(context)!.manual_tsqReflectionWhatTitle,
          content:
              AppLocalizations.of(context)!.manual_tsqReflectionWhatContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tsq_reflection_optional',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_tsqReflectionOptionalContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'tsq_journey',
      title: AppLocalizations.of(context)!.manual_tsqJourneyTitle,
      subtitle: AppLocalizations.of(context)!.manual_tsqJourneySubtitle,
      icon: Icons.route_outlined,
      category: '36 Questions',
      order: 5,
      contents: [
        ManualContent(
          id: 'tsq_landing_rows',
          title: AppLocalizations.of(context)!.manual_tsqLandingRowsTitle,
          content:
              AppLocalizations.of(context)!.manual_tsqLandingRowsContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tsq_your_journey',
          title: AppLocalizations.of(context)!.manual_tsqYourJourneyTitle,
          content:
              AppLocalizations.of(context)!.manual_tsqYourJourneyContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tsq_end_journey',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_tsqEndJourneyContent,
          type: ManualContentType.important,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_tsq_length',
        question: AppLocalizations.of(context)!.manual_faqTsqLengthQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqTsqLengthAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategory36Questions,
        order: 1,
      ),
      FAQModel(
        id: 'faq_tsq_skip_penalty',
        question: AppLocalizations.of(context)!.manual_faqTsqSkipPenaltyQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqTsqSkipPenaltyAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategory36Questions,
        order: 2,
      ),
      FAQModel(
        id: 'faq_tsq_one_journey',
        question: AppLocalizations.of(context)!.manual_faqTsqOneJourneyQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqTsqOneJourneyAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategory36Questions,
        order: 3,
      ),
      FAQModel(
        id: 'faq_tsq_trauma',
        question: AppLocalizations.of(context)!.manual_faqTsqTraumaQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqTsqTraumaAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategory36Questions,
        order: 4,
      ),
      FAQModel(
        id: 'faq_tsq_reflection_missing',
        question: AppLocalizations.of(context)!.manual_faqTsqReflectionMissingQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqTsqReflectionMissingAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategory36Questions,
        order: 5,
      ),
      FAQModel(
        id: 'faq_tsq_advance_automatic',
        question: AppLocalizations.of(context)!.manual_faqTsqAdvanceAutomaticQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqTsqAdvanceAutomaticAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategory36Questions,
        order: 6,
      ),
    ];
  }
}
