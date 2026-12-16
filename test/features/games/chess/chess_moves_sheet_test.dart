import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_play_screen.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_result_screen.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_moves_sheet.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import 'support/chess_fakes.dart';
import 'support/shell_screens.dart';
import '../support/en.dart';

/// Every pawn one square, then one more: 32 half-moves, no repetition.
const List<String> _sixteenMoves = [
  'a2a3', 'a7a6', 'b2b3', 'b7b6', 'c2c3', 'c7c6', 'd2d3', 'd7d6', //
  'e2e3', 'e7e6', 'f2f3', 'f7f6', 'g2g3', 'g7g6', 'h2h3', 'h7h6', //
  'a3a4', 'a6a5', 'b3b4', 'b6b5', 'c3c4', 'c6c5', 'd3d4', 'd6d5', //
  'e3e4', 'e6e5', 'f3f4', 'f6f5', 'g3g4', 'g6g5', 'h3h4', 'h6h5', //
];

/// The move list: one row per full move, White's and Black's SAN, the
/// newest marked, who is White, rows read in words, empty, scrolled to the
/// newest, and fitting a small phone. And See the moves on the play screen
/// and on the result.
void main() {
  setUpAll(loadGameTestFonts);

  Future<void> openSheet(
    WidgetTester tester, {
    required ChessSession session,
    String viewerId = chessMe,
    String? name = 'Ama',
    Size size = phone,
  }) async {
    useSurface(tester, size);
    // A sheet opened before is gone: each opening starts on a fresh page.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      gameHost(
        Scaffold(
          body: Builder(
            builder:
                (context) => Center(
                  child: ElevatedButton(
                    onPressed:
                        () => showChessMoves(
                          context,
                          session: session,
                          viewerId: viewerId,
                          partnerName: name,
                        ),
                    child: const Text('open'),
                  ),
                ),
          ),
        ),
        prefs: await testPrefs(),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder inRow(int number, String text) => find.descendant(
    of: find.byKey(ChessMovesSheet.rowKey(number)),
    matching: find.text(text),
  );

  ChessSession game(List<String> ucis, {String white = chessMe}) =>
      chessSession(ChessFacts(whiteId: white).after(ucis));

  testWidgets('rows pair White\'s and Black\'s moves by number', (
    tester,
  ) async {
    await openSheet(
      tester,
      session: game(['e2e4', 'e7e5', 'g1f3', 'b8c6', 'f1c4', 'g8f6']),
    );
    expect(find.text(ChessStrings.movesTitle(en)), findsOneWidget);
    expect(inRow(1, '1.'), findsOneWidget);
    expect(inRow(1, 'e4'), findsOneWidget);
    expect(inRow(1, 'e5'), findsOneWidget);
    expect(inRow(2, 'Nf3'), findsOneWidget);
    expect(inRow(2, 'Nc6'), findsOneWidget);
    expect(inRow(3, 'Bc4'), findsOneWidget);
    expect(inRow(3, 'Nf6'), findsOneWidget);
    expect(find.byKey(ChessMovesSheet.rowKey(4)), findsNothing);
  });

  testWidgets('an odd ply leaves Black\'s cell empty', (tester) async {
    await openSheet(tester, session: game(['e2e4', 'e7e5', 'g1f3']));
    expect(inRow(2, 'Nf3'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(ChessMovesSheet.rowKey(2)),
        matching: find.byType(Text),
      ),
      findsNWidgets(2),
      reason: 'the number and White\'s move only',
    );
    expect(
      find.bySemanticsLabel(
        'Move 2. White: knight to f3. ${ChessStrings.newestMove(en)}',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the newest is marked', (tester) async {
    await openSheet(tester, session: game(['e2e4', 'e7e5', 'g1f3']));
    expect(
      find.descendant(
        of: find.byKey(ChessMovesSheet.newestKey),
        matching: find.text('Nf3'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(ChessMovesSheet.newestKey), findsOneWidget);
  });

  testWidgets('a key under the header says what the letters mean, for a '
      'beginner (final review M6); not with no moves', (tester) async {
    await openSheet(tester, session: game(['e2e4', 'e7e5', 'g1f3']));
    expect(find.text(ChessStrings.movesKey(en)), findsOneWidget);
    expect(
      ChessStrings.movesKey(en),
      'Each move names the piece and the square it went to. K is the king, '
      'Q the queen, R a rook, B a bishop and N a knight, and a pawn has no '
      'letter. An x means it took a piece, + means check, # means '
      'checkmate, =Q means a pawn became a queen, and O-O means castling.',
    );
    await openSheet(tester, session: game([]));
    expect(find.text(ChessStrings.movesKey(en)), findsNothing);
  });

  testWidgets('the header names who is White', (tester) async {
    await openSheet(tester, session: game(['e2e4']));
    expect(find.text('You play White.'), findsOneWidget);
    await openSheet(tester, session: game(['e2e4'], white: chessPartner));
    expect(find.text('Ama plays White.'), findsOneWidget);
    await openSheet(
      tester,
      session: game(['e2e4'], white: chessPartner),
      name: null,
    );
    expect(find.text('Your partner plays White.'), findsOneWidget);
  });

  testWidgets('the rows are read in words', (tester) async {
    await openSheet(
      tester,
      session: game([
        'e2e4', 'd7d5', 'e4d5', 'g8f6', 'f1b5', 'c7c6', 'g1f3', 'c6b5', //
        'e1g1', 'f6d5',
      ]),
    );
    expect(
      find.bySemanticsLabel('Move 1. White: pawn to e4. Black: pawn to d5.'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Move 2. White: pawn takes pawn on d5. Black: knight to f6.',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Move 3. White: bishop to b5, check. Black: pawn to c6.',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Move 4. White: knight to f3. Black: pawn takes bishop on b5.',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        "Move 5. White: castles on the king's side. Black: knight takes pawn "
        'on d5. ${ChessStrings.newestMove(en)}',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp('Nf3|O-O|Bb5')), findsNothing);
  });

  testWidgets('empty says so', (tester) async {
    await openSheet(tester, session: chessSession());
    expect(find.text(ChessStrings.noMovesYet(en)), findsOneWidget);
    expect(find.byKey(ChessMovesSheet.rowKey(1)), findsNothing);
  });

  testWidgets('it scrolls to the newest', (tester) async {
    await openSheet(
      tester,
      session: game(_sixteenMoves),
      size: const Size(320, 568),
    );
    final newest = tester.getRect(find.byKey(ChessMovesSheet.rowKey(16)));
    expect(newest.bottom, lessThanOrEqualTo(568));
    expect(newest.top, greaterThanOrEqualTo(0));
    expect(
      find.byKey(ChessMovesSheet.rowKey(1)).hitTestable(),
      findsNothing,
      reason: 'scrolled past the first move',
    );
    expect(
      tester
          .state<ScrollableState>(find.byType(Scrollable).last)
          .position
          .pixels,
      greaterThan(0),
    );
  });

  testWidgets('it fits 320x568', (tester) async {
    await openSheet(
      tester,
      session: game(_sixteenMoves, white: chessPartner),
      size: const Size(320, 568),
      name: 'Anastasia-Maria',
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Anastasia-Maria plays White.'), findsOneWidget);
    await openSheet(
      tester,
      session: game(['e2e4']),
      size: const Size(320, 568),
    );
    expect(tester.takeException(), isNull);
  });

  group('See the moves', () {
    testWidgets('on the play screen, beside Offer a draw, opens the list', (
      tester,
    ) async {
      final gateway =
          FakeChessGateway()..game = const ChessFacts().after(['e2e4', 'e7e5']);
      await pumpChessStep(
        tester,
        overrides: chessOverrides(gateway: gateway),
        live: ControlledLive(),
        step:
            (reading) => ChessPlayScreen(reading: reading, partnerName: 'Ama'),
      );
      expect(find.text(ChessStrings.offerDraw(en)), findsOneWidget);
      await tester.ensureVisible(find.text(ChessStrings.seeMoves(en)));
      await tester.tap(find.text(ChessStrings.seeMoves(en)));
      await tester.pumpAndSettle();
      expect(find.text(ChessStrings.movesTitle(en)), findsOneWidget);
      expect(inRow(1, 'e5'), findsOneWidget);
    });

    testWidgets('on the result, opens the list', (tester) async {
      final gateway =
          FakeChessGateway()
            ..game = const ChessFacts().after(['f2f3', 'e7e5', 'g2g4', 'd8h4']);
      await pumpChessStep(
        tester,
        overrides: chessOverrides(gateway: gateway),
        live: ControlledLive(),
        step:
            (reading) => ChessResultScreen(
              reading: reading,
              partnerName: 'Ama',
              witness: GameEndWitness()..note(finished: true),
            ),
      );
      await tester.ensureVisible(find.text(ChessStrings.seeMoves(en)));
      await tester.tap(find.text(ChessStrings.seeMoves(en)));
      await tester.pumpAndSettle();
      expect(find.text(ChessStrings.movesTitle(en)), findsOneWidget);
      expect(inRow(2, 'Qh4#'), findsOneWidget);
    });
  });
}
