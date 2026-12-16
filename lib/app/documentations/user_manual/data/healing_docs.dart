// lib/app/documentations/user_manual/data/healing_docs.dart
//
// Documents Healing Mode. Sourced from
// lib/architecture/HEALING_MODE_SPEC.md.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class HealingDocs implements DocumentationModule {
  @override
  int get order => 8;

  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_healingTitle;

  @override
  String get id => 'healing';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_healingSubtitle;

  @override
  IconData get icon => Icons.self_improvement_outlined;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'healing_what_it_is',
      title: AppLocalizations.of(context)!.manual_healingWhatItIsTitle,
      subtitle: AppLocalizations.of(context)!.manual_healingWhatItIsSubtitle,
      icon: Icons.self_improvement_outlined,
      category: 'Healing Mode',
      order: 1,
      contents: [
        ManualContent(
          id: 'healing_purpose',
          title: AppLocalizations.of(context)!.manual_healingPurposeTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_healingPurposeContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'healing_not_therapy',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_healingNotTherapyContent,
          type: ManualContentType.important,
        ),
        ManualContent(
          id: 'healing_who',
          title: AppLocalizations.of(context)!.manual_healingWhoTitle,
          content:
              AppLocalizations.of(context)!.manual_healingWhoContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'healing_stages',
      title: AppLocalizations.of(context)!.manual_healingStagesTitle,
      subtitle: AppLocalizations.of(context)!.manual_healingStagesSubtitle,
      icon: Icons.timeline,
      category: 'Healing Mode',
      order: 2,
      contents: [
        ManualContent(
          id: 'healing_stage_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_healingStageListBullet1,
            AppLocalizations.of(context)!.manual_healingStageListBullet2,
            AppLocalizations.of(context)!.manual_healingStageListBullet3,
            AppLocalizations.of(context)!.manual_healingStageListBullet4,
            AppLocalizations.of(context)!.manual_healingStageListBullet5,
          ],
        ),
        ManualContent(
          id: 'healing_pause',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_healingPauseContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'healing_privacy',
      title: AppLocalizations.of(context)!.manual_healingPrivacyTitle,
      subtitle: AppLocalizations.of(context)!.manual_healingPrivacySubtitle,
      icon: Icons.lock_outline,
      category: 'Healing Mode',
      order: 3,
      contents: [
        ManualContent(
          id: 'healing_boundaries',
          title: AppLocalizations.of(context)!.manual_healingBoundariesTitle,
          content:
              AppLocalizations.of(context)!.manual_healingBoundariesContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'healing_safety_resources',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_healingSafetyResourcesContent,
          type: ManualContentType.important,
        ),
        // Spec 1 W9e: for everyone, like the check itself (it runs whatever
        // healing_ai_insights says).
        ManualContent(
          id: 'healing_support_first',
          title: AppLocalizations.of(context)!.manual_healingSupportFirstTitle,
          content:
              AppLocalizations.of(context)!.manual_healingSupportFirstContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
    // Spec 2 W2 (§2.1): Healing no longer decides anything about Dating.
    ManualSection(
      id: 'healing_and_dating',
      title: AppLocalizations.of(context)!.manual_healingAndDatingTitle,
      subtitle: AppLocalizations.of(context)!.manual_healingAndDatingSubtitle,
      icon: Icons.self_improvement_outlined,
      category: 'Healing Mode',
      order: 4,
      contents: [
        ManualContent(
          id: 'healing_never_decides',
          title: AppLocalizations.of(context)!.manual_healingNeverDecidesTitle,
          content:
              AppLocalizations.of(context)!.manual_healingNeverDecidesContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'healing_score_not_verdict',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_healingScoreNotVerdictContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_healing_partner_notified',
        question: AppLocalizations.of(context)!.manual_faqHealingPartnerNotifiedQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqHealingPartnerNotifiedAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryHealingMode,
        order: 1,
      ),
      FAQModel(
        id: 'faq_healing_no_attune_relationship',
        question:
            AppLocalizations.of(context)!.manual_faqHealingNoAttuneRelationshipQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqHealingNoAttuneRelationshipAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryHealingMode,
        order: 2,
      ),
      FAQModel(
        id: 'faq_healing_never_partnered',
        question:
            AppLocalizations.of(context)!.manual_faqHealingNeverPartneredQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqHealingNeverPartneredAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryHealingMode,
        order: 3,
      ),
      FAQModel(
        id: 'faq_healing_diagnosis',
        question: AppLocalizations.of(context)!.manual_faqHealingDiagnosisQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqHealingDiagnosisAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryHealingMode,
        order: 4,
      ),
      FAQModel(
        id: 'faq_healing_skip',
        question: AppLocalizations.of(context)!.manual_faqHealingSkipQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqHealingSkipAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryHealingMode,
        order: 5,
      ),
      FAQModel(
        id: 'faq_healing_and_dating',
        question: AppLocalizations.of(context)!.manual_faqHealingAndDatingQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqHealingAndDatingAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryHealingMode,
        order: 6,
      ),
    ];
  }
}
