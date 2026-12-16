import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_player_turn_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_envelope_scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/fit.dart';
import '../platform/support/game_test_support.dart';
import 'support/truth_or_dare_fakes.dart';

/// The turn player's screen (the envelope game, 2026-12-13): two
/// envelopes, the chosen one opening to its paper, then the answer (a
/// truth) or Done (a dare).
void main() {
  setUpAll(() async {
    registerFallbackValue(<String, dynamic>{});
    await loadGameTestFonts();
  });

  late MockTruthOrDareRepository repository;
  late FakeTruthOrDareRoundCalls calls;

  final truthEnvelope = find.byKey(const Key('tod-envelope-truth'));
  final dareEnvelope = find.byKey(const Key('tod-envelope-dare'));
  final paper = find.byKey(const Key('tod-paper'));

  setUp(() {
    repository = MockTruthOrDareRepository();
    roundAnswers(repository);
    calls = FakeTruthOrDareRoundCalls();
  });
  tearDown(() => calls.close());

  Future<void> pump(
    WidgetTester tester, {
    TruthOrDareRound? round,
    bool reduceMotion = true,
    Size surface = phone,
    double textScale = 1,
    ThemeData? theme,
  }) async {
    useSurface(tester, surface);
    await tester.pumpWidget(
      gameHost(
        TruthOrDarePlayerTurnScreen(
          // user-a started; round 2 is theirs.
          session: truthOrDareSession(currentRound: 2),
          round: round,
          partnerName: 'Ama',
        ),
        prefs: await testPrefs(),
        reduceMotion: reduceMotion,
        textScale: textScale,
        theme: theme,
        overrides: [
          ...truthOrDareOverrides(repository: repository),
          ...calls.overrides(),
        ],
      ),
    );
    if (reduceMotion) {
      await tester.pumpAndSettle();
    } else {
      // The envelopes drift for as long as they wait: never settles.
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }
  }

  List<Map<String, dynamic>> inserted() =>
      verify(
        () => repository.createRoundForTurn(
          sessionId: any(named: 'sessionId'),
          roundNumber: any(named: 'roundNumber'),
          activePartnerId: any(named: 'activePartnerId'),
          questionData: captureAny(named: 'questionData'),
        ),
      ).captured.cast<Map<String, dynamic>>();

  TruthOrDareRound dare({
    DateTime? done,
    DateTime? notYet,
    bool custom = false,
  }) => truthOrDareRound(
    id: 'r2',
    roundNumber: 2,
    questionType: 'dare',
    questionText: 'Do your best impression of me.',
    isCustom: custom,
    dareDoneAt: done,
    dareNotYetAt: notYet,
  );

  testWidgets('choosing shows both envelopes', (tester) async {
    await pump(tester);
    expect(truthEnvelope, findsOneWidget);
    expect(dareEnvelope, findsOneWidget);
    expect(find.text('Choose an envelope'), findsOneWidget);
  });

  // Owner 2026-12-13: the opening is smooth. The line over the envelopes
  // goes when one is tapped; what is under it must not jump up.
  testWidgets('tapping an envelope does not jolt the envelopes: the line '
      'over them eases away', (tester) async {
    await pump(tester, reduceMotion: false);
    final scene = find.byType(TruthOrDareEnvelopeScene);
    final before = tester.getTopLeft(scene).dy;
    await tester.tap(truthEnvelope);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect((tester.getTopLeft(scene).dy - before).abs(), lessThan(3));

    // Then it has gone, and the envelope has its room.
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.text('Choose an envelope'), findsNothing);
    expect(tester.getTopLeft(scene).dy, lessThan(before - 20));
  });

  testWidgets('tapping Truth inserts one round with chosen_type truth for '
      'this player', (tester) async {
    await pump(tester);
    await tester.tap(truthEnvelope);
    await tester.pumpAndSettle();
    // One verify: mocktail does not match a call already verified.
    final rows =
        verify(
          () => repository.createRoundForTurn(
            sessionId: 's1',
            roundNumber: 2,
            activePartnerId: 'user-a',
            questionData: captureAny(named: 'questionData'),
          ),
        ).captured.cast<Map<String, dynamic>>();
    expect(rows, hasLength(1));
    expect(rows.single['question_type'], 'truth');
    expect(paper, findsOneWidget);
    expect(find.text('What made you smile today?'), findsOneWidget);
  });

  testWidgets('a second tap while saving sends nothing', (tester) async {
    await pump(tester, reduceMotion: false);
    await tester.tap(truthEnvelope);
    await tester.pump();
    WidgetController.hitTestWarningShouldBeFatal = false;
    await tester.tap(dareEnvelope, warnIfMissed: false);
    await tester.tap(truthEnvelope, warnIfMissed: false);
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(inserted(), hasLength(1));
  });

  testWidgets('insert error shows Try again and both envelopes', (
    tester,
  ) async {
    when(
      () => repository.createRoundForTurn(
        sessionId: any(named: 'sessionId'),
        roundNumber: any(named: 'roundNumber'),
        activePartnerId: any(named: 'activePartnerId'),
        questionData: any(named: 'questionData'),
      ),
    ).thenThrow(Exception('offline'));
    when(() => repository.getSessionRounds(any())).thenAnswer((_) async => []);
    await pump(tester);
    await tester.tap(dareEnvelope);
    await tester.pumpAndSettle();
    expect(paper, findsNothing);
    expect(truthEnvelope.hitTestable(), findsOneWidget);
    expect(dareEnvelope.hitTestable(), findsOneWidget);
    expect(find.text('Your envelope could not be opened.'), findsOneWidget);
    expect(
      find.widgetWithText(GameSecondaryButton, 'Try again'),
      findsOneWidget,
    );
  });

  testWidgets('Try again picks again', (tester) async {
    var attempts = 0;
    when(
      () => repository.createRoundForTurn(
        sessionId: any(named: 'sessionId'),
        roundNumber: any(named: 'roundNumber'),
        activePartnerId: any(named: 'activePartnerId'),
        questionData: any(named: 'questionData'),
      ),
    ).thenAnswer((_) async {
      if (attempts++ == 0) throw Exception('offline');
      return truthOrDareRound(id: 'r2', roundNumber: 2, questionType: 'dare');
    });
    when(() => repository.getSessionRounds(any())).thenAnswer((_) async => []);
    await pump(tester);
    await tester.tap(dareEnvelope);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(GameSecondaryButton, 'Try again'));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(paper, findsOneWidget);
  });

  testWidgets('truth paper shows the answer field and sends the answer', (
    tester,
  ) async {
    await pump(tester, round: truthOrDareRound(id: 'r2', roundNumber: 2));
    expect(paper, findsOneWidget);
    expect(truthEnvelope, findsNothing);
    await tester.enterText(find.byType(TextField), 'The way you laughed.');
    await tester.pump();
    await tester.tap(find.widgetWithText(GamePrimaryButton, 'Send it'));
    await tester.pumpAndSettle();
    expect(calls.sent.single, (roundId: 'r2', answer: 'The way you laughed.'));
  });

  group('a tick when it is sent (owner 2026-12-13)', () {
    final sent = find.byKey(const Key('tod-sent'));

    final badge = find.byKey(const ValueKey('game-sent-badge'));
    late Rect buttonAt;

    Future<void> sendTruth(WidgetTester tester) async {
      await tester.enterText(find.byType(TextField), 'The way you laughed.');
      await tester.pump();
      buttonAt = tester.getRect(
        find.widgetWithText(GamePrimaryButton, 'Send it'),
      );
      await tester.tap(find.widgetWithText(GamePrimaryButton, 'Send it'));
      await tester.pump();
      await tester.pump();
    }

    testWidgets('a sent truth shows a tick and "Sent", which then goes', (
      tester,
    ) async {
      await pump(
        tester,
        round: truthOrDareRound(id: 'r2', roundNumber: 2),
        reduceMotion: false,
      );
      await sendTruth(tester);
      expect(sent, findsOneWidget);
      expect(find.text('Sent'), findsOneWidget);
      // Where Send it was (owner 2026-12-14).
      expect(
        (tester.getRect(badge).center - buttonAt.center).distance,
        lessThan(2),
      );
      await tester.pump(const Duration(milliseconds: 1400));
      expect(sent, findsNothing);
    });

    testWidgets('a dare marked Done shows a tick and "Done"', (tester) async {
      await pump(tester, round: dare(), reduceMotion: false);
      buttonAt = tester.getRect(find.widgetWithText(GamePrimaryButton, 'Done'));
      await tester.tap(find.widgetWithText(GamePrimaryButton, 'Done'));
      await tester.pump();
      await tester.pump();
      expect(sent, findsOneWidget);
      // Where Done was (owner 2026-12-14).
      expect(
        (tester.getRect(badge).center - buttonAt.center).distance,
        lessThan(2),
      );
      expect(
        find.descendant(of: sent, matching: find.text('Done')),
        findsOneWidget,
      );
      await tester.pump(const Duration(milliseconds: 1400));
      expect(sent, findsNothing);
    });

    testWidgets('a send that fails shows no tick', (tester) async {
      calls.failSends = 1;
      await pump(
        tester,
        round: truthOrDareRound(id: 'r2', roundNumber: 2),
        reduceMotion: false,
      );
      await sendTruth(tester);
      expect(sent, findsNothing);
      await tester.pump(const Duration(milliseconds: 1400));
    });

    testWidgets('under Reduce Motion there is no tick', (tester) async {
      await pump(tester, round: truthOrDareRound(id: 'r2', roundNumber: 2));
      await sendTruth(tester);
      expect(sent, findsNothing);
    });
  });

  testWidgets('a truth answer can run to 1000 characters', (tester) async {
    await pump(tester, round: truthOrDareRound(id: 'r2', roundNumber: 2));
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.maxLength, 1000);
  });

  testWidgets('dare paper shows Done; Done calls mark_truth_or_dare_dare_done '
      'once', (tester) async {
    await pump(tester, round: dare());
    final done = find.widgetWithText(GamePrimaryButton, 'Done');
    expect(done, findsOneWidget);
    await tester.tap(done);
    await tester.tap(done, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(calls.doneCalls, ['r2']);
  });

  testWidgets('after Done shows waiting to confirm', (tester) async {
    await pump(tester, round: dare(done: DateTime.utc(2026, 12, 13)));
    expect(find.widgetWithText(GamePrimaryButton, 'Done'), findsNothing);
    expect(find.text('Waiting for Ama to confirm'), findsOneWidget);
  });

  testWidgets('after Not yet shows the not-yet line and Done again', (
    tester,
  ) async {
    await pump(tester, round: dare(notYet: DateTime.utc(2026, 12, 13)));
    expect(find.text("Ama hasn't confirmed it yet"), findsOneWidget);
    expect(find.widgetWithText(GamePrimaryButton, 'Done'), findsOneWidget);
  });

  testWidgets('partner prompt shows the from credit', (tester) async {
    await pump(tester, round: dare(custom: true));
    expect(find.text('Written by Ama'), findsOneWidget);
  });

  testWidgets('reopened mid-turn shows the paper without replay', (
    tester,
  ) async {
    await pump(tester, round: dare(), reduceMotion: false);
    expect(paper, findsOneWidget);
    expect(dareEnvelope, findsNothing);
  });

  testWidgets('a Done the server refuses reads the game again; a network '
      'failure does not', (tester) async {
    calls.failDones = 1;
    await pump(tester, round: dare());
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TruthOrDarePlayerTurnScreen)),
    );
    var reads = 0;
    final sub = container.listen(
      truthOrDareSessionRoundsProvider('s1'),
      (_, __) => reads++,
    );
    addTearDown(sub.close);
    await tester.pumpAndSettle();
    reads = 0;
    final done = find.widgetWithText(GamePrimaryButton, 'Done');
    await tester.tap(done);
    await tester.pumpAndSettle();
    expect(reads, 0);

    calls.doneResults = [
      {'error': true, 'code': 'NOT_ACTIVE'},
    ];
    await tester.tap(done);
    await tester.pumpAndSettle();
    expect(reads, greaterThan(0));
  });

  for (final (name, surface, scale) in [
    ('320x568 at 1.3x', const Size(320, 568), 1.3),
    ('iPad', tablet, 1.0),
  ]) {
    testWidgets('fits $name: choosing, the truth, the dare', (tester) async {
      await pump(tester, surface: surface, textScale: scale);
      expectFits(
        tester,
        surface: surface,
        pinned: const [],
        lead: dareEnvelope,
      );

      await pump(
        tester,
        surface: surface,
        textScale: scale,
        round: truthOrDareRound(id: 'r2', roundNumber: 2),
      );
      expectFits(
        tester,
        surface: surface,
        pinned: [find.widgetWithText(GamePrimaryButton, 'Send it')],
        lead: paper,
      );

      await pump(tester, surface: surface, textScale: scale, round: dare());
      expectFits(
        tester,
        surface: surface,
        pinned: [find.widgetWithText(GamePrimaryButton, 'Done')],
        lead: paper,
      );
    });
  }

  group('a dare confirmed crumples its paper here too (owner 2026-12-13)', () {
    final crumple = find.byKey(const Key('tod-crumple'));

    Future<void> confirmedElsewhere(
      WidgetTester tester, {
      required bool reduceMotion,
      int movedTo = 3,
    }) async {
      var current = 2;
      when(
        () => repository.getSession(any()),
      ).thenAnswer((_) async => truthOrDareSession(currentRound: current));
      await pump(
        tester,
        round: dare(done: DateTime.utc(2026, 12, 13)),
        reduceMotion: reduceMotion,
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(crumple, findsNothing);
      // Ama taps Yes on her phone: the game is read again here.
      current = movedTo;
      ProviderScope.containerOf(
        tester.element(find.byType(TruthOrDarePlayerTurnScreen)),
      ).invalidate(truthOrDareSessionProvider('s1'));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    testWidgets('when the partner confirms, the paper is balled up and '
        'thrown out', (tester) async {
      await confirmedElsewhere(tester, reduceMotion: false);
      expect(crumple, findsOneWidget);
      expect(
        tester
            .widget<Visibility>(find.byKey(const Key('tod-turn-paper')))
            .visible,
        isFalse,
      );
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(crumple, findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a game read again on the same round keeps its paper', (
      tester,
    ) async {
      await confirmedElsewhere(tester, reduceMotion: false, movedTo: 2);
      expect(crumple, findsNothing);
    });

    testWidgets('not under Reduce Motion', (tester) async {
      await confirmedElsewhere(tester, reduceMotion: true);
      expect(crumple, findsNothing);
    });
  });
}
