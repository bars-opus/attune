// lib/app/documentations/user_manual/data/privacy_data_docs.dart
//
// Seen receipts and ticks (Spec 1a), private Pulse (Spec 1a), signed-in
// devices (Spec 2), Download my data (Spec 3c), Hide a period (Spec 7) and
// account deletion. Always listed.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class PrivacyDataDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_privacyDataTitle;

  @override
  String get id => 'privacyData';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_privacyDataSubtitle;

  @override
  IconData get icon => Icons.privacy_tip_outlined;

  @override
  int get order => 2;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'privacy_seen',
      title: AppLocalizations.of(context)!.manual_privacySeenTitle,
      subtitle: AppLocalizations.of(context)!.manual_privacySeenSubtitle,
      icon: Icons.done_all,
      category: 'Privacy',
      order: 1,
      contents: [
        ManualContent(
          id: 'privacy_seen_setting',
          title: AppLocalizations.of(context)!.manual_privacySeenSettingTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_privacySeenSettingContent,
        ),
        ManualContent(
          id: 'privacy_seen_ticks',
          title: AppLocalizations.of(context)!.manual_privacySeenTicksTitle,
          numberPrefix: '2',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_privacySeenTicksBullet1,
            AppLocalizations.of(context)!.manual_privacySeenTicksBullet2,
            AppLocalizations.of(context)!.manual_privacySeenTicksBullet3,
          ],
        ),
        ManualContent(
          id: 'privacy_seen_never_later',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_privacySeenNeverLaterContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'privacy_yours',
      title: AppLocalizations.of(context)!.manual_privacyYoursTitle,
      subtitle: AppLocalizations.of(context)!.manual_privacyYoursSubtitle,
      icon: Icons.lock_outline,
      category: 'Privacy',
      order: 2,
      contents: [
        ManualContent(
          id: 'privacy_yours_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_privacyYoursListBullet1,
            AppLocalizations.of(context)!.manual_privacyYoursListBullet2,
            AppLocalizations.of(context)!.manual_privacyYoursListBullet3,
          ],
        ),
      ],
    ),
    ManualSection(
      id: 'privacy_hide_period',
      title: AppLocalizations.of(context)!.manual_privacyHidePeriodTitle,
      subtitle: AppLocalizations.of(context)!.manual_privacyHidePeriodSubtitle,
      icon: Icons.visibility_off_outlined,
      category: 'Privacy',
      order: 3,
      contents: [
        ManualContent(
          id: 'privacy_hide_period_how',
          title: AppLocalizations.of(context)!.manual_privacyHidePeriodHowTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_privacyHidePeriodHowContent,
        ),
      ],
    ),
    ManualSection(
      id: 'privacy_devices',
      title: AppLocalizations.of(context)!.manual_privacyDevicesTitle,
      subtitle: AppLocalizations.of(context)!.manual_privacyDevicesSubtitle,
      icon: Icons.devices_outlined,
      category: 'Privacy',
      order: 4,
      contents: [
        ManualContent(
          id: 'privacy_devices_how',
          title: AppLocalizations.of(context)!.manual_privacyDevicesHowTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_privacyDevicesHowContent,
        ),
        ManualContent(
          id: 'privacy_devices_notice',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_privacyDevicesNoticeContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'privacy_export',
      title: AppLocalizations.of(context)!.manual_privacyExportTitle,
      subtitle: AppLocalizations.of(context)!.manual_privacyExportSubtitle,
      icon: Icons.download_outlined,
      category: 'Your data',
      order: 5,
      contents: [
        ManualContent(
          id: 'privacy_export_how',
          title: AppLocalizations.of(context)!.manual_privacyExportHowTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_privacyExportHowContent,
        ),
        ManualContent(
          id: 'privacy_export_includes',
          title: AppLocalizations.of(context)!.manual_privacyExportIncludesTitle,
          numberPrefix: '2',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_privacyExportIncludesBullet1,
            AppLocalizations.of(context)!.manual_privacyExportIncludesBullet2,
            AppLocalizations.of(context)!.manual_privacyExportIncludesBullet3,
          ],
        ),
        ManualContent(
          id: 'privacy_export_never',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_privacyExportNeverContent,
          type: ManualContentType.important,
        ),
        ManualContent(
          id: 'privacy_export_limits',
          title: AppLocalizations.of(context)!.manual_privacyExportLimitsTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_privacyExportLimitsContent,
        ),
        ManualContent(
          id: 'privacy_export_past_stories',
          title: AppLocalizations.of(context)!.manual_privacyExportPastStoriesTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_privacyExportPastStoriesContent,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
    FAQModel(
      id: 'faq_privacy_seen_default',
      question: AppLocalizations.of(context)!.manual_faqPrivacySeenDefaultQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqPrivacySeenDefaultAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryPrivacy,
      order: 1,
    ),
    FAQModel(
      id: 'faq_privacy_export_ended',
      question: AppLocalizations.of(context)!.manual_faqPrivacyExportEndedQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqPrivacyExportEndedAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryYourData,
      order: 2,
    ),
    FAQModel(
      id: 'faq_privacy_delete_account',
      question: AppLocalizations.of(context)!.manual_faqPrivacyDeleteAccountQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqPrivacyDeleteAccountAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryYourData,
      order: 3,
    ),
  ];
}
