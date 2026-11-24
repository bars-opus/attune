import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_prefs.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/platform/shell/game_content_width.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/card_flip_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_session_router_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_reveal_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_test_support.dart';
import '../platform/support/route_recorder.dart';
import 'support/truth_or_dare_fakes.dart';

/// Truth or Dare's card flip: the card turns first and the round is saved
/// once it has landed, its three beats go through the games' feedback, and
/// a first-time player is shown how.
void main() {
  setUpAll(() async {
    registerFallbackValue(<String, dynamic>{});
    await loadGameTestFonts();
  });

  const failed = 'The card could not be turned. Try again.';
  const firstStep = 'Tap the card. It gives you a truth or a dare.';
  final seenCoach = {GameCoachStore.key('truth_or_dare'): true};

  CardFlipScreen flip({
    Key? key,
    int roundNumber = 3,
    String partnerName = 'Ama',
  }) => CardFlipScreen(
    key: key,
    sessionId: 's1',
    roundNumber: roundNumber,
    totalRounds: 10,
    tone: 'connecting',
    isPartnerA: true,
    partnerName: partnerName,
    activePartnerId: 'user-a',
  );

  late MockTruthOrDareRepository repository;
  setUp(() {
    repository = MockTruthOrDareRepository();
    flipAnswers(repository);
  });

  Future<void> pump(
    WidgetTester tester, {
    Widget? screen,
    Map<String, Object>? stored,
    FakeSoundService? sounds,
    FakeHaptics? haptics,
    bool reduceMotion = true,
    Size surface = phone,
    double textScale = 1,
    ThemeData? theme,
  }) async {
    useSurface(tester, surface);
    await tester.pumpWidget(
      gameHost(
        screen ?? flip(),
        prefs: await testPrefs(stored ?? seenCoach),
        sound: sounds,
        haptics: haptics,
        reduceMotion: reduceMotion,
        textScale: textScale,
        theme: theme,
        overrides: truthOrDareOverrides(repository: repository),
      ),
    );
    // One frame to build, one for the tutorial's measurement to land.
    await tester.pump();
    await tester.pumpAndSettle();
  }

  Finder card() => find.descendant(
    of: find.byType(CardFlipScreen),
    matching: find.byType(GameTile),
  );

  void verifyRoundsSaved(int times) {
    verify(
      () => repository.createRoundForTurn(
        sessionId: any(named: 'sessionId'),
        roundNumber: any(named: 'roundNumber'),
        activePartnerId: any(named: 'activePartnerId'),
        questionData: any(named: 'questionData'),
      ),
    ).called(times);
  }

  void verifyNoRoundSaved() {
    verifyNever(
      () => repository.createRoundForTurn(
        sessionId: any(named: 'sessionId'),
        roundNumber: any(named: 'roundNumber'),
        activePartnerId: any(named: 'activePartnerId'),
        questionData: any(named: 'questionData'),
      ),
    );
  }

  int draws() =>
      verify(
        () => repository.selectQuestionForRound(
          relationshipId: any(named: 'relationshipId'),
          userId: any(named: 'userId'),
          tone: any(named: 'tone'),
          questionType: any(named: 'questionType'),
          sessionId: any(named: 'sessionId'),
        ),
      ).callCount;

  /// Every Transform between [label] and the screen, with its x scale.
  List<double> xScalesAbove(WidgetTester tester, Finder label) {
    final scales = <double>[];
    tester.element(label).visitAncestorElements((ancestor) {
      final widget = ancestor.widget;
      if (widget is Transform) scales.add(widget.transform.entry(0, 0));
      return true;
    });
    return scales;
  }

  testWidgets('a tap turns the card and saves the round once it has landed', (
    tester,
  ) async {
    await pump(tester, reduceMotion: false);
    expect(find.text('?'), findsOneWidget);
    expect(find.text('Tap the card'), findsOneWidget);

    await tester.tap(card());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Mid-turn: the prompt is drawn and the card is moving, and nothing has
    // been saved -- a save now would let the router replace the card under
    // the player's eyes.
    expect(draws(), 1);
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    verifyNoRoundSaved();

    await tester.pumpAndSettle();

    expect(find.text('TRUTH'), findsOneWidget);
    expect(
      verify(
        () => repository.createRoundForTurn(
          sessionId: captureAny(named: 'sessionId'),
          roundNumber: captureAny(named: 'roundNumber'),
          activePartnerId: captureAny(named: 'activePartnerId'),
          questionData: captureAny(named: 'questionData'),
        ),
      ).captured,
      ['s1', 3, 'user-a', truthOrDarePrompt(type: 'truth')],
    );
  });

  testWidgets('once it has landed the rounds are read again', (tester) async {
    when(
      () => repository.getSessionRounds(any()),
    ).thenAnswer((_) async => const []);
    await pump(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CardFlipScreen)),
    );
    await container.read(truthOrDareSessionRoundsProvider('s1').future);
    verify(() => repository.getSessionRounds('s1')).called(1);

    await tester.tap(card());
    await tester.pumpAndSettle();
    await container.read(truthOrDareSessionRoundsProvider('s1').future);

    // Read again, not the cached list: the router above learns of the
    // round from this, not from an event that may not have come yet.
    verify(() => repository.getSessionRounds('s1')).called(1);
  });

  testWidgets('once the round is saved the session router shows the prompt', (
    tester,
  ) async {
    var saved = false;
    when(() => repository.getSessionRounds('s1')).thenAnswer(
      (_) async =>
          saved
              ? [truthOrDareRound(activePartnerId: 'user-a')]
              : const <TruthOrDareRound>[],
    );
    when(
      () => repository.createRoundForTurn(
        sessionId: any(named: 'sessionId'),
        roundNumber: any(named: 'roundNumber'),
        activePartnerId: any(named: 'activePartnerId'),
        questionData: any(named: 'questionData'),
      ),
    ).thenAnswer((_) async {
      saved = true;
      return truthOrDareRound(activePartnerId: 'user-a');
    });
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        // As the app sets it up: everything is under ScreenUtilInit.
        ScreenUtilInit(
          designSize: phone,
          builder:
              (_, __) => const TruthOrDareSessionRouterScreen(sessionId: 's1'),
        ),
        prefs: await testPrefs(seenCoach),
        overrides: [
          ...truthOrDareOverrides(repository: repository),
          // Round 3 of a game user-a started: user-a is up.
          truthOrDareSessionProvider.overrideWith(
            (_, __) async => truthOrDareSession(),
          ),
          gameSessionLiveProvider.overrideWith(
            (_, __) => const Stream<void>.empty(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CardFlipScreen), findsOneWidget);

    await tester.tap(card());
    await tester.pumpAndSettle();

    // No live event came: the screen's own re-read brought the prompt.
    expect(find.byType(CardFlipScreen), findsNothing);
    expect(find.byType(TruthRevealScreen), findsOneWidget);
  });

  testWidgets('two taps turn one card', (tester) async {
    final sounds = FakeSoundService();
    await pump(tester, sounds: sounds, reduceMotion: false);

    await tester.tap(card());
    await tester.tap(card());
    await tester.pumpAndSettle();

    verify(() => repository.selectRandomType()).called(1);
    expect(draws(), 1);
    verifyRoundsSaved(1);
    expect(sounds.played, [AppSound.gameCardFlip, AppSound.gameTruth]);
  });

  testWidgets('landing on a dare plays the dare sound, on a truth the truth '
      'sound', (tester) async {
    for (final (type, verdict, word) in [
      ('dare', AppSound.gameDare, 'DARE'),
      ('truth', AppSound.gameTruth, 'TRUTH'),
    ]) {
      flipAnswers(repository, types: [type]);
      final sounds = FakeSoundService();
      final haptics = FakeHaptics();
      await pump(
        tester,
        screen: flip(key: ValueKey(type)),
        sounds: sounds,
        haptics: haptics,
        reduceMotion: false,
      );

      await tester.tap(card());
      await tester.pumpAndSettle();

      expect(find.text(word), findsOneWidget);
      expect(sounds.played, [AppSound.gameCardFlip, verdict], reason: type);
      // The turn ticks; a dare lands harder than a truth.
      expect(haptics.selectionCount, 1, reason: type);
      expect(haptics.mediumCount, type == 'dare' ? 1 : 0, reason: type);
      expect(haptics.lightCount, type == 'truth' ? 1 : 0, reason: type);
    }
  });

  testWidgets('with sound switched off the flip is silent', (tester) async {
    // The control is the test above, where the same tap plays the turn and
    // the verdict.
    final sounds = FakeSoundService();
    final haptics = FakeHaptics();
    await pump(
      tester,
      stored: {...seenCoach, GamePrefsNotifier.soundKey: false},
      sounds: sounds,
      haptics: haptics,
    );

    await tester.tap(card());
    await tester.pumpAndSettle();

    // The card landed and the feel it still has says the feedback ran.
    expect(find.text('TRUTH'), findsOneWidget);
    expect(haptics.selectionCount + haptics.lightCount, 2);
    expect(sounds.played, isEmpty);
  });

  testWidgets('with vibration switched off the flip does not buzz', (
    tester,
  ) async {
    final sounds = FakeSoundService();
    final haptics = FakeHaptics();
    await pump(
      tester,
      stored: {...seenCoach, GamePrefsNotifier.hapticsKey: false},
      sounds: sounds,
      haptics: haptics,
    );

    await tester.tap(card());
    await tester.pumpAndSettle();

    expect(sounds.played, [AppSound.gameCardFlip, AppSound.gameTruth]);
    expect(
      haptics.selectionCount + haptics.lightCount + haptics.mediumCount,
      0,
    );
  });

  testWidgets('under reduce motion the face is there on the next frame', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('?'), findsOneWidget);

    await tester.tap(card());
    await tester.pump();

    expect(find.text('TRUTH'), findsOneWidget);
    expect(find.text('?'), findsNothing);
    expect(tester.binding.transientCallbackCount, 0);
    verifyRoundsSaved(1);
  });

  testWidgets('the face is never drawn mirrored', (tester) async {
    await pump(tester, reduceMotion: false);

    // At rest face down.
    final back = xScalesAbove(tester, find.text('?'));
    expect(back, isNotEmpty);
    expect(back, everyElement(greaterThan(0)));

    await tester.tap(card());
    await tester.pump();
    // Through the turn: narrowed, maybe to nothing, but never flipped over.
    for (var frame = 0; frame < 30; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      for (final label in ['?', 'TRUTH']) {
        final found = find.text(label);
        if (found.evaluate().isEmpty) continue;
        expect(
          xScalesAbove(tester, found),
          everyElement(greaterThanOrEqualTo(0)),
          reason: '$label in frame $frame',
        );
      }
    }
    await tester.pumpAndSettle();

    // At rest face up: the label reads left to right on screen.
    final face = find.text('TRUTH');
    expect(face, findsOneWidget);
    final scales = xScalesAbove(tester, face);
    expect(scales, isNotEmpty);
    expect(scales, everyElement(greaterThan(0)));
    final toScreen = tester.renderObject<RenderBox>(face).getTransformTo(null);
    expect(toScreen.entry(0, 0), greaterThan(0));
  });

  testWidgets('a prompt that cannot be drawn says so, and the next tap tries '
      'again', (tester) async {
    var calls = 0;
    when(
      () => repository.selectQuestionForRound(
        relationshipId: any(named: 'relationshipId'),
        userId: any(named: 'userId'),
        tone: any(named: 'tone'),
        questionType: any(named: 'questionType'),
        sessionId: any(named: 'sessionId'),
      ),
    ).thenAnswer((_) async {
      if (calls++ == 0) throw Exception('No questions available');
      return truthOrDarePrompt();
    });
    await pump(tester, reduceMotion: false);
    // The control for the message below.
    expect(find.text(failed), findsNothing);

    await tester.tap(card());
    await tester.pumpAndSettle();

    expect(find.text(failed), findsOneWidget);
    expect(find.textContaining('No questions'), findsNothing);
    expect(find.textContaining('Exception'), findsNothing);
    expect(find.text('?'), findsOneWidget);
    expect(find.text('TRUTH'), findsNothing);
    verifyNoRoundSaved();

    await tester.tap(card());
    await tester.pumpAndSettle();

    expect(calls, 2);
    expect(find.text(failed), findsNothing);
    expect(find.text('TRUTH'), findsOneWidget);
    verifyRoundsSaved(1);
  });

  testWidgets('a round that cannot be saved says so, and the next tap tries '
      'again', (tester) async {
    var calls = 0;
    when(
      () => repository.createRoundForTurn(
        sessionId: any(named: 'sessionId'),
        roundNumber: any(named: 'roundNumber'),
        activePartnerId: any(named: 'activePartnerId'),
        questionData: any(named: 'questionData'),
      ),
    ).thenAnswer((_) async {
      if (calls++ == 0) throw Exception('insert failed');
      return truthOrDareRound();
    });
    await pump(tester, reduceMotion: false);
    expect(find.text(failed), findsNothing);

    await tester.tap(card());
    await tester.pumpAndSettle();

    // Back face down, so the next tap is a whole new turn.
    expect(find.text(failed), findsOneWidget);
    expect(find.textContaining('insert failed'), findsNothing);
    expect(find.text('?'), findsOneWidget);
    expect(find.text('TRUTH'), findsNothing);

    await tester.tap(card());
    await tester.pumpAndSettle();

    // Saved for real: a cached failure would have answered without asking.
    expect(calls, 2);
    expect(find.text(failed), findsNothing);
    expect(find.text('TRUTH'), findsOneWidget);
  });

  testWidgets('a player\'s second truth is a new draw, not the first one '
      'again', (tester) async {
    var calls = 0;
    when(
      () => repository.selectQuestionForRound(
        relationshipId: any(named: 'relationshipId'),
        userId: any(named: 'userId'),
        tone: any(named: 'tone'),
        questionType: any(named: 'questionType'),
        sessionId: any(named: 'sessionId'),
      ),
    ).thenAnswer((_) async {
      calls++;
      return truthOrDarePrompt(id: 'q$calls', text: 'Prompt $calls');
    });
    final round = ValueNotifier(3);
    addTearDown(round.dispose);
    // Rounds 3 and 5 in one game, under one set of providers: the same
    // tone, kind and session, so the same key.
    await pump(
      tester,
      screen: ValueListenableBuilder<int>(
        valueListenable: round,
        builder:
            (context, number, _) =>
                flip(key: ValueKey(number), roundNumber: number),
      ),
    );

    await tester.tap(card());
    await tester.pumpAndSettle();
    round.value = 5;
    await tester.pumpAndSettle();
    expect(find.text('?'), findsOneWidget);
    await tester.tap(card());
    await tester.pumpAndSettle();

    expect(calls, 2);
    final saved =
        verify(
          () => repository.createRoundForTurn(
            sessionId: any(named: 'sessionId'),
            roundNumber: captureAny(named: 'roundNumber'),
            activePartnerId: any(named: 'activePartnerId'),
            questionData: captureAny(named: 'questionData'),
          ),
        ).captured;
    expect(saved, [
      3,
      truthOrDarePrompt(id: 'q1', text: 'Prompt 1'),
      5,
      truthOrDarePrompt(id: 'q2', text: 'Prompt 2'),
    ]);
  });

  testWidgets('a first-time player is shown how, and can still tap the card', (
    tester,
  ) async {
    await pump(tester, stored: const {});

    expect(find.text(firstStep), findsOneWidget);
    final ring = find.byKey(const ValueKey('game-coach-ring'));
    expect(ring, findsOneWidget);
    final cardRect = tester.getRect(card());
    expect(tester.getRect(ring), rectMoreOrLessEquals(cardRect.inflate(5)));
    final bubble = tester.getRect(find.byType(GameCoachBubble));
    expect(bubble.contains(cardRect.center), isFalse);

    await tester.tap(card());
    await tester.pumpAndSettle();

    expect(find.text('TRUTH'), findsOneWidget);
    verifyRoundsSaved(1);
  });

  testWidgets('the tutorial\'s second step names the partner', (tester) async {
    await pump(tester, stored: const {});
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(
      find.text('Answer it, or do it. Ama sees how it went.'),
      findsOneWidget,
    );
    // Still at the card, so its bubble stays clear of it.
    final cardRect = tester.getRect(card());
    expect(
      tester.getRect(find.byKey(const ValueKey('game-coach-ring'))),
      rectMoreOrLessEquals(cardRect.inflate(5)),
    );
    expect(
      tester.getRect(find.byType(GameCoachBubble)).contains(cardRect.center),
      isFalse,
    );
  });

  testWidgets('with no name for the partner the second step says your '
      'partner', (tester) async {
    await pump(tester, stored: const {}, screen: flip(partnerName: 'Partner'));
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(
      find.text('Answer it, or do it. Your partner sees how it went.'),
      findsOneWidget,
    );
    expect(find.textContaining('Partner sees'), findsNothing);
  });

  testWidgets('How to play in settings replays the tutorial', (tester) async {
    await pump(tester);
    // The control for the step showing below.
    expect(find.text(firstStep), findsNothing);
    expect(find.text('Tap the card'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Support'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('How to play'));
    await tester.pumpAndSettle();

    expect(find.byType(GameSettingsSheet), findsNothing);
    expect(find.text(firstStep), findsOneWidget);
    expect(find.byKey(const ValueKey('game-coach-ring')), findsOneWidget);
  });

  testWidgets('the screen does not navigate', (tester) async {
    // Stand-ins for the two routes the flip used to replace itself with.
    GoRoute standIn(String name) => GoRoute(
      path: '/stand-in/$name',
      name: name,
      builder: (context, state) => Text('opened:$name'),
    );
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        home: flip(),
        prefs: await testPrefs(seenCoach),
        overrides: truthOrDareOverrides(repository: repository),
        routes: [standIn('truthReveal'), standIn('dareReveal')],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(card());
    await tester.pumpAndSettle();

    // The control: the turn ran to the end and the round was saved.
    expect(find.text('TRUTH'), findsOneWidget);
    verifyRoundsSaved(1);
    expect(find.textContaining('opened:'), findsNothing);
    expect(find.text('Continue to Truth →'), findsNothing);
    final router = GoRouter.of(tester.element(find.byType(CardFlipScreen)));
    expect(router.routerDelegate.currentConfiguration.uri.toString(), '/');
  });

  testWidgets('turning the card counts as having seen the tutorial', (
    tester,
  ) async {
    final round = ValueNotifier(3);
    addTearDown(round.dispose);
    await pump(
      tester,
      stored: const {},
      screen: ValueListenableBuilder<int>(
        valueListenable: round,
        builder:
            (context, number, _) =>
                flip(key: ValueKey(number), roundNumber: number),
      ),
    );
    // The control: a first-time player is shown the tutorial.
    expect(find.text(firstStep), findsOneWidget);

    // They do what it says, rather than Skip or Got it.
    await tester.tap(card());
    await tester.pumpAndSettle();
    verifyRoundsSaved(1);

    // Their next turn: a fresh screen, as the router builds one.
    round.value = 5;
    await tester.pumpAndSettle();
    expect(find.text('?'), findsOneWidget);
    expect(find.text(firstStep), findsNothing);
    expect(find.byType(GameCoachBubble), findsNothing);
  });

  testWidgets('reduce motion switched on mid-turn lands the card and saves '
      'the round once', (tester) async {
    final reduce = ValueNotifier(false);
    addTearDown(reduce.dispose);
    await pump(
      tester,
      reduceMotion: false,
      screen: ValueListenableBuilder<bool>(
        valueListenable: reduce,
        builder:
            (context, on, _) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: on),
              child: flip(),
            ),
      ),
    );

    await tester.tap(card());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // The control: mid-turn, nothing saved yet.
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    verifyNoRoundSaved();

    reduce.value = true;
    await tester.pumpAndSettle();

    expect(find.text('TRUTH'), findsOneWidget);
    verifyRoundsSaved(1);
  });

  testWidgets('leaving mid-turn saves nothing', (tester) async {
    final leave = ValueNotifier(false);
    addTearDown(leave.dispose);
    await pump(
      tester,
      reduceMotion: false,
      screen: ValueListenableBuilder<bool>(
        valueListenable: leave,
        builder:
            (context, gone, _) =>
                gone ? const Scaffold(body: Text('elsewhere')) : flip(),
      ),
    );

    await tester.tap(card());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // The control: the prompt was drawn before the player left.
    expect(draws(), 1);

    leave.value = true;
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('elsewhere'), findsOneWidget);
    expect(find.byType(CardFlipScreen), findsNothing);
    verifyNoRoundSaved();
    expect(tester.takeException(), isNull);
  });

  /// The session router over round 3 of a game user-a started, so user-a
  /// is up and the router shows the flip. Its rounds are read through
  /// [repository], so a read that fails shows the router's own error.
  Future<void> pumpRouter(WidgetTester tester) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        // As the app sets it up: everything is under ScreenUtilInit.
        ScreenUtilInit(
          designSize: phone,
          builder:
              (_, __) => const TruthOrDareSessionRouterScreen(sessionId: 's1'),
        ),
        prefs: await testPrefs(seenCoach),
        overrides: [
          ...truthOrDareOverrides(repository: repository),
          truthOrDareSessionProvider.overrideWith(
            (_, __) async => truthOrDareSession(),
          ),
          gameSessionLiveProvider.overrideWith(
            (_, __) => const Stream<void>.empty(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CardFlipScreen), findsOneWidget);
  }

  /// The save throws; [rounds] answers every read of the rounds after the
  /// first, which shows the flip.
  void saveFailsThenRounds(Future<List<TruthOrDareRound>> Function() rounds) {
    when(
      () => repository.createRoundForTurn(
        sessionId: any(named: 'sessionId'),
        roundNumber: any(named: 'roundNumber'),
        activePartnerId: any(named: 'activePartnerId'),
        questionData: any(named: 'questionData'),
      ),
    ).thenThrow(Exception('the answer was lost'));
    var reads = 0;
    when(() => repository.getSessionRounds('s1')).thenAnswer((_) async {
      if (reads++ == 0) return const <TruthOrDareRound>[];
      return rounds();
    });
  }

  const routerError = 'Something went wrong. Go back and try again.';

  testWidgets('a save that fails offline leaves the card where it is, and '
      'the next tap tries again', (tester) async {
    // Offline: the save fails, and so does every read after it.
    saveFailsThenRounds(() async => throw Exception('no connection'));
    await pumpRouter(tester);
    // The control for the error below: the router can show it, and is not.
    expect(find.text(routerError), findsNothing);

    await tester.tap(card());
    await tester.pumpAndSettle();

    expect(find.byType(CardFlipScreen), findsOneWidget);
    expect(find.text(failed), findsOneWidget);
    expect(find.text(routerError), findsNothing);
    expect(find.text('?'), findsOneWidget);

    await tester.tap(card());
    await tester.pumpAndSettle();
    verify(
      () => repository.createRoundForTurn(
        sessionId: any(named: 'sessionId'),
        roundNumber: any(named: 'roundNumber'),
        activePartnerId: any(named: 'activePartnerId'),
        questionData: any(named: 'questionData'),
      ),
    ).called(2);
    expect(draws(), 2);
  });

  testWidgets('a save whose answer was lost, but which landed, brings the '
      'prompt', (tester) async {
    saveFailsThenRounds(
      () async => [truthOrDareRound(activePartnerId: 'user-a')],
    );
    await pumpRouter(tester);

    await tester.tap(card());
    await tester.pumpAndSettle();

    // The round is there: its prompt, not a second card for it.
    expect(find.byType(CardFlipScreen), findsNothing);
    expect(find.byType(TruthRevealScreen), findsOneWidget);
    expect(find.text(failed), findsNothing);
  });

  testWidgets('a save that fails and did not land says so, in place', (
    tester,
  ) async {
    // Only another round's row: this one is not saved.
    saveFailsThenRounds(
      () async => [truthOrDareRound(id: 'r2', roundNumber: 2)],
    );
    await pumpRouter(tester);

    await tester.tap(card());
    await tester.pumpAndSettle();

    // The rounds were asked after the failure, and found nothing for it.
    verify(() => repository.getSessionRounds('s1')).called(2);
    expect(find.byType(CardFlipScreen), findsOneWidget);
    expect(find.text(failed), findsOneWidget);
    expect(find.text(routerError), findsNothing);
  });

  testWidgets('a screen reader hears what the card landed on, and is not '
      'offered a tap the card will not take', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, reduceMotion: false);

    // The control: face down and ready, the card can be tapped and says so.
    final ready = tester.getSemantics(
      find.bySemanticsLabel(RegExp('face down')),
    );
    expect(ready.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    expect(ready.label, contains('Tap to turn it'));

    await tester.tap(card());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Turning, still face down: no tap, and no word of one.
    final busy = tester.getSemantics(
      find.bySemanticsLabel(RegExp('face down')),
    );
    expect(busy.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
    expect(busy.label, isNot(contains('Tap')));

    await tester.pumpAndSettle();

    final verdict = tester.getSemantics(find.bySemanticsLabel('A truth'));
    expect(
      verdict.getSemanticsData().hasFlag(SemanticsFlag.isLiveRegion),
      isTrue,
    );
    semantics.dispose();
  });

  testWidgets('the card is 220 by 300 on a phone', (tester) async {
    await pump(tester);

    final size = tester.getSize(card());
    expect(size.width, moreOrLessEquals(220));
    expect(size.height, moreOrLessEquals(300));
  });

  for (final MapEntry(key: name, value: theme) in fitThemes.entries) {
    for (final (surface, label) in [
      (phone, 'a phone'),
      (const Size(320, 568), 'a small phone'),
    ]) {
      for (final textScale in [1.0, 1.3]) {
        testWidgets('the card shrinks to fit $label at text '
            '${textScale}x${fitThemeSuffix(name, theme)}', (tester) async {
          await pump(
            tester,
            surface: surface,
            textScale: textScale,
            theme: theme,
          );
          expect(tester.takeException(), isNull);

          final body = tester.getRect(find.byType(GameContentWidth));
          final cardRect = tester.getRect(card());
          expect(cardRect.width, lessThanOrEqualTo(220.01));
          expect(cardRect.height, lessThanOrEqualTo(300.01));
          // A card, not a sliver: it keeps its shape as it shrinks.
          expect(
            cardRect.height / cardRect.width,
            moreOrLessEquals(300 / 220, epsilon: 0.01),
          );
          for (final text in ['Your turn', 'Tap the card']) {
            final rect = tester.getRect(find.text(text));
            expect(
              body.top <= rect.top && rect.bottom <= body.bottom,
              isTrue,
              reason: '$text is cut off',
            );
            expect(rect.overlaps(cardRect), isFalse, reason: text);
          }
          expect(
            body.top <= cardRect.top && cardRect.bottom <= body.bottom,
            isTrue,
          );
        });
      }
    }
  }
}
