// lib/app/documentations/user_manual/data/attachment_styles_docs.dart
//
// "Attachment styles, a deep dive" (owner 2026-12-17): most people don't
// know what attachment styles are, so the attachment result teaches them,
// as a guide so it has FAQs and can be found again in the manual. The text
// is the owner-approved
// docs/superpowers/specs/2026-12-17-attachment-deep-dive-copy.md; every
// factual line traces to
// docs/superpowers/research/2026-12-17-attachment-education/sources.md
// (section numbers in the comments). "For example" lines are illustrative,
// not sourced. Plain text and bullets only (owner: boxes are hard to
// read). Clinician review before launch.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// The guide's id, for the result's link and the quiz guide's.
const attachmentStylesDocsId = 'attachmentStyles';

const _category = 'Attachment styles';

ManualContent _p(String id, String content, {String title = ''}) =>
    ManualContent(id: id, title: title, content: content);

ManualContent _example(String id, String content) =>
    ManualContent(id: id, title: '', content: content);

class AttachmentStylesDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_attachmentStylesTitle;

  @override
  String get id => attachmentStylesDocsId;

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_attachmentStylesSubtitle;

  @override
  IconData get icon => Icons.all_inclusive;

  @override
  int get order => 10;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    // [1.1, 1.2, 2.1]
    ManualSection(
      id: 'attach_styles_what',
      title: AppLocalizations.of(context)!.manual_attachStylesWhatTitle,
      subtitle: AppLocalizations.of(context)!.manual_attachStylesWhatSubtitle,
      icon: Icons.favorite_border,
      category: _category,
      order: 1,
      contents: [
        _p(
          'attach_styles_what_bond',
          AppLocalizations.of(context)!.manual_attachStylesWhatBond,
        ),
        _p(
          'attach_styles_what_models',
          AppLocalizations.of(context)!.manual_attachStylesWhatModels,
        ),
        _p(
          'attach_styles_what_history',
          AppLocalizations.of(context)!.manual_attachStylesWhatHistory,
        ),
      ],
    ),
    // [2.3, 3]
    ManualSection(
      id: 'attach_styles_measures',
      title: AppLocalizations.of(context)!.manual_attachStylesMeasuresTitle,
      subtitle: AppLocalizations.of(context)!.manual_attachStylesMeasuresSubtitle,
      icon: Icons.tune,
      category: _category,
      order: 2,
      contents: [
        _p(
          'attach_styles_measures_scales',
          AppLocalizations.of(context)!.manual_attachStylesMeasuresScales,
        ),
        ManualContent(
          id: 'attach_styles_measures_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_attachStylesMeasuresListBullet1,
            AppLocalizations.of(context)!.manual_attachStylesMeasuresListBullet2,
          ],
        ),
        _p(
          'attach_styles_measures_corners',
          AppLocalizations.of(context)!.manual_attachStylesMeasuresCorners,
        ),
      ],
    ),
    ManualSection(
      id: 'attach_styles_four',
      title: AppLocalizations.of(context)!.manual_attachStylesFourTitle,
      subtitle: AppLocalizations.of(context)!.manual_attachStylesFourSubtitle,
      icon: Icons.grid_view_outlined,
      category: _category,
      order: 3,
      contents: [
        // [4.1]
        _p(
          'attach_styles_secure',
          AppLocalizations.of(context)!.manual_attachStylesSecure,
          title: AppLocalizations.of(context)!.quiz_attachmentName_secure,
        ),
        _example(
          'attach_styles_secure_example',
          AppLocalizations.of(context)!.manual_attachStylesSecureExample,
        ),
        // [4.2]
        _p(
          'attach_styles_anxious',
          AppLocalizations.of(context)!.manual_attachStylesAnxious,
          title: AppLocalizations.of(context)!.manual_attachStylesAnxiousTitle,
        ),
        _example(
          'attach_styles_anxious_example',
          AppLocalizations.of(context)!.manual_attachStylesAnxiousExample,
        ),
        // [4.3]
        _p(
          'attach_styles_avoidant',
          AppLocalizations.of(context)!.manual_attachStylesAvoidant,
          title: AppLocalizations.of(context)!.manual_attachStylesAvoidantTitle,
        ),
        _example(
          'attach_styles_avoidant_example',
          AppLocalizations.of(context)!.manual_attachStylesAvoidantExample,
        ),
        // [4.4, 8.4]
        _p(
          'attach_styles_fearful',
          AppLocalizations.of(context)!.manual_attachStylesFearful,
          title: AppLocalizations.of(context)!.quiz_attachmentName_fearful,
        ),
        _example(
          'attach_styles_fearful_example',
          AppLocalizations.of(context)!.manual_attachStylesFearfulExample,
        ),
      ],
    ),
    // [4.5]
    ManualSection(
      id: 'attach_styles_common',
      title: AppLocalizations.of(context)!.manual_attachStylesCommonTitle,
      subtitle: AppLocalizations.of(context)!.manual_attachStylesCommonSubtitle,
      icon: Icons.bar_chart,
      category: _category,
      order: 4,
      contents: [
        _p(
          'attach_styles_common_numbers',
          AppLocalizations.of(context)!.manual_attachStylesCommonNumbers,
        ),
      ],
    ),
    // [5]
    ManualSection(
      id: 'attach_styles_change',
      title: AppLocalizations.of(context)!.manual_attachStylesChangeTitle,
      subtitle: AppLocalizations.of(context)!.manual_attachStylesChangeSubtitle,
      icon: Icons.trending_up,
      category: _category,
      order: 5,
      contents: [
        _p(
          'attach_styles_change_intro',
          AppLocalizations.of(context)!.manual_attachStylesChangeIntro,
        ),
        ManualContent(
          id: 'attach_styles_change_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_attachStylesChangeListBullet1,
            AppLocalizations.of(context)!.manual_attachStylesChangeListBullet2,
            AppLocalizations.of(context)!.manual_attachStylesChangeListBullet3,
            AppLocalizations.of(context)!.manual_attachStylesChangeListBullet4,
          ],
        ),
      ],
    ),
    // [4.6, 6]
    ManualSection(
      id: 'attach_styles_pairings',
      title: AppLocalizations.of(context)!.manual_attachStylesPairingsTitle,
      subtitle: AppLocalizations.of(context)!.manual_attachStylesPairingsSubtitle,
      icon: Icons.people_outline,
      category: _category,
      order: 6,
      contents: [
        _p(
          'attach_styles_pairings_intro',
          AppLocalizations.of(context)!.manual_attachStylesPairingsIntro,
        ),
        // [6.1]
        _p(
          'attach_styles_secure_secure',
          AppLocalizations.of(context)!.manual_attachStylesSecureSecure,
          title: AppLocalizations.of(context)!.manual_attachStylesSecureSecureTitle,
        ),
        _example(
          'attach_styles_secure_secure_example',
          AppLocalizations.of(context)!.manual_attachStylesSecureSecureExample,
        ),
        // [6.2]
        _p(
          'attach_styles_secure_anxious',
          AppLocalizations.of(context)!.manual_attachStylesSecureAnxious,
          title: AppLocalizations.of(context)!.manual_attachStylesSecureAnxiousTitle,
        ),
        _example(
          'attach_styles_secure_anxious_example',
          AppLocalizations.of(context)!.manual_attachStylesSecureAnxiousExample,
        ),
        _p(
          'attach_styles_secure_avoidant',
          AppLocalizations.of(context)!.manual_attachStylesSecureAvoidant,
          title: AppLocalizations.of(context)!.manual_attachStylesSecureAvoidantTitle,
        ),
        _example(
          'attach_styles_secure_avoidant_example',
          AppLocalizations.of(context)!.manual_attachStylesSecureAvoidantExample,
        ),
        // [6.3]
        _p(
          'attach_styles_anxious_avoidant',
          AppLocalizations.of(context)!.manual_attachStylesAnxiousAvoidant,
          title: AppLocalizations.of(context)!.manual_attachStylesAnxiousAvoidantTitle,
        ),
        _example(
          'attach_styles_anxious_avoidant_example',
          AppLocalizations.of(context)!.manual_attachStylesAnxiousAvoidantExample,
        ),
        // [6.4]
        _p(
          'attach_styles_anxious_anxious',
          AppLocalizations.of(context)!.manual_attachStylesAnxiousAnxious,
          title: AppLocalizations.of(context)!.manual_attachStylesAnxiousAnxiousTitle,
        ),
        // [6.5]
        _p(
          'attach_styles_avoidant_avoidant',
          AppLocalizations.of(context)!.manual_attachStylesAvoidantAvoidant,
          title: AppLocalizations.of(context)!.manual_attachStylesAvoidantAvoidantTitle,
        ),
        // [6.6]
        _p(
          'attach_styles_pursue_withdraw',
          AppLocalizations.of(context)!.manual_attachStylesPursueWithdraw,
          title: AppLocalizations.of(context)!.quiz_deepDive_between_pairing1_heading,
        ),
        _example(
          'attach_styles_pursue_withdraw_example',
          AppLocalizations.of(context)!.manual_attachStylesPursueWithdrawExample,
        ),
      ],
    ),
    // [8]
    ManualSection(
      id: 'attach_styles_not',
      title: AppLocalizations.of(context)!.manual_attachStylesNotTitle,
      subtitle: AppLocalizations.of(context)!.manual_attachStylesNotSubtitle,
      icon: Icons.info_outline,
      category: _category,
      order: 7,
      contents: [
        ManualContent(
          id: 'attach_styles_not_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_attachStylesNotListBullet1,
            AppLocalizations.of(context)!.manual_attachStylesNotListBullet2,
            AppLocalizations.of(context)!.manual_attachStylesNotListBullet3,
          ],
        ),
        // A related topic opens in place: the Safety guide (owner
        // 2026-12-17).
        ManualContent(
          id: 'attach_styles_not_safety',
          title: '',
          content: AppLocalizations.of(context)!.manual_attachStylesNotSafetyContent,
          type: ManualContentType.link,
          linkedModuleId: 'safety',
        ),
      ],
    ),
    ManualSection(
      id: 'attach_styles_sources',
      title: AppLocalizations.of(context)!.manual_attachStylesSourcesTitle,
      subtitle: AppLocalizations.of(context)!.manual_attachStylesSourcesSubtitle,
      icon: Icons.menu_book_outlined,
      category: _category,
      order: 8,
      contents: [
        ManualContent(
          id: 'attach_styles_sources_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_attachStylesSourcesListBullet1,
            AppLocalizations.of(context)!.manual_attachStylesSourcesListBullet2,
            AppLocalizations.of(context)!.manual_attachStylesSourcesListBullet3,
            AppLocalizations.of(context)!.manual_attachStylesSourcesListBullet4,
            AppLocalizations.of(context)!.manual_attachStylesSourcesListBullet5,
            AppLocalizations.of(context)!.manual_attachStylesSourcesListBullet6,
            AppLocalizations.of(context)!.manual_attachStylesSourcesListBullet7,
            AppLocalizations.of(context)!.manual_attachStylesSourcesListBullet8,
            AppLocalizations.of(context)!.manual_attachStylesSourcesListBullet9,
            AppLocalizations.of(context)!.manual_attachStylesSourcesListBullet10,
            AppLocalizations.of(context)!.manual_attachStylesSourcesListBullet11,
            AppLocalizations.of(context)!.manual_attachStylesSourcesListBullet12,
            AppLocalizations.of(context)!.manual_attachStylesSourcesListBullet13,
            AppLocalizations.of(context)!.manual_attachStylesSourcesListBullet14,
            AppLocalizations.of(context)!.manual_attachStylesSourcesListBullet15,
            AppLocalizations.of(context)!.manual_attachStylesSourcesListBullet16,
            AppLocalizations.of(context)!.manual_attachStylesSourcesListBullet17,
          ],
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
    // [3]
    FAQModel(
      id: 'faq_attach_styles_leaning',
      question: AppLocalizations.of(context)!.manual_faqAttachStylesLeaningQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqAttachStylesLeaningAnswer,
      category: _category,
      order: 1,
    ),
    // [4.1, 4.6, 8.1]
    FAQModel(
      id: 'faq_attach_styles_better',
      question: AppLocalizations.of(context)!.manual_faqAttachStylesBetterQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqAttachStylesBetterAnswer,
      category: _category,
      order: 2,
    ),
    // [8.2]
    FAQModel(
      id: 'faq_attach_styles_people',
      question: AppLocalizations.of(context)!.manual_faqAttachStylesPeopleQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqAttachStylesPeopleAnswer,
      category: _category,
      order: 3,
    ),
    // [6, 6.3]
    FAQModel(
      id: 'faq_attach_styles_fail',
      question: AppLocalizations.of(context)!.manual_faqAttachStylesFailQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqAttachStylesFailAnswer,
      category: _category,
      order: 4,
    ),
    // [5.1, 8.4]
    FAQModel(
      id: 'faq_attach_styles_childhood',
      question: AppLocalizations.of(context)!.manual_faqAttachStylesChildhoodQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqAttachStylesChildhoodAnswer,
      category: _category,
      order: 5,
    ),
    // [5.4, 6.2]
    FAQModel(
      id: 'faq_attach_styles_partner',
      question: AppLocalizations.of(context)!.manual_faqAttachStylesPartnerQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqAttachStylesPartnerAnswer,
      category: _category,
      order: 6,
    ),
    // [1.3]
    FAQModel(
      id: 'faq_attach_styles_disorganised',
      question: AppLocalizations.of(context)!.quiz_deepDive_fearful_faq2_question,
      answer:
          AppLocalizations.of(context)!.manual_faqAttachStylesDisorganisedAnswer,
      category: _category,
      order: 7,
    ),
    // [8.3]
    FAQModel(
      id: 'faq_attach_styles_control',
      question: AppLocalizations.of(context)!.quiz_deepDive_controlFaq_faq1_question,
      answer:
          AppLocalizations.of(context)!.manual_faqAttachStylesControlAnswer,
      category: _category,
      order: 8,
    ),
    // [8.1]
    FAQModel(
      id: 'faq_attach_styles_diagnosis',
      question: AppLocalizations.of(context)!.manual_faqAttachStylesDiagnosisQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqAttachStylesDiagnosisAnswer,
      category: _category,
      order: 9,
    ),
  ];
}
