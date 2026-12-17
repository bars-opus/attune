import 'dart:async';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_chapter.dart';
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_journey.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_completion_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_journey_completion_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_session_router_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../platform/support/game_alone_host.dart';
import 'thirty_six_fakes.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Chapter [chapter] with every question answered by each and revealed:
/// the chapter's end, as the router reads it. [status] is 'active' before
/// it is closed and 'completed' after.
ThirtySixChapterSnapshot thirtySixEndSnapshot({
  String sessionId = 's1',
  int chapter = 2,
  String status = 'active',
}) => thirtySixSnapshot(
  sessionId: sessionId,
  chapter: chapter,
  status: status,
  mine: 12,
  revealed: 12,
);

/// The journey j1 as the chapter's end reads it after the close
/// (getJourney, then getJourneyChapters while it is in progress): [journey]
/// and its newest sessions [chapters]. With [fail] every read throws.
/// Returns the journeys read, in order.
List<String> stubThirtySixJourneyNow(
  MockThirtySixQuestionRepository repository, {
  required ThirtySixQuestionJourney? journey,
  List<ThirtySixQuestionChapter> chapters = const [],
  bool fail = false,
}) {
  final read = <String>[];
  when(() => repository.getJourney(any())).thenAnswer((invocation) async {
    read.add(invocation.positionalArguments.first as String);
    if (fail) throw Exception('offline');
    return journey;
  });
  when(() => repository.getJourneyChapters(any())).thenAnswer((_) async {
    if (fail) throw Exception('offline');
    return chapters;
  });
  return read;
}

/// completeChapter answers for chapter [chapter] of j1, the journey
/// complete or not. [before] runs as each is asked, before it answers or
/// fails; [then] as one goes through. [fail] of them throw first. Returns
/// how many were asked for.
///
/// The journey then reads as the close says (stubThirtySixJourneyNow):
/// complete, or in progress with this chapter done, its next one next and
/// nothing in play. A test that wants it otherwise stubs it after this.
ValueNotifier<int> stubThirtySixClose(
  MockThirtySixQuestionRepository repository, {
  int chapter = 2,
  bool journeyCompleted = false,
  int fail = 0,
  FutureOr<void> Function()? before,
  FutureOr<void> Function()? then,
}) {
  stubThirtySixJourneyNow(
    repository,
    journey:
        journeyCompleted
            ? thirtySixJourney(status: 'completed')
            : thirtySixJourney(completed: chapter),
  );
  final asked = ValueNotifier<int>(0);
  var failing = fail;
  when(() => repository.completeChapter(any())).thenAnswer((_) async {
    asked.value++;
    await before?.call();
    if (failing > 0) {
      failing--;
      throw Exception('Chapter is not complete');
    }
    await then?.call();
    return (
      journeyId: 'j1',
      chapter: chapter,
      journeyCompleted: journeyCompleted,
    );
  });
  return asked;
}

/// The reflections: [chapter] is the chapter's observation as read (none
/// when null), [chapterGenerated] the one generated when none is read;
/// [journey] the journey's as read, [journeyGenerated] the one generated.
/// With [fail] every read and generation throws.
void stubThirtySixReflections(
  MockThirtySixQuestionRepository repository, {
  String? chapter,
  String? chapterGenerated,
  String? journey,
  String? journeyGenerated,
  bool fail = false,
}) {
  when(
    () => repository.getChapterReflection(
      journeyId: any(named: 'journeyId'),
      chapter: any(named: 'chapter'),
    ),
  ).thenAnswer((_) async {
    if (fail) throw Exception('offline');
    return chapter == null ? null : {'observation': chapter};
  });
  when(
    () => repository.generateChapterReflection(
      journeyId: any(named: 'journeyId'),
      chapter: any(named: 'chapter'),
    ),
  ).thenAnswer((_) async {
    if (fail) throw Exception('offline');
    return {'observation': chapterGenerated, 'confidence': 'low'};
  });
  when(
    () => repository.getJourneyReflection(journeyId: any(named: 'journeyId')),
  ).thenAnswer((_) async {
    if (fail) throw Exception('offline');
    return {'observation': journey, 'confidence': 'high', 'is_hidden': false};
  });
  when(
    () => repository.generateJourneyReflection(
      journeyId: any(named: 'journeyId'),
    ),
  ).thenAnswer((_) async {
    if (fail) throw Exception('offline');
    return {'observation': journeyGenerated, 'confidence': 'low'};
  });
}

/// sendContinuationInvite answers an invited session [sessionId] for the
/// chapter asked for; [then] runs as the server takes it. [fail] of them
/// throw first. Returns the chapters asked for, in order.
List<int> stubThirtySixInvite(
  MockThirtySixQuestionRepository repository, {
  String sessionId = 's2',
  int fail = 0,
  FutureOr<void> Function()? then,
}) {
  final asked = <int>[];
  var failing = fail;
  when(
    () => repository.sendContinuationInvite(
      journeyId: any(named: 'journeyId'),
      relationshipId: any(named: 'relationshipId'),
      initiatorId: any(named: 'initiatorId'),
      chapter: any(named: 'chapter'),
      locale: any(named: 'locale'),
    ),
  ).thenAnswer((invocation) async {
    final chapter = invocation.namedArguments[#chapter] as int;
    asked.add(chapter);
    if (failing > 0) {
      failing--;
      throw Exception('offline');
    }
    await then?.call();
    return thirtySixChapter(
      sessionId: sessionId,
      journeyId: invocation.namedArguments[#journeyId] as String,
      chapterNumber: chapter,
      status: 'invited',
    );
  });
  return asked;
}

/// The labels of the opener's buttons.
const String openChapterLabel = 'open the chapter';
const String openJourneyLabel = 'open the journey';
const String openOldRouteLabel = 'open the old route';

/// 36 Questions in a GoRouter, as the app routes it, under reduced motion.
///
/// The first page opens chapter s1 through `thirtySixSession` (the real
/// session router), the journey's end through `thirtySixJourneyCompletion`
/// for s1, or chapter 2 of s1 through the older
/// `thirtySixChapterCompletion` route, so Back has somewhere to go. The
/// chapter's answers (`thirtySixChapterHistory`) are a stand-in showing
/// `opened:thirtySixChapterHistory:<sessionId>:<chapter>`.
Widget thirtySixCompletionApp({
  required SharedPreferences prefs,
  required List<Override> overrides,
  FakeSoundService? sound,
  ThemeData? theme,
}) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const _Opener()),
      GoRoute(
        path: '/thirtySixSession',
        name: 'thirtySixSession',
        builder:
            (context, state) =>
                ThirtySixSessionRouterScreen(sessionId: state.extra! as String),
      ),
      GoRoute(
        path: '/thirtySixJourneyCompletion',
        name: 'thirtySixJourneyCompletion',
        builder:
            (context, state) => ThirtySixJourneyCompletionScreen(
              sessionId: state.extra! as String,
            ),
      ),
      GoRoute(
        path: '/thirtySixChapterCompletion',
        name: 'thirtySixChapterCompletion',
        builder: (context, state) {
          final args = state.extra! as ({String sessionId, int chapter});
          return ThirtySixChapterCompletionScreen(
            sessionId: args.sessionId,
            chapter: args.chapter,
          );
        },
      ),
      GoRoute(
        path: '/thirtySixChapterHistory',
        name: 'thirtySixChapterHistory',
        builder: (context, state) {
          final args = state.extra! as ({String sessionId, int chapter});
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Text(
                'opened:thirtySixChapterHistory:${args.sessionId}:'
                '${args.chapter}',
              ),
            ),
          );
        },
      ),
      gamesHubStandIn(),
    ],
  );

  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      soundServiceProvider.overrideWithValue(sound ?? FakeSoundService()),
      hapticsProvider.overrideWithValue(FakeHaptics()),
      ...overrides,
    ],
    child: MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      theme: theme ?? ThemeData(fontFamily: 'Roboto'),
      routerConfig: router,
      builder:
          (context, app) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: app!,
          ),
    ),
  );
}

class _Opener extends StatelessWidget {
  const _Opener();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed:
                  () => context.pushNamed('thirtySixSession', extra: 's1'),
              child: const Text(openChapterLabel),
            ),
            ElevatedButton(
              onPressed:
                  () => context.pushNamed(
                    'thirtySixJourneyCompletion',
                    extra: 's1',
                  ),
              child: const Text(openJourneyLabel),
            ),
            ElevatedButton(
              onPressed:
                  () => context.pushNamed(
                    'thirtySixChapterCompletion',
                    extra: (sessionId: 's1', chapter: 2),
                  ),
              child: const Text(openOldRouteLabel),
            ),
          ],
        ),
      ),
    );
  }
}
