import 'dart:async';
import 'dart:io';

import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_play_screen.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import 'support/chess_fakes.dart';
import 'support/chess_router_host.dart';
import 'support/shell_screens.dart';

/// Every event the game fires, by name, in order.
class _RecordingFeedback extends GameFeedback {
  _RecordingFeedback(super.ref, this.events);

  final List<String> events;

  @override
  void fire(GameEvent event) => events.add(event.name);

  @override
  void tick() => events.add('tick');
}

/// What chess sounds like (Task 19): a move knocks as the piece lands, a
/// capture knocks twice, castling twice evenly, a promotion is revealed,
/// and check rings ChessTiming.checkAfter after the move's sound. The
/// partner's replayed move sounds the same; a move that failed in place
/// makes no sound of its own.
void main() {
  setUpAll(loadGameTestFonts);

  late FakeChessGateway gateway;
  late ChessPassThrough via;
  late ControlledLive live;
  late List<String> events;

  setUp(() {
    gateway = FakeChessGateway();
    via = ChessPassThrough(gateway);
    live = ControlledLive();
    events = [];
  });

  Widget step(ChessReading reading) =>
      ChessPlayScreen(reading: reading, partnerName: 'Ama');

  Future<void> open(
    WidgetTester tester, {
    required ChessFacts game,
    bool reduceMotion = false,
  }) async {
    gateway.game = game;
    await pumpChessStep(
      tester,
      overrides: [
        ...chessOverrides(gateway: gateway, via: via),
        gameFeedbackProvider.overrideWith(
          (ref) => _RecordingFeedback(ref, events),
        ),
      ],
      live: live,
      step: step,
      reduceMotion: reduceMotion,
    );
    await tester.pumpAndSettle();
    // Check's bell rings on a timer, not a frame: wait it out.
    await tester.pump(ChessTiming.checkAfter);
  }

  Future<void> tapLabel(WidgetTester tester, String label) async {
    final square = find.bySemanticsLabel(label);
    expect(square, findsOneWidget, reason: label);
    await tester.tap(square);
    await tester.pump();
  }

  /// Picks up [piece], then moves it to [target]: returns the events the
  /// move fired once everything has settled (the pick-up's tap left out).
  Future<List<String>> play(
    WidgetTester tester,
    String piece,
    String target,
  ) async {
    await tapLabel(tester, piece);
    expect(events, ['tap'], reason: 'picking up taps');
    events.clear();
    await tapLabel(tester, target);
    await tester.pumpAndSettle();
    // Check's bell rings on a timer, not a frame: wait it out.
    await tester.pump(ChessTiming.checkAfter);
    return events;
  }

  /// Pumps a millisecond at a time until the move's sound has played.
  Future<void> toLanding(WidgetTester tester) async {
    for (var ms = 0; ms < 1000 && events.isEmpty; ms++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
    expect(events, isNotEmpty, reason: 'the move never landed');
  }

  group('my move', () {
    testWidgets('a quiet move knocks once, as the piece lands', (tester) async {
      await open(tester, game: const ChessFacts());
      events.clear(); // the partner's move, replayed on opening
      await tapLabel(tester, 'White knight on g1');
      events.clear();
      await tapLabel(tester, 'Move knight to f3');
      await tester.pump(ChessTiming.move ~/ 2);
      expect(events, isEmpty, reason: 'not before it lands');
      await toLanding(tester);
      expect(events, ['pieceMove']);
      await tester.pumpAndSettle();
      expect(events, ['pieceMove']);
    });

    testWidgets('a capture', (tester) async {
      await open(tester, game: const ChessFacts().after(['e2e4', 'd7d5']));
      events.clear(); // the partner's move, replayed on opening
      expect(
        await play(
          tester,
          'White pawn on e4',
          'Move pawn to d5 and capture the pawn',
        ),
        ['capture'],
      );
    });

    testWidgets('castling', (tester) async {
      await open(
        tester,
        game: const ChessFacts().after([
          'e2e4', 'e7e5', 'g1f3', 'b8c6', 'f1c4', 'g8f6', //
        ]),
      );
      events.clear(); // the partner's move, replayed on opening
      expect(await play(tester, 'White king on e1', 'Move king to g1'), [
        'castle',
      ]);
    });

    testWidgets('a promotion moves, then reveals', (tester) async {
      await open(
        tester,
        game: const ChessFacts(fen: '8/4P3/k7/8/8/8/8/7K w - - 0 1'),
      );
      events.clear(); // the partner's move, replayed on opening
      await tapLabel(tester, 'White pawn on e7');
      events.clear();
      await tapLabel(tester, 'Move pawn to e8');
      await tester.pumpAndSettle();
      expect(events, isEmpty, reason: 'nothing while the picker is open');
      await tester.tap(find.text('Promote to a\u00A0queen'));
      await tester.pumpAndSettle();
      expect(events, ['pieceMove', 'reveal']);
    });

    testWidgets('a checking move rings ChessTiming.checkAfter after the '
        'knock', (tester) async {
      await open(tester, game: const ChessFacts().after(['e2e4', 'f7f6']));
      events.clear(); // the partner's move, replayed on opening
      await tapLabel(tester, 'White queen on d1');
      events.clear();
      await tapLabel(tester, 'Move queen to h5');
      await toLanding(tester);
      expect(events, ['pieceMove']);
      await tester.pump(
        ChessTiming.checkAfter - const Duration(milliseconds: 1),
      );
      expect(events, ['pieceMove'], reason: 'not yet');
      await tester.pump(const Duration(milliseconds: 1));
      expect(events, ['pieceMove', 'check']);
      await tester.pumpAndSettle();
      expect(events, ['pieceMove', 'check']);
    });

    testWidgets('a checking capture', (tester) async {
      await open(
        tester,
        game: const ChessFacts().after(['e2e4', 'e7e5', 'f1c4', 'a7a6']),
      );
      events.clear(); // the partner's move, replayed on opening
      expect(
        await play(
          tester,
          'White bishop on c4',
          'Move bishop to f7 and capture the pawn',
        ),
        ['capture', 'check'],
      );
    });

    testWidgets('under Reduce Motion the knock is at once', (tester) async {
      await open(tester, game: const ChessFacts(), reduceMotion: true);
      events.clear(); // the partner's move, replayed on opening
      await tapLabel(tester, 'White knight on g1');
      events.clear();
      await tapLabel(tester, 'Move knight to f3');
      expect(events, ['pieceMove']);
      await tester.pumpAndSettle();
      expect(events, ['pieceMove']);

      // And the next move too: the slide is already at its end.
      gateway.partnerMoves('e7e5');
      live.fire();
      await tester.pumpAndSettle();
      await tapLabel(tester, 'White knight on b1');
      events.clear();
      await tapLabel(tester, 'Move knight to c3');
      expect(events, ['pieceMove']);
    });

    testWidgets('a move that failed in place fires nothing more', (
      tester,
    ) async {
      await open(tester, game: const ChessFacts().after(['e2e4', 'f7f6']));
      events.clear(); // the partner's move, replayed on opening
      gateway.failNext(chessRefusal('ILLEGAL_MOVE'));
      expect(
        await play(tester, 'White queen on d1', 'Move queen to h5'),
        isEmpty,
      );
      expect(find.bySemanticsLabel('White queen on d1'), findsOneWidget);
      // Nothing rings later either.
      await tester.pump(ChessTiming.checkAfter * 4);
      expect(events, isEmpty);
    });
  });

  group("the partner's move, replayed", () {
    testWidgets('a quiet move on opening sounds as a live one', (tester) async {
      await open(tester, game: const ChessFacts().after(['e2e4', 'e7e5']));
      expect(events, ['pieceMove']);
    });

    testWidgets('it sounds as the piece lands, not before', (tester) async {
      gateway.game = const ChessFacts().after(['e2e4', 'e7e5']);
      final opening = Completer<void>();
      via.state = opening;
      await pumpChessStep(
        tester,
        overrides: [
          ...chessOverrides(gateway: gateway, via: via),
          gameFeedbackProvider.overrideWith(
            (ref) => _RecordingFeedback(ref, events),
          ),
        ],
        live: live,
        step: step,
        reduceMotion: false,
      );
      opening.complete();
      for (var frame = 0; frame < 10; frame++) {
        await tester.pump();
        if (find.byType(ChessPlayScreen).evaluate().isNotEmpty) break;
      }
      expect(find.byType(ChessPlayScreen), findsOneWidget);
      await tester.pump(ChessTiming.replayLead + ChessTiming.move ~/ 2);
      expect(events, isEmpty, reason: 'the lead, then the piece crossing');
      await tester.pumpAndSettle();
      expect(events, ['pieceMove']);
    });

    testWidgets('a capture', (tester) async {
      await open(
        tester,
        game: const ChessFacts().after(['e2e4', 'd7d5', 'a2a3', 'd5e4']),
      );
      expect(events, ['capture']);
    });

    testWidgets('castling', (tester) async {
      await open(
        tester,
        game: const ChessFacts().after([
          'e2e4', 'e7e5', 'g1f3', 'g8f6', 'f1c4', 'f8c5', 'd2d3', 'e8g8', //
        ]),
      );
      expect(events, ['castle']);
    });

    testWidgets('a checking move, live while the board is open', (
      tester,
    ) async {
      await open(tester, game: const ChessFacts().after(['f2f3', 'e7e5']));
      await tapLabel(tester, 'White pawn on a2');
      await tapLabel(tester, 'Move pawn to a3');
      await tester.pumpAndSettle();
      events.clear();
      gateway.partnerMoves('d8h4');
      live.fire();
      await tester.pumpAndSettle();
      await tester.pump(ChessTiming.checkAfter);
      expect(events, ['pieceMove', 'check']);
    });

    testWidgets('a checking capture', (tester) async {
      await open(
        tester,
        game: const ChessFacts().after([
          'e2e4', 'e7e5', 'a2a3', 'f8c5', 'a3a4', 'c5f2', //
        ]),
      );
      expect(events, ['capture', 'check']);
    });

    testWidgets('under Reduce Motion it sounds at once', (tester) async {
      await open(
        tester,
        game: const ChessFacts().after(['e2e4', 'e7e5']),
        reduceMotion: true,
      );
      expect(events, ['pieceMove']);
    });
  });

  test('every chess clip exists and is small', () {
    for (final clip in [
      'game_chess_move.wav',
      'game_chess_capture.wav',
      'game_chess_castle.wav',
      'game_chess_check.wav',
    ]) {
      final file = File('assets/sounds/$clip');
      expect(file.existsSync(), isTrue, reason: clip);
      expect(file.lengthSync(), greaterThan(4000), reason: clip);
      expect(file.lengthSync(), lessThan(40 * 1024), reason: clip);
    }
  });
}
