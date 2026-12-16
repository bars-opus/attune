import 'dart:async';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/data/models/game_session.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_player_turn_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_round_result_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_session_router_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/truth_or_dare_round_calls.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_paper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_test_support.dart';
import '../platform/support/route_recorder.dart';
import 'support/shell_screens.dart';
import 'support/truth_or_dare_fakes.dart';

/// A round in play -- the player's truth and dare -- and
/// how it stays in one place: each screen saves what happened and reads the
/// round again, and the session router above it shows what comes next.
void main() {
  setUpAll(() async {
    registerFallbackValue(<String, dynamic>{});
    await loadGameTestFonts();
  });

  const answer = 'The way you laughed at breakfast.';
  const notSent = 'Your answer could not be sent. Try again.';
  const doneFailed = 'Done could not be sent. Try again.';
  // The router's own sentence when a read of its fails, as far as it is
  // the same in every wording of it.
  final routerError = find.textContaining('Something went wrong');
  const done = 'Done';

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
  /// and the envelopes' drift never settles otherwise.
  Widget still(Widget child) => Builder(
    builder:
        (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child,
        ),
  );

  /// The player's truth and dare of round 3, as the router draws them.
  Widget truthTurn({String partnerName = 'Ama', bool isCustom = false}) =>
      playerTurn(
        partnerName: partnerName,
        round: truthOrDareRound(isCustom: isCustom),
      );
  Widget dareTurn({String partnerName = 'Ama', bool isCustom = false}) =>
      playerTurn(
        partnerName: partnerName,
        round: truthOrDareRound(
          questionType: 'dare',
          questionText: 'Do your best impression of me.',
          isCustom: isCustom,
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

  /// The session router over round 3 of a game user-b started, so user-a is
  /// up; [rounds] is what each read of the rounds answers.
  Future<void> pumpSession(
    WidgetTester tester, {
    required List<TruthOrDareRound> Function() rounds,
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        // The result screen still sizes itself with ScreenUtil, as the app
        // sets it up.
        ScreenUtilInit(
          designSize: phone,
          builder:
              (_, __) => const TruthOrDareSessionRouterScreen(sessionId: 's1'),
        ),
        prefs: await testPrefs(),
        reduceMotion: true,
        overrides: [
          ...roundOverrides(calls, repository: repository),
          ...counted(
            rounds: rounds,
            session: () => truthOrDareSession(initiatorId: 'user-b'),
          ),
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
      await pumpRouted(tester, truthTurn());
      await readRoundAndSession(tester);
      expect((roundReads, sessionReads), (1, 1));

      await send(tester, '  $answer  ');

      expect(calls.sent, [(roundId: 'r3', answer: answer)]);
      await readRoundAndSession(tester);
      // Read again, not the cached ones: the router above learns of the
      // answer from this, not from an event that may not have come yet.
      expect((roundReads, sessionReads), (2, 2));
      expectStayed(tester, find.byType(TruthOrDarePlayerTurnScreen));
      expect(find.text(notSent), findsNothing);
    });

    testWidgets('a truth that fails to send says so plainly and can be sent '
        'again', (tester) async {
      calls.failSends = 1;
      calls.results = [
        truthOrDareAnswerSent(),
        {'error': true, 'code': 'SESSION_EXPIRED'},
        truthOrDareAnswerSent(),
      ];
      await pumpRouted(tester, truthTurn());
      await readRoundAndSession(tester);
      expect(find.text(notSent), findsNothing);

      // The request fails.
      await send(tester);
      expect(find.text(notSent), findsOneWidget);
      expect(find.textContaining('Exception'), findsNothing);
      expect(find.textContaining('network'), findsNothing);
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
      expectStayed(tester, find.byType(TruthOrDarePlayerTurnScreen));
    });

    testWidgets('the answer field is readable in a light app', (tester) async {
      await pump(tester, truthTurn(), theme: AppTheme.lightTheme);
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
      // The paper's own cream, in any app: the field is written on the
      // sheet (owner 2026-12-13) and did not take the app's fill.
      expect(panel, truthOrDarePaperColor);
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

    testWidgets('the answer field has no border on the paper', (tester) async {
      await pump(tester, truthTurn());
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('game-answer-paper-focus')), findsNothing);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).showCursor,
        isTrue,
      );
    });
  });

  group('the dare', () {
    testWidgets('a dare marked done saves and refreshes the round', (
      tester,
    ) async {
      await pumpRouted(tester, dareTurn());
      await readRoundAndSession(tester);
      expect((roundReads, sessionReads), (1, 1));

      await tester.tap(find.text(done));
      await tester.pumpAndSettle();

      expect(calls.doneCalls, ['r3']);
      await readRoundAndSession(tester);
      expect((roundReads, sessionReads), (2, 2));
      expectStayed(tester, find.byType(TruthOrDarePlayerTurnScreen));
    });

    testWidgets('a dare that fails to save says so plainly', (tester) async {
      calls.failDones = 1;
      await pumpRouted(tester, dareTurn());
      await readRoundAndSession(tester);
      expect(find.text(doneFailed), findsNothing);

      await tester.tap(find.text(done));
      await tester.pumpAndSettle();

      expect(find.text(doneFailed), findsOneWidget);
      expect(find.textContaining('Exception'), findsNothing);
      await readRoundAndSession(tester);
      expect((roundReads, sessionReads), (1, 1));
      expectStayed(tester, find.byType(TruthOrDarePlayerTurnScreen));
    });
  });

  testWidgets('sending and finishing go through the games\' feedback', (
    tester,
  ) async {
    for (final (name, screen, label)
        in <(String, Widget, String)>[
          ('truth', truthTurn(), 'Send it'),
          ('done', dareTurn(), done),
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
      expect(sounds.played, isNotEmpty, reason: name);
    }
  });

  group('through the session router', () {
    testWidgets('a full 1000-character answer is written, sent and shown '
        'without overflow', (tester) async {
      final long = ('the way you laugh at breakfast ' * 40).substring(0, 999) + '.';
      var answered = false;
      calls.onSent = () => answered = true;
      await pumpSession(
        tester,
        rounds:
            () => [
              answered ? round(answerA: long, bothAnswered: true) : round(),
            ],
      );

      await tester.enterText(find.byType(TextField), long);
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Send it'));
      await tester.pumpAndSettle();

      expect(calls.sent, [(roundId: 'r3', answer: long)]);
      expect(find.byType(TruthOrDareRoundResultScreen), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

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

      expect(find.byType(TruthOrDarePlayerTurnScreen), findsOneWidget);
      expect(find.byKey(const Key('tod-envelope-truth')), findsNothing);
      expect(find.text('What made you smile today?'), findsOneWidget);

      await send(tester);

      expect(calls.sent, [(roundId: 'r3', answer: answer)]);
      expect(find.byType(TruthOrDarePlayerTurnScreen), findsNothing);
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
      expect(find.byType(TruthOrDarePlayerTurnScreen), findsOneWidget);

      await send(tester);

      // `existing` is a success: no failure line, and the round moved on.
      expect(calls.sent, hasLength(1));
      expect(find.text(notSent), findsNothing);
      expect(find.byType(TruthOrDareRoundResultScreen), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('a send that fails leaves the prompt on screen with its '
        'plain line', (tester) async {
      calls.failSends = 1;
      var broken = false;
      await pumpSession(
        tester,
        rounds: () {
          if (broken) throw Exception('offline');
          return [round()];
        },
      );
      expect(find.byType(TruthOrDarePlayerTurnScreen), findsOneWidget);

      await send(tester);

      expect(find.byType(TruthOrDarePlayerTurnScreen), findsOneWidget);
      expect(find.text(notSent), findsOneWidget);
      expect(routerError, findsNothing);

      // The positive control: the router does show its sentence when its
      // own read fails with nothing on screen to keep, so its absence above
      // is the send's doing.
      broken = true;
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpSession(
        tester,
        rounds: () {
          if (broken) throw Exception('offline');
          return [round()];
        },
      );
      expect(find.byType(TruthOrDarePlayerTurnScreen), findsNothing);
      expect(routerError, findsOneWidget);
    });
  });

  testWidgets('with no name for the partner, no turn screen says Partner', (
    tester,
  ) async {
    final screens = <String, Widget Function(String name)>{
      'truth': (name) => truthTurn(partnerName: name, isCustom: true),
      'dare': (name) => dareTurn(partnerName: name, isCustom: true),
      'watching a truth': (name) => watcherTurn(partnerName: name),
      'watching a dare':
          (name) => watcherTurn(
            partnerName: name,
            round: truthOrDareRound(
              questionType: 'dare',
              activePartnerId: 'user-b',
            ),
          ),
    };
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
      containsAll([
        'turn_envelopes',
        'turn_truth',
        'turn_dare',
        'watching_choosing',
        'watching_dare',
      ]),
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

  group('after a write', () {
    late _Held held;
    setUp(() => held = _Held());
    

    /// Truth or Dare's providers, the counted round and session, and the
    /// round's send held until the test answers it.
    List<Override> holding() => [
      ...truthOrDareOverrides(repository: repository),
      ...counted(),
      ...held.overrides(),
    ];

    testWidgets('two taps on Send it make one request', (tester) async {
      await pump(tester, truthTurn(), overriding: holding());
      await tester.enterText(find.byType(TextField), answer);
      await tester.pump();

      await tester.tap(find.text('Send it'));
      await tester.pump();
      await tester.tap(find.text('Send it'), warnIfMissed: false);
      await tester.pump();
      expect(held.submits, hasLength(1));

      held.submits.single.reply.complete(truthOrDareAnswerSent());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send it'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(held.submits, hasLength(1));
    });

    testWidgets('two taps on Done make one request', (tester) async {
      calls.holdDone = Completer<void>();
      await pump(tester, dareTurn());
      await tester.tap(find.text(done));
      await tester.pump();
      await tester.tap(find.text(done), warnIfMissed: false);
      await tester.pump();
      expect(calls.doneCalls, hasLength(1));
      calls.holdDone!.complete();
      await tester.pumpAndSettle();
      expect(calls.doneCalls, hasLength(1));
    });

    testWidgets('a prompt that cannot be marked seen still opens its '
        'envelope', (tester) async {
      when(
        () => repository.markQuestionSeen(
          relationshipId: any(named: 'relationshipId'),
          questionId: any(named: 'questionId'),
          isCustom: any(named: 'isCustom'),
        ),
      ).thenThrow(Exception('upsert failed'));
      await pump(tester, playerTurn());

      await tester.tap(find.byKey(const Key('tod-envelope-truth')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('tod-paper')), findsOneWidget);
      expect(find.textContaining('Exception'), findsNothing);
      expect(find.text('Your envelope could not be opened.'), findsNothing);
    });
  });
}

/// The round's send, held until the test answers it.
class _Held {
  final submits = <({String answer, Completer<Map<String, dynamic>> reply})>[];

  List<Override> overrides() => [
    truthOrDareSubmitAnswerProvider.overrideWithValue(({
      required String roundId,
      required String answer,
    }) {
      final reply = Completer<Map<String, dynamic>>();
      submits.add((answer: answer, reply: reply));
      return reply.future;
    }),
    truthOrDareRoundQuestionIdProvider.overrideWithValue(
      (roundId) async => 'q-$roundId',
    ),
  ];
}
