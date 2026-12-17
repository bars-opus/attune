import 'package:attune/app/routing/app_router.dart';
import 'package:attune/core/widgets/animated_rolling_counter.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_invite_screen.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/this_or_that/data/models/this_or_that_session.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/session_history_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/this_or_that_custom_create_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/this_or_that_custom_list_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/this_or_that_session_router_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/review_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/waiting_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_game_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_alone_host.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/ink_on_ground.dart';
import 'support/shell_screens.dart';
import 'support/this_or_that_fakes.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// This or That's screens, in the games shell.
///
/// Every host here is a LIGHT app: the games are dark whatever the app is
/// doing, and a light app is where a screen that forgot that shows it.
void main() {
  // Real glyph widths: the test font's square glyphs overflow a popup menu
  // row ('Hide from my view') that fits with the real font.
  setUpAll(loadGameTestFonts);

  group('the invite stands on the shared invite screen (owner 2026-12-12)', () {
    ShellScreen invite({required String initiatorId, String tone = 'playful'}) {
      final base = thisOrThatShellScreens()['invitation']!;
      return (
        build: base.build,
        overrides:
            () => [
              ...base.overrides(),
              sessionProvider.overrideWith(
                (_, __) async => thisOrThatSession(
                  initiatorId: initiatorId,
                  tone: tone,
                  status: 'invited',
                  currentRound: 1,
                ),
              ),
            ],
        then: null,
      );
    }

    testWidgets('the partner\'s: the art, the game, its mood and length', (
      tester,
    ) async {
      await pumpShellScreen(tester, invite(initiatorId: 'user-b'));
      expect(find.byType(GameInviteScreen), findsOneWidget);
      expect(find.byType(GameArtwork), findsOneWidget);
      expect(find.text('Waiting for you'), findsOneWidget);
      expect(find.text('Ama picked a game for you'), findsOneWidget);
      expect(find.text('Playful mood'), findsOneWidget);
      expect(find.text('About 5 minutes'), findsOneWidget);
      expect(find.widgetWithText(GamePrimaryButton, "Let's play"), findsOneWidget);
      expect(
        find.widgetWithText(GameSecondaryButton, 'Maybe later'),
        findsOneWidget,
      );
    });

    testWidgets('an intimate one carries its note', (tester) async {
      await pumpShellScreen(
        tester,
        invite(initiatorId: 'user-b', tone: 'intimate'),
      );
      expect(find.byKey(const ValueKey('game-invite-note')), findsOneWidget);
      expect(find.text('I am in'), findsOneWidget);
      expect(find.text('Play at Spicy instead'), findsOneWidget);
    });

    testWidgets('the sender\'s: sent, and Cancel invitation', (tester) async {
      await pumpShellScreen(tester, invite(initiatorId: 'user-a'));
      expect(find.byType(GameInviteScreen), findsOneWidget);
      expect(find.text('Invitation sent'), findsOneWidget);
      expect(find.text('Ama has the next move'), findsOneWidget);
      expect(
        find.widgetWithText(GameSecondaryButton, 'Cancel invitation'),
        findsOneWidget,
      );
    });
  });

  /// [child] in the shell's host, with the screen's own providers on top.
  Future<Widget> host(
    Widget child, {
    List<Override> overrides = const [],
  }) async {
    return gameHost(
      child,
      prefs: await testPrefs(),
      reduceMotion: true,
      overrides: overrides,
    );
  }

  /// [screen] pushed over a host page, so leaving it has somewhere to go.
  Widget pushedOverHost(Widget screen) => Builder(
    builder:
        (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed:
                  () => Navigator.of(
                    context,
                  ).push(MaterialPageRoute<void>(builder: (_) => screen)),
              child: const Text('host'),
            ),
          ),
        ),
  );

  WaitingScreen waiting() => const WaitingScreen(
    sessionId: 'session-1',
    totalRounds: 10,
    partnerName: 'Ama',
  );

  List<Override> waitingOverrides() => [
    thisOrThatRepositoryProvider.overrideWithValue(MockThisOrThatRepository()),
    currentUserIdProvider.overrideWithValue('user-a'),
  ];

  /// The colour a dialog or sheet is actually drawn in: its own Material.
  Color surfaceOf(WidgetTester tester, Finder of) {
    final materials = find.descendant(of: of, matching: find.byType(Material));
    expect(materials, findsWidgets);
    return tester.widget<Material>(materials.first).color!;
  }

  Color inkOf(WidgetTester tester, String text) =>
      tester
          .widget<RichText>(
            find.descendant(
              of: find.text(text),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!
          .color!;

  testWidgets('the palette is the same in a light app and a dark one', (
    tester,
  ) async {
    useSurface(tester, phone);
    final seen = <Brightness, ThisOrThatPalette>{};
    for (final theme in [ThemeData.light(), ThemeData.dark()]) {
      await tester.pumpWidget(
        MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
          theme: theme,
          home: Builder(
            builder: (context) {
              seen[theme.brightness] = ThisOrThatPalette.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
    }

    expect(seen.keys, [Brightness.light, Brightness.dark]);
    for (final palette in seen.values) {
      expect(palette.canvas, GameTheme.ground);
      expect(palette.panel, GameTheme.raised);
      expect(palette.ink, GameTheme.onGround);
      expect(palette.mutedInk, GameTheme.mutedOnGround);
      expect(palette.line, GameTheme.hairline);
      expect(palette.thisColor, const Color(0xFFFF8A76));
      expect(palette.thatColor, const Color(0xFF8DA7FF));
      expect(palette.thisSurface, const Color(0xFF3A2424));
      expect(palette.thatSurface, const Color(0xFF202B46));
    }
  });

  testWidgets('with a round, the header is the game\'s name and the round '
      'rolls under the gear, as in Truth or Dare (owner 2026-12-13)', (
    tester,
  ) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      await host(
        const ThisOrThatGameScaffold(
          roundNumber: 3,
          totalRounds: 10,
          child: SizedBox(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('This or That'), findsOneWidget);
    expect(find.textContaining(' of 10'), findsNothing);
    // No progress bar under the header.
    expect(find.byType(LinearProgressIndicator), findsNothing);

    final count = find.byKey(const Key('tot-round-count'));
    expect(count, findsOneWidget);
    expect(find.bySemanticsLabel('Round 3 of 10'), findsOneWidget);
    final rolling = tester.widget<AnimatedRollingCounter>(
      find.descendant(of: count, matching: find.byType(AnimatedRollingCounter)),
    );
    expect(rolling.count, 3);
    // Just the numbers (owner 2026-12-14); read out in full.
    expect(rolling.prefix, '');
    expect(find.textContaining('Round'), findsNothing);
    expect(rolling.suffix, '/10');

    final gear = tester.getRect(find.byIcon(Icons.settings_rounded));
    final where = tester.getRect(count);
    expect(where.top, greaterThan(gear.bottom));
    expect(where.top - gear.bottom, lessThan(40));
    // Centred across the screen (owner 2026-12-14).
    expect(where.center.dx, closeTo(phone.width / 2, 1));
  });

  testWidgets('without a round, the header is the screen\'s title alone', (
    tester,
  ) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      await host(
        const ThisOrThatGameScaffold(title: 'Past games', child: SizedBox()),
      ),
    );

    expect(find.text('Past games'), findsOneWidget);
    // Control: the default title is what a round would show over it.
    expect(find.text('This or That'), findsNothing);
    expect(find.textContaining('Round'), findsNothing);
  });

  testWidgets('the gear opens settings with sound and vibration, and no '
      'Leave game', (tester) async {
    // The control for 'Leave game' findsNothing is phase 1's settings test
    // ('Support offers only what the caller can act on'), where passing
    // onLeaveGame shows it.
    useSurface(tester, phone);
    await tester.pumpWidget(
      await host(const ThisOrThatGameScaffold(child: SizedBox())),
    );

    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Sound effects'), findsOneWidget);
    expect(find.text('Vibration'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Support'));
    await tester.pumpAndSettle();
    expect(find.text('How to play'), findsOneWidget);
    expect(find.text('Leave game'), findsNothing);

    // Without an onHowToPlay of its own, the game's rules open.
    await tester.tap(find.text('How to play'));
    await tester.pumpAndSettle();
    expect(find.textContaining('There are no wrong answers.'), findsOneWidget);
  });

  testWidgets('a screen\'s own How to play replaces the rules sheet', (
    tester,
  ) async {
    useSurface(tester, phone);
    var asked = 0;
    await tester.pumpWidget(
      await host(
        ThisOrThatGameScaffold(
          onHowToPlay: () => asked++,
          child: const SizedBox(),
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Support'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('How to play'));
    await tester.pumpAndSettle();

    expect(asked, 1);
    expect(find.textContaining('There are no wrong answers.'), findsNothing);
  });

  testWidgets('How to play from a settings sheet that outlived its screen '
      'opens the rules', (tester) async {
    useSurface(tester, phone);
    final shown = ValueNotifier(true);
    var own = 0;
    await tester.pumpWidget(
      await host(
        ValueListenableBuilder<bool>(
          valueListenable: shown,
          builder:
              (_, isShown, __) =>
                  isShown
                      ? ThisOrThatGameScaffold(
                        key: const ValueKey('the screen'),
                        onHowToPlay: () => own++,
                        child: const Text('the screen'),
                      )
                      : const ThisOrThatGameScaffold(
                        key: ValueKey('the next screen'),
                        child: Text('the next screen'),
                      ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Support'));
    await tester.pumpAndSettle();
    // The screen under the sheet is replaced by the next one.
    shown.value = false;
    await tester.pumpAndSettle();
    expect(find.text('the screen'), findsNothing);
    expect(find.text('the next screen'), findsOneWidget);
    expect(find.byType(BottomSheet), findsOneWidget);

    await tester.tap(find.text('How to play'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Not the gone screen's handler: the rules sheet, over the settings.
    expect(own, 0);
    expect(find.textContaining('There are no wrong answers.'), findsOneWidget);
    expect(find.byType(BottomSheet), findsNWidgets(2));
  });

  testWidgets('the primary action shows progress while loading and takes no '
      'taps', (tester) async {
    useSurface(tester, phone);
    var taps = 0;
    Future<void> pump({required bool loading}) async {
      await tester.pumpWidget(
        await host(
          Scaffold(
            body: Center(
              child: ThisOrThatPrimaryAction(
                label: 'Add to my deck',
                loading: loading,
                onPressed: () => taps++,
              ),
            ),
          ),
        ),
      );
    }

    // The control: not loading, a tap counts and there is no ring.
    await pump(loading: false);
    expect(find.byType(GamePrimaryButton), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.tap(find.text('Add to my deck'));
    expect(taps, 1);

    await pump(loading: true);
    expect(
      tester.widget<GamePrimaryButton>(find.byType(GamePrimaryButton)).busy,
      isTrue,
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.text('Add to my deck'));
    expect(taps, 1);
  });

  testWidgets('everything written on the ground can be read, in a light app '
      'too', (tester) async {
    await pumpShellScreen(tester, thisOrThatShellScreens()['deck_list']!);

    final ink = inkOnGround(
      tester,
      of: find.byType(ThisOrThatCustomListScreen),
    );
    final texts = ink.map((piece) => piece.text).toList();
    expect(texts, contains('Our question decks'));
    expect(texts, contains(deckQuestion.questionText));
    expect(texts, contains('Played 3 times'));

    // The chosen tab's label is drawn on the tab's white pill, not on the
    // ground, and is judged against the pill instead.
    final palette = ThisOrThatPalette.of(
      tester.element(find.byType(ThisOrThatCustomListScreen)),
    );
    expect(texts, contains('Mine'));
    expect(contrast(inkOf(tester, 'Mine'), palette.ink), greaterThan(4.5));
    expect(
      ink
          .where((piece) => piece.text != 'Mine' && piece.contrast < 4.5)
          .map(
            (piece) => '${piece.text} (${piece.contrast.toStringAsFixed(2)})',
          ),
      isEmpty,
    );
  });

  testWidgets('leaving the waiting screen still asks first', (tester) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      await host(pushedOverHost(waiting()), overrides: waitingOverrides()),
    );
    await tester.tap(find.text('host'));
    await tester.pumpAndSettle();
    expect(find.text('host'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Leave for now?'), findsOneWidget);

    await tester.tap(find.text('Keep waiting'));
    await tester.pumpAndSettle();
    expect(find.text('Leave for now?'), findsNothing);
    expect(find.byType(WaitingScreen), findsOneWidget);
    expect(find.text('host'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave game'));
    await tester.pumpAndSettle();
    expect(find.byType(WaitingScreen), findsNothing);
    expect(find.text('host'), findsOneWidget);
  });

  group('the wait\'s hand-off after 20 seconds', () {
    Future<void> openTheWait(WidgetTester tester) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        await host(pushedOverHost(waiting()), overrides: waitingOverrides()),
      );
      await tester.tap(find.text('host'));
      await tester.pumpAndSettle();
      expect(find.byType(WaitingScreen), findsOneWidget);
    }

    testWidgets('with nothing open over it, the wait is left', (tester) async {
      await openTheWait(tester);
      await tester.pump(const Duration(seconds: 21));
      await tester.pumpAndSettle();
      expect(find.byType(WaitingScreen), findsNothing);
      expect(find.text('host'), findsOneWidget);
    });

    testWidgets('with the settings sheet open, the sheet stays open and the '
        'game stays', (tester) async {
      await openTheWait(tester);
      await tester.tap(find.bySemanticsLabel(GameStrings.settings));
      await tester.pumpAndSettle();
      final sheet = find.byType(BottomSheet);
      expect(sheet, findsOneWidget);

      await tester.pump(const Duration(seconds: 21));
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);
      expect(find.byType(WaitingScreen), findsOneWidget);
      expect(find.text('host'), findsNothing);

      // Not tried again once the sheet is closed: the player leaves.
      Navigator.of(tester.element(sheet)).pop();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(find.byType(WaitingScreen), findsOneWidget);
    });

    testWidgets('with "Leave for now?" open, the question stays', (
      tester,
    ) async {
      await openTheWait(tester);
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Leave for now?'), findsOneWidget);

      await tester.pump(const Duration(seconds: 21));
      await tester.pumpAndSettle();
      expect(find.text('Leave for now?'), findsOneWidget);
      expect(find.byType(WaitingScreen), findsOneWidget);

      // The question still answers: Keep waiting keeps the wait.
      await tester.tap(find.text('Keep waiting'));
      await tester.pumpAndSettle();
      expect(find.byType(WaitingScreen), findsOneWidget);
    });
  });

  testWidgets('"Leave for now?" is dark in a light app', (tester) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      await host(waiting(), overrides: waitingOverrides()),
    );
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();

    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    expect(Theme.of(tester.element(dialog)).brightness, Brightness.dark);
    final surface = surfaceOf(tester, dialog);
    expect(surface.computeLuminance(), lessThan(0.05));
    expect(
      contrast(inkOf(tester, 'Leave for now?'), surface),
      greaterThan(4.5),
    );
  });

  testWidgets('the emoji sheet is dark in a light app', (tester) async {
    useSurface(tester, phone);
    await tester.pumpWidget(await host(const ThisOrThatCustomCreateScreen()));
    await tester.pump();

    final pickers = find.byTooltip('Choose an emoji');
    expect(pickers, findsWidgets);
    await tester.tap(pickers.first);
    await tester.pumpAndSettle();

    final sheet = find.byType(BottomSheet);
    expect(sheet, findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('Give this choice a face'))).brightness,
      Brightness.dark,
    );
    final surface = surfaceOf(tester, sheet);
    expect(surface.computeLuminance(), lessThan(0.05));
    expect(
      contrast(inkOf(tester, 'Give this choice a face'), surface),
      greaterThan(4.5),
    );
  });

  testWidgets('"Hide this game?" is dark in a light app', (tester) async {
    useSurface(tester, phone);
    final session = ThisOrThatSession(
      id: 'done-1',
      relationshipId: 'rel-1',
      initiatorId: 'user-a',
      tone: 'playful',
      status: 'completed',
      totalRounds: 10,
      currentRound: 10,
      matchCount: 7,
      totalRoundsCompleted: 10,
      createdAt: DateTime(2026, 11, 2),
    );
    await tester.pumpWidget(
      await host(
        const SessionHistoryScreen(),
        overrides: [
          completedSessionsProvider.overrideWith((_) async => [session]),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Game options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hide from my view'));
    await tester.pumpAndSettle();

    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    expect(Theme.of(tester.element(dialog)).brightness, Brightness.dark);
    final surface = surfaceOf(tester, dialog);
    expect(surface.computeLuminance(), lessThan(0.05));
    expect(
      contrast(inkOf(tester, 'Hide this game?'), surface),
      greaterThan(4.5),
    );
  });

  testWidgets('the review\'s lock-in error can be read, in a light app', (
    tester,
  ) async {
    final screen = thisOrThatShellScreens()['review']!;
    await pumpShellScreen(tester, (
      build:
          () => ThisOrThatReviewScreen(
            rounds: const [],
            picks: const {},
            onEdit: (_) {},
            onLockIn: () async => throw Exception('offline'),
            totalRounds: 10,
          ),
      overrides: screen.overrides,
      then: null,
    ), reduceMotion: false);

    await tester.tap(find.text('Lock in my answers'));
    await tester.pumpAndSettle();

    const error =
        'Some answers have not reached us yet. Check your connection and '
        'try again.';
    expect(find.text(error), findsOneWidget);
    expect(contrast(inkOf(tester, error), GameTheme.ground), greaterThan(4.5));
  });

  testWidgets('the invitation\'s error can be read, in a light app', (
    tester,
  ) async {
    final repository = MockThisOrThatRepository();
    when(
      () => repository.acceptSession(
        sessionId: any(named: 'sessionId'),
        userId: any(named: 'userId'),
        intimateConsent: any(named: 'intimateConsent'),
        fallbackTone: any(named: 'fallbackTone'),
      ),
    ).thenThrow(Exception('offline'));
    final screen = thisOrThatShellScreens()['invitation']!;
    await pumpShellScreen(tester, (
      build: screen.build,
      overrides:
          () => [
            ...screen.overrides(),
            thisOrThatRepositoryProvider.overrideWithValue(repository),
          ],
      then: null,
    ));

    await tester.tap(find.text("Let's play"));
    await tester.pumpAndSettle();

    const error =
        'That did not go through. Check your connection and try again.';
    expect(find.text(error), findsOneWidget);
    expect(contrast(inkOf(tester, error), GameTheme.ground), greaterThan(4.5));
  });

  // The question screen's pictures carry what the device remembers (the
  // tutorial seen or not) and the phone they are taken on.
  final screens = {
    for (final MapEntry(key: name, value: screen)
        in thisOrThatShellScreens().entries)
      name: (screen: screen, stored: const <String, Object>{}, size: phone),
    ...thisOrThatQuestionScreens(),
    ...thisOrThatSmallScreens(),
  };
  test('the screens below have something to check', () {
    expect(screens, isNotEmpty);
    expect(
      screens.keys,
      containsAll(['question', 'question_this', 'reveal_small']),
    );
  });
  for (final (themeName, theme, name, shot) in [
    for (final themed in fitThemes.entries)
      for (final screen in screens.entries)
        (themed.key, themed.value, screen.key, screen.value),
  ]) {
    testWidgets('$name: every word in the body can be read where it sits, '
        'on the orange or the ground${fitThemeSuffix(themeName, theme)}', (
      tester,
    ) async {
      await pumpShellScreen(
        tester,
        shot.screen,
        stored: shot.stored,
        size: shot.size,
        theme: theme,
      );

      final ink = inkOnBackdrop(tester);
      expect(ink, isNotEmpty);
      // The control: the first words under the header sit high enough to
      // be on the orange, where the ground's contrast would not hold.
      final height = shot.size.height;
      expect(
        backdropAt(0, height).computeLuminance(),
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
    });
  }

  testWidgets('opened with nothing behind it, the header\'s back opens home '
      'and Back to games opens the hub', (tester) async {
    // A game that is gone: the router's own screen, with the header and
    // Back to games.
    Future<GoRouter> openAlone() async {
      useSurface(tester, phone);
      final router = await pumpGameAlone(
        tester,
        // The app's route for the session router; the only route it has.
        game: GoRoute(
          path: RouteNames.thisOrThatSessionRouter,
          name: 'thisOrThatSessionRouter',
          builder:
              (context, state) =>
                  const ThisOrThatSessionRouterScreen(sessionId: 'session-1'),
        ),
        location: RouteNames.thisOrThatSessionRouter,
        prefs: await testPrefs(),
        overrides: [
          ...waitingOverrides(),
          sessionProvider.overrideWith((_, __) async => null),
          gameSessionLiveProvider.overrideWith(
            (_, __) => const Stream<void>.empty(),
          ),
        ],
      );
      await tester.pumpAndSettle();
      expect(find.text('This game has ended'), findsOneWidget);
      expect(routerPages(router), 1);
      return router;
    }

    await openAlone();
    await tester.tap(find.bySemanticsLabel(GameStrings.back));
    await tester.pumpAndSettle();
    expect(find.byType(ThisOrThatSessionRouterScreen), findsNothing);
    expect(find.text(aloneHome), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    final router = await openAlone();
    await tester.tap(find.text(GameStrings.backToGames));
    await tester.pumpAndSettle();
    expect(find.byType(ThisOrThatSessionRouterScreen), findsNothing);
    expect(find.text(aloneHub), findsOneWidget);
    expect(routerPages(router), 1);
  });
}
