// lib/app/documentations/user_manual/data/attachment_style_quiz_docs.dart
//
// Documents the Attachment Style Quiz. Sourced from
// lib/architecture/ATTACHMENT_STYLE_QUIZ.md.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/data/attachment_styles_docs.dart'
    show attachmentStylesDocsId;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class AttachmentStyleQuizDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_attachmentStyleQuizTitle;

  @override
  String get id => 'attachmentStyleQuiz';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_attachmentStyleQuizSubtitle;

  @override
  IconData get icon => Icons.psychology_alt_outlined;

  @override
  int get order => 9;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'attach_what_it_is',
      title: AppLocalizations.of(context)!.manual_attachWhatItIsTitle,
      subtitle: AppLocalizations.of(context)!.manual_attachWhatItIsSubtitle,
      icon: Icons.psychology_alt_outlined,
      category: 'Attachment Quiz',
      order: 1,
      contents: [
        ManualContent(
          id: 'attach_intro',
          title: AppLocalizations.of(context)!.manual_attachIntroTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_attachIntroContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'attach_not_fixed',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_attachNotFixedContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'attach_result',
      title: AppLocalizations.of(context)!.manual_attachResultTitle,
      subtitle: AppLocalizations.of(context)!.manual_attachResultSubtitle,
      icon: Icons.insights_outlined,
      category: 'Attachment Quiz',
      order: 2,
      contents: [
        ManualContent(
          id: 'attach_result_shows',
          title: AppLocalizations.of(context)!.manual_attachResultShowsTitle,
          content:
              AppLocalizations.of(context)!.manual_attachResultShowsContentUpdated,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'attach_no_bad_words',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_attachNoBadWordsContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'attach_privacy',
      title: AppLocalizations.of(context)!.manual_attachPrivacyTitle,
      subtitle: AppLocalizations.of(context)!.manual_attachPrivacySubtitle,
      icon: Icons.lock_outline,
      category: 'Attachment Quiz',
      order: 3,
      contents: [
        ManualContent(
          id: 'attach_private_default',
          title: AppLocalizations.of(context)!.manual_attachPrivateDefaultTitle,
          // An attachment result can't be shared (Spec 5, F9 (3)); the
          // old line offered sharing (corrected 2026-12-17).
          content:
              AppLocalizations.of(context)!.manual_attachPrivateDefaultContentUpdated,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'attach_learn_more',
      title: AppLocalizations.of(context)!.commonLearnMore,
      subtitle: AppLocalizations.of(context)!.manual_attachLearnMoreSubtitle,
      icon: Icons.menu_book_outlined,
      category: 'Attachment Quiz',
      order: 4,
      contents: [
        ManualContent(
          id: 'attach_link_styles',
          title: '',
          content: AppLocalizations.of(context)!.manual_attachLinkStylesContent,
          type: ManualContentType.link,
          linkedModuleId: attachmentStylesDocsId,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_attach_permanent',
        question: AppLocalizations.of(context)!.manual_faqAttachPermanentQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqAttachPermanentAnswer,
        category: 'Attachment Quiz',
        order: 1,
      ),
      FAQModel(
        id: 'faq_attach_partner_sees',
        question: AppLocalizations.of(context)!.manual_faqAttachPartnerSeesQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqAttachPartnerSeesAnswerUpdated,
        category: 'Attachment Quiz',
        order: 2,
      ),
      FAQModel(
        id: 'faq_attach_retake',
        question: AppLocalizations.of(context)!.manual_faqAttachRetakeQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqAttachRetakeAnswerUpdated,
        category: 'Attachment Quiz',
        order: 3,
      ),
      FAQModel(
        id: 'faq_attach_diagnosis',
        question: AppLocalizations.of(context)!.manual_faqAttachDiagnosisQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqAttachDiagnosisAnswer,
        category: 'Attachment Quiz',
        order: 4,
      ),
    ];
  }
}
