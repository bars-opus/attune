// lib/app/documentations/user_manual/data/together_docs.dart
//
// The Together calendar (Planning → Calendar; lib/features/together; spec
// docs/superpowers/specs/2026-10-14-together-hub-design.md). Always listed.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class TogetherDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_togetherTitle;

  @override
  String get id => 'together';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_togetherSubtitle;

  @override
  IconData get icon => Icons.calendar_month_outlined;

  @override
  int get order => 4;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'together_what',
      title: AppLocalizations.of(context)!.manual_togetherWhatTitle,
      subtitle: AppLocalizations.of(context)!.manual_togetherWhatSubtitle,
      icon: Icons.calendar_month_outlined,
      category: 'Together',
      order: 1,
      contents: [
        ManualContent(
          id: 'together_sections',
          title: AppLocalizations.of(context)!.manual_togetherSectionsTitle,
          numberPrefix: '1',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_togetherSectionsBullet1,
            AppLocalizations.of(context)!.manual_togetherSectionsBullet2,
            AppLocalizations.of(context)!.manual_togetherSectionsBullet3,
            AppLocalizations.of(context)!.manual_togetherSectionsBullet4,
            AppLocalizations.of(context)!.manual_togetherSectionsBullet5,
          ],
        ),
        ManualContent(
          id: 'together_switch',
          title: AppLocalizations.of(context)!.manual_togetherSwitchTitle,
          numberPrefix: '2',
          content: AppLocalizations.of(context)!.manual_togetherSwitchContent,
        ),
      ],
    ),
    ManualSection(
      id: 'together_suggest',
      title: AppLocalizations.of(context)!.manual_togetherSuggestTitle,
      subtitle: AppLocalizations.of(context)!.manual_togetherSuggestSubtitle,
      icon: Icons.handshake_outlined,
      category: 'Together',
      order: 2,
      contents: [
        ManualContent(
          id: 'together_proposals',
          title: AppLocalizations.of(context)!.manual_togetherProposalsTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_togetherProposalsContent,
        ),
        ManualContent(
          id: 'together_rituals',
          title: AppLocalizations.of(context)!.manual_togetherRitualsTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_togetherRitualsContent,
        ),
        ManualContent(
          id: 'together_no_scores',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_togetherNoScoresContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'together_settings',
      title: AppLocalizations.of(context)!.manual_togetherSettingsTitle,
      subtitle: AppLocalizations.of(context)!.manual_togetherSettingsSubtitle,
      icon: Icons.tune_outlined,
      category: 'Together',
      order: 3,
      contents: [
        ManualContent(
          id: 'together_settings_list',
          title: AppLocalizations.of(context)!.manual_togetherSettingsListTitle,
          numberPrefix: '1',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_togetherSettingsListBullet1,
            AppLocalizations.of(context)!.manual_togetherSettingsListBullet2,
            AppLocalizations.of(context)!.manual_togetherSettingsListBullet3,
            AppLocalizations.of(context)!.manual_togetherSettingsListBullet4,
          ],
        ),
        ManualContent(
          id: 'together_link_private',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_togetherLinkPrivateContent,
          type: ManualContentType.important,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
    FAQModel(
      id: 'faq_together_private_event',
      question: AppLocalizations.of(context)!.manual_faqTogetherPrivateEventQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqTogetherPrivateEventAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryTogether,
      order: 1,
    ),
    FAQModel(
      id: 'faq_together_free_off',
      question: AppLocalizations.of(context)!.manual_faqTogetherFreeOffQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqTogetherFreeOffAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryTogether,
      order: 2,
    ),
  ];
}
