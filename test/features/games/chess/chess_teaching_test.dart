import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_explain.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_play_screen.dart';
import 'package:attune/features/games/chess/presentation/state/chess_prefs.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_board.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_pieces_sheet.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import 'support/chess_fakes.dart';
import 'support/shell_screens.dart';
import '../support/en.dart';

class _RecordingFeedback extends GameFeedback {
  _RecordingFeedback(super.ref, this.said);

  final List<GameEvent> said;

  @override
  void fire(GameEvent event) => said.add(event);
}

/// The board explains itself (Task 17): why a touch did nothing, in the
/// line under the status sentence, for as long as it is true; the switch
/// that hides the dots; How the pieces move; and the first game's
/// tutorial.
void main() {
  setUpAll(loadGameTestFonts);

  late FakeChessGateway gateway;
  late ControlledLive live;
  late List<GameEvent> events;

  setUp(() {
    gateway = FakeChessGateway();
    live = ControlledLive();
    events = [];
  });
  tearDown(() => gateway.verifyAllUsed());

  Future<void> pumpGame(
    WidgetTester tester, {
    ChessFacts? game,
    String? name = 'Ama',
    bool reduceMotion = true,
    bool coachSeen = true,
    Map<String, Object> stored = const {},
  }) async {
    if (game != null) gateway.game = game;
    await pumpChessStep(
      tester,
      overrides: [
        ...chessOverrides(gateway: gateway, partnerName: name),
        gameFeedbackProvider.overrideWith(
          (ref) => _RecordingFeedback(ref, events),
        ),
      ],
      live: live,
      step: (reading) => ChessPlayScreen(reading: reading, partnerName: name),
      reduceMotion: reduceMotion,
      coachSeen: coachSeen,
      stored: stored,
    );
  }

  Finder square(String label) => find.bySemanticsLabel(label);

  Future<void> tapLabel(WidgetTester tester, String label) async {
    expect(square(label), findsOneWidget, reason: label);
    await tester.tap(square(label));
    await tester.pump();
  }

  /// The line's sentence, or null when it says nothing.
  String? line(WidgetTester tester) {
    final found = find.descendant(
      of: find.byKey(ChessPlayScreen.teachKey),
      matching: find.byType(Text),
    );
    if (found.evaluate().isEmpty) return null;
    return tester.widget<Text>(found).data;
  }

  ChessBoard boardOf(WidgetTester tester) =>
      tester.widget<ChessBoard>(find.byType(ChessBoard));

  int sends() => gateway.log.where((call) => call.name == 'sendMove').length;

  testWidgets('a move that is not allowed says why, and sends nothing', (
    tester,
  ) async {
    await pumpGame(tester);
    await tapLabel(tester, 'White knight on g1');
    await tapLabel(tester, 'g3, empty');
    expect(
      line(tester),
      ChessStrings.refusal(en, ChessRefusal.shape, ChessKind.knight),
    );
    expect(
      line(tester),
      'A knight moves in an L: two squares one way, then one square to the '
      'side.',
    );
    expect(sends(), 0);
    // The knight stays picked up, and the touch sounded wrong.
    expect(square('White knight on g1, selected'), findsOneWidget);
    expect(events, [GameEvent.tap, GameEvent.wrong]);
    await tester.pumpAndSettle();
    expect(sends(), 0);
  });

  testWidgets('a refused move shakes the piece, but not under Reduce Motion', (
    tester,
  ) async {
    await pumpGame(tester, reduceMotion: false);
    await tapLabel(tester, 'White knight on g1');
    await tapLabel(tester, 'g3, empty');
    await tester.pump(const Duration(milliseconds: 60));
    final shaking = boardOf(tester).moving;
    expect(shaking, isNotNull);
    expect(shaking!.from, chessSquare('g1'));
    expect(shaking.t.abs(), lessThan(0.1));
    await tester.pumpAndSettle();
    expect(boardOf(tester).moving, isNull);
    expect(square('White knight on g1, selected'), findsOneWidget);
  });

  testWidgets('under Reduce Motion a refused move does not shake', (
    tester,
  ) async {
    await pumpGame(tester);
    await tapLabel(tester, 'White knight on g1');
    await tapLabel(tester, 'g3, empty');
    expect(boardOf(tester).moving, isNull);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a pinned piece says it would leave the king in check', (
    tester,
  ) async {
    await pumpGame(
      tester,
      game: const ChessFacts(fen: '4r1k1/8/8/8/8/8/4R3/4K3 w - - 0 1'),
    );
    await tapLabel(tester, 'White rook on e2');
    await tapLabel(tester, 'd2, empty');
    expect(line(tester), 'That would leave your king in check.');
    expect(sends(), 0);
  });

  testWidgets('a piece with nowhere to go says so', (tester) async {
    await pumpGame(tester);
    await tapLabel(tester, 'White rook on a1');
    expect(line(tester), 'This rook has nowhere to go right now.');
    // It is still picked up.
    expect(boardOf(tester).selected, chessSquare('a1'));
  });

  testWidgets('in check, a piece that cannot help says so', (tester) async {
    await pumpGame(
      tester,
      game: const ChessFacts(fen: '4r1k1/8/8/8/8/8/8/N3K3 w - - 0 1'),
    );
    await tapLabel(tester, 'White knight on a1');
    expect(line(tester), 'This knight cannot get your king out of check.');
  });

  testWidgets('the partner\'s piece says whose it is', (tester) async {
    await pumpGame(tester);
    await tapLabel(tester, 'Black pawn on e7');
    expect(line(tester), "That piece is Ama's.");
  });

  testWidgets('an unknown partner\'s piece is "your partner\'s"', (
    tester,
  ) async {
    await pumpGame(tester, name: null);
    await tapLabel(tester, 'Black queen on d8');
    expect(line(tester), "That piece is your partner's.");
  });

  // Owner 2026-12-15: the status already says whose move it is, so a
  // touch shakes it instead of saying it again underneath.
  testWidgets('a touch on the partner\'s move shakes the status, says '
      'nothing more', (tester) async {
    await pumpGame(
      tester,
      reduceMotion: false,
      game: const ChessFacts(whiteId: chessPartner, currentTurn: chessPartner),
    );
    await tester.pumpAndSettle();
    await tapLabel(tester, 'Black pawn on e7');
    expect(line(tester), isNull);
    expect(sends(), 0);
    final status = find.byKey(ChessPlayScreen.statusKey);
    expect(
      find.descendant(of: status, matching: find.text("It is Ama's move.")),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 40));
    final shaken = tester.widget<Transform>(
      find.descendant(of: status, matching: find.byType(Transform)).first,
    );
    expect(shaken.transform.getTranslation().x, isNot(0));
    await tester.pumpAndSettle();
  });

  testWidgets('the line goes on the next touch and when the position '
      'changes', (tester) async {
    await pumpGame(tester);
    await tapLabel(tester, 'White knight on g1');
    await tapLabel(tester, 'g3, empty');
    expect(line(tester), isNotNull);
    // The next touch: the knight put down.
    await tapLabel(tester, 'White knight on g1, selected');
    expect(line(tester), isNull);

    // Said again, then the position changes under it.
    await tapLabel(tester, 'Black pawn on e7');
    expect(line(tester), "That piece is Ama's.");
    await tapLabel(tester, 'White pawn on e2');
    expect(line(tester), isNull);
    await tapLabel(tester, 'e5, empty');
    expect(line(tester), ChessStrings.shape(en, ChessKind.pawn));
    await tapLabel(tester, 'Move pawn to e4');
    await tester.pumpAndSettle();
    expect(line(tester), isNull);
    await tapLabel(tester, 'Black pawn on e7');
    expect(line(tester), isNull);
    gateway.partnerMoves('e7e5');
    live.fire();
    await tester.pumpAndSettle();
    expect(square('Black pawn on e5'), findsOneWidget);
    expect(line(tester), isNull);
  });

  testWidgets('the line is announced', (tester) async {
    final said = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      (message) async {
        final event = message as Map<Object?, Object?>;
        if (event['type'] == 'announce') {
          said.add(
            (event['data'] as Map<Object?, Object?>)['message'] as String,
          );
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(
            SystemChannels.accessibility,
            null,
          ),
    );
    await pumpGame(tester);
    await tapLabel(tester, 'White knight on g1');
    await tester.pump();
    expect(said, isEmpty, reason: 'a piece with moves says nothing');
    await tapLabel(tester, 'g3, empty');
    await tester.pump();
    expect(said, [ChessStrings.refusal(en, ChessRefusal.shape, ChessKind.knight)]);
    await tapLabel(tester, 'White knight on g1, selected');
    await tester.pump();
    expect(said, hasLength(1), reason: 'putting a piece down says nothing');
    await tapLabel(tester, 'Black pawn on e7');
    await tester.pump();
    expect(said.last, "That piece is Ama's.");
    expect(said, hasLength(2));
  });

  testWidgets('with the switch off there are no dots or rings, the selection '
      'still shows, and the reason still appears', (tester) async {
    await pumpGame(
      tester,
      game: const ChessFacts().after(['e2e4', 'd7d5']),
      stored: {ChessShowMoves.key: false},
    );
    await tapLabel(tester, 'White pawn on e4');
    final board = boardOf(tester);
    expect(board.selected, chessSquare('e4'));
    expect(board.targets, isEmpty);
    expect(board.captures, isEmpty);
    await tapLabel(tester, 'e6, empty');
    expect(line(tester), 'A pawn can move two squares only on its first move.');
    // A legal move still goes, unmarked -- and still said to a screen
    // reader (the switch is visual only: Task 21).
    await tapLabel(tester, 'Move pawn to d5 and capture the pawn');
    await tester.pumpAndSettle();
    expect(
      gateway.log.where((c) => c.name == 'sendMove').single.args['uci'],
      'e4d5',
    );
  });

  testWidgets('the switch is on by default and kept for the phone', (
    tester,
  ) async {
    await pumpGame(tester);
    await tapLabel(tester, 'White knight on g1');
    expect(boardOf(tester).targets, {chessSquare('f3'), chessSquare('h3')});

    await tester.tap(find.bySemanticsLabel(GameStrings.settings));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(GameSettingsSheet),
        matching: find.text('Chess'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(ChessStrings.showMoves(en)), findsOneWidget);
    expect(find.text(ChessStrings.showMovesBody(en)), findsOneWidget);
    final card = find.byType(GameSwitchCard);
    expect(tester.widget<GameSwitchCard>(card).value, isTrue);
    await tester.tap(find.descendant(of: card, matching: find.byType(Switch)));
    await tester.pumpAndSettle();
    expect(tester.widget<GameSwitchCard>(card).value, isFalse);

    final container = chessHostContainer(tester);
    final prefs = container.read(sharedPreferencesProvider);
    expect(prefs.getBool(ChessShowMoves.key), isFalse);
    final fresh = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(fresh.dispose);
    expect(fresh.read(chessShowMovesProvider), isFalse);

    await tester.tap(find.bySemanticsLabel(GameStrings.close));
    await tester.pumpAndSettle();
    expect(boardOf(tester).selected, chessSquare('g1'));
    expect(boardOf(tester).targets, isEmpty);
  });

  testWidgets('the school button opens How the pieces move', (tester) async {
    await pumpGame(tester);
    expect(find.byIcon(Icons.school_outlined), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(ChessStrings.piecesTitle(en)));
    await tester.pumpAndSettle();
    expect(find.byType(ChessPiecesSheet), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ChessPiecesSheet),
        matching: find.text(ChessStrings.piecesTitle(en)),
      ),
      findsOneWidget,
    );
  });

  group('the tutorial', () {
    Future<void> walk(WidgetTester tester, List<String> said) async {
      for (var i = 0; i < said.length; i++) {
        expect(find.text(said[i]), findsOneWidget, reason: 'step $i');
        await tester.tap(
          find.bySemanticsLabel(
            i == said.length - 1 ? GameStrings.gotIt : GameStrings.next,
          ),
        );
        await tester.pumpAndSettle();
      }
      expect(find.byType(GameCoachBubble), findsNothing);
    }

    final white = [
      'This is the board from your side. You play White, so you move first.',
      ChessStrings.coachTouch(en),
      ChessStrings.coachWhy(en),
      ChessStrings.coachHelp(en),
    ];

    testWidgets('it shows on a first game and not on the second', (
      tester,
    ) async {
      await pumpGame(tester, coachSeen: false);
      await walk(tester, white);
      final prefs = chessHostContainer(tester).read(sharedPreferencesProvider);
      expect(prefs.getBool(GameCoachStore.key('chess')), isTrue);

      // The second game, on the same phone.
      await pumpGame(
        tester,
        coachSeen: false,
        stored: {GameCoachStore.key('chess'): true},
      );
      expect(find.byType(ChessPlayScreen), findsOneWidget);
      expect(find.byType(GameCoachBubble), findsNothing);
    });

    testWidgets('it points at the board, the status line and the school '
        'button', (tester) async {
      await pumpGame(tester, coachSeen: false);
      Rect ring() =>
          tester.getRect(find.byKey(const ValueKey('game-coach-ring')));
      final board = tester.getRect(find.byType(ChessBoard));
      expect(ring().contains(board.center), isTrue);
      await tester.tap(find.bySemanticsLabel(GameStrings.next));
      await tester.pumpAndSettle();
      expect(ring().contains(board.center), isTrue);
      await tester.tap(find.bySemanticsLabel(GameStrings.next));
      await tester.pumpAndSettle();
      expect(
        ring().contains(
          tester.getCenter(find.byKey(ChessPlayScreen.statusKey)),
        ),
        isTrue,
      );
      await tester.tap(find.bySemanticsLabel(GameStrings.next));
      await tester.pumpAndSettle();
      expect(
        ring().contains(tester.getCenter(find.byIcon(Icons.school_outlined))),
        isTrue,
      );
    });

    testWidgets('it names my colour: Black, and who moves first', (
      tester,
    ) async {
      await pumpGame(
        tester,
        coachSeen: false,
        game: const ChessFacts(
          whiteId: chessPartner,
          currentTurn: chessPartner,
        ),
      );
      expect(
        find.text(
          'This is the board from your side. You play Black, so Ama moves '
          'first.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('the settings sheet can replay it', (tester) async {
      await pumpGame(tester);
      expect(find.byType(GameCoachBubble), findsNothing);
      await tester.tap(find.bySemanticsLabel(GameStrings.settings));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(GameStrings.support));
      await tester.pumpAndSettle();
      await tester.tap(find.text(GameStrings.howToPlay));
      await tester.pumpAndSettle();
      expect(find.byType(GameSettingsSheet), findsNothing);
      await walk(tester, white);
    });
  });

  testWidgets('the board still plays with its first game\'s tutorial up', (
    tester,
  ) async {
    await pumpGame(tester, coachSeen: false);
    expect(find.byType(GameCoachBubble), findsOneWidget);
    await tapLabel(tester, 'White pawn on e2');
    expect(boardOf(tester).targets, {chessSquare('e3'), chessSquare('e4')});
  });
}
