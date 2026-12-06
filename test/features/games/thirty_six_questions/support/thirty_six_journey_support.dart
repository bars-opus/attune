import 'dart:async';

import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    as hub;
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_chapter.dart';
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_journey.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_completed_chapters.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_history_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_journey_overview_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_session_router_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../platform/support/game_test_support.dart';
import '../../platform/support/route_recorder.dart';

/// What Your journey reads, answered by the test: the journey, its newest
/// session of each chapter, and each chapter's completed session. It also
/// drives the couple's session events.
///
/// [journey] answers each read of the journey (none: not found); [chapters]
/// and [completed] the other two. [failReads] journey reads fail before one
/// goes through, and [failChapters] chapters reads; while [hold] is set, a
/// journey read waits for it, and while [holdCompleted] is set, a read of
/// the completed sessions. Close it in a tear-down.
class FakeThirtySixJourneyReads {
  ThirtySixQuestionJourney? journey = thirtySixJourneyWith();
  List<ThirtySixQuestionChapter> chapters = const [];
  Map<int, String> completed = const {};

  int failReads = 0;
  int failChapters = 0;
  Completer<void>? hold;
  Completer<void>? holdCompleted;

  /// Every journey read, in order; and how many of the other two.
  final List<String> journeyReads = [];
  int chapterReads = 0;
  int completedReads = 0;

  final StreamController<void> _events = StreamController<void>.broadcast();

  /// A change to one of the couple's game sessions (the partner joined, or
  /// ended the journey).
  void event() => _events.add(null);

  Future<void> close() => _events.close();

  List<Override> overrides() => [
    thirtySixJourneyProvider.overrideWith((ref, journeyId) async {
      journeyReads.add(journeyId);
      final held = hold;
      if (held != null) await held.future;
      if (failReads > 0) {
        failReads--;
        throw Exception('network down');
      }
      return journey;
    }),
    journeyChaptersProvider.overrideWith((ref, journeyId) async {
      chapterReads++;
      if (failChapters > 0) {
        failChapters--;
        throw Exception('network down');
      }
      return chapters;
    }),
    thirtySixCompletedChaptersProvider.overrideWith((ref, journeyId) async {
      completedReads++;
      final held = holdCompleted;
      if (held != null) await held.future;
      return completed;
    }),
    hub.gameSessionEventsProvider.overrideWith((ref) => _events.stream),
  ];
}

/// When a chapter of the fixtures' journeys was finished.
///
/// Midday UTC: the same day wherever the test runs.
final DateTime thirtySixFinishedOn = DateTime.utc(2026, 11, 20, 12);

/// Journey j1 with the first [completed] chapters finished on
/// [thirtySixFinishedOn]; [status] as the server keeps it.
ThirtySixQuestionJourney thirtySixJourneyWith({
  int completed = 0,
  String status = 'in_progress',
}) {
  return ThirtySixQuestionJourney(
    id: 'j1',
    relationshipId: 'rel-1',
    status: status,
    chapter1CompletedAt: completed >= 1 ? thirtySixFinishedOn : null,
    chapter2CompletedAt: completed >= 2 ? thirtySixFinishedOn : null,
    chapter3CompletedAt: completed >= 3 ? thirtySixFinishedOn : null,
    createdAt: DateTime.utc(2026, 11, 1),
    updatedAt: DateTime.utc(2026, 11, 20),
  );
}

/// A chapter session of j1 as getJourneyChapters returns one.
ThirtySixQuestionChapter thirtySixJourneySession(
  String sessionId,
  int chapter,
  String status,
) {
  return ThirtySixQuestionChapter(
    sessionId: sessionId,
    journeyId: 'j1',
    chapterNumber: chapter,
    status: status,
    createdAt: DateTime.utc(2026, 11, 21),
  );
}

/// The label of the opener's button.
const String openYourJourneyLabel = 'open your journey';

/// The label of the page under the opener, with [thirtySixJourneyApp]'s
/// `underOpener`.
const String openOpenerLabel = 'open the opener';

/// Your journey for j1 in a GoRouter, as the app routes it, under reduced
/// motion: pushed over an opener with [opener], so there is somewhere to go
/// back to, or the first page without. `thirtySixSession` is the real
/// session router and `thirtySixChapterHistory` the real chapter's answers.
///
/// With [underOpener], the opener is itself pushed over a first page, so a
/// screen that went back one page too many shows it.
Widget thirtySixJourneyApp({
  required SharedPreferences prefs,
  required List<Override> overrides,
  bool opener = true,
  bool underOpener = false,
  ThemeData? theme,
}) {
  return gameRouterHost(
    prefs: prefs,
    overrides: overrides,
    theme: theme,
    home: thirtySixStill(
      underOpener
          ? const _UnderOpener()
          : opener
          ? const _Opener()
          : const ThirtySixJourneyOverviewScreen(journeyId: 'j1'),
    ),
    routes: [
      GoRoute(
        path: '/thirtySixJourneyOpener',
        name: 'thirtySixJourneyOpener',
        builder: (context, state) => thirtySixStill(const _Opener()),
      ),
      GoRoute(
        path: '/thirtySixJourneyOverview',
        name: 'thirtySixJourneyOverview',
        builder:
            (context, state) => thirtySixStill(
              ThirtySixJourneyOverviewScreen(journeyId: state.extra! as String),
            ),
      ),
      GoRoute(
        path: '/thirtySixSession',
        name: 'thirtySixSession',
        builder:
            (context, state) => thirtySixStill(
              ScreenUtilInit(
                designSize: phone,
                builder:
                    (_, __) => ThirtySixSessionRouterScreen(
                      sessionId: state.extra! as String,
                    ),
              ),
            ),
      ),
      GoRoute(
        path: '/thirtySixChapterHistory',
        name: 'thirtySixChapterHistory',
        builder: (context, state) {
          final args = state.extra! as ({String sessionId, int chapter});
          return thirtySixStill(
            ThirtySixChapterHistoryScreen(
              sessionId: args.sessionId,
              chapter: args.chapter,
            ),
          );
        },
      ),
    ],
  );
}

/// [child] under reduced motion: a page of a router host, whose app sets
/// none, settles.
Widget thirtySixStill(Widget child) => Builder(
  builder:
      (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child,
      ),
);

class _UnderOpener extends StatelessWidget {
  const _UnderOpener();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () => context.pushNamed('thirtySixJourneyOpener'),
          child: const Text(openOpenerLabel),
        ),
      ),
    );
  }
}

class _Opener extends StatelessWidget {
  const _Opener();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed:
              () => context.pushNamed('thirtySixJourneyOverview', extra: 'j1'),
          child: const Text(openYourJourneyLabel),
        ),
      ),
    );
  }
}
