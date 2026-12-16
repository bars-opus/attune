// lib/app/documentations/user_manual/data/safety_check_docs.dart
//
// The private safety check and "A trained outside perspective" (Spec 8,
// research 06 F14, B10). Listed only while private_safety_check is on
// (DocumentationRegistry). Never quotes the check's questions (clinician
// [DRAFT]); never describes what the server does with a positive answer
// beyond what the person sees, so the doc itself cannot become a tell.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class SafetyCheckDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_safetyCheckTitle;

  @override
  String get id => 'safetyCheck';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_safetyCheckSubtitle;

  @override
  IconData get icon => Icons.verified_user_outlined;

  @override
  int get order => 2;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'safety_check_what',
      title: AppLocalizations.of(context)!.manual_safetyCheckWhatTitle,
      subtitle: AppLocalizations.of(context)!.manual_safetyCheckWhatSubtitle,
      icon: Icons.verified_user_outlined,
      category: 'Safety',
      order: 1,
      contents: [
        ManualContent(
          id: 'safety_check_questions',
          title: AppLocalizations.of(context)!.manual_safetyCheckQuestionsTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_safetyCheckQuestionsContent,
        ),
        ManualContent(
          id: 'safety_check_where',
          title: AppLocalizations.of(context)!.manual_safetyCheckWhereTitle,
          numberPrefix: '2',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_safetyCheckWhereBullet1,
            AppLocalizations.of(context)!.manual_safetyCheckWhereBullet2,
            AppLocalizations.of(context)!.manual_safetyCheckWhereBullet3,
          ],
        ),
        ManualContent(
          id: 'safety_check_skip',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_safetyCheckSkipContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'safety_check_private',
      title: AppLocalizations.of(context)!.manual_safetyCheckPrivateTitle,
      subtitle: AppLocalizations.of(context)!.manual_safetyCheckPrivateSubtitle,
      icon: Icons.lock_outline,
      category: 'Safety',
      order: 2,
      contents: [
        ManualContent(
          id: 'safety_check_private_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_safetyCheckPrivateListBullet1,
            AppLocalizations.of(context)!.manual_safetyCheckPrivateListBullet2,
            AppLocalizations.of(context)!.manual_safetyCheckPrivateListBullet3,
            AppLocalizations.of(context)!.manual_safetyCheckPrivateListBullet4,
          ],
        ),
        ManualContent(
          id: 'safety_check_after',
          title: AppLocalizations.of(context)!.manual_safetyCheckAfterTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_safetyCheckAfterContent,
        ),
        ManualContent(
          id: 'safety_check_emergency',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_safetyCheckEmergencyContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'safety_check_outside',
      title: AppLocalizations.of(context)!.manual_safetyCheckOutsideTitle,
      subtitle: AppLocalizations.of(context)!.manual_safetyCheckOutsideSubtitle,
      icon: Icons.support_agent_outlined,
      category: 'Safety',
      order: 3,
      contents: [
        ManualContent(
          id: 'safety_check_outside_what',
          title: AppLocalizations.of(context)!.manual_safetyCheckOutsideWhatTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_safetyCheckOutsideWhatContent,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
    FAQModel(
      id: 'faq_safety_check_partner',
      question: AppLocalizations.of(context)!.manual_faqSafetyCheckPartnerQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqSafetyCheckPartnerAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategorySafety,
      order: 1,
    ),
    FAQModel(
      id: 'faq_safety_check_again',
      question: AppLocalizations.of(context)!.manual_faqSafetyCheckAgainQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqSafetyCheckAgainAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategorySafety,
      order: 2,
    ),
    FAQModel(
      id: 'faq_safety_check_paused',
      question: AppLocalizations.of(context)!.manual_faqSafetyCheckPausedQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqSafetyCheckPausedAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategorySafety,
      order: 3,
    ),
  ];
}
