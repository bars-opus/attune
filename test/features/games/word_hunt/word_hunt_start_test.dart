import 'dart:async';
import 'dart:io';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_start_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_sample.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_tile_board.dart';
import 'package:attune/features/games/word_hunt/word_hunt_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/fit.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/ink_where_it_sits.dart';
import 'support/word_hunt_fakes.dart';
import 'support/word_hunt_host.dart';
import '../support/en.dart';

/// Word Hunt's Start step: what it says, the first-time tutorial on it,
/// Start through a write gate (the four write rules and two taps), the
/// hunt drawn from Start's own reply, and how it reads and fits.
void main() {
  setUpAll(loadGameTestFonts);

  const ready = WordHuntFacts();
  final seen = {GameCoachStore.key('word_hunt'): true};
  final title = WordHuntStrings.startTitle(en, wordHuntWord.length);
  const huntStep = 'step:hunt';
  final ring = find.byKey(const ValueKey('game-coach-ring'));

  late FakeWordHuntGateway gateway;
  late ControlledLive live;

  setUp(() {
    gateway = FakeWordHuntGateway(hunt: ready);
    live = ControlledLive();
  });
  tearDown(() => gateway.verifyAllUsed());

  Future<void> pump(
    WidgetTester tester, {
    WordHuntFacts hunt = ready,
    Map<String, Object>? stored,
    Widget Function(WordHuntReading reading)? step,
    FakeSoundService? sound,
    Size size = phone,
    double textScale = 1,
    ThemeData? theme,
  }) async {
    gateway.hunt = hunt;
    await pumpWordHuntStep(
      tester,
      overrides: wordHuntOverrides(gateway: gateway),
      live: live,
      step: step ?? wordHuntStepsSoFar,
      stored: stored ?? seen,
      sound: sound,
      size: size,
      textScale: textScale,
      theme: theme,
    );
  }

  Future<void> repump(
    WidgetTester tester, {
    WordHuntFacts hunt = ready,
    Map<String, Object>? stored,
    Widget Function(WordHuntReading reading)? step,
  }) async {
    await tester.pumpWidget(const SizedBox());
    live = ControlledLive();
    await pump(tester, hunt: hunt, stored: stored, step: step);
  }

  Finder startButton() =>
      find.widgetWithText(GamePrimaryButton, WordHuntStrings.start(en));
  GamePrimaryButton start(WidgetTester tester) =>
      tester.widget<GamePrimaryButton>(startButton());
  int reads() => gateway.count('getState');
  int marks(WidgetTester tester) =>
      wordHuntHostContainer(tester).read(gameWriteLandedProvider('s1'));
  bool? seenStored(WidgetTester tester) => wordHuntHostContainer(
    tester,
  ).read(sharedPreferencesProvider).getBool(GameCoachStore.key('word_hunt'));

  Future<void> openSupport(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel(GameStrings.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(GameStrings.support));
    await tester.pumpAndSettle();
  }

  group('what it says', () {
    testWidgets('before Start: the length, the sample and Start, never the '
        'grid', (tester) async {
      await pump(tester);

      expect(find.text(title), findsOneWidget);
      // A non-breaking space keeps "grid." off a line of its own.
      expect(title, 'A 5-letter word is hidden in the\u00A0grid.');
      // The positive control for the grid's absence: the sample is drawn.
      expect(find.byType(WordHuntSample), findsOneWidget);
      expect(find.byType(WordHuntTileBoard), findsNothing);
      expect(find.text(WordHuntStrings.startBody(en)), findsOneWidget);
      expect(find.text(WordHuntStrings.startClock(en)), findsOneWidget);
      expect(startButton(), findsOneWidget);
      // No letter of the hunt's grid is on screen.
      expect(find.textContaining(wordHuntWord), findsNothing);
      expect(gateway.calls, ['getState']);
    });

    testWidgets('a hunt with no puzzle is told, and no clock is started on '
        'it', (tester) async {
      Widget alone(WordHuntReading reading) =>
          WordHuntStartScreen(reading: reading);
      await pump(tester, hunt: const WordHuntFacts(puzzle: false), step: alone);

      expect(find.text(WordHuntStrings.notSetUpTitle(en)), findsOneWidget);
      expect(find.text(WordHuntStrings.notSetUpBody(en)), findsOneWidget);
      expect(startButton(), findsNothing);
      expect(find.byType(WordHuntSample), findsNothing);
      expect(find.text(GameStrings.backToGames), findsOneWidget);
      expect(gateway.calls, ['getState']);

      // The control: with a puzzle, Start is there.
      await repump(tester, step: alone);
      expect(startButton(), findsOneWidget);
    });
  });

  group('the tutorial', () {
    testWidgets('the tutorial shows on Start the first time, pointing at the '
        'sample and at Start', (tester) async {
      await pump(tester, stored: const {});

      final sample = tester.getRect(find.byType(WordHuntSample));
      expect(find.text(WordHuntStrings.coach(en)[0]), findsOneWidget);
      expect(tester.getRect(ring), rectMoreOrLessEquals(sample.inflate(5)));

      await tester.tap(find.text(GameStrings.next));
      await tester.pumpAndSettle();
      expect(find.text(WordHuntStrings.coach(en)[1]), findsOneWidget);
      expect(tester.getRect(ring), rectMoreOrLessEquals(sample.inflate(5)));

      await tester.tap(find.text(GameStrings.next));
      await tester.pumpAndSettle();
      expect(find.text(WordHuntStrings.coach(en)[2]), findsOneWidget);
      expect(
        tester.getRect(ring),
        rectMoreOrLessEquals(tester.getRect(startButton()).inflate(5)),
      );

      await tester.tap(find.text(GameStrings.gotIt));
      await tester.pumpAndSettle();
      expect(find.byType(GameCoachBubble), findsNothing);
      expect(seenStored(tester), isTrue);
      // Nothing was written by it.
      expect(gateway.calls, ['getState']);

      // Seen: opened again, it is not shown.
      await repump(tester, stored: seen);
      expect(startButton(), findsOneWidget);
      expect(find.byType(GameCoachBubble), findsNothing);
    });

    testWidgets('How to play replays the tutorial, over the screen', (
      tester,
    ) async {
      await pump(tester);
      // The control: a player who has seen it is not shown it.
      expect(find.byType(GameCoachBubble), findsNothing);

      await openSupport(tester);
      await tester.tap(find.text(GameStrings.howToPlay));
      await tester.pumpAndSettle();

      expect(find.byType(GameSettingsSheet), findsNothing);
      expect(find.text(WordHuntStrings.coach(en)[0]), findsOneWidget);
      expect(ring, findsOneWidget);
      // Over the screen: Start is still there under it.
      expect(startButton().hitTestable(), findsOneWidget);
    });

    testWidgets('Start marks the tutorial seen', (tester) async {
      gateway.failNext('start', Exception('offline'));
      await pump(tester, stored: const {});
      // The control: a first-time player is shown it.
      expect(find.byType(GameCoachBubble), findsOneWidget);
      expect(seenStored(tester), isNull);

      // Tapped, even though this Start fails: the tutorial is put away and
      // kept as seen.
      await tester.tap(startButton());
      await tester.pumpAndSettle();
      expect(find.text(WordHuntStrings.startFailed(en)), findsOneWidget);
      expect(find.byType(GameCoachBubble), findsNothing);
      expect(seenStored(tester), isTrue);
    });
  });

  group('Start', () {
    testWidgets('Start asks the server and the hunt is its own reply: no '
        'second read', (tester) async {
      final sound = FakeSoundService();
      await pump(tester, sound: sound);
      final before = reads();

      await tester.tap(startButton());
      await tester.pumpAndSettle();
      expect(find.text(huntStep), findsOneWidget);
      expect(gateway.calls, ['getState', 'start']);
      expect(reads(), before);
      // The write is marked for the gate, with the reply as the read.
      expect(marks(tester), 1);
      expect(sound.played, [AppSound.gameTap]);
    });

    testWidgets('Start that fails says so in place, re-reads nothing, and '
        'works again', (tester) async {
      gateway.failNext('start', Exception('offline'));
      await pump(tester);
      expect(find.text(WordHuntStrings.startFailed(en)), findsNothing);
      final before = reads();

      await tester.tap(startButton());
      await tester.pumpAndSettle();
      expect(gateway.count('start'), 1);
      expect(find.text(WordHuntStrings.startFailed(en)), findsOneWidget);
      expect(find.textContaining('offline'), findsNothing);
      expect(find.text(title), findsOneWidget);
      expect(reads(), before);
      expect(marks(tester), 0);
      expect(start(tester).busy, isFalse);
      expect(start(tester).onTap, isNotNull);

      await tester.tap(startButton());
      await tester.pumpAndSettle();
      expect(gateway.count('start'), 2);
      expect(find.text(huntStep), findsOneWidget);
    });

    testWidgets('Start in flight keeps Start quiet', (tester) async {
      await pump(tester);
      final starting = Completer<void>();
      gateway.holdNext('start', starting);

      await tester.tap(startButton());
      await tester.pump();
      expect(gateway.count('start'), 1);
      expect(find.text(title), findsOneWidget);
      expect(start(tester).busy, isTrue);
      await tester.tap(startButton());
      await tester.pump();
      expect(gateway.count('start'), 1);

      starting.complete();
      await tester.pumpAndSettle();
      expect(find.text(huntStep), findsOneWidget);
      expect(gateway.count('start'), 1);
    });

    testWidgets('two taps on Start start once', (tester) async {
      final sound = FakeSoundService();
      await pump(tester, sound: sound);
      final starting = Completer<void>();
      gateway.holdNext('start', starting);

      final tap = start(tester).onTap!;
      tap();
      tap();
      await tester.pump();
      expect(gateway.count('start'), 1);
      expect(sound.played, [AppSound.gameTap]);

      starting.complete();
      await tester.pumpAndSettle();
      expect(gateway.count('start'), 1);
      expect(find.text(huntStep), findsOneWidget);
    });

    testWidgets('Start when the hunt has moved reads it again; that read '
        'failing is the error with Try again', (tester) async {
      await pump(tester);
      final before = reads();
      // The invitation's 48 hours ran out and the server swept it: Start is
      // refused SESSION_EXPIRED, and the read that follows fails.
      gateway.hunt = const WordHuntFacts(status: 'abandoned');
      gateway.failNext('getState', Exception('offline'));

      await tester.tap(startButton());
      await tester.pumpAndSettle();
      expect(gateway.count('start'), 1);
      expect(reads(), before + 1);
      expect(find.text(wordHuntHostError), findsOneWidget);
      expect(find.text(wordHuntHostTryAgain), findsOneWidget);
      expect(startButton(), findsNothing);
      expect(find.text(WordHuntStrings.startFailed(en)), findsNothing);

      await tester.tap(find.text(wordHuntHostTryAgain));
      await tester.pumpAndSettle();
      expect(find.text('step:endedUnplayed'), findsOneWidget);
    });

    testWidgets('Start when the hunt has moved and Start is shown again: it '
        'takes a tap again', (tester) async {
      await pump(tester);
      final before = reads();
      gateway.failNext('start', wordHuntRefusal('NOT_STARTED'));

      await tester.tap(startButton());
      await tester.pumpAndSettle();
      // News, not a failure: read again, and still Start.
      expect(reads(), before + 1);
      expect(find.text(WordHuntStrings.startFailed(en)), findsNothing);
      expect(find.text(title), findsOneWidget);
      expect(start(tester).busy, isFalse);
      expect(start(tester).onTap, isNotNull);

      await tester.tap(startButton());
      await tester.pumpAndSettle();
      expect(gateway.count('start'), 2);
      expect(find.text(huntStep), findsOneWidget);
    });
    testWidgets('Start refused as news keeps Start quiet until the hunt is '
        'back with data, then shows where it is', (tester) async {
      await pump(tester);
      // The hunt lapsed: Start is refused SESSION_EXPIRED, and the read
      // that follows is held.
      gateway.hunt = const WordHuntFacts(status: 'abandoned');
      final reread = Completer<void>();
      gateway.holdNext('getState', reread);

      await tester.tap(startButton());
      await tester.pump();
      await tester.pump();
      expect(gateway.count('start'), 1);
      expect(find.text(title), findsOneWidget);
      expect(start(tester).onTap, isNull);
      expect(start(tester).busy, isTrue);
      expect(find.text(WordHuntStrings.startFailed(en)), findsNothing);

      reread.complete();
      await tester.pumpAndSettle();
      expect(find.text('step:endedUnplayed'), findsOneWidget);
      expect(gateway.count('start'), 1);
    });

    testWidgets('the gear opened while Start runs, the hunt begins under the '
        'sheet, How to play: the rules open, nothing throws', (tester) async {
      await pump(tester);
      final starting = Completer<void>();
      gateway.holdNext('start', starting);
      await tester.tap(startButton());
      await tester.pump();
      await tester.tap(find.bySemanticsLabel(GameStrings.settings));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(GameStrings.support));
      await tester.pumpAndSettle();

      starting.complete();
      await tester.pumpAndSettle();
      expect(find.text(huntStep), findsOneWidget);
      expect(find.byType(WordHuntStartScreen), findsNothing);

      await tester.tap(find.text(GameStrings.howToPlay));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // During a hunt, the rules sheet only (decision 31): no tutorial.
      expect(
        find.text('1. ${WordHuntStrings.howToPlay(en).first}'),
        findsOneWidget,
      );
      expect(find.byType(GameCoachBubble), findsNothing);
    });
  });

  group('the frame', () {
    testWidgets('the frame: Leave game is offered only under a '
        'GameLeaveScope', (tester) async {
      await pump(tester);
      await openSupport(tester);
      expect(find.text(GameStrings.howToPlay), findsOneWidget);
      expect(find.text(GameStrings.leaveGame), findsNothing);

      // The control: with one above, the row is there.
      var left = 0;
      await repump(
        tester,
        step:
            (reading) => GameLeaveScope(
              onLeave: () => left++,
              child: WordHuntStartScreen(reading: reading),
            ),
      );
      await openSupport(tester);
      expect(find.text(GameStrings.leaveGame), findsOneWidget);
      await tester.tap(find.text(GameStrings.leaveGame));
      await tester.pumpAndSettle();
      expect(left, 1);
    });

    testWidgets('the settings sheet is in the game\'s dark theme in a light '
        'app', (tester) async {
      await pump(tester, theme: AppTheme.lightTheme);
      await tester.tap(find.bySemanticsLabel(GameStrings.settings));
      await tester.pumpAndSettle();
      final sheet = find.byType(GameSettingsSheet);
      expect(sheet, findsOneWidget);
      expect(Theme.of(tester.element(sheet)).brightness, Brightness.dark);
    });
  });

  group('how it reads and fits', () {
    final lightApps = <String, ThemeData>{
      'ThemeData.light()': ThemeData.light(),
      'app light theme': AppTheme.lightTheme,
    };
    for (final themed in lightApps.entries) {
      for (final coached in [false, true]) {
        testWidgets('Start${coached ? ' with the tutorial' : ''} is readable '
            'in a light app (under ${themed.key})', (tester) async {
          await pump(
            tester,
            theme: themed.value,
            stored: coached ? const {} : seen,
          );
          expect(
            find.byType(GameCoachBubble),
            coached ? findsOneWidget : findsNothing,
          );
          final ink = inkWhereItSits(tester, theme: wordHuntTheme);
          expect(ink, isNotEmpty);
          expect(inkBelowItsBar(ink), isEmpty);
          expect(tester.takeException(), isNull);
        });
      }
    }

    test('there is something to fit', () => expect(fitThemes, isNotEmpty));
    for (final themed in fitThemes.entries) {
      for (final size in const [Size(320, 568), Size(360, 640)]) {
        for (final scale in const [1.0, 1.3]) {
          final where =
              '${size.width.toInt()} by ${size.height.toInt()} at text $scale'
              '${fitThemeSuffix(themed.key, themed.value)}';

          testWidgets('Start fits $where', (tester) async {
            await pump(
              tester,
              size: size,
              textScale: scale,
              theme: themed.value,
            );
            expectFits(
              tester,
              surface: size,
              pinned: [startButton()],
              lead: find.text(title),
            );
            // The sample whole, above Start.
            final sample = tester.getRect(find.byType(WordHuntSample));
            expect(sample.top, greaterThanOrEqualTo(0));
            expect(
              sample.bottom,
              lessThanOrEqualTo(tester.getRect(startButton()).top),
            );
          });

          testWidgets('the tutorial on Start keeps the sample and Start '
              'clear, on every step, at $where', (tester) async {
            await pump(
              tester,
              stored: const {},
              size: size,
              textScale: scale,
              theme: themed.value,
            );
            expect(tester.takeException(), isNull);
            final steps = WordHuntStrings.coach(en);
            expect(steps, hasLength(3));
            for (var i = 0; i < steps.length; i++) {
              final what = 'step ${i + 1}';
              expect(find.text(steps[i]), findsOneWidget, reason: what);
              final bubble = tester.getRect(find.byType(GameCoachBubble));
              final sample = tester.getRect(find.byType(WordHuntSample));
              final button = tester.getRect(startButton());
              final screen = Offset.zero & size;
              // Nothing pushed off screen or under the pinned button.
              for (final (name, rect) in [
                ('the sample', sample),
                ('Start', button),
                ('the bubble', bubble),
              ]) {
                expect(
                  screen.contains(rect.topLeft) &&
                      screen.contains(
                        rect.bottomRight - const Offset(0.1, 0.1),
                      ),
                  isTrue,
                  reason: '$what: $name is off screen ($rect)',
                );
              }
              expect(
                sample.bottom,
                lessThanOrEqualTo(button.top),
                reason: '$what: the sample is under Start',
              );
              // The bubble covers neither what it points at nor Start.
              expect(
                bubble.overlaps(sample),
                isFalse,
                reason: '$what: the bubble is over the sample',
              );
              expect(
                bubble.overlaps(button),
                isFalse,
                reason: '$what: the bubble is over Start',
              );
              expect(startButton().hitTestable(), findsOneWidget, reason: what);
              final action =
                  i == steps.length - 1 ? GameStrings.gotIt : GameStrings.next;
              expect(
                find.text(action).hitTestable(),
                findsOneWidget,
                reason: what,
              );
              await tester.tap(find.text(action));
              await tester.pumpAndSettle();
            }
            expect(find.byType(GameCoachBubble), findsNothing);
            expect(tester.takeException(), isNull);
          });
        }
      }
    }
  });

  group('pictures', () {
    testWidgets('Start on a phone', (tester) async {
      await pump(tester);
      await expectLater(
        find.byType(WordHuntStartScreen),
        matchesGoldenFile('goldens/start.phone.png'),
      );
    }, skip: !Platform.isMacOS);

    testWidgets('Start with the tutorial on a phone', (tester) async {
      await pump(tester, stored: const {});
      expect(find.text(WordHuntStrings.coach(en)[0]), findsOneWidget);
      await expectLater(
        find.byType(WordHuntStartScreen),
        matchesGoldenFile('goldens/start_tutorial.phone.png'),
      );
    }, skip: !Platform.isMacOS);
  });
}
