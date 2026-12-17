// lib/app/documentations/user_manual/data/word_hunt_docs.dart
//
// Documents Word Hunt as built. Sourced from the game's strings
// (lib/features/games/word_hunt/domain/word_hunt_strings.dart), the phase 4a
// plan's "What changed for a player" and the phase 5 plan.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class WordHuntDocs implements DocumentationModule {
  @override
  int get order => 17;

  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_wordHuntTitle;

  @override
  String get id => 'wordHunt';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_wordHuntSubtitle;

  @override
  IconData get icon => Icons.grid_on_outlined;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'wh_what_it_is',
      title: AppLocalizations.of(context)!.manual_whWhatItIsTitle,
      subtitle: AppLocalizations.of(context)!.manual_whWhatItIsSubtitle,
      icon: Icons.grid_on_outlined,
      category: 'Word Hunt',
      order: 1,
      contents: [
        ManualContent(
          id: 'wh_intro',
          title: AppLocalizations.of(context)!.manual_whIntroTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_whIntroContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'wh_alone',
          title: AppLocalizations.of(context)!.manual_whAloneTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_whAloneContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'wh_no_score',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_whNoScoreContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'wh_playing',
      title: AppLocalizations.of(context)!.manual_whPlayingTitle,
      subtitle: AppLocalizations.of(context)!.manual_whPlayingSubtitle,
      icon: Icons.play_circle_outline,
      category: 'Word Hunt',
      order: 2,
      contents: [
        ManualContent(
          id: 'wh_invite',
          title: AppLocalizations.of(context)!.manual_whInviteTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_whInviteContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'wh_start',
          title: AppLocalizations.of(context)!.manual_whStartTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_whStartContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'wh_clock',
          title: AppLocalizations.of(context)!.manual_whClockTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_whClockContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'wh_wait',
          title: AppLocalizations.of(context)!.manual_whWaitTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_whWaitContent,
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'wh_result',
      title: AppLocalizations.of(context)!.manual_whResultTitle,
      subtitle: AppLocalizations.of(context)!.manual_whResultSubtitle,
      icon: Icons.flag_outlined,
      category: 'Word Hunt',
      order: 3,
      contents: [
        ManualContent(
          id: 'wh_result_what',
          title: AppLocalizations.of(context)!.manual_whResultWhatTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_whResultWhatContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'wh_result_again',
          title: AppLocalizations.of(context)!.manual_whResultAgainTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_whResultAgainContent,
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'wh_leaving',
      title: AppLocalizations.of(context)!.manual_whLeavingTitle,
      subtitle: AppLocalizations.of(context)!.manual_whLeavingSubtitle,
      icon: Icons.logout,
      category: 'Word Hunt',
      order: 4,
      contents: [
        ManualContent(
          id: 'wh_stop_looking',
          title: AppLocalizations.of(context)!.manual_whStopLookingTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_whStopLookingContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'wh_end_hunt',
          title: AppLocalizations.of(context)!.manual_whEndHuntTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_whEndHuntContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'wh_end_refused',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_whEndRefusedContent,
          type: ManualContentType.important,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_wh_together',
        question: AppLocalizations.of(context)!.manual_faqWhTogetherQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqWhTogetherAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryWordHunt,
        order: 1,
      ),
      FAQModel(
        id: 'faq_wh_partner_progress',
        question: AppLocalizations.of(context)!.manual_faqWhPartnerProgressQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqWhPartnerProgressAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryWordHunt,
        order: 2,
      ),
      FAQModel(
        id: 'faq_wh_stop',
        question: AppLocalizations.of(context)!.manual_faqWhStopQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqWhStopAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryWordHunt,
        order: 3,
      ),
      FAQModel(
        id: 'faq_wh_ended_unplayed',
        question: AppLocalizations.of(context)!.manual_faqWhEndedUnplayedQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqWhEndedUnplayedAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryWordHunt,
        order: 4,
      ),
    ];
  }
}
