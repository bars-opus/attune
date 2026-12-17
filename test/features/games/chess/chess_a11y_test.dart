import 'dart:async';

import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_play_screen.dart';
import 'package:attune/features/games/chess/presentation/state/chess_prefs.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_board.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_moves_sheet.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/chess_fakes.dart';
import 'support/shell_screens.dart';
import '../support/en.dart';

/// What a screen reader meets on chess: every square named, in reading
/// order, with a tap action on my move; a whole move (a promotion too) made
/// by semantics actions alone; what is announced, each once; check said in
/// words; and the platform's guidelines on the play screen and the result.
void main() {
  setUpAll(loadGameTestFonts);

  final hold = Completer<void>();
  final screens = chessPlayScreens(loadingHold: hold);

  /// The screens that draw a board, and whether it takes a tap.
  const boards = <String, bool>{
    'play_my_move': true,
    'play_selected': true,
    'play_check': true,
    'play_draw_offer': true,
    'play_reason': true,
    'play_failed': true,
    'play_long_name': true,
    'play_their_move': true,
    'play_my_draw_offer': true,
    'play_in_flight': false,
    'result_checkmate': false,
    'result_resignation': false,
    'result_stalemate': false,
    'result_agreement': false,
    'result_repetition': false,
    'result_seventy_five_moves': false,
    'result_insufficient_material': false,
  };

  /// Of those, the ones on my move.
  const myMove = {
    'play_my_move',
    'play_selected',
    'play_check',
    'play_draw_offer',
    'play_reason',
    'play_failed',
    'play_long_name',
  };

  SemanticsData squareData(WidgetTester tester, int square) =>
      tester
          .getSemantics(find.byKey(ChessBoard.squareKey(square)))
          .getSemanticsData();

  /// Taps [label]'s node by its semantics action alone, and settles.
  Future<void> act(WidgetTester tester, String label) async {
    tester.semantics.tap(find.semantics.byLabel(label));
    await tester.pumpAndSettle();
  }

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(ChessBoard)));

  test('the board screens are screens of the list', () {
    expect(boards, isNotEmpty);
    expect(screens.keys, containsAll(boards.keys));
    expect(boards.keys, containsAll(myMove));
  });

  for (final MapEntry(key: name, value: takes) in boards.entries) {
    testWidgets('$name: every square has a spoken name'
        '${myMove.contains(name) ? ', and a tap action' : ''}'
        '${takes ? '' : ', and none takes a tap'}', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpChessScreen(tester, name, screens[name]!);
      if (find.byType(Dialog).evaluate().isNotEmpty) {
        fail('$name has a dialog over its board');
      }
      for (var square = 0; square < 64; square++) {
        final data = squareData(tester, square);
        expect(data.label.trim(), isNotEmpty, reason: '$square');
        expect(
          data.label,
          contains(chessSquareName(square)),
          reason: 'the square is named',
        );
        if (myMove.contains(name)) {
          expect(
            data.hasAction(SemanticsAction.tap),
            isTrue,
            reason: data.label,
          );
          expect(data.hasFlag(SemanticsFlag.isButton), isTrue);
        }
        if (!takes) {
          expect(
            data.hasAction(SemanticsAction.tap),
            isFalse,
            reason: data.label,
          );
        }
      }
      semantics.dispose();
    });
  }

  group('the squares are read from my far left to my near right', () {
    for (final (name, viewer) in [
      ('play_my_move', ChessSide.white),
      ('play_their_move', ChessSide.black),
    ]) {
      testWidgets('$name, as ${ChessStrings.sideName(en, viewer)}', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpChessScreen(tester, name, screens[name]!);
        final ids = <int, int>{
          for (var square = 0; square < 64; square++)
            tester.getSemantics(find.byKey(ChessBoard.squareKey(square))).id:
                square,
        };
        final read = [
          for (final node in tester.semantics.simulatedAccessibilityTraversal())
            if (ids.containsKey(node.id)) ids[node.id]!,
        ];
        expect(read, [
          for (var row = 0; row < 8; row++)
            for (var col = 0; col < 8; col++)
              chessSquareAt(row: row, col: col, viewer: viewer),
        ]);
        // The control: White's first square read is a8, Black's h1.
        expect(
          chessSquareName(read.first),
          viewer == ChessSide.white ? 'a8' : 'h1',
        );
        semantics.dispose();
      });
    }
  });

  group('a whole move can be made by semantics actions alone', () {
    testWidgets('select by action, move by action: the move is sent', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpChessScreen(
        tester,
        'move',
        chessRouterScreen(
          chessMyMove,
          then: (tester, gateway, live) async {
            await act(tester, 'White knight on g1');
            expect(
              find.bySemanticsLabel('White knight on g1, selected'),
              findsOneWidget,
            );
            await act(tester, 'Move knight to f3');
            expect(gateway.count('sendMove'), 1);
            expect(
              gateway.log.lastWhere((c) => c.name == 'sendMove').args['uci'],
              'g1f3',
            );
          },
        ),
      );
      expect(find.bySemanticsLabel('White knight on f3'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a promotion by the picker\'s buttons: the screen reader is '
        'in the picker, four buttons that take focus, the first focused; '
        'nothing is sent until one is chosen', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpChessScreen(
        tester,
        'promotion',
        chessRouterScreen(
          chessPromotionGame,
          then: (tester, gateway, live) async {
            await act(tester, 'White pawn on a7');
            await act(tester, 'Move pawn to a8');
            expect(gateway.count('sendMove'), 0, reason: 'not yet chosen');

            // The picker is a route of its own, named for the screen
            // reader, and the board under it is out of reach.
            final named = find.semantics.byPredicate(
              (node) =>
                  node.hasFlag(SemanticsFlag.scopesRoute) &&
                  node.hasFlag(SemanticsFlag.namesRoute) &&
                  node.label == ChessStrings.promotionTitle(en),
            );
            expect(named, findsOne);
            expect(
              find.semantics.byLabel('White pawn on a7, selected'),
              findsNothing,
            );
            final choices = [
              for (final kind in [
                ChessKind.queen,
                ChessKind.rook,
                ChessKind.bishop,
                ChessKind.knight,
              ])
                tester
                    .getSemantics(
                      find
                          .ancestor(
                            of: find.text(ChessStrings.promoteTo(en, kind)),
                            matching: find.byType(GameSecondaryButton),
                          )
                          .first,
                    )
                    .getSemanticsData(),
            ];
            for (final data in choices) {
              expect(data.hasAction(SemanticsAction.tap), isTrue);
              expect(data.hasFlag(SemanticsFlag.isButton), isTrue);
              expect(data.hasFlag(SemanticsFlag.isFocusable), isTrue);
            }
            expect(choices.first.hasFlag(SemanticsFlag.isFocused), isTrue);

            await act(tester, ChessStrings.promoteTo(en, ChessKind.knight));
            expect(
              gateway.log.lastWhere((c) => c.name == 'sendMove').args['uci'],
              'a7a8n',
            );
          },
        ),
      );
      expect(find.bySemanticsLabel('White knight on a8'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('the picker dismissed puts the pawn back and sends nothing', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpChessScreen(
        tester,
        'promotion',
        chessRouterScreen(
          chessPromotionGame,
          then: (tester, gateway, live) async {
            await act(tester, 'White pawn on a7');
            await act(tester, 'Move pawn to a8');
            await tester.tapAt(const Offset(4, 4));
            await tester.pumpAndSettle();
            expect(find.text(ChessStrings.promotionTitle(en)), findsNothing);
            expect(gateway.count('sendMove'), 0);
          },
        ),
      );
      expect(
        find.bySemanticsLabel('White pawn on a7, selected'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('a8, empty'), findsNothing);
      semantics.dispose();
    });
  });

  testWidgets('"Show where pieces can go" off hides the dots, not the words: '
      'each square still says where the piece can go', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpChessScreen(tester, 'play_my_move', screens['play_my_move']!);
    containerOf(tester).read(chessShowMovesProvider.notifier).set(false);
    await tester.pumpAndSettle();
    await act(tester, 'White knight on g1');
    // Nothing drawn …
    expect(chessBoardOf(tester).targets, isEmpty);
    expect(chessBoardOf(tester).captures, isEmpty);
    // … and everything said.
    expect(find.bySemanticsLabel('Move knight to f3'), findsOneWidget);
    expect(find.bySemanticsLabel('Move knight to h3'), findsOneWidget);
    // The control: on, the same.
    containerOf(tester).read(chessShowMovesProvider.notifier).set(true);
    await tester.pumpAndSettle();
    expect(chessBoardOf(tester).targets, {
      chessSquare('e2'),
      chessSquare('f3'),
      chessSquare('h3'),
    });
    expect(find.bySemanticsLabel('Move knight to f3'), findsOneWidget);
    semantics.dispose();
  });

  group('the status sentence, a reason and the partner\'s move are '
      'announced, each once', () {
    testWidgets('the status sentence is one live region, never also '
        'announced', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpChessScreen(tester, 'play_my_move', screens['play_my_move']!);
      final live = find.semantics.byPredicate(
        (node) =>
            node.hasFlag(SemanticsFlag.isLiveRegion) &&
            node.label.contains(ChessStrings.yourMove(en)),
      );
      expect(live, findsOne);
      expect(
        tester.takeAnnouncements().map((a) => a.message),
        isNot(contains(ChessStrings.yourMove(en))),
      );
      semantics.dispose();
    });

    testWidgets('a reason is announced once, and is no live region', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpChessScreen(tester, 'play_my_move', screens['play_my_move']!);
      tester.takeAnnouncements();
      await act(tester, 'White knight on g1');
      await act(tester, 'g3, empty');
      final teach =
          tester
              .widget<Text>(
                find.descendant(
                  of: find.byKey(ChessPlayScreen.teachKey),
                  matching: find.byType(Text),
                ),
              )
              .data!;
      final said = tester.takeAnnouncements().map((a) => a.message).toList();
      expect(said.where((m) => m == teach), hasLength(1));
      expect(
        find.semantics.byPredicate(
          (node) =>
              node.hasFlag(SemanticsFlag.isLiveRegion) &&
              node.label.contains(teach),
        ),
        findsNothing,
      );
      semantics.dispose();
    });

    testWidgets('the partner\'s move is announced once', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpChessScreen(tester, 'play_my_move', screens['play_my_move']!);
      final said = tester.takeAnnouncements().map((a) => a.message).toList();
      const sentence = 'Ama moved a pawn to e5.';
      expect(said.where((m) => m == sentence), hasLength(1), reason: '$said');
      expect(find.byKey(ChessPlayScreen.sentenceKey), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a promotion that captures names both', (tester) async {
      final semantics = tester.ensureSemantics();
      // Ama (White) takes my rook on h8 with her pawn and makes a queen.
      final game = const ChessFacts(
        initiatorId: chessPartner,
        whiteId: chessPartner,
        currentTurn: chessPartner,
      ).after([
        'h2h4', 'g7g5', 'h4g5', 'h7h6', 'g5h6', 'f8g7', 'h6g7', 'g8f6', //
        'g7h8q',
      ]);
      await pumpChessScreen(tester, 'capture', chessRouterScreen(game));
      final said = tester.takeAnnouncements().map((a) => a.message).toList();
      const sentence =
          "Ama's pawn took your rook on h8 and became a queen. "
          'You are in check.';
      expect(said, contains(sentence));
      semantics.dispose();
    });
  });

  testWidgets('check is never told by colour alone: the sentence and the '
      'king\'s square say it', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpChessScreen(tester, 'play_check', screens['play_check']!);
    expect(
      find.descendant(
        of: find.byKey(ChessPlayScreen.statusKey),
        matching: find.textContaining(ChessStrings.youInCheck(en)),
      ),
      findsOneWidget,
    );
    expect(
      squareData(tester, chessSquare('e1')).label,
      'White king on e1, in check',
    );
    // The control: with no check, neither says it.
    await tester.pumpWidget(const SizedBox());
    await pumpChessScreen(tester, 'play_my_move', screens['play_my_move']!);
    expect(find.textContaining(ChessStrings.youInCheck(en)), findsNothing);
    expect(squareData(tester, chessSquare('e1')).label, 'White king on e1');
    semantics.dispose();
  });

  testWidgets('the newest move in the move list says it is the newest', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpChessScreen(tester, 'moves_sheet', screens['moves_sheet']!);
    final newest =
        tester
            .getSemantics(find.byKey(ChessMovesSheet.rowKey(12)))
            .getSemanticsData()
            .label;
    expect(newest, contains('newest'));
    expect(
      tester
          .getSemantics(find.byKey(ChessMovesSheet.rowKey(11)))
          .getSemanticsData()
          .label,
      isNot(contains('newest')),
    );
    semantics.dispose();
  });

  group('the platform\'s guidelines', () {
    for (final name in [
      'play_my_move',
      'play_draw_offer',
      'result_checkmate',
    ]) {
      testWidgets('$name: the tap targets that are not board squares meet '
          'the platform\'s guideline', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpChessScreen(tester, name, screens[name]!);
        final squares = {
          for (var square = 0; square < 64; square++)
            tester.getSemantics(find.byKey(ChessBoard.squareKey(square))).id,
        };
        // The 64 squares are left out: they cannot be 48 px on a phone (8
        // of them across 280 px), and each one carries its semantics tap,
        // so a screen reader reaches every one by name, not by size.
        await expectLater(
          tester,
          meetsGuideline(_TapTargetsBesideTheBoard(squares)),
        );
        semantics.dispose();
      });

      testWidgets('$name: labelled controls and text contrast', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpChessScreen(tester, name, screens[name]!);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });
    }
  });
}

/// The platform's 48 px tap target guideline, less the board's squares.
class _TapTargetsBesideTheBoard extends MinimumTapTargetGuideline {
  const _TapTargetsBesideTheBoard(this.squares)
    : super(
        size: const Size(48, 48),
        link: 'https://support.google.com/accessibility/android/answer/7101858',
      );

  final Set<int> squares;

  @override
  bool shouldSkipNode(SemanticsNode node) =>
      squares.contains(node.id) || super.shouldSkipNode(node);
}
