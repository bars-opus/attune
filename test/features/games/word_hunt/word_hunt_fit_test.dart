import 'dart:async';
import 'dart:ui' as ui;

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_game_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_sample.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_tile_board.dart';
import 'package:attune/features/games/word_hunt/word_hunt_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/fit.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/ink_on_ground.dart';
import '../platform/support/ink_where_it_sits.dart';
import '../platform/support/shell_screen.dart';
import 'support/shell_screens.dart';
import 'support/word_hunt_fakes.dart';
import '../support/en.dart';

/// Every Word Hunt screen a player can reach, through the real router: the
/// list of them, derived; the fit of what no other test fits; readability
/// on every one; and the unknown partner on every one that names them.
///
/// The largest text a Word Hunt screen can receive is 1.0: its routes are
/// Games routes, which the root clamps to 1.0, and its dialogs and sheets
/// take the scale of the Games page below them. So 1.0 is the scale the
/// fit is proven at; 1.3 is run as a margin.
///
/// Fitted elsewhere, and not again here: the invitation's two faces
/// (word_hunt_invitation_test, 'how it reads and fits'); Start and its
/// tutorial on every step (word_hunt_start_test); the hunt with a failure
/// line, the board whole, square and Stop looking under it
/// (word_hunt_hunt_test); the wait and the result, its board reached by
/// scrolling (word_hunt_wait_result_test). Each at 320x568 and 360x640,
/// both themes, text 1.0 and 1.3, with "Bartholomew-James".
void main() {
  setUpAll(loadGameTestFonts);

  const longName = 'Bartholomew-James';
  const small = Size(320, 568);
  const compact = Size(360, 640);

  Finder primary(String label) => find.widgetWithText(GamePrimaryButton, label);
  Finder secondary(String label) =>
      find.widgetWithText(GameSecondaryButton, label);

  group('the list of screens', () {
    // The loading screens' reads wait on this, made and kept here.
    final screens = wordHuntPlayScreens(loadingHold: Completer<void>());

    test('every screen the brief names is in it, and no other', () {
      expect(screens, isNotEmpty);
      expect(
        screens.keys.toSet(),
        equals({
          // The gate: loading, sign-in and the error.
          'loading', 'sign_in', 'error',
          // The router's own, and the route with no session that failed.
          'not_found', 'ended_unplayed', 'not_set_up', 'no_session_error',
          // Each invitation, and with each failure line.
          'invitation', 'invitation_sent', 'invitation_join_failed',
          'invitation_not_now_failed', 'invitation_cancel_failed',
          // Start, with the tutorial, and with a failure line.
          'start', 'start_tutorial', 'start_failed',
          // The hunt plain, mid-drag, a miss, a failed guess, the last
          // minute, zero, Stop looking failed (and at zero), its question.
          'hunt', 'hunt_drag', 'hunt_miss', 'hunt_guess_failed',
          'hunt_last_minute', 'hunt_zero', 'hunt_stop_failed',
          'hunt_stop_failed_zero', 'hunt_stop_dialog',
          // The wait found, not found, and timed out.
          'wait_found', 'wait_not_found', 'wait_timed_out',
          // The result for each headline, the level line, no board, a
          // partner who did not play, a failed Play again.
          'result_together', 'result_you', 'result_partner', 'result_nobody',
          'result_within_a_second', 'result_never_started',
          'result_partner_absent', 'result_play_again_failed',
          // The landing page in each of its states.
          'landing_loading', 'landing_fresh', 'landing_invited',
          'landing_your_turn', 'landing_waiting', 'landing_finished',
          // Past games with rows, empty and failed.
          'past_games', 'past_games_empty', 'past_games_failed',
        }),
      );
    });

    /// What each step's screen says, word for word.
    final stepSays = <WordHuntStepKind, String>{
      WordHuntStepKind.notFound: WordHuntStrings.notFoundTitle(en),
      WordHuntStepKind.invitationSent: WordHuntStrings.sentTitle(en, 'Ama'),
      WordHuntStepKind.invitation: WordHuntStrings.invitationTitle(en, 'Ama'),
      WordHuntStepKind.endedUnplayed: WordHuntStrings.endedTitle(en),
      WordHuntStepKind.start: WordHuntStrings.startTitle(en, wordHuntWord.length),
      WordHuntStepKind.notSetUp: WordHuntStrings.notSetUpTitle(en),
      WordHuntStepKind.hunt: WordHuntStrings.stopLooking(en),
      WordHuntStepKind.waiting: WordHuntStrings.waitLine(en, 'Ama'),
      WordHuntStepKind.result: WordHuntStrings.headlineTogether(en, 'Ama'),
    };

    test('every step of a hunt names a screen in it', () {
      expect(stepSays.keys.toSet(), WordHuntStepKind.values.toSet());
      expect(WordHuntStepKind.values, isNotEmpty);
      for (final kind in WordHuntStepKind.values) {
        final name = wordHuntStepScreens[kind];
        expect(name, isNotNull, reason: '${kind.name} has no screen');
        expect(screens.keys, contains(name), reason: kind.name);
      }
    });

    for (final kind in WordHuntStepKind.values) {
      testWidgets('the ${kind.name} step is what its screen shows', (
        tester,
      ) async {
        final screen = screens[wordHuntStepScreens[kind]];
        expect(screen, isNotNull, reason: '${kind.name} has no screen');
        await pumpGameScreen(tester, screen!);

        // The step the router works out for itself, and the screen it
        // draws for that step.
        final on = wordHuntStepOn(tester);
        expect(on.kind, kind);
        expect(on.reading, isNotNull);
        final drawn =
            wordHuntStepScreen(l: en, kind,
              on.reading!,
              onBack: () {},
              onStopLooking: () {},
            ).runtimeType;
        expect(
          find.descendant(
            of: find.byType(WordHuntGameScreen),
            matching: find.byWidgetPredicate((w) => w.runtimeType == drawn),
          ),
          findsOneWidget,
        );
        // And it says what that step says: two steps drawn on one kind
        // of screen (the router's own) are told apart by their words.
        expect(find.text(stepSays[kind]!), findsOneWidget, reason: kind.name);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('what no other test fits fits a small phone, its buttons in reach', () {
    final join = primary(WordHuntStrings.join(en));
    final notNow = secondary(WordHuntStrings.notNow(en));
    final cancel = secondary(WordHuntStrings.cancelInvitation(en));
    final start = primary(WordHuntStrings.start(en));

    /// Each screen; what is pinned under it (the failure line, then its
    /// buttons), in order; and the first thing of its own above them.
    final cases =
        <String, ({GameShellScreen screen, List<Finder> pinned, Finder lead})>{
          'invitation_join_failed': (
            screen:
                wordHuntInvitationScreens(
                  partnerName: longName,
                )['invitation_join_failed']!,
            pinned: [find.text(WordHuntStrings.joinFailed(en)), join, notNow],
            lead: find.byKey(const ValueKey('game-invite-status')),
          ),
          'invitation_not_now_failed': (
            screen:
                wordHuntInvitationScreens(
                  partnerName: longName,
                )['invitation_not_now_failed']!,
            pinned: [find.text(GameStrings.notThrough), join, notNow],
            lead: find.byKey(const ValueKey('game-invite-status')),
          ),
          'invitation_cancel_failed': (
            screen:
                wordHuntInvitationScreens(
                  partnerName: longName,
                )['invitation_cancel_failed']!,
            pinned: [find.text(GameStrings.notThrough), cancel],
            lead: find.byKey(const ValueKey('game-invite-status')),
          ),
          'start_failed': (
            screen: wordHuntStartFailed(partnerName: longName),
            pinned: [find.text(WordHuntStrings.startFailed(en)), start],
            lead: find.text(WordHuntStrings.startTitle(en, wordHuntWord.length)),
          ),
        };

    test('every case is fitted', () {
      expect(cases, isNotEmpty);
      expect(fitThemes, isNotEmpty);
    });

    /// Breaks only at 1.3, the margin, which no Word Hunt screen can get
    /// today: skipped, with what breaks in the test's name. None today.
    const marginOnly = <String, String>{};

    for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
      for (final (surface, surfaceName) in [
        (small, '320x568'),
        (compact, '360x640'),
      ]) {
        for (final textScale in [1.0, 1.3]) {
          final margin = textScale > 1;
          final where =
              '$surfaceName at text ${textScale}x'
              '${margin ? ' (margin)' : ''}'
              '${fitThemeSuffix(themeName, theme)}';
          for (final MapEntry(key: name, value: fit) in cases.entries) {
            final breaks = margin ? marginOnly['$name@$surfaceName'] : null;
            testWidgets('$name fits $where'
                '${breaks == null ? '' : ' -- skipped, breaks: $breaks'}', (
              tester,
            ) async {
              await pumpGameScreen(
                tester,
                fit.screen,
                size: surface,
                textScale: textScale,
                theme: theme,
              );
              // Start names the word's length, not the partner.
              if (name != 'start_failed') {
                expect(find.textContaining(longName), findsWidgets);
              }
              expectFits(
                tester,
                surface: surface,
                pinned: fit.pinned,
                lead: fit.lead,
              );
              // Start's sample whole above the failure line.
              if (name == 'start_failed') {
                final sample = tester.getRect(find.byType(WordHuntSample));
                expect(sample.top, greaterThanOrEqualTo(0));
                expect(
                  sample.bottom,
                  lessThanOrEqualTo(tester.getRect(fit.pinned.first).top),
                );
              }
              expect(tester.takeException(), isNull);
            }, skip: breaks != null);
          }

          testWidgets('the result with a failed Play again at $where: the '
              'line is brought into view, above the buttons', (tester) async {
            await pumpGameScreen(
              tester,
              wordHuntPlayAgainFailed(partnerName: longName),
              size: surface,
              textScale: textScale,
              theme: theme,
            );
            final line = find.text(GameStrings.couldNotStart);
            expect(line, findsOneWidget);
            final scrollable = find.descendant(
              of: find.byType(GameCompleteScreen),
              matching: find.byType(Scrollable),
            );
            expect(scrollable, findsOneWidget);
            final view = tester.getRect(scrollable);
            final rect = tester.getRect(line);
            expect(view.contains(rect.topLeft), isTrue, reason: '$rect');
            expect(
              view.contains(rect.bottomRight - const Offset(0.1, 0.1)),
              isTrue,
              reason: '$rect in $view',
            );
            final playAgain = primary(GameStrings.playAgain);
            expect(
              rect.bottom,
              lessThanOrEqualTo(tester.getRect(playAgain).top),
            );
            expectFits(
              tester,
              surface: surface,
              pinned: [playAgain, secondary(GameStrings.backToGames)],
              lead: line,
            );
          });

          testWidgets('the landing page\'s longest button and caption fit '
              '$where: each whole on screen as the page scrolls, every word '
              'drawn', (tester) async {
            await pumpGameScreen(
              tester,
              wordHuntLandingWaiting(partnerName: longName),
              size: surface,
              textScale: textScale,
              theme: theme,
            );
            expect(tester.takeException(), isNull);
            final label = GameStrings.waitingFor(longName);
            final caption = find.text(
              WordHuntStrings.captionNotFound(en).toUpperCase(),
            );
            final screen = Offset.zero & surface;
            // The page is one list, nothing pinned: each is scrolled to.
            for (final (what, finder) in [
              ('the button', primary(label)),
              ('the button\'s words', find.text(label)),
              ('the caption', caption),
            ]) {
              await wordHuntLandingShows(tester, finder);
              final rect = tester.getRect(finder);
              expect(
                screen.contains(rect.topLeft) &&
                    screen.contains(rect.bottomRight - const Offset(0.1, 0.1)),
                isTrue,
                reason: '$what is off screen ($rect)',
              );
              if (what == 'the button') continue;
              // Every word drawn: nothing cut by a line limit, nothing
              // wider than the column.
              final paragraph = tester.renderObject<RenderParagraph>(
                find.descendant(of: finder, matching: find.byType(RichText)),
              );
              expect(paragraph.didExceedMaxLines, isFalse, reason: what);
              expect(
                paragraph.size.width,
                lessThanOrEqualTo(surface.width - 48 + 0.5),
                reason: what,
              );
            }
            // The words inside the button.
            final button = tester.getRect(primary(label));
            final words = tester.getRect(find.text(label));
            expect(button.inflate(0.5).contains(words.topLeft), isTrue);
            expect(button.inflate(0.5).contains(words.bottomRight), isTrue);
            expect(tester.takeException(), isNull);
          });

          testWidgets('Past games with 20 rows fits $where: the title on '
              'screen, the last row reached by scrolling', (tester) async {
            await pumpGameScreen(
              tester,
              wordHuntPastGamesScreen(rows: 20),
              size: surface,
              textScale: textScale,
              theme: theme,
            );
            expect(tester.takeException(), isNull);
            final sheet = tester.getRect(find.byType(BottomSheet));
            final screen = Offset.zero & surface;
            expect(screen.contains(sheet.topLeft), isTrue, reason: '$sheet');
            final title = tester.getRect(
              find.descendant(
                of: find.byType(BottomSheet),
                matching: find.text(WordHuntStrings.pastGames(en)),
              ),
            );
            expect(sheet.contains(title.topLeft), isTrue);
            expect(title.bottom, lessThanOrEqualTo(surface.height));
            final list = find.descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(Scrollable),
            );
            expect(list, findsOneWidget);
            final rows = find.descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(InkWell),
            );
            expect(rows, findsWidgets);
            final state = tester.state<ScrollableState>(list);
            // Twenty rows do not fit: the list scrolls, under the title.
            expect(state.position.maxScrollExtent, greaterThan(0));
            state.position.jumpTo(state.position.maxScrollExtent);
            await tester.pumpAndSettle();
            final view = tester.getRect(list);
            expect(view.top, greaterThanOrEqualTo(title.bottom));
            expect(view.bottom, lessThanOrEqualTo(surface.height + 0.5));
            final last = tester.getRect(rows.last);
            expect(last.bottom, lessThanOrEqualTo(view.bottom + 0.5));
            expect(last.top, greaterThanOrEqualTo(view.top - 0.5));
            expect(tester.takeException(), isNull);
          });
        }
      }
    }

    for (final textScale in [1.0, 1.3]) {
      testWidgets('the board\'s letters do not scale with text (at '
          '${textScale}x)', (tester) async {
        await pumpGameScreen(
          tester,
          wordHuntHuntScreens()['hunt']!,
          size: small,
          textScale: textScale,
        );
        final side = tester.getSize(find.byType(WordHuntTileBoard)).width;
        final metrics = WordHuntTileMetrics(side / 10);
        final painted = _letters(tester);
        expect(painted, hasLength(100));
        // A letter of height 1.0 is as tall as its size, whatever the text
        // size of the phone.
        for (final height in painted) {
          expect(height, closeTo(metrics.letterSize, 0.5));
        }
      });
    }
  });

  group('everything written can be read where it sits, on every screen', () {
    final lightApps = <String, ThemeData>{
      'ThemeData.light()': ThemeData.light(),
      'AppTheme.lightTheme': AppTheme.lightTheme,
    };
    // The loading screens' reads wait on this, made and kept here.
    final screens = wordHuntPlayScreens(loadingHold: Completer<void>());
    test('every screen a player can reach is judged', () {
      expect(screens, isNotEmpty);
      expect(lightApps, isNotEmpty);
    });

    for (final (themeName, theme, name, screen) in [
      for (final themed in lightApps.entries)
        for (final screen in screens.entries)
          (themed.key, themed.value, screen.key, screen.value),
    ]) {
      testWidgets('$name, in a light app (under $themeName)', (tester) async {
        await pumpGameScreen(tester, screen, theme: theme);

        // A primary button that takes no tap (Waiting for Ama on the
        // landing page; one that is busy) is dimmed on purpose: its label
        // is held to 3:1, judged by the button it is drawn in. The control:
        // those buttons are inactive exactly there.
        final inactive = inactivePrimaryLabels(tester);
        if (name == 'landing_waiting') {
          expect(inactive, contains(GameStrings.waitingFor('Ama')));
        }
        if (name == 'landing_finished') {
          expect(inactive, isNot(contains(GameStrings.playAgain)));
        }

        // Every scrolling body is judged again down to its end.
        final ink = await inkDownToTheEnd(
          tester,
          theme: wordHuntTheme,
          inactiveAtThree: true,
        );
        // Loading writes nothing: its mark alone, and no word to judge.
        // Every other screen has words, and they are judged.
        if (name == 'loading') {
          expect(find.byType(GameWaitingMark), findsOneWidget);
          expect(ink, isEmpty);
        } else {
          expect(ink, isNotEmpty);
        }
        // The control for the hunt: the clock's caption, on the green, is
        // among what is judged.
        if (name == 'hunt') {
          expect(
            ink.map((piece) => piece.text),
            contains(WordHuntStrings.time(en)),
          );
        }
        // The control: the top of the body is on the green, where the
        // ground's contrast would not hold.
        expect(
          gameBackdropAt(wordHuntTheme, 0, phone.height).computeLuminance(),
          greaterThan(GameTheme.ground.computeLuminance() * 10),
        );
        expect(inkBelowItsBar(ink), isEmpty);

        // What is open over the screen, in the game's dark theme.
        if (name == 'hunt_stop_dialog') {
          expectDialogReadable(tester, [
            WordHuntStrings.stopTitle(en),
            WordHuntStrings.stopBody(en, 'Ama'),
            WordHuntStrings.keepLooking(en),
            WordHuntStrings.stopLooking(en),
          ]);
        }
        if (name.startsWith('past_games')) {
          _expectSheetReadable(tester);
        }
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('an unknown partner is "your partner" on every screen that names '
      'them', () {
    // The loading screens' reads wait on this, made and kept here.
    final hold = Completer<void>();
    final named = wordHuntPlayScreens(loadingHold: hold);
    final unnamed = wordHuntPlayScreens(partnerName: null, loadingHold: hold);

    /// The name, as a word, in any case: a caption is in capitals.
    final ama = RegExp(r'\bama\b', caseSensitive: false);

    /// The screens that name the partner.
    const naming = {
      'invitation',
      'invitation_sent',
      'invitation_join_failed',
      'invitation_not_now_failed',
      'invitation_cancel_failed',
      'hunt_stop_dialog',
      'wait_found',
      'wait_not_found',
      'wait_timed_out',
      'result_together',
      'result_you',
      'result_partner',
      'result_nobody',
      'result_within_a_second',
      'result_never_started',
      'result_partner_absent',
      'result_play_again_failed',
      'landing_invited',
      'landing_waiting',
    };

    test('the screens that name the partner are screens of the list', () {
      expect(naming, isNotEmpty);
      expect(named.keys, containsAll(naming));
      expect(unnamed.keys.toSet(), named.keys.toSet());
    });

    // The control, and the list's completeness: with a name, exactly the
    // screens above show it.
    for (final MapEntry(key: name, value: screen) in named.entries) {
      testWidgets('$name ${naming.contains(name) ? 'names' : 'does not name'} '
          'Ama', (tester) async {
        await pumpGameScreen(tester, screen);
        expect(
          find.textContaining(ama),
          naming.contains(name) ? findsWidgets : findsNothing,
        );
      });
    }

    for (final name in naming) {
      testWidgets('$name with no name says your partner', (tester) async {
        final screen = unnamed[name];
        expect(screen, isNotNull);
        await pumpGameScreen(tester, screen!);
        expect(
          find.textContaining(RegExp('your partner', caseSensitive: false)),
          findsWidgets,
        );
        expect(find.textContaining(ama), findsNothing);
        expect(find.textContaining('Partner'), findsNothing);
        expect(
          find.textContaining(RegExp(r'\bboth\b', caseSensitive: false)),
          findsNothing,
        );
        expect(find.textContaining('null'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  });
  group('End hunt on Start fits and reads', () {
    final start = primary(WordHuntStrings.start(en));
    Finder inDialog(String text) =>
        find.descendant(of: find.byType(AlertDialog), matching: find.text(text));

    test('it is fitted under every theme', () => expect(fitThemes, isNotEmpty));

    for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
      for (final (surface, surfaceName) in [
        (small, '320x568'),
        (compact, '360x640'),
      ]) {
        final where = '$surfaceName${fitThemeSuffix(themeName, theme)}';

        testWidgets('Start with the could-not-be-ended line fits, and the line '
            'is on screen ($where)', (tester) async {
          await pumpGameScreen(
            tester,
            wordHuntEndHunt(confirm: true, partnerName: longName),
            size: surface,
            theme: theme,
          );
          final line = find.text(WordHuntStrings.endRefused(en));
          expect(line, findsOneWidget);
          expect(find.text(GameStrings.notThrough), findsNothing);
          expectFits(
            tester,
            surface: surface,
            pinned: [line, start],
            lead: find.text(WordHuntStrings.startTitle(en, wordHuntWord.length)),
          );
          // The line whole on screen, above Start, never below the fold.
          final rect = tester.getRect(line);
          expect(rect.top, greaterThanOrEqualTo(0));
          expect(rect.bottom, lessThanOrEqualTo(tester.getRect(start).top));
          expect(tester.getRect(start).bottom, lessThanOrEqualTo(surface.height));
          // The sample whole above it.
          final sample = tester.getRect(find.byType(WordHuntSample));
          expect(sample.top, greaterThanOrEqualTo(0));
          expect(sample.bottom, lessThanOrEqualTo(rect.top));
          expect(tester.takeException(), isNull);
        });

        testWidgets('the End this hunt question is readable on the dark '
            'ground, and fits ($where)', (tester) async {
          await pumpGameScreen(
            tester,
            wordHuntEndHunt(confirm: false, partnerName: longName),
            size: surface,
            theme: theme,
          );
          final message = WordHuntStrings.endHuntBody(en, longName);
          expect(find.text(message), findsOneWidget);
          expectDialogReadable(tester, [
            WordHuntStrings.endHuntTitle(en),
            message,
            WordHuntStrings.keepHunt(en),
            WordHuntStrings.endHunt(en),
          ]);
          final dialog = tester.getRect(find.byType(Dialog));
          expect((Offset.zero & surface).contains(dialog.topLeft), isTrue);
          expect(dialog.bottom, lessThanOrEqualTo(surface.height));
          for (final words in [
            WordHuntStrings.endHuntTitle(en),
            message,
            WordHuntStrings.keepHunt(en),
            WordHuntStrings.endHunt(en),
          ]) {
            final rect = tester.getRect(inDialog(words));
            expect(dialog.contains(rect.topLeft), isTrue, reason: words);
            expect(
              dialog.contains(rect.bottomRight - const Offset(0.1, 0.1)),
              isTrue,
              reason: words,
            );
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}

/// The heights of the letters the board paints, one per tile.
List<double> _letters(WidgetTester tester) {
  final paints = find.descendant(
    of: find.byType(WordHuntTileBoard),
    matching: find.byType(CustomPaint),
  );
  final canvas = _LetterCanvas();
  for (final paint in tester.widgetList<CustomPaint>(paints)) {
    final painter = paint.painter;
    if (painter == null) continue;
    painter.paint(canvas, tester.getSize(find.byWidget(paint)));
  }
  return canvas.heights;
}

/// Records each paragraph's height; anything else is ignored.
class _LetterCanvas implements Canvas {
  final List<double> heights = [];

  @override
  void drawParagraph(ui.Paragraph paragraph, Offset offset) =>
      heights.add(paragraph.height);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// The Past games sheet is in the game's dark theme, on the ground, and
/// every word written on it reaches 4.5:1 there: as `expectDialogReadable`
/// holds a dialog, for a bottom sheet.
void _expectSheetReadable(WidgetTester tester) {
  final sheet = find.byType(BottomSheet);
  expect(sheet, findsOneWidget);
  final title = find.descendant(
    of: sheet,
    matching: find.text(WordHuntStrings.pastGames(en)),
  );
  expect(Theme.of(tester.element(title)).brightness, Brightness.dark);
  final surface =
      tester
          .widgetList<Material>(
            find.descendant(of: sheet, matching: find.byType(Material)),
          )
          .firstWhere((material) => material.type != MaterialType.transparency)
          .color!;
  expect(surface, GameTheme.ground);
  final ink = inkOnGround(tester, of: sheet);
  expect(ink.map((piece) => piece.text), contains(WordHuntStrings.pastGames(en)));
  expect([
    for (final piece in ink)
      if (piece.contrast < 4.5) piece.text,
  ], isEmpty);
}
