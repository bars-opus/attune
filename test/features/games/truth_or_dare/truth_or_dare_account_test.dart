import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_watcher_turn_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_session_router_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_player_turn_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/auth_switch.dart';
import '../platform/support/game_test_support.dart';
import 'support/truth_or_dare_fakes.dart';

/// Truth or Dare's own account id follows the app's sign-in: both partners
/// on one phone, 'user-a' (partner Ben) first this app run, then 'user-b'
/// (partner Ama). Round 3 is user-b's truth.
void main() {
  setUpAll(() async {
    registerFallbackValue(<String, dynamic>{});
    await loadGameTestFonts();
  });

  late AuthSwitch auth;
  late MockTruthOrDareRepository repository;
  late FakeTruthOrDareRoundCalls calls;
  late ValueNotifier<bool> gameShown;

  setUp(() {
    auth = AuthSwitch('user-a');
    repository = MockTruthOrDareRepository();
    roundAnswers(repository);
    when(
      () => repository.getRelationshipId(any()),
    ).thenAnswer((_) async => 'rel-1');
    when(() => repository.getPartnerName('rel-1', any())).thenAnswer(
      (invocation) async =>
          invocation.positionalArguments[1] == 'user-a' ? 'Ben' : 'Ama',
    );
    calls = FakeTruthOrDareRoundCalls();
    gameShown = ValueNotifier(true);
  });

  tearDown(() async {
    await calls.close();
    await auth.close();
  });

  Future<void> pumpGame(WidgetTester tester) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        ValueListenableBuilder<bool>(
          valueListenable: gameShown,
          builder:
              (context, shown, _) =>
                  shown
                      ? const TruthOrDareSessionRouterScreen(sessionId: 's1')
                      : const Scaffold(body: Text('signed out')),
        ),
        prefs: await testPrefs(),
        reduceMotion: true,
        overrides: [
          ...auth.overrides,
          // The game's own client, for the fallback while the app's sign-in
          // has not answered. Its id, relationship and partner's name are
          // the real providers.
          supabaseClientProvider.overrideWithValue(auth.client),
          truthOrDareRepositoryProvider.overrideWithValue(repository),
          relationshipMembersProvider.overrideWith(
            (ref, id) async => (userA: 'user-a', userB: 'user-b'),
          ),
          ...calls.overrides(),
          truthOrDareSessionProvider.overrideWith(
            (_, __) async => truthOrDareSession(),
          ),
          truthOrDareSessionRoundsProvider.overrideWith(
            (_, __) async => [truthOrDareRound(activePartnerId: 'user-b')],
          ),
          gameSessionLiveProvider.overrideWith(
            (_, __) => const Stream<void>.empty(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

  testWidgets('a second account on the same phone plays its own turn, with '
      'the first named as its partner', (tester) async {
    await pumpGame(tester);
    // The control: the first account watches its partner's truth.
    expect(find.byType(TruthOrDareWatcherTurnScreen), findsOneWidget);
    expect(find.byType(TruthOrDarePlayerTurnScreen), findsNothing);
    expect(containerOf(tester).read(partnerNameProvider).value, 'Ben');

    gameShown.value = false;
    await tester.pump();
    expect(find.text('signed out'), findsOneWidget);
    auth.signOut();
    await tester.pump();
    auth.signIn('user-b');
    gameShown.value = true;
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final container = containerOf(tester);
    expect(container.read(currentUserIdProvider), 'user-b');
    // Its own turn is its own: the player's screen, not the watching.
    expect(find.byType(TruthOrDarePlayerTurnScreen), findsOneWidget);
    expect(find.byType(TruthOrDareWatcherTurnScreen), findsNothing);
    expect(container.read(partnerNameProvider).value, 'Ama');
    expect(find.textContaining('Ben'), findsNothing);
  });

  testWidgets('a token refresh, the same account, reads nothing again', (
    tester,
  ) async {
    await pumpGame(tester);
    expect(find.byType(TruthOrDareWatcherTurnScreen), findsOneWidget);
    final relationshipReads =
        verify(() => repository.getRelationshipId(any())).callCount;
    final nameReads =
        verify(() => repository.getPartnerName(any(), any())).callCount;
    expect(relationshipReads, greaterThan(0));
    expect(nameReads, greaterThan(0));

    auth.signIn('user-a');
    await tester.pumpAndSettle();
    expect(auth.events, 2, reason: 'the event landed');

    verifyNever(() => repository.getRelationshipId(any()));
    verifyNever(() => repository.getPartnerName(any(), any()));
    expect(find.byType(TruthOrDareWatcherTurnScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
