import 'dart:async';
import 'dart:ui' as ui;

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_content_width.dart';
import 'package:attune/features/games/platform/shell/game_message.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/screens/snakes_game_screen.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_die_tile.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_tile_board.dart';
import 'package:attune/features/games/snakes_and_ladders/snakes_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/fit.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/ink_on_ground.dart';
import '../platform/support/ink_where_it_sits.dart';
import '../platform/support/shell_screen.dart';
import 'support/shell_screens.dart';
import 'support/snakes_fakes.dart';
import '../support/en.dart';

/// Every Snakes and Ladders screen a player can reach, through the real
/// router: the list of them, derived; the fit of the screens a small phone
/// strains; readability on every one; the unknown partner on every one that
/// names them; and reduce motion on every one.
///
/// The largest text a Snakes and Ladders screen can receive is 1.0: its
/// routes are Games routes, which the root clamps to 1.0, and its dialogs
/// and sheets take the scale of the Games page below them. So 1.0 is the
/// scale the fit is proven at; 1.3 is run as a margin.
/// The most frames a screen under reduce motion may ask for after it is
/// mounted, with no time passing, before nothing is scheduled. Measured
/// on the code as it is: 1 for a screen drawn at once (sign-in, loading);
/// 2 for the landing page and the route with no session (its read, then
/// the reading drawn); 3 for a game read through the gate (the gate's
/// after-frame read, the reading drawn, the partner's name drawn); 4 for
/// the tutorial (the coach finds its target the frame after). No more: an
/// animation running under reduce motion asks for a frame on every pump,
/// so it passes this bound whatever its length.
const int _stillBound = 4;

void main() {
  setUpAll(loadGameTestFonts);

  const longName = 'Bartholomew-James';
  const small = Size(320, 568);
  const compact = Size(360, 640);

  Finder primary(String label) => find.widgetWithText(GamePrimaryButton, label);
  Finder secondary(String label) =>
      find.widgetWithText(GameSecondaryButton, label);
  Finder die() => find.byType(SnakesDieTile);
  Finder board() => find.byType(SnakesTileBoard);

  group('the list of screens', () {
    // The loading screens' reads wait on this, made and kept here.
    final screens = snakesPlayScreens(loadingHold: Completer<void>());

    test('every screen the brief names is in it, and no other', () {
      expect(screens, isNotEmpty);
      expect(
        screens.keys.toSet(),
        equals({
          // The gate: loading, sign-in, the error, and Try again busy.
          'loading', 'sign_in', 'error', 'error_retrying',
          // The router's own, and the route with no session that failed.
          'not_found', 'ended', 'ended_unplayed', 'no_session_error',
          // Each invitation; with each failure line; with its working ring.
          'invitation', 'invitation_sent', 'invitation_join_failed',
          'invitation_not_now_failed', 'invitation_cancel_failed',
          'invitation_working', 'invitation_sent_working',
          // The board: my roll, their roll, before any roll, from 94, the
          // longest sentence, mid-walk, mid-slide, a replay, a failed roll,
          // a game that cannot move, leaving, a failed leave, End this
          // game's question, the tutorial.
          'play_my_roll', 'play_their_roll', 'play_no_rolls', 'play_from_94',
          'play_longest', 'play_mid_walk', 'play_mid_slide', 'play_replay',
          'play_roll_failed', 'play_not_set_up', 'play_leaving',
          'play_leave_failed', 'leave_dialog', 'play_tutorial',
          // The result for each headline, and a failed Play again.
          'result_mine', 'result_theirs', 'result_over',
          'result_play_again_failed',
          // The landing page in each of its states.
          'landing_loading', 'landing_fresh', 'landing_invited',
          'landing_waiting', 'landing_your_turn', 'landing_their_roll',
          'landing_finished',
          // Past games with rows, empty and failed.
          'past_games', 'past_games_empty', 'past_games_failed',
        }),
      );
      expect(screens.keys, containsAll(snakesMovingScreens));
    });

    /// What each step's screen says, word for word.
    final stepSays = <SnakesStepKind, String>{
      SnakesStepKind.notFound: SnakesStrings.notFoundTitle(en),
      SnakesStepKind.invitationSent: SnakesStrings.sentTitle(en, 'Ama'),
      SnakesStepKind.invitation: SnakesStrings.invitationTitle(en, 'Ama'),
      SnakesStepKind.endedUnplayed: SnakesStrings.endedUnplayedTitle(en),
      SnakesStepKind.ended: SnakesStrings.endedTitle(en),
      SnakesStepKind.play: SnakesStrings.yourRoll(en),
      SnakesStepKind.result: SnakesStrings.headlineMine(en),
    };

    test('every step of a game names a screen in it', () {
      expect(SnakesStepKind.values, isNotEmpty);
      expect(stepSays.keys.toSet(), SnakesStepKind.values.toSet());
      for (final kind in SnakesStepKind.values) {
        final name = snakesStepScreens[kind];
        expect(name, isNotNull, reason: '${kind.name} has no screen');
        expect(screens.keys, contains(name), reason: kind.name);
      }
    });

    for (final kind in SnakesStepKind.values) {
      testWidgets('the ${kind.name} step is what its screen shows', (
        tester,
      ) async {
        final name = snakesStepScreens[kind];
        final screen = screens[name];
        expect(screen, isNotNull, reason: '${kind.name} has no screen');
        await pumpSnakesScreen(tester, name!, screen!);

        // The step the router works out for itself, and the screen it
        // draws for that step.
        final on = snakesStepOn(tester);
        expect(on.kind, kind);
        expect(on.reading, isNotNull);
        final drawn =
            snakesStepScreen(l: en, kind,
              on.reading!,
              partnerNameSettled: true,
              onBack: () {},
              onLeave: () {},
            ).runtimeType;
        expect(
          find.descendant(
            of: find.byType(SnakesGameScreen),
            matching: find.byWidgetPredicate((w) => w.runtimeType == drawn),
          ),
          findsOneWidget,
        );
        // And it says what that step says: steps drawn on one kind of
        // screen (the router's own) are told apart by their words.
        expect(find.text(stepSays[kind]!), findsOneWidget, reason: kind.name);
        expect(tester.takeException(), isNull);
      });
    }

    // Every screen of the list pumped once, and its own check run: a
    // screen listed and never pumped is not one of these.
    for (final MapEntry(key: name, value: screen) in screens.entries) {
      testWidgets('$name is pumped and comes to rest as it says', (
        tester,
      ) async {
        await pumpSnakesScreen(tester, name, screen);
        expect(tester.takeException(), isNull);
        if (snakesMovingScreens.contains(name)) {
          expect(snakesMoving(tester), isNotNull, reason: 'in motion');
          // To its end, then nothing is left running.
          await tester.pump(const Duration(seconds: 3));
          expect(snakesMoving(tester), isNull);
        }
      });
    }
  });

  group('what a small phone strains fits it, its controls in reach', () {
    final join = primary(SnakesStrings.join(en));
    final notNow = secondary(SnakesStrings.notNow(en));
    final cancel = secondary(SnakesStrings.cancelInvitation(en));
    final playAgain = primary(GameStrings.playAgain);
    final backToGames = secondary(GameStrings.backToGames);
    final backPrimary = primary(GameStrings.backToGames);
    final longest = SnakesStrings.movedBouncedSlid(en, 
      SnakesStrings.who(en, longName),
      6,
      75,
    );

    final invitations = snakesInvitationScreens(partnerName: longName);
    final boards = snakesBoardScreens(partnerName: longName);
    final results = snakesResultScreens(partnerName: longName);
    final router = snakesRouterScreens(partnerName: longName);

    /// Each screen; what is pinned under it, in order; the first thing of
    /// its own above them; and whether it is the board.
    final cases = <
      String,
      ({
        GameShellScreen screen,
        List<Finder> pinned,
        Finder lead,
        bool isBoard,
        bool names,
      })
    >{
      'invitation_join_failed': (
        screen: invitations['invitation_join_failed']!,
        pinned: [find.text(SnakesStrings.joinFailed(en)), join, notNow],
        lead: find.byKey(const ValueKey('game-invite-status')),
        isBoard: false,
        names: true,
      ),
      'invitation_not_now_failed': (
        screen: invitations['invitation_not_now_failed']!,
        pinned: [find.text(GameStrings.notThrough), join, notNow],
        lead: find.byKey(const ValueKey('game-invite-status')),
        isBoard: false,
        names: true,
      ),
      'invitation_cancel_failed': (
        screen: invitations['invitation_cancel_failed']!,
        pinned: [find.text(GameStrings.notThrough), cancel],
        lead: find.byKey(const ValueKey('game-invite-status')),
        isBoard: false,
        names: true,
      ),
      // On the play screen the die comes first, right under the board,
      // and what is said sits under it: a pull needs room below the die
      // (owner 2026-12-14).
      // Both tokens on the start: the opening of every game.
      'play_no_rolls': (
        screen: boards['play_no_rolls']!,
        pinned: [
          die(),
          find.text(SnakesStrings.readoutYou(en, 0)),
          find.text(SnakesStrings.noRollsYet(en)),
          find.text(SnakesStrings.yourRoll(en)),
        ],
        lead: board(),
        isBoard: true,
        names: true,
      ),
      'play_from_94': (
        screen: boards['play_from_94']!,
        pinned: [
          die(),
          find.text(SnakesStrings.readoutYou(en, 94)),
          find.text(SnakesStrings.noRollsYet(en)),
          find.text(SnakesStrings.yourRollExact(en, 6)),
        ],
        lead: board(),
        isBoard: true,
        names: true,
      ),
      'play_longest': (
        screen: boards['play_longest']!,
        pinned: [
          die(),
          find.text(SnakesStrings.readoutYou(en, 40)),
          find.text(longest),
          find.text(SnakesStrings.yourRoll(en)),
        ],
        lead: board(),
        isBoard: true,
        names: true,
      ),
      'play_roll_failed': (
        screen: boards['play_roll_failed']!,
        pinned: [
          die(),
          find.text(SnakesStrings.readoutYou(en, 3)),
          find.text(SnakesStrings.rollFailed(en)),
        ],
        lead: board(),
        isBoard: true,
        names: true,
      ),
      'play_tutorial': (
        screen: boards['play_tutorial']!,
        pinned: [die()],
        lead: board(),
        isBoard: true,
        names: true,
      ),
      'result_mine': (
        screen: results['result_mine']!,
        pinned: [playAgain, backToGames],
        lead: find.text(SnakesStrings.headlineMine(en)),
        isBoard: false,
        names: false,
      ),
      'result_theirs': (
        screen: results['result_theirs']!,
        pinned: [playAgain, backToGames],
        lead: find.text(SnakesStrings.headlineTheirs(en, longName)),
        isBoard: false,
        names: true,
      ),
      // Its body names both positions, and the partner.
      'ended': (
        screen: router['ended']!,
        pinned: [backPrimary],
        lead: find.byType(GameMessage),
        isBoard: false,
        names: true,
      ),
      'ended_unplayed': (
        screen: router['ended_unplayed']!,
        pinned: [backPrimary],
        lead: find.byType(GameMessage),
        isBoard: false,
        names: false,
      ),
      'not_found': (
        screen: router['not_found']!,
        pinned: [backPrimary],
        lead: find.byType(GameMessage),
        isBoard: false,
        names: false,
      ),
      'sign_in': (
        screen: router['sign_in']!,
        pinned: const [],
        lead: find.byType(GameMessage),
        isBoard: false,
        names: false,
      ),
      'error_retrying': (
        screen: router['error_retrying']!,
        pinned: [primary(GameStrings.tryAgain)],
        lead: find.byType(GameMessage),
        isBoard: false,
        names: false,
      ),
    };

    test('every case is fitted', () {
      expect(cases, isNotEmpty);
      expect(fitThemes, isNotEmpty);
      expect(cases.values.where((fit) => fit.isBoard), isNotEmpty);
    });

    /// Breaks only at 1.3, the margin, which no Snakes and Ladders screen
    /// can get today: skipped, with what breaks in the test's name.
    String? marginBreaks(String check, Size surface, double textScale) {
      if (textScale <= 1) return null;
      if (check == 'board' && surface == small) {
        return 'the board falls under 280 wide (about 205 px; numerals '
            'about 6 px tall), nothing overflows';
      }
      return null;
    }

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
            testWidgets('$name fits $where', (tester) async {
              await pumpSnakesScreen(
                tester,
                name,
                fit.screen,
                size: surface,
                textScale: textScale,
                theme: theme,
              );
              if (fit.names) {
                expect(find.textContaining(longName), findsWidgets);
              }
              expectFits(
                tester,
                surface: surface,
                pinned: fit.pinned,
                lead: fit.lead,
              );
              // Every word drawn, nothing cut by a line limit -- but the
              // partner's name on the board's one line, which gives way.
              final screen = Offset.zero & surface;
              for (final paragraph in tester.renderObjectList<RenderParagraph>(
                find.descendant(
                  of: find.byType(SnakesGameScreen),
                  matching: find.byType(RichText),
                ),
              )) {
                final text = paragraph.text.toPlainText();
                if (text == SnakesStrings.readoutPartnerName(en, longName)) {
                  continue;
                }
                // Words only: an icon is a glyph, not something to read.
                // (The tutorial's pointing hand sits half off the die's
                // corner and 6 px of it below a 568-high screen: noted in
                // the report, the platform's to place.)
                final isIcon = text.runes.every(
                  (rune) =>
                      (rune >= 0xE000 && rune <= 0xF8FF) || rune >= 0xF0000,
                );
                if (isIcon) continue;
                expect(paragraph.didExceedMaxLines, isFalse, reason: text);
                final rect =
                    paragraph.localToGlobal(Offset.zero) & paragraph.size;
                expect(
                  screen.inflate(0.5).contains(rect.topLeft) &&
                      screen.inflate(0.5).contains(rect.bottomRight),
                  isTrue,
                  reason: '"$text" off screen at $rect',
                );
              }
              if (name == 'play_tutorial') {
                final coach = tester.getRect(
                  find.text(SnakesStrings.coach(en).first),
                );
                expect(screen.contains(coach.topLeft), isTrue);
                expect(screen.inflate(0.5).contains(coach.bottomRight), isTrue);
              }
              expect(tester.takeException(), isNull);
            });

            if (!fit.isBoard) continue;
            final breaks = marginBreaks('board', surface, textScale);
            testWidgets('$name: the board is whole and square, its words and '
                'die below it, '
                '${breaks == null ? 'and at least 280 wide, ' : ''}$where', (
              tester,
            ) async {
              await pumpSnakesScreen(
                tester,
                name,
                fit.screen,
                size: surface,
                textScale: textScale,
                theme: theme,
              );
              final rect = tester.getRect(board());
              expect(rect.width, moreOrLessEquals(rect.height));
              // The bar alone gives way where it breaks; its own skipped
              // case below names what breaks.
              if (breaks == null) {
                expect(rect.width, greaterThanOrEqualTo(280));
              }
              expect(rect.left, greaterThanOrEqualTo(0));
              expect(rect.top, greaterThanOrEqualTo(0));
              expect(rect.right, lessThanOrEqualTo(surface.width));
              expect(rect.bottom, lessThanOrEqualTo(surface.height));
              for (final finder in fit.pinned) {
                final below = tester.getRect(finder);
                expect(below.top, greaterThanOrEqualTo(rect.bottom));
                expect(below.bottom, lessThanOrEqualTo(surface.height + 0.5));
              }
            });
            if (breaks != null) {
              testWidgets('$name: the board is at least 280 wide, $where '
                  '-- skipped, breaks: $breaks', (tester) async {
                await pumpSnakesScreen(
                  tester,
                  name,
                  fit.screen,
                  size: surface,
                  textScale: textScale,
                  theme: theme,
                );
                expect(
                  tester.getRect(board()).width,
                  greaterThanOrEqualTo(280),
                );
              }, skip: true);
            }
          }
        }

        testWidgets('at $surfaceName and text 1.0, with both tokens on the '
            'start, the positions are one line -- the name cut, the square '
            'whole -- and the board keeps the side it has mid-game and with '
            'the longest sentence${fitThemeSuffix(themeName, theme)}', (
          tester,
        ) async {
          final sides = <String, double>{};
          for (final name in [
            'play_my_roll',
            'play_longest',
            'play_no_rolls',
          ]) {
            await tester.pumpWidget(const SizedBox());
            await pumpSnakesScreen(
              tester,
              name,
              boards[name]!,
              size: surface,
              theme: theme,
            );
            expect(tester.takeException(), isNull, reason: name);
            sides[name] = tester.getRect(board()).width;
          }
          expect(sides, hasLength(3));
          expect(sides.values.toSet(), hasLength(1), reason: '$sides');
          expect(sides.values.first, greaterThanOrEqualTo(280));

          // On the start: one line, "You: start" whole, the name cut and
          // ": start" whole.
          final you = find.text(SnakesStrings.readoutYou(en, 0));
          final theirName = find.text(
            SnakesStrings.readoutPartnerName(en, longName),
          );
          final theirSquare = find.text(SnakesStrings.readoutPartnerSquare(en, 0));
          for (final finder in [you, theirName, theirSquare]) {
            expect(finder, findsOneWidget);
          }
          final youRect = tester.getRect(you);
          for (final finder in [theirName, theirSquare]) {
            final rect = tester.getRect(finder);
            expect(rect.top, moreOrLessEquals(youRect.top));
            expect(rect.height, moreOrLessEquals(youRect.height));
            expect(rect.right, lessThanOrEqualTo(surface.width));
          }
          bool cut(Finder text) =>
              tester.renderObject<RenderParagraph>(text).didExceedMaxLines;
          expect(cut(you), isFalse);
          expect(cut(theirSquare), isFalse);
          if (surface == small) {
            expect(cut(theirName), isTrue, reason: 'the name gives way');
          }
        });

        testWidgets('the result with a failed Play again at $surfaceName: the '
            'line is in view, above the buttons'
            '${fitThemeSuffix(themeName, theme)}', (tester) async {
          await pumpSnakesScreen(
            tester,
            'result_play_again_failed',
            snakesPlayAgainFailed(partnerName: longName),
            size: surface,
            theme: theme,
          );
          final line = find.text(GameStrings.couldNotStart);
          expect(line, findsOneWidget);
          final rect = tester.getRect(line);
          expect(rect.top, greaterThanOrEqualTo(0));
          expect(rect.bottom, lessThanOrEqualTo(tester.getRect(playAgain).top));
          expectFits(
            tester,
            surface: surface,
            pinned: [playAgain, backToGames],
            lead: line,
          );
        });
      }
    }

    for (final surface in [small, phone]) {
      testWidgets('End this game\'s question at text 1.3 in a light app, on '
          '${surface.width.toInt()}x${surface.height.toInt()}: readable, '
          'whole, nothing overflowing', (tester) async {
        await pumpSnakesScreen(
          tester,
          'leave_dialog',
          boards['leave_dialog']!,
          size: surface,
          textScale: 1.3,
          theme: AppTheme.lightTheme,
        );
        expect(tester.takeException(), isNull);
        expectDialogReadable(tester, [
          SnakesStrings.leaveTitle(en),
          SnakesStrings.leaveBody(en, longName),
          SnakesStrings.keepPlaying(en),
          SnakesStrings.endGame(en),
        ]);
        final dialog = tester.getRect(find.byType(Dialog));
        final screen = Offset.zero & surface;
        expect(screen.contains(dialog.topLeft), isTrue, reason: '$dialog');
        expect(screen.inflate(0.5).contains(dialog.bottomRight), isTrue);
        for (final text in [
          SnakesStrings.leaveTitle(en),
          SnakesStrings.leaveBody(en, longName),
          SnakesStrings.keepPlaying(en),
          SnakesStrings.endGame(en),
        ]) {
          final words = tester.getRect(find.text(text));
          expect(dialog.inflate(0.5).contains(words.topLeft), isTrue);
          expect(dialog.inflate(0.5).contains(words.bottomRight), isTrue);
        }
      });
    }

    for (final textScale in [1.0, 1.3]) {
      testWidgets('the board\'s numerals and the die do not scale with text '
          '(at ${textScale}x)', (tester) async {
        await pumpSnakesScreen(
          tester,
          'play_my_roll',
          boards['play_my_roll']!,
          size: small,
          textScale: textScale,
        );
        final side = tester.getSize(board()).width;
        final painted = _numerals(tester);
        final session = snakesSession(snakesMyTurn);
        expect(
          painted,
          hasLength(snakesNumberedSquares(session.board, side).length),
        );
        expect(painted, isNotEmpty);
        // A numeral of height 1.0 is as tall as its size: a third of the
        // tile's face, whatever the text size of the phone.
        final pitch = side / 10;
        final face = pitch - 2 * pitch * 0.04 - pitch * 0.08;
        for (final height in painted) {
          expect(height, closeTo(face * 0.34, 0.5));
        }
        expect(tester.getSize(die()), const Size(64, 64));
      });
    }
  });

  group('everything written can be read where it sits, on every screen', () {
    final lightApps = <String, ThemeData>{
      'ThemeData.light()': ThemeData.light(),
      'AppTheme.lightTheme': AppTheme.lightTheme,
    };
    // The loading screens' reads wait on this, made and kept here.
    final screens = snakesPlayScreens(loadingHold: Completer<void>());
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
        await pumpSnakesScreen(tester, name, screen, theme: theme);

        // A primary button that takes no tap (Waiting for Ama on the
        // landing page; Try again while it reads) is dimmed on purpose: its
        // label is held to 3:1, judged by the button it is drawn in. The
        // control: those buttons are inactive exactly there.
        final inactive = inactivePrimaryLabels(tester);
        if (name == 'landing_waiting') {
          expect(inactive, contains(GameStrings.waitingFor('Ama')));
        }
        if (name == 'error_retrying') {
          expect(inactive, contains(GameStrings.tryAgain));
        }
        if (name == 'landing_finished') {
          expect(inactive, isNot(contains(GameStrings.playAgain)));
        }

        // Every scrolling body is judged again down to its end.
        final ink =
            snakesMovingScreens.contains(name)
                ? inkWhereItSits(
                  tester,
                  theme: snakesTheme,
                  inactiveAtThree: true,
                )
                : await inkDownToTheEnd(
                  tester,
                  theme: snakesTheme,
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
        // The control for the board: the header on the blue, both lines
        // and the positions are among what is judged.
        // The header, above the body, on the blue where it is strongest.
        final header = _headerInk(tester);
        if (name == 'play_my_roll') {
          expect(
            header.map((piece) => piece.text),
            contains('Snakes and Ladders'),
          );
          final texts = ink.map((piece) => piece.text).toList();
          expect(texts, contains(SnakesStrings.readoutYou(en, 3)));
          expect(texts, contains(SnakesStrings.readoutPartnerName(en, 'Ama')));
          expect(
            texts,
            contains(SnakesStrings.movedTo(en, SnakesStrings.who(en, 'Ama'), 5, 5)),
          );
          expect(texts, contains(SnakesStrings.yourRoll(en)));
        }
        // The loop's control is the ink above being non-empty (and, on the
        // board, the pieces named): what is judged was found on screen.
        expect(inkBelowItsBar(ink), isEmpty);
        expect(inkBelowItsBar(header), isEmpty);

        // What is open over the screen, in the game's dark theme.
        if (name == 'leave_dialog') {
          expectDialogReadable(tester, [
            SnakesStrings.leaveTitle(en),
            SnakesStrings.leaveBody(en, 'Ama'),
            SnakesStrings.keepPlaying(en),
            SnakesStrings.endGame(en),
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
    final named = snakesPlayScreens(loadingHold: hold);
    final unnamed = snakesPlayScreens(partnerName: null, loadingHold: hold);

    /// The name, as a word, in any case: a caption is in capitals.
    final ama = RegExp(r'\bama\b', caseSensitive: false);

    /// The screens that name the partner.
    const naming = {
      'ended',
      'invitation',
      'invitation_sent',
      'invitation_join_failed',
      'invitation_not_now_failed',
      'invitation_cancel_failed',
      'invitation_working',
      'invitation_sent_working',
      'play_my_roll',
      'play_their_roll',
      'play_no_rolls',
      'play_from_94',
      'play_longest',
      'play_mid_walk',
      'play_mid_slide',
      'play_replay',
      'play_roll_failed',
      'play_not_set_up',
      'play_leaving',
      'play_leave_failed',
      'leave_dialog',
      'play_tutorial',
      'result_theirs',
      'result_over',
      'result_play_again_failed',
      'landing_invited',
      'landing_waiting',
      'landing_your_turn',
      'landing_their_roll',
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
        await pumpSnakesScreen(tester, name, screen);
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
        await pumpSnakesScreen(tester, name, screen!);
        expect(
          find.textContaining(RegExp('your partner', caseSensitive: false)),
          findsWidgets,
        );
        expect(find.textContaining(ama), findsNothing);
        expect(find.textContaining(RegExp(r'\bPartner\b')), findsNothing);
        expect(
          find.textContaining(RegExp(r'\bboth\b', caseSensitive: false)),
          findsNothing,
        );
        expect(find.textContaining('null'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('under reduce motion every screen comes to rest at once', () {
    // The loading screens' reads wait on this, made and kept here.
    final screens = snakesPlayScreens(loadingHold: Completer<void>());
    test('every screen is judged', () => expect(screens, isNotEmpty));

    /// Frames a screen pumped under reduce motion asks for, each pumped
    /// with no time passing, until none is scheduled or [_stillBound] is
    /// passed. Time stands still, so a controller that runs under reduce
    /// motion asks for a frame every pump and is never done: it reaches
    /// the bound whatever its length (a 90 ms step, a 600 ms tumble).
    Future<int> framesToRest(WidgetTester tester) async {
      var frames = 0;
      while (tester.binding.hasScheduledFrame && frames <= _stillBound) {
        await tester.pump();
        frames++;
      }
      return frames;
    }

    for (final MapEntry(key: name, value: screen) in screens.entries) {
      testWidgets('$name comes to rest in at most $_stillBound frames with no '
          'time passing, and schedules nothing after one pump', (tester) async {
        useSurface(tester, phone);
        await tester.pumpWidget(
          gameHost(
            screen.build(),
            prefs: await testPrefs(),
            reduceMotion: true,
            overrides: screen.overrides(),
          ),
        );
        final frames = await framesToRest(tester);
        expect(
          frames,
          lessThanOrEqualTo(_stillBound),
          reason: 'still asking for frames after $frames, no time passing',
        );
        // What the screen's own check does (a tap, a failure, a sheet) is
        // settled inside it: its moves are held to reduce motion by the
        // two after-a-roll tests below.
        await screen.then?.call(tester);
        await tester.pump();
        expect(tester.binding.hasScheduledFrame, isFalse);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the control: with motion on, the partner\'s roll keeps its '
        'waiting mark breathing', (tester) async {
      await pumpSnakesScreen(
        tester,
        'play_their_roll',
        screens['play_their_roll']!,
        reduceMotion: false,
      );
      expect(find.byType(GameWaitingMark), findsOneWidget);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isTrue);
    });

    testWidgets('after my roll the move is at its end and said, and nothing '
        'is scheduled', (tester) async {
      await pumpSnakesScreen(
        tester,
        'roll',
        snakesRouterScreen(
          snakesFresh,
          arrange: (gateway) => gateway.dice.add(3),
          then: (tester, gateway, live) async {
            await snakesTapDie(tester);
            await tester.pump();
            await tester.pump();
            expect(gateway.count('rollDie'), 1);
          },
        ),
        reduceMotion: true,
      );
      expect(find.text('You rolled 3 and moved to 3.'), findsOneWidget);
      expect(snakesMoving(tester), isNull);
      expect(snakesBoardOf(tester).mine, 3);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('after the partner\'s roll the move is at its end and said, '
        'and nothing is scheduled', (tester) async {
      await pumpSnakesScreen(
        tester,
        'their roll',
        snakesRouterScreen(
          snakesTheirTurn,
          then: (tester, gateway, live) async {
            // The control: their roll is not said yet.
            expect(
              find.text(SnakesStrings.movedTo(en, SnakesStrings.who(en, 'Ama'), 3, 3)),
              findsNothing,
            );
            gateway.game = gateway.game!.rolled(snakesPartner, 3, gateway.now);
            final before = gateway.count('getState');
            live.fire();
            for (var i = 0; i < 4 && gateway.count('getState') == before; i++) {
              await tester.pump();
            }
            expect(gateway.count('getState'), before + 1, reason: 'landed');
            await tester.pump();
            await tester.pump();
          },
        ),
        reduceMotion: true,
      );
      expect(
        find.text(SnakesStrings.movedTo(en, SnakesStrings.who(en, 'Ama'), 3, 3)),
        findsOneWidget,
      );
      expect(snakesMoving(tester), isNull);
      expect(snakesBoardOf(tester).theirs, 3);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });
}

/// The header's words over the body -- outside the screen's body
/// ([GameContentWidth]), so [inkWhereItSits] does not see them -- judged on
/// the backdrop at the top of their line, as that helper judges a word
/// straight on the backdrop.
List<InkPiece> _headerInk(WidgetTester tester) {
  final height = tester.view.physicalSize.height / tester.view.devicePixelRatio;
  final found = <InkPiece>[];
  final texts = find.descendant(
    of: find.byType(GameScaffold),
    matching: find.byType(RichText),
  );
  for (final element in texts.evaluate()) {
    var inBody = false;
    element.visitAncestorElements((ancestor) {
      if (ancestor.widget is GameContentWidth) inBody = true;
      return !inBody && ancestor.widget is! GameScaffold;
    });
    if (inBody) continue;
    final rich = element.widget as RichText;
    final text = rich.text.toPlainText();
    if (text.trim().isEmpty) continue;
    final isIcon = text.runes.every(
      (rune) => (rune >= 0xE000 && rune <= 0xF8FF) || rune >= 0xF0000,
    );
    if (isIcon) continue;
    final rect = tester.getRect(find.byElementPredicate((e) => e == element));
    final backdrop = gameBackdropAt(snakesTheme, rect.top, height);
    final style = rich.text.style;
    final ink = style?.color ?? const Color(0xFF000000);
    final size = style?.fontSize ?? 14;
    final bold = (style?.fontWeight?.value ?? 400) >= 700;
    final bar = size >= 24 || (size >= 18.66 && bold) ? 3.0 : 4.5;
    final best = contrast(GameTheme.onGround, backdrop);
    found.add((
      text: text,
      contrast: contrast(Color.alphaBlend(ink, backdrop), backdrop),
      needed: best < bar ? best : bar,
    ));
  }
  return found;
}

/// The heights of the numerals the board paints.
List<double> _numerals(WidgetTester tester) {
  final paints = find.descendant(
    of: find.byType(SnakesTileBoard),
    matching: find.byType(CustomPaint),
  );
  final canvas = _NumeralCanvas();
  for (final paint in tester.widgetList<CustomPaint>(paints)) {
    final painter = paint.painter;
    if (painter == null) continue;
    painter.paint(canvas, tester.getSize(find.byWidget(paint)));
  }
  return canvas.heights;
}

/// Records each paragraph's height; anything else is ignored.
class _NumeralCanvas implements Canvas {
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
    matching: find.text(SnakesStrings.pastGames(en)),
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
  expect(ink.map((piece) => piece.text), contains(SnakesStrings.pastGames(en)));
  expect([
    for (final piece in ink)
      if (piece.contrast < 4.5) piece.text,
  ], isEmpty);
}
