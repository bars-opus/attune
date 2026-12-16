// lib/app/documentations/user_manual/data/conflict_translator_docs.dart
//
// Documents the Conflict Translator ("Help me say this"). Sourced from
// lib/architecture/CONFLICT_TRANSLATOR.md.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class ConflictTranslatorDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_conflictTranslatorTitle;

  @override
  String get id => 'conflictTranslator';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_conflictTranslatorSubtitle;

  @override
  IconData get icon => Icons.translate_outlined;

  @override
  int get order => 7;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'ct_what_it_is',
      title: AppLocalizations.of(context)!.manual_ctWhatItIsTitle,
      subtitle: AppLocalizations.of(context)!.manual_ctWhatItIsSubtitle,
      icon: Icons.translate_outlined,
      category: 'Conflict Translator',
      order: 1,
      contents: [
        ManualContent(
          id: 'ct_intro',
          title: AppLocalizations.of(context)!.manual_ctIntroTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_ctIntroContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'ct_pull_only',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_ctPullOnlyContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'ct_using',
      title: AppLocalizations.of(context)!.manual_ctUsingTitle,
      subtitle: AppLocalizations.of(context)!.manual_ctUsingSubtitle,
      icon: Icons.compare_arrows,
      category: 'Conflict Translator',
      order: 2,
      contents: [
        ManualContent(
          id: 'ct_sheet',
          title: AppLocalizations.of(context)!.manual_ctSheetTitle,
          content:
              AppLocalizations.of(context)!.manual_ctSheetContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'ct_choices',
          title: AppLocalizations.of(context)!.manual_ctChoicesTitle,
          content: '',
          numberPrefix: '2',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_ctChoicesBullet1,
            AppLocalizations.of(context)!.manual_ctChoicesBullet2,
            AppLocalizations.of(context)!.manual_ctChoicesBullet3,
          ],
        ),
        ManualContent(
          id: 'ct_register',
          title: AppLocalizations.of(context)!.manual_ctRegisterTitle,
          content:
              AppLocalizations.of(context)!.manual_ctRegisterContent,
          numberPrefix: '3',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'ct_low_confidence',
          title: AppLocalizations.of(context)!.manual_ctLowConfidenceTitle,
          content:
              AppLocalizations.of(context)!.manual_ctLowConfidenceContent,
          numberPrefix: '4',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'ct_privacy',
      title: AppLocalizations.of(context)!.manual_ctPrivacyTitle,
      subtitle: AppLocalizations.of(context)!.manual_ctPrivacySubtitle,
      icon: Icons.visibility_off_outlined,
      category: 'Conflict Translator',
      order: 3,
      contents: [
        ManualContent(
          id: 'ct_recipient_unaware',
          title: AppLocalizations.of(context)!.manual_ctRecipientUnawareTitle,
          content:
              AppLocalizations.of(context)!.manual_ctRecipientUnawareContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'ct_only_message',
          title: AppLocalizations.of(context)!.manual_ctOnlyMessageTitle,
          content:
              AppLocalizations.of(context)!.manual_ctOnlyMessageContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'ct_support_instead',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_ctSupportInsteadContent,
          type: ManualContentType.important,
        ),
        ManualContent(
          id: 'ct_no_record',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_ctNoRecordContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'ct_meaning',
      title: AppLocalizations.of(context)!.manual_ctMeaningTitle,
      subtitle: AppLocalizations.of(context)!.manual_ctMeaningSubtitle,
      icon: Icons.record_voice_over_outlined,
      category: 'Conflict Translator',
      order: 4,
      contents: [
        ManualContent(
          id: 'ct_preserves_meaning',
          title: AppLocalizations.of(context)!.manual_ctPreservesMeaningTitle,
          content:
              AppLocalizations.of(context)!.manual_ctPreservesMeaningContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_ct_partner_knows',
        question: AppLocalizations.of(context)!.manual_faqCtPartnerKnowsQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqCtPartnerKnowsAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryConflictTranslator,
        order: 1,
      ),
      FAQModel(
        id: 'faq_ct_automatic',
        question: AppLocalizations.of(context)!.manual_faqCtAutomaticQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqCtAutomaticAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryConflictTranslator,
        order: 2,
      ),
      FAQModel(
        id: 'faq_ct_multiple_options',
        question: AppLocalizations.of(context)!.manual_faqCtMultipleOptionsQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqCtMultipleOptionsAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryConflictTranslator,
        order: 3,
      ),
      FAQModel(
        id: 'faq_ct_soften_concern',
        question: AppLocalizations.of(context)!.manual_faqCtSoftenConcernQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqCtSoftenConcernAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryConflictTranslator,
        order: 4,
      ),
      FAQModel(
        id: 'faq_ct_limit',
        question: AppLocalizations.of(context)!.manual_faqCtLimitQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqCtLimitAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryConflictTranslator,
        order: 5,
      ),
      FAQModel(
        id: 'faq_ct_saved',
        question: AppLocalizations.of(context)!.manual_faqCtSavedQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqCtSavedAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryConflictTranslator,
        order: 6,
      ),
    ];
  }
}
