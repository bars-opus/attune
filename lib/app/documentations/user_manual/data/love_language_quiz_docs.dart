// lib/app/documentations/user_manual/data/love_language_quiz_docs.dart
//
// Documents "What feels loving to me right now" (Spec 5, R5-5), which
// replaced the 15-question love language quiz.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class LoveLanguageQuizDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_loveLanguageQuizTitle;

  @override
  String get id => 'loveLanguageQuiz';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_loveLanguageQuizSubtitle;

  @override
  IconData get icon => Icons.self_improvement_outlined;

  @override
  int get order => 12;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'love_lang_what_it_is',
      title: AppLocalizations.of(context)!.manual_loveLangWhatItIsTitle,
      subtitle: AppLocalizations.of(context)!.manual_loveLangWhatItIsSubtitle,
      icon: Icons.self_improvement_outlined,
      category: 'What feels loving',
      order: 1,
      contents: [
        ManualContent(
          id: 'love_lang_intro',
          title: AppLocalizations.of(context)!.manual_loveLangIntroTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_loveLangIntroContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'love_lang_framework',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_loveLangFrameworkContent,
          type: ManualContentType.important,
        ),
        ManualContent(
          id: 'love_lang_not_compatibility',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_loveLangNotCompatibilityContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_love_lang_matching',
        question: AppLocalizations.of(context)!.manual_faqLoveLangMatchingQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqLoveLangMatchingAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryWhatFeelsLoving,
        order: 1,
      ),
      FAQModel(
        id: 'faq_love_lang_compatibility',
        question: AppLocalizations.of(context)!.manual_faqLoveLangCompatibilityQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqLoveLangCompatibilityAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryWhatFeelsLoving,
        order: 2,
      ),
      FAQModel(
        id: 'faq_love_lang_retake',
        question: AppLocalizations.of(context)!.manual_faqLoveLangRetakeQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqLoveLangRetakeAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryWhatFeelsLoving,
        order: 3,
      ),
      FAQModel(
        id: 'faq_love_lang_share',
        question: AppLocalizations.of(context)!.manual_faqLoveLangShareQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqLoveLangShareAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryWhatFeelsLoving,
        order: 4,
      ),
    ];
  }
}
