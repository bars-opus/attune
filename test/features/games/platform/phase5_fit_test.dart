import 'dart:async';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_play_stats.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/platform/shell/games_hub_screen.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    as hub;
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/snakes_game.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_end_journey.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:attune/features/games/this_or_that/data/models/game_round.dart';
import 'package:attune/features/games/this_or_that/data/models/this_or_that_session.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/this_or_that/this_or_that_game.dart';
import 'package:attune/features/games/truth_or_dare/truth_or_dare_game.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/word_hunt_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../snakes_and_ladders/support/shell_screens.dart';
import '../thirty_six_questions/support/shell_screens.dart';
import '../this_or_that/support/shell_screens.dart';
import '../this_or_that/support/this_or_that_fakes.dart' as tot;
import '../truth_or_dare/support/shell_screens.dart';
import '../word_hunt/support/shell_screens.dart';
import '../word_hunt/support/word_hunt_fakes.dart';
import 'support/game_test_support.dart';
import 'support/ink_where_it_sits.dart';
import 'support/shell_screen.dart';
import '../support/en.dart';

/// Every screen phase 5 changed, after the header, the tutorial's hand and
/// the Leave row changed: the five games' own lists of every screen a
/// player can reach, and beside them Word Hunt's End this hunt on Start,
/// each game's settings sheet at Support, the hub and a landing page as the
/// only route, the hub's In play rows with a line and without one, and a
/// landing page whose button says Open game.
///
/// On each: the fit at 320x568 and 360x640 under both [fitThemes] with the
/// partner named Bartholomew-James, at text 1.0 (the largest a Games route
/// receives: the root clamps Games routes to 1.0); readability where every
/// word sits under two light apps; the unknown partner; and reduce motion,
/// measured by the frames a screen asks for before it rests.
///
/// The games' own fit files are untouched: this file adds to them, it does
/// not stand in for them.
void main() {
  setUpAll(loadGameTestFonts);

  const longName = 'Bartholomew-James';
  const small = Size(320, 568);
  const compact = Size(360, 640);

  final lightApps = <String, ThemeData>{
    'ThemeData.light()': ThemeData.light(),
    'AppTheme.lightTheme': AppTheme.lightTheme,
  };

  // The loading screens' reads wait on this, made and kept here.
  final hold = Completer<void>();

  /// Every screen, by game, with the partner named [partnerName].
  Map<String, Map<String, _Screen>> everything(String? partnerName) => {
    'snakes': {
      for (final MapEntry(:key, :value)
          in snakesPlayScreens(
            partnerName: partnerName,
            loadingHold: hold,
          ).entries)
        key: _Screen(
          value,
          theme: snakesTheme,
          moving: snakesMovingScreens.contains(key),
        ),
    },
    'word_hunt': {
      for (final MapEntry(:key, :value)
          in wordHuntPlayScreens(
            partnerName: partnerName,
            loadingHold: hold,
          ).entries)
        key: _Screen(value, theme: wordHuntTheme),
      'start_end_refused': _Screen(
        wordHuntEndHunt(confirm: true, partnerName: partnerName),
        theme: wordHuntTheme,
      ),
      'start_end_question': _Screen(
        wordHuntEndHunt(confirm: false, partnerName: partnerName),
        theme: wordHuntTheme,
      ),
      'start_ending': _Screen(
        _wordHuntEnding(partnerName),
        theme: wordHuntTheme,
      ),
    },
    'thirty_six': {
      for (final MapEntry(:key, :value)
          in thirtySixPlayScreens(
            partnerName: partnerName,
            loadingHold: hold,
          ).entries)
        key: _Screen(value, theme: thirtySixTheme),
    },
    'truth_or_dare': {
      for (final MapEntry(:key, :value)
          in truthOrDarePlayScreens(partnerName: partnerName).entries)
        key: _Screen(value, theme: truthOrDareTheme),
    },
    'this_or_that': {
      for (final MapEntry(:key, :value)
          in thisOrThatShellScreens(partnerName: partnerName).entries)
        key: _Screen(value, theme: thisOrThatTheme),
      for (final MapEntry(:key, :value)
          in thisOrThatQuestionScreens(partnerName: partnerName).entries)
        // The same question on the smallest phone: the sizes below are
        // every phone's.
        if (value.size == phone)
          key: _Screen(
            value.screen,
            theme: thisOrThatTheme,
            stored: value.stored,
          ),
    },
    'platform': _platformScreens(partnerName),
  };

  final named = everything('Ama');
  final unnamed = everything(null);
  final long = everything(longName);

  /// How many screens each check has met, by game: a check that never ran
  /// on a game is caught by the last test of its group.
  final met = <String, Map<String, int>>{};
  void meet(String check, String game) {
    final counts = met.putIfAbsent(check, () => {});
    counts[game] = (counts[game] ?? 0) + 1;
  }

  void expectMetEveryGame(String check) {
    expect(named.keys, isNotEmpty);
    for (final game in named.keys) {
      expect(met[check]?[game] ?? 0, greaterThan(0), reason: '$check: $game');
    }
  }

  group('the list of screens', () {
    test('every game has a list, and none is empty', () {
      expect(named.keys.toSet(), {
        'snakes',
        'word_hunt',
        'thirty_six',
        'truth_or_dare',
        'this_or_that',
        'platform',
      });
      for (final MapEntry(key: game, value: screens) in named.entries) {
        expect(screens, isNotEmpty, reason: game);
        expect(unnamed[game]!.keys.toSet(), screens.keys.toSet(), reason: game);
        expect(long[game]!.keys.toSet(), screens.keys.toSet(), reason: game);
      }
    });

    test('the screens phase 5 added are in it', () {
      expect(
        named['word_hunt']!.keys,
        containsAll([
          'start_end_refused',
          'start_end_question',
          'start_ending',
        ]),
      );
      expect(
        named['platform']!.keys,
        containsAll([
          'sheet_snakes',
          'sheet_word_hunt_start',
          'sheet_word_hunt_hunt',
          'sheet_thirty_six',
          'sheet_truth_or_dare',
          'hub_only_route',
          'hub_rows_with_and_without_a_line',
          'landing_only_route',
          'landing_open_game',
        ]),
      );
    });
  });

  group('every screen fits after the header, the coach and the Leave row '
      'changed', () {
    test('there is something to fit, under every theme', () {
      expect(fitThemes, isNotEmpty);
      expect(long.values.expand((screens) => screens.keys), isNotEmpty);
    });

    for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
      for (final (surface, surfaceName) in [
        (small, '320x568'),
        (compact, '360x640'),
      ]) {
        final where =
            '$surfaceName at text 1.0'
            '${fitThemeSuffix(themeName, theme)}';
        for (final MapEntry(key: game, value: screens) in long.entries) {
          for (final MapEntry(key: name, value: screen) in screens.entries) {
            testWidgets('$game/$name fits $where', (tester) async {
              await _pump(tester, name, screen, size: surface, theme: theme);
              expect(tester.takeException(), isNull);
              meet('fit', game);
              if (find.textContaining(longName).evaluate().isNotEmpty) {
                meet('long name', game);
              }
              final whole = (Offset.zero & surface).inflate(0.5);

              // The header's title: one line, whole, on the screen.
              // The title is the header's own line: a heading in the body
              // can be a header for semantics too, with words of its own.
              final scaffoldTitles = {
                for (final scaffold in tester.widgetList<GameScaffold>(
                  find.byType(GameScaffold),
                ))
                  scaffold.title,
              };
              final titles = find.descendant(
                of: find.descendant(
                  of: find.byType(GameScaffold),
                  matching: find.byWidgetPredicate(
                    (widget) =>
                        widget is Semantics && widget.properties.header == true,
                  ),
                ),
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is RichText &&
                      scaffoldTitles.contains(widget.text.toPlainText()),
                ),
              );
              expect(
                tester.widgetList(titles).length,
                tester.widgetList(find.byType(GameScaffold)).length,
                reason: 'each header\'s title is found',
              );
              for (final paragraph in tester.renderObjectList<RenderParagraph>(
                titles,
              )) {
                meet('header', game);
                final text = paragraph.text.toPlainText();
                // One line: every glyph's box on the same line.
                final lines = {
                  for (final glyph in paragraph.getBoxesForSelection(
                    TextSelection(baseOffset: 0, extentOffset: text.length),
                  ))
                    glyph.top.round(),
                };
                expect(lines, hasLength(1), reason: '"$text" on $lines');
                expect(paragraph.didExceedMaxLines, isFalse, reason: text);
                final box = MatrixUtils.transformRect(
                  paragraph.getTransformTo(null),
                  Offset.zero & paragraph.size,
                );
                expect(
                  whole.contains(box.topLeft) &&
                      whole.contains(box.bottomRight),
                  isTrue,
                  reason: '"$text" at $box',
                );
                // The whole title is laid out inside its box: nothing past
                // its end is cut.
                expect(
                  paragraph.getMaxIntrinsicWidth(double.infinity),
                  lessThanOrEqualTo(paragraph.size.width + 0.5),
                  reason: text,
                );
                // And the box is clear of the header's back and gear: a
                // title drawn under them is not whole either.
                final beside = [
                  for (final button
                      in find
                          .descendant(
                            of: find.byType(GameScaffold),
                            matching: find.byType(GameRoundButton),
                          )
                          .evaluate())
                    tester.getRect(
                      find.byElementPredicate((element) => element == button),
                    ),
                ].where(
                  (rect) => rect.top < box.bottom && rect.bottom > box.top,
                );
                expect(beside, isNotEmpty, reason: 'the back arrow is beside');
                for (final button in beside) {
                  expect(
                    box.overlaps(button.deflate(0.5)),
                    isFalse,
                    reason: '"$text" at $box under a button at $button',
                  );
                }
              }

              // A tutorial's hand, where one shows, is whole on the screen.
              for (final hand
                  in find.byIcon(Icons.touch_app_rounded).evaluate()) {
                meet('hand', game);
                final rect = tester.getRect(
                  find.byElementPredicate((element) => element == hand),
                );
                expect(
                  whole.contains(rect.topLeft) &&
                      whole.contains(rect.bottomRight),
                  isTrue,
                  reason: 'the hand at $rect',
                );
              }
            });
          }
        }
      }
    }

    test('every game was fitted, with its header, and the long name shown', () {
      expectMetEveryGame('fit');
      expectMetEveryGame('long name');
      for (final game in named.keys.where((game) => game != 'platform')) {
        expect(met['header']?[game] ?? 0, greaterThan(0), reason: game);
      }
      // The tutorials: Snakes and Ladders', Word Hunt's and 36 Questions'
      // hands were each measured. This or That's tutorial draws no ring and
      // so no hand (owner 2026-12-14: its ring read as a stray box).
      for (final game in [
        'snakes',
        'word_hunt',
        'thirty_six',
      ]) {
        expect(met['hand']?[game] ?? 0, greaterThan(0), reason: game);
      }
    });
  });

  group('everything written can be read where it sits, on every screen', () {
    test('there is something to read, in every light app', () {
      expect(lightApps, isNotEmpty);
      expect(named.values.expand((screens) => screens.keys), isNotEmpty);
    });

    for (final MapEntry(key: themeName, value: theme) in lightApps.entries) {
      for (final MapEntry(key: game, value: screens) in named.entries) {
        for (final MapEntry(key: name, value: screen) in screens.entries) {
          testWidgets('$game/$name, in a light app (under $themeName)', (
            tester,
          ) async {
            await _pump(tester, name, screen, theme: theme);
            meet('ink', game);

            final all = inkWhereItSits(
              tester,
              theme: screen.theme,
              inactiveAtThree: true,
            );
            // A loading screen writes nothing: its mark alone. Every other
            // screen has words, and they are judged.
            if (find.byType(GameWaitingMark).evaluate().isNotEmpty &&
                all.isEmpty) {
              expect(name, contains('loading'));
            } else {
              expect(all, isNotEmpty);
            }
            // The chosen tab of Truth or Dare's prompts and This or That's
            // decks is drawn on the tab bar's white pill, which the tab bar
            // paints itself, out of the helper's sight: it is judged
            // against the pill instead.
            final tabs = name == 'prompt_list' || name == 'deck_list';
            if (tabs) {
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
            final ink = [
              for (final piece in all)
                if (!(tabs && piece.text == 'Mine')) piece,
            ];
            expect(inkBelowItsBar(ink), isEmpty);

            if (name == 'start_end_question') {
              expectDialogReadable(tester, [
                WordHuntStrings.endHuntTitle(en),
                WordHuntStrings.endHuntBody(en, 'Ama'),
                WordHuntStrings.keepHunt(en),
                WordHuntStrings.endHunt(en),
              ]);
              meet('end this hunt question', game);
            }
            expect(tester.takeException(), isNull);
          });
        }
      }
    }

    test('every game was read, and the End this hunt question too', () {
      expectMetEveryGame('ink');
      expect(met['end this hunt question']?['word_hunt'], lightApps.length);
    });
  });

  group('an unknown partner is "your partner" on every screen that names '
      'them', () {
    /// The name, as a word, in any case: a caption is in capitals.
    final ama = RegExp(r'\bama\b', caseSensitive: false);

    for (final MapEntry(key: game, value: screens) in named.entries) {
      for (final MapEntry(key: name, value: screen) in screens.entries) {
        testWidgets('$game/$name: with no name, "your partner" where Ama was', (
          tester,
        ) async {
          // The control: with a name, is it named?
          await _pump(tester, name, screen);
          final names = find.textContaining(ama).evaluate().isNotEmpty;
          await tester.pumpWidget(const SizedBox());

          await _pump(tester, name, unnamed[game]![name]!);
          if (names && name.startsWith('hub_')) {
            // The hub's "Play with Ama" is an empty line while no name is
            // known, by design (games_hub_screen.dart): the title "Games"
            // above it already says what the page is.
            meet('names', game);
            expect(find.textContaining('Play with'), findsNothing);
            expect(find.text(GameStrings.games), findsOneWidget);
            expect(find.textContaining(ama), findsNothing);
          } else if (names) {
            meet('names', game);
            expect(
              find.textContaining(RegExp('your partner', caseSensitive: false)),
              findsWidgets,
            );
            expect(find.textContaining(ama), findsNothing);
          }
          // Never the placeholder, capitalised mid-sentence or alone, and
          // never a missing value written out.
          expect(find.textContaining(RegExp(r'\bPartner\b')), findsNothing);
          expect(find.textContaining('null'), findsNothing);
          expect(tester.takeException(), isNull);
        });
      }
    }

    test(
      'every game has screens that name the partner',
      () => expectMetEveryGame('names'),
    );
  });

  group('under reduce motion every screen comes to rest at once', () {
    test('every screen is judged', () {
      expect(named.values.expand((screens) => screens.keys), isNotEmpty);
    });

    /// Frames a screen pumped under reduce motion asks for, each pumped
    /// with no time passing, until none is scheduled or [_stillBound] is
    /// passed. Time stands still, so a controller that runs under reduce
    /// motion asks for a frame every pump and is never done: it reaches
    /// the bound whatever its length.
    Future<int> framesToRest(WidgetTester tester) async {
      var frames = 0;
      while (tester.binding.hasScheduledFrame && frames <= _stillBound) {
        await tester.pump();
        frames++;
      }
      return frames;
    }

    for (final MapEntry(key: game, value: screens) in named.entries) {
      for (final MapEntry(key: name, value: screen) in screens.entries) {
        testWidgets('$game/$name comes to rest in at most $_stillBound frames '
            'with no time passing, and schedules nothing after its own '
            'check', (tester) async {
          useSurface(tester, phone);
          await tester.pumpWidget(
            gameHost(
              screen.screen.build(),
              prefs: await testPrefs(screen.stored),
              reduceMotion: true,
              overrides: screen.screen.overrides(),
            ),
          );
          final frames = await framesToRest(tester);
          meet('still', game);
          expect(
            frames,
            lessThanOrEqualTo(_stillBound),
            reason: 'still asking for frames after $frames, no time passing',
          );
          await screen.screen.then?.call(tester);
          await tester.pump();
          expect(tester.binding.hasScheduledFrame, isFalse);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('the control: with motion on, a waiting mark keeps asking for '
        'frames', (tester) async {
      await pumpSnakesScreen(
        tester,
        'play_their_roll',
        named['snakes']!['play_their_roll']!.screen,
        reduceMotion: false,
      );
      expect(find.byType(GameWaitingMark), findsOneWidget);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isTrue);
    });

    test('every game was measured', () => expectMetEveryGame('still'));
  });

  for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
    testWidgets('a landing page at text 2.0 on 320x568 scrolls to its last '
        'More games card with nothing cut${fitThemeSuffix(themeName, theme)}', (
      tester,
    ) async {
      final screen = _hub(
        partnerName: longName,
        home: const GameLandingPage(gameType: 'this_or_that'),
      );
      await pumpGameScreen(
        tester,
        (
          build: screen.build,
          overrides:
              () => [
                ...screen.overrides(),
                gamePlayStatsProvider.overrideWith(
                  (ref, gameType) async => GamePlayStats(
                    played: 12,
                    lastPlayed: DateTime(2026, 12, 5),
                  ),
                ),
              ],
          then: null,
        ),
        size: small,
        textScale: 2,
        theme: theme,
      );
      expect(tester.takeException(), isNull);
      expect(find.text(GameStrings.playedTimes(12)), findsOneWidget);

      final last = find.byKey(
        const ValueKey('game-landing-more-snakes_and_ladders'),
      );
      await tester.scrollUntilVisible(
        last,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final screenRect = (Offset.zero & small).inflate(0.5);
      final card = tester.getRect(last);
      expect(screenRect.contains(card.topLeft), isTrue, reason: '$card');
      expect(screenRect.contains(card.bottomRight), isTrue, reason: '$card');
      for (final words in find
          .descendant(of: last, matching: find.byType(RichText))
          .evaluate()) {
        final box = tester.getRect(find.byElementPredicate((e) => e == words));
        expect(
          card.inflate(0.5).contains(box.topLeft) &&
              card.inflate(0.5).contains(box.bottomRight),
          isTrue,
          reason: 'a name is cut off',
        );
      }
    });
  }
}

/// The most frames a screen under reduce motion may ask for after it is
/// mounted, with no time passing, before nothing is scheduled. Measured on
/// the code as it is, over every screen of the lists (167): 1 for a screen
/// drawn at once (30); 2 for a page with one read (29); 3 for a game read
/// through its gate (94); 4 for a tutorial whose coach finds its target the
/// frame after, a 36 Questions completion and a Truth or Dare turn read
/// with its rounds (10); 5 for 36 Questions' tutorial and Truth or Dare's
/// result and end, read with their rounds, members and name (4). No more:
/// an animation running under reduce motion asks for a frame on every pump,
/// so it passes this bound whatever its length.
const int _stillBound = 5;

/// One screen of the lists: what it is, the game's colours its words are
/// judged on, what the device remembers, and whether it is judged in
/// motion (Snakes and Ladders' moves caught part-way).
class _Screen {
  const _Screen(
    this.screen, {
    required this.theme,
    this.stored = const {},
    this.moving = false,
  });

  final GameShellScreen screen;
  final GameTheme theme;
  final Map<String, Object> stored;
  final bool moving;
}

/// Pumps [screen] on [size]: settled under reduce motion, unless it is
/// judged in motion -- then as Snakes and Ladders pumps its moves.
Future<void> _pump(
  WidgetTester tester,
  String name,
  _Screen screen, {
  Size size = phone,
  ThemeData? theme,
}) async {
  if (screen.moving) {
    await pumpSnakesScreen(
      tester,
      name,
      screen.screen,
      size: size,
      theme: theme,
    );
    return;
  }
  useSurface(tester, size);
  await tester.pumpWidget(
    gameHost(
      screen.screen.build(),
      prefs: await testPrefs(screen.stored),
      reduceMotion: true,
      overrides: screen.screen.overrides(),
      theme: theme,
    ),
  );
  await tester.pumpAndSettle();
  await screen.screen.then?.call(tester);
}

/// Start, the partner having started, End hunt asked and answered, the end
/// still on its way: Start with the end being sent.
GameShellScreen _wordHuntEnding(String? partnerName) {
  // Never answered: the end stays on its way for the test's life.
  final ending = Completer<void>();
  return wordHuntRouterScreen(
    const WordHuntFacts(partnerStarted: true),
    partnerName: partnerName,
    arrange: (gateway) => gateway.holdNext('declineSession', ending),
    then: (tester, gateway) async {
      await _openSupport(tester);
      await tester.tap(_inSheet(WordHuntStrings.endThisHunt(en)));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(WordHuntStrings.endHunt(en)),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(gateway.count('declineSession'), 1);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.bySemanticsLabel(GameStrings.working), findsOneWidget);
    },
  );
}

/// [label] in the open settings sheet.
Finder _inSheet(String label) => find.descendant(
  of: find.byType(GameSettingsSheet),
  matching: find.text(label),
);

/// Opens the gear's sheet and its Support tab.
Future<void> _openSupport(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel(GameStrings.settings));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.bySemanticsLabel(GameStrings.support));
  await tester.pumpAndSettle();
  await tester.tap(find.bySemanticsLabel(GameStrings.support));
  await tester.pumpAndSettle();
}

/// [base] with its gear's sheet open at Support, its Leave row reading
/// [label].
GameShellScreen _atSupport(GameShellScreen base, String label) => (
  build: base.build,
  overrides: base.overrides,
  then: (tester) async {
    await base.then?.call(tester);
    await _openSupport(tester);
    expect(_inSheet(label), findsOneWidget);
    expect(_inSheet(GameStrings.howToPlay), findsOneWidget);
  },
);

/// The platform's screens: each game's settings sheet at Support, the hub
/// and a landing page as the only route, the hub's In play rows, and a
/// landing page whose button says Open game.
Map<String, _Screen> _platformScreens(String? partnerName) {
  final hold = Completer<void>();
  return {
    'sheet_snakes': _Screen(
      _atSupport(
        snakesPlayScreens(
          partnerName: partnerName,
          loadingHold: hold,
        )['play_my_roll']!,
        SnakesStrings.endThisGame(en),
      ),
      theme: snakesTheme,
    ),
    'sheet_word_hunt_start': _Screen(
      _atSupport(
        wordHuntPlayScreens(
          partnerName: partnerName,
          loadingHold: hold,
        )['start']!,
        WordHuntStrings.endThisHunt(en),
      ),
      theme: wordHuntTheme,
    ),
    'sheet_word_hunt_hunt': _Screen(
      _atSupport(
        wordHuntPlayScreens(
          partnerName: partnerName,
          loadingHold: hold,
        )['hunt']!,
        WordHuntStrings.stopLooking(en),
      ),
      theme: wordHuntTheme,
    ),
    'sheet_thirty_six': _Screen(
      _atSupport(
        thirtySixPlayScreens(
          partnerName: partnerName,
          loadingHold: hold,
        )['question_empty']!,
        thirtySixEndJourneyLabel(en),
      ),
      theme: thirtySixTheme,
    ),
    'sheet_truth_or_dare': _Screen(
      _atSupport(
        truthOrDarePlayScreens(partnerName: partnerName)['partner_up']!,
        GameStrings.leaveGame,
      ),
      theme: truthOrDareTheme,
    ),
    'hub_only_route': _Screen(_hub(partnerName: partnerName), theme: _hubTheme),
    'hub_rows_with_and_without_a_line': _Screen(
      _hub(
        partnerName: partnerName,
        rows: [
          {'id': 's1', 'game_type': 'truth_or_dare', 'initiator_id': 'user-a'},
          {'id': 's2', 'game_type': 'this_or_that', 'initiator_id': 'user-a'},
        ],
        cards: {
          // The server names the viewer: "Your turn" under its name.
          's1': _card('truth_or_dare', turn: 'user-a'),
          // Both have picked: the server names nobody, and the row says
          // nothing under its name.
          's2': _card('this_or_that', viewer: true, partner: true),
        },
        then: (tester) async {
          expect(find.text(GameStrings.continuePlaying), findsOneWidget);
          expect(find.text(GameStrings.yourTurn), findsOneWidget);
          expect(find.textContaining('Waiting'), findsNothing);
          expect(find.text(GameStrings.openGame), findsNothing);
        },
      ),
      theme: _hubTheme,
    ),
    'landing_only_route': _Screen(
      _hub(
        partnerName: partnerName,
        home: const GameLandingPage(gameType: 'this_or_that'),
        then: (tester) async {
          expect(
            find.widgetWithText(GamePrimaryButton, 'Play'),
            findsOneWidget,
          );
        },
      ),
      theme: thisOrThatTheme,
    ),
    'landing_open_game': _Screen(
      _hub(
        partnerName: partnerName,
        home: const GameLandingPage(gameType: 'this_or_that'),
        session: tot.thisOrThatSession(),
        cards: {'s1': _card('this_or_that', viewer: true, partner: true)},
        then: (tester) async {
          final open = tester.widget<GamePrimaryButton>(
            find.widgetWithText(GamePrimaryButton, GameStrings.openGame),
          );
          expect(open.onTap, isNotNull);
          expect(find.textContaining('Waiting'), findsNothing);
        },
      ),
      theme: thisOrThatTheme,
    ),
  };
}

/// The hub's own colours: the ground.
const GameTheme _hubTheme = GameTheme(primary: GameTheme.ground);

/// A game in progress, round 3 of 10, where the server stands.
GameCardState _card(
  String gameType, {
  String? turn,
  bool? viewer,
  bool? partner,
}) => GameCardState(
  gameType: gameType,
  status: 'active',
  currentTurnUserId: turn,
  winnerUserId: null,
  currentRound: 3,
  totalRounds: 10,
  viewerAnswered: viewer,
  partnerAnswered: partner,
);

/// [home] (the hub by default) over what the hub and the landing pages
/// read: [rows] the games in progress, [cards] where each stands, [session]
/// This or That's game.
GameShellScreen _hub({
  required String? partnerName,
  Widget home = const GamesHubScreen(),
  List<Map<String, dynamic>> rows = const [],
  Map<String, GameCardState?> cards = const {},
  ThisOrThatSession? session,
  Future<void> Function(WidgetTester tester)? then,
}) => (
  build: () => home,
  overrides:
      () => [
        hub.currentUserIdProvider.overrideWithValue('user-a'),
        currentUserIdProvider.overrideWithValue('user-a'),
        hub.activeGamesProvider.overrideWith((ref) async => rows),
        hub.recentGamesProvider.overrideWith((ref) async => const []),
        hub.gameSessionEventsProvider.overrideWith(
          (ref) => const Stream<void>.empty(),
        ),
        gameCardProvider.overrideWith((ref, id) => Stream.value(cards[id])),
        gamePartnerNameProvider.overrideWith((ref) async => partnerName),
        activeThisOrThatSessionProvider.overrideWith((ref) => session),
        relationshipMembersProvider.overrideWith(
          (ref, id) async => (userA: 'user-a', userB: 'user-b'),
        ),
        sessionRoundsProvider.overrideWith(
          (ref, id) async => const <GameRound>[],
        ),
      ],
  then: then,
);
