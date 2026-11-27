import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_session_router_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../platform/support/game_test_support.dart';

/// The routes 36 Questions' landing page pushes, each a stand-in showing
/// `opened:<name>:<detail>`: `thirtySixSession` (detail: the session id;
/// left out when [realRouter] is set), `thirtySixChapterHistory` (detail:
/// `<sessionId>:<chapter>`) and `thirtySixJourneyOverview` (detail: the
/// journey id). Each can be popped.
///
/// With [realRouter], `thirtySixSession` is the real session router, under
/// reduced motion and under ScreenUtilInit as the app sets it up: the
/// screens not yet redrawn still size themselves through it.
List<RouteBase> thirtySixStandIns({bool realRouter = false}) {
  GoRoute standIn(String name, String path, String Function(Object?) detail) =>
      GoRoute(
        path: path,
        name: name,
        builder:
            (context, state) => Scaffold(
              appBar: AppBar(),
              body: Center(child: Text('opened:$name:${detail(state.extra)}')),
            ),
      );

  return [
    if (realRouter)
      GoRoute(
        path: '/stand-in/thirty-six-session',
        name: 'thirtySixSession',
        builder:
            (context, state) => MediaQuery(
              // Under reduced motion, as the router's own tests run it: its
              // waiting mark holds still, so a test can settle.
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: ScreenUtilInit(
                designSize: phone,
                builder:
                    (_, __) => ThirtySixSessionRouterScreen(
                      sessionId: state.extra! as String,
                    ),
              ),
            ),
      )
    else
      standIn(
        'thirtySixSession',
        '/stand-in/thirty-six-session',
        (extra) => '$extra',
      ),
    standIn('thirtySixChapterHistory', '/stand-in/thirty-six-history', (extra) {
      final args = extra! as ({String sessionId, int chapter});
      return '${args.sessionId}:${args.chapter}';
    }),
    standIn(
      'thirtySixJourneyOverview',
      '/stand-in/thirty-six-journey',
      (extra) => '$extra',
    ),
  ];
}
