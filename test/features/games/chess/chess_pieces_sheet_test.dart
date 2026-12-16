import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_board.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_piece_painter.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_pieces_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import '../support/en.dart';

/// How the pieces move: six pieces, each named with its sentence and a
/// small board that is only a picture; the six entries after them; and the
/// sheet fits the smallest phone by scrolling.
void main() {
  setUpAll(loadGameTestFonts);

  Future<void> open(
    WidgetTester tester, {
    Size size = phone,
    double textScale = 1,
  }) async {
    useSurface(tester, size);
    await tester.pumpWidget(
      gameHost(
        Scaffold(
          body: Builder(
            builder:
                (context) => TextButton(
                  onPressed: () => showChessPieces(context),
                  child: const Text('open'),
                ),
          ),
        ),
        prefs: await testPrefs(),
        textScale: textScale,
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder inSheet(Finder finder) =>
      find.descendant(of: find.byType(ChessPiecesSheet), matching: finder);

  testWidgets('six pieces, each with its name, its mark and its sentence', (
    tester,
  ) async {
    await open(tester);
    expect(find.text(ChessStrings.piecesTitle(en)), findsOneWidget);
    for (final kind in ChessKind.values) {
      await tester.scrollUntilVisible(
        find.text(ChessStrings.shape(en, kind)),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      expect(inSheet(find.text(ChessStrings.pieceTitle(en, kind))), findsOneWidget);
      expect(inSheet(find.text(ChessStrings.shape(en, kind))), findsOneWidget);
      expect(
        inSheet(
          find.byWidgetPredicate(
            (widget) =>
                widget is ChessPieceMark &&
                widget.piece == ChessPiece(ChessSide.white, kind),
          ),
        ),
        findsOneWidget,
      );
      expect(
        inSheet(
          find.byWidgetPredicate(
            (widget) => widget is ChessPieceDiagram && widget.kind == kind,
          ),
        ),
        findsOneWidget,
      );
    }
    expect(
      [for (final kind in ChessKind.values) ChessStrings.pieceTitle(en, kind)],
      ['Pawn', 'Knight', 'Bishop', 'Rook', 'Queen', 'King'],
    );
  });

  testWidgets('the entries after the pieces: check, checkmate, castling, '
      'taking in passing, promotion and draws', (tester) async {
    await open(tester);
    expect(
      [for (final entry in ChessStrings.piecesEntries(en)) entry.title],
      [
        'Check',
        'Checkmate',
        'Castling',
        'Taking in passing',
        'Promotion',
        'Draws',
      ],
    );
    for (final entry in ChessStrings.piecesEntries(en)) {
      await tester.scrollUntilVisible(
        find.text(entry.body),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      expect(inSheet(find.text(entry.title)), findsOneWidget);
      expect(inSheet(find.text(entry.body)), findsOneWidget);
    }
  });

  testWidgets('each diagram shows its piece in the middle with its dots', (
    tester,
  ) async {
    await open(tester);
    final boards = tester.widgetList<ChessBoard>(
      inSheet(find.byType(ChessBoard)),
    );
    expect(boards, hasLength(6));
    final byKind = {
      for (final board in boards)
        board.position.at(ChessPieceDiagram.middle)!.kind: board,
    };
    expect(byKind.keys.toSet(), ChessKind.values.toSet());
    int sq(String name) => chessSquare(name);
    expect(byKind[ChessKind.knight]!.targets, {
      sq('d6'),
      sq('f6'),
      sq('c5'),
      sq('g5'),
      sq('c3'),
      sq('g3'),
      sq('d2'),
      sq('f2'),
    });
    expect(byKind[ChessKind.king]!.targets, hasLength(8));
    expect(byKind[ChessKind.pawn]!.targets, {sq('e5'), sq('d5'), sq('f5')});
    expect(byKind[ChessKind.pawn]!.captures, {sq('d5'), sq('f5')});
    expect(byKind[ChessKind.rook]!.targets, hasLength(14));
    expect(byKind[ChessKind.bishop]!.targets, hasLength(13));
    expect(byKind[ChessKind.queen]!.targets, hasLength(27));
    for (final board in boards) {
      expect(board.coordinates, isFalse);
      expect(board.onSquare, isNull);
      expect(board.viewer, ChessSide.white);
    }
  });

  testWidgets('the diagrams are excluded from semantics and take no taps', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    for (final diagram in tester.widgetList<ChessPieceDiagram>(
      find.byType(ChessPieceDiagram),
    )) {
      final at = find.byWidget(diagram);
      expect(
        find.ancestor(
          of: find.descendant(of: at, matching: find.byType(ChessBoard)),
          matching: find.byType(ExcludeSemantics),
        ),
        findsWidgets,
      );
      expect(
        find.ancestor(
          of: find.descendant(of: at, matching: find.byType(ChessBoard)),
          matching: find.byType(IgnorePointer),
        ),
        findsWidgets,
      );
    }
    // No square of any diagram is named or offered to a screen reader.
    expect(find.bySemanticsLabel(RegExp(r'on e4')), findsNothing);
    expect(find.bySemanticsLabel(RegExp(r', empty$')), findsNothing);
    expect(find.bySemanticsLabel(RegExp(r'^Move ')), findsNothing);
    // A tap on a diagram reaches nothing in it.
    final first = find.byType(ChessPieceDiagram).first;
    final hits = tester.hitTestOnBinding(tester.getCenter(first));
    expect(
      hits.path.any(
        (entry) =>
            entry.target is RenderObject &&
            find
                .descendant(of: first, matching: find.byType(GestureDetector))
                .evaluate()
                .any((e) => e.renderObject == entry.target),
      ),
      isFalse,
    );
    semantics.dispose();
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets('it fits 320×568 by scrolling, nothing overflowing, at '
        '${scale}x text', (tester) async {
      await open(tester, size: const Size(320, 568), textScale: scale);
      expect(tester.takeException(), isNull);
      final scrollable = find.byType(Scrollable).last;
      await tester.scrollUntilVisible(
        find.text(ChessStrings.piecesEntries(en).last.body),
        200,
        scrollable: scrollable,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // Got it stays on screen under the scrolling list.
      final gotIt = tester.getRect(find.text('Got it'));
      expect(gotIt.bottom, lessThanOrEqualTo(568));
      for (final diagram in tester.widgetList<ChessPieceDiagram>(
        find.byType(ChessPieceDiagram),
      )) {
        final box = tester.getRect(find.byWidget(diagram));
        expect(box.width, diagram.side);
        expect(box.right, lessThanOrEqualTo(320 - 24 + 0.01));
      }
    });
  }
}
