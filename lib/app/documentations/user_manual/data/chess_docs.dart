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

class ChessDocs implements DocumentationModule {
  @override
  int get order => 20;

  @override
  String getTitle(BuildContext context) => 'Chess';

  @override
  String get id => 'chess';

  @override
  String getSubtitle(BuildContext context) =>
      'A real game of chess, at your own pace';

  @override
  IconData get icon => Icons.castle_outlined;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'chess_playing',
      title: 'Playing',
      subtitle: 'One move at a time, whenever you have a minute',
      icon: Icons.castle_outlined,
      category: 'Chess',
      order: 1,
      contents: [
        ManualContent(
          id: 'chess_turns',
          title: 'Taking turns',
          numberPrefix: '1',
          content:
              'You and your partner take turns to move one piece, and White moves first. Tap Play on Chess\'s page to invite your partner, and a card for the game appears in your chat. Until your partner joins you can cancel the invitation, and when your partner invites you, you can join the game or tap Not now.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_white',
          title: 'Who plays White',
          numberPrefix: '2',
          content:
              'Whoever accepts the invitation plays White and makes the first move, as in the other games. So if you take turns inviting, you take turns playing White. The invitation says who plays White, and the board is always drawn from your own side.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_no_clock',
          title: 'There is no clock',
          numberPrefix: '3',
          content:
              'Move whenever you have a minute. A move you make shows on your partner\'s board when they have the game open, and their newest move plays once on your board when you open the game after they moved. A tap on the board ends that replay.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_notifications',
          title: '',
          content:
              'When it becomes your move, a notification says "Your move" about a minute later, unless you have played in the meantime. It never names the game, your partner or the move. Your partner\'s draw offer sends the same notification, and the end of a game sends "Game finished".',
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'chess_learning',
      title: 'Learning as you play',
      subtitle: 'The board shows you, and tells you why',
      icon: Icons.school_outlined,
      category: 'Chess',
      order: 2,
      contents: [
        ManualContent(
          id: 'chess_touch',
          title: 'Touch a piece',
          numberPrefix: '1',
          content:
              'Touch one of your pieces to see every square it can go to. A dot is a free square, and a ring is a piece you can take. Touch a marked square to move there. If a piece has nowhere to go, the board says so, and if you touch your partner\'s piece, it says whose it is.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_why',
          title: 'Why a move is not allowed',
          numberPrefix: '2',
          content:
              'If you touch a square your piece cannot go to, the line under whose move it is says why, for example that another piece is in the way, or that the move would leave your king in check.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_switch',
          title: 'Show where pieces can go',
          numberPrefix: '3',
          content:
              'This switch is in the game\'s settings, under the gear, and it is on to begin with. Switch it off and the board no longer marks the squares, but it still tells you why a move is not allowed. The switch is kept on your phone only.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_pieces',
          title: 'How the pieces move',
          numberPrefix: '4',
          content:
              'The round button with the cap beside your name opens How the pieces move whenever you want a reminder. It shows each of the six pieces with a sentence and a small board, then check, checkmate, castling, taking in passing, promotion and draws.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_tutorial',
          title: 'The first game\'s tour',
          numberPrefix: '5',
          content:
              'Your first game shows a short tour of the board once, and it says which colour you play. You can see it again with How to play in the game\'s settings.',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'chess_special',
      title: 'Special moves',
      subtitle: 'Castling, taking in passing and promotion',
      icon: Icons.auto_awesome_outlined,
      category: 'Chess',
      order: 3,
      contents: [
        ManualContent(
          id: 'chess_castling',
          title: 'Castling',
          numberPrefix: '1',
          content:
              'Once in a game your king can move two squares towards a rook, and the rook jumps over it. Neither may have moved, the squares between them must be empty, and the king may not be in check or cross an attacked square. To castle, touch your king and then the square two along.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_en_passant',
          title: 'Taking in passing',
          numberPrefix: '2',
          content:
              'When your partner\'s pawn moves two squares and lands beside your pawn, you may take it on your very next move as if it had moved one. When you touch your pawn, the board rings the empty square it moves to, and the pawn beside it is taken.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_promotion',
          title: 'Promotion',
          numberPrefix: '3',
          content:
              'A pawn that reaches the last row becomes a queen, a rook, a bishop or a knight, and you choose which. Nothing is sent until you choose, and if you close the choice, your pawn stays where it was.',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'chess_ending',
      title: 'How a game ends',
      subtitle: 'Checkmate, resigning, a draw, or a game left too long',
      icon: Icons.flag_outlined,
      category: 'Chess',
      order: 4,
      contents: [
        ManualContent(
          id: 'chess_checkmate',
          title: 'Checkmate',
          numberPrefix: '1',
          content:
              'When a king is attacked and no move can save it, that is checkmate and the game is over. The result says who won and how, and shows the final position.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_resign',
          title: 'Resigning',
          numberPrefix: '2',
          content:
              'Once you have each made your first move, Resign in the game\'s settings asks first, then ends the game and your partner wins. It is the only way to leave a game in play, besides a draw you both agree.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_draws',
          title: 'The five draws',
          numberPrefix: '3',
          content:
              'A game is drawn when the player to move has no move they are allowed to make and is not in check, which is stalemate. It is also drawn as soon as the same position comes up three times, when 75 moves each go by with no capture and no pawn move, when neither of you has enough pieces left to give checkmate, or when you both agree. These draws happen on their own, with nothing to claim, and a checkmate on the same move still wins.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_left',
          title: 'A game left for 14 days',
          numberPrefix: '4',
          content:
              'If nobody moves for 14 days, the game ends with no winner. It then says that nobody moved for 14 days and how many moves were played, and you can start a new one from Chess\'s page whenever you like.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_before_begun',
          title: 'Ending a game before it has begun',
          numberPrefix: '5',
          content:
              'An invitation that nobody answers ends after 48 hours. After your partner joins, and until you have each made your first move, End game in the game\'s settings asks first, then ends the game with no result, so it does not count.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_pause',
          title: '',
          content:
              'If your shared space is paused or ended, a game of chess in play ends with no winner.',
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'chess_draw_offer',
      title: 'Offering a draw',
      subtitle: 'Both of you agree, and nobody wins',
      icon: Icons.handshake_outlined,
      category: 'Chess',
      order: 5,
      contents: [
        ManualContent(
          id: 'chess_offer',
          title: 'Making an offer',
          numberPrefix: '1',
          content:
              'Tap Offer a draw at any time while the game is in play. Attune asks first, because if your partner accepts, the game ends with no winner. Only one offer can be open at a time, and after an offer you can offer again once you have each made another move. If your partner keeps playing instead of accepting, the board tells you, so you know the game goes on.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_answer',
          title: 'Answering an offer',
          numberPrefix: '2',
          content:
              'When your partner offers a draw, a line under the board says so, below whose move it is, and you can tap Accept the draw or Keep playing. If you move instead of answering, the offer is declined. If the one who offered moves, the offer stays open.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_offer_crossed',
          title: '',
          content:
              'If your partner moves while you are deciding to offer a draw, your offer is not sent, so it is never attached to a position you have not seen. Look at the board and offer again if you still want to.',
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'chess_history',
      title: 'Past games and the move list',
      subtitle: 'Every move, and every finished game',
      icon: Icons.history,
      category: 'Chess',
      order: 6,
      contents: [
        ManualContent(
          id: 'chess_moves',
          title: 'The moves so far',
          numberPrefix: '1',
          content:
              'See the moves, under the board and on the result, lists every move of the game in order, says who plays White, and marks the newest move. A line under the heading explains the short letters, such as N for a knight and x for a capture. With a screen reader each row is read in words, such as knight to f3.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chess_past',
          title: 'Past games',
          numberPrefix: '2',
          content:
              'On Chess\'s page, See the last game opens the latest result, and Past games lists your finished games, newest first, each with how it ended, including which kind of draw it was. Tap one to see its result and its moves. Play again on a result invites your partner to the next game, and they play White.',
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
        question: 'Can I take a move back?',
        answer:
            'No. A move counts as soon as it is sent. If a move has spoiled the game for you, you can offer your partner a draw, or play on.',
        category: 'Chess',
        order: 1,
      ),
      FAQModel(
        id: 'faq_chess_why_draw',
        question: 'Why did the game end in a draw?',
        answer:
            'The result says which draw it was. The player to move had no move and was not in check, or the same position came up three times, or 75 moves each went by with no capture and no pawn move, or neither of you had enough pieces left to give checkmate, or you agreed a draw. The first four happen on their own.',
        category: 'Chess',
        order: 2,
      ),
      FAQModel(
        id: 'faq_chess_castle',
        question: 'Why can I not castle?',
        answer:
            'Your king must not have moved, and that rook must not have moved or been taken. The squares between them must be empty, and your king may not be in check or move through or onto an attacked square. Touch your king, then the square two along from it. If that square is empty, the board tells you which of these is in the way. If one of your own pieces stands there, the board picks that piece up instead, because the squares between are not empty yet.',
        category: 'Chess',
        order: 3,
      ),
    ];
  }
}
