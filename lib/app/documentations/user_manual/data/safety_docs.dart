// lib/app/documentations/user_manual/data/safety_docs.dart
//
// Documents the Safety System — Support Resources and Quick Exit. Sourced
// from lib/architecture/SAFETY_SYSTEM_SPEC.md. This is the most safety-
// critical doc in the registry: every claim here is checked against the
// spec's own "permanent invariants" (§1.2) so nothing here overstates what
// the system actually does.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class SafetyDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_safetyTitle;

  @override
  String get id => 'safety';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_safetySubtitle;

  @override
  IconData get icon => Icons.shield_outlined;

  @override
  int get order => 2;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'safety_what_it_is',
      title: AppLocalizations.of(context)!.manual_safetyWhatItIsTitle,
      subtitle: AppLocalizations.of(context)!.manual_safetyWhatItIsSubtitle,
      icon: Icons.shield_outlined,
      category: 'Safety',
      order: 1,
      contents: [
        ManualContent(
          id: 'safety_intro',
          title: AppLocalizations.of(context)!.manual_safetyIntroTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_safetyIntroContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'safety_honest_limits',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_safetyHonestLimitsContent,
          type: ManualContentType.important,
        ),
        ManualContent(
          id: 'safety_recipient_only',
          title: AppLocalizations.of(context)!.manual_safetyRecipientOnlyTitle,
          content:
              AppLocalizations.of(context)!.manual_safetyRecipientOnlyContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'safety_no_punishment',
      title: AppLocalizations.of(context)!.manual_safetyNoPunishmentTitle,
      subtitle: AppLocalizations.of(context)!.manual_safetyNoPunishmentSubtitle,
      icon: Icons.block_flipped,
      category: 'Safety',
      order: 2,
      contents: [
        ManualContent(
          id: 'safety_no_action_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_safetyNoActionListBullet1,
            AppLocalizations.of(context)!.manual_safetyNoActionListBullet2,
            AppLocalizations.of(context)!.manual_safetyNoActionListBullet3,
            AppLocalizations.of(context)!.manual_safetyNoActionListBullet4,
            AppLocalizations.of(context)!.manual_safetyNoActionListBullet5,
          ],
        ),
        ManualContent(
          id: 'safety_free_access',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_safetyFreeAccessContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'safety_resources_screen',
      title: AppLocalizations.of(context)!.manual_safetyResourcesScreenTitle,
      subtitle: AppLocalizations.of(context)!.manual_safetyResourcesScreenSubtitle,
      icon: Icons.support_outlined,
      category: 'Safety',
      order: 3,
      contents: [
        ManualContent(
          id: 'safety_manual_access',
          title: AppLocalizations.of(context)!.manual_safetyManualAccessTitle,
          content:
              AppLocalizations.of(context)!.manual_safetyManualAccessContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'safety_calling_confirm',
          title: AppLocalizations.of(context)!.manual_safetyCallingConfirmTitle,
          content:
              AppLocalizations.of(context)!.manual_safetyCallingConfirmContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
        // Spec 1 W7a: only while Support resources v2 is on.
        if (DocumentationRegistry.passageVisible(
          'supportResourcesV2',
          documentationFlagsOf(context),
        ))
          ManualContent(
            id: 'safety_resources_by_country',
            title: AppLocalizations.of(context)!.manual_safetyResourcesByCountryTitle,
            content:
                AppLocalizations.of(context)!.manual_safetyResourcesByCountryContent,
            numberPrefix: '3',
            type: ManualContentType.text,
          ),
        ManualContent(
          id: 'safety_no_erase_claim',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_safetyNoEraseClaimContent,
          type: ManualContentType.warning,
        ),
      ],
    ),
    ManualSection(
      id: 'safety_quick_exit',
      title: AppLocalizations.of(context)!.manual_safetyQuickExitTitle,
      subtitle: AppLocalizations.of(context)!.manual_safetyQuickExitSubtitle,
      icon: Icons.exit_to_app,
      category: 'Safety',
      order: 4,
      contents: [
        ManualContent(
          id: 'safety_quick_exit_how',
          title: AppLocalizations.of(context)!.manual_safetyQuickExitHowTitle,
          content:
              AppLocalizations.of(context)!.manual_safetyQuickExitHowContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'safety_quick_exit_button',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_safetyQuickExitButtonContent,
          type: ManualContentType.tip,
        ),
        ManualContent(
          id: 'safety_pin',
          title: AppLocalizations.of(context)!.manual_safetyPinTitle,
          content:
              AppLocalizations.of(context)!.manual_safetyPinContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'safety_quick_exit_clears',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_safetyQuickExitClearsContent,
          type: ManualContentType.tip,
        ),
        ManualContent(
          id: 'safety_app_switcher',
          title: AppLocalizations.of(context)!.manual_safetyAppSwitcherTitle,
          content:
              AppLocalizations.of(context)!.manual_safetyAppSwitcherContent,
          numberPrefix: '3',
          type: ManualContentType.text,
        ),
        // Spec 2 W8b (R-80; Plan copy): only while Settings shows the row.
        if (DocumentationRegistry.passageVisible(
          'appIcon',
          documentationFlagsOf(context),
        ))
          ManualContent(
            id: 'safety_app_icon',
            title: AppLocalizations.of(context)!.manual_safetyAppIconTitle,
            content:
                AppLocalizations.of(context)!.manual_safetyAppIconContent,
            numberPrefix: '4',
            type: ManualContentType.text,
          ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_safety_partner_notified',
        question:
            AppLocalizations.of(context)!.manual_faqSafetyPartnerNotifiedQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqSafetyPartnerNotifiedAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategorySafety,
        order: 1,
      ),
      FAQModel(
        id: 'faq_safety_action_taken',
        question:
            AppLocalizations.of(context)!.manual_faqSafetyActionTakenQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqSafetyActionTakenAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategorySafety,
        order: 2,
      ),
      FAQModel(
        id: 'faq_safety_guarantee',
        question: AppLocalizations.of(context)!.manual_faqSafetyGuaranteeQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqSafetyGuaranteeAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategorySafety,
        order: 3,
      ),
      FAQModel(
        id: 'faq_safety_access_anytime',
        question:
            AppLocalizations.of(context)!.manual_faqSafetyAccessAnytimeQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqSafetyAccessAnytimeAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategorySafety,
        order: 4,
      ),
      FAQModel(
        id: 'faq_safety_dismiss_effect',
        question:
            AppLocalizations.of(context)!.manual_faqSafetyDismissEffectQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqSafetyDismissEffectAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategorySafety,
        order: 5,
      ),
      FAQModel(
        id: 'faq_safety_quick_exit_pin',
        question: AppLocalizations.of(context)!.manual_faqSafetyQuickExitPinQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqSafetyQuickExitPinAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategorySafety,
        order: 6,
      ),
      FAQModel(
        id: 'faq_safety_erase_history',
        question: AppLocalizations.of(context)!.manual_faqSafetyEraseHistoryQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqSafetyEraseHistoryAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategorySafety,
        order: 7,
      ),
      FAQModel(
        id: 'faq_safety_signed_in',
        question: AppLocalizations.of(context)!.manual_faqSafetySignedInQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqSafetySignedInAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategorySafety,
        order: 8,
      ),
    ];
  }
}
