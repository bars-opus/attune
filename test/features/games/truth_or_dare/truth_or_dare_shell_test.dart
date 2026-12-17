import 'dart:async';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/truth_or_dare/domain/truth_or_dare_tones.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/custom_truth_or_dare_create_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/custom_truth_or_dare_list_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_history_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_session_router_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:attune/core/widgets/animated_rolling_counter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_test_support.dart';
import '../support/en.dart';
import 'support/shell_screens.dart';
import 'support/truth_or_dare_fakes.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Truth or Dare's screens, in the games shell.
///
/// Every host here is a LIGHT app: the games are dark whatever the app is
/// doing, and a light app is where a screen that forgot that shows it.
void main() {
  setUpAll(loadGameTestFonts);

  const plainError = 'Something went wrong. Go back and try again.';
  const tones = ['connecting', 'romantic', 'playful', 'spicy', 'intimate'];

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

  testWidgets('the palette is the same in a light app and a dark one', (
    tester,
  ) async {
    useSurface(tester, phone);
    final seen = <Brightness, List<TruthOrDarePalette>>{};
    for (final theme in [ThemeData.light(), ThemeData.dark()]) {
      await tester.pumpWidget(
        MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
          theme: theme,
          home: Builder(
            builder: (context) {
              seen[theme.brightness] = [
                for (final tone in tones)
                  TruthOrDarePalette.of(context, tone: tone),
              ];
              return const SizedBox();
            },
          ),
        ),
      );
    }

    expect(seen.keys, [Brightness.light, Brightness.dark]);
    final light = seen[Brightness.light]!;
    final dark = seen[Brightness.dark]!;
    expect(light, hasLength(tones.length));
    for (var i = 0; i < tones.length; i++) {
      for (final palette in [light[i], dark[i]]) {
        expect(palette.canvas, GameTheme.ground);
        expect(palette.panel, GameTheme.raised);
        expect(palette.ink, GameTheme.onGround);
        expect(palette.mutedInk, GameTheme.mutedOnGround);
        expect(palette.line, GameTheme.hairline);
        // Today's dark variant.
        expect(palette.truth, const Color(0xFF6FD3E8));
        expect(palette.dare, const Color(0xFFFF9E6B));
        // Dark fills the ink can be read on.
        expect(contrast(palette.ink, palette.truthSurface), greaterThan(4.5));
        expect(contrast(palette.ink, palette.dareSurface), greaterThan(4.5));
      }
      expect(light[i].toneAccent, dark[i].toneAccent, reason: tones[i]);
      expect(light[i].truthSurface, dark[i].truthSurface);
      expect(light[i].dareSurface, dark[i].dareSurface);
    }
    // The dark variant's accents.
    expect(light.map((palette) => palette.toneAccent).toList(), const [
      Color(0xFF7FB2FF),
      Color(0xFFFF9BB5),
      Color(0xFF7BD88F),
      Color(0xFFFF7A5C),
      Color(0xFF9E7BFF),
    ]);
  });

  testWidgets('with a round, the round is counted under the settings '
      'button, with no progress bar (owner 2026-12-13)', (tester) async {
    useSurface(tester, phone);
    Future<void> pumpRound(int round) async {
      await tester.pumpWidget(
        await host(
          TruthOrDareScaffold(
            roundNumber: round,
            totalRounds: 10,
            child: const SizedBox(),
          ),
        ),
      );
    }

    await pumpRound(3);
    await tester.pumpAndSettle();

    // The header is the game's name alone.
    expect(find.text('Truth or Dare'), findsOneWidget);
    expect(find.textContaining(' of 10'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    // "Round 3/10", read out whole, on the app's rolling counter.
    final count = find.byKey(const Key('tod-round-count'));
    expect(count, findsOneWidget);
    expect(find.bySemanticsLabel('Round 3 of 10'), findsOneWidget);
    final counter = find.descendant(
      of: count,
      matching: find.byType(AnimatedRollingCounter),
    );
    final rolling = tester.widget<AnimatedRollingCounter>(counter);
    expect(rolling.count, 3);
    // The words are the counter's own, so they share the digit's line.
    // Just the numbers (owner 2026-12-14); read out in full.
    expect(rolling.prefix, '');
    expect(rolling.suffix, '/10');

    // Just under the header, centred (owner 2026-12-14, as This or That).
    final gear = tester.getRect(find.byIcon(Icons.settings_rounded));
    final where = tester.getRect(count);
    expect(where.top, greaterThan(gear.bottom));
    expect(where.top - gear.bottom, lessThan(40));
    expect(where.center.dx, closeTo(phone.width / 2, 1));

    // The next round rolls to its number.
    await pumpRound(4);
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedRollingCounter>(counter).count, 4);
    expect(find.bySemanticsLabel('Round 4 of 10'), findsOneWidget);
  });

  testWidgets('a screen opened on the next round rolls from the round '
      'before', (tester) async {
    useSurface(tester, phone);
    Widget round(int number) => TruthOrDareScaffold(
      key: ValueKey(number),
      roundNumber: number,
      totalRounds: 10,
      child: const SizedBox(),
    );
    // Moving: under Reduce Motion the counter is simply the round.
    final prefs = await testPrefs();
    await tester.pumpWidget(gameHost(round(6), prefs: prefs));
    await tester.pumpAndSettle();
    // The result's screen gives way to the next turn's: a new scaffold.
    await tester.pumpWidget(gameHost(round(7), prefs: prefs));
    final counter = find.byType(AnimatedRollingCounter);
    // Opened on the round before, then handed this one: its digit rolls.
    expect(tester.widget<AnimatedRollingCounter>(counter).count, 6);
    await tester.pump();
    expect(tester.widget<AnimatedRollingCounter>(counter).count, 7);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedRollingCounter>(counter).count, 7);

    // The same round on a new screen has nothing to roll.
    await tester.pumpWidget(gameHost(round(7), prefs: prefs));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('without a round, the header is the screen\'s title alone', (
    tester,
  ) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      await host(
        const TruthOrDareScaffold(title: 'Past games', child: SizedBox()),
      ),
    );

    expect(find.text('Past games'), findsOneWidget);
    // Control: the default title is what a round would show over it.
    expect(find.text('Truth or Dare'), findsNothing);
    expect(find.textContaining('Round'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('the gear opens settings with sound and vibration, and no '
      'Leave game', (tester) async {
    // The control for 'Leave game' findsNothing is phase 1's settings test
    // ('Support offers only what the caller can act on'), where passing
    // onLeaveGame shows it.
    useSurface(tester, phone);
    await tester.pumpWidget(
      await host(const TruthOrDareScaffold(child: SizedBox())),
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
    expect(
      find.textContaining('Ten rounds. There is no score.'),
      findsOneWidget,
    );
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
                      ? TruthOrDareScaffold(
                        key: const ValueKey('the screen'),
                        onHowToPlay: () => own++,
                        child: const Text('the screen'),
                      )
                      : const TruthOrDareScaffold(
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
    expect(find.textContaining('Ten rounds. There is no score.'), findsOneWidget);
    expect(find.byType(BottomSheet), findsNWidgets(2));
  });

  testWidgets('the Leave row is kept, and says Leave game', (tester) async {
    // Truth or Dare's own scope (TruthOrDareLeaveGame) offers the leave;
    // its row keeps the platform's words. (The control for the row's
    // absence: the gear with no scope above, in the test above that.)
    useSurface(tester, phone);
    var left = 0;
    await tester.pumpWidget(
      await host(
        TruthOrDareLeaveGame(
          onLeave: () => left++,
          child: const TruthOrDareScaffold(child: SizedBox()),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Support'));
    await tester.pumpAndSettle();
    expect(find.text('Leave game'), findsOneWidget);
    await tester.tap(find.text('Leave game'));
    expect(left, 1);
  });

  testWidgets('the primary action shows progress while busy and takes no '
      'taps', (tester) async {
    useSurface(tester, phone);
    var taps = 0;
    Future<void> pump({required bool busy}) async {
      await tester.pumpWidget(
        await host(
          Scaffold(
            body: Center(
              child: TruthOrDarePrimaryAction(
                label: 'Flip the card',
                busy: busy,
                onPressed: () => taps++,
              ),
            ),
          ),
        ),
      );
    }

    // The control: not busy, a tap counts and there is no ring.
    await pump(busy: false);
    expect(find.byType(GamePrimaryButton), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.tap(find.text('Flip the card'));
    expect(taps, 1);

    await pump(busy: true);
    expect(
      tester.widget<GamePrimaryButton>(find.byType(GamePrimaryButton)).busy,
      isTrue,
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.text('Flip the card'));
    expect(taps, 1);
  });

  final screens = truthOrDareShellScreens();
  final lightApps = <String, ThemeData>{
    'ThemeData.light()': ThemeData.light(),
    'app light theme': AppTheme.lightTheme,
  };
  test('the screens below have something to check', () {
    expect(screens, isNotEmpty);
    expect(
      screens.keys,
      containsAll([
        'invite_sent',
        'invitation',
        'invitation_intimate',
        'expired',
        'partner_up',
        'past_games',
        'prompt_list',
        'prompt_form',
      ]),
    );
  });
  test('the history and the prompts hold a game and a prompt in every '
      'tone', () {
    expect(truthOrDareTones, isNotEmpty);
    final tones = {for (final tone in truthOrDareTones) tone.id};
    expect({for (final row in historyInEveryTone()) row['tone']}, tones);
    expect({for (final prompt in promptsInEveryTone()) prompt.tone}, tones);
  });
  for (final (themeName, theme, name, screen) in [
    for (final themed in lightApps.entries)
      for (final screen in screens.entries)
        (themed.key, themed.value, screen.key, screen.value),
  ]) {
    testWidgets('$name: everything written on the ground can be read, in a '
        'light app too (under $themeName)', (tester) async {
      await pumpTruthOrDareScreen(tester, screen, theme: theme);

      final all = truthOrDareInkWhereItSits(tester);
      expect(all, isNotEmpty);
      // A list taller than the phone is judged again at its end, where
      // the rows the first look did not build are.
      if (name == 'past_games' || name == 'prompt_list') {
        await tester.drag(find.byType(ListView), const Offset(0, -2000));
        await tester.pumpAndSettle();
        all.addAll(truthOrDareInkWhereItSits(tester));
      }
      // The chosen tab's label is drawn on the tab bar's white pill, which
      // the tab bar paints itself, out of the helper's sight: it is judged
      // against the pill instead.
      final ink = [
        for (final piece in all)
          if (piece.text != 'Mine') piece,
      ];
      if (name == 'prompt_list') {
        expect(all.map((piece) => piece.text), contains('Mine'));
        final mine =
            tester
                .widget<RichText>(
                  find.descendant(
                    of: find.text('Mine'),
                    matching: find.byType(RichText),
                  ),
                )
                .text
                .style!
                .color!;
        expect(contrast(mine, GameTheme.onGround), greaterThan(4.5));
      }
      // Every tone's chip is among the words judged: each tone's colour is
      // a different contrast, and the faintest must be seen to be caught.
      if (name == 'past_games' || name == 'prompt_list') {
        for (final tone in truthOrDareTones) {
          expect(
            all.where((piece) => piece.text.endsWith(tone.label(en))),
            isNotEmpty,
            reason: '${tone.label(en)} chip',
          );
        }
      }
      // The control: the top of the body is on the red, where the
      // ground's contrast would not hold.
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
      // Nothing in the body hides behind the pinned buttons or the edge.
      expect(tester.takeException(), isNull);
    });
  }

  group('a failed load says so in plain words', () {
    Future<void> expectPlain(WidgetTester tester) async {
      expect(find.textContaining('Exception'), findsNothing);
      expect(find.textContaining('offline'), findsNothing);
      // The control: the plain sentence is what is shown instead.
      expect(find.text(plainError), findsOneWidget);
    }

    testWidgets('the game', (tester) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        await host(
          const TruthOrDareSessionRouterScreen(sessionId: 's1'),
          overrides: routerOverrides(null, sessionError: Exception('offline')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Exception'), findsNothing);
      expect(find.textContaining('offline'), findsNothing);
      // The control: the game's own plain sentence is what is shown
      // instead, with a way to read it again.
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(
        find.widgetWithText(GamePrimaryButton, 'Try again'),
        findsOneWidget,
      );
    });

    testWidgets('past games', (tester) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        await host(
          const TruthOrDareHistoryScreen(),
          overrides: [
            currentUserIdProvider.overrideWithValue('user-a'),
            truthOrDareSessionHistoryProvider.overrideWith(
              (_) async => throw Exception('offline'),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await expectPlain(tester);
    });

    testWidgets('the prompt list', (tester) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        await host(
          const CustomTruthOrDareListScreen(),
          overrides: promptListOverrides(
            mine: () async => throw Exception('offline'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectPlain(tester);
    });
  });

  group('an unknown partner is never called "Partner"', () {
    // The router's own screens, with no name found, and the prompt list.
    final unnamed = <String, TruthOrDareShellScreen>{
      'invite_sent': routerScreen(
        truthOrDareSession(status: 'invited', currentRound: 1),
        partnerName: null,
      ),
      'invitation': routerScreen(
        truthOrDareSession(
          initiatorId: 'user-b',
          status: 'invited',
          currentRound: 1,
        ),
        partnerName: null,
      ),
      'partner_up': routerScreen(
        truthOrDareSession(),
        partnerName: null,
      ),
      'prompt_list': (
        build: () => const CustomTruthOrDareListScreen(),
        overrides: () => promptListOverrides(partnerName: null),
        then: null,
      ),
    };
    test('there are screens to check', () => expect(unnamed, isNotEmpty));
    for (final MapEntry(key: name, value: screen) in unnamed.entries) {
      testWidgets(name, (tester) async {
        await pumpTruthOrDareScreen(tester, screen);

        expect(find.textContaining('Partner'), findsNothing);
        // The control: the partner is mentioned, as "your partner".
        expect(find.textContaining(RegExp('[Yy]our partner')), findsWidgets);
      });
    }

    testWidgets('the partner\'s deck, opened', (tester) async {
      await pumpTruthOrDareScreen(tester, (
        build: () => const CustomTruthOrDareListScreen(),
        overrides: () => promptListOverrides(partnerName: null),
        then: null,
      ));
      await tester.tap(find.text('Your partner'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Partner'), findsNothing);
      expect(
        find.text('Your partner has not shared a question yet.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('Save question enables as the player types', (tester) async {
    useSurface(tester, phone);
    final repository = MockTruthOrDareRepository();
    when(
      () => repository.createCustomQuestion(
        userId: any(named: 'userId'),
        questionType: any(named: 'questionType'),
        content: any(named: 'content'),
        tone: any(named: 'tone'),
        isPrivate: any(named: 'isPrivate'),
      ),
    ).thenAnswer((_) async => customTruthOrDarePrompt());
    await tester.pumpWidget(
      await host(
        pushedOverHost(const CustomTruthOrDareCreateScreen()),
        overrides: [
          truthOrDareRepositoryProvider.overrideWithValue(repository),
          currentUserIdProvider.overrideWithValue('user-a'),
        ],
      ),
    );
    await tester.tap(find.text('host'));
    await tester.pumpAndSettle();

    GamePrimaryButton save() => tester.widget<GamePrimaryButton>(
      find.widgetWithText(GamePrimaryButton, 'Save question'),
    );
    // The control: nothing written, nothing to save.
    expect(save().onTap, isNull);

    await tester.enterText(find.byType(TextField), 'What did I get right?');
    await tester.pump();
    expect(save().onTap, isNotNull);

    await tester.tap(find.text('Save question'));
    await tester.pumpAndSettle();
    verify(
      () => repository.createCustomQuestion(
        userId: 'user-a',
        questionType: 'truth',
        content: 'What did I get right?',
        tone: 'connecting',
        isPrivate: true,
      ),
    ).called(1);
    expect(find.byType(CustomTruthOrDareCreateScreen), findsNothing);
  });

  testWidgets('making a prompt private, shared, then private again writes '
      'three times', (tester) async {
    final repository = MockTruthOrDareRepository();
    // The server's copy: shared to begin with, and changed by each write.
    var isPrivate = false;
    when(() => repository.updateCustomQuestionPrivacy(any(), any())).thenAnswer(
      (invocation) async {
        isPrivate = invocation.positionalArguments[1] as bool;
      },
    );
    await pumpTruthOrDareScreen(tester, (
      build: () => const CustomTruthOrDareListScreen(),
      overrides:
          () => promptListOverrides(
            repository: repository,
            mine: () async => [customTruthOrDarePrompt(isPrivate: isPrivate)],
          ),
      then: null,
    ));

    for (final item in [
      'Make private',
      'Share with your partner',
      'Make private',
    ]) {
      await tester.tap(find.byTooltip('Question actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(item));
      await tester.pumpAndSettle();
    }

    verify(() => repository.updateCustomQuestionPrivacy('c1', true)).called(2);
    verify(() => repository.updateCustomQuestionPrivacy('c1', false)).called(1);
    expect(isPrivate, isTrue);
  });

  group('the prompt form\'s choices', () {
    /// The form pushed over a host page, with a repository that saves.
    Future<MockTruthOrDareRepository> pumpForm(
      WidgetTester tester, {
      ThemeData? theme,
    }) async {
      useSurface(tester, phone);
      final repository = MockTruthOrDareRepository();
      when(
        () => repository.createCustomQuestion(
          userId: any(named: 'userId'),
          questionType: any(named: 'questionType'),
          content: any(named: 'content'),
          tone: any(named: 'tone'),
          isPrivate: any(named: 'isPrivate'),
        ),
      ).thenAnswer((_) async => customTruthOrDarePrompt());
      await tester.pumpWidget(
        gameHost(
          pushedOverHost(const CustomTruthOrDareCreateScreen()),
          prefs: await testPrefs(),
          reduceMotion: true,
          theme: theme,
          overrides: [
            truthOrDareRepositoryProvider.overrideWithValue(repository),
            currentUserIdProvider.overrideWithValue('user-a'),
          ],
        ),
      );
      await tester.tap(find.text('host'));
      await tester.pumpAndSettle();
      return repository;
    }

    testWidgets('the chosen type, tone and privacy are what is saved', (
      tester,
    ) async {
      // The control is 'Save question enables as the player types', which
      // saves the defaults: a truth, Connecting, private.
      final repository = await pumpForm(tester);

      await tester.tap(find.text('🎯 Dare'));
      await tester.tap(find.text('🔥 Spicy'));
      await tester.tap(find.byType(Switch));
      await tester.pump();
      expect(find.text('Shared with your partner'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Sing me one line.');
      await tester.pump();
      await tester.tap(find.text('Save question'));
      await tester.pumpAndSettle();

      verify(
        () => repository.createCustomQuestion(
          userId: 'user-a',
          questionType: 'dare',
          content: 'Sing me one line.',
          tone: 'spicy',
          isPrivate: false,
        ),
      ).called(1);
    });

    testWidgets('a choice can be made through the semantics tree', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpForm(tester);

      final intimate = find.semantics.byLabel('🌙 Intimate');
      final connecting = find.semantics.byLabel('💙 Connecting');
      // The control: Connecting starts chosen, Intimate does not.
      expect(
        tester.getSemantics(find.bySemanticsLabel('💙 Connecting')),
        containsSemantics(isSelected: true, isButton: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('🌙 Intimate')),
        containsSemantics(isSelected: false, isButton: true),
      );
      expect(connecting, findsOne);

      tester.semantics.tap(intimate);
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.bySemanticsLabel('🌙 Intimate')),
        containsSemantics(isSelected: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('💙 Connecting')),
        containsSemantics(isSelected: false),
      );
      semantics.dispose();
    });

    testWidgets('every choice is at least 48 tall', (tester) async {
      await pumpForm(tester);
      final labels = [
        '🗣 Truth',
        '🎯 Dare',
        for (final tone in truthOrDareTones) '${tone.emoji} ${tone.label(en)}',
      ];
      expect(labels, isNotEmpty);
      for (final label in labels) {
        final pill = find.ancestor(
          of: find.text(label),
          matching: find.byType(AnimatedContainer),
        );
        expect(pill, findsOneWidget, reason: label);
        expect(
          tester.getSize(pill).height,
          greaterThanOrEqualTo(48),
          reason: label,
        );
      }
    });

    testWidgets('the cursor and the selection are the game\'s white, in a '
        'light app', (tester) async {
      await pumpForm(tester, theme: AppTheme.lightTheme);
      // Focused: a field shows its selection colour only then.
      await tester.tap(find.byType(TextField));
      await tester.pump();
      final field = tester.widget<EditableText>(find.byType(EditableText));
      // The control: the app's own cursor is not white, so a field that
      // followed it would fail here.
      expect(
        AppTheme.lightTheme.colorScheme.primary,
        isNot(GameTheme.onGround),
      );
      expect(field.cursorColor, GameTheme.onGround);
      expect(field.selectionColor?.withValues(alpha: 1), GameTheme.onGround);
    });
  });

  group('the waiting mark is white, whatever the tone', () {
    for (final name in ['invite_sent']) {
      testWidgets(name, (tester) async {
        await pumpTruthOrDareScreen(tester, truthOrDareShellScreens()[name]!);
        // Under reduced motion the mark is a still icon. The invite's is
        // the shared one in its status pill (owner 2026-12-12).
        final mark = find.descendant(
          of: find.byType(GameWaitingMark),
          matching: find.byType(Icon),
        );
        expect(mark, findsOneWidget);
        expect(tester.widget<Icon>(mark).color, GameTheme.onGround);
      });
    }
  });

  group('a prompt\'s menu', () {
    testWidgets('a write in flight shows a ring that holds still under '
        'reduced motion', (tester) async {
      final repository = MockTruthOrDareRepository();
      final write = Completer<void>();
      when(
        () => repository.updateCustomQuestionPrivacy(any(), any()),
      ).thenAnswer((_) => write.future);
      await pumpTruthOrDareScreen(tester, (
        build: () => const CustomTruthOrDareListScreen(),
        overrides:
            () => promptListOverrides(
              repository: repository,
              mine: () async => [customTruthOrDarePrompt()],
            ),
        then: null,
      ));
      // The control: no ring before the write.
      expect(find.byType(CircularProgressIndicator), findsNothing);

      await tester.tap(find.byTooltip('Question actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Make private'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final ring = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(ring.value, isNotNull);

      write.complete();
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('Delete is red, and readable on the dark menu', (tester) async {
      await pumpTruthOrDareScreen(tester, (
        build: () => const CustomTruthOrDareListScreen(),
        overrides:
            () => promptListOverrides(
              mine: () async => [customTruthOrDarePrompt()],
            ),
        then: null,
      ));
      await tester.tap(find.byTooltip('Question actions'));
      await tester.pumpAndSettle();

      Color inkOf(String text) =>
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
      final menu = tester
          .widgetList<Material>(
            find.ancestor(
              of: find.text('Delete'),
              matching: find.byType(Material),
            ),
          )
          .firstWhere(
            (material) =>
                material.type != MaterialType.transparency &&
                material.color != null &&
                material.color!.a > 0,
          );
      final surface = menu.color!;
      expect(surface.computeLuminance(), lessThan(0.05));

      final red = inkOf('Delete');
      // The control: the other item is the menu's plain ink, not red.
      expect(inkOf('Make private'), isNot(red));
      expect(red.r, greaterThan(red.g + 0.2));
      expect(red.r, greaterThan(red.b + 0.2));
      expect(contrast(red, surface), greaterThan(4.5));
    });

    group('its dialogs are readable in a light app', () {
      /// The prompt list in the app's light theme, the partner's deck
      /// holding one shared prompt.
      Future<void> pumpList(WidgetTester tester) async {
        await pumpTruthOrDareScreen(
          tester,
          (
            build: () => const CustomTruthOrDareListScreen(),
            overrides:
                () => [
                  truthOrDareRepositoryProvider.overrideWithValue(
                    MockTruthOrDareRepository(),
                  ),
                  currentUserIdProvider.overrideWithValue('user-a'),
                  myCustomTruthOrDareQuestionsProvider.overrideWith(
                    (_) async => [customTruthOrDarePrompt()],
                  ),
                  partnerCustomTruthOrDareQuestionsProvider.overrideWith(
                    (_) async => [
                      customTruthOrDarePrompt(
                        id: 'c9',
                        userId: 'user-b',
                        content: 'What song reminds you of us?',
                      ),
                    ],
                  ),
                  partnerNameProvider.overrideWith((_) async => 'Ama'),
                ],
            then: null,
          ),
          theme: AppTheme.lightTheme,
        );
        // The control: the app behind the game is light, where a dialog
        // that forgot the game is dark would be drawn light.
        expect(
          Theme.of(
            tester.element(find.byType(Navigator)),
          ).scaffoldBackgroundColor.computeLuminance(),
          greaterThan(0.5),
        );
      }

      testWidgets('Delete', (tester) async {
        await pumpList(tester);
        await tester.tap(find.byTooltip('Question actions'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();

        expectDialogReadable(tester, [
          'Delete question?',
          'This question will be removed for you and your partner.',
          'Cancel',
          'Delete',
        ]);
      });

      testWidgets('Report', (tester) async {
        await pumpList(tester);
        await tester.tap(find.text('Ama'));
        await tester.pumpAndSettle();
        expect(find.text('What song reminds you of us?'), findsOneWidget);
        await tester.tap(find.byTooltip('Question actions'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Report'));
        await tester.pumpAndSettle();

        expectDialogReadable(tester, [
          'Report question',
          'Why are you reporting this question?',
          'Cancel',
          'Inappropriate',
          'Offensive',
        ]);
      });
    });
  });

  testWidgets('a tap outside a field hides the keyboard', (tester) async {
    await tester.pumpWidget(
      await host(
        const TruthOrDareScaffold(
          child: Column(
            children: [
              TextField(key: Key('tod-field')),
              SizedBox(height: 300, width: 300),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('tod-field')));
    await tester.pump();
    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.focusNode.hasFocus, isTrue);

    await tester.tapAt(
      tester.getBottomLeft(find.byKey(const Key('tod-field'))) +
          const Offset(10, 100),
    );
    await tester.pump();
    expect(field.focusNode.hasFocus, isFalse);
  });

  testWidgets('the round count sits on one line, with room above it', (
    tester,
  ) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        const TruthOrDareScaffold(
          roundNumber: 3,
          totalRounds: 10,
          child: SizedBox.shrink(),
        ),
        prefs: await testPrefs(),
        reduceMotion: false,
      ),
    );
    await tester.pumpAndSettle();

    final count = find.byKey(const Key('tod-round-count'));
    // Where the letters stand: each text's baseline on screen. Box
    // centres always agree in a centred row; the letters inside did not.
    double baseline(String text) {
      // The tight box spans the font's ascent to descent: same font and
      // size, so its top lines up exactly when the baselines do.
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: count, matching: find.text(text)),
      );
      final box =
          paragraph
              .getBoxesForSelection(
                TextSelection(baseOffset: 0, extentOffset: text.length),
              )
              .first;
      return paragraph.localToGlobal(Offset(0, box.top)).dy;
    }

    // The digit rolls in a fixed slot; the words either side sit in the
    // same slot, so all three stand on one line (the voice note's fix).
    expect(baseline('/10'), moreOrLessEquals(baseline('3'), epsilon: 0.01));

    final room = tester.widget<Padding>(
      find.ancestor(of: count, matching: find.byType(Padding)).first,
    );
    expect(room.padding.resolve(TextDirection.ltr).top, 16);
  });
}
