import 'dart:async';
import 'dart:ui' as ui;

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/chess/chess_game.dart';
import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_game_screen.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_play_screen.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_board.dart';
import 'package:attune/features/games/platform/feel/game_letter_tiles.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_content_width.dart';
import 'package:attune/features/games/platform/shell/game_message.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/fit.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/ink_on_ground.dart';
import '../platform/support/ink_where_it_sits.dart';
import 'support/chess_fakes.dart';
import 'support/shell_screens.dart';
import '../support/en.dart';

/// Every chess screen a player can reach, through the real router: the
/// list of them; the fit of every one on a small phone, the board whole and
/// in reach on 320x568 with nothing scrolled; readability on every one, in
/// a light and a dark app; the unknown partner on every one that names
/// them; and reduce motion on every one.
///
/// The largest text a chess screen can receive is 1.0: its routes are Games
/// routes, which the root clamps to 1.0, and its dialogs and sheets take the
/// scale of the Games page below them. So 1.0 is the scale the fit is
/// proven at; 1.3 is run as a margin, and what breaks there is named in a
/// skipped test.
///
/// The most frames a screen under reduce motion may ask for after it is
/// mounted, with no time passing, before nothing is scheduled. Measured on
/// the code as it is (Snakes' `_stillBound` way): 1 for a screen drawn at
/// once; 2 for the landing page (its read, then the reading drawn); 3 for a
/// game read through the gate (the gate's after-frame read, the reading
/// drawn, the partner's name drawn). An animation running under reduce
/// motion asks for a frame on every pump, so it passes this bound whatever
/// its length.
const int _stillBound = 4;

void main() {
  setUpAll(loadGameTestFonts);

  const small = Size(320, 568);
  const compact = Size(360, 640);

  Finder primary(String label) => find.widgetWithText(GamePrimaryButton, label);
  Finder secondary(String label) =>
      find.widgetWithText(GameSecondaryButton, label);
  Finder board() => find.byType(ChessBoard);

  group('the list of screens', () {
    final screens = chessPlayScreens(loadingHold: Completer<void>());

    test('every screen the brief names is in it, and no other', () {
      expect(screens, isNotEmpty);
      expect(
        screens.keys.toSet(),
        equals({
          // The landing page: fresh, your move, waiting, play again.
          'landing_fresh', 'landing_your_move', 'landing_waiting',
          'landing_play_again',
          // The invitation, and the invitation sent.
          'invitation', 'invitation_sent',
          // Play: my move, their move, a piece selected, in check, their
          // draw offer, my draw offer, a reason showing, a move in flight,
          // a move that failed (the failure line), a long partner name.
          'play_my_move', 'play_their_move', 'play_selected', 'play_check',
          'play_draw_offer', 'play_my_draw_offer', 'play_reason',
          'play_in_flight', 'play_failed', 'play_long_name',
          // Over the board: the promotion picker, the pieces sheet, the
          // move list (a long game), the settings sheet's chess tab, End
          // game's and Resign's questions.
          'promotion', 'pieces_sheet', 'moves_sheet', 'settings_chess',
          'end_game_question', 'resign_question',
          // The result, each of the seven reasons.
          'result_checkmate', 'result_resignation', 'result_stalemate',
          'result_agreement', 'result_repetition',
          'result_seventy_five_moves', 'result_insufficient_material',
          // The router's own and the gate's.
          'ended', 'ended_unplayed', 'not_found', 'loading', 'sign_in',
          // Past games.
          'past_games',
        }),
      );
    });

    /// What each step's screen says, word for word.
    final stepSays = <ChessStepKind, String>{
      ChessStepKind.notFound: ChessStrings.notFoundTitle(en),
      ChessStepKind.invitationSent: ChessStrings.inviteSentHeading(en, 'Ama'),
      ChessStepKind.invitation: ChessStrings.inviteHeading(en, 'Ama'),
      ChessStepKind.endedUnplayed: ChessStrings.endedUnplayedTitle(en),
      ChessStepKind.ended: ChessStrings.endedTitle(en),
      ChessStepKind.play: ChessStrings.yourMove(en),
      ChessStepKind.result: 'Checkmate. You won.',
    };

    test('every step of a game names a screen in it', () {
      expect(ChessStepKind.values, isNotEmpty);
      expect(stepSays.keys.toSet(), ChessStepKind.values.toSet());
      for (final kind in ChessStepKind.values) {
        final name = chessStepScreens[kind];
        expect(name, isNotNull, reason: '${kind.name} has no screen');
        expect(screens.keys, contains(name), reason: kind.name);
      }
    });

    for (final kind in ChessStepKind.values) {
      testWidgets('the ${kind.name} step is what its screen shows', (
        tester,
      ) async {
        final name = chessStepScreens[kind]!;
        await pumpChessScreen(tester, name, screens[name]!);
        final on = chessStepOn(tester);
        expect(on.kind, kind);
        final drawn =
            chessStepScreen(l: en, kind,
              on.reading!,
              partnerNameSettled: true,
              onBack: () {},
            ).runtimeType;
        expect(
          find.descendant(
            of: find.byType(ChessGameScreen),
            matching: find.byWidgetPredicate((w) => w.runtimeType == drawn),
          ),
          findsOneWidget,
        );
        expect(
          find.textContaining(stepSays[kind]!),
          findsWidgets,
          reason: kind.name,
        );
        expect(tester.takeException(), isNull);
      });
    }

    for (final MapEntry(key: name, value: screen) in screens.entries) {
      testWidgets('$name is pumped and comes to rest as it says', (
        tester,
      ) async {
        await pumpChessScreen(tester, name, screen);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('what a small phone strains fits it, its controls in reach', () {
    final screens = chessPlayScreens(
      partnerName: chessLongName,
      loadingHold: Completer<void>(),
    );

    /// The play screens: the board whole on screen with nothing scrolled.
    const boards = {
      'play_my_move',
      'play_their_move',
      'play_selected',
      'play_check',
      'play_draw_offer',
      'play_my_draw_offer',
      'play_reason',
      'play_in_flight',
      'play_failed',
      'play_long_name',
    };

    /// Screens with controls pinned under their body: the controls, in
    /// order, and the first thing of their own above them.
    final pinned = <String, ({List<Finder> pinned, Finder lead})>{
      'invitation': (
        pinned: [primary(ChessStrings.join(en)), secondary(ChessStrings.notNow(en))],
        lead: find.byKey(const ValueKey('game-invite-status')),
      ),
      'invitation_sent': (
        pinned: [secondary(ChessStrings.cancelInvitation(en))],
        lead: find.byKey(const ValueKey('game-invite-status')),
      ),
      for (final name in chessResults.keys)
        name: (
          pinned: [primary('Play again'), secondary('Back to games')],
          lead: find.byType(GameLetterTiles),
        ),
      for (final name in ['ended', 'ended_unplayed', 'not_found'])
        name: (
          pinned: [primary('Back to games')],
          lead: find.byType(GameMessage),
        ),
    };

    test('every case is fitted', () {
      expect(boards, isNotEmpty);
      expect(screens.keys, containsAll(boards));
      expect(screens.keys, containsAll(pinned.keys));
    });

    /// Breaks only at 1.3, the margin, which no chess screen can get
    /// today: skipped, with what breaks in the test's name.
    String? marginBreaks(String name, Size surface) {
      if (name == 'result_stalemate' && surface == small) {
        return 'the stalemate headline runs to five lines and leaves less '
            'than 24 px of itself above Play again; nothing overflows';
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
          for (final MapEntry(key: name, value: screen) in screens.entries) {
            final breaks = margin ? marginBreaks(name, surface) : null;
            testWidgets('$name fits $where: nothing overflows, every word is '
                'whole, every control can be reached'
                '${breaks == null ? '' : ' -- skipped, breaks: $breaks'}', (
              tester,
            ) async {
              await pumpChessScreen(
                tester,
                name,
                screen,
                size: surface,
                textScale: textScale,
                theme: theme,
              );
              expect(tester.takeException(), isNull);
              _expectWordsWhole(tester, surface);
              if (pinned[name] case final fit?) {
                expectFits(
                  tester,
                  surface: surface,
                  pinned: fit.pinned,
                  lead: fit.lead,
                );
              }
              await _expectControlsReachable(tester, surface);
              expect(tester.takeException(), isNull);
            }, skip: breaks != null);
          }

          for (final name in boards) {
            testWidgets('$name: the board is whole and square on screen, '
                'every square in reach with nothing scrolled, $where', (
              tester,
            ) async {
              await pumpChessScreen(
                tester,
                name,
                screens[name]!,
                size: surface,
                textScale: textScale,
                theme: theme,
              );
              final scaffold = tester.getRect(find.byType(GameScaffold));
              final rect = tester.getRect(board());
              expect(rect.width, moreOrLessEquals(rect.height));
              expect(rect.top, greaterThanOrEqualTo(scaffold.top));
              expect(rect.left, greaterThanOrEqualTo(0));
              expect(rect.right, lessThanOrEqualTo(surface.width));
              expect(rect.bottom, lessThanOrEqualTo(surface.height));
              for (var square = 0; square < 64; square++) {
                final tile = tester.getRect(
                  find.byKey(ChessBoard.squareKey(square)),
                );
                if (surface == small) {
                  expect(
                    tile.width,
                    greaterThanOrEqualTo(34),
                    reason: '$square',
                  );
                }
                // Hit where it is drawn: nothing over it, nothing scrolled.
                final hit = HitTestResult();
                tester.binding.hitTestInView(
                  hit,
                  tile.center,
                  tester.view.viewId,
                );
                final target = tester.renderObject(
                  find.descendant(
                    of: find.byKey(ChessBoard.squareKey(square)),
                    matching: find.byType(GestureDetector),
                  ),
                );
                if (name != 'play_in_flight') {
                  expect(
                    hit.path.any((entry) => entry.target == target),
                    isTrue,
                    reason: 'square $square is in reach',
                  );
                }
              }
              final scroll =
                  tester
                      .state<ScrollableState>(
                        find
                            .descendant(
                              of: find.byType(ChessPlayScreen),
                              matching: find.byType(Scrollable),
                            )
                            .first,
                      )
                      .position;
              expect(scroll.pixels, 0, reason: 'nothing scrolled');
            });
          }
        }
      }

      testWidgets('at 320x568 the status sentence and the line under it (the '
          'partner\'s move) are in view under the board with nothing '
          'scrolled, for a partner with a name of usual length'
          '${fitThemeSuffix(themeName, theme)}', (tester) async {
        // (A name as long as chessLongName wraps the partner's move onto a
        // second line, which then starts in view and ends 17 px under the
        // fold: the body scrolls to it.)
        await pumpChessScreen(
          tester,
          'play_my_move',
          chessRouterScreen(chessMyMove),
          size: small,
          theme: theme,
        );
        final viewport = tester.getRect(
          find
              .descendant(
                of: find.byType(ChessPlayScreen),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        final boardBottom = tester.getRect(board()).bottom;
        for (final key in [
          ChessPlayScreen.statusKey,
          ChessPlayScreen.sentenceKey,
        ]) {
          final words = tester.getRect(
            find.descendant(of: find.byKey(key), matching: find.byType(Text)),
          );
          expect(words.top, greaterThan(boardBottom), reason: '$key');
          expect(
            words.bottom,
            lessThanOrEqualTo(viewport.bottom),
            reason: '$key',
          );
        }
      });
    }

    // While the partner's draw offer is open (it can stay open for hours),
    // the status sentence and the reason a move is not allowed are still in
    // view under the board, nothing scrolled, and the board stays whole.
    for (final (surface, surfaceName) in [
      (small, '320x568'),
      (const Size(375, 667), '375x667'),
    ]) {
      testWidgets('play_draw_offer at $surfaceName: the status sentence and '
          'the reason a move is not allowed are in view under the whole '
          'board, with the partner\'s offer open and nothing scrolled', (
        tester,
      ) async {
        final screens = chessPlayScreens(loadingHold: Completer<void>());
        await pumpChessScreen(
          tester,
          'play_draw_offer',
          screens['play_draw_offer']!,
          size: surface,
        );
        expect(find.byKey(ChessPlayScreen.theirOfferKey), findsOneWidget);
        final viewport = tester.getRect(
          find
              .descendant(
                of: find.byType(ChessPlayScreen),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        final boardRect = tester.getRect(board());
        expect(boardRect.top, greaterThanOrEqualTo(viewport.top));
        expect(boardRect.bottom, lessThanOrEqualTo(viewport.bottom));
        final status = tester.getRect(find.byKey(ChessPlayScreen.statusKey));
        expect(status.top, greaterThan(boardRect.bottom));
        expect(
          status.bottom,
          lessThanOrEqualTo(viewport.bottom),
          reason: 'the status sentence is in view',
        );
        await chessTapSquare(tester, 'White knight on g1');
        await chessTapSquare(tester, 'g3, empty');
        final teach = tester.getRect(find.byKey(ChessPlayScreen.teachKey));
        expect(
          teach.bottom,
          lessThanOrEqualTo(viewport.bottom),
          reason: 'the reason line is in view',
        );
        final scroll =
            tester
                .state<ScrollableState>(
                  find
                      .descendant(
                        of: find.byType(ChessPlayScreen),
                        matching: find.byType(Scrollable),
                      )
                      .first,
                )
                .position;
        expect(scroll.pixels, 0, reason: 'nothing scrolled');
      });
    }

    for (final surface in [small, phone]) {
      for (final (name, texts) in [
        (
          'end_game_question',
          [
            ChessStrings.endGameTitle(en),
            ChessStrings.endGameBody(en),
            ChessStrings.keepPlaying(en),
            ChessStrings.endGame(en),
          ],
        ),
        (
          'resign_question',
          [
            ChessStrings.resignTitle(en),
            ChessStrings.resignBody(en, chessLongName),
            ChessStrings.keepPlaying(en),
            ChessStrings.resign(en),
          ],
        ),
      ]) {
        testWidgets('$name at text 1.3 in a light app, on '
            '${surface.width.toInt()}x${surface.height.toInt()}: readable, '
            'whole, nothing overflowing', (tester) async {
          await pumpChessScreen(
            tester,
            name,
            screens[name]!,
            size: surface,
            textScale: 1.3,
            theme: AppTheme.lightTheme,
          );
          expect(tester.takeException(), isNull);
          expectDialogReadable(tester, texts);
          final dialog = tester.getRect(find.byType(Dialog));
          final screen = Offset.zero & surface;
          expect(screen.contains(dialog.topLeft), isTrue, reason: '$dialog');
          expect(screen.inflate(0.5).contains(dialog.bottomRight), isTrue);
        });
      }
    }

    for (final textScale in [1.0, 1.3]) {
      testWidgets('the board\'s coordinates and pieces do not scale with '
          'text (at ${textScale}x)', (tester) async {
        await pumpChessScreen(
          tester,
          'play_my_move',
          screens['play_my_move']!,
          size: small,
          textScale: textScale,
        );
        final side = tester.getSize(board()).width;
        // The board is as wide at 1.3 as at 1.0: the text does not take
        // room from it.
        expect(side, moreOrLessEquals(280));
        final painted = _paragraphs(tester);
        // 8 file letters and 8 rank numbers, each 0.22 of a square tall
        // whatever the text size of the phone.
        expect(painted, hasLength(16));
        final unit = (side - 2 * 4) / 8;
        for (final height in painted) {
          expect(height, closeTo(unit * 0.22, 0.75));
        }
      });
    }
  });

  group('everything written can be read where it sits, on every screen', () {
    final apps = <String, ThemeData>{
      'a light app': AppTheme.lightTheme,
      'a dark app': AppTheme.darkTheme,
    };
    final screens = chessPlayScreens(loadingHold: Completer<void>());
    test('every screen a player can reach is judged', () {
      expect(screens, isNotEmpty);
      expect(apps, hasLength(2));
    });

    final dialogs = <String, List<String>>{
      'end_game_question': [
        ChessStrings.endGameTitle(en),
        ChessStrings.endGameBody(en),
        ChessStrings.keepPlaying(en),
        ChessStrings.endGame(en),
      ],
      'promotion': [ChessStrings.promotionTitle(en)],
    };
    final sheets = <String, String>{
      'pieces_sheet': ChessStrings.piecesTitle(en),
      'moves_sheet': ChessStrings.movesTitle(en),
      'past_games': ChessStrings.pastGames(en),
    };

    for (final (appName, theme, name, screen) in [
      for (final app in apps.entries)
        for (final screen in screens.entries)
          (app.key, app.value, screen.key, screen.value),
    ]) {
      testWidgets('$name, in $appName', (tester) async {
        await pumpChessScreen(tester, name, screen, theme: theme);
        // Under a sheet or a dialog the screen is behind its scrim: what is
        // judged is what is open over it.
        final covered =
            sheets.containsKey(name) ||
            dialogs.containsKey(name) ||
            name == 'settings_chess' ||
            name == 'resign_question';
        final ink =
            covered
                ? <InkPiece>[]
                : await inkDownToTheEnd(
                  tester,
                  theme: chessTheme,
                  inactiveAtThree: true,
                );
        if (name == 'loading') {
          expect(find.byType(GameWaitingMark), findsOneWidget);
          expect(ink, isEmpty);
        } else if (!covered) {
          expect(ink, isNotEmpty);
        }
        if (name == 'play_my_move') {
          final texts = ink.map((piece) => piece.text).toList();
          expect(texts, contains(ChessStrings.yourMove(en)));
          expect(texts, contains('Ama moved a pawn to e5.'));
        }
        expect(inkBelowItsBar(ink), isEmpty);
        expect(inkBelowItsBar(_headerInk(tester)), isEmpty);
        if (name == 'resign_question') {
          expectDialogReadable(tester, [
            ChessStrings.resignTitle(en),
            ChessStrings.resignBody(en, 'Ama'),
            ChessStrings.keepPlaying(en),
            ChessStrings.resign(en),
          ]);
        }
        if (dialogs[name] case final texts?) {
          expectDialogReadable(tester, texts);
        }
        if (sheets[name] case final title?) {
          _expectSheetReadable(tester, title);
        }
        if (name == 'settings_chess') {
          _expectSheetReadable(tester, ChessStrings.showMoves(en));
        }
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('an unknown partner is "your partner" on every screen that names '
      'them', () {
    final hold = Completer<void>();
    final named = chessPlayScreens(loadingHold: hold);
    final unnamed = chessPlayScreens(partnerName: null, loadingHold: hold);
    final ama = RegExp(r'\bama\b', caseSensitive: false);

    /// The screens that name the partner.
    const naming = {
      'invitation',
      'invitation_sent',
      'play_my_move',
      'play_their_move',
      'play_selected',
      'play_check',
      'play_draw_offer',
      'play_my_draw_offer',
      'play_reason',
      'play_in_flight',
      'play_failed',
      'promotion',
      'pieces_sheet',
      'moves_sheet',
      'settings_chess',
      'end_game_question',
      'resign_question',
      'result_resignation',
      'result_stalemate',
      'landing_waiting',
      'past_games',
    };

    test('the screens that name the partner are screens of the list', () {
      expect(naming, isNotEmpty);
      expect(named.keys, containsAll(naming));
      expect(unnamed.keys.toSet(), named.keys.toSet());
    });

    for (final MapEntry(key: name, value: screen) in named.entries) {
      if (name == 'play_long_name') continue;
      testWidgets('$name ${naming.contains(name) ? 'names' : 'does not name'} '
          'Ama', (tester) async {
        await pumpChessScreen(tester, name, screen);
        expect(
          find.textContaining(ama, skipOffstage: false),
          naming.contains(name) ? findsWidgets : findsNothing,
        );
      });
    }

    for (final name in naming) {
      testWidgets('$name with no name says your partner', (tester) async {
        await pumpChessScreen(tester, name, unnamed[name]!);
        expect(
          find.textContaining(
            RegExp('your partner', caseSensitive: false),
            skipOffstage: false,
          ),
          findsWidgets,
        );
        expect(find.textContaining(ama, skipOffstage: false), findsNothing);
        expect(
          find.textContaining(RegExp(r'\bPartner\b'), skipOffstage: false),
          findsNothing,
        );
        expect(
          find.textContaining(RegExp(r'\bopponent\b', caseSensitive: false)),
          findsNothing,
        );
        expect(find.textContaining('null'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('under reduce motion every screen comes to rest at once', () {
    final screens = chessPlayScreens(loadingHold: Completer<void>());
    test('every screen is judged', () => expect(screens, isNotEmpty));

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
        await screen.then?.call(tester);
        await tester.pump();
        expect(tester.binding.hasScheduledFrame, isFalse);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the control: with motion on, my move keeps animating', (
      tester,
    ) async {
      await pumpChessScreen(
        tester,
        'move',
        chessRouterScreen(chessMyMove),
        reduceMotion: false,
      );
      // Through the board's entrance (ChessBoardIntro), then the replay of
      // Ama's move that waited for it.
      await tester.pump(
        ChessBoardIntro.length + const Duration(milliseconds: 1),
      );
      await tester.pump(const Duration(seconds: 1));
      await chessTapSquare(tester, 'White knight on g1');
      await tester.tap(find.bySemanticsLabel('Move knight to f3'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(chessBoardOf(tester).moving, isNotNull, reason: 'crossing');
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pump(const Duration(seconds: 1));
      expect(chessBoardOf(tester).moving, isNull);
    });

    testWidgets('my capture is at its end at once: no slide, no fade', (
      tester,
    ) async {
      await pumpChessScreen(
        tester,
        'capture',
        chessRouterScreen(const ChessFacts().after(['e2e4', 'd7d5'])),
      );
      await tester.tap(find.bySemanticsLabel('White pawn on e4'));
      await tester.pump();
      await tester.tap(
        find.bySemanticsLabel('Move pawn to d5 and capture the pawn'),
      );
      await tester.pump();
      expect(chessBoardOf(tester).moving, isNull);
      expect(find.bySemanticsLabel('White pawn on d5'), findsOneWidget);
      await tester.pumpAndSettle();
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('the partner\'s castling is at its end at once, the rook '
        'too, and their capture counted at once', (tester) async {
      // I am White; Ama (Black) castles on her king's side.
      final before = const ChessFacts().after([
        'e2e4', 'e7e5', 'g1f3', 'g8f6', 'f1c4', 'f8c5', 'b1c3', //
      ]);
      await pumpChessScreen(
        tester,
        'castle',
        chessRouterScreen(
          before,
          then: (tester, gateway, live) async {
            gateway.partnerMoves('e8g8');
            live.fire();
            await tester.pump();
            await tester.pump();
            await tester.pump();
          },
        ),
      );
      expect(chessBoardOf(tester).moving, isNull);
      expect(find.bySemanticsLabel('Black king on g8'), findsOneWidget);
      expect(find.bySemanticsLabel('Black rook on f8'), findsOneWidget);
      expect(find.text("Ama castled on the king's side."), findsOneWidget);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('the partner\'s capture, replayed with motion on, is counted '
        'in their row only once it lands; under reduce motion at once', (
      tester,
    ) async {
      String partnerRow() =>
          tester.getSemantics(find.byKey(ChessPlayScreen.partnerRowKey)).label;
      final handle = tester.ensureSemantics();
      // e4 d5, I play Nc3; Ama takes on e4.
      final game = const ChessFacts().after([
        'e2e4', 'd7d5', 'b1c3', 'd5e4', //
      ]);
      await pumpChessScreen(
        tester,
        'replay',
        chessRouterScreen(game),
        reduceMotion: false,
      );
      // Through the lead and the slide: not counted yet.
      expect(chessBoardOf(tester).position.at(chessSquare('d5')), isNotNull);
      expect(partnerRow(), contains('has taken nothing yet'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(partnerRow(), contains('has taken a pawn'));

      // Under reduce motion: counted as the board is drawn.
      await tester.pumpWidget(const SizedBox());
      await pumpChessScreen(tester, 'replay', chessRouterScreen(game));
      expect(partnerRow(), contains('has taken a pawn'));
      handle.dispose();
    });
  });
}

/// Every word drawn in the screen whole: no line limit cut it, and it is
/// on screen (or in a scrolling body, which [_expectControlsReachable]
/// brings it into). Names in a row give way with an ellipsis on purpose.
void _expectWordsWhole(WidgetTester tester, Size surface) {
  for (final element in find.byType(RichText).evaluate()) {
    // A row that scrolls sideways (the landing page's other games) is
    // reached by its own scroll, not judged against the screen's edge.
    var sideways = false;
    element.visitAncestorElements((ancestor) {
      final widget = ancestor.widget;
      if (widget is Scrollable &&
          axisDirectionToAxis(widget.axisDirection) == Axis.horizontal) {
        sideways = true;
      }
      return !sideways;
    });
    if (sideways) continue;
    final paragraph = element.renderObject! as RenderParagraph;
    final text = paragraph.text.toPlainText();
    if (text == chessLongName ||
        text == ChessStrings.partnerRowName(en, chessLongName)) {
      continue;
    }
    final isIcon = text.runes.every(
      (rune) => (rune >= 0xE000 && rune <= 0xF8FF) || rune >= 0xF0000,
    );
    if (isIcon) continue;
    expect(paragraph.didExceedMaxLines, isFalse, reason: text);
    final rect = paragraph.localToGlobal(Offset.zero) & paragraph.size;
    expect(rect.left, greaterThanOrEqualTo(-0.5), reason: text);
    expect(rect.right, lessThanOrEqualTo(surface.width + 0.5), reason: text);
  }
}

/// Every button on the screen can be brought into view and is whole there.
Future<void> _expectControlsReachable(WidgetTester tester, Size surface) async {
  final controls = find.byWidgetPredicate(
    (widget) =>
        widget is GamePrimaryButton ||
        widget is GameSecondaryButton ||
        widget is GameRoundButton,
  );
  final count = controls.evaluate().length;
  for (var i = 0; i < count; i++) {
    final control = controls.at(i);
    await tester.ensureVisible(control);
    await tester.pumpAndSettle();
    final rect = tester.getRect(control);
    final screen = (Offset.zero & surface).inflate(0.5);
    expect(
      screen.contains(rect.topLeft) && screen.contains(rect.bottomRight),
      isTrue,
      reason: 'control $i at $rect',
    );
  }
}

/// The header's words over the body, judged on the backdrop at the top of
/// their line (as snakes_fit_test judges its header).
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
    final backdrop = gameBackdropAt(chessTheme, rect.top, height);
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

/// The heights of the paragraphs the board paints (its coordinates).
List<double> _paragraphs(WidgetTester tester) {
  final paints = find.descendant(
    of: find.byType(ChessBoard),
    matching: find.byType(CustomPaint),
  );
  final canvas = _ParagraphCanvas();
  for (final paint in tester.widgetList<CustomPaint>(paints)) {
    final painter = paint.painter;
    if (painter == null) continue;
    painter.paint(canvas, tester.getSize(find.byWidget(paint)));
  }
  return canvas.heights;
}

class _ParagraphCanvas implements Canvas {
  final List<double> heights = [];

  @override
  void drawParagraph(ui.Paragraph paragraph, Offset offset) =>
      heights.add(paragraph.height);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// A bottom sheet over the game is in the game's dark theme, and every
/// word on it reaches 4.5:1 there.
void _expectSheetReadable(WidgetTester tester, String title) {
  final sheet = find.byType(BottomSheet);
  expect(sheet, findsOneWidget);
  final words = find.descendant(of: sheet, matching: find.text(title));
  expect(words, findsWidgets);
  expect(Theme.of(tester.element(words.first)).brightness, Brightness.dark);
  final ink = inkOnGround(tester, of: sheet);
  expect(ink.map((piece) => piece.text), contains(title));
  expect([
    for (final piece in ink)
      if (piece.contrast < 4.5) piece.text,
  ], isEmpty);
}
