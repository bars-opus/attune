import '../support/en.dart';
import 'dart:async';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/providers/locale_provider.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_journey.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/start_thirty_six.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_test_support.dart';
import '../platform/support/ink_where_it_sits.dart';
import 'support/thirty_six_fakes.dart';

/// Starting a journey and inviting to a chapter: where the couple stands is
/// read again first, a second journey is never made, the questions asked
/// and their answers, and what each failure throws.
void main() {
  setUpAll(loadGameTestFonts);

  const newTitle = 'Start a new journey?';
  const newBody =
      'You and Ama begin again at Chapter 1. Ama gets an invitation.';
  const chapterTitle = 'Invite Ama to Chapter 2?';
  const chapterBody = 'Chapter 2: Deeper. 12 questions, about 20 minutes.';

  late MockThirtySixQuestionRepository repository;
  late FakeThirtySixSessionCalls calls;

  /// What each run of a start came to: the session's id, or what it threw.
  late List<Object> outcomes;

  /// Answers each relationship read; counts them.
  late FutureOr<String?> Function() relationship;
  late int relationshipReads;

  setUp(() {
    repository = MockThirtySixQuestionRepository();
    calls = FakeThirtySixSessionCalls();
    outcomes = [];
    relationship = () => 'rel-1';
    relationshipReads = 0;
  });

  /// No journey in progress, unless [journey] is; [chapters] are its
  /// chapters.
  void stand({
    ThirtySixQuestionJourney? journey,
    List<({String sessionId, int chapter, String status})> chapters = const [],
  }) {
    when(
      () => repository.getActiveJourney(any()),
    ).thenAnswer((_) async => journey);
    when(() => repository.getJourneyChapters(any())).thenAnswer(
      (_) async => [
        for (final chapter in chapters)
          thirtySixChapter(
            sessionId: chapter.sessionId,
            chapterNumber: chapter.chapter,
            status: chapter.status,
          ),
      ],
    );
  }

  /// createJourney answers j1, then j2, and so on.
  void createJourneys() {
    var made = 0;
    when(
      () => repository.createJourney(
        relationshipId: any(named: 'relationshipId'),
      ),
    ).thenAnswer((_) async => thirtySixJourney(id: 'j${++made}'));
  }

  /// sendContinuationInvite answers a chapter session named for its
  /// journey and chapter: 's-j1-1'. [fail] of them throw first.
  void invites({int fail = 0}) {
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
      if (failing > 0) {
        failing--;
        throw Exception('offline');
      }
      final journeyId = invocation.namedArguments[#journeyId] as String;
      final chapter = invocation.namedArguments[#chapter] as int;
      return thirtySixChapter(
        sessionId: 's-$journeyId-$chapter',
        journeyId: journeyId,
        chapterNumber: chapter,
        status: 'invited',
      );
    });
  }

  VerificationResult verifyInvite({int? chapter, String? journeyId}) => verify(
    () => repository.sendContinuationInvite(
      journeyId: journeyId ?? any(named: 'journeyId'),
      relationshipId: 'rel-1',
      initiatorId: 'user-a',
      chapter: chapter ?? any(named: 'chapter'),
      locale: 'en',
    ),
  );

  void verifyNoInvite() => verifyNever(
    () => repository.sendContinuationInvite(
      journeyId: any(named: 'journeyId'),
      relationshipId: any(named: 'relationshipId'),
      initiatorId: any(named: 'initiatorId'),
      chapter: any(named: 'chapter'),
      locale: any(named: 'locale'),
    ),
  );

  void verifyNoJourneyMade() => verifyNever(
    () =>
        repository.createJourney(relationshipId: any(named: 'relationshipId')),
  );

  Future<void> pump(
    WidgetTester tester, {
    String? partnerName = 'Ama',
    ThemeData? theme,
    List<ThirtySixQuestionJourney> journeys = const [],
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        _Starter(onOutcome: outcomes.add),
        prefs: await testPrefs(),
        reduceMotion: true,
        theme: theme,
        overrides: [
          ...thirtySixOverrides(
            repository: repository,
            calls: calls,
            partnerName: partnerName,
            relationshipId: () {
              relationshipReads++;
              return relationship();
            },
            journeys: () => journeys,
          ),
          currentLocaleProvider.overrideWithValue(const Locale('en')),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(_Starter)));

  testWidgets('with no journey it creates one and invites to Chapter 1, '
      'without asking', (tester) async {
    stand();
    createJourneys();
    invites();
    await pump(tester);

    await tap(tester, _Starter.start);
    expect(find.byType(Dialog), findsNothing);
    expect(outcomes, ['s-j1-1']);
    verify(() => repository.createJourney(relationshipId: 'rel-1')).called(1);
    verifyInvite(journeyId: 'j1', chapter: 1).called(1);
  });

  testWidgets('asked to confirm, Not now throws GameWriteDeclined and creates '
      'nothing', (tester) async {
    stand();
    createJourneys();
    invites();
    await pump(tester);

    await tap(tester, _Starter.startAsking);
    expect(find.text(newTitle), findsOneWidget);
    expect(find.text(newBody), findsOneWidget);
    await tap(tester, 'Not now');
    expect(find.byType(Dialog), findsNothing);
    expect(outcomes, hasLength(1));
    expect(outcomes.single, isA<GameWriteDeclined>());
    verifyNoJourneyMade();
    verifyNoInvite();

    // The control: Start makes it, and Chapter 1 follows without a second
    // question.
    await tap(tester, _Starter.startAsking);
    await tap(tester, 'Start');
    expect(find.byType(Dialog), findsNothing);
    expect(outcomes.last, 's-j1-1');
    verifyInvite(journeyId: 'j1', chapter: 1).called(1);
  });

  testWidgets('not asked to confirm, it still asks when the last journey was '
      'completed', (tester) async {
    // The caller's page may not have known (its read failed): the start's
    // own read decides.
    stand();
    createJourneys();
    invites();
    await pump(
      tester,
      journeys: [thirtySixJourney(id: 'j-old', status: 'completed')],
    );

    await tap(tester, _Starter.start);
    expect(find.text(newTitle), findsOneWidget);
    await tap(tester, 'Not now');
    expect(outcomes.single, isA<GameWriteDeclined>());
    verifyNoJourneyMade();
    verifyNoInvite();

    // The control: with no journey ever made, nothing is asked ('with no
    // journey it creates one and invites to Chapter 1, without asking'),
    // nor after one that was ended rather than finished.
    await tester.pumpWidget(const SizedBox());
    outcomes.clear();
    await pump(
      tester,
      journeys: [thirtySixJourney(id: 'j-old', status: 'abandoned')],
    );
    await tap(tester, _Starter.start);
    expect(find.byType(Dialog), findsNothing);
    expect(outcomes, ['s-j1-1']);
  });

  testWidgets('a second journey in the same app run is a new journey', (
    tester,
  ) async {
    // No journey in progress either time: the first was finished (or
    // ended) before the second start. Nothing of the first start is kept.
    stand();
    createJourneys();
    invites();
    await pump(tester);

    await tap(tester, _Starter.start);
    await tap(tester, _Starter.start);
    expect(outcomes, ['s-j1-1', 's-j2-1']);
    verify(() => repository.createJourney(relationshipId: 'rel-1')).called(2);
    verifyInvite(journeyId: 'j1', chapter: 1).called(1);
    verifyInvite(journeyId: 'j2', chapter: 1).called(1);
  });

  testWidgets('with a chapter in play it returns that chapter and writes '
      'nothing', (tester) async {
    stand(
      journey: thirtySixJourney(completed: 1),
      chapters: [
        (sessionId: 's1', chapter: 1, status: 'completed'),
        (sessionId: 's2', chapter: 2, status: 'invited'),
      ],
    );
    calls.snapshots['s2'] = thirtySixSnapshot(
      sessionId: 's2',
      chapter: 2,
      status: 'invited',
    );
    createJourneys();
    invites();
    await pump(tester);

    await tap(tester, _Starter.startAsking);
    expect(find.byType(Dialog), findsNothing);
    expect(outcomes, ['s2']);
    verifyNoJourneyMade();
    verifyNoInvite();
  });

  testWidgets('a chapter the list says is in play and its own read says has '
      'ended is not returned: the next one is asked for', (tester) async {
    stand(
      journey: thirtySixJourney(completed: 2),
      chapters: [
        (sessionId: 's1', chapter: 1, status: 'completed'),
        (sessionId: 's2', chapter: 2, status: 'active'),
      ],
    );
    // Closed between the two reads.
    calls.snapshots['s2'] = thirtySixSnapshot(
      sessionId: 's2',
      chapter: 2,
      status: 'completed',
      mine: 12,
      revealed: 12,
    );
    invites();
    await pump(tester);

    await tap(tester, _Starter.startAsking);
    expect(find.text('Invite Ama to Chapter 3?'), findsOneWidget);
    await tap(tester, 'Not now');
    expect(outcomes.single, isA<GameWriteDeclined>());
    expect(outcomes, isNot(contains('s2')));
    verifyNoInvite();
  });

  testWidgets('a journey in progress with every chapter done asks nothing and '
      'sends nothing', (tester) async {
    // Only old rows: the server closes a journey with its third chapter.
    stand(journey: thirtySixJourney(completed: 3));
    createJourneys();
    invites();
    await pump(tester);

    await tap(tester, _Starter.startAsking);
    expect(find.byType(Dialog), findsNothing);
    expect(find.textContaining('Chapter 4'), findsNothing);
    expect(outcomes, hasLength(1));
    expect(outcomes.single, isNot(isA<GameWriteDeclined>()));
    expect(outcomes.single, isNot(isA<String>()));
    // Nothing to try again: said as it is (final review, F7).
    expect(
      thirtySixStartFailureText(en, outcomes.single),
      'This journey has no chapter left to start.',
    );
    verifyNoInvite();
    verifyNoJourneyMade();
  });

  testWidgets('a journey made whose invitation failed leaves where the couple '
      'stands to be read again', (tester) async {
    stand();
    when(
      () => repository.createJourney(
        relationshipId: any(named: 'relationshipId'),
      ),
    ).thenAnswer((_) async {
      // Made: from now on the server reads it as in progress.
      stand(journey: thirtySixJourney());
      return thirtySixJourney();
    });
    invites(fail: 1);
    await pump(tester);
    final before = await container(
      tester,
    ).read(thirtySixStandingProvider.future);
    expect(before.journey, isNull);

    await tap(tester, _Starter.start);
    expect(outcomes.single, isA<Exception>());
    final after = await container(
      tester,
    ).read(thirtySixStandingProvider.future);
    expect(after.journey?.id, 'j1');
  });

  testWidgets('between chapters it asks, then invites to the next one', (
    tester,
  ) async {
    stand(
      journey: thirtySixJourney(completed: 1),
      chapters: [(sessionId: 's1', chapter: 1, status: 'completed')],
    );
    createJourneys();
    invites();
    await pump(tester);

    await tap(tester, _Starter.startAsking);
    // A journey in progress is not a new one: only the chapter is asked.
    expect(find.text(newTitle), findsNothing);
    expect(find.text(chapterTitle), findsOneWidget);
    expect(find.text(chapterBody), findsOneWidget);
    await tap(tester, 'Not now');
    expect(outcomes.single, isA<GameWriteDeclined>());
    verifyNoInvite();

    await tap(tester, _Starter.startAsking);
    await tap(tester, 'Send invitation');
    expect(outcomes.last, 's-j1-2');
    verifyInvite(journeyId: 'j1', chapter: 2).called(1);
    verifyNoJourneyMade();
  });

  testWidgets('where the couple stands is read again first, and again after '
      'an invitation that worked', (tester) async {
    // As the landing page last read it: Chapter 1 next.
    stand(journey: thirtySixJourney());
    invites();
    await pump(tester);
    final before = await container(
      tester,
    ).read(thirtySixStandingProvider.future);
    expect(before.journey!.nextChapter, 1);

    // Chapter 1 finished since, on the partner's phone.
    stand(
      journey: thirtySixJourney(completed: 1),
      chapters: [(sessionId: 's1', chapter: 1, status: 'completed')],
    );
    await tap(tester, _Starter.startAsking);
    // Read again before the question, not taken from the landing page's.
    expect(find.text(chapterTitle), findsOneWidget);
    // As the server will read once the invitation is in.
    stand(
      journey: thirtySixJourney(completed: 1),
      chapters: [
        (sessionId: 's1', chapter: 1, status: 'completed'),
        (sessionId: 's-j1-2', chapter: 2, status: 'invited'),
      ],
    );
    await tap(tester, 'Send invitation');
    expect(outcomes, ['s-j1-2']);
    verifyInvite(journeyId: 'j1', chapter: 2).called(1);

    // Dropped once the invitation went out: what the landing page reads
    // next is where the couple stands now.
    final after = await container(
      tester,
    ).read(thirtySixStandingProvider.future);
    expect(after.openSessionId, 's-j1-2');
  });

  testWidgets('an invitation that fails throws, shows nothing itself, and '
      'the next try asks the server again', (tester) async {
    stand();
    createJourneys();
    invites(fail: 1);
    await pump(tester);

    await tap(tester, _Starter.start);
    expect(outcomes.single, isA<Exception>());
    expect(outcomes.single, isNot(isA<GameWriteDeclined>()));
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(Dialog), findsNothing);
    expect(find.textContaining('offline'), findsNothing);
    verifyInvite(chapter: 1).called(1);

    await tap(tester, _Starter.start);
    expect(outcomes.last, 's-j2-1');
    // Asked of the server, not the first answer replayed.
    verifyInvite(chapter: 1).called(1);

    // Inviting to a chapter, the same.
    invites(fail: 1);
    await tap(tester, _Starter.invite);
    await tap(tester, 'Send invitation');
    expect(outcomes.last, isA<Exception>());
    expect(find.byType(SnackBar), findsNothing);
    await tap(tester, _Starter.invite);
    await tap(tester, 'Send invitation');
    expect(outcomes.last, 's-j1-2');
    verifyInvite(journeyId: 'j1', chapter: 2).called(2);
  });

  testWidgets('with no relationship it throws ThirtySixNeedsRelationship and '
      'starts nothing', (tester) async {
    relationship = () => null;
    stand();
    createJourneys();
    invites();
    await pump(tester);

    await tap(tester, _Starter.startAsking);
    expect(find.byType(Dialog), findsNothing);
    await tap(tester, _Starter.invite);
    expect(find.byType(Dialog), findsNothing);
    expect(outcomes, hasLength(2));
    expect(outcomes, everyElement(isA<ThirtySixNeedsRelationship>()));
    verifyNever(() => repository.getActiveJourney(any()));
    verifyNoJourneyMade();
    verifyNoInvite();
  });

  testWidgets('a failed relationship read is thrown, and read again next '
      'time', (tester) async {
    var failing = true;
    relationship = () {
      if (failing) {
        failing = false;
        throw Exception('network down');
      }
      return 'rel-1';
    };
    stand();
    createJourneys();
    invites();
    await pump(tester);

    await tap(tester, _Starter.start);
    expect(outcomes.single, isA<Exception>());
    expect(outcomes.single, isNot(isA<ThirtySixNeedsRelationship>()));
    expect(relationshipReads, 1);
    verifyNoJourneyMade();

    await tap(tester, _Starter.start);
    // Read again, not the failure kept for the app run.
    expect(relationshipReads, 2);
    expect(outcomes.last, 's-j1-1');
  });

  test('the sentence for each failure', () {
    expect(
      thirtySixStartFailureText(en, const ThirtySixNeedsRelationship()),
      'Games unlock only for an active relationship.',
    );
    expect(
      thirtySixStartFailureText(en, const ThirtySixNoChapterLeft()),
      'This journey has no chapter left to start.',
    );
    expect(
      thirtySixStartFailureText(en, ThirtySixInvitationNotSent(Exception('x'))),
      'The invitation could not be sent. Try again.',
    );
    // Anything else (a read that failed): nothing was sent.
    for (final error in [
      Exception('offline'),
      StateError('signed out'),
      'anything',
    ]) {
      expect(thirtySixStartFailureText(en, error), GameStrings.notThrough);
    }
  });

  group('what a failed start says, by what failed', () {
    testWidgets('the invitation not sent: "could not be sent"', (
      tester,
    ) async {
      stand(journey: thirtySixJourney(completed: 1));
      invites(fail: 1);
      await pump(tester);
      await tap(tester, _Starter.start);
      await tap(tester, 'Send invitation');
      expect(outcomes, hasLength(1));
      verifyInvite(chapter: 2).called(1);
      expect(
        thirtySixStartFailureText(en, outcomes.single),
        'The invitation could not be sent. Try again.',
      );
    });

    testWidgets('where the couple stands not read: nothing was sent', (
      tester,
    ) async {
      when(
        () => repository.getActiveJourney(any()),
      ).thenThrow(Exception('offline'));
      invites();
      await pump(tester);
      await tap(tester, _Starter.start);
      expect(outcomes, hasLength(1));
      verifyNoInvite();
      expect(
        thirtySixStartFailureText(en, outcomes.single),
        GameStrings.notThrough,
      );
    });

    testWidgets('the relationship not read: nothing was sent', (tester) async {
      stand();
      invites();
      relationship = () => throw Exception('offline');
      await pump(tester);
      await tap(tester, _Starter.start);
      expect(outcomes, hasLength(1));
      verifyNoInvite();
      expect(
        thirtySixStartFailureText(en, outcomes.single),
        GameStrings.notThrough,
      );
      // The control: no relationship at all keeps its own sentence.
      relationship = () => null;
      await tap(tester, _Starter.start);
      expect(
        thirtySixStartFailureText(en, outcomes.last),
        'Games unlock only for an active relationship.',
      );
    });
  });

  testWidgets('both questions are readable in a light app, and name "your '
      'partner" when the name is unknown', (tester) async {
    stand();
    createJourneys();
    invites();
    await pump(tester, partnerName: null, theme: AppTheme.lightTheme);

    await tap(tester, _Starter.startAsking);
    expectDialogReadable(tester, [
      newTitle,
      'You and your partner begin again at Chapter 1. Your partner gets an '
          'invitation.',
      'Not now',
      'Start',
    ]);
    await tap(tester, 'Not now');

    await tap(tester, _Starter.invite);
    expectDialogReadable(tester, [
      'Invite your partner to Chapter 2?',
      chapterBody,
      'Not now',
      'Send invitation',
    ]);
    await tap(tester, 'Not now');
    expect(find.textContaining('Partner'), findsNothing);
    expect(outcomes, hasLength(2));
    verifyNoInvite();
  });
}

/// Three buttons, each a start, with where it came to handed on.
class _Starter extends ConsumerWidget {
  const _Starter({required this.onOutcome});

  static const String start = 'start';
  static const String startAsking = 'start, asking first';
  static const String invite = 'invite to Chapter 2';

  final void Function(Object outcome) onOutcome;

  void _run(Future<String> Function() start) {
    start().then(onOutcome, onError: (Object error) => onOutcome(error));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // As the landing page does: the name is known by the time of a tap.
    ref.watch(partnerNameProvider);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed:
                  () => _run(
                    () => startThirtySixJourney(
                      context,
                      ref,
                      confirmNewJourney: false,
                    ),
                  ),
              child: const Text(start),
            ),
            ElevatedButton(
              onPressed:
                  () => _run(
                    () => startThirtySixJourney(
                      context,
                      ref,
                      confirmNewJourney: true,
                    ),
                  ),
              child: const Text(startAsking),
            ),
            ElevatedButton(
              onPressed:
                  () => _run(
                    () => inviteToThirtySixChapter(
                      context,
                      ref,
                      journeyId: 'j1',
                      chapter: 2,
                    ),
                  ),
              child: const Text(invite),
            ),
          ],
        ),
      ),
    );
  }
}
