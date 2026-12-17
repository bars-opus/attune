import 'dart:io';

import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_explain.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/en.dart';

/// The kinds of piece each refusal can be given for: chessWhyNot's cases.
const Map<ChessRefusal, Set<ChessKind>> _kindsFor = {
  ChessRefusal.shape: {...ChessKind.values},
  ChessRefusal.blocked: {
    ChessKind.pawn,
    ChessKind.bishop,
    ChessKind.rook,
    ChessKind.queen,
  },
  ChessRefusal.pawnStraightCapture: {ChessKind.pawn},
  ChessRefusal.pawnDiagonalNeedsCapture: {ChessKind.pawn},
  ChessRefusal.pawnDoubleStep: {ChessKind.pawn},
  ChessRefusal.leavesKingInCheck: {
    ChessKind.pawn,
    ChessKind.knight,
    ChessKind.bishop,
    ChessKind.rook,
    ChessKind.queen,
  },
  ChessRefusal.kingIntoCheck: {ChessKind.king},
  ChessRefusal.mustAnswerCheck: {
    ChessKind.pawn,
    ChessKind.knight,
    ChessKind.bishop,
    ChessKind.rook,
    ChessKind.queen,
  },
  ChessRefusal.castleNoRight: {ChessKind.king},
  ChessRefusal.castleOutOfCheck: {ChessKind.king},
  ChessRefusal.castleBlocked: {ChessKind.king},
  ChessRefusal.castleThroughCheck: {ChessKind.king},
};

/// A full sentence: a capital first, a full stop last, and no colon
/// fragment -- no clipped label ("Blocked: ...") before a colon. A colon
/// after a whole clause ("A knight moves in an L: ...", the brief's own
/// words) is a sentence, not a fragment.
void _expectSentence(String text, {String? reason}) {
  expect(text.trim(), text, reason: reason);
  expect(text, matches(RegExp(r'^[A-Z]')), reason: reason);
  expect(text.endsWith('.'), isTrue, reason: '$reason: "$text"');
  final colon = text.indexOf(':');
  if (colon >= 0) {
    final before = text.substring(0, colon).trim().split(RegExp(r'\s+'));
    expect(before.length, greaterThanOrEqualTo(4), reason: '$reason: "$text"');
  }
}

void main() {
  test(
    'every refusal, for every kind it can occur for, is a full sentence',
    () {
      expect(_kindsFor.keys.toSet(), ChessRefusal.values.toSet());
      for (final entry in _kindsFor.entries) {
        for (final kind in entry.value) {
          _expectSentence(
            ChessStrings.refusal(en, entry.key, kind),
            reason: '${entry.key} for a $kind',
          );
        }
      }
    },
  );

  test('the shape is one sentence per kind, word for word', () {
    expect(
      {
        for (final kind in ChessKind.values)
          kind: ChessStrings.refusal(en, ChessRefusal.shape, kind),
      },
      {
        ChessKind.pawn:
            'A pawn moves one square straight ahead, or two on its first move, '
            'and it captures one square diagonally.',
        ChessKind.knight:
            'A knight moves in an L: two squares one way, then one square to '
            'the side.',
        ChessKind.bishop:
            'A bishop moves diagonally, as far as the way is clear.',
        ChessKind.rook:
            'A rook moves in a straight line, along a row or a column, as far '
            'as the way is clear.',
        ChessKind.queen:
            'A queen moves in a straight line or diagonally, as far as the way '
            'is clear.',
        ChessKind.king: 'A king moves one square in any direction.',
      },
    );
  });

  test('the other refusals, word for word', () {
    String why(ChessRefusal reason) =>
        ChessStrings.refusal(en, reason, ChessKind.king);
    expect(
      ChessStrings.refusal(en, ChessRefusal.blocked, ChessKind.rook),
      'Another piece is in the way, and only a knight can jump over pieces.',
    );
    expect(
      ChessStrings.refusal(en, ChessRefusal.pawnStraightCapture, ChessKind.pawn),
      'A pawn cannot move straight onto another piece. It captures one '
      'square diagonally.',
    );
    expect(
      ChessStrings.refusal(en, 
        ChessRefusal.pawnDiagonalNeedsCapture,
        ChessKind.pawn,
      ),
      'A pawn moves diagonally only when it captures a piece there.',
    );
    expect(
      ChessStrings.refusal(en, ChessRefusal.pawnDoubleStep, ChessKind.pawn),
      'A pawn can move two squares only on its first move.',
    );
    expect(
      ChessStrings.refusal(en, ChessRefusal.leavesKingInCheck, ChessKind.rook),
      'That would leave your king in check.',
    );
    expect(
      why(ChessRefusal.kingIntoCheck),
      'Your king cannot move onto a square that is attacked.',
    );
    expect(
      ChessStrings.refusal(en, ChessRefusal.mustAnswerCheck, ChessKind.knight),
      'You are in check, so your move has to get your king out of it.',
    );
    expect(
      why(ChessRefusal.castleNoRight),
      'You cannot castle on that side any more, because your king has '
      'moved, or that rook has moved or been taken.',
    );
    expect(
      why(ChessRefusal.castleOutOfCheck),
      'You cannot castle while your king is in check.',
    );
    expect(
      why(ChessRefusal.castleBlocked),
      'You can castle only when the squares between your king and your rook '
      'are empty.',
    );
    expect(
      why(ChessRefusal.castleThroughCheck),
      'Your king cannot castle through or onto a square that is attacked.',
    );
  });

  test(
    'nowhere to go, the partner\'s piece, and the setting, word for word',
    () {
      expect(
        ChessStrings.nowhereToGo(en, ChessKind.knight, inCheck: false),
        'This knight has nowhere to go right now.',
      );
      expect(
        ChessStrings.nowhereToGo(en, ChessKind.knight, inCheck: true),
        'This knight cannot get your king out of check.',
      );
      expect(ChessStrings.partnersPiece(en, 'Ama'), "That piece is Ama's.");
      expect(ChessStrings.partnersPiece(en, null), "That piece is your partner's.");
      expect(ChessStrings.partnersPiece(en, '  '), "That piece is your partner's.");
      expect(ChessStrings.showMoves(en), 'Show where pieces can go');
      expect(
        ChessStrings.showMovesBody(en),
        'When you touch one of your pieces, the board marks every square it '
        'can move to.',
      );
      expect(ChessStrings.piecesTitle(en), 'How the pieces move');
      for (final kind in ChessKind.values) {
        for (final check in [true, false]) {
          _expectSentence(ChessStrings.nowhereToGo(en, kind, inCheck: check));
        }
      }
    },
  );

  test('the tutorial, word for word', () {
    expect(
      ChessStrings.coachSide(en, ChessSide.white, 'Ama'),
      'This is the board from your side. You play White, so you move first.',
    );
    expect(
      ChessStrings.coachSide(en, ChessSide.black, 'Ama'),
      'This is the board from your side. You play Black, so Ama moves first.',
    );
    expect(
      ChessStrings.coachSide(en, ChessSide.black, null),
      'This is the board from your side. You play Black, so your partner '
      'moves first.',
    );
    expect(
      ChessStrings.coachTouch(en),
      'Touch one of your pieces to see where it can go. A dot is a free '
      'square, and a ring is a piece you can take.',
    );
    expect(
      ChessStrings.coachWhy(en),
      'Touch a marked square to move there. If a move is not allowed, the '
      'game tells you why.',
    );
    expect(
      ChessStrings.coachHelp(en),
      'This button shows how each piece moves, whenever you want it.',
    );
  });

  test('End game\'s question is one plain sentence, true before two '
      'half-moves (final review M14)', () {
    expect(
      ChessStrings.endGameBody(en),
      'You have not both made a move yet, so this game will end with no '
      'result.',
    );
  });

  test('the pieces sheet\'s entries, word for word', () {
    expect(ChessStrings.piecesEntries(en), [
      (
        title: 'Check',
        body: 'Your king is attacked. Your next move has to end the attack.',
      ),
      (
        title: 'Checkmate',
        body: 'The king is attacked and no move can save it. The game is over.',
      ),
      (
        title: 'Castling',
        body:
            'Once in a game your king can move two squares towards a rook, '
            'and the rook jumps over it. Neither may have moved, the squares '
            'between must be empty, and the king may not be in check or '
            'cross an attacked square.',
      ),
      (
        title: 'Taking in passing',
        body:
            'When a pawn moves two squares and lands beside your pawn, you '
            'may take it on your very next move as if it had moved one. The '
            'board rings the empty square your pawn moves to, and the pawn '
            'beside it is taken.',
      ),
      (
        title: 'Promotion',
        body:
            'A pawn that reaches the last row becomes a queen, a rook, a '
            'bishop or a knight. You choose.',
      ),
      (
        title: 'Draws',
        body:
            'The game is a draw when the player to move has no move and is '
            'not in check, when the same position comes up three times, when '
            '75 moves each pass with no capture and no pawn move, when '
            'neither side can give checkmate, or when you both agree.',
      ),
    ]);
  });

  test('no sentence calls the partner an opponent, "Partner" or "both of '
      'you"', () {
    final source =
        File(
          'lib/features/games/chess/domain/chess_strings.dart',
        ).readAsStringSync();
    // The string literals only: comments may name things as they like.
    final literals = [
      for (final quote in const ["'", '"'])
        for (final match in RegExp(
          '$quote((?:[^$quote\\\\\\n]|\\\\.)*)$quote',
        ).allMatches(source))
          match.group(1)!,
    ];
    expect(literals, isNotEmpty);
    for (final text in literals) {
      expect(text.toLowerCase().contains('opponent'), isFalse, reason: text);
      expect(text.contains('Partner '), isFalse, reason: text);
      expect(text.toLowerCase().contains('both of you'), isFalse, reason: text);
    }
  });
}
