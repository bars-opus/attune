import 'dart:ui' as ui;

import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';

int sq(String name) => chessSquare(name);

/// The labelled square nodes in traversal order.
List<SemanticsNode> squareNodes(WidgetTester tester) {
  final out = <SemanticsNode>[];
  void walk(SemanticsNode node) {
    final label = node.label;
    if (RegExp(
      r'^((White|Black) \w+ on [a-h][1-8]|[a-h][1-8], empty|Move )',
    ).hasMatch(label)) {
      out.add(node);
    }
    for (final child in node.debugListChildrenInOrder(
      DebugSemanticsDumpOrder.traversalOrder,
    )) {
      walk(child);
    }
  }

  walk(tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
  return out;
}

void main() {
  Future<void> pumpBoard(
    WidgetTester tester, {
    ChessPosition? position,
    ChessSide viewer = ChessSide.white,
    int? selected,
    Set<int> targets = const {},
    Set<int> captures = const {},
    int? checkSquare,
    ValueChanged<int>? onSquare,
    double side = 320,
    double textScale = 1,
    Key? boundary,
  }) async {
    useSurface(tester, Size(side, side));
    await tester.pumpWidget(
      gameHost(
        Scaffold(
          body: Center(
            child: RepaintBoundary(
              key: boundary,
              child: SizedBox.square(
                dimension: side,
                child: ChessBoard(
                  position: position ?? ChessPosition.start,
                  viewer: viewer,
                  selected: selected,
                  targets: targets,
                  captures: captures,
                  checkSquare: checkSquare,
                  onSquare: onSquare,
                ),
              ),
            ),
          ),
        ),
        prefs: await testPrefs(),
        textScale: textScale,
      ),
    );
  }

  test("White sees a1 at the bottom left, Black sees h8 there", () {
    expect(chessSquareAt(row: 7, col: 0, viewer: ChessSide.white), sq('a1'));
    expect(chessSquareAt(row: 0, col: 0, viewer: ChessSide.white), sq('a8'));
    expect(chessSquareAt(row: 7, col: 0, viewer: ChessSide.black), sq('h8'));
    expect(chessSquareAt(row: 0, col: 0, viewer: ChessSide.black), sq('h1'));
    expect(chessSquareAt(row: 0, col: 7, viewer: ChessSide.black), sq('a1'));
  });

  for (final viewer in ChessSide.values) {
    testWidgets(
      'a tap on a square reports that square, on either side of the board '
      '(${viewer.name})',
      (tester) async {
        final taps = <int>[];
        await pumpBoard(tester, viewer: viewer, onSquare: taps.add);
        final board = tester.getRect(find.byType(ChessBoard));
        final inset = board.width * 0.1;
        await tester.tapAt(board.bottomLeft + Offset(inset, -inset));
        await tester.tapAt(board.topRight + Offset(-inset, inset));
        final white = viewer == ChessSide.white;
        expect(taps, [
          white ? sq('a1') : sq('h8'),
          white ? sq('h8') : sq('a1'),
        ]);
      },
    );
  }

  testWidgets('every square has a name', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpBoard(tester, onSquare: (_) {});
    expect(squareNodes(tester), hasLength(64));
    expect(find.bySemanticsLabel('White knight on g1'), findsOneWidget);
    expect(find.bySemanticsLabel('Black queen on d8'), findsOneWidget);
    expect(find.bySemanticsLabel('e4, empty'), findsOneWidget);
    handle.dispose();
  });

  for (final viewer in ChessSide.values) {
    testWidgets("squares are read from the viewer's far left (${viewer.name})", (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpBoard(tester, viewer: viewer, onSquare: (_) {});
      final nodes = squareNodes(tester);
      expect(
        nodes.first.label,
        viewer == ChessSide.white ? 'Black rook on a8' : 'White rook on h1',
      );
      expect(
        nodes.last.label,
        viewer == ChessSide.white ? 'White rook on h1' : 'Black rook on a8',
      );
      handle.dispose();
    });
  }

  testWidgets('a selected piece and where it can go are said', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpBoard(
      tester,
      selected: sq('g1'),
      targets: {sq('f3'), sq('h3')},
      onSquare: (_) {},
    );
    expect(find.bySemanticsLabel('White knight on g1, selected'), findsOneWidget);
    expect(find.bySemanticsLabel('Move knight to f3'), findsOneWidget);
    expect(find.bySemanticsLabel('Move knight to h3'), findsOneWidget);
    expect(find.bySemanticsLabel('f3, empty'), findsNothing);
    handle.dispose();
  });

  testWidgets('a capture is said', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpBoard(
      tester,
      position: ChessPosition.fromFen(
        'rnbqkbnr/ppp1pppp/8/3p4/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2',
      ),
      selected: sq('e4'),
      targets: {sq('e5')},
      captures: {sq('d5')},
      onSquare: (_) {},
    );
    expect(
      find.bySemanticsLabel('Move pawn to d5 and capture the pawn'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Move pawn to e5'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('check is said, not only coloured', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpBoard(
      tester,
      position: ChessPosition.fromFen(
        'rnb1kbnr/pppp1ppp/8/4p3/6Pq/5P2/PPPPP2P/RNBQKBNR w KQkq - 1 3',
      ),
      checkSquare: sq('e1'),
      onSquare: (_) {},
    );
    expect(find.bySemanticsLabel('White king on e1, in check'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a board with no onSquare takes no taps and offers no buttons', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpBoard(tester);
    final nodes = squareNodes(tester);
    expect(nodes, hasLength(64));
    for (final node in nodes) {
      final data = node.getSemanticsData();
      expect(data.hasAction(SemanticsAction.tap), isFalse, reason: node.label);
      expect(data.hasFlag(SemanticsFlag.isButton), isFalse, reason: node.label);
    }
    handle.dispose();
  });

  testWidgets('a board with onSquare offers each square as a button', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpBoard(tester, onSquare: (_) {});
    for (final node in squareNodes(tester)) {
      final data = node.getSemanticsData();
      expect(data.hasAction(SemanticsAction.tap), isTrue, reason: node.label);
    }
    handle.dispose();
  });

  testWidgets('the squares are at least 34 wide at 320 and 42 at 390', (
    tester,
  ) async {
    for (final (side, least) in [(320.0, 34.0), (390.0, 42.0)]) {
      await pumpBoard(tester, side: side, onSquare: (_) {});
      final square = tester.getSize(find.byKey(ChessBoard.squareKey(sq('e4'))));
      expect(square.width, greaterThanOrEqualTo(least), reason: '$side');
      expect(square.height, greaterThanOrEqualTo(least), reason: '$side');
    }
  });

  testWidgets('the coordinates do not grow with text', (tester) async {
    Future<List<int>> shot(double scale) async {
      const key = ValueKey('board');
      await pumpBoard(tester, textScale: scale, boundary: key);
      final boundary =
          tester.renderObject(find.byKey(key)) as RenderRepaintBoundary;
      return (await tester.runAsync(() async {
        final image = await boundary.toImage();
        final bytes = await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        image.dispose();
        return bytes!.buffer.asUint8List().toList();
      }))!;
    }

    final plain = await shot(1);
    final large = await shot(1.3);
    expect(large, plain);
  });
}
