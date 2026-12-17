// lib/app/documentations/user_manual/data/quiet_states_docs.dart
//
// "Quiet for a while" and "Ask for support" (Spec 7, research 06 B9, A9).
// Listed only while quiet_states is on (DocumentationRegistry). "Hide a
// period" is unflagged and documented in privacy_data_docs.dart.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class QuietStatesDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_quietStatesTitle;

  @override
  String get id => 'quietStates';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_quietStatesSubtitle;

  @override
  IconData get icon => Icons.spa_outlined;

  @override
  int get order => 5;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'quiet_what',
      title: AppLocalizations.of(context)!.manual_quietWhatTitle,
      subtitle: AppLocalizations.of(context)!.manual_quietWhatSubtitle,
      icon: Icons.spa_outlined,
      category: 'Quiet',
      order: 1,
      contents: [
        ManualContent(
          id: 'quiet_where',
          title: AppLocalizations.of(context)!.manual_quietWhereTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_quietWhereContent,
        ),
        ManualContent(
          id: 'quiet_effects',
          title: AppLocalizations.of(context)!.manual_quietEffectsTitle,
          numberPrefix: '2',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_quietEffectsBullet1,
            AppLocalizations.of(context)!.manual_quietEffectsBullet2,
            AppLocalizations.of(context)!.manual_quietEffectsBullet3,
            AppLocalizations.of(context)!.manual_quietEffectsBullet4,
            AppLocalizations.of(context)!.manual_quietEffectsBullet5,
          ],
        ),
        ManualContent(
          id: 'quiet_private',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_quietPrivateContent,
          type: ManualContentType.important,
        ),
        ManualContent(
          id: 'quiet_line',
          title: AppLocalizations.of(context)!.manual_quietLineTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_quietLineContent,
        ),
      ],
    ),
    ManualSection(
      id: 'quiet_support',
      title: AppLocalizations.of(context)!.manual_quietSupportTitle,
      subtitle: AppLocalizations.of(context)!.manual_quietSupportSubtitle,
      icon: Icons.volunteer_activism_outlined,
      category: 'Quiet',
      order: 2,
      contents: [
        ManualContent(
          id: 'quiet_support_how',
          title: AppLocalizations.of(context)!.manual_quietSupportHowTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_quietSupportHowContent,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
    FAQModel(
      id: 'faq_quiet_partner',
      question: AppLocalizations.of(context)!.manual_faqQuietPartnerQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqQuietPartnerAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryQuiet,
      order: 1,
    ),
    FAQModel(
      id: 'faq_quiet_longer',
      question: AppLocalizations.of(context)!.manual_faqQuietLongerQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqQuietLongerAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryQuiet,
      order: 2,
    ),
  ];
}
