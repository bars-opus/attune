import 'dart:async';

import 'package:attune/features/games/thirty_six_questions/data/repositories/thirty_six_question_repository.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_session_router_screen.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../platform/support/controlled_live.dart';
import '../../platform/support/game_test_support.dart';
import '../../platform/support/ink_where_it_sits.dart';
import '../../platform/support/shell_screen.dart';
import 'thirty_six_fakes.dart';

/// One of 36 Questions' screens, as a test pumps it.
typedef ThirtySixShellScreen = GameShellScreen;

/// The session router over [snapshot] (null: no such chapter), for
/// user-a (null: signed out), with the partner named [partnerName].
///
/// [calls] answers the reads (made over [snapshot] when left out), [live]
/// drives the live events (a silent one when left out), [repository]
/// answers the writes. Under ScreenUtilInit, as the app sets it up: the
/// screens not yet redrawn still size themselves through it.
ThirtySixShellScreen routerScreen(
  ThirtySixChapterSnapshot? snapshot, {
  String? partnerName = 'Ama',
  ControlledLive? live,
  FakeThirtySixSessionCalls? calls,
  ThirtySixQuestionRepository? repository,
  String? userId = 'user-a',
  String sessionId = 's1',
  Future<void> Function(WidgetTester tester)? then,
}) {
  final reading = calls ?? (FakeThirtySixSessionCalls());
  if (calls == null) reading.snapshots[sessionId] = snapshot;
  return (
    build:
        () => ScreenUtilInit(
          designSize: phone,
          builder:
              (_, __) => ThirtySixSessionRouterScreen(sessionId: sessionId),
        ),
    overrides:
        () => [
          ...thirtySixOverrides(
            repository: repository ?? MockThirtySixQuestionRepository(),
            calls: reading,
            userId: userId,
            partnerName: partnerName,
          ),
          (live ?? ControlledLive()).override,
        ],
    then: then,
  );
}

/// The screens the session router draws itself, settled under reduced
/// motion: a chapter ended, an invitation that ran out, a chapter not
/// found, a read that failed (with Try again), and signed out.
Map<String, ThirtySixShellScreen> thirtySixRouterScreens() => {
  'ended': routerScreen(
    thirtySixSnapshot(status: 'abandoned', abandonReason: 'user_initiated'),
  ),
  'expired': routerScreen(
    thirtySixSnapshot(
      status: 'abandoned',
      abandonReason: 'invite_expired',
      viewerStarted: false,
    ),
  ),
  'not_found': routerScreen(null),
  'error': routerScreen(
    thirtySixSnapshot(),
    calls: FakeThirtySixSessionCalls()..failReads = 1000,
    then: (tester) async {
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    },
  ),
  'signed_out': routerScreen(thirtySixSnapshot(), userId: null),
};

/// The router while its first read has not come back.
ThirtySixShellScreen thirtySixLoadingRouter() => routerScreen(
  thirtySixSnapshot(),
  calls:
      FakeThirtySixSessionCalls()
        ..snapshots['s1'] = thirtySixSnapshot()
        ..hold = Completer<void>(),
);

/// Pumps [screen] on [size], settled. [theme] is the app's theme, as
/// [gameHost] takes it.
Future<void> pumpThirtySixScreen(
  WidgetTester tester,
  ThirtySixShellScreen screen, {
  Size size = phone,
  bool reduceMotion = true,
  ThemeData? theme,
}) => pumpGameScreen(
  tester,
  screen,
  size: size,
  reduceMotion: reduceMotion,
  theme: theme,
);

/// Every word in a screen's body, and how well each can be read on what
/// it is drawn on, on 36 Questions' purple.
List<({String text, double contrast, double needed})> thirtySixInkWhereItSits(
  WidgetTester tester,
) => inkWhereItSits(tester, theme: thirtySixTheme);

/// The backdrop's colour at [y] on a screen [height] tall.
Color thirtySixBackdropAt(double y, double height) =>
    gameBackdropAt(thirtySixTheme, y, height);

/// A chapter-2 invitation as the partner it was sent to reads it.
ThirtySixChapterSnapshot thirtySixInvitedSnapshot() =>
    thirtySixSnapshot(chapter: 2, status: 'invited', viewerStarted: false);

/// The same invitation as its sender reads it.
ThirtySixChapterSnapshot thirtySixSentSnapshot() =>
    thirtySixSnapshot(chapter: 2, status: 'invited', viewerStarted: true);

/// Chapter 2 joined, nothing answered: the introduction.
ThirtySixChapterSnapshot thirtySixJoinedSnapshot({bool viewerStarted = false}) =>
    thirtySixSnapshot(
      chapter: 2,
      status: 'active',
      viewerStarted: viewerStarted,
    );

/// The invitation's two faces and the introduction, through the router,
/// with the partner named [partnerName].
Map<String, ThirtySixShellScreen> thirtySixInvitationScreens({
  String? partnerName = 'Ama',
}) => {
  'invitation': routerScreen(
    thirtySixInvitedSnapshot(),
    partnerName: partnerName,
  ),
  'invitation_sent': routerScreen(
    thirtySixSentSnapshot(),
    partnerName: partnerName,
  ),
  'introduction': routerScreen(
    thirtySixJoinedSnapshot(),
    partnerName: partnerName,
  ),
};
