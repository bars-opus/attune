import 'dart:async';

import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_prefs.dart';
import 'package:attune/features/games/platform/game_push.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_test_support.dart';
import 'support/ink_on_ground.dart';

void main() {
  const theme = GameTheme(primary: GameColors.thisOrThat);

  Future<FakeSoundService> pump(
    WidgetTester tester, {
    List<String> names = const ['Ama', 'Kofi'],
    Widget? summary,
    VoidCallback? onPlayAgain,
    VoidCallback? onBackToGames,
    Map<String, Object> stored = const {},
    bool reduceMotion = false,
    double textScale = 1,
    FakeSoundService? sound,
    GameEndWitness? witness,
  }) async {
    useSurface(tester, phone);
    final fake = sound ?? FakeSoundService();
    await tester.pumpWidget(
      gameHost(
        GameCompleteScreen(
          theme: theme,
          headline: 'This or That',
          word: 'COMPLETE',
          names: names,
          summary: summary,
          onPlayAgain: onPlayAgain,
          onBackToGames: onBackToGames ?? () {},
          witness: witness,
        ),
        prefs: await testPrefs(stored),
        sound: fake,
        reduceMotion: reduceMotion,
        textScale: textScale,
      ),
    );
    await tester.pumpAndSettle();
    return fake;
  }

  group('busy', () {
    Future<List<String>> pumpBusy(
      WidgetTester tester, {
      required bool busy,
    }) async {
      useSurface(tester, phone);
      final taps = <String>[];
      await tester.pumpWidget(
        gameHost(
          GameCompleteScreen(
            theme: theme,
            headline: 'This or That',
            word: 'COMPLETE',
            busy: busy,
            onPlayAgain: () => taps.add('again'),
            onBackToGames: () => taps.add('back'),
          ),
          prefs: await testPrefs(),
          reduceMotion: true,
        ),
      );
      await tester.pumpAndSettle();
      return taps;
    }

    Finder ring() => find.descendant(
      of: find.byType(GamePrimaryButton),
      matching: find.byType(CircularProgressIndicator),
    );

    testWidgets('Play again shows its ring and neither button takes a tap', (
      tester,
    ) async {
      final taps = await pumpBusy(tester, busy: true);

      expect(
        tester.widget<GamePrimaryButton>(find.byType(GamePrimaryButton)).busy,
        isTrue,
      );
      expect(ring(), findsOneWidget);
      expect(
        tester
            .widget<GameSecondaryButton>(find.byType(GameSecondaryButton))
            .onTap,
        isNull,
      );
      await tester.tap(find.text('Play again'));
      await tester.tap(find.text('Back to games'));
      await tester.pump();
      expect(taps, isEmpty);
    });

    testWidgets('not busy, both buttons answer', (tester) async {
      // The control for the test above.
      final taps = await pumpBusy(tester, busy: false);

      expect(ring(), findsNothing);
      await tester.tap(find.text('Play again'));
      await tester.tap(find.text('Back to games'));
      await tester.pump();
      expect(taps, ['again', 'back']);
    });
  });

  testWidgets('spells the word one tile per letter', (tester) async {
    await pump(tester);

    expect(find.text('This or That'), findsOneWidget);
    expect(find.byType(GameTile), findsNWidgets('COMPLETE'.length));
  });

  testWidgets('names the two people who played', (tester) async {
    await pump(tester);

    expect(find.text('Ama & Kofi'), findsOneWidget);
  });

  testWidgets('a name that has not loaded is left out, not shown blank', (
    tester,
  ) async {
    await pump(tester, names: const ['Ama', '  ']);

    expect(find.text('Ama'), findsOneWidget);
    expect(find.textContaining('&'), findsNothing);
  });

  testWidgets('shows what the game has to say about the result', (
    tester,
  ) async {
    await pump(tester, summary: const Text('You matched on 7 of 10.'));

    expect(find.text('You matched on 7 of 10.'), findsOneWidget);
  });

  testWidgets('everything written on the ground can be read there', (
    tester,
  ) async {
    await pump(tester, summary: const Text('You matched on 7 of 10.'));

    final ink = inkOnGround(tester, of: find.byType(GameCompleteScreen));
    expect(
      ink.map((piece) => piece.text),
      containsAll(['This or That', 'Ama & Kofi', 'You matched on 7 of 10.']),
    );
    expect(
      ink.where((piece) => piece.contrast < 4.5).map((piece) => piece.text),
      isEmpty,
    );
  });

  testWidgets('the result sits in the middle of the space above the buttons', (
    tester,
  ) async {
    await pump(tester, onPlayAgain: () {});

    final top = tester.getRect(find.text('This or That')).top;
    final bottom = tester.getRect(find.text('Ama & Kofi')).bottom;
    final buttons = tester.getRect(find.text('Play again')).top;

    final above = top;
    final below = buttons - bottom;
    expect(above, greaterThan(100), reason: 'not pinned to the top');
    // The button's own padding sits between the two, so near, not equal.
    expect((above - below).abs(), lessThan(40));
  });

  testWidgets('both buttons report their own tap', (tester) async {
    final taps = <String>[];
    await pump(
      tester,
      onPlayAgain: () => taps.add('again'),
      onBackToGames: () => taps.add('back'),
    );

    await tester.tap(find.text('Play again'));
    await tester.tap(find.text('Back to games'));

    expect(taps, ['again', 'back']);
  });

  testWidgets('the primary button can be named for what it does', (
    tester,
  ) async {
    useSurface(tester, phone);
    final taps = <String>[];
    await tester.pumpWidget(
      gameHost(
        GameCompleteScreen(
          theme: theme,
          headline: 'Chapter 2: Deeper',
          word: 'COMPLETE',
          primaryLabel: 'Start Chapter 3',
          primaryIcon: Icons.arrow_forward_rounded,
          onPlayAgain: () => taps.add('next'),
          onBackToGames: () {},
        ),
        prefs: await testPrefs(),
        reduceMotion: true,
      ),
    );
    await tester.pumpAndSettle();

    final primary = find.byType(GamePrimaryButton);
    expect(
      find.descendant(of: primary, matching: find.text('Start Chapter 3')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: primary,
        matching: find.byIcon(Icons.arrow_forward_rounded),
      ),
      findsOneWidget,
    );
    expect(find.text('Play again'), findsNothing);
    await tester.tap(find.text('Start Chapter 3'));
    expect(taps, ['next']);

    // The control: left out, it is Play again, with its own icon.
    await pump(tester, onPlayAgain: () {});
    expect(
      find.descendant(of: primary, matching: find.text('Play again')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: primary, matching: find.byIcon(Icons.replay_rounded)),
      findsOneWidget,
    );
    expect(find.text('Start Chapter 3'), findsNothing);
  });

  testWidgets('there is no Play again when the game cannot be replayed', (
    tester,
  ) async {
    // The control is the test above, where the same lookup finds it.
    await pump(tester);

    expect(find.text('Play again'), findsNothing);
    expect(find.text('Back to games'), findsOneWidget);
  });

  testWidgets('the win sound plays once, however often the screen rebuilds', (
    tester,
  ) async {
    final sound = await pump(tester);
    expect(sound.played, [AppSound.gameComplete]);

    // A rebuild with new content is not a second win.
    await pump(
      tester,
      summary: const Text('You matched on 7 of 10.'),
      sound: sound,
    );

    expect(find.text('You matched on 7 of 10.'), findsOneWidget);
    expect(sound.played, [AppSound.gameComplete]);
  });

  group('the witness', () {
    int completions(FakeSoundService sound) =>
        sound.played.where((s) => s == AppSound.gameComplete).length;

    testWidgets('with no witness the completion sounds once when the screen '
        'arrives', (tester) async {
      final sound = await pump(tester);

      expect(completions(sound), 1);
    });

    testWidgets('a witness that saw the game unfinished: one completion '
        'sound', (tester) async {
      final witness =
          GameEndWitness()
            ..note(finished: false)
            ..note(finished: true);

      final sound = await pump(tester, witness: witness);

      expect(completions(sound), 1);
    });

    testWidgets('a witness that only ever saw it finished: silent', (
      tester,
    ) async {
      // An old result, opened later. The control is the test above.
      final witness = GameEndWitness()..note(finished: true);

      final sound = await pump(tester, witness: witness);

      expect(find.text('Back to games'), findsOneWidget);
      expect(sound.played, isEmpty);
    });

    testWidgets('the screen built again with the same witness is silent', (
      tester,
    ) async {
      // After an error and Try again the route draws a new result screen;
      // the ending was already celebrated.
      final witness =
          GameEndWitness()
            ..note(finished: false)
            ..note(finished: true);
      final sound = await pump(tester, witness: witness);
      expect(completions(sound), 1);

      await tester.pumpWidget(const SizedBox());
      await pump(tester, witness: witness, sound: sound);

      expect(find.text('Back to games'), findsOneWidget);
      expect(completions(sound), 1);
    });

    test('a witness celebrates once', () {
      final witness =
          GameEndWitness()
            ..note(finished: false)
            ..note(finished: true);

      expect(witness.takeCelebration(), isTrue);
      expect(witness.takeCelebration(), isFalse);
      witness.note(finished: true);
      expect(witness.takeCelebration(), isFalse);
    });

    test('a witness told finished first never celebrates, whatever it is '
        'told later', () {
      final witness = GameEndWitness()..note(finished: true);
      expect(witness.takeCelebration(), isFalse);

      witness
        ..note(finished: false)
        ..note(finished: true);
      expect(witness.takeCelebration(), isFalse);
    });

    test('a witness that has not seen the end yet does not celebrate', () {
      final fresh = GameEndWitness();
      expect(fresh.takeCelebration(), isFalse);

      final playing = GameEndWitness()..note(finished: false);
      expect(playing.takeCelebration(), isFalse);
      // Taking too early spends nothing: the end still celebrates.
      playing.note(finished: true);
      expect(playing.takeCelebration(), isTrue);
    });
  });

  group('the result seen', () {
    /// What the screen told the server, in order, and the scheduler's phase
    /// at each call.
    late List<String> seen;
    late List<SchedulerPhase> phases;

    setUp(() {
      seen = [];
      phases = [];
    });

    Override recording({Future<void> Function(String)? answer}) =>
        gameResultSeenProvider.overrideWithValue((sessionId) {
          seen.add(sessionId);
          phases.add(SchedulerBinding.instance.schedulerPhase);
          return answer?.call(sessionId) ?? Future<void>.value();
        });

    Widget screen({String? sessionId, GameEndWitness? witness, Key? key}) =>
        GameCompleteScreen(
          key: key,
          theme: theme,
          headline: 'This or That',
          word: 'COMPLETE',
          onBackToGames: () {},
          sessionId: sessionId,
          witness: witness,
        );

    Future<void> pumpSeen(
      WidgetTester tester,
      Widget child, {
      List<Override> overrides = const [],
    }) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameHost(
          child,
          prefs: await testPrefs(),
          reduceMotion: true,
          overrides: overrides,
        ),
      );
      await tester.pump();
    }

    /// The app leaves the foreground, and comes back.
    void lifecycle(WidgetTester tester, AppLifecycleState state) =>
        tester.binding.handleAppLifecycleStateChanged(state);

    testWidgets('reported once, after the first frame, and not on a rebuild', (
      tester,
    ) async {
      await pumpSeen(
        tester,
        screen(sessionId: 's-done'),
        overrides: [recording()],
      );

      expect(seen, ['s-done']);
      expect(phases, [SchedulerPhase.postFrameCallbacks]);

      // A rebuild with new content is not a second report.
      await tester.pumpWidget(
        gameHost(
          screen(sessionId: 's-done'),
          prefs: await testPrefs(),
          reduceMotion: true,
          overrides: [recording()],
        ),
      );
      await tester.pump();
      // And neither is the app coming back to the foreground.
      lifecycle(tester, AppLifecycleState.inactive);
      lifecycle(tester, AppLifecycleState.resumed);
      await tester.pump();

      expect(seen, ['s-done']);
    });

    testWidgets('with no session nothing is reported', (tester) async {
      // The control is the test above, where the same screen reports.
      await pumpSeen(tester, screen(), overrides: [recording()]);
      lifecycle(tester, AppLifecycleState.inactive);
      lifecycle(tester, AppLifecycleState.resumed);
      await tester.pump();

      expect(find.text('Back to games'), findsOneWidget);
      expect(seen, isEmpty);
    });

    testWidgets('a session that arrives later is reported once, when it '
        'does', (tester) async {
      final key = GlobalKey();
      await pumpSeen(tester, screen(key: key), overrides: [recording()]);
      expect(seen, isEmpty);

      await tester.pumpWidget(
        gameHost(
          screen(key: key, sessionId: 's-closed'),
          prefs: await testPrefs(),
          reduceMotion: true,
          overrides: [recording()],
        ),
      );
      await tester.pump();
      expect(seen, ['s-closed']);

      // Drawn again with the same session: nothing more.
      await tester.pumpWidget(
        gameHost(
          screen(key: key, sessionId: 's-closed'),
          prefs: await testPrefs(),
          reduceMotion: true,
          overrides: [recording()],
        ),
      );
      await tester.pump();
      expect(seen, ['s-closed']);
    });

    testWidgets('covered when it arrives, it is reported only once it is in '
        'front', (tester) async {
      final navigator = GlobalKey<NavigatorState>();
      await pumpSeen(
        tester,
        Navigator(
          key: navigator,
          onGenerateInitialRoutes:
              (_, __) => [
                MaterialPageRoute<void>(
                  builder: (_) => screen(sessionId: 's-under'),
                ),
                MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(body: Text('over it')),
                ),
              ],
        ),
        overrides: [recording()],
      );
      await tester.pumpAndSettle();
      expect(find.text('over it'), findsOneWidget);
      // Built, under the page over it: the report waits for it.
      expect(
        find.byType(GameCompleteScreen, skipOffstage: false),
        findsOneWidget,
      );
      expect(seen, isEmpty);

      navigator.currentState!.pop();
      await tester.pumpAndSettle();

      expect(find.text('Back to games'), findsOneWidget);
      expect(seen, ['s-under']);
    });

    testWidgets('with the app in the background, it is reported only when '
        'the app comes back', (tester) async {
      lifecycle(tester, AppLifecycleState.inactive);
      addTearDown(() => lifecycle(tester, AppLifecycleState.resumed));
      await pumpSeen(
        tester,
        screen(sessionId: 's-away'),
        overrides: [recording()],
      );
      expect(find.text('Back to games'), findsOneWidget);
      expect(seen, isEmpty);

      lifecycle(tester, AppLifecycleState.resumed);
      await tester.pump();

      expect(seen, ['s-away']);
    });

    testWidgets('a report that fails leaves the screen standing and is tried '
        'again at the next occasion, never twice at once', (tester) async {
      final first = Completer<void>();
      var calls = 0;
      await pumpSeen(
        tester,
        screen(sessionId: 's-retry'),
        overrides: [
          recording(
            answer: (_) {
              calls++;
              return calls == 1 ? first.future : Future<void>.value();
            },
          ),
        ],
      );
      expect(seen, ['s-retry']);

      // Still out: another occasion asks nothing more.
      lifecycle(tester, AppLifecycleState.inactive);
      lifecycle(tester, AppLifecycleState.resumed);
      await tester.pump();
      expect(seen, ['s-retry']);

      first.completeError(StateError('offline'));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Back to games'), findsOneWidget);
      // Never on a timer.
      await tester.pump(const Duration(minutes: 1));
      expect(seen, ['s-retry']);

      // The next occasion: asked again, and it goes through.
      lifecycle(tester, AppLifecycleState.inactive);
      lifecycle(tester, AppLifecycleState.resumed);
      await tester.pump();
      expect(seen, ['s-retry', 's-retry']);

      // Told: no occasion asks again.
      lifecycle(tester, AppLifecycleState.inactive);
      lifecycle(tester, AppLifecycleState.resumed);
      await tester.pump();
      expect(seen, ['s-retry', 's-retry']);
    });

    testWidgets('a report that throws at once leaves the screen standing', (
      tester,
    ) async {
      var calls = 0;
      await pumpSeen(
        tester,
        screen(sessionId: 's-throws'),
        overrides: [
          gameResultSeenProvider.overrideWithValue((_) {
            calls++;
            throw StateError('no client');
          }),
        ],
      );

      expect(calls, 1);
      expect(tester.takeException(), isNull);
      expect(find.text('Back to games'), findsOneWidget);
    });

    testWidgets('with no client at all the screen stands, and plays its '
        'sound', (tester) async {
      // The default: the read of the client throws, as in a test with no
      // Supabase.
      useSurface(tester, phone);
      final sound = FakeSoundService();
      await tester.pumpWidget(
        gameHost(
          screen(sessionId: 's-no-client'),
          prefs: await testPrefs(),
          sound: sound,
          reduceMotion: true,
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Back to games'), findsOneWidget);
      expect(sound.played, [AppSound.gameComplete]);
    });

    testWidgets('a silent result is still reported', (tester) async {
      // An old result opened later from the hub: no sound, and its push is
      // still cancelled when it is seen inside the minute.
      final witness = GameEndWitness()..note(finished: true);
      final sound = FakeSoundService();
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameHost(
          screen(sessionId: 's-silent', witness: witness),
          prefs: await testPrefs(),
          sound: sound,
          reduceMotion: true,
          overrides: [recording()],
        ),
      );
      await tester.pump();

      expect(sound.played, isEmpty);
      expect(seen, ['s-silent']);
    });
  });

  testWidgets('with sound switched off the screen arrives silently', (
    tester,
  ) async {
    final sound = await pump(
      tester,
      stored: {GamePrefsNotifier.soundKey: false},
    );

    expect(sound.played, isEmpty);
  });

  testWidgets('reduce motion shows the finished screen on the first frame', (
    tester,
  ) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        GameCompleteScreen(
          theme: theme,
          headline: 'This or That',
          word: 'COMPLETE',
          onBackToGames: () {},
        ),
        prefs: await testPrefs(),
        reduceMotion: true,
      ),
    );
    await tester.pump();

    expect(find.byType(GameTile), findsNWidgets('COMPLETE'.length));
    expect(
      tester.binding.transientCallbackCount,
      0,
      reason: 'nothing is still animating',
    );
  });

  testWidgets('the largest text size scrolls instead of overflowing', (
    tester,
  ) async {
    await pump(
      tester,
      summary: const Text(
        'You matched on 7 of 10, and disagreed most about mornings, '
        'holidays and what counts as being on time.',
      ),
      onPlayAgain: () {},
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Back to games'), findsOneWidget);
  });
}
