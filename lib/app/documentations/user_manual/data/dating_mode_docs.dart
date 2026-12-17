// lib/app/documentations/user_manual/data/dating_mode_docs.dart
//
// Dating (Spec 2, docs/superpowers/specs/2026-10-24-dating-mode-design.md).
// Listed only while flow_signin_v2, flow_paths_v2 and dating_mode_enabled
// are on (DocumentationRegistry). Healing never decides when someone can
// date (§2.1); nothing here says otherwise.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class DatingModeDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_datingModeTitle;

  @override
  String get id => 'datingMode';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_datingModeSubtitle;

  @override
  IconData get icon => Icons.favorite_border;

  @override
  int get order => 21;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'dating_what_it_is',
      title: AppLocalizations.of(context)!.manual_datingWhatItIsTitle,
      subtitle: AppLocalizations.of(context)!.manual_datingWhatItIsSubtitle,
      icon: Icons.favorite_border,
      category: 'Dating',
      order: 1,
      contents: [
        ManualContent(
          id: 'dating_intro',
          title: AppLocalizations.of(context)!.manual_datingIntroTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_datingIntroContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'dating_not_prediction',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_datingNotPredictionContent,
          type: ManualContentType.important,
        ),
        ManualContent(
          id: 'dating_who',
          title: AppLocalizations.of(context)!.manual_datingWhoTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_datingWhoContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'dating_inputs',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_datingInputsContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'dating_setup',
      title: AppLocalizations.of(context)!.manual_datingSetupTitle,
      subtitle: AppLocalizations.of(context)!.manual_datingSetupSubtitle,
      icon: Icons.checklist_outlined,
      category: 'Dating',
      order: 2,
      contents: [
        ManualContent(
          id: 'dating_setup_steps',
          title: AppLocalizations.of(context)!.manual_datingSetupStepsTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_datingSetupStepsContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'dating_setup_private',
          title: AppLocalizations.of(context)!.manual_datingSetupPrivateTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_datingSetupPrivateContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'dating_setup_photos',
          title: AppLocalizations.of(context)!.manual_datingSetupPhotosTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_datingSetupPhotosContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'dating_setup_verify',
          title: AppLocalizations.of(context)!.manual_datingSetupVerifyTitle,
          numberPrefix: '4',
          content:
              // Spec 2 W4a Task 4 (carry 4): what W4a builds (§3.3.2, §3.3.3;
              // R-9, R-12, R-13). "Keeps only whether the check passed" holds
              // only with the vendors' deletion terms: owner gate R-22 (DPIA).
              AppLocalizations.of(context)!.manual_datingSetupVerifyContent,
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'dating_interest',
      title: AppLocalizations.of(context)!.manual_datingInterestTitle,
      subtitle: AppLocalizations.of(context)!.manual_datingInterestSubtitle,
      icon: Icons.thumb_up_alt_outlined,
      category: 'Dating',
      order: 3,
      contents: [
        ManualContent(
          id: 'dating_double_opt_in',
          title: AppLocalizations.of(context)!.manual_datingDoubleOptInTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_datingDoubleOptInContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'dating_former_partner',
          title: AppLocalizations.of(context)!.manual_datingFormerPartnerTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_datingFormerPartnerContent,
          type: ManualContentType.text,
        ),
        // Spec 2 W5c (§3.12; carry 15): the list and other countries.
        ManualContent(
          id: 'dating_never_introduce',
          title: AppLocalizations.of(context)!.manual_datingNeverIntroduceTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_datingNeverIntroduceContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'dating_other_countries',
          title: AppLocalizations.of(context)!.manual_datingOtherCountriesTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_datingOtherCountriesContent,
          type: ManualContentType.text,
        ),
        // Spec 2 W6a (§3.6, §6.1): the chat.
        ManualContent(
          id: 'dating_chat',
          title: AppLocalizations.of(context)!.manual_datingChatTitle,
          numberPrefix: '5',
          content:
              AppLocalizations.of(context)!.manual_datingChatContent,
          type: ManualContentType.text,
        ),
        // Spec 2 W6c (§3.6): the guided start, the meeting kit, the check-in.
        ManualContent(
          id: 'dating_meet',
          title: AppLocalizations.of(context)!.manual_datingMeetTitle,
          numberPrefix: '6',
          content:
              AppLocalizations.of(context)!.manual_datingMeetContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'dating_money',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_datingMoneyContent,
          type: ManualContentType.warning,
        ),
        // Spec 2 W7a (§3.7, §6.2, §6.3): reporting, and restrictions.
        ManualContent(
          id: 'dating_report',
          title: AppLocalizations.of(context)!.manual_datingReportTitle,
          numberPrefix: '7',
          content:
              AppLocalizations.of(context)!.manual_datingReportContent,
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'dating_privacy_on_phone',
      title: AppLocalizations.of(context)!.manual_datingPrivacyOnPhoneTitle,
      subtitle: AppLocalizations.of(context)!.manual_datingPrivacyOnPhoneSubtitle,
      icon: Icons.lock_outline,
      category: 'Dating',
      order: 4,
      contents: [
        ManualContent(
          id: 'dating_notifications',
          title: AppLocalizations.of(context)!.manual_datingNotificationsTitle,
          numberPrefix: '1',
          content:
              // Spec 2 W6c Task 10: the check-in you asked for opens itself.
              AppLocalizations.of(context)!.manual_datingNotificationsContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'dating_lock',
          title: AppLocalizations.of(context)!.manual_datingLockTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_datingLockContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'dating_new_phone',
          title: AppLocalizations.of(context)!.manual_datingNewPhoneTitle,
          numberPrefix: '3',
          content:
              // Spec 2 W4b Task 7 (§3.3.4; R-14, R-15, R-32; T5 C-1; T6
              // I-4, M-5; fix round 1 M-6: an iOS reinstall keeps the
              // install id): the re-check, Start again, the kept list, and
              // a phone that can't be checked.
              AppLocalizations.of(context)!.manual_datingNewPhoneContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'dating_screen',
          title: AppLocalizations.of(context)!.manual_datingScreenTitle,
          numberPrefix: '4',
          content:
              // Spec 2 W8a (§6.7; Plan copy): the screen protection and
              // what quick exit keeps.
              AppLocalizations.of(context)!.manual_datingScreenContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'dating_app_icon',
          title: AppLocalizations.of(context)!.manual_datingAppIconTitle,
          numberPrefix: '5',
          content:
              // Spec 2 W8b (§6.7; R-80; Plan copy): Settings' row and
              // Dating settings' open the same page.
              AppLocalizations.of(context)!.manual_datingAppIconContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'dating_away',
          title: AppLocalizations.of(context)!.manual_datingAwayTitle,
          numberPrefix: '6',
          content:
              // Spec 2 W8b (§2.5, §3.11; Task 7 fix round 1 R-T7-14; Plan
              // copy): the note and its choices live only on their own page.
              AppLocalizations.of(context)!.manual_datingAwayContent,
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'dating_control',
      title: AppLocalizations.of(context)!.manual_datingControlTitle,
      subtitle: AppLocalizations.of(context)!.manual_datingControlSubtitle,
      icon: Icons.pause_circle_outline,
      category: 'Dating',
      order: 5,
      contents: [
        ManualContent(
          id: 'dating_pause',
          title: AppLocalizations.of(context)!.manual_datingPauseTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_datingPauseContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'dating_leave',
          title: AppLocalizations.of(context)!.manual_datingLeaveTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_datingLeaveContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'dating_not_auto_relationship',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_datingNotAutoRelationshipContent,
          type: ManualContentType.important,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_dating_when_available',
        question: AppLocalizations.of(context)!.manual_faqDatingWhenAvailableQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqDatingWhenAvailableAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryDating,
        order: 1,
      ),
      FAQModel(
        id: 'faq_dating_swipe',
        question: AppLocalizations.of(context)!.manual_faqDatingSwipeQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqDatingSwipeAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryDating,
        order: 2,
      ),
      FAQModel(
        id: 'faq_dating_not_open',
        question: AppLocalizations.of(context)!.manual_faqDatingNotOpenQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqDatingNotOpenAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryDating,
        order: 3,
      ),
      FAQModel(
        id: 'faq_dating_rejection_visible',
        question: AppLocalizations.of(context)!.manual_faqDatingRejectionVisibleQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqDatingRejectionVisibleAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryDating,
        order: 4,
      ),
      FAQModel(
        id: 'faq_dating_who_sees',
        question: AppLocalizations.of(context)!.manual_faqDatingWhoSeesQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqDatingWhoSeesAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryDating,
        order: 5,
      ),
      FAQModel(
        id: 'faq_dating_money_request',
        question: AppLocalizations.of(context)!.manual_faqDatingMoneyRequestQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqDatingMoneyRequestAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryDating,
        order: 6,
      ),
      FAQModel(
        id: 'faq_dating_leave',
        question: AppLocalizations.of(context)!.manual_faqDatingLeaveQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqDatingLeaveAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryDating,
        order: 7,
      ),
    ];
  }
}
