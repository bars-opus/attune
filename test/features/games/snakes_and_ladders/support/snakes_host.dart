import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/screens/snakes_invitation_screen.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/snakes_calls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../platform/support/controlled_live.dart';
import '../../platform/support/game_alone_host.dart';
import '../../platform/support/game_test_support.dart';
import 'snakes_fakes.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// What the host draws while the game is being read.
const String snakesHostLoading = 'loading';

/// What the host draws when the read failed; its button says Try again.
const String snakesHostError = 'error';
const String snakesHostTryAgain = 'Try again';

/// The page under the game when it is opened `fromAPage`: its one button.
const String snakesHostOpener = 'open the game';

/// A step screen under the gate, as the router will hold it: read, re-read
/// on the live stream, loading 'loading', error 'error' with Try again.
///
/// What stands where the session router will (Task 8): a real
/// [GameSessionGate] over the real `snakesReadingProvider(sessionId)`,
/// keyed by the session, in a GoRouter route named `snakesGame` at
/// `/games/snakes/:relationshipId?session=…` -- the app's own -- so a
/// screen that replaces itself with another game (Play again) lands on
/// another gate for that game, drawn by the same [step].
///
/// - [overrides]: the game's, from `snakesOverrides(gateway: …)`. Do NOT
///   pass `live:` to it: the test's [ControlledLive] goes to the host's
///   [live] only. A live-stream override already in [overrides] throws a
///   [StateError] before anything is pumped (otherwise one of the two would
///   be silently replaced, and its `fire()` would reach nothing).
/// - [live]: the session's live events, for the test to [ControlledLive.fire].
///   Left out, the host makes one of its own that nothing fires. The host
///   fires nothing: on opening it reads once, after the gate's first frame,
///   so a test counting getState starts from one. A live-event test proves
///   its event landed (getState count moved).
/// - [step]: draws the screen for the reading, as the router will -- for
///   one screen, `(reading) => SnakesInvitationScreen(…)`; to follow the
///   game from step to step, [snakesStepsSoFar].
/// - [fromAPage]: the game is pushed over a page ([snakesHostOpener]), so
///   there is somewhere to go back to; otherwise it is the first route and
///   there is not.
/// - [stored]: the phone's preferences. EMPTY by default, so a screen that
///   shows a first-time tutorial shows it; to walk past it, pass it as
///   seen: `{GameCoachStore.key('snakes_and_ladders'): true}`.
/// - [reduceMotion]: true by default. With false, a screen that animates
///   for ever (any `GameWaitingMark`: the sent invitation, the partner's
///   roll) never settles, and the pump's last `pumpAndSettle` times out:
///   keep it true there, or check motion on a screen that comes to rest.
///
/// Returns after `pumpAndSettle`: the opening read has landed (or failed).
/// Not when the test holds that read (`gateway.holdNext('getState', …)`
/// before pumping): then it returns on loading ([snakesHostLoading]), and
/// the test completes the hold and pumps on itself.
///
/// The partner's name is whatever [step] hands the screen. Under the real
/// router (Task 8) it is read without waiting: a screen's first frames get
/// null ("your partner") and the name arrives later. A screen must take it
/// from its widget on every build, never keep it in its State.
///
/// Reach the container through [snakesHostContainer].
Future<void> pumpSnakesStep(
  WidgetTester tester, {
  required List<Override> overrides,
  required Widget Function(SnakesReading reading) step,
  ControlledLive? live,
  String sessionId = 's1',
  Size size = phone,
  bool fromAPage = false,
  Map<String, Object> stored = const {},
  bool reduceMotion = true,
  double textScale = 1,
  ThemeData? theme,
}) async {
  // A second live stream: one of the two would be replaced without a word.
  if (overrides.any(_overridesLive)) {
    throw StateError(
      'pumpSnakesStep: the overrides already override the live stream '
      '(gameSessionLiveProvider). Pass the test\'s ControlledLive to the '
      'host\'s live: only, not to snakesOverrides(live:).',
    );
  }
  final events = live ?? ControlledLive();
  useSurface(tester, size);
  addTearDown(events.close);
  final prefs = await testPrefs(stored);

  const path = '/games/snakes/:relationshipId';
  final game = '/games/snakes/$snakesRelationship?session=$sessionId';
  final router = GoRouter(
    initialLocation: fromAPage ? '/' : game,
    routes: [
      GoRoute(
        path: '/',
        builder:
            (context, state) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => context.push(game),
                  child: const Text(snakesHostOpener),
                ),
              ),
            ),
      ),
      GoRoute(
        path: path,
        name: 'snakesGame',
        builder: (context, state) {
          final session = state.uri.queryParameters['session'];
          if (session == null) return const Text('no session');
          return _StepHost(
            key: ValueKey(session),
            sessionId: session,
            step: step,
          );
        },
      ),
      gamesHubStandIn(),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        soundServiceProvider.overrideWithValue(FakeSoundService()),
        hapticsProvider.overrideWithValue(FakeHaptics()),
        ...overrides,
        events.override,
      ],
      child: MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        theme: theme ?? ThemeData(fontFamily: 'Roboto'),
        routerConfig: router,
        builder:
            (context, app) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: reduceMotion,
                textScaler: TextScaler.linear(textScale),
              ),
              child: app!,
            ),
      ),
    ),
  );
  if (fromAPage) {
    await tester.pumpAndSettle();
    await tester.tap(find.text(snakesHostOpener));
    await tester.pump();
  }
  // The gate draws loading in its first frame and asks after it.
  await tester.pump();
  await tester.pumpAndSettle();
}

/// The scope the host's screens read through: reachable after the game's
/// route has gone.
ProviderContainer snakesHostContainer(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

/// The steps drawn so far, chosen from the reading as the router will: the
/// invitation's two faces; any other step a line naming it,
/// `step:<SnakesStepKind name>` (`step:play`, `step:endedUnplayed`), so a
/// test can see where the game went without that step's screen.
Widget snakesStepsSoFar(SnakesReading reading, {String? partnerName}) {
  final kind = snakesStepFor(reading);
  return switch (kind) {
    SnakesStepKind.invitation ||
    SnakesStepKind.invitationSent => SnakesInvitationScreen(
      reading: reading,
      sent: kind == SnakesStepKind.invitationSent,
      partnerName: partnerName,
    ),
    _ => Scaffold(body: Center(child: Text('step:${kind.name}'))),
  };
}

/// The gate, as the router holds it.
class _StepHost extends ConsumerWidget {
  const _StepHost({super.key, required this.sessionId, required this.step});

  final String sessionId;
  final Widget Function(SnakesReading reading) step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final read = snakesReadingProvider(sessionId);
    return GameSessionGate(
      sessionId: sessionId,
      reads: [read],
      signedIn: true,
      loading:
          (_) => const Scaffold(body: Center(child: Text(snakesHostLoading))),
      signIn: (_) => const Scaffold(body: Center(child: Text('sign in'))),
      error:
          (_, retry, busy) => Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(snakesHostError),
                  TextButton(
                    onPressed: busy ? null : retry,
                    child: const Text(snakesHostTryAgain),
                  ),
                ],
              ),
            ),
          ),
      builder: (context, gate) => gate.when(read, data: step),
    );
  }
}

/// [override] replaces the live stream of every session. The family's
/// override type is not exported by Riverpod: it is asked for by name.
bool _overridesLive(Override override) {
  try {
    return identical(
      (override as dynamic).overriddenFamily,
      gameSessionLiveProvider,
    );
  } on NoSuchMethodError {
    return false;
  }
}
