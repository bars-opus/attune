import '../support/en.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_complete_screen.dart';
import 'package:attune/features/games/platform/shell/game_content_width.dart';
import 'package:attune/features/games/platform/shell/game_message.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_session_router_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/fit.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/ink_where_it_sits.dart';
import '../platform/support/shell_screen.dart';
import 'support/shell_screens.dart';
import 'support/thirty_six_fakes.dart';
import 'support/thirty_six_journey_support.dart';

/// Every 36 Questions play screen fits a small phone with long words in
/// it, its pinned buttons in reach; the question's Submit and caret stay
/// above the keyboard; and everything written on every screen a player can
/// reach can be read where it sits.
///
/// The largest text a 36 Questions screen can receive is 1.0: every one of
/// its routes is a Games route in `TextScalePolicy.gameRoutePrefixes`,
/// which the root clamps to 1.0, and its dialogs and sheets take the scale
/// of the Games page below them. So 1.0 is the scale the fit is proven at;
/// 1.3 is run as a margin, for the day a Games route is let through.
///
/// The question's tutorial is fitted at 320x568 and 360x640 under both
/// themes by thirty_six_question_test ('on 320x568 every step shows its
/// target and the field, and Next takes a tap'), and not again here.
void main() {
  setUpAll(loadGameTestFonts);

  const longName = 'Bartholomew-James';
  const longQuestion =
      'If you could wake up tomorrow having gained one quality or ability, '
      'what would it be, how do you think it would change the way you love '
      'the people closest to you, and why would you choose that talent?';
  final longAnswer = thirtySixLongAnswer('I');
  final longTheirs = thirtySixLongAnswer('They');
  const sendFailed = 'Your answer could not be sent. Try again.';
  const removed = 'This answer was removed.';

  test('the long words are as long as the fit asks', () {
    expect(longQuestion.length, 200);
    expect(longAnswer.length, 400);
    expect(longTheirs.length, 400);
  });

  group('the list of screens', () {
    // The loading router's read waits on this, made and kept here.
    final screens = thirtySixPlayScreens(loadingHold: Completer<void>());

    test('every screen the brief names is in it, and no other', () {
      expect(screens, isNotEmpty);
      expect(
        screens.keys.toSet(),
        equals({
          // The gate: loading, sign-in and the error.
          'loading', 'signed_out', 'error',
          // The router's own.
          'ended', 'expired', 'not_found',
          // The question with nothing typed, with a failure line, with a
          // notice, and its tutorial.
          'question_empty', 'question_typed', 'question_failed',
          'question_swapped', 'question_partner_answered', 'question_coach',
          // The invitation, with a failure; the introduction.
          'invitation', 'invitation_sent', 'invitation_failed',
          'introduction',
          // The wait, and once the round is seen; the reveal, and with a
          // removed answer.
          'waiting', 'waiting_see_answers', 'reveal', 'reveal_removed',
          // The chapter's answers with rows, mid-chapter, empty, and a
          // removal in flight.
          'answers', 'answers_mid_chapter', 'answers_empty',
          'answers_removing',
          // Your journey in progress, complete and ended.
          'journey', 'journey_complete_list', 'journey_ended',
          // A chapter that could not be closed; both completions, with
          // and without a reflection, and with a start that failed.
          'chapter_not_closed', 'chapter_complete',
          'chapter_complete_reflection', 'chapter_complete_failed',
          'journey_complete', 'journey_complete_plain',
          'journey_complete_failed',
          // The landing page waiting on the partner.
          'landing_waiting',
        }),
      );
    });

    test('every step of a chapter names a screen in it', () {
      expect(ThirtySixStepKind.values, isNotEmpty);
      for (final kind in ThirtySixStepKind.values) {
        final name = thirtySixStepScreens[kind];
        expect(name, isNotNull, reason: '${kind.name} has no screen');
        expect(screens.keys, contains(name), reason: kind.name);
      }
    });

    for (final kind in ThirtySixStepKind.values) {
      testWidgets('the ${kind.name} step is what its screen shows', (
        tester,
      ) async {
        final screen = screens[thirtySixStepScreens[kind]];
        expect(screen, isNotNull, reason: '${kind.name} has no screen');
        await pumpThirtySixScreen(tester, screen!);

        // The step the router works out for itself, and the screen it
        // draws for that step.
        final on = thirtySixStepOn(tester);
        expect(on.step.kind, kind);
        final drawn =
            thirtySixStepScreen(
              on.step,
              on.chapter,
              onBack: () {},
              l: en,
            ).runtimeType;
        expect(
          find.descendant(
            of: find.byType(ThirtySixSessionRouterScreen),
            matching: find.byWidgetPredicate((w) => w.runtimeType == drawn),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('every play screen fits a small phone, its buttons in reach', () {
    ThirtySixChapterSnapshot asked(ThirtySixChapterSnapshot chapter, int n) =>
        thirtySixChanged(chapter, number: n, question: longQuestion);

    /// [screen] with every tutorial seen and user-a signed in now, as the
    /// question is pumped everywhere else.
    ThirtySixShellScreen played(ThirtySixShellScreen screen) =>
        thirtySixWithSignedInNow({
          'screen': thirtySixTutorialsSeen(screen),
        })['screen']!;

    Future<void> type(WidgetTester tester) async {
      await tester.enterText(find.byType(TextField), longAnswer);
      await tester.pumpAndSettle();
      expect(find.text(longAnswer), findsOneWidget);
    }

    final failingSubmit = MockThirtySixQuestionRepository();
    when(
      () => failingSubmit.submitAnswer(
        roundId: any(named: 'roundId'),
        userId: any(named: 'userId'),
        answerText: any(named: 'answerText'),
      ),
    ).thenThrow(Exception('offline'));

    ThirtySixShellScreen question({
      MockThirtySixQuestionRepository? repository,
      Future<void> Function(WidgetTester tester)? then,
    }) => played(
      routerScreen(
        asked(thirtySixQuestionSnapshot(), 5),
        partnerName: longName,
        repository: repository,
        then: then,
      ),
    );

    final waiting = routerScreen(
      asked(thirtySixWaitSnapshot(answer: longAnswer), 6),
      partnerName: longName,
    );

    ThirtySixShellScreen reveal({bool partnerRemoved = false}) =>
        thirtySixLookingAt(
          routerScreen(
            asked(
              thirtySixRevealSnapshot(
                mine: longAnswer,
                theirs: partnerRemoved ? null : longTheirs,
                removed: partnerRemoved,
              ),
              5,
            ),
            partnerName: longName,
          ),
          'r5',
        );

    final submit = find.widgetWithText(GamePrimaryButton, 'Submit answer');
    final skip = find.widgetWithText(GameSecondaryButton, 'Skip question');
    final join = find.widgetWithText(GamePrimaryButton, GameStrings.join);
    final notNow = find.widgetWithText(GameSecondaryButton, 'Not now');
    final soFar = find.widgetWithText(
      GameSecondaryButton,
      'See answers so far',
    );
    final next = find.widgetWithText(GamePrimaryButton, GameStrings.next);
    final completePinned = [
      find.descendant(
        of: find.byType(GameCompleteScreen),
        matching: find.byType(GamePrimaryButton),
      ),
      find.widgetWithText(GameSecondaryButton, GameStrings.backToGames),
    ];
    final card = find.byType(ThirtySixQuestionCard);

    /// Each screen; what is pinned under it (its buttons, and the failure
    /// line above them), in order; the first thing of its own that must
    /// show above them; and the last, which scrolling the body to its end
    /// brings whole above them.
    final cases = <
      String,
      ({
        ThirtySixShellScreen screen,
        List<Finder> pinned,
        Finder lead,
        Finder? last,
      })
    >{
      'invitation': (
        screen: routerScreen(thirtySixInvitedSnapshot(), partnerName: longName),
        pinned: [join, notNow],
        lead: find.byKey(const ValueKey('game-invite-status')),
        last: null,
      ),
      // The pinned bottom is a line taller: the failure line over Join.
      'invitation_failed': (
        screen: thirtySixInvitationFailed(partnerName: longName),
        pinned: [find.text(GameStrings.notThrough), join, notNow],
        lead: find.byKey(const ValueKey('game-invite-status')),
        last: null,
      ),
      'invitation_sent': (
        screen: routerScreen(thirtySixSentSnapshot(), partnerName: longName),
        pinned: [
          find.widgetWithText(GamePrimaryButton, 'Start answering'),
          find.widgetWithText(GameSecondaryButton, 'Cancel invitation'),
        ],
        lead: find.byKey(const ValueKey('game-invite-status')),
        last: null,
      ),
      'introduction': (
        screen: routerScreen(thirtySixJoinedSnapshot(), partnerName: longName),
        pinned: [find.widgetWithText(GamePrimaryButton, 'Begin')],
        lead: find.byType(GameMessage),
        last: null,
      ),
      'question_empty': (
        screen: question(),
        pinned: [submit, skip],
        lead: card,
        last: null,
      ),
      'question_typed': (
        screen: question(then: type),
        pinned: [submit, skip],
        // Typing scrolls the field into view: the field is what shows.
        lead: find.byType(TextField),
        last: null,
      ),
      'question_failed': (
        screen: question(
          repository: failingSubmit,
          then: (tester) async {
            await type(tester);
            await tester.tap(submit);
            await tester.pumpAndSettle();
            expect(find.text(sendFailed), findsOneWidget);
          },
        ),
        pinned: [find.text(sendFailed), submit, skip],
        lead: find.byType(TextField),
        last: null,
      ),
      'waiting': (
        screen: waiting,
        pinned: [soFar],
        lead: card,
        last: find.text('$longName sees your answer once they have answered.'),
      ),
      'waiting_see_answers': (
        screen: thirtySixSeenAnsweredByEach(waiting),
        // See the answers alone once the round is seen (final review, F10).
        pinned: [find.widgetWithText(GamePrimaryButton, 'See the answers')],
        lead: card,
        last: find.text('Your answers are ready.'),
      ),
      'reveal': (
        screen: reveal(),
        pinned: [next],
        lead: card,
        last: find.text(longTheirs),
      ),
      'reveal_removed': (
        screen: reveal(partnerRemoved: true),
        pinned: [next],
        lead: card,
        last: find.text(removed),
      ),
      'chapter_complete': (
        screen: thirtySixChapterEnd(partnerName: longName),
        pinned: completePinned,
        lead: find.text('Chapter 2: Deeper'),
        last: find.widgetWithText(GameSecondaryButton, 'View answers'),
      ),
      'chapter_complete_reflection': (
        screen: thirtySixChapterEnd(
          partnerName: longName,
          reflection: thirtySixChapterObservation,
        ),
        pinned: completePinned,
        lead: find.text('Chapter 2: Deeper'),
        last: find.widgetWithText(GameSecondaryButton, 'View answers'),
      ),
      'chapter_complete_failed': (
        screen: thirtySixChapterEnd(partnerName: longName, inviteFails: true),
        pinned: completePinned,
        lead: find.text('Chapter 2: Deeper'),
        last: find.text(thirtySixInviteFailed),
      ),
      'journey_complete': (
        screen: thirtySixJourneyEnd(
          partnerName: longName,
          reflection: thirtySixJourneyObservation,
        ),
        pinned: completePinned,
        lead: find.text('36 Questions'),
        last: find.text(thirtySixJourneyObservation),
      ),
      'journey_complete_failed': (
        screen: thirtySixJourneyEnd(
          partnerName: longName,
          reflection: thirtySixJourneyObservation,
          startFails: true,
        ),
        pinned: completePinned,
        lead: find.text('36 Questions'),
        last: find.text(thirtySixInviteFailed),
      ),
      // Between chapters, so the partner's name is on a row.
      'journey': (
        screen: thirtySixJourneyScreen((journey) {
          journey
            ..journey = thirtySixJourneyWith(completed: 1)
            ..chapters = [thirtySixJourneySession('s1', 1, 'completed')]
            ..completed = {1: 's1'};
        }, partnerName: longName),
        pinned: const [],
        lead: find.text('Chapter 2 of 3'),
        last: find.text('Chapter 3: Vulnerable'),
      ),
      'answers': (
        screen: thirtySixAnswersScreen(
          thirtySixSnapshot(
            status: 'completed',
            rounds: [
              ThirtySixRoundView(
                id: 'r1',
                number: 1,
                question: longQuestion,
                bothAnswered: true,
                myAnswerId: 'a-me-1',
                myAnswer: longAnswer,
                partnerAnswer: longTheirs,
              ),
              thirtySixRoundView(
                number: 2,
                bothAnswered: true,
                partnerAnswerRemoved: true,
              ),
              thirtySixRoundView(number: 3, bothAnswered: true),
            ],
          ),
          partnerName: longName,
        ),
        pinned: const [],
        lead: find.text(longQuestion),
        last: find.text('Their answer 3'),
      ),
    };

    test('every play screen is fitted', () {
      expect(cases, isNotEmpty);
      expect(fitThemes, isNotEmpty);
    });

    const small = Size(320, 568);
    const compact = Size(360, 640);

    /// Breaks only at 1.3, the margin, which no 36 Questions screen can get
    /// today: skipped, with what breaks in the test's name, so the suite
    /// stays green at the scale a game screen does get. Each passes at 1.0
    /// on the same surface.
    const marginOnly = <String, String>{};

    for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
      for (final (surface, surfaceName) in [
        (small, '320x568'),
        (compact, '360x640'),
      ]) {
        for (final textScale in [1.0, 1.3]) {
          for (final MapEntry(key: name, value: fit) in cases.entries) {
            final margin = textScale > 1;
            final breaks = margin ? marginOnly['$name@$surfaceName'] : null;
            testWidgets('$name fits $surfaceName at text ${textScale}x'
                '${margin ? ' (margin)' : ''}'
                '${fitThemeSuffix(themeName, theme)}'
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
              // The introduction names the chapter, not the partner.
              if (name != 'introduction') {
                expect(find.textContaining(longName), findsWidgets);
              }

              // No overflow; the pinned controls each whole on screen, in
              // order, their words inside them; the screen's own content
              // in view above them.
              expectFits(
                tester,
                surface: surface,
                pinned: fit.pinned,
                lead: fit.lead,
              );

              // Scrolled to its end, the body's last words sit whole above
              // the pinned controls.
              final last = fit.last;
              if (last != null) {
                final room = await _scrollToTheEnd(tester);
                expect(last, findsOneWidget);
                final rect = tester.getRect(last);
                final floor =
                    fit.pinned.isEmpty
                        ? room.bottom
                        : math.min(
                          room.bottom,
                          tester.getRect(fit.pinned.first).top,
                        );
                expect(rect.bottom, lessThanOrEqualTo(floor + 0.5));
                // Its last line is in view; and it is whole in the body
                // when it takes half the body or less. A 400-character
                // answer near the body's height (at 1.3) is read as it
                // scrolls.
                expect(rect.bottom, greaterThanOrEqualTo(room.top + 24));
                if (rect.height <= (floor - room.top) / 2) {
                  expect(rect.top, greaterThanOrEqualTo(room.top - 0.5));
                }
              }
              expect(tester.takeException(), isNull);
            }, skip: breaks != null);
          }
        }
      }
    }

    // An SE-class phone with its keyboard up.
    for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
      testWidgets('the question with the keyboard up: Submit answer and the '
          'caret line are on screen above it'
          '${fitThemeSuffix(themeName, theme)}', (tester) async {
        const keyboard = 260.0;
        tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
        addTearDown(tester.view.resetViewInsets);
        await pumpGameScreen(
          tester,
          cases['question_typed']!.screen,
          size: small,
          theme: theme,
        );
        expect(tester.takeException(), isNull);
        final above = small.height - keyboard;

        final button = tester.getRect(submit);
        expect(button.top, greaterThanOrEqualTo(0));
        expect(button.bottom, lessThanOrEqualTo(above));
        expect(submit.hitTestable(), findsOneWidget);

        // The line the caret is on: on screen, above Submit, so what is
        // typed next is seen.
        final editable =
            tester.allRenderObjects.whereType<RenderEditable>().single;
        final selection = editable.selection;
        expect(selection, isNotNull);
        expect(selection!.extentOffset, longAnswer.length);
        final caret = editable.getLocalRectForCaret(selection.extent);
        final top = editable.localToGlobal(caret.topLeft).dy;
        final bottom = editable.localToGlobal(caret.bottomLeft).dy;
        expect(top, greaterThanOrEqualTo(0));
        expect(bottom, lessThanOrEqualTo(button.top));
        expect(bottom, lessThanOrEqualTo(above));
      });
    }

    // The same with a line above Submit: a send that failed, and no skips
    // left. Typed on after it shows, the caret's line is still in what the
    // body shows.
    for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
      for (final above in ['failure line', 'no skips notice']) {
        testWidgets('the question with the keyboard up and a $above over '
            'Submit: the caret line is on screen'
            '${fitThemeSuffix(themeName, theme)}', (tester) async {
          const keyboard = 260.0;
          tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
          addTearDown(tester.view.resetViewInsets);
          final failure = above == 'failure line';
          await pumpGameScreen(
            tester,
            played(
              routerScreen(
                thirtySixChanged(
                  thirtySixQuestionSnapshot(),
                  number: 5,
                  question: longQuestion,
                  skipsUsed: failure ? 0 : 2,
                ),
                partnerName: longName,
                repository: failure ? failingSubmit : null,
              ),
            ),
            size: small,
            theme: theme,
          );
          await type(tester);
          final String line;
          if (failure) {
            await tester.tap(submit);
            line = sendFailed;
          } else {
            await tester.tap(skip);
            line = 'No skips left. You share two per chapter.';
          }
          await tester.pumpAndSettle();
          expect(find.text(line), findsOneWidget);
          if (failure) {
            // Two lines at this width: the case the review measured.
            final style = tester.widget<Text>(find.text(line)).style;
            final lineHeight =
                (style?.fontSize ?? 14) * (style?.height ?? 1.0);
            expect(
              tester.getRect(find.text(line)).height,
              greaterThan(lineHeight * 1.5),
            );
          }
          // Typed on: what is typed next must be seen.
          await tester.enterText(
            find.byType(TextField),
            '${longAnswer.substring(0, 300)} more',
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          final button = tester.getRect(submit);
          expect(button.bottom, lessThanOrEqualTo(small.height - keyboard));
          final body = tester.getRect(
            find
                .descendant(
                  of: find.byType(GameContentWidth),
                  matching: find.byType(SingleChildScrollView),
                )
                .first,
          );
          expect(body.height, greaterThan(0));
          // The caret's line: the box of the last character typed, which
          // the caret stands after.
          final editable =
              tester.allRenderObjects.whereType<RenderEditable>().single;
          final extent = editable.selection!.extentOffset;
          final boxes = editable.getBoxesForSelection(
            TextSelection(baseOffset: extent - 1, extentOffset: extent),
          );
          expect(boxes, isNotEmpty);
          final top = editable.localToGlobal(Offset(0, boxes.last.top)).dy;
          final bottom =
              editable.localToGlobal(Offset(0, boxes.last.bottom)).dy;
          expect(top, greaterThanOrEqualTo(body.top - 0.5));
          expect(bottom, lessThanOrEqualTo(body.bottom + 0.5));
          expect(bottom, lessThanOrEqualTo(tester.getRect(find.text(line)).top));
        });
      }
    }
  });

  group('everything written can be read where it sits, on every screen', () {
    final lightApps = <String, ThemeData>{
      'ThemeData.light()': ThemeData.light(),
      'AppTheme.lightTheme': AppTheme.lightTheme,
    };
    // The loading router's read waits on this, made and kept here.
    final screens = thirtySixPlayScreens(loadingHold: Completer<void>());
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
        await pumpThirtySixScreen(tester, screen, theme: theme);

        // A primary button that takes no tap (Submit answer before
        // anything is typed, Waiting for Ama on the landing page) is
        // dimmed on purpose: its label is held to 3:1, judged by the
        // button it is drawn in. The control: those buttons are inactive
        // exactly there.
        final inactive = inactivePrimaryLabels(tester);
        if (name == 'question_empty') {
          expect(inactive, contains('Submit answer'));
        }
        if (name == 'question_typed') {
          expect(inactive, isNot(contains('Submit answer')));
        }
        if (name == 'landing_waiting') {
          expect(inactive, contains('Waiting for Ama'));
        }

        // Every scrolling body is judged again down to its end.
        final ink = await inkDownToTheEnd(
          tester,
          theme: thirtySixTheme,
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
        // The control: the top of the body is on the purple, where the
        // ground's contrast would not hold.
        expect(
          thirtySixBackdropAt(0, phone.height).computeLuminance(),
          greaterThan(GameTheme.ground.computeLuminance() * 10),
        );
        expect(inkBelowItsBar(ink), isEmpty);
        expect(tester.takeException(), isNull);
      });
    }
  });
}

/// Every vertical scrolling body on the screen, scrolled to its end; and
/// where the outermost of them sits on screen.
Future<Rect> _scrollToTheEnd(WidgetTester tester) async {
  final scrollables = [
    for (final state in tester.stateList<ScrollableState>(
      find.descendant(
        of: find.byType(GameContentWidth),
        matching: find.byType(Scrollable),
      ),
    ))
      if (state.position.axis == Axis.vertical) state,
  ];
  expect(scrollables, isNotEmpty);
  for (final state in scrollables) {
    state.position.jumpTo(state.position.maxScrollExtent);
    await tester.pumpAndSettle();
  }
  final body = scrollables.first.context.findRenderObject()! as RenderBox;
  return body.localToGlobal(Offset.zero) & body.size;
}
