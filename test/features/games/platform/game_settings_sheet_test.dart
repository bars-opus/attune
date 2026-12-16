import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_prefs.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_how_to_play_sheet.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_game_ui.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_game_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/demo_game.dart';
import 'support/game_test_support.dart';
import 'support/ink_on_ground.dart';

void main() {
  Future<void> open(
    WidgetTester tester, {
    GameDefinition? definition,
    VoidCallback? onHowToPlay,
    VoidCallback? onReportProblem,
    VoidCallback? onLeaveGame,
    Map<String, Object> stored = const {},
    double textScale = 1,
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        Scaffold(
          body: Builder(
            builder:
                (context) => TextButton(
                  onPressed:
                      () => showGameSettingsSheet(
                        context,
                        definition: definition ?? demoGame(),
                        onHowToPlay: onHowToPlay,
                        onReportProblem: onReportProblem,
                        onLeaveGame: onLeaveGame,
                      ),
                  child: const Text('open'),
                ),
          ),
        ),
        prefs: await testPrefs(stored),
        textScale: textScale,
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  GamePrefs prefsOf(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(GameSettingsSheet)),
  ).read(gamePrefsProvider);

  testWidgets('opened from above the game, in a light app, it is dark', (
    tester,
  ) async {
    // `open` calls it from a plain Scaffold, as a screen does from its own
    // build context in GameScaffold(onSettings: ...): no GameBackdrop above.
    await open(tester);

    expect(
      Theme.of(tester.element(find.text('open'))).brightness,
      Brightness.light,
      reason: 'the control: the app is light where the sheet was opened',
    );
    expect(
      Theme.of(tester.element(find.byType(GameSettingsSheet))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('opens on General, with sound and vibration', (tester) async {
    await open(tester);

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Sound effects'), findsOneWidget);
    expect(find.text('Vibration'), findsOneWidget);
    expect(find.text('Music'), findsOneWidget);
    expect(find.byType(Switch), findsNWidgets(3));
  });

  testWidgets('turning music off is saved, and leaves the others on', (
    tester,
  ) async {
    await open(tester);
    expect(prefsOf(tester).music, isTrue);

    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: find.text('Music'),
          matching: find.byType(MergeSemantics),
        ),
        matching: find.byType(Switch),
      ),
    );
    await tester.pumpAndSettle();

    expect(prefsOf(tester).music, isFalse);
    expect(prefsOf(tester).sound, isTrue);
    expect(prefsOf(tester).haptics, isTrue);
  });

  testWidgets('turning sound off is saved', (tester) async {
    await open(tester);
    expect(prefsOf(tester).sound, isTrue);

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();

    expect(prefsOf(tester).sound, isFalse);
    expect(prefsOf(tester).haptics, isTrue);
  });

  testWidgets('turning vibration off is saved', (tester) async {
    await open(tester);

    await tester.tap(find.byType(Switch).last);
    await tester.pumpAndSettle();

    expect(prefsOf(tester).haptics, isFalse);
    expect(prefsOf(tester).sound, isTrue);
  });

  testWidgets('the switches show what was stored', (tester) async {
    await open(tester, stored: {GamePrefsNotifier.soundKey: false});

    final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
    // Sound effects, Music, Vibration.
    expect(switches, hasLength(3));
    expect(switches.first.value, isFalse);
    expect(switches[1].value, isTrue);
    expect(switches.last.value, isTrue);
  });

  testWidgets('a game with its own settings gets its own tab', (tester) async {
    await open(tester, definition: demoGame(withSettings: true));

    expect(find.bySemanticsLabel('Tile Tutorial'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Tile Tutorial'));
    await tester.pumpAndSettle();

    expect(find.text('Demo game settings'), findsOneWidget);
    expect(find.text('Sound effects'), findsNothing);
  });

  testWidgets('a game without settings has no tab for them', (tester) async {
    // The control is the test above, where the same lookup finds the tab.
    await open(tester);

    expect(find.bySemanticsLabel('Tile Tutorial'), findsNothing);
    expect(find.bySemanticsLabel('General'), findsOneWidget);
    expect(find.bySemanticsLabel('Support'), findsOneWidget);
  });

  testWidgets('Support offers only what the caller can act on', (tester) async {
    final taps = <String>[];
    await open(
      tester,
      onHowToPlay: () => taps.add('how'),
      onReportProblem: () => taps.add('report'),
      onLeaveGame: () => taps.add('leave'),
    );
    await tester.tap(find.bySemanticsLabel('Support'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('How to play'));
    await tester.tap(find.text('Report a problem'));
    await tester.tap(find.text('Leave game'));

    expect(taps, ['how', 'report', 'leave']);
  });

  testWidgets('there is no Leave game where no game is in progress', (
    tester,
  ) async {
    await open(tester, onHowToPlay: () {});
    await tester.tap(find.bySemanticsLabel('Support'));
    await tester.pumpAndSettle();

    expect(find.text('How to play'), findsOneWidget);
    expect(find.text('Leave game'), findsNothing);
    expect(find.text('Report a problem'), findsNothing);
  });

  testWidgets('a tab that is only partly showing comes fully into view when '
      'chosen', (tester) async {
    await open(
      tester,
      definition: demoGame(withSettings: true),
      onLeaveGame: () {},
    );
    final support = find.bySemanticsLabel('Support');
    expect(
      tester.getRect(support).left,
      greaterThan(phone.width),
      reason:
          'the control: three tabs do not fit, so Support starts off '
          'the edge',
    );

    // Pull the row until a sliver of Support shows, and tap the sliver.
    await tester.drag(find.bySemanticsLabel('General'), const Offset(-150, 0));
    await tester.pumpAndSettle();
    final sliver = tester.getRect(support);
    expect(sliver.left, lessThan(phone.width));
    expect(sliver.right, greaterThan(phone.width));
    await tester.tapAt(Offset(sliver.left + 12, sliver.center.dy));
    await tester.pumpAndSettle();

    expect(find.text('Leave game'), findsOneWidget);
    expect(tester.getRect(support).right, lessThanOrEqualTo(phone.width));
    expect(tester.getRect(support).left, greaterThanOrEqualTo(0));
  });

  testWidgets('a screen reader can change tab', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, onLeaveGame: () {});

    final node = tester.getSemantics(find.bySemanticsLabel('Support'));
    tester.binding.performSemanticsAction(
      SemanticsActionEvent(
        type: SemanticsAction.tap,
        viewId: tester.view.viewId,
        nodeId: node.id,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Leave game'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('everything written on the sheet can be read there', (
    tester,
  ) async {
    await open(tester);

    final ink = inkOnGround(tester, of: find.byType(GameSettingsSheet));
    expect(
      ink.map((piece) => piece.text),
      containsAll(['Settings', 'General', 'Support', 'Sound effects']),
    );
    expect(
      ink.where((piece) => piece.contrast < 4.5).map((piece) => piece.text),
      isEmpty,
    );
  });

  testWidgets('the selected tab is announced as selected', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel('General')),
      matchesSemantics(
        label: 'General',
        isButton: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );

    await tester.tap(find.bySemanticsLabel('Support'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Support')),
      matchesSemantics(
        label: 'Support',
        isButton: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('close dismisses the sheet', (tester) async {
    await open(tester);

    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();

    expect(find.byType(GameSettingsSheet), findsNothing);
  });

  testWidgets('the largest text size does not overflow', (tester) async {
    await open(
      tester,
      definition: demoGame(withSettings: true),
      onHowToPlay: () {},
      onReportProblem: () {},
      onLeaveGame: () {},
      textScale: 2,
    );
    expect(tester.takeException(), isNull);

    // At this size the tabs run well past the edge; the row scrolls.
    await tester.ensureVisible(find.bySemanticsLabel('Support'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Support'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Every row is still reachable.
    await tester.scrollUntilVisible(
      find.text('Leave game'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Leave game'), findsOneWidget);
  });

  group('opened from a screen\'s gear (openGameSettings)', () {
    /// The Support tab of a sheet opened from the gear of a screen drawn
    /// while [shown] is true; another screen takes its place when it is
    /// false. [above] puts something over the screen (a leave scope).
    Future<void> openFromGear(
      WidgetTester tester, {
      ValueNotifier<bool>? shown,
      Widget Function(Widget screen)? above,
      VoidCallback? onHowToPlay,
      VoidCallback? onLeaveGame,
      String? leaveLabel,
    }) async {
      useSurface(tester, phone);
      final screen = Builder(
        builder:
            (context) => TextButton(
              onPressed:
                  () => openGameSettings(
                    context,
                    definition: demoGame(),
                    onHowToPlay: onHowToPlay,
                    onLeaveGame: onLeaveGame,
                    leaveLabel: leaveLabel,
                  ),
              child: const Text('gear'),
            ),
      );
      await tester.pumpWidget(
        gameHost(
          Scaffold(
            body: ValueListenableBuilder<bool>(
              valueListenable: shown ?? ValueNotifier(true),
              builder:
                  (_, isShown, __) =>
                      isShown
                          ? (above?.call(screen) ?? screen)
                          : const Text('another screen'),
            ),
          ),
          prefs: await testPrefs(),
          reduceMotion: true,
        ),
      );
      await tester.tap(find.text('gear'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Support'));
      await tester.pumpAndSettle();
      expect(find.text(GameStrings.howToPlay), findsOneWidget);
    }

    const rule = '1. Tap a tile to pick it.';

    testWidgets('the Leave row says Leave game unless it is told otherwise', (
      tester,
    ) async {
      var left = 0;
      await openFromGear(tester, onLeaveGame: () => left++);
      expect(find.text(GameStrings.leaveGame), findsOneWidget);
      await tester.tap(find.text(GameStrings.leaveGame));
      expect(left, 1);
    });

    testWidgets('the Leave row says what the scope above the screen says', (
      tester,
    ) async {
      var left = 0;
      await openFromGear(
        tester,
        above:
            (screen) => GameLeaveScope(
              onLeave: () => left++,
              label: 'End this hunt',
              child: screen,
            ),
      );
      expect(find.text('End this hunt'), findsOneWidget);
      expect(find.text(GameStrings.leaveGame), findsNothing);
      await tester.tap(find.text('End this hunt'));
      expect(left, 1);
    });

    testWidgets('a leave and a label handed in are used in place of the '
        'scope\'s', (tester) async {
      final left = <String>[];
      await openFromGear(
        tester,
        above:
            (screen) => GameLeaveScope(
              onLeave: () => left.add('scope'),
              label: 'End this hunt',
              child: screen,
            ),
        onLeaveGame: () => left.add('handed in'),
        leaveLabel: 'Stop looking',
      );
      expect(find.text('End this hunt'), findsNothing);
      await tester.tap(find.text('Stop looking'));
      expect(left, ['handed in']);
    });

    testWidgets('no scope and nothing handed in: no Leave row', (tester) async {
      await openFromGear(tester);
      // The Support tab is showing (asserted in openFromGear); the control
      // for the row's absence is the scope test above, where it is found.
      expect(find.text(GameStrings.leaveGame), findsNothing);
      expect(find.byIcon(Icons.logout_rounded), findsNothing);
    });

    testWidgets('How to play runs the screen\'s own handler while the screen '
        'is there', (tester) async {
      var own = 0;
      await openFromGear(tester, onHowToPlay: () => own++);
      await tester.tap(find.text(GameStrings.howToPlay));
      await tester.pumpAndSettle();
      expect(own, 1);
      expect(find.text(rule), findsNothing);

      // The control: with no handler of its own, the rules open.
      await tester.pumpWidget(const SizedBox());
      await openFromGear(tester);
      await tester.tap(find.text(GameStrings.howToPlay));
      await tester.pumpAndSettle();
      expect(find.text(rule), findsOneWidget);
    });

    testWidgets('the sheet outliving its screen: How to play opens the rules, '
        'and the screen\'s handler is not called', (tester) async {
      final shown = ValueNotifier(true);
      var own = 0;
      await openFromGear(tester, shown: shown, onHowToPlay: () => own++);
      // The screen under the sheet is replaced by another.
      shown.value = false;
      await tester.pumpAndSettle();
      expect(find.text('gear'), findsNothing);
      expect(find.text('another screen'), findsOneWidget);
      expect(find.byType(GameSettingsSheet), findsOneWidget);

      await tester.tap(find.text(GameStrings.howToPlay));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(own, 0);
      // The rules sheet, over the settings sheet.
      expect(find.byType(GameHowToPlaySheet), findsOneWidget);
      expect(find.text(rule), findsOneWidget);
    });

    testWidgets('the sheet outliving its navigator: How to play does nothing '
        'and throws nothing', (tester) async {
      var own = 0;
      await openFromGear(tester, onHowToPlay: () => own++);
      final howToPlay =
          tester
              .widget<GameSettingsSheet>(find.byType(GameSettingsSheet))
              .onHowToPlay!;
      // The whole app goes, its navigator with it.
      await tester.pumpWidget(const SizedBox());
      expect(find.byType(Navigator), findsNothing);

      howToPlay();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(own, 0);
      expect(find.byType(GameHowToPlaySheet), findsNothing);
    });

    // The scaffolds that offer a leave. Each is const, so the host above it
    // can change without building it again.
    final scaffolds = <String, Widget>{
      'Snakes and Ladders': const SnakesScaffold(child: _Builds()),
      'Word Hunt': const WordHuntScaffold(child: _Builds()),
      '36 Questions': const ThirtySixScaffold(child: _Builds()),
      'Truth or Dare': const TruthOrDareScaffold(child: _Builds()),
    };
    test('there are scaffolds to read the scope from', () {
      expect(scaffolds, isNotEmpty);
    });
    for (final scaffold in scaffolds.entries) {
      testWidgets('the scope is read at the tap, not when the screen was '
          'built: ${scaffold.key}', (tester) async {
        useSurface(tester, phone);
        _Builds.count = 0;
        final label = ValueNotifier('When built');
        final left = <String>[];
        await tester.pumpWidget(
          gameHost(
            ValueListenableBuilder<String>(
              valueListenable: label,
              builder:
                  (_, value, screen) => GameLeaveScope(
                    onLeave: () => left.add(value),
                    label: value,
                    child: screen!,
                  ),
              child: scaffold.value,
            ),
            prefs: await testPrefs(),
            reduceMotion: true,
          ),
        );
        expect(_Builds.count, 1);
        // The scope changes; the screen is not built again.
        label.value = 'At the tap';
        await tester.pumpAndSettle();
        expect(_Builds.count, 1);

        await tester.tap(find.bySemanticsLabel(GameStrings.settings));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.bySemanticsLabel('Support'));
        await tester.pumpAndSettle();
        await tester.tap(find.bySemanticsLabel('Support'));
        await tester.pumpAndSettle();
        expect(find.text('When built'), findsNothing);
        await tester.tap(find.text('At the tap'));
        expect(left, ['At the tap']);
      });
    }
  });
}

/// A screen's body that counts the times it is built.
class _Builds extends StatelessWidget {
  const _Builds();

  static int count = 0;

  @override
  Widget build(BuildContext context) {
    count++;
    return const SizedBox();
  }
}
