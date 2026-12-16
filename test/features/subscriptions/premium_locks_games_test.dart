// Subscriptions phase 3, Task 5: Games. Spicy and Intimate tones, and a new
// 36 Questions journey, need Couples. Playing on, a chapter of a journey
// already under way, and the other tones stay open.
import 'package:attune/core/providers/locale_provider.dart';
import 'package:attune/features/games/invites/services/game_invite_service.dart';
import 'package:attune/features/games/invites/state/game_invite_provider.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/start_thirty_six.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart'
    as totp;
import 'package:attune/features/games/this_or_that/presentation/start_this_or_that.dart';
import 'package:attune/features/games/this_or_that/this_or_that_game.dart';
import 'package:attune/features/games/truth_or_dare/presentation/start_truth_or_dare.dart';
import 'package:attune/features/games/truth_or_dare/truth_or_dare_game.dart';
import 'package:attune/features/subscriptions/presentation/widgets/plus_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../games/platform/support/game_test_support.dart';
import '../games/platform/support/route_recorder.dart';
import '../games/thirty_six_questions/support/thirty_six_fakes.dart';
import '../games/this_or_that/support/this_or_that_fakes.dart' as tot;
import '../games/truth_or_dare/support/truth_or_dare_fakes.dart' as tod;
import '../chat/support/chat_test_harness.dart' show withScreenUtil;
import 'support/subscription_harness.dart';

const _paywallTitle = 'Go deeper together';

/// The tone rows a landing page draws for a couple with no game on: each
/// row's title and its trailing mark.
class _Rows extends ConsumerWidget {
  const _Rows(this.game);

  final dynamic game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = game.controller.entries(
      context,
      ref,
      const GameLandingState(status: GameLandingStatus.fresh),
    );
    return Scaffold(
      body: ListView(
        children: [
          for (final e in entries)
            Row(
              key: ValueKey('row-${e.title}'),
              children: [Text(e.title), if (e.trailing != null) e.trailing!],
            ),
        ],
      ),
    );
  }
}

/// A button that starts [start] and keeps what came back.
class _Starter extends ConsumerWidget {
  const _Starter(this.start, this.results);

  final Future<Object?> Function(BuildContext, WidgetRef) start;
  final List<Object?> results;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: Center(
      child: TextButton(
        onPressed: () async {
          try {
            results.add(await start(context, ref));
          } catch (e) {
            results.add(e);
          }
        },
        child: const Text('start'),
      ),
    ),
  );
}

Finder _markOn(String title) => find.descendant(
  of: find.byKey(ValueKey('row-$title')),
  matching: find.byType(PlusChip),
);

Future<void> _closePaywall(WidgetTester t) async {
  Navigator.of(t.element(find.text(_paywallTitle))).pop();
  await t.pumpAndSettle();
}

/// The server refuses a new journey from the chat composer.
class _RefusingInviteGateway implements GameInviteGateway {
  @override
  Future<GameInvite> create({
    required String relationshipId,
    required String gameType,
    required String idempotencyKey,
    String tone = 'connecting',
  }) async =>
      throw const PostgrestException(
        message: 'subscriptions:premium_required:couples',
      );

  @override
  Future<void> accept(String sessionId) async {}

  @override
  Future<void> decline(String sessionId) async {}
}

void main() {
  final locked = SubsHarness.new;
  SubsHarness off() => SubsHarness(state: stateJson(enabled: false));

  group('tone rows', () {
    Future<void> pumpRows(WidgetTester t, SubsHarness h, dynamic game) async {
      useSurface(t, phone);
      await t.pumpWidget(
        withScreenUtil(
          gameHost(
            _Rows(game),
            prefs: await testPrefs(),
            overrides: [
              ...h.overrides(),
              ...tod.truthOrDareOverrides(
                repository: tod.MockTruthOrDareRepository(),
              ),
            ],
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    testWidgets('tod_intimate_row_locked: Spicy and Intimate marked, the '
        'others not', (t) async {
      await pumpRows(t, locked(), truthOrDareGame);
      expect(_markOn('Spicy'), findsOneWidget);
      expect(_markOn('Intimate'), findsOneWidget);
      expect(_markOn('Playful'), findsNothing);
      expect(_markOn('Connecting'), findsNothing);
    });

    testWidgets('tot_spicy_row_locked: This or That marks the same tones', (
      t,
    ) async {
      await pumpRows(t, locked(), thisOrThatGame);
      expect(_markOn('Spicy'), findsOneWidget);
      expect(_markOn('Intimate'), findsOneWidget);
      expect(_markOn('Connecting'), findsNothing);
    });

    testWidgets('flag_off_no_marks: no row carries a mark', (t) async {
      await pumpRows(t, off(), truthOrDareGame);
      expect(find.byType(PlusChip), findsNothing);
      await pumpRows(t, off(), thisOrThatGame);
      expect(find.byType(PlusChip), findsNothing);
    });

    testWidgets('with Couples no row carries a mark', (t) async {
      await pumpRows(
        t,
        SubsHarness(state: stateJson(tier: 'couples')),
        truthOrDareGame,
      );
      expect(find.byType(PlusChip), findsNothing);
    });
  });

  group('starting a tone', () {
    late tod.MockTruthOrDareRepository todRepo;
    late tot.MockThisOrThatRepository totRepo;
    late List<Object?> results;

    setUp(() {
      todRepo = tod.MockTruthOrDareRepository();
      totRepo = tot.MockThisOrThatRepository();
      tod.createSessionAnswers(todRepo);
      tot.createSessionAnswers(totRepo);
      results = [];
    });

    Future<void> pumpTod(WidgetTester t, SubsHarness h, String tone) async {
      useSurface(t, phone);
      await t.pumpWidget(
        withScreenUtil(
          gameRouterHost(
            home: _Starter(
              (c, r) => startTruthOrDare(c, r, tone: tone),
              results,
            ),
            prefs: await testPrefs(),
            overrides: [
              ...h.overrides(),
              ...tod.truthOrDareOverrides(repository: todRepo),
            ],
          ),
        ),
      );
      await t.pump();
    }

    Future<void> pumpTot(WidgetTester t, SubsHarness h, String tone) async {
      useSurface(t, phone);
      await t.pumpWidget(
        withScreenUtil(
          gameRouterHost(
            home: _Starter(
              (c, r) => startThisOrThat(c, r, tone: tone),
              results,
            ),
            prefs: await testPrefs(),
            overrides: [
              ...h.overrides(),
              totp.thisOrThatRepositoryProvider.overrideWithValue(totRepo),
              totp.currentUserIdProvider.overrideWithValue('user-a'),
              totp.currentRelationshipIdProvider.overrideWith(
                (ref) async => 'rel-1',
              ),
            ],
          ),
        ),
      );
      await t.pump();
    }

    Future<void> tapStart(WidgetTester t) async {
      await t.tap(find.text('start'));
      await t.pumpAndSettle();
    }

    testWidgets('tod_intimate_row_locked: Intimate opens the paywall, never '
        'the consent question, and starts nothing', (t) async {
      await pumpTod(t, locked(), 'intimate');
      await tapStart(t);
      expect(find.text(_paywallTitle), findsOneWidget);
      await _closePaywall(t);
      expect(find.byType(AlertDialog), findsNothing);
      expect(results, [null]);
      tod.verifyNoSessionCreated(todRepo);
    });

    testWidgets('tot_spicy_row_locked: Spicy opens the paywall and starts '
        'nothing', (t) async {
      await pumpTot(t, locked(), 'spicy');
      await tapStart(t);
      expect(find.text(_paywallTitle), findsOneWidget);
      await _closePaywall(t);
      expect(results, [null]);
      tot.verifyNoSessionCreated(totRepo);
    });

    testWidgets('tot_connecting_open: Connecting starts without the paywall', (
      t,
    ) async {
      await pumpTot(t, locked(), 'connecting');
      await tapStart(t);
      expect(find.text(_paywallTitle), findsNothing);
      expect(results, ['new-session']);
      expect(tot.createdTones(totRepo), ['connecting']);
    });

    testWidgets('a refusal from the server opens the paywall, not the error', (
      t,
    ) async {
      // The client read Couples; the server, later, did not.
      when(
        () => totRepo.createSession(
          relationshipId: any(named: 'relationshipId'),
          initiatorId: any(named: 'initiatorId'),
          tone: any(named: 'tone'),
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      ).thenThrow(
        const PostgrestException(
          message: 'subscriptions:premium_required:couples',
        ),
      );
      await pumpTot(t, SubsHarness(state: stateJson(tier: 'couples')), 'spicy');
      await tapStart(t);
      expect(find.text(_paywallTitle), findsOneWidget);
      expect(find.text('The game could not start. Try again.'), findsNothing);
      expect(results, [null]);
    });

    testWidgets('flag_off_no_marks: Spicy starts with no paywall', (t) async {
      await pumpTot(t, off(), 'spicy');
      await tapStart(t);
      expect(find.text(_paywallTitle), findsNothing);
      expect(results, ['new-session']);
    });
  });

  group('36 Questions', () {
    late MockThirtySixQuestionRepository repo;
    late List<Object?> results;

    setUp(() {
      repo = MockThirtySixQuestionRepository();
      results = [];
      when(
        () => repo.createJourney(relationshipId: any(named: 'relationshipId')),
      ).thenAnswer((_) async => thirtySixJourney(id: 'j1'));
      when(
        () => repo.sendContinuationInvite(
          journeyId: any(named: 'journeyId'),
          relationshipId: any(named: 'relationshipId'),
          initiatorId: any(named: 'initiatorId'),
          chapter: any(named: 'chapter'),
          locale: any(named: 'locale'),
        ),
      ).thenAnswer(
        (i) async => thirtySixChapter(
          sessionId:
              's-${i.namedArguments[#journeyId]}-${i.namedArguments[#chapter]}',
          journeyId: i.namedArguments[#journeyId] as String,
          chapterNumber: i.namedArguments[#chapter] as int,
          status: 'invited',
        ),
      );
    });

    void stand({bool underWay = false}) {
      when(() => repo.getActiveJourney(any())).thenAnswer(
        (_) async => underWay ? thirtySixJourney(id: 'j0', completed: 1) : null,
      );
      when(() => repo.getJourneyChapters(any())).thenAnswer(
        (_) async => [
          if (underWay)
            thirtySixChapter(
              sessionId: 's-j0-1',
              journeyId: 'j0',
              status: 'completed',
            ),
        ],
      );
    }

    Future<void> pump(WidgetTester t, SubsHarness h) async {
      useSurface(t, phone);
      await t.pumpWidget(
        withScreenUtil(
          gameHost(
            _Starter(
              (c, r) => startThirtySixJourney(c, r, confirmNewJourney: false),
              results,
            ),
            prefs: await testPrefs(),
            reduceMotion: true,
            overrides: [
              ...h.overrides(),
              ...thirtySixOverrides(
                repository: repo,
                calls: FakeThirtySixSessionCalls(),
              ),
              currentLocaleProvider.overrideWithValue(const Locale('en')),
            ],
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    testWidgets('thirty_six_start_locked: a new journey opens the paywall '
        'and makes nothing', (t) async {
      stand();
      await pump(t, locked());
      await t.tap(find.text('start'));
      await t.pumpAndSettle();
      expect(find.text(_paywallTitle), findsOneWidget);
      await _closePaywall(t);
      expect(results.single, isA<GameWriteDeclined>());
      verifyNever(
        () => repo.createJourney(relationshipId: any(named: 'relationshipId')),
      );
    });

    testWidgets('thirty_six_continue_open: the next chapter of a journey '
        'under way is invited without the paywall', (t) async {
      stand(underWay: true);
      await pump(t, locked());
      await t.tap(find.text('start'));
      await t.pumpAndSettle();
      expect(find.text(_paywallTitle), findsNothing);
      await t.tap(find.text('Send invitation'));
      await t.pumpAndSettle();
      expect(results, ['s-j0-2']);
      verifyNever(
        () => repo.createJourney(relationshipId: any(named: 'relationshipId')),
      );
    });

    testWidgets('flag_off_no_marks: a new journey starts as today', (t) async {
      stand();
      await pump(t, off());
      await t.tap(find.text('start'));
      await t.pumpAndSettle();
      expect(find.text(_paywallTitle), findsNothing);
      expect(results, ['s-j1-1']);
    });
  });

  test(
    'chat invite to a new journey, refused: the Plus line, not a failure',
    () async {
      final c = ProviderContainer(
        overrides: [
          gameInviteGatewayProvider.overrideWithValue(_RefusingInviteGateway()),
        ],
      );
      addTearDown(c.dispose);
      final n = c.read(gameComposerProvider('r1').notifier)
        ..stage('36_questions');
      expect(await n.send(), isNull);
      final state = c.read(gameComposerProvider('r1'));
      expect(state.problem, GameComposerProblem.needsPlus);
      expect(state.errorMessage, isNull);
      expect(state.sending, isFalse);
    },
  );
}
