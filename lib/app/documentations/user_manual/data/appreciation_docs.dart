// lib/app/documentations/user_manual/data/appreciation_docs.dart
//
// "I noticed…" notes and the appreciation jar (Spec 7, research 06 B1).
// Listed only while appreciation_notes is on (DocumentationRegistry).

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class AppreciationDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_appreciationTitle;

  @override
  String get id => 'appreciation';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_appreciationSubtitle;

  @override
  IconData get icon => Icons.eco_outlined;

  @override
  int get order => 5;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'appreciation_note',
      title: AppLocalizations.of(context)!.manual_appreciationNoteTitle,
      subtitle: AppLocalizations.of(context)!.manual_appreciationNoteSubtitle,
      icon: Icons.eco_outlined,
      category: 'Good things',
      order: 1,
      contents: [
        ManualContent(
          id: 'appreciation_where',
          title: AppLocalizations.of(context)!.manual_appreciationWhereTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_appreciationWhereContent,
        ),
        ManualContent(
          id: 'appreciation_form',
          title: AppLocalizations.of(context)!.manual_appreciationFormTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_appreciationFormContent,
        ),
        ManualContent(
          id: 'appreciation_thankful',
          title: AppLocalizations.of(context)!.manual_appreciationThankfulTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_appreciationThankfulContent,
        ),
        ManualContent(
          id: 'appreciation_tip',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_appreciationTipContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'appreciation_jar',
      title: AppLocalizations.of(context)!.manual_appreciationJarTitle,
      subtitle: AppLocalizations.of(context)!.manual_appreciationJarSubtitle,
      icon: Icons.savings_outlined,
      category: 'Good things',
      order: 2,
      contents: [
        ManualContent(
          id: 'appreciation_jar_save',
          title: AppLocalizations.of(context)!.manual_appreciationJarSaveTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_appreciationJarSaveContent,
        ),
        ManualContent(
          id: 'appreciation_jar_private',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_appreciationJarPrivateContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'appreciation_never',
      title: AppLocalizations.of(context)!.manual_appreciationNeverTitle,
      subtitle: AppLocalizations.of(context)!.manual_appreciationNeverSubtitle,
      icon: Icons.block_flipped,
      category: 'Good things',
      order: 3,
      contents: [
        ManualContent(
          id: 'appreciation_never_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_appreciationNeverListBullet1,
            AppLocalizations.of(context)!.manual_appreciationNeverListBullet2,
            AppLocalizations.of(context)!.manual_appreciationNeverListBullet3,
          ],
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
    FAQModel(
      id: 'faq_appreciation_saved',
      question: AppLocalizations.of(context)!.manual_faqAppreciationSavedQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqAppreciationSavedAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryGoodThings,
      order: 1,
    ),
    FAQModel(
      id: 'faq_appreciation_ended',
      question: AppLocalizations.of(context)!.manual_faqAppreciationEndedQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqAppreciationEndedAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryGoodThings,
      order: 2,
    ),
  ];
}
