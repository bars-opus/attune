// lib/app/documentations/user_manual/data/pulse_docs.dart
//
// Documents Pulse (score + Timeline). Sourced from
// lib/architecture/PULSE.md.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class PulseDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_pulseTitle;

  @override
  String get id => 'pulse';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_pulseSubtitle;

  @override
  IconData get icon => Icons.monitor_heart_outlined;

  @override
  int get order => 5;

  /// Subscriptions phase 3: what Plus adds here, only while plans are on.
  static bool _plus(BuildContext context) =>
      DocumentationRegistry.passageVisible(
        'pulsePlus',
        documentationFlagsOf(context),
      );

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'pulse_score_what',
      title: AppLocalizations.of(context)!.manual_pulseScoreWhatTitle,
      subtitle: AppLocalizations.of(context)!.manual_pulseScoreWhatSubtitle,
      icon: Icons.monitor_heart_outlined,
      category: 'Pulse',
      order: 1,
      contents: [
        ManualContent(
          id: 'pulse_intro',
          title: AppLocalizations.of(context)!.manual_pulseIntroTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_pulseIntroContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pulse_dimensions',
          title: AppLocalizations.of(context)!.manual_pulseDimensionsTitle,
          content: '',
          numberPrefix: '2',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_pulseDimensionsBullet1,
            AppLocalizations.of(context)!.manual_pulseDimensionsBullet2,
            AppLocalizations.of(context)!.manual_pulseDimensionsBullet3,
            AppLocalizations.of(context)!.manual_pulseDimensionsBullet4,
          ],
        ),
        ManualContent(
          id: 'pulse_emotional_safety_private',
          title: AppLocalizations.of(context)!.manual_pulseEmotionalSafetyPrivateTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_pulseEmotionalSafetyPrivateContent,
          type: ManualContentType.text,
        ),
        if (_plus(context))
          ManualContent(
            id: 'pulse_plus',
            title: AppLocalizations.of(context)!.manual_pulsePlusTitle,
            content:
                AppLocalizations.of(context)!.manual_pulsePlusContent,
            type: ManualContentType.text,
          ),
        ManualContent(
          id: 'pulse_confidence',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_pulseConfidenceContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'timeline_what',
      title: AppLocalizations.of(context)!.manual_timelineWhatTitle,
      subtitle: AppLocalizations.of(context)!.manual_timelineWhatSubtitle,
      icon: Icons.timeline,
      category: 'Pulse',
      order: 2,
      contents: [
        ManualContent(
          id: 'timeline_intro',
          title: AppLocalizations.of(context)!.manual_timelineIntroTitle,
          content:
              AppLocalizations.of(context)!.manual_timelineIntroContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'timeline_types',
          title: AppLocalizations.of(context)!.manual_timelineTypesTitle,
          content: '',
          numberPrefix: '2',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_timelineTypesBullet1,
            AppLocalizations.of(context)!.manual_timelineTypesBullet2,
            AppLocalizations.of(context)!.manual_timelineTypesBullet3,
            AppLocalizations.of(context)!.manual_timelineTypesBullet4,
            AppLocalizations.of(context)!.manual_timelineTypesBullet5,
          ],
        ),
        ManualContent(
          id: 'timeline_edit',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_timelineEditContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'pulse_checkin',
      title: AppLocalizations.of(context)!.manual_pulseCheckinTitle,
      subtitle: AppLocalizations.of(context)!.manual_pulseCheckinSubtitle,
      icon: Icons.checklist_outlined,
      category: 'Pulse',
      order: 3,
      contents: [
        ManualContent(
          id: 'checkin_what',
          title: AppLocalizations.of(context)!.manual_checkinWhatTitle,
          content:
              AppLocalizations.of(context)!.manual_checkinWhatContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'checkin_reminder',
          title: AppLocalizations.of(context)!.manual_checkinReminderTitle,
          content:
              AppLocalizations.of(context)!.manual_checkinReminderContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'checkin_optional',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_checkinOptionalContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_pulse_low_score',
        question: AppLocalizations.of(context)!.manual_faqPulseLowScoreQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqPulseLowScoreAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryPulse,
        order: 1,
      ),
      FAQModel(
        id: 'faq_pulse_partner_edit',
        question: AppLocalizations.of(context)!.manual_faqPulsePartnerEditQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqPulsePartnerEditAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryPulse,
        order: 2,
      ),
      FAQModel(
        id: 'faq_pulse_private_moment',
        question: AppLocalizations.of(context)!.manual_faqPulsePrivateMomentQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqPulsePrivateMomentAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryPulse,
        order: 3,
      ),
      FAQModel(
        id: 'faq_pulse_when_computed',
        question: AppLocalizations.of(context)!.manual_faqPulseWhenComputedQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqPulseWhenComputedAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryPulse,
        order: 4,
      ),
      FAQModel(
        id: 'faq_pulse_no_data',
        question: AppLocalizations.of(context)!.manual_faqPulseNoDataQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqPulseNoDataAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryPulse,
        order: 5,
      ),
      FAQModel(
        id: 'faq_pulse_confidence_low',
        question: AppLocalizations.of(context)!.manual_faqPulseConfidenceLowQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqPulseConfidenceLowAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryPulse,
        order: 6,
      ),
    ];
  }
}
