// lib/app/documentations/user_manual/data/verdict_docs.dart
//
// Documents the Verdict system. Sourced from
// lib/architecture/VERDICT_SYSTEM_SPEC.md.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class VerdictDocs implements DocumentationModule {
  @override
  int get order => 6;

  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_verdictTitle;

  @override
  String get id => 'verdict';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_verdictSubtitle;

  @override
  IconData get icon => Icons.summarize_outlined;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'verdict_what_it_is',
      title: AppLocalizations.of(context)!.manual_verdictWhatItIsTitle,
      subtitle: AppLocalizations.of(context)!.manual_verdictWhatItIsSubtitle,
      icon: Icons.fact_check_outlined,
      category: 'Monthly readout',
      order: 1,
      contents: [
        ManualContent(
          id: 'verdict_intro',
          title: AppLocalizations.of(context)!.manual_verdictIntroTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_verdictIntroContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'verdict_not_judgment',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_verdictNotJudgmentContent,
          type: ManualContentType.important,
        ),
        ManualContent(
          id: 'verdict_shared',
          title: AppLocalizations.of(context)!.manual_verdictSharedTitle,
          content:
              AppLocalizations.of(context)!.manual_verdictSharedContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'verdict_contents',
      title: AppLocalizations.of(context)!.manual_verdictContentsTitle,
      subtitle: AppLocalizations.of(context)!.manual_verdictContentsSubtitle,
      icon: Icons.article_outlined,
      category: 'Monthly readout',
      order: 2,
      contents: [
        ManualContent(
          id: 'verdict_structure',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_verdictStructureBullet1,
            AppLocalizations.of(context)!.manual_verdictStructureBullet2,
            AppLocalizations.of(context)!.manual_verdictStructureBullet3,
            AppLocalizations.of(context)!.manual_verdictStructureBullet4,
          ],
        ),
        ManualContent(
          id: 'verdict_sources',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_verdictSourcesContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'verdict_confidence',
      title: AppLocalizations.of(context)!.manual_verdictConfidenceTitle,
      subtitle: AppLocalizations.of(context)!.manual_verdictConfidenceSubtitle,
      icon: Icons.verified_outlined,
      category: 'Monthly readout',
      order: 3,
      contents: [
        ManualContent(
          id: 'verdict_confidence_visible',
          title: AppLocalizations.of(context)!.manual_verdictConfidenceVisibleTitle,
          content:
              AppLocalizations.of(context)!.manual_verdictConfidenceVisibleContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'verdict_hedging',
          title: AppLocalizations.of(context)!.manual_verdictHedgingTitle,
          content:
              AppLocalizations.of(context)!.manual_verdictHedgingContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'verdict_eligibility',
      title: AppLocalizations.of(context)!.manual_verdictEligibilityTitle,
      subtitle: AppLocalizations.of(context)!.manual_verdictEligibilitySubtitle,
      icon: Icons.calendar_month_outlined,
      category: 'Monthly readout',
      order: 4,
      contents: [
        ManualContent(
          id: 'verdict_eligibility_explain',
          title: AppLocalizations.of(context)!.manual_verdictEligibilityExplainTitle,
          content:
              AppLocalizations.of(context)!.manual_verdictEligibilityExplainContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'verdict_once_per_month',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_verdictOncePerMonthContent,
          type: ManualContentType.tip,
        ),
        ManualContent(
          id: 'verdict_no_safety',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_verdictNoSafetyContent,
          type: ManualContentType.important,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_verdict_grade',
        question: AppLocalizations.of(context)!.manual_faqVerdictGradeQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqVerdictGradeAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryMonthlyReadout,
        order: 1,
      ),
      FAQModel(
        id: 'faq_verdict_who_did_what',
        question: AppLocalizations.of(context)!.manual_faqVerdictWhoDidWhatQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqVerdictWhoDidWhatAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryMonthlyReadout,
        order: 2,
      ),
      FAQModel(
        id: 'faq_verdict_no_verdict',
        question: AppLocalizations.of(context)!.manual_faqVerdictNoVerdictQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqVerdictNoVerdictAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryMonthlyReadout,
        order: 3,
      ),
      FAQModel(
        id: 'faq_verdict_regenerate',
        question: AppLocalizations.of(context)!.manual_faqVerdictRegenerateQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqVerdictRegenerateAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryMonthlyReadout,
        order: 4,
      ),
      FAQModel(
        id: 'faq_verdict_evidence',
        question: AppLocalizations.of(context)!.manual_faqVerdictEvidenceQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqVerdictEvidenceAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryMonthlyReadout,
        order: 5,
      ),
      FAQModel(
        id: 'faq_verdict_tells_decide',
        question: AppLocalizations.of(context)!.manual_faqVerdictTellsDecideQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqVerdictTellsDecideAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryMonthlyReadout,
        order: 6,
      ),
    ];
  }
}
