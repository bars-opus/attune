// lib/app/documentations/user_manual/data/this_or_that_docs.dart
//
// Documents the This or That game. Sourced from
// lib/architecture/THIS_OR_THAT.md.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class ThisOrThatDocs implements DocumentationModule {
  @override
  int get order => 15;

  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_thisOrThatTitle;

  @override
  String get id => 'thisOrThat';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_thisOrThatSubtitle;

  @override
  IconData get icon => Icons.compare_arrows;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'tot_how_it_works',
      title: AppLocalizations.of(context)!.manual_totHowItWorksTitle,
      subtitle: AppLocalizations.of(context)!.manual_totHowItWorksSubtitle,
      icon: Icons.swap_horiz,
      category: 'This or That',
      order: 1,
      contents: [
        ManualContent(
          id: 'tot_intro',
          title: AppLocalizations.of(context)!.manual_totIntroTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_totIntroContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tot_length',
          title: AppLocalizations.of(context)!.manual_totLengthTitle,
          content:
              AppLocalizations.of(context)!.manual_totLengthContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tot_change_answer',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_totChangeAnswerContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'tot_landing',
      title: AppLocalizations.of(context)!.manual_totLandingTitle,
      subtitle: AppLocalizations.of(context)!.manual_totLandingSubtitle,
      icon: Icons.tune,
      category: 'This or That',
      order: 2,
      contents: [
        ManualContent(
          id: 'tot_tones',
          title: AppLocalizations.of(context)!.manual_totTonesTitle,
          content:
              AppLocalizations.of(context)!.manual_totTonesContent,
          numberPrefix: '1',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_totTonesBullet1,
            AppLocalizations.of(context)!.manual_totTonesBullet2,
            AppLocalizations.of(context)!.manual_totTonesBullet3,
            AppLocalizations.of(context)!.manual_totTonesBullet4,
            AppLocalizations.of(context)!.manual_totTonesBullet5,
          ],
        ),
        ManualContent(
          id: 'tot_intimate',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_totIntimateContent,
          type: ManualContentType.important,
        ),
        ManualContent(
          id: 'tot_landing_rows',
          title: AppLocalizations.of(context)!.manual_totLandingRowsTitle,
          content:
              AppLocalizations.of(context)!.manual_totLandingRowsContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'tot_choosing_source',
      title: AppLocalizations.of(context)!.manual_totChoosingSourceTitle,
      subtitle: AppLocalizations.of(context)!.manual_totChoosingSourceSubtitle,
      icon: Icons.shuffle,
      category: 'This or That',
      order: 3,
      contents: [
        ManualContent(
          id: 'tot_source_turn',
          title: AppLocalizations.of(context)!.manual_totSourceTurnTitle,
          content:
              AppLocalizations.of(context)!.manual_totSourceTurnContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'tot_custom_questions',
      title: AppLocalizations.of(context)!.manual_totCustomQuestionsTitle,
      subtitle: AppLocalizations.of(context)!.manual_totCustomQuestionsSubtitle,
      icon: Icons.edit_note,
      category: 'This or That',
      order: 4,
      contents: [
        ManualContent(
          id: 'tot_custom_what',
          title: AppLocalizations.of(context)!.manual_totCustomWhatTitle,
          content:
              AppLocalizations.of(context)!.manual_totCustomWhatContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tot_custom_sharing',
          title: AppLocalizations.of(context)!.manual_totCustomSharingTitle,
          content:
              AppLocalizations.of(context)!.manual_totCustomSharingContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'tot_ending',
      title: AppLocalizations.of(context)!.manual_totEndingTitle,
      subtitle: AppLocalizations.of(context)!.manual_totEndingSubtitle,
      icon: Icons.flag_outlined,
      category: 'This or That',
      order: 5,
      contents: [
        ManualContent(
          id: 'tot_end_screen',
          title: AppLocalizations.of(context)!.manual_totEndScreenTitle,
          content:
              AppLocalizations.of(context)!.manual_totEndScreenContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tot_one_active',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_totOneActiveContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'tot_reminder',
      title: AppLocalizations.of(context)!.manual_totReminderTitle,
      subtitle: AppLocalizations.of(context)!.manual_totReminderSubtitle,
      icon: Icons.notifications_none_outlined,
      category: 'This or That',
      order: 6,
      contents: [
        ManualContent(
          id: 'tot_reminder_when',
          title: AppLocalizations.of(context)!.manual_totReminderWhenTitle,
          content:
              AppLocalizations.of(context)!.manual_totReminderWhenContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tot_reminder_words',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_totReminderWordsContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_tot_see_partner_first',
        question: AppLocalizations.of(context)!.manual_faqTotSeePartnerFirstQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqTotSeePartnerFirstAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryThisOrThat,
        order: 1,
      ),
      FAQModel(
        id: 'faq_tot_change_mind',
        question: AppLocalizations.of(context)!.manual_faqTotChangeMindQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqTotChangeMindAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryThisOrThat,
        order: 2,
      ),
      FAQModel(
        id: 'faq_tot_low_match',
        question: AppLocalizations.of(context)!.manual_faqTotLowMatchQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqTotLowMatchAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryThisOrThat,
        order: 3,
      ),
      FAQModel(
        id: 'faq_tot_custom_default',
        question: AppLocalizations.of(context)!.manual_faqTotCustomDefaultQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqTotCustomDefaultAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryThisOrThat,
        order: 4,
      ),
      FAQModel(
        id: 'faq_tot_second_game',
        question: AppLocalizations.of(context)!.manual_faqTotSecondGameQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqTotSecondGameAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryThisOrThat,
        order: 5,
      ),
    ];
  }
}
