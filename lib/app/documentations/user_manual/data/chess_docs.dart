// lib/app/documentations/user_manual/data/chess_docs.dart
//
// Documents Chess as built. Sourced from the game's strings
// (lib/features/games/chess/domain/chess_strings.dart), the pieces sheet
// (chess_pieces_sheet.dart) and the referee's migrations
// (supabase/migrations/2027011310080*_chess_*.sql). The 14 days, the 75
// moves each and the three repetitions are pinned against the migrations by
// test/app/documentations/chess_docs_test.dart.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class ChessDocs implements DocumentationModule {
  @override
  int get order => 20;

  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_chessTitle;

  @override
  String get id => 'chess';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_chessSubtitle;

  @override
  IconData get icon => Icons.castle_outlined;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'chess_playing',
      title: AppLocalizations.of(context)!.manual_chessPlayingTitle,
      subtitle: AppLocalizations.of(context)!.manual_chessPlayingSubtitle,
      icon: Icons.castle_outlined,
      category: 'Chess',
      order: 1,
      contents: [
        ManualContent(
          id: 'chess_turns',
          title: AppLocalizations.of(context)!.manual_chessTurnsTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_chessTurnsContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_white',
          title: AppLocalizations.of(context)!.manual_chessWhiteTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_chessWhiteContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_no_clock',
          title: AppLocalizations.of(context)!.manual_chessNoClockTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_chessNoClockContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_notifications',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_chessNotificationsContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'chess_learning',
      title: AppLocalizations.of(context)!.manual_chessLearningTitle,
      subtitle: AppLocalizations.of(context)!.manual_chessLearningSubtitle,
      icon: Icons.school_outlined,
      category: 'Chess',
      order: 2,
      contents: [
        ManualContent(
          id: 'chess_touch',
          title: AppLocalizations.of(context)!.manual_chessTouchTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_chessTouchContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_why',
          title: AppLocalizations.of(context)!.manual_chessWhyTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_chessWhyContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_switch',
          title: AppLocalizations.of(context)!.manual_chessSwitchTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_chessSwitchContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_pieces',
          title: AppLocalizations.of(context)!.manual_chessPiecesTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_chessPiecesContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_tutorial',
          title: AppLocalizations.of(context)!.manual_chessTutorialTitle,
          numberPrefix: '5',
          content:
              AppLocalizations.of(context)!.manual_chessTutorialContent,
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'chess_special',
      title: AppLocalizations.of(context)!.manual_chessSpecialTitle,
      subtitle: AppLocalizations.of(context)!.manual_chessSpecialSubtitle,
      icon: Icons.auto_awesome_outlined,
      category: 'Chess',
      order: 3,
      contents: [
        ManualContent(
          id: 'chess_castling',
          title: AppLocalizations.of(context)!.manual_chessCastlingTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_chessCastlingContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_en_passant',
          title: AppLocalizations.of(context)!.manual_chessEnPassantTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_chessEnPassantContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_promotion',
          title: AppLocalizations.of(context)!.manual_chessPromotionTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_chessPromotionContent,
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'chess_ending',
      title: AppLocalizations.of(context)!.manual_chessEndingTitle,
      subtitle: AppLocalizations.of(context)!.manual_chessEndingSubtitle,
      icon: Icons.flag_outlined,
      category: 'Chess',
      order: 4,
      contents: [
        ManualContent(
          id: 'chess_checkmate',
          title: AppLocalizations.of(context)!.manual_chessCheckmateTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_chessCheckmateContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_resign',
          title: AppLocalizations.of(context)!.manual_chessResignTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_chessResignContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_draws',
          title: AppLocalizations.of(context)!.manual_chessDrawsTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_chessDrawsContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_left',
          title: AppLocalizations.of(context)!.manual_chessLeftTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_chessLeftContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_before_begun',
          title: AppLocalizations.of(context)!.manual_chessBeforeBegunTitle,
          numberPrefix: '5',
          content:
              AppLocalizations.of(context)!.manual_chessBeforeBegunContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_pause',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_chessPauseContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'chess_draw_offer',
      title: AppLocalizations.of(context)!.manual_chessDrawOfferTitle,
      subtitle: AppLocalizations.of(context)!.manual_chessDrawOfferSubtitle,
      icon: Icons.handshake_outlined,
      category: 'Chess',
      order: 5,
      contents: [
        ManualContent(
          id: 'chess_offer',
          title: AppLocalizations.of(context)!.manual_chessOfferTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_chessOfferContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_answer',
          title: AppLocalizations.of(context)!.manual_chessAnswerTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_chessAnswerContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_offer_crossed',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_chessOfferCrossedContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'chess_history',
      title: AppLocalizations.of(context)!.manual_chessHistoryTitle,
      subtitle: AppLocalizations.of(context)!.manual_chessHistorySubtitle,
      icon: Icons.history,
      category: 'Chess',
      order: 6,
      contents: [
        ManualContent(
          id: 'chess_moves',
          title: AppLocalizations.of(context)!.manual_chessMovesTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_chessMovesContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_past',
          title: AppLocalizations.of(context)!.manual_chessPastTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_chessPastContent,
          type: ManualContentType.text,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_chess_take_back',
        question: AppLocalizations.of(context)!.manual_faqChessTakeBackQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqChessTakeBackAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryChess,
        order: 1,
      ),
      FAQModel(
        id: 'faq_chess_why_draw',
        question: AppLocalizations.of(context)!.manual_faqChessWhyDrawQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqChessWhyDrawAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryChess,
        order: 2,
      ),
      FAQModel(
        id: 'faq_chess_castle',
        question: AppLocalizations.of(context)!.manual_faqChessCastleQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqChessCastleAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryChess,
        order: 3,
      ),
    ];
  }
}
