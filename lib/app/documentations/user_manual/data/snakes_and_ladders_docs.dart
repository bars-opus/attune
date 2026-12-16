// lib/app/documentations/user_manual/data/snakes_and_ladders_docs.dart
//
// Documents Snakes and Ladders as built. Sourced from the game's strings
// (lib/features/games/snakes_and_ladders/domain/snakes_strings.dart), the
// phase 4b plan's "What changed for a player" and the phase 5 plan.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class SnakesAndLaddersDocs implements DocumentationModule {
  @override
  int get order => 18;

  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_snakesAndLaddersTitle;

  @override
  String get id => 'snakesAndLadders';

  @override
  String getSubtitle(BuildContext context) => AppLocalizations.of(context)!.manual_snakesAndLaddersSubtitle;

  @override
  IconData get icon => Icons.casino_outlined;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'snl_board',
      title: AppLocalizations.of(context)!.manual_snlBoardTitle,
      subtitle: AppLocalizations.of(context)!.manual_snlBoardSubtitle,
      icon: Icons.casino_outlined,
      category: 'Snakes and Ladders',
      order: 1,
      contents: [
        ManualContent(
          id: 'snl_intro',
          title: AppLocalizations.of(context)!.manual_snlIntroTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_snlIntroContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'snl_tokens',
          title: AppLocalizations.of(context)!.manual_snlTokensTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_snlTokensContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'snl_no_clock',
          title: '',
          content: AppLocalizations.of(context)!.manual_snlNoClockContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'snl_playing',
      title: AppLocalizations.of(context)!.manual_snlPlayingTitle,
      subtitle: AppLocalizations.of(context)!.manual_snlPlayingSubtitle,
      icon: Icons.play_circle_outline,
      category: 'Snakes and Ladders',
      order: 2,
      contents: [
        ManualContent(
          id: 'snl_invite',
          title: AppLocalizations.of(context)!.manual_snlInviteTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_snlInviteContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'snl_roll',
          title: AppLocalizations.of(context)!.manual_snlRollTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_snlRollContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'snl_replay',
          title: AppLocalizations.of(context)!.manual_snlReplayTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_snlReplayContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'snl_exact',
          title: AppLocalizations.of(context)!.manual_snlExactTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_snlExactContent,
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'snl_result',
      title: AppLocalizations.of(context)!.manual_snlResultTitle,
      subtitle: AppLocalizations.of(context)!.manual_snlResultSubtitle,
      icon: Icons.flag_outlined,
      category: 'Snakes and Ladders',
      order: 3,
      contents: [
        ManualContent(
          id: 'snl_result_what',
          title: AppLocalizations.of(context)!.manual_snlResultWhatTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_snlResultWhatContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'snl_result_again',
          title: AppLocalizations.of(context)!.manual_snlResultAgainTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_snlResultAgainContent,
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'snl_leaving',
      title: AppLocalizations.of(context)!.manual_snlLeavingTitle,
      subtitle: AppLocalizations.of(context)!.manual_snlLeavingSubtitle,
      icon: Icons.logout,
      category: 'Snakes and Ladders',
      order: 4,
      contents: [
        ManualContent(
          id: 'snl_end_game',
          title: AppLocalizations.of(context)!.manual_snlEndGameTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_snlEndGameContent,
          type: ManualContentType.text,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_snl_score',
        question: AppLocalizations.of(context)!.manual_faqSnlScoreQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqSnlScoreAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategorySnakesAndLadders,
        order: 1,
      ),
      FAQModel(
        id: 'faq_snl_first_roll',
        question: AppLocalizations.of(context)!.manual_faqSnlFirstRollQuestion,
        answer: AppLocalizations.of(context)!.manual_faqSnlFirstRollAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategorySnakesAndLadders,
        order: 2,
      ),
      FAQModel(
        id: 'faq_snl_missed_move',
        question: AppLocalizations.of(context)!.manual_faqSnlMissedMoveQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqSnlMissedMoveAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategorySnakesAndLadders,
        order: 3,
      ),
    ];
  }
}
