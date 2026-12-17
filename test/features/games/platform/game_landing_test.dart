import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_play_stats.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/games_catalogue.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_hub_card.dart';
import 'package:attune/features/games/platform/shell/game_landing_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/demo_game.dart';
import 'support/fit.dart';
import 'support/game_test_support.dart';
import 'support/ink_on_ground.dart';
import '../support/en.dart';

/// The stats row's controller glyph: muted, beside the count. The primary
/// button carries the same glyph (owner's newer landing), in its own ink.
final Finder statsPlayedIcon = find.byWidgetPredicate(
  (widget) =>
      widget is Icon &&
      widget.icon == Icons.sports_esports_rounded &&
      widget.color == GameTheme.mutedOnGround,
);

void main() {
  group('the button', () {
    test('says something in every state', () {
      for (final status in GameLandingStatus.values) {
        final action = landingAction(GameLandingState(status: status), en);
        expect(action.label, isNotEmpty, reason: '$status');
      }
    });

    test('reads Play, Join, Your turn and Play again when you can act', () {
      String label(GameLandingStatus s) =>
          landingAction(GameLandingState(status: s), en).label;

      expect(label(GameLandingStatus.fresh), 'Play');
      expect(label(GameLandingStatus.invited), 'Join');
      expect(label(GameLandingStatus.yourTurn), 'Your turn');
      expect(label(GameLandingStatus.finished), 'Play again');
    });

    test('is only disabled while waiting, loading or coming soon', () {
      const disabled = {
        GameLandingStatus.waiting,
        GameLandingStatus.loading,
        GameLandingStatus.comingSoon,
      };
      for (final status in GameLandingStatus.values) {
        expect(
          landingAction(GameLandingState(status: status), en).enabled,
          !disabled.contains(status),
          reason: '$status',
        );
      }
    });

    test('while the game\'s state is loading the button waits', () {
      final action = landingAction(
        const GameLandingState(status: GameLandingStatus.loading),
        en,
      );
      expect(action.label, 'Play');
      expect(action.enabled, isFalse);
    });

    test('a coming-soon game says so and cannot be started', () {
      final action = landingAction(
        const GameLandingState(status: GameLandingStatus.comingSoon),
        en,
      );
      expect(action.label, 'Coming soon');
      expect(action.enabled, isFalse);
    });

    test('names the partner being waited for', () {
      expect(
        landingAction(
          const GameLandingState(
            status: GameLandingStatus.waiting,
            partnerName: 'Ama',
          ),
          en,
        ).label,
        'Waiting for Ama',
      );
    });

    test('the button says Open game, and can be pressed, when the move is '
        'not known', () {
      final action = landingAction(
        const GameLandingState(
          status: GameLandingStatus.yourTurn,
          sessionId: 's1',
          moveKnown: false,
        ),
        en,
      );
      expect(action.label, 'Open game');
      expect(action.enabled, isTrue);
      // The same icon as Your turn: the controller every button carries.
      expect(action.icon, Icons.sports_esports_rounded);
    });

    test('the button says Your turn when the server named the viewer', () {
      // The control for the test above.
      final action = landingAction(
        const GameLandingState(
          status: GameLandingStatus.yourTurn,
          sessionId: 's1',
        ),
        en,
      );
      expect(action.label, 'Your turn');
      expect(action.enabled, isTrue);
      expect(action.icon, Icons.sports_esports_rounded);
    });

    test('falls back when the name has not loaded', () {
      for (final name in [null, '', '   ']) {
        expect(
          landingAction(
            GameLandingState(
              status: GameLandingStatus.waiting,
              partnerName: name,
            ),
            en,
          ).label,
          'Waiting for your partner',
          reason: 'name "$name"',
        );
      }
    });
  });

  group('the page', () {
    Future<void> pump(
      WidgetTester tester, {
      GameLandingState state = const GameLandingState(
        status: GameLandingStatus.fresh,
      ),
      VoidCallback? onPrimary,
      VoidCallback? onRemind,
      VoidCallback? onHowToPlay,
      double textScale = 1,
      List<GameEntry> entries = demoEntries,
      bool numberedRows = true,
      Size surface = phone,
      ThemeData? theme,
      AsyncValue<GamePlayStats>? stats,
      List<GameDefinition> moreGames = const [],
      void Function(GameDefinition)? onOpenGame,
      bool Function(GameDefinition)? plusFor,
    }) async {
      useSurface(tester, surface);
      await tester.pumpWidget(
        gameHost(
          GameLandingScreen(
            definition: demoGame(numberedRows: numberedRows),
            state: state,
            entries: entries,
            onPrimary: onPrimary,
            onRemind: onRemind,
            onHowToPlay: onHowToPlay,
            stats: stats,
            moreGames: moreGames,
            onOpenGame: onOpenGame,
            plusFor: plusFor,
          ),
          prefs: await testPrefs(),
          textScale: textScale,
          theme: theme,
        ),
      );
      await tester.pump();
    }

    for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
      for (final size in const [Size(320, 568), Size(360, 640)]) {
        testWidgets('a button that says Open game fits at '
            '${size.width.toInt()}x${size.height.toInt()}'
            '${fitThemeSuffix(themeName, theme)}', (tester) async {
          var pressed = 0;
          await pump(
            tester,
            surface: size,
            theme: theme,
            state: GameLandingState(
              status: GameLandingStatus.yourTurn,
              sessionId: 's1',
              partnerName: 'Bartholomew-James',
              captionOf: (_) => 'Round 3 of 10',
              moveKnown: false,
            ),
            onPrimary: () => pressed++,
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // The button sits in the page's scroll, as Your turn does: brought
          // into view, it is whole on screen with its words inside it.
          final button = find.widgetWithText(GamePrimaryButton, 'Open game');
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          expectFits(
            tester,
            surface: size,
            pinned: [button],
            lead: find.byType(GameLandingScreen),
          );
          expect(find.text('Your turn'), findsNothing);
          final openGame = tester.getSize(button);
          await tester.tap(button);
          expect(pressed, 1);

          // The control: the same page saying Your turn, the same size.
          await pump(
            tester,
            surface: size,
            theme: theme,
            state: GameLandingState(
              status: GameLandingStatus.yourTurn,
              sessionId: 's1',
              partnerName: 'Bartholomew-James',
              captionOf: (_) => 'Round 3 of 10',
            ),
            onPrimary: () {},
          );
          await tester.pumpAndSettle();
          final yourTurn = find.widgetWithText(GamePrimaryButton, 'Your turn');
          expect(tester.getSize(yourTurn), openGame);
        });
      }
    }

    testWidgets('shows the artwork on top with back and how-to-play over it', (
      tester,
    ) async {
      await pump(tester, onHowToPlay: () {});

      final art = find.byType(GameArtwork);
      expect(art, findsOneWidget);
      final artRect = tester.getRect(art);
      // Full bleed: from the top of the screen, edge to edge.
      expect(artRect.top, 0);
      expect(artRect.left, 0);
      expect(artRect.width, phone.width);
      expect(artRect.height, greaterThanOrEqualTo(280));
      // Above the title, which sits on the panel overlapping the art.
      final title = tester.getRect(find.text('Tile Tutorial'));
      expect(title.top, greaterThan(artRect.top));
      expect(title.top, greaterThan(artRect.bottom - 28));
      final panel = tester.getRect(
        find.byKey(const ValueKey('game-landing-panel')),
      );
      expect(panel.top, closeTo(artRect.bottom - 28, 0.5));
      // The round buttons sit over the art.
      for (final label in ['Back', 'How to play']) {
        final button = tester.getRect(find.bySemanticsLabel(label));
        expect(artRect.contains(button.topLeft), isTrue, reason: label);
        expect(artRect.contains(button.bottomRight), isTrue, reason: label);
      }
    });

    testWidgets('the round buttons keep out of the status bar', (
      tester,
    ) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        gameHost(
          MediaQuery(
            data: const MediaQueryData(
              size: phone,
              padding: EdgeInsets.only(top: 47),
            ),
            child: GameLandingScreen(
              definition: demoGame(),
              state: const GameLandingState(status: GameLandingStatus.fresh),
            ),
          ),
          prefs: await testPrefs(),
        ),
      );
      await tester.pump();

      expect(tester.getRect(find.byType(GameArtwork)).top, 0);
      expect(
        tester.getRect(find.bySemanticsLabel('Back')).top,
        greaterThanOrEqualTo(47),
      );
    });

    testWidgets('stats row says how often and when', (tester) async {
      await pump(
        tester,
        stats: AsyncValue.data(
          GamePlayStats(played: 12, lastPlayed: DateTime(2026, 12, 5)),
        ),
      );

      expect(find.text('Played 12 times'), findsOneWidget);
      expect(
        find.text('Last played ${MyDateFormat.toDayMonth(DateTime(2026, 12, 5))}'),
        findsOneWidget,
      );
      expect(statsPlayedIcon, findsOneWidget);
      expect(find.byIcon(Icons.calendar_today_rounded), findsOneWidget);
      // Between the tagline and the button.
      final stats = tester.getRect(find.text('Played 12 times'));
      expect(
        stats.top,
        greaterThan(
          tester.getRect(find.text('Learn how the shell fits together.')).bottom,
        ),
      );
      expect(
        stats.bottom,
        lessThan(tester.getRect(find.byType(GamePrimaryButton)).top),
      );

      await pump(tester, stats: const AsyncValue.data(GamePlayStats(played: 1)));
      expect(find.text('Played once'), findsOneWidget);
    });

    testWidgets('a re-read on its way keeps the count shown', (tester) async {
      await pump(
        tester,
        stats: const AsyncLoading<GamePlayStats>().copyWithPrevious(
          const AsyncData(GamePlayStats(played: 3)),
        ),
      );
      expect(find.text('Played 3 times'), findsOneWidget);
    });

    testWidgets('never played says so, with no date', (tester) async {
      await pump(tester, stats: const AsyncValue.data(GamePlayStats(played: 0)));

      expect(find.text('Not played yet'), findsOneWidget);
      expect(find.textContaining('Last played'), findsNothing);
      expect(find.byIcon(Icons.calendar_today_rounded), findsNothing);
    });

    testWidgets('a failed stats read hides the row', (tester) async {
      await pump(
        tester,
        stats: AsyncValue.error(Exception('offline'), StackTrace.empty),
      );

      expect(find.textContaining('Played'), findsNothing);
      expect(find.text('Not played yet'), findsNothing);
      expect(find.textContaining('Last played'), findsNothing);
      expect(statsPlayedIcon, findsNothing);

      // Nor when a re-read fails after a count had arrived: the old count
      // is not shown as if it were current.
      await pump(
        tester,
        stats: AsyncError<GamePlayStats>(
          Exception('offline'),
          StackTrace.empty,
        ).copyWithPrevious(
          const AsyncData(GamePlayStats(played: 3)),
        ),
      );
      expect(find.text('Played 3 times'), findsNothing);
      expect(statsPlayedIcon, findsNothing);

      // Nor while it is still on its way: no "Not played yet" that a
      // moment later turns into a count.
      await pump(tester, stats: const AsyncValue.loading());
      expect(find.text('Not played yet'), findsNothing);
      expect(statsPlayedIcon, findsNothing);
    });

    testWidgets('More games marks a game that needs Plus, as the hub does', (
      tester,
    ) async {
      final others = [
        for (final definition in gameCatalogue)
          if (definition.availability == GameAvailability.launch &&
              definition.gameType != 'word_hunt')
            definition,
      ];
      await pump(
        tester,
        moreGames: others,
        onOpenGame: (_) {},
        plusFor: (d) => d.gameType == '36_questions',
      );
      final cards = find.descendant(
        of: find.byKey(const ValueKey('game-landing-more-games')),
        matching: find.byType(GameHubCard),
      );
      final marked = {
        for (final card in tester.widgetList<GameHubCard>(cards))
          card.definition.gameType: card.plus,
      };
      expect(marked['36_questions'], isTrue);
      expect(marked.entries.where((e) => e.value), hasLength(1));
    });

    testWidgets('More games lists the other launch games and opens one', (
      tester,
    ) async {
      final others = [
        for (final definition in gameCatalogue)
          if (definition.availability == GameAvailability.launch &&
              definition.gameType != 'word_hunt')
            definition,
      ];
      // Every launch game but this one (Chess and Pool joined the five).
      expect(
        others,
        hasLength(
          gameCatalogue
                  .where((d) => d.availability == GameAvailability.launch)
                  .length -
              1,
        ),
      );
      final opened = <GameDefinition>[];

      await pump(tester, moreGames: others, onOpenGame: opened.add);

      final heading = find.text('More games');
      await tester.scrollUntilVisible(
        heading,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final cards = find.descendant(
        of: find.byKey(const ValueKey('game-landing-more-games')),
        matching: find.byType(GameHubCard),
      );
      expect(cards, findsNWidgets(others.length));

      for (final card in tester.widgetList<GameHubCard>(cards)) {
        expect(card.compact, isTrue);
        expect(card.definition.gameType, isNot('word_hunt'));
      }
      // Under the rows.
      expect(
        tester.getRect(heading).top,
        greaterThan(tester.getRect(find.text('3. Past games')).bottom),
      );

      final truth = find.byKey(const ValueKey('game-landing-more-truth_or_dare'));
      await tester.ensureVisible(truth);
      await tester.pump();
      await tester.tap(truth);
      await tester.pump();
      expect(opened.map((d) => d.gameType), ['truth_or_dare']);
    });

    testWidgets('no More games when there are none to show', (tester) async {
      await pump(tester);
      expect(find.text('More games'), findsNothing);
    });

    testWidgets('shows the game, its tagline and its ways to play', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('Tile Tutorial'), findsOneWidget);
      // The category, as written, in its chip beside the stats.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('game-landing-category')),
          matching: find.text('Starter pack'),
        ),
        findsOneWidget,
      );
      expect(find.text('Learn how the shell fits together.'), findsOneWidget);
      expect(find.text('1. Learn the basics'), findsOneWidget);
      expect(find.text('2. Themes'), findsOneWidget);
      expect(find.text('Pick a mood'), findsOneWidget);
      expect(find.text('3. Past games'), findsOneWidget);
    });

    testWidgets('a game may leave its rows unnumbered; by default they are '
        'numbered, and what is announced follows', (tester) async {
      final handle = tester.ensureSemantics();
      // The control: numbered, as every game but one has them.
      await pump(tester);
      expect(find.text('2. Themes'), findsOneWidget);
      expect(find.text('Themes'), findsNothing);
      expect(
        tester.getSemantics(find.text('2. Themes')).label,
        contains('2. Themes'),
      );

      await pump(tester, numberedRows: false);
      expect(demoEntries, isNotEmpty);
      for (final entry in demoEntries) {
        expect(find.text(entry.title), findsOneWidget, reason: entry.title);
      }
      expect(find.textContaining(RegExp(r'^\d+\. ')), findsNothing);
      final themes = tester.getSemantics(find.text('Themes'));
      expect(themes.label, contains('Themes'));
      expect(themes.label, isNot(contains('2.')));
      // Still a row that takes a tap.
      expect(themes.hasFlag(SemanticsFlag.isButton), isTrue);
      expect(themes.hasFlag(SemanticsFlag.isEnabled), isTrue);
      handle.dispose();
    });

    testWidgets('everything written on the ground can be read there', (
      tester,
    ) async {
      await pump(
        tester,
        state: GameLandingState(
          status: GameLandingStatus.waiting,
          partnerName: 'Ama',
          captionOf: (_) => 'Round 3 of 10',
          canRemind: true,
        ),
        onRemind: () {},
      );

      final ink = inkOnGround(tester, of: find.byType(GameLandingScreen));
      // The title, label, tagline, caption, reminder and three entries,
      // one with a subtitle -- so the check below is checking something.
      expect(ink.length, greaterThanOrEqualTo(9));
      expect(
        ink.where((piece) => piece.contrast < 4.5).map((piece) => piece.text),
        isEmpty,
        reason: 'dark ink on the dark ground',
      );
    });

    testWidgets('a row with no tap looks inert and is announced disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final taps = <String>[];
      await pump(
        tester,
        entries: [
          const GameEntry(title: 'Gentle'),
          GameEntry(title: 'Spicy', onTap: (_) => taps.add('Spicy')),
        ],
      );

      final inert = tester.getSemantics(find.text('1. Gentle'));
      final live = tester.getSemantics(find.text('2. Spicy'));
      // The control is the live row beside it.
      expect(live.hasFlag(SemanticsFlag.isButton), isTrue);
      expect(live.hasFlag(SemanticsFlag.hasEnabledState), isTrue);
      expect(live.hasFlag(SemanticsFlag.isEnabled), isTrue);
      expect(inert.hasFlag(SemanticsFlag.isButton), isTrue);
      expect(inert.hasFlag(SemanticsFlag.hasEnabledState), isTrue);
      expect(inert.hasFlag(SemanticsFlag.isEnabled), isFalse);

      // Dimmed through its ink and its mark's colour.
      Color? markOf(String text) {
        final row = find.ancestor(
          of: find.text(text),
          matching: find.byType(Row),
        );
        final mark = tester.widget<DecoratedBox>(
          find
              .descendant(of: row.first, matching: find.byType(DecoratedBox))
              .first,
        );
        return (mark.decoration as BoxDecoration).color;
      }

      expect(
        tester.widget<Text>(find.text('1. Gentle')).style?.color,
        GameTheme.mutedOnGround,
      );
      expect(tester.widget<Text>(find.text('2. Spicy')).style?.color, isNull);
      expect(markOf('2. Spicy'), GameTheme.tile);
      expect(markOf('1. Gentle'), isNot(GameTheme.tile));

      await tester.tap(find.text('1. Gentle'));
      await tester.tap(find.text('2. Spicy'));
      await tester.pump();
      expect(taps, ['Spicy']);
      handle.dispose();
    });

    testWidgets('pressing Play is reported', (tester) async {
      var presses = 0;
      await pump(tester, onPrimary: () => presses++);

      await tester.tap(find.byType(GamePrimaryButton));
      await tester.pump();

      expect(presses, 1);
    });

    testWidgets('the button does nothing while waiting on the partner', (
      tester,
    ) async {
      var presses = 0;
      await pump(
        tester,
        state: const GameLandingState(
          status: GameLandingStatus.waiting,
          partnerName: 'Ama',
        ),
        onPrimary: () => presses++,
      );

      expect(find.text('Waiting for Ama'), findsOneWidget);
      await tester.tap(find.byType(GamePrimaryButton), warnIfMissed: false);
      await tester.pump();

      // The control is the test above: the same tap does report when the
      // player can act.
      expect(presses, 0);
    });

    testWidgets('the caption says where the game stands', (tester) async {
      await pump(
        tester,
        state: GameLandingState(
          status: GameLandingStatus.yourTurn,
          captionOf: (_) => 'Round 3 of 10',
        ),
      );

      expect(find.text('ROUND 3 OF 10'), findsOneWidget);
    });

    testWidgets('a reminder is offered only while waiting, and only when one '
        'can be sent', (tester) async {
      var reminders = 0;

      await pump(
        tester,
        state: const GameLandingState(
          status: GameLandingStatus.waiting,
          canRemind: true,
        ),
        onRemind: () => reminders++,
      );
      expect(find.text('Send a reminder'), findsOneWidget);
      await tester.tap(find.text('Send a reminder'));
      expect(reminders, 1);

      await pump(
        tester,
        state: const GameLandingState(status: GameLandingStatus.waiting),
        onRemind: () => reminders++,
      );
      expect(find.text('Send a reminder'), findsNothing);

      await pump(
        tester,
        state: const GameLandingState(
          status: GameLandingStatus.yourTurn,
          canRemind: true,
        ),
        onRemind: () => reminders++,
      );
      expect(find.text('Send a reminder'), findsNothing);
    });

    testWidgets('the help button opens how to play', (tester) async {
      var opened = 0;
      await pump(tester, onHowToPlay: () => opened++);

      await tester.tap(find.bySemanticsLabel('How to play'));

      expect(opened, 1);
    });

    testWidgets('a game with no entries shows no list', (tester) async {
      await pump(tester, entries: const []);

      expect(find.textContaining('1. '), findsNothing);
      expect(find.text('Tile Tutorial'), findsOneWidget);
    });

    testWidgets('the largest text size scrolls instead of overflowing', (
      tester,
    ) async {
      await pump(tester, textScale: 2);

      expect(tester.takeException(), isNull);

      // Everything is still reachable: the last entry can be scrolled to.
      await tester.scrollUntilVisible(
        find.text('3. Past games'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('3. Past games'), findsOneWidget);
    });
  });
}
