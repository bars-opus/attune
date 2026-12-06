import 'dart:async';
import 'dart:convert';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/data/models/game_session.dart';
import 'package:attune/features/games/platform/game_prefs.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_content_width.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/card_flip_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/dare_reveal_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/partner_watching_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_round_result_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_session_router_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_reveal_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/truth_or_dare_round_calls.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../platform/support/game_test_support.dart';
import '../platform/support/route_recorder.dart';
import 'support/shell_screens.dart';
import 'support/truth_or_dare_fakes.dart';

/// A round in play -- the truth, the dare, and the partner watching -- and
/// how it stays in one place: each screen saves what happened and reads the
/// round again, and the session router above it shows what comes next.
void main() {
  setUpAll(() async {
    registerFallbackValue(<String, dynamic>{});
    await loadGameTestFonts();
  });

  const answer = 'The way you laughed at breakfast.';
  const notSent = 'Your answer could not be sent. Try again.';
  const notSaved = 'That could not be saved. Try again.';
  const swapFailed = 'The swap did not work. Try again.';
  const swapNotThrough = 'The swap did not go through.';
  // The router's own sentence when a read of its fails, as far as it is
  // the same in every wording of it.
  final routerError = find.textContaining('Something went wrong');
  const swapUsed = 'You have used your swap for this game.';
  const swap = 'Swap this for a truth';
  const done = 'Done — I did it';

  late MockTruthOrDareRepository repository;
  late FakeTruthOrDareRoundCalls calls;
  late int roundReads;
  late int sessionReads;

  setUp(() {
    repository = MockTruthOrDareRepository();
    roundAnswers(repository);
    calls = FakeTruthOrDareRoundCalls();
    roundReads = 0;
    sessionReads = 0;
  });
  tearDown(() => calls.close());

  /// The round and the session, each counting its reads.
  List<Override> counted({
    List<TruthOrDareRound> Function()? rounds,
    GameSession Function()? session,
  }) => [
    truthOrDareSessionRoundsProvider.overrideWith((_, __) async {
      roundReads++;
      return rounds?.call() ?? const [];
    }),
    truthOrDareSessionProvider.overrideWith((_, __) async {
      sessionReads++;
      return session?.call() ?? truthOrDareSession();
    }),
  ];

  List<Override> overrides() => [
    ...roundOverrides(calls, repository: repository),
    ...counted(),
  ];

  /// [child] under reduced motion: the routed host has no switch for it,
  /// and the watching screen's breathing mark never settles otherwise.
  Widget still(Widget child) => Builder(
    builder:
        (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child,
        ),
  );

  /// [screen] on its own in a light app, as the session router draws it.
  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    Map<String, Object> stored = const {},
    FakeSoundService? sounds,
    FakeHaptics? haptics,
    ThemeData? theme,
    Size surface = phone,
    double textScale = 1,
    List<Override>? overriding,
  }) async {
    useSurface(tester, surface);
    // A fresh scope each time: a test that pumps several screens gets each
    // its own providers.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      gameHost(
        screen,
        prefs: await testPrefs(stored),
        sound: sounds,
        haptics: haptics,
        reduceMotion: true,
        textScale: textScale,
        theme: theme,
        overrides: overriding ?? overrides(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// [screen] at the root of a router whose other routes are stand-ins:
  /// anywhere it went would show `opened:<name>:<extra>`.
  Future<void> pumpRouted(WidgetTester tester, Widget screen) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        home: still(screen),
        prefs: await testPrefs(),
        overrides: overrides(),
        routes: truthOrDareStandIns(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Reads the round and the session as the router above would.
  Future<void> readRoundAndSession(WidgetTester tester) async {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    await container.read(truthOrDareSessionRoundsProvider('s1').future);
    await container.read(truthOrDareSessionProvider('s1').future);
  }

  void expectStayed(WidgetTester tester, Finder screen) {
    expect(find.textContaining('opened:'), findsNothing);
    expect(screen, findsOneWidget);
    final router = GoRouter.of(tester.element(screen));
    expect(router.routerDelegate.currentConfiguration.uri.toString(), '/');
  }

  Future<void> send(WidgetTester tester, [String text = answer]) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
    await tester.tap(find.text('Send it'));
    await tester.pumpAndSettle();
  }

  void verifyMarkedSeen(int times) {
    if (times == 0) {
      verifyNever(
        () => repository.markQuestionSeen(
          relationshipId: any(named: 'relationshipId'),
          questionId: any(named: 'questionId'),
          isCustom: any(named: 'isCustom'),
        ),
      );
      return;
    }
    final seen = verify(
      () => repository.markQuestionSeen(
        relationshipId: captureAny(named: 'relationshipId'),
        questionId: captureAny(named: 'questionId'),
        isCustom: captureAny(named: 'isCustom'),
      ),
    );
    seen.called(times);
    expect(seen.captured.take(3), ['rel-1', 'q-r3', false]);
  }

  /// The round row as the server hands it back, for the router.
  TruthOrDareRound round({
    String questionType = 'truth',
    String questionText = 'What made you smile today?',
    String? answerA,
    bool bothAnswered = false,
  }) => TruthOrDareRound(
    id: 'r3',
    sessionId: 's1',
    roundNumber: 3,
    questionId: 'q-r3',
    questionType: questionType,
    questionText: questionText,
    activePartnerId: 'user-a',
    answerA: answerA,
    bothAnswered: bothAnswered,
  );

  /// The session router over round 3 of a game user-a started, so user-a is
  /// up; [rounds] is what each read of the rounds answers.
  Future<void> pumpSession(
    WidgetTester tester, {
    required List<TruthOrDareRound> Function() rounds,
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        // The result screen is not on the shell yet and still sizes itself
        // with ScreenUtil, as the app sets it up.
        ScreenUtilInit(
          designSize: phone,
          builder:
              (_, __) => const TruthOrDareSessionRouterScreen(sessionId: 's1'),
        ),
        prefs: await testPrefs(),
        reduceMotion: true,
        overrides: [
          ...roundOverrides(calls, repository: repository),
          ...counted(rounds: rounds),
          gameSessionLiveProvider.overrideWith(
            (_, __) => const Stream<void>.empty(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  group('the truth', () {
    testWidgets('sending a truth saves it and refreshes the round, without '
        'navigating', (tester) async {
      await pumpRouted(tester, truthOnRound());
      await readRoundAndSession(tester);
      expect((roundReads, sessionReads), (1, 1));

      await send(tester, '  $answer  ');

      expect(calls.sent, [(roundId: 'r3', answer: answer)]);
      verifyMarkedSeen(1);
      await readRoundAndSession(tester);
      // Read again, not the cached ones: the router above learns of the
      // answer from this, not from an event that may not have come yet.
      expect((roundReads, sessionReads), (2, 2));
      expectStayed(tester, find.byType(TruthRevealScreen));
      expect(find.text(notSent), findsNothing);
    });

    testWidgets('opened as its own route, it still returns to the game', (
      tester,
    ) async {
      for (final (name, screen, act) in <
        (String, Widget, Future<void> Function(WidgetTester))
      >[
        ('truthReveal', truthOnRound(), (WidgetTester tester) => send(tester)),
        (
          'dareReveal',
          dareOnRound(),
          (WidgetTester tester) async {
            await tester.tap(find.text(done));
            await tester.pumpAndSettle();
          },
        ),
        // A swap, too: the truth it gives is the router's to show.
        (
          'dareReveal',
          dareOnRound(),
          (WidgetTester tester) async {
            await tester.tap(find.text(swap));
            await tester.pumpAndSettle();
          },
        ),
      ]) {
        useSurface(tester, phone);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          gameRouterHost(
            home: Builder(
              builder:
                  (context) => Center(
                    child: ElevatedButton(
                      onPressed: () => context.pushNamed(name),
                      child: const Text('home'),
                    ),
                  ),
            ),
            prefs: await testPrefs(),
            overrides: overrides(),
            routes: [
              ...truthOrDareStandIns(),
              GoRoute(
                path: '/$name',
                name: name,
                builder: (context, state) => still(screen),
              ),
            ],
          ),
        );
        await tester.tap(find.text('home'));
        await tester.pumpAndSettle();
        expect(find.text('home'), findsNothing, reason: name);

        await act(tester);

        expect(
          find.text('opened:truthOrDareSessionRouter:s1'),
          findsOneWidget,
          reason: name,
        );
      }
      expect(calls.sent.map((sent) => sent.answer), [answer, 'completed']);
      expect(calls.swaps.single.roundId, 'r3');
    });

    testWidgets('a truth that fails to send says so plainly and can be sent '
        'again', (tester) async {
      calls.failSends = 1;
      calls.results = [
        truthOrDareAnswerSent(),
        {'error': true, 'code': 'SESSION_EXPIRED'},
        truthOrDareAnswerSent(),
      ];
      await pumpRouted(tester, truthOnRound());
      await readRoundAndSession(tester);
      // The control for the line below.
      expect(find.text(notSent), findsNothing);

      // The request fails.
      await send(tester);
      expect(find.text(notSent), findsOneWidget);
      expect(find.textContaining('Exception'), findsNothing);
      expect(find.textContaining('network'), findsNothing);
      verifyMarkedSeen(0);
      // A send that failed reads nothing again: the screen stays as it is.
      await readRoundAndSession(tester);
      expect((roundReads, sessionReads), (1, 1));

      // The server refuses it.
      await tester.tap(find.text('Send it'));
      await tester.pumpAndSettle();
      expect(calls.sent, hasLength(2));
      expect(find.text(notSent), findsOneWidget);
      expect(find.textContaining('SESSION_EXPIRED'), findsNothing);
      expect(find.textContaining('StateError'), findsNothing);
      await readRoundAndSession(tester);
      expect((roundReads, sessionReads), (1, 1));

      // The button still works, and the third send goes through.
      await tester.tap(find.text('Send it'));
      await tester.pumpAndSettle();
      expect(calls.sent, hasLength(3));
      expect(find.text(notSent), findsNothing);
      verifyMarkedSeen(1);
      expectStayed(tester, find.byType(TruthRevealScreen));
    });

    testWidgets('the answer field is readable in a light app', (tester) async {
      await pump(tester, truthOnRound(), theme: AppTheme.lightTheme);
      const hint = 'Say it how you would say it out loud...';

      Color fillUnder(Finder finder) {
        Color? fill;
        tester.element(finder).visitAncestorElements((ancestor) {
          final widget = ancestor.widget;
          if (widget is DecoratedBox && widget.decoration is BoxDecoration) {
            fill = (widget.decoration as BoxDecoration).color;
          }
          return fill == null;
        });
        expect(fill, isNotNull);
        return fill!;
      }

      final hintText = find.text(hint);
      expect(hintText, findsOneWidget);
      final hintInk =
          tester
              .widget<RichText>(
                find.descendant(of: hintText, matching: find.byType(RichText)),
              )
              .text
              .style!
              .color!;
      final panel = fillUnder(hintText);
      // Dark, in a light app: the field did not take the app's light fill.
      expect(panel.computeLuminance(), lessThan(0.05));
      expect(contrast(hintInk, panel), greaterThanOrEqualTo(4.5));

      await tester.enterText(find.byType(TextField), answer);
      await tester.pump();
      final field = find.byType(EditableText);
      final typed = tester.widget<EditableText>(field).style.color!;
      expect(contrast(typed, fillUnder(field)), greaterThanOrEqualTo(4.5));
      // The field draws no fill of its own over the panel.
      expect(
        tester.widget<TextField>(find.byType(TextField)).decoration?.filled,
        isNot(isTrue),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('the dare', () {
    testWidgets('a dare marked done saves and refreshes the round', (
      tester,
    ) async {
      await pumpRouted(tester, dareOnRound());
      await readRoundAndSession(tester);
      expect((roundReads, sessionReads), (1, 1));
      expect(find.text(notSaved), findsNothing);

      await tester.tap(find.text(done));
      await tester.pumpAndSettle();

      expect(calls.sent, [(roundId: 'r3', answer: 'completed')]);
      verifyMarkedSeen(1);
      await readRoundAndSession(tester);
      expect((roundReads, sessionReads), (2, 2));
      expectStayed(tester, find.byType(DareRevealScreen));
    });

    testWidgets('a dare that fails to save says so plainly', (tester) async {
      calls.failSends = 1;
      await pumpRouted(tester, dareOnRound());
      await readRoundAndSession(tester);

      await tester.tap(find.text(done));
      await tester.pumpAndSettle();
      expect(find.text(notSaved), findsOneWidget);
      expect(find.textContaining('Exception'), findsNothing);
      await readRoundAndSession(tester);
      expect((roundReads, sessionReads), (1, 1));

      await tester.tap(find.text(done));
      await tester.pumpAndSettle();
      expect(calls.sent, hasLength(2));
      expect(find.text(notSaved), findsNothing);
    });

    testWidgets('swapping a dare gives a truth without leaving the game', (
      tester,
    ) async {
      await pumpRouted(tester, dareOnRound());
      await readRoundAndSession(tester);
      expect(find.text(swapUsed), findsNothing);

      await tester.tap(find.text(swap));
      await tester.pumpAndSettle();

      verify(() => repository.useSkip('s1', 'user-a', true)).called(1);
      expect(
        verify(
          () => repository.selectQuestionForRound(
            relationshipId: captureAny(named: 'relationshipId'),
            userId: captureAny(named: 'userId'),
            tone: captureAny(named: 'tone'),
            questionType: captureAny(named: 'questionType'),
            sessionId: captureAny(named: 'sessionId'),
          ),
        ).captured,
        ['rel-1', 'user-a', 'connecting', 'truth', 's1'],
      );
      expect(calls.swaps, hasLength(1));
      expect(calls.swaps.single.roundId, 'r3');
      expect(calls.swaps.single.values, {
        'question_id': 'q1',
        'chosen_type': 'truth',
        'is_skip': true,
        'skip_replaced_type': 'dare',
        'is_custom': false,
        // The dare it replaced, kept so the game's later draws keep it out
        // (final review, F5).
        'custom_question_data': jsonEncode({
          'swapped_from_question_id': 'q-r3',
        }),
      });
      expect(calls.questionIdReads, ['r3']);
      // Nothing was answered: a swap is not the dare done.
      expect(calls.sent, isEmpty);
      await readRoundAndSession(tester);
      expect((roundReads, sessionReads), (2, 2));
      expectStayed(tester, find.byType(DareRevealScreen));
      // Not offered again.
      expect(find.text(swap), findsNothing);
      expect(find.text(swapUsed), findsOneWidget);
      expect(find.text(swapFailed), findsNothing);
    });

    testWidgets('after a swap the session router shows the truth for the same '
        'round', (tester) async {
      var swapped = false;
      calls.onSwapped = () => swapped = true;
      await pumpSession(
        tester,
        rounds:
            () => [
              swapped
                  ? round()
                  : round(
                    questionType: 'dare',
                    questionText: 'Do your best impression of me.',
                  ),
            ],
      );
      expect(find.byType(DareRevealScreen), findsOneWidget);

      await tester.tap(find.text(swap));
      await tester.pumpAndSettle();

      expect(find.byType(DareRevealScreen), findsNothing);
      expect(find.byType(TruthRevealScreen), findsOneWidget);
      expect(find.text('What made you smile today?'), findsOneWidget);
      expect(calls.swaps.single.roundId, 'r3');
    });

    testWidgets('a swap that fails says so plainly', (tester) async {
      when(
        () => repository.useSkip(any(), any(), any()),
      ).thenThrow(Exception('rpc failed'));
      await pumpRouted(tester, dareOnRound());
      await readRoundAndSession(tester);

      await tester.tap(find.text(swap));
      await tester.pumpAndSettle();

      expect(find.text(swapFailed), findsOneWidget);
      expect(find.textContaining('Exception'), findsNothing);
      expect(calls.swaps, isEmpty);
      await readRoundAndSession(tester);
      expect((roundReads, sessionReads), (1, 1));
      // The swap was not spent, so it is still offered.
      expect(find.text(swap), findsOneWidget);
    });

    testWidgets('the swap is offered once a game', (tester) async {
      // The control: with the swap unused, it is offered.
      await pump(tester, dareOnRound());
      expect(find.text(swap), findsOneWidget);
      expect(find.text(swapUsed), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await calls.close();
      calls = FakeTruthOrDareRoundCalls(skipsUsed: 1);
      await pump(tester, dareOnRound());
      expect(find.text(swapUsed), findsOneWidget);
      expect(find.text(swap), findsNothing);
    });
  });

  testWidgets('opening a prompt plays the reveal sound once, and respects the '
      'switch', (tester) async {
    for (final (name, build) in <(String, Widget Function())>[
      ('truth', () => truthOnRound()),
      ('dare', () => dareOnRound()),
    ]) {
      final sounds = FakeSoundService();
      final haptics = FakeHaptics();
      final rebuild = ValueNotifier(0);
      addTearDown(rebuild.dispose);
      await pump(
        tester,
        // A rebuild from above, as a refresh of the round would be.
        ValueListenableBuilder<int>(
          key: ValueKey(name),
          valueListenable: rebuild,
          builder: (context, _, __) => build(),
        ),
        sounds: sounds,
        haptics: haptics,
      );
      rebuild.value++;
      await tester.pumpAndSettle();
      expect(sounds.played, [AppSound.gameReveal], reason: name);
      expect(haptics.lightCount, 1, reason: name);

      // Sound off: the reveal is felt, not heard.
      final silent = FakeSoundService();
      final felt = FakeHaptics();
      await pump(
        tester,
        build(),
        stored: {GamePrefsNotifier.soundKey: false},
        sounds: silent,
        haptics: felt,
      );
      expect(silent.played, isEmpty, reason: name);
      expect(felt.lightCount, 1, reason: name);
    }
  });

  testWidgets('sending, finishing and swapping go through the games\' '
      'feedback', (tester) async {
    for (final (name, screen, label, sound)
        in <(String, Widget, String, AppSound)>[
          ('truth', truthOnRound(), 'Send it', AppSound.gameAnswer),
          ('done', dareOnRound(), done, AppSound.gameAnswer),
          ('swap', dareOnRound(), swap, AppSound.gameTap),
        ]) {
      final sounds = FakeSoundService();
      await pump(
        tester,
        KeyedSubtree(key: ValueKey(name), child: screen),
        sounds: sounds,
      );
      if (name == 'truth') {
        await tester.enterText(find.byType(TextField), answer);
        await tester.pump();
      }
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(sounds.played, [AppSound.gameReveal, sound], reason: name);
    }
  });

  group('watching', () {
    testWidgets('the watcher sees the round finish without leaving the game', (
      tester,
    ) async {
      await pumpRouted(tester, watchingRound());
      await readRoundAndSession(tester);
      expect((roundReads, sessionReads), (1, 1));

      // The control: a change that is not the end of the round reads
      // nothing again.
      calls.roundChanged({'id': 'r3', 'both_answered': false});
      await tester.pumpAndSettle();
      await readRoundAndSession(tester);
      expect((roundReads, sessionReads), (1, 1));

      calls.roundChanged({'id': 'r3', 'both_answered': true});
      await tester.pumpAndSettle();
      await readRoundAndSession(tester);
      expect((roundReads, sessionReads), (2, 2));
      expectStayed(tester, find.byType(PartnerWatchingScreen));
    });

    testWidgets('leaving asks first, in the game\'s dark theme', (
      tester,
    ) async {
      await pump(tester, watchingRound(), theme: ThemeData.light());

      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      final title = find.text('Leave for now?');
      expect(title, findsOneWidget);

      final dialog = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(Material),
      );
      expect(dialog, findsWidgets);
      final surface = tester.widget<Material>(dialog.first).color!;
      // Dark in a light app: the dialog took the game's theme.
      expect(surface.computeLuminance(), lessThan(0.05));
      expect(Theme.of(tester.element(title)).brightness, Brightness.dark);
      for (final words in ['Leave for now?', 'Stay', 'Leave']) {
        final ink =
            tester
                .widget<RichText>(
                  find.descendant(
                    of: find.text(words),
                    matching: find.byType(RichText),
                  ),
                )
                .text
                .style!
                .color!;
        expect(
          contrast(ink, surface),
          greaterThanOrEqualTo(4.5),
          reason: words,
        );
      }
    });

    testWidgets('it says whose turn it is, in white', (tester) async {
      await pump(tester, watchingRound());
      final heading = find.text("Ama's turn");
      expect(heading, findsOneWidget);
      final ink =
          tester
              .widget<RichText>(
                find.descendant(of: heading, matching: find.byType(RichText)),
              )
              .text
              .style!
              .color;
      expect(ink, GameTheme.onGround);
      expect(find.text('What made you smile today?'), findsOneWidget);
      expect(find.byType(TruthOrDareWaitingMark), findsOneWidget);
    });
  });

  group('through the session router', () {
    testWidgets('coming back to a round already drawn shows its prompt', (
      tester,
    ) async {
      var answered = false;
      calls.onSent = () => answered = true;
      await pumpSession(
        tester,
        rounds:
            () => [
              answered ? round(answerA: answer, bothAnswered: true) : round(),
            ],
      );

      expect(find.byType(CardFlipScreen), findsNothing);
      expect(find.byType(TruthRevealScreen), findsOneWidget);
      expect(find.text('What made you smile today?'), findsOneWidget);

      await send(tester);

      expect(calls.sent, [(roundId: 'r3', answer: answer)]);
      expect(find.byType(TruthRevealScreen), findsNothing);
      expect(find.byType(TruthOrDareRoundResultScreen), findsOneWidget);
      // The result screen's own beat, a moment after it lands.
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('a round left open by the old rule: the turn player sees the '
        'prompt, sends, and the round refreshes', (tester) async {
      // The turn player answered before the server closed a round on their
      // answer: it is not both_answered, so they are shown it again.
      var closed = false;
      calls.results = [truthOrDareAnswerSent(existing: true)];
      calls.onSent = () => closed = true;
      await pumpSession(
        tester,
        rounds:
            () => [
              closed
                  ? round(answerA: answer, bothAnswered: true)
                  : round(answerA: answer),
            ],
      );
      expect(find.byType(TruthRevealScreen), findsOneWidget);

      await send(tester);

      // `existing` is a success: no failure line, and the round moved on.
      expect(calls.sent, hasLength(1));
      expect(find.text(notSent), findsNothing);
      expect(find.byType(TruthOrDareRoundResultScreen), findsOneWidget);
      // The result screen's own beat, a moment after it lands.
      await tester.pump(const Duration(seconds: 1));
    });
  });

  testWidgets('with no name for the partner, no round screen says Partner', (
    tester,
  ) async {
    final screens = <String, Widget Function(String name)>{
      'truth': (name) => truthOnRound(partnerName: name, isCustom: true),
      'dare': (name) => dareOnRound(partnerName: name, isCustom: true),
      'watching a truth': (name) => watchingRound(partnerName: name),
      'watching a dare':
          (name) => watchingRound(partnerName: name, questionType: 'dare'),
    };
    expect(screens, isNotEmpty);
    for (final MapEntry(key: label, value: build) in screens.entries) {
      // The control: a known name is shown.
      await pump(
        tester,
        KeyedSubtree(key: ValueKey('$label-known'), child: build('Ama')),
      );
      expect(find.textContaining('Ama'), findsWidgets, reason: label);

      await pump(
        tester,
        KeyedSubtree(key: ValueKey('$label-unknown'), child: build('Partner')),
      );
      expect(find.textContaining('Partner'), findsNothing, reason: label);
      expect(
        find.textContaining(RegExp('[Yy]our partner')),
        findsWidgets,
        reason: label,
      );
    }
  });

  final lightApps = <String, ThemeData>{
    'ThemeData.light()': ThemeData.light(),
    'AppTheme.lightTheme': AppTheme.lightTheme,
  };
  final roundScreens = truthOrDareRoundScreens();
  test('every screen of a round is judged', () {
    expect(
      roundScreens.keys,
      containsAll(['truth', 'dare', 'dare_swapped', 'watching']),
    );
  });
  for (final (themeName, theme, name, screen) in [
    for (final themed in lightApps.entries)
      for (final screen in roundScreens.entries)
        (themed.key, themed.value, screen.key, screen.value),
  ]) {
    testWidgets('$name: everything written can be read where it sits, in a '
        'light app (under $themeName)', (tester) async {
      await pumpTruthOrDareScreen(tester, screen, theme: theme);

      final ink = truthOrDareInkWhereItSits(tester);
      expect(ink, isNotEmpty);
      // The control: the top of the body is on the red, where only white
      // reads.
      expect(
        truthOrDareBackdropAt(0, phone.height).computeLuminance(),
        greaterThan(GameTheme.ground.computeLuminance() * 10),
      );
      expect(
        ink
            .where((piece) => piece.contrast < piece.needed)
            .map(
              (piece) => '${piece.text} (${piece.contrast.toStringAsFixed(2)})',
            ),
        isEmpty,
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
    testWidgets('on a small phone at large text each round screen fits, its '
        'action in reach${fitThemeSuffix(themeName, theme)}', (tester) async {
      const small = Size(320, 568);
      final screens = <String, Widget>{
        'truth': truthOnRound(),
        'dare': dareOnRound(),
        'watching': watchingRound(),
      };
      expect(screens, isNotEmpty);
      for (final MapEntry(key: name, value: screen) in screens.entries) {
        await pump(
          tester,
          KeyedSubtree(key: ValueKey(name), child: screen),
          surface: small,
          textScale: 1.3,
          theme: theme,
        );
        expect(tester.takeException(), isNull, reason: name);
        final body = tester.getRect(find.byType(GameContentWidth).first);
        final card = tester.getRect(find.byType(TruthOrDarePromptCard));
        expect(card.top, greaterThanOrEqualTo(body.top), reason: name);
        expect(card.left, greaterThanOrEqualTo(0), reason: name);
        expect(card.right, lessThanOrEqualTo(small.width), reason: name);
        final action = find.byType(TruthOrDarePrimaryAction);
        if (name != 'watching') {
          expect(action, findsOneWidget, reason: name);
          final rect = tester.getRect(action);
          expect(rect.bottom, lessThanOrEqualTo(small.height), reason: name);
          expect(rect.top, greaterThan(card.top), reason: name);
        }
      }
    });
  }

  group('after a write', () {
    late _Held held;
    setUp(() => held = _Held());
    tearDown(() => held.close());

    /// Truth or Dare's providers, the counted round and session, and the
    /// round's requests held until the test answers them.
    List<Override> holding() => [
      ...truthOrDareOverrides(repository: repository),
      ...counted(),
      ...held.overrides(),
    ];

    GamePrimaryButton primary(WidgetTester tester) =>
        tester.widget<GamePrimaryButton>(find.byType(GamePrimaryButton));

    GameSecondaryButton swapButton(WidgetTester tester) =>
        tester.widget<GameSecondaryButton>(find.byType(GameSecondaryButton));

    testWidgets('two taps on Send it make one request', (tester) async {
      await pump(tester, truthOnRound(), overriding: holding());
      await tester.enterText(find.byType(TextField), answer);
      await tester.pump();

      await tester.tap(find.text('Send it'));
      await tester.pump();
      await tester.tap(find.text('Send it'));
      await tester.pump();
      expect(held.submits, hasLength(1));

      held.submits.single.reply.complete(truthOrDareAnswerSent());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send it'));
      await tester.pumpAndSettle();
      expect(held.submits, hasLength(1));
    });

    testWidgets('two taps on Done make one request', (tester) async {
      await pump(tester, dareOnRound(), overriding: holding());

      await tester.tap(find.text(done));
      await tester.pump();
      await tester.tap(find.text(done));
      await tester.pump();
      expect(held.submits, hasLength(1));
      expect(held.submits.single.answer, 'completed');

      held.submits.single.reply.complete(truthOrDareAnswerSent());
      await tester.pumpAndSettle();
      await tester.tap(find.text(done));
      await tester.pumpAndSettle();
      expect(held.submits, hasLength(1));
    });

    testWidgets('two taps on the swap make one request', (tester) async {
      final skip = Completer<bool>();
      when(
        () => repository.useSkip(any(), any(), any()),
      ).thenAnswer((_) => skip.future);
      await pump(tester, dareOnRound(), overriding: holding());

      await tester.tap(find.text(swap));
      await tester.pump();
      await tester.tap(find.byType(GameSecondaryButton));
      await tester.pump();
      verify(() => repository.useSkip(any(), any(), any())).called(1);

      skip.complete(true);
      await tester.pumpAndSettle();
      expect(held.swaps, hasLength(1));
      held.swaps.single.complete();
      await tester.pumpAndSettle();
      verifyNever(() => repository.useSkip(any(), any(), any()));
      expect(held.swaps, hasLength(1));
    });

    testWidgets('after a swap that worked, Done before the re-read sends '
        'nothing', (tester) async {
      await pump(tester, dareOnRound(), overriding: holding());
      // The control: before the swap, Done is there to tap.
      expect(primary(tester).onTap, isNotNull);

      await tester.tap(find.text(swap));
      await tester.pumpAndSettle();
      expect(held.swaps, hasLength(1));
      held.swaps.single.complete();
      await tester.pumpAndSettle();

      // The round is a truth now; the router has not yet shown it.
      expect(find.text(swapUsed), findsOneWidget);
      expect(primary(tester).busy, isTrue);
      await tester.tap(find.text(done));
      await tester.pumpAndSettle();
      expect(held.submits, isEmpty);
    });

    testWidgets('after a Done that worked, the swap does nothing', (
      tester,
    ) async {
      await pump(tester, dareOnRound(), overriding: holding());
      // The control: before Done, the swap is there to tap.
      expect(swapButton(tester).onTap, isNotNull);

      await tester.tap(find.text(done));
      await tester.pump();
      held.submits.single.reply.complete(truthOrDareAnswerSent());
      await tester.pumpAndSettle();

      expect(primary(tester).busy, isTrue);
      expect(swapButton(tester).onTap, isNull);
      await tester.tap(find.text(swap));
      await tester.pumpAndSettle();
      verifyNever(() => repository.useSkip(any(), any(), any()));
      expect(held.swaps, isEmpty);
    });

    testWidgets('a rebuild from above with the same round, once it has been '
        'read again, gives the controls back', (tester) async {
      final rebuild = ValueNotifier(0);
      addTearDown(rebuild.dispose);
      await pump(
        tester,
        ValueListenableBuilder<int>(
          valueListenable: rebuild,
          builder: (context, _, __) => truthOnRound(),
        ),
        overriding: holding(),
      );
      await tester.enterText(find.byType(TextField), answer);
      await tester.pump();
      await tester.tap(find.text('Send it'));
      await tester.pump();
      held.submits.single.reply.complete(truthOrDareAnswerSent());
      await tester.pumpAndSettle();
      expect(primary(tester).busy, isTrue);

      // Rebuilt while the round is still being read again: still quiet.
      rebuild.value++;
      await tester.pump();
      expect(primary(tester).busy, isTrue);
      expect(primary(tester).onTap, isNull);

      // Read again, and the router drew this same screen: the round did not
      // move on, so the player can act on it again.
      await readRoundAndSession(tester);
      rebuild.value++;
      await tester.pumpAndSettle();
      expect(primary(tester).busy, isFalse);
      expect(primary(tester).onTap, isNotNull);
      await tester.tap(find.text('Send it'));
      await tester.pump();
      expect(held.submits, hasLength(2));
      held.submits.last.reply.complete(truthOrDareAnswerSent());
      await tester.pumpAndSettle();
    });

    testWidgets('until the session says whether the swap is used, neither '
        'the swap nor the notice is drawn', (tester) async {
      for (final (label, answerRead, shows) in <
        (String, void Function(Completer<int>), String)
      >[
        ('unused', (read) => read.complete(0), swap),
        ('used', (read) => read.complete(1), swapUsed),
        // A read that fails offers the swap, as before.
        ('failed', (read) => read.completeError(Exception('offline')), swap),
      ]) {
        held.holdSkips = true;
        await pump(
          tester,
          KeyedSubtree(key: ValueKey(label), child: dareOnRound()),
          overriding: holding(),
        );
        expect(held.skips, isNotNull, reason: label);
        expect(find.text(swap), findsNothing, reason: label);
        expect(find.text(swapUsed), findsNothing, reason: label);
        expect(find.byType(GameSecondaryButton), findsNothing, reason: label);

        answerRead(held.skips!);
        await tester.pumpAndSettle();
        expect(find.text(shows), findsOneWidget, reason: label);
      }
    });

    testWidgets('a swap whose round update fails says it did not go through', (
      tester,
    ) async {
      calls.failSwaps = 1;
      await pump(tester, dareOnRound());
      await readRoundAndSession(tester);
      // The control for the line below.
      expect(find.text(swapNotThrough), findsNothing);

      await tester.tap(find.text(swap));
      await tester.pumpAndSettle();

      expect(calls.swaps, hasLength(1));
      // The swap was spent before the update: the notice says so, and the
      // line does not offer a second try there is no button for.
      expect(find.text(swapUsed), findsOneWidget);
      expect(find.text(swapNotThrough), findsOneWidget);
      expect(find.text(swapFailed), findsNothing);
      expect(find.textContaining('Exception'), findsNothing);
      await readRoundAndSession(tester);
      expect((roundReads, sessionReads), (1, 1));
    });

    testWidgets('a saved answer whose prompt cannot be marked seen is still '
        'sent', (tester) async {
      when(
        () => repository.markQuestionSeen(
          relationshipId: any(named: 'relationshipId'),
          questionId: any(named: 'questionId'),
          isCustom: any(named: 'isCustom'),
        ),
      ).thenThrow(Exception('upsert failed'));
      for (final (label, screen, act)
          in <(String, Widget, Future<void> Function(WidgetTester))>[
            ('truth', truthOnRound(), (tester) => send(tester)),
            (
              'dare',
              dareOnRound(),
              (tester) async {
                await tester.tap(find.text(done));
                await tester.pumpAndSettle();
              },
            ),
          ]) {
        roundReads = 0;
        sessionReads = 0;
        await pump(tester, KeyedSubtree(key: ValueKey(label), child: screen));
        await readRoundAndSession(tester);

        await act(tester);

        expect(find.text(notSent), findsNothing, reason: label);
        expect(find.text(notSaved), findsNothing, reason: label);
        expect(find.textContaining('Exception'), findsNothing, reason: label);
        await readRoundAndSession(tester);
        expect((roundReads, sessionReads), (2, 2), reason: label);
      }
      verify(
        () => repository.markQuestionSeen(
          relationshipId: any(named: 'relationshipId'),
          questionId: any(named: 'questionId'),
          isCustom: any(named: 'isCustom'),
        ),
      ).called(2);
    });

    testWidgets('the answer field shows where the focus is', (tester) async {
      await pump(tester, truthOnRound());
      final palette = TruthOrDarePalette.of(
        tester.element(find.byType(TextField)),
      );

      BoxDecoration panel() {
        BoxDecoration? found;
        tester.element(find.byType(EditableText)).visitAncestorElements((
          ancestor,
        ) {
          final widget = ancestor.widget;
          if (widget is DecoratedBox &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).color == palette.panel) {
            found = widget.decoration as BoxDecoration;
          }
          return found == null;
        });
        expect(found, isNotNull);
        return found!;
      }

      final resting = panel().border! as Border;
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      final focused = panel().border! as Border;

      expect(focused, isNot(resting));
      expect(focused.top.width, 2);
      expect(
        contrast(focused.top.color, palette.panel),
        greaterThanOrEqualTo(3),
      );
    });

    testWidgets('an error on the watched round surfaces nowhere', (
      tester,
    ) async {
      await pump(tester, watchingRound(), overriding: holding());
      // The control: a round that finishes still reads again.
      held.round.add({'id': 'r3', 'both_answered': true});
      await tester.pumpAndSettle();
      await readRoundAndSession(tester);
      final reads = (roundReads, sessionReads);
      expect(reads.$1, greaterThanOrEqualTo(1));

      held.round.addError(Exception('realtime dropped'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(PartnerWatchingScreen), findsOneWidget);
      expect(find.textContaining('realtime'), findsNothing);
      await readRoundAndSession(tester);
      expect((roundReads, sessionReads), reads);
    });

    testWidgets('the watched round\'s stream hands its errors on', (
      tester,
    ) async {
      final source = StreamController<List<Map<String, dynamic>>>();
      addTearDown(source.close);
      // Through the real provider, over a client whose round stream is
      // [source].
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameHost(
          watchingRound(),
          prefs: await testPrefs(),
          reduceMotion: true,
          overrides: [
            ...truthOrDareOverrides(repository: repository),
            ...counted(),
            supabaseClientProvider.overrideWithValue(roundStreamClient(source)),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(source.hasListener, isTrue);

      source.add([
        {'id': 'r3', 'both_answered': false},
      ]);
      await tester.pumpAndSettle();
      source.addError(Exception('realtime dropped'));
      await tester.pumpAndSettle();

      // Not uncaught: the provider took it, and the screen let it be.
      expect(tester.takeException(), isNull);
      expect(find.byType(PartnerWatchingScreen), findsOneWidget);
    });
  });

  testWidgets('through the session router, a send that fails leaves the '
      'prompt on screen with its plain line', (tester) async {
    calls.failSends = 1;
    var broken = false;
    await pumpSession(
      tester,
      rounds: () {
        if (broken) throw Exception('offline');
        return [round()];
      },
    );
    expect(find.byType(TruthRevealScreen), findsOneWidget);

    await send(tester);

    expect(find.byType(TruthRevealScreen), findsOneWidget);
    expect(find.text(notSent), findsOneWidget);
    expect(routerError, findsNothing);

    // The positive control: the router does show its sentence when its own
    // read fails with nothing on screen to keep, so its absence above is
    // the send's doing. (A refresh that fails over a round already on
    // screen keeps the round and what was typed: final review, F1.)
    broken = true;
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpSession(
      tester,
      rounds: () {
        if (broken) throw Exception('offline');
        return [round()];
      },
    );
    expect(find.byType(TruthRevealScreen), findsNothing);
    expect(routerError, findsOneWidget);
  });
}

/// The round's requests, each held until the test answers it.
class _Held {
  final submits = <({String answer, Completer<Map<String, dynamic>> reply})>[];
  final swaps = <Completer<void>>[];

  /// The skip-status read, when [holdSkips]; else it answers [skipsUsed].
  bool holdSkips = false;
  int skipsUsed = 0;
  Completer<int>? skips;

  final round = StreamController<Map<String, dynamic>>.broadcast();

  Future<void> close() => round.close();

  List<Override> overrides() => [
    truthOrDareSubmitAnswerProvider.overrideWithValue(({
      required String roundId,
      required String answer,
    }) {
      final reply = Completer<Map<String, dynamic>>();
      submits.add((answer: answer, reply: reply));
      return reply.future;
    }),
    truthOrDareSwapRoundProvider.overrideWithValue(({
      required String roundId,
      required Map<String, dynamic> values,
    }) {
      final done = Completer<void>();
      swaps.add(done);
      return done.future;
    }),
    truthOrDareRoundStreamProvider.overrideWith((ref, id) => round.stream),
    truthOrDareSkipsUsedProvider.overrideWithValue(({
      required String sessionId,
      required bool isPartnerA,
    }) {
      if (!holdSkips) return Future.value(skipsUsed);
      return (skips = Completer<int>()).future;
    }),
    truthOrDareRoundQuestionIdProvider.overrideWithValue(
      (roundId) async => 'q-$roundId',
    ),
  ];
}

class _Client extends Mock implements SupabaseClient {}

class _Query extends Mock implements SupabaseQueryBuilder {}

class _StreamFilter extends Mock implements SupabaseStreamFilterBuilder {}

class _Stream extends Mock implements SupabaseStreamBuilder {}

/// A client whose round stream (`from(...).stream(...).eq(...)`) is
/// [source], listened to as the watcher listens: with one callback.
SupabaseClient roundStreamClient(
  StreamController<List<Map<String, dynamic>>> source,
) {
  final client = _Client();
  final query = _Query();
  final filter = _StreamFilter();
  final stream = _Stream();
  when(() => client.from(any())).thenAnswer((_) => query);
  when(
    () => query.stream(primaryKey: any(named: 'primaryKey')),
  ).thenAnswer((_) => filter);
  when(() => filter.eq(any(), any())).thenAnswer((_) => stream);
  when(() => stream.listen(any())).thenAnswer(
    (invocation) => source.stream.listen(
      invocation.positionalArguments.first
          as void Function(List<Map<String, dynamic>>)?,
    ),
  );
  return client;
}
