// lib/app/documentations/user_manual/data/plans_docs.dart
//
// Plans (Subscriptions, phase 3). Listed only while subscriptions_enabled
// is on (DocumentationRegistry). Sourced from
// docs/superpowers/specs/2026-12-09-subscriptions-design.md §4.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class PlansDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_plansTitle;

  @override
  String get id => 'plans';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_plansSubtitle;

  @override
  IconData get icon => Icons.workspace_premium_outlined;

  @override
  int get order => 6;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'plans_what',
      title: AppLocalizations.of(context)!.manual_plansWhatTitle,
      subtitle: AppLocalizations.of(context)!.manual_plansWhatSubtitle,
      icon: Icons.workspace_premium_outlined,
      category: 'Plans',
      order: 1,
      contents: [
        ManualContent(
          id: 'plans_free',
          title: AppLocalizations.of(context)!.manual_plansFreeTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_plansFreeContent,
        ),
        ManualContent(
          id: 'plans_couples',
          title: AppLocalizations.of(context)!.manual_plansCouplesTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_plansCouplesContent,
        ),
        ManualContent(
          id: 'plans_solo',
          title: AppLocalizations.of(context)!.manual_plansSoloTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_plansSoloContent,
        ),
        ManualContent(
          id: 'plans_safety',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_plansSafetyContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'plans_how',
      title: AppLocalizations.of(context)!.manual_plansHowTitle,
      subtitle: AppLocalizations.of(context)!.manual_plansHowSubtitle,
      icon: Icons.favorite_outline,
      category: 'Plans',
      order: 2,
      contents: [
        ManualContent(
          id: 'plans_cover',
          title: AppLocalizations.of(context)!.manual_plansCoverTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_plansCoverContent,
        ),
        ManualContent(
          id: 'plans_trial',
          title: AppLocalizations.of(context)!.manual_plansTrialTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_plansTrialContent,
        ),
        ManualContent(
          id: 'plans_made_stays',
          title: AppLocalizations.of(context)!.manual_plansMadeStaysTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_plansMadeStaysContent,
        ),
        ManualContent(
          id: 'plans_manage',
          title: AppLocalizations.of(context)!.manual_plansManageTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_plansManageContent,
        ),
      ],
    ),
    ManualSection(
      id: 'plans_notes',
      title: AppLocalizations.of(context)!.manual_plansNotesTitle,
      subtitle: AppLocalizations.of(context)!.manual_plansNotesSubtitle,
      icon: Icons.notifications_none_outlined,
      category: 'Plans',
      order: 3,
      contents: [
        ManualContent(
          id: 'plans_reminders',
          title: AppLocalizations.of(context)!.manual_plansRemindersTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_plansRemindersContent,
        ),
        ManualContent(
          id: 'plans_relationship_ends',
          title: AppLocalizations.of(context)!.manual_plansRelationshipEndsTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_plansRelationshipEndsContent,
        ),
        ManualContent(
          id: 'plans_lapsed',
          title: AppLocalizations.of(context)!.manual_plansLapsedTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_plansLapsedContent,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
    FAQModel(
      id: 'faq_plans_partner_pays',
      question: AppLocalizations.of(context)!.manual_faqPlansPartnerPaysQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqPlansPartnerPaysAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryPlans,
      order: 1,
    ),
    FAQModel(
      id: 'faq_plans_ended',
      question: AppLocalizations.of(context)!.manual_faqPlansEndedQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqPlansEndedAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryPlans,
      order: 2,
    ),
  ];
}
