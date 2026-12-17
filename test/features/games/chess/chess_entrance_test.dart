import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_play_screen.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_board.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import 'chess_board_test.dart' show squareNodes;
import 'support/chess_fakes.dart';
import 'support/chess_router_host.dart';
import 'support/shell_screens.dart';
import '../support/en.dart';

int _sq(String name) => chessSquare(name);

/// e4 e5 f3 Qh4+: White in check, Black's queen just moved.
const String _foolsMate =
    'rnb1kbnr/pppp1ppp/8/4p3/6Pq/5P2/PPPPP2P/RNBQKBNR w KQkq - 1 3';

/// The board's entrance when the game opens (owner 2026-12-15), as Snakes'
/// board landing: its times ([ChessBoardIntro]); the board drawn along it,
/// from either side, on the start position and part-way through a game,
/// and at its end exactly as a board that never moved; and the play screen
/// running it once on opening -- never again on a move, a new reading or a
/// sheet closed -- with nothing of it under Reduce Motion.
void main() {
  setUpAll(loadGameTestFonts);

  // The timeline is in milliseconds; the run goes 0 to 1.
  double ms(double at) => at / ChessBoardIntro.length.inMilliseconds;

  group('the times', () {
    test('it is quick: between 0.9 and 1.4 s, half of Snakes\' or less', () {
      expect(
        ChessBoardIntro.length.inMilliseconds,
        inInclusiveRange(900, 1400),
      );
    });

    test('at its start nothing is drawn but the frame\'s ground', () {
      for (var row = 0; row < 8; row++) {
        for (var col = 0; col < 8; col++) {
          expect(ChessBoardIntro.laid(0, row, col), 0);
        }
      }
      for (final kind in ChessKind.values) {
        expect(ChessBoardIntro.dropped(0, kind, 0).opacity, 0);
      }
      expect(ChessBoardIntro.marks(0), 0);
      expect(ChessBoardIntro.crowned(0), 0);
    });

    test('at its end every square is laid, every piece stands and every '
        'mark is whole', () {
      for (var row = 0; row < 8; row++) {
        for (var col = 0; col < 8; col++) {
          expect(ChessBoardIntro.laid(1, row, col), 1);
        }
      }
      for (final kind in ChessKind.values) {
        for (var col = 0; col < 8; col++) {
          final drop = ChessBoardIntro.dropped(1, kind, col);
          expect(drop.atRest, isTrue, reason: '${kind.name} in $col');
          expect(identical(drop, ChessPieceDrop.rest), isTrue);
        }
      }
      expect(ChessBoardIntro.marks(1), 1);
      expect(ChessBoardIntro.crowned(1), 0);
    });

    test('the squares are laid from the near left corner to the far right '
        'one, a diagonal at a time', () {
      final t = ms(200);
      final nearLeft = ChessBoardIntro.laid(t, 7, 0);
      final middle = ChessBoardIntro.laid(t, 4, 3);
      final farRight = ChessBoardIntro.laid(t, 0, 7);
      expect(nearLeft, greaterThan(middle));
      expect(middle, greaterThan(farRight));
      // One diagonal, one time.
      expect(ChessBoardIntro.laid(t, 5, 1), ChessBoardIntro.laid(t, 7, 3));
      // Never back.
      for (var row = 0; row < 8; row++) {
        for (var col = 0; col < 8; col++) {
          var before = 0.0;
          for (var at = 0.0; at <= 1300; at += 10) {
            final now = ChessBoardIntro.laid(ms(at), row, col);
            expect(now, greaterThanOrEqualTo(before));
            before = now;
          }
        }
      }
    });

    test('no piece is in sight before its square is all but laid', () {
      for (var row = 0; row < 8; row++) {
        for (var col = 0; col < 8; col++) {
          for (final kind in ChessKind.values) {
            for (var at = 0.0; at <= 1300; at += 5) {
              if (ChessBoardIntro.dropped(ms(at), kind, col).opacity > 0) {
                expect(
                  ChessBoardIntro.laid(ms(at), row, col),
                  greaterThan(0.98),
                  reason: '${kind.name} at row $row, col $col, $at ms',
                );
                break;
              }
            }
          }
        }
      }
    });

    test('the pawns land first, left to right; then the rooks, the knights, '
        'the bishops, the queen; the king last', () {
      final pawns = [
        for (var col = 0; col < 8; col++)
          ChessBoardIntro.landsAt(ChessKind.pawn, col),
      ];
      for (var col = 1; col < 8; col++) {
        expect(pawns[col], greaterThan(pawns[col - 1]));
      }
      final order = [
        ChessKind.rook,
        ChessKind.knight,
        ChessKind.bishop,
        ChessKind.queen,
        ChessKind.king,
      ];
      var before = pawns.last;
      for (final kind in order) {
        for (var col = 0; col < 8; col++) {
          final lands = ChessBoardIntro.landsAt(kind, col);
          expect(lands, greaterThan(before), reason: kind.name);
        }
        before = ChessBoardIntro.landsAt(kind, 0);
      }
    });

    test('a piece comes down: higher, larger and fainter at first, with a '
        'shadow that gathers, then goes once it stands', () {
      for (final kind in ChessKind.values) {
        final lands = ChessBoardIntro.landsAt(kind, 3);
        final early = ChessBoardIntro.dropped(ms(lands - 200), kind, 3);
        final late = ChessBoardIntro.dropped(ms(lands - 40), kind, 3);
        expect(early.lift, greaterThan(late.lift), reason: kind.name);
        expect(late.lift, greaterThan(0));
        expect(early.scale, greaterThan(late.scale));
        expect(late.scale, greaterThan(1));
        expect(early.opacity, lessThan(1));
        expect(late.opacity, 1);
        expect(late.shadow, greaterThan(early.shadow));
        // Landed: on its square at its own size, the shadow going.
        final landed = ChessBoardIntro.dropped(ms(lands + 75), kind, 3);
        expect(landed.scale, 1);
        expect(landed.opacity, 1);
        expect(landed.lift, lessThan(0.1), reason: 'a small hop');
        expect(landed.shadow, inExclusiveRange(0, 1));
        expect(
          ChessBoardIntro.dropped(ms(lands + 160), kind, 3).atRest,
          isTrue,
        );
      }
      // The king from highest.
      double high(ChessKind kind) =>
          ChessBoardIntro.dropped(
            ms(ChessBoardIntro.landsAt(kind, 0) - 200),
            kind,
            0,
          ).lift;
      expect(high(ChessKind.king), greaterThan(high(ChessKind.queen)));
      expect(high(ChessKind.queen), greaterThan(high(ChessKind.rook)));
    });

    test('the marks wait until the last piece has landed', () {
      var last = 0.0;
      for (final kind in ChessKind.values) {
        for (var col = 0; col < 8; col++) {
          final lands = ChessBoardIntro.landsAt(kind, col);
          if (lands > last) last = lands;
        }
      }
      expect(last, ChessBoardIntro.landsAt(ChessKind.king, 0));
      expect(ChessBoardIntro.marks(ms(last)), 0);
      expect(ChessBoardIntro.marks(ms(last + 100)), inExclusiveRange(0, 1));
      // The king's ring spreads as it lands, and is gone by the end.
      expect(ChessBoardIntro.crowned(ms(last - 1)), 0);
      expect(ChessBoardIntro.crowned(ms(last + 60)), inExclusiveRange(0, 1));
      expect(ChessBoardIntro.crowned(ms(last + 181)), 0);
    });
  });

  group('the board drawn along it', () {
    const boundary = ValueKey('entrance-board');

    Future<AnimationController> pumpBoard(
      WidgetTester tester, {
      required double? at,
      ChessPosition? position,
      ChessSide viewer = ChessSide.white,
      ({int from, int to})? lastMove,
      int? checkSquare,
      int? selected,
      Set<int> targets = const {},
      Set<int> captures = const {},
      ValueChanged<int>? onSquare,
    }) async {
      useSurface(tester, const Size(320, 320));
      final intro = AnimationController(
        vsync: tester,
        duration: ChessBoardIntro.length,
      );
      addTearDown(intro.dispose);
      if (at != null) intro.value = at;
      await tester.pumpWidget(
        gameHost(
          Scaffold(
            backgroundColor: GameTheme.ground,
            body: Center(
              child: RepaintBoundary(
                key: boundary,
                child: SizedBox.square(
                  dimension: 320,
                  child: ChessBoard(
                    position: position ?? ChessPosition.start,
                    viewer: viewer,
                    lastMove: lastMove,
                    checkSquare: checkSquare,
                    selected: selected,
                    targets: targets,
                    captures: captures,
                    onSquare: onSquare,
                    intro: at == null ? null : intro,
                  ),
                ),
              ),
            ),
          ),
          prefs: await testPrefs(),
        ),
      );
      return intro;
    }

    Future<Uint8List> shot(WidgetTester tester) async {
      final box =
          tester.renderObject(find.byKey(boundary)) as RenderRepaintBoundary;
      return (await tester.runAsync(() async {
        final image = await box.toImage();
        final bytes = await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        image.dispose();
        return bytes!.buffer.asUint8List();
      }))!;
    }

    /// The colour at ([dx], [dy]) of the 320 board, as 0xRRGGBB.
    int inkAt(Uint8List shot, double dx, double dy) {
      final i = (dy.round() * 320 + dx.round()) * 4;
      return shot[i] << 16 | shot[i + 1] << 8 | shot[i + 2];
    }

    for (final viewer in ChessSide.values) {
      testWidgets('at its end it is drawn exactly as a board that never '
          'moved: the start, and a game part-way with every mark '
          '(${viewer.name} at the bottom)', (tester) async {
        final midGame = ChessPosition.fromFen(_foolsMate);
        for (final position in [ChessPosition.start, midGame]) {
          final marked = identical(position, midGame);
          Future<Uint8List> at(double? value) async {
            await pumpBoard(
              tester,
              at: value,
              position: position,
              viewer: viewer,
              lastMove: marked ? (from: _sq('d8'), to: _sq('h4')) : null,
              checkSquare: marked ? _sq('e1') : null,
              selected: marked ? _sq('g2') : null,
              targets: marked ? {_sq('g3')} : const {},
              captures: marked ? {_sq('h4')} : const {},
            );
            return shot(tester);
          }

          final still = await at(null);
          expect(await at(1), still);
          // The control: part-way it is another picture.
          expect(await at(0.5), isNot(still));
        }
      });
    }

    testWidgets('run by its clock, it ends as the still board', (tester) async {
      await pumpBoard(tester, at: null);
      final still = await shot(tester);
      final intro = await pumpBoard(tester, at: 0);
      unawaited(intro.forward());
      await tester.pump();
      await tester.pump(ChessBoardIntro.length ~/ 2);
      expect(await shot(tester), isNot(still));
      await tester.pump(ChessBoardIntro.length ~/ 2);
      await tester.pump(const Duration(milliseconds: 1));
      expect(intro.status, AnimationStatus.completed);
      expect(tester.hasRunningAnimations, isFalse);
      expect(await shot(tester), still);
    });

    testWidgets('every square is named and takes a tap from the first '
        'frame, before anything of it is drawn', (tester) async {
      final handle = tester.ensureSemantics();
      final taps = <int>[];
      await pumpBoard(
        tester,
        at: 0,
        position: ChessPosition.fromFen(_foolsMate),
        checkSquare: _sq('e1'),
        onSquare: taps.add,
      );
      final nodes = squareNodes(tester);
      expect(nodes, hasLength(64));
      expect(nodes.first.label, 'Black rook on a8');
      expect(nodes.last.label, 'White rook on h1');
      for (final node in nodes) {
        final data = node.getSemanticsData();
        expect(data.hasAction(SemanticsAction.tap), isTrue, reason: node.label);
        expect(data.hasFlag(SemanticsFlag.isButton), isTrue);
      }
      expect(
        find.bySemanticsLabel('White king on e1, in check'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Black queen on h4'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Black queen on h4'));
      expect(taps, [_sq('h4')]);
      handle.dispose();
    });

    testWidgets('part-way: the near squares are laid and the far ones are '
        'not; then the pawns stand while the king\'s square is still bare; '
        'and the last move is tinted only at the end', (tester) async {
      // White at the bottom; a square is 35 wide inside the frame.
      final intro = await pumpBoard(
        tester,
        at: 0,
        position: ChessPosition.fromFen(
          'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2',
        ),
        lastMove: (from: _sq('e7'), to: _sq('e5')),
      );
      final a3 = tester.getCenter(find.byKey(ChessBoard.squareKey(_sq('a3'))));
      final g6 = tester.getCenter(find.byKey(ChessBoard.squareKey(_sq('g6'))));
      final e7 = tester.getCenter(find.byKey(ChessBoard.squareKey(_sq('e7'))));
      final e1 = tester.getCenter(find.byKey(ChessBoard.squareKey(_sq('e1'))));
      final a2 = tester.getCenter(find.byKey(ChessBoard.squareKey(_sq('a2'))));
      Future<Uint8List> at(double value) async {
        intro.value = ms(value);
        await tester.pump();
        return shot(tester);
      }

      final rest = await at(1300);
      final dark = inkAt(rest, a3.dx, a3.dy);
      final light = inkAt(rest, g6.dx, g6.dy);
      expect(dark, 0x7FBFC7);
      expect(light, 0xF3F6F6);

      // 330 ms: a3 (the third diagonal) is laid; g6 (the twelfth) is
      // barely begun.
      final early = await at(330);
      expect(inkAt(early, a3.dx, a3.dy), dark);
      expect(inkAt(early, g6.dx, g6.dy), isNot(light));

      // 700 ms: every square laid, the a pawn stands, no king yet, and the
      // last move's square is not yet tinted.
      final middle = await at(700);
      expect(inkAt(middle, g6.dx, g6.dy), light);
      expect(inkAt(middle, a2.dx, a2.dy), inkAt(rest, a2.dx, a2.dy));
      expect(inkAt(middle, e1.dx, e1.dy), dark, reason: 'e1 is a dark square');
      expect(inkAt(rest, e1.dx, e1.dy), isNot(dark), reason: 'the king');
      expect(inkAt(middle, e7.dx, e7.dy), dark, reason: 'no tint yet');
      expect(inkAt(rest, e7.dx, e7.dy), isNot(dark), reason: 'the tint');

      // 1130 ms: the king has landed; still no tint.
      final landed = await at(1130);
      expect(inkAt(landed, e7.dx, e7.dy), dark);
      expect(inkAt(landed, e1.dx, e1.dy), isNot(dark));
    });

    testWidgets('it writes nothing of its own: the board\'s sixteen '
        'coordinates and no other text, and at its end no layer is left', (
      tester,
    ) async {
      final intro = await pumpBoard(
        tester,
        at: 0,
        position: ChessPosition.fromFen(_foolsMate),
        lastMove: (from: _sq('d8'), to: _sq('h4')),
        checkSquare: _sq('e1'),
      );
      final painter =
          tester
              .widgetList<CustomPaint>(
                find.descendant(
                  of: find.byType(ChessBoard),
                  matching: find.byType(CustomPaint),
                ),
              )
              .first
              .painter!;
      List<String> callsAt(double value) {
        intro.value = value;
        final canvas = RecordingCanvas();
        painter.paint(canvas, const Size(280, 280));
        return canvas.unmodelled;
      }

      int texts(List<String> calls) =>
          calls.where((call) => call.contains('drawParagraph')).length;

      expect(texts(callsAt(0)), 0);
      var before = 0;
      for (var at = 0.0; at <= 1300; at += 20) {
        final written = texts(callsAt(ms(at)));
        expect(written, lessThanOrEqualTo(16), reason: '$at ms');
        expect(written, greaterThanOrEqualTo(before), reason: '$at ms');
        before = written;
      }
      final rest = callsAt(1);
      expect(texts(rest), 16);
      expect(rest.where((call) => call.contains('saveLayer')), isEmpty);
      // Part-way it does fade pieces in: the control.
      expect(
        callsAt(ms(600)).where((call) => call.contains('saveLayer')),
        isNotEmpty,
      );
    });

    // The pictures of the board at rest, taken by chess_board_golden_test:
    // a board whose entrance has run is each of them again.
    final still = <String, ChessBoard Function(Animation<double> intro)>{
      'board_start_white.phone':
          (intro) => ChessBoard(
            position: ChessPosition.start,
            viewer: ChessSide.white,
            intro: intro,
          ),
      'board_start_black.phone':
          (intro) => ChessBoard(
            position: ChessPosition.start,
            viewer: ChessSide.black,
            intro: intro,
          ),
      'board_check.phone':
          (intro) => ChessBoard(
            position: ChessPosition.fromFen(_foolsMate),
            viewer: ChessSide.white,
            checkSquare: _sq('e1'),
            lastMove: (from: _sq('d8'), to: _sq('h4')),
            intro: intro,
          ),
      'board_last_move.phone':
          (intro) => ChessBoard(
            position: ChessPosition.fromFen(
              'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1',
            ),
            viewer: ChessSide.black,
            lastMove: (from: _sq('e2'), to: _sq('e4')),
            intro: intro,
          ),
      'board_selected.phone':
          (intro) => ChessBoard(
            position: ChessPosition.start,
            viewer: ChessSide.white,
            selected: _sq('g1'),
            targets: {_sq('f3'), _sq('h3')},
            intro: intro,
          ),
    };
    for (final MapEntry(key: name, value: build) in still.entries) {
      testWidgets(
        'after its entrance the board is the picture $name',
        (tester) async {
          useSurface(tester, phone);
          final intro = AnimationController(
            vsync: tester,
            duration: ChessBoardIntro.length,
          );
          addTearDown(intro.dispose);
          await tester.pumpWidget(
            gameHost(
              Scaffold(
                backgroundColor: GameTheme.ground,
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: build(intro),
                  ),
                ),
              ),
              prefs: await testPrefs(),
            ),
          );
          unawaited(intro.forward());
          await tester.pump();
          await tester.pump(
            ChessBoardIntro.length + const Duration(milliseconds: 1),
          );
          expect(intro.status, AnimationStatus.completed);
          await expectLater(
            find.byType(Scaffold),
            matchesGoldenFile('goldens/$name.png'),
          );
        },
        skip: !Platform.isMacOS,
      );
    }
  });

  group('the play screen', () {
    late FakeChessGateway gateway;
    late ChessPassThrough via;
    late ControlledLive live;

    setUp(() {
      gateway = FakeChessGateway();
      via = ChessPassThrough(gateway);
      live = ControlledLive();
    });

    Widget step(ChessReading reading) =>
        ChessPlayScreen(reading: reading, partnerName: 'Ama');

    /// The game opened with its opening read held, then let through: the
    /// play screen's first frame.
    Future<void> open(
      WidgetTester tester, {
      ChessFacts game = const ChessFacts(),
      bool reduceMotion = false,
    }) async {
      gateway.game = game;
      final opening = Completer<void>();
      via.state = opening;
      await pumpChessStep(
        tester,
        overrides: chessOverrides(gateway: gateway, via: via),
        live: live,
        step: step,
        reduceMotion: reduceMotion,
      );
      expect(find.byType(ChessPlayScreen), findsNothing);
      opening.complete();
      for (
        var frame = 0;
        frame < 10 && find.byType(ChessPlayScreen).evaluate().isEmpty;
        frame++
      ) {
        await tester.pump();
      }
      expect(find.byType(ChessPlayScreen), findsOneWidget);
    }

    ChessBoard boardOf(WidgetTester tester) =>
        tester.widget<ChessBoard>(find.byType(ChessBoard));

    Finder square(String label) => find.bySemanticsLabel(label);

    /// Through the entrance: a hair past its length (a run is over on the
    /// first frame after its end).
    Future<void> through(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(
        ChessBoardIntro.length + const Duration(milliseconds: 1),
      );
    }

    testWidgets('under Reduce Motion there is no entrance: the first frame '
        'is the whole board, and nothing is asked for after it', (
      tester,
    ) async {
      await open(tester, reduceMotion: true);
      final intro = boardOf(tester).intro!;
      expect(intro.value, 1);
      expect(intro.status, AnimationStatus.completed);
      expect(tester.hasRunningAnimations, isFalse, reason: 'no clock runs');
      expect(boardOf(tester).onSquare, isNotNull);
      // The screen comes to rest with no time passing (a frame or two of
      // its own after the read, as ever), and time then changes nothing.
      var frames = 0;
      while (tester.binding.hasScheduledFrame && frames < 4) {
        await tester.pump();
        frames++;
        expect(tester.hasRunningAnimations, isFalse);
      }
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pump(ChessBoardIntro.length);
      expect(boardOf(tester).intro!.value, 1);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('opening the game runs the entrance once, and it ends', (
      tester,
    ) async {
      await open(tester);
      final intro = boardOf(tester).intro!;
      expect(intro.value, 0);
      expect(intro.status, AnimationStatus.forward);
      await tester.pump();
      await tester.pump(ChessBoardIntro.length ~/ 2);
      expect(intro.value, inExclusiveRange(0.4, 0.6));
      await tester.pump(
        ChessBoardIntro.length ~/ 2 + const Duration(milliseconds: 1),
      );
      expect(intro.value, 1);
      expect(intro.status, AnimationStatus.completed);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('the squares are named, and buttons, from the first frame '
        'of the entrance', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester);
      expect(boardOf(tester).intro!.value, 0);
      final nodes = squareNodes(tester);
      expect(nodes, hasLength(64));
      for (final node in nodes) {
        expect(
          node.getSemanticsData().hasAction(SemanticsAction.tap),
          isTrue,
          reason: node.label,
        );
      }
      expect(square('White knight on g1'), findsOneWidget);
      // The same nodes once it has run: nothing was built a second time.
      final ids = [for (final node in nodes) node.id];
      await through(tester);
      expect([for (final node in squareNodes(tester)) node.id], ids);
      handle.dispose();
    });

    testWidgets('it is not run again: not by my move, the partner\'s move, '
        'a new reading, or a sheet opened and closed', (tester) async {
      await open(tester);
      final state = tester.state(find.byType(ChessPlayScreen));
      final intro = boardOf(tester).intro!;
      final runs = <AnimationStatus>[];
      intro.addStatusListener(runs.add);
      await through(tester);
      expect(runs, [AnimationStatus.completed]);

      // My move.
      await tester.tap(square('White knight on g1'));
      await tester.pump();
      await tester.tap(square('Move knight to f3'));
      await tester.pump();
      expect(boardOf(tester).intro!.value, 1);
      await tester.pumpAndSettle();
      expect(square('White knight on f3'), findsOneWidget);

      // The partner's, live; and a live event that changes nothing.
      gateway.partnerMoves('e7e5');
      live.fire();
      await tester.pump();
      await tester.pump();
      expect(boardOf(tester).intro!.value, 1);
      await tester.pumpAndSettle();
      expect(square('Black pawn on e5'), findsOneWidget);
      live.fire();
      await tester.pumpAndSettle();

      // A sheet over the board, and back.
      await tester.ensureVisible(find.text(ChessStrings.seeMoves(en)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ChessStrings.seeMoves(en)));
      await tester.pumpAndSettle();
      expect(find.text(ChessStrings.movesTitle(en)), findsOneWidget);
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.text(ChessStrings.movesTitle(en)), findsNothing);

      expect(tester.state(find.byType(ChessPlayScreen)), same(state));
      expect(identical(boardOf(tester).intro, intro), isTrue);
      expect(intro.value, 1);
      expect(runs, [AnimationStatus.completed], reason: 'one run, no more');
    });

    testWidgets('a tap on a square ends the entrance at once, and is the '
        'tap it would have been', (tester) async {
      await open(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(boardOf(tester).intro!.value, inExclusiveRange(0, 1));
      await tester.tap(square('White knight on g1'));
      await tester.pump();
      expect(boardOf(tester).intro!.value, 1);
      expect(boardOf(tester).selected, _sq('g1'));
      expect(boardOf(tester).targets, {_sq('f3'), _sq('h3')});
      await tester.pumpAndSettle();
      expect(boardOf(tester).intro!.value, 1);
    });

    testWidgets('the partner\'s last move waits for the board, then is '
        'replayed: the pieces arrive where they stood before it', (
      tester,
    ) async {
      await open(tester, game: const ChessFacts().after(['e2e4', 'e7e5']));
      expect(boardOf(tester).intro!.value, 0);
      expect(square('Black pawn on e7'), findsOneWidget);
      expect(boardOf(tester).lastMove, isNull);
      expect(boardOf(tester).moving, isNull);
      await tester.pump();
      await tester.pump(
        ChessBoardIntro.length - const Duration(milliseconds: 100),
      );
      // Longer than the replay's whole run, and it has not begun.
      expect(
        ChessBoardIntro.length - const Duration(milliseconds: 100),
        greaterThan(ChessTiming.replayLead + ChessTiming.move),
      );
      expect(boardOf(tester).moving, isNull);
      expect(square('Black pawn on e7'), findsOneWidget);

      // Landed: the lead, then the pawn crossing.
      await tester.pump(const Duration(milliseconds: 101));
      await tester.pump();
      expect(boardOf(tester).intro!.value, 1);
      expect(boardOf(tester).moving, isNull);
      await tester.pump(ChessTiming.replayLead + ChessTiming.move ~/ 2);
      expect(boardOf(tester).moving?.from, _sq('e7'));
      await tester.pumpAndSettle();
      expect(square('Black pawn on e5'), findsOneWidget);
      expect(find.byKey(ChessPlayScreen.sentenceKey), findsOneWidget);
    });

    testWidgets('a tap on the board ends the entrance, and the replay '
        'begins at once', (tester) async {
      await open(tester, game: const ChessFacts().after(['e2e4', 'e7e5']));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(boardOf(tester).intro!.value, inExclusiveRange(0, 1));
      await tester.tap(find.byType(ChessBoard));
      await tester.pump();
      expect(boardOf(tester).intro!.value, 1);
      expect(square('Black pawn on e7'), findsOneWidget, reason: 'the lead');
      await tester.pump();
      await tester.pump(ChessTiming.replayLead + ChessTiming.move ~/ 2);
      expect(boardOf(tester).moving?.from, _sq('e7'));
      await tester.pumpAndSettle();
      expect(square('Black pawn on e5'), findsOneWidget);
    });

    testWidgets('the partner\'s move arriving while the board is still '
        'coming in ends the entrance and is replayed', (tester) async {
      await open(tester, game: const ChessFacts().after(['e2e4']));
      // Opened on Ama's move, already seen: nothing to replay.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(boardOf(tester).intro!.value, inExclusiveRange(0, 1));
      gateway.game = const ChessFacts().after(['e2e4']);
      gateway.partnerMoves('e7e5');
      live.fire();
      for (
        var frame = 0;
        frame < 6 && boardOf(tester).intro!.value < 1;
        frame++
      ) {
        await tester.pump();
      }
      expect(boardOf(tester).intro!.value, 1);
      expect(square('Black pawn on e7'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(square('Black pawn on e5'), findsOneWidget);
    });

    testWidgets('a game already over when it is opened has no entrance: the '
        'result takes the board\'s place after its frame', (tester) async {
      // Ama mated me while the board was closed.
      await open(
        tester,
        game: const ChessFacts().after(['f2f3', 'e7e5', 'g2g4', 'd8h4']),
      );
      expect(boardOf(tester).intro!.value, 1);
      expect(boardOf(tester).moving, isNull);
      await tester.pumpAndSettle();
      expect(boardOf(tester).intro!.value, 1);
    });

    testWidgets('left while it runs: nothing is left ticking', (tester) async {
      await open(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpWidget(const SizedBox());
      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.takeException(), isNull);
    });
  });

  group('the screen once it has run', () {
    final play = chessPlayScreens(loadingHold: Completer<void>());

    // The pictures of the play screen at rest, taken under Reduce Motion by
    // chess_golden_test: with motion, once the entrance (and the partner's
    // move replayed after it) is over, the screen is each of them again.
    for (final (file, screen) in [
      ('play_my_move.phone', 'play_my_move'),
      ('play_black.phone', 'play_their_move'),
      ('play_check.phone', 'play_check'),
    ]) {
      testWidgets(
        'with motion, $screen comes to rest as the picture $file',
        (tester) async {
          await pumpChessScreen(
            tester,
            screen,
            play[screen]!,
            reduceMotion: false,
          );
          final intro = chessBoardOf(tester).intro!;
          expect(intro.value, lessThan(1), reason: 'it runs');
          await tester.pump();
          await tester.pump(
            ChessBoardIntro.length + const Duration(milliseconds: 1),
          );
          expect(intro.value, 1);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/$file.png'),
          );
        },
        skip: !Platform.isMacOS,
      );
    }
  });
}
