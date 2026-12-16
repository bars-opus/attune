import 'dart:async';

import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_watcher_turn_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_envelope_scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/fit.dart';
import '../platform/support/game_test_support.dart';
import 'support/truth_or_dare_fakes.dart';

/// The partner's turn, watched (the envelope game, 2026-12-13).
void main() {
  setUpAll(() async {
    registerFallbackValue(<String, dynamic>{});
    await loadGameTestFonts();
  });

  late MockTruthOrDareRepository repository;
  late FakeTruthOrDareRoundCalls calls;
  late ValueNotifier<TruthOrDareRound?> round;

  final truthEnvelope = find.byKey(const Key('tod-envelope-truth'));
  final paper = find.byKey(const Key('tod-paper'));
  final yes = find.widgetWithText(GamePrimaryButton, 'Yes, they did it');
  final notYet = find.widgetWithText(GameSecondaryButton, 'Not yet');

  setUp(() {
    repository = MockTruthOrDareRepository();
    roundAnswers(repository);
    calls = FakeTruthOrDareRoundCalls();
  });
  tearDown(() => calls.close());

  // user-a is watching user-b's round 3 (user-a started; odd rounds are
  // user-b's).
  TruthOrDareRound dare({DateTime? done}) => truthOrDareRound(
    questionType: 'dare',
    questionText: 'Do your best impression of me.',
    activePartnerId: 'user-b',
    dareDoneAt: done,
  );

  Future<void> pump(
    WidgetTester tester, {
    TruthOrDareRound? initial,
    bool reduceMotion = true,
    Size surface = phone,
    double textScale = 1,
  }) async {
    useSurface(tester, surface);
    round = ValueNotifier(initial);
    await tester.pumpWidget(
      gameHost(
        ValueListenableBuilder<TruthOrDareRound?>(
          valueListenable: round,
          builder:
              (context, value, _) => TruthOrDareWatcherTurnScreen(
                session: truthOrDareSession(),
                round: value,
                partnerName: 'Ama',
              ),
        ),
        prefs: await testPrefs(),
        reduceMotion: reduceMotion,
        textScale: textScale,
        overrides: [
          ...truthOrDareOverrides(repository: repository),
          ...calls.overrides(),
        ],
      ),
    );
    await tester.pump();
  }

  testWidgets('shows partner choosing with two envelopes that are not '
      'buttons', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    expect(find.text('Ama is choosing…'), findsOneWidget);
    final data = tester.getSemantics(truthEnvelope).getSemanticsData();
    expect(data.hasAction(SemanticsAction.tap), isFalse);
    handle.dispose();
  });

  // Owner 2026-12-13: a tap on the partner's envelopes did nothing, and
  // read as a broken game. It says whose turn it is; the envelopes stay
  // non-buttons (above).
  testWidgets('a tap on an envelope says whose turn it is', (tester) async {
    await pump(tester);
    expect(find.text("It's Ama's turn to choose"), findsNothing);
    await tester.tap(truthEnvelope);
    await tester.pump();
    expect(find.text("It's Ama's turn to choose"), findsOneWidget);
    expect(paper, findsNothing);
  });

  testWidgets('a round arriving animates to the paper', (tester) async {
    await pump(tester, reduceMotion: false);
    round.value = truthOrDareRound(activePartnerId: 'user-b');
    // The flight (0.4 s) and the opening (2.6 s), and a few frames over:
    // a ticker's first frame only starts it.
    for (var i = 0; i < 64; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(paper, findsOneWidget);
    expect(find.text('What made you smile today?'), findsOneWidget);
    expect(find.text("Waiting for Ama's answer"), findsOneWidget);
  });

  // Owner 2026-12-13: the opening is smooth. The line over the envelopes
  // goes when the partner has chosen; what is under it must not jump up.
  testWidgets('a round arriving does not jolt the envelopes: the line over '
      'them eases away', (tester) async {
    await pump(tester, reduceMotion: false);
    final scene = find.byType(TruthOrDareEnvelopeScene);
    final before = tester.getTopLeft(scene).dy;
    round.value = truthOrDareRound(activePartnerId: 'user-b');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect((tester.getTopLeft(scene).dy - before).abs(), lessThan(3));

    // Then it has gone, and the envelope has its room.
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.text('Ama is choosing…'), findsNothing);
    expect(tester.getTopLeft(scene).dy, lessThan(before - 20));
  });

  // What goes with the paper (the line under it, the buttons) comes when
  // the paper lies open, not under a sealed envelope.
  testWidgets('the waiting line comes in once the paper lies open', (
    tester,
  ) async {
    await pump(tester, reduceMotion: false);
    round.value = truthOrDareRound(activePartnerId: 'user-b');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final line = find.text("Waiting for Ama's answer");
    double shown() =>
        tester
            .widget<FadeTransition>(
              find
                  .ancestor(of: line, matching: find.byType(FadeTransition))
                  .first,
            )
            .opacity
            .value;
    expect(shown(), 0);
    for (var i = 0; i < 70; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(shown(), 1);
  });

  testWidgets('opened on a round already there, it is all there at once', (
    tester,
  ) async {
    await pump(tester, initial: dare(done: DateTime.utc(2026, 12, 13)));
    final fade = find.ancestor(of: yes, matching: find.byType(FadeTransition));
    expect(tester.widget<FadeTransition>(fade.first).opacity.value, 1);
  });

  testWidgets('a screen reader hears which envelope the partner chose', (
    tester,
  ) async {
    await pump(tester);
    tester.takeAnnouncements();
    round.value = truthOrDareRound(
      activePartnerId: 'user-b',
      questionType: 'dare',
      questionText: 'Do your best impression of me.',
    );
    await tester.pumpAndSettle();
    expect(
      tester.takeAnnouncements().map((a) => a.message),
      ['Ama chose Dare'],
    );

    // Opened with the round already there: nothing is announced.
    await pump(tester, initial: dare());
    await tester.pumpAndSettle();
    expect(tester.takeAnnouncements(), isEmpty);
  });

  testWidgets('watcher opening a done dare sees Yes / Not yet', (
    tester,
  ) async {
    await pump(tester, initial: dare(done: DateTime.utc(2026, 12, 13)));
    expect(paper, findsOneWidget);
    expect(yes, findsOneWidget);
    expect(notYet, findsOneWidget);
  });

  testWidgets('the question to the watcher is large, at the bottom, just '
      'above Yes (owner 2026-12-14)', (tester) async {
    await pump(tester, initial: dare(done: DateTime.utc(2026, 12, 13)));
    final ask = find.text('Ama says the dare is done. Did they do it?');
    expect(ask, findsOneWidget);
    final style = tester.widget<Text>(ask).style!;
    expect(style.fontSize, greaterThanOrEqualTo(22));
    final at = tester.getRect(ask);
    final button = tester.getRect(yes);
    expect(at.bottom, lessThan(button.top));
    expect(button.top - at.bottom, lessThan(24));
    expect(at.top, greaterThan(tester.getRect(paper).bottom));
  });

  testWidgets('a confirm the server refuses reads the game again; a '
      'network failure does not', (tester) async {
    // The control first: the network fails, the round stays as it is.
    calls.failConfirms = 1;
    await pump(tester, initial: dare(done: DateTime.utc(2026, 12, 13)));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TruthOrDareWatcherTurnScreen)),
    );
    var reads = 0;
    final sub = container.listen(
      truthOrDareSessionRoundsProvider('s1'),
      (_, __) => reads++,
    );
    addTearDown(sub.close);
    await tester.pumpAndSettle();
    reads = 0;
    await tester.tap(yes);
    await tester.pumpAndSettle();
    expect(reads, 0);

    // Refused for good (Ama left meanwhile): the game is read again, so
    // the screen moves on rather than offering the buttons once more.
    calls.confirmResults = [
      {'error': true, 'code': 'NOT_ACTIVE'},
    ];
    await tester.tap(yes);
    await tester.pumpAndSettle();
    expect(reads, greaterThan(0));
  });

  testWidgets('a dare already confirmed asks nothing and waits for '
      'nothing (owner 2026-12-14)', (tester) async {
    await pump(
      tester,
      initial: truthOrDareRound(
        questionType: 'dare',
        questionText: 'Do your best impression of me.',
        activePartnerId: 'user-b',
        dareDoneAt: DateTime.utc(2026, 12, 13),
        dareConfirmedAt: DateTime.utc(2026, 12, 13),
        bothAnswered: true,
      ),
    );
    expect(yes, findsNothing);
    expect(notYet, findsNothing);
    expect(find.textContaining('Waiting for'), findsNothing);
  });

  testWidgets('a dare not done yet waits for it', (tester) async {
    await pump(tester, initial: dare());
    expect(yes, findsNothing);
    expect(find.text('Waiting for Ama to do the dare'), findsOneWidget);
  });

  testWidgets('Yes calls confirm with didIt true once', (tester) async {
    await pump(tester, initial: dare(done: DateTime.utc(2026, 12, 13)));
    await tester.tap(yes);
    await tester.tap(yes, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(calls.confirmCalls, [(roundId: 'r3', didIt: true)]);
  });

  group('confirming a dare crumples its paper (owner 2026-12-13)', () {
    final crumple = find.byKey(const Key('tod-crumple'));
    bool paperShown(WidgetTester tester) =>
        tester
            .widget<Visibility>(find.byKey(const Key('tod-turn-paper')))
            .visible;
    Future<void> frames(WidgetTester tester, int count) async {
      for (var i = 0; i < count; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    testWidgets('Yes balls the paper up, then confirms as it is thrown', (
      tester,
    ) async {
      await pump(
        tester,
        initial: dare(done: DateTime.utc(2026, 12, 13)),
        reduceMotion: false,
      );
      await frames(tester, 4);
      expect(crumple, findsNothing);
      expect(paperShown(tester), isTrue);

      await tester.tap(yes);
      await frames(tester, 2);
      expect(crumple, findsOneWidget);
      expect(paperShown(tester), isFalse);
      expect(calls.confirmCalls, isEmpty, reason: 'balled up first');

      await frames(tester, 14);
      expect(calls.confirmCalls, [(roundId: 'r3', didIt: true)]);
      await frames(tester, 14);
      expect(crumple, findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Yes, once confirmed, shows the tick and "Done" where Yes '
        'was, which then goes (owner 2026-12-14)', (tester) async {
      final tick = find.byKey(const Key('tod-sent'));
      await pump(
        tester,
        initial: dare(done: DateTime.utc(2026, 12, 13)),
        reduceMotion: false,
      );
      await frames(tester, 4);
      final yesAt = tester.getRect(yes);

      await tester.tap(yes);
      await frames(tester, 2);
      expect(tick, findsNothing, reason: 'not before it is confirmed');

      await frames(tester, 14);
      expect(calls.confirmCalls, [(roundId: 'r3', didIt: true)]);
      await tester.pump();
      expect(tick, findsOneWidget);
      expect(
        find.descendant(of: tick, matching: find.text('Done')),
        findsOneWidget,
      );
      // On the button, not the paper or the screen's middle; its word
      // stays on screen.
      final badge = find.byKey(const ValueKey('game-sent-badge'));
      expect(
        (tester.getRect(badge).center - yesAt.center).distance,
        lessThan(2),
      );
      final word = tester.getRect(
        find.descendant(of: tick, matching: find.text('Done')),
      );
      expect(word.bottom, lessThanOrEqualTo(phone.height));
      await frames(tester, 30);
      expect(tick, findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('one Yes crumples the paper once (owner 2026-12-14 bug)', (
      tester,
    ) async {
      await pump(
        tester,
        initial: dare(done: DateTime.utc(2026, 12, 13)),
        reduceMotion: false,
      );
      await frames(tester, 4);
      await tester.tap(yes);
      var appeared = 0;
      var most = 0;
      var was = false;
      for (var i = 0; i < 80; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        final now = crumple.evaluate().length;
        if (now > most) most = now;
        if (now > 0 && !was) appeared++;
        was = now > 0;
      }
      expect(calls.confirmCalls, hasLength(1));
      expect(most, 1, reason: 'never two at once');
      expect(appeared, 1, reason: 'never a second one after');
    });

    testWidgets('Not yet, or a confirm that fails, shows no tick', (
      tester,
    ) async {
      final tick = find.byKey(const Key('tod-sent'));
      calls.failConfirms = 1;
      await pump(
        tester,
        initial: dare(done: DateTime.utc(2026, 12, 13)),
        reduceMotion: false,
      );
      await frames(tester, 4);
      await tester.tap(yes);
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(tick, findsNothing);
      }
      await tester.tap(notYet);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(tick, findsNothing);
      }
    });

    testWidgets('Not yet leaves the paper where it is', (tester) async {
      await pump(
        tester,
        initial: dare(done: DateTime.utc(2026, 12, 13)),
        reduceMotion: false,
      );
      await frames(tester, 4);
      await tester.tap(notYet);
      await frames(tester, 6);
      expect(crumple, findsNothing);
      expect(paperShown(tester), isTrue);
      expect(calls.confirmCalls, [(roundId: 'r3', didIt: false)]);
    });

    testWidgets('a confirm that fails puts the paper back', (tester) async {
      calls.failConfirms = 1;
      await pump(
        tester,
        initial: dare(done: DateTime.utc(2026, 12, 13)),
        reduceMotion: false,
      );
      await frames(tester, 4);
      await tester.tap(yes);
      await frames(tester, 30);
      expect(calls.confirmCalls, hasLength(1));
      expect(paperShown(tester), isTrue);
      expect(find.text('Do your best impression of me.'), findsOneWidget);
    });

    testWidgets('under Reduce Motion Yes confirms at once, with no crumple', (
      tester,
    ) async {
      await pump(tester, initial: dare(done: DateTime.utc(2026, 12, 13)));
      await tester.tap(yes);
      await tester.pump();
      expect(calls.confirmCalls, [(roundId: 'r3', didIt: true)]);
      expect(crumple, findsNothing);
      expect(find.byKey(const Key('tod-sent')), findsNothing);
    });
  });

  testWidgets('Not yet calls confirm with didIt false', (tester) async {
    await pump(tester, initial: dare(done: DateTime.utc(2026, 12, 13)));
    await tester.tap(notYet);
    await tester.pumpAndSettle();
    expect(calls.confirmCalls, [(roundId: 'r3', didIt: false)]);
  });

  testWidgets('buttons disabled while confirming', (tester) async {
    calls.holdConfirm = Completer<void>();
    await pump(tester, initial: dare(done: DateTime.utc(2026, 12, 13)));
    await tester.tap(yes);
    await tester.pump();
    await tester.tap(notYet, warnIfMissed: false);
    await tester.pump();
    expect(calls.confirmCalls, hasLength(1));
    calls.holdConfirm!.complete();
    await tester.pumpAndSettle();
  });

  for (final (name, surface, scale) in [
    ('320x568 at 1.3x', const Size(320, 568), 1.3),
    ('iPad', tablet, 1.0),
  ]) {
    testWidgets('fits $name', (tester) async {
      await pump(tester, surface: surface, textScale: scale);
      await tester.pumpAndSettle();
      expectFits(tester, surface: surface, pinned: const [], lead: truthEnvelope);
      await pump(
        tester,
        surface: surface,
        textScale: scale,
        initial: dare(done: DateTime.utc(2026, 12, 13)),
      );
      await tester.pumpAndSettle();
      expectFits(tester, surface: surface, pinned: [yes, notYet], lead: paper);
    });
  }
}
