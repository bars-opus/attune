import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_invitation_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_start_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/word_hunt_calls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../platform/support/controlled_live.dart';
import '../../platform/support/game_alone_host.dart';
import '../../platform/support/game_test_support.dart';
import 'word_hunt_fakes.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// What the host draws while the hunt is being read.
const String wordHuntHostLoading = 'loading';

/// What the host draws when the read failed; its button says Try again.
const String wordHuntHostError = 'error';
const String wordHuntHostTryAgain = 'Try again';

/// The page under the hunt when it is opened `fromAPage`: its one button.
const String wordHuntHostOpener = 'open the hunt';

/// A step screen under the gate, as the router will hold it: read, re-read
/// on the live stream, loading 'loading', error 'error' with Try again.
///
/// What stands where the session router will (Task 9): a real
/// [GameSessionGate] over the real `wordHuntReadingProvider(sessionId)`,
/// keyed by the session, in a GoRouter route named `wordHuntGame` at
/// `/games/word-hunt/:relationshipId?session=…` -- the app's own -- so a
/// screen that replaces itself with another hunt (Play again) lands on
/// another gate for that hunt, drawn by the same [step].
///
/// - [overrides]: the game's, from `wordHuntOverrides(gateway: …)`. Do NOT
///   pass `live:` to it: the test's [ControlledLive] goes to the host's
///   [live] only. A live-stream override already in [overrides] throws a
///   [StateError] before anything is pumped (otherwise one of the two would
///   be silently replaced, and its `fire()` would reach nothing).
/// - [live]: the session's live events, for the test to [ControlledLive.fire].
///   The host fires nothing: on opening it reads once, after the gate's
///   first frame, so a test counting getState starts from one. A live-event
///   test proves its event landed (getState count moved).
/// - [step]: draws the screen for the reading, as the router will -- for
///   one screen, `(reading) => WordHuntStartScreen(reading: reading)`; to
///   follow the hunt from step to step, [wordHuntStepsSoFar].
/// - [fromAPage]: the hunt is pushed over a page ([wordHuntHostOpener]), so
///   there is somewhere to go back to; otherwise it is the first route and
///   there is not.
/// - [stored]: the phone's preferences. EMPTY by default, so a test that
///   walks through Start meets the first-time tutorial over it; to walk
///   past it, pass it as seen: `{GameCoachStore.key('word_hunt'): true}`.
/// - [sound]: to hear what plays.
/// - [reduceMotion]: true by default. With false, a screen that animates
///   for ever (any `GameWaitingMark`: the sent invitation, the wait) never
///   settles, and the pump's last `pumpAndSettle` times out: keep it true
///   there, or check motion on a screen that comes to rest.
///
/// Returns after `pumpAndSettle`: the opening read has landed (or failed).
/// Not when the test holds that read (`gateway.holdNext('getState', …)`
/// before pumping): then it returns on loading ([wordHuntHostLoading]), and
/// the test completes the hold and pumps on itself.
///
/// The partner's name is whatever [step] hands the screen. Under the real
/// router (Task 9) it is read without waiting: a screen's first frames get
/// null ("your partner") and the name arrives later. A screen must take it
/// from its widget on every build, never keep it in its State.
///
/// Reach the container through [wordHuntHostContainer].
Future<void> pumpWordHuntStep(
  WidgetTester tester, {
  required List<Override> overrides,
  required ControlledLive live,
  required Widget Function(WordHuntReading reading) step,
  String sessionId = 's1',
  Size size = phone,
  bool reduceMotion = true,
  double textScale = 1,
  ThemeData? theme,
  bool fromAPage = false,
  Map<String, Object> stored = const {},
  FakeSoundService? sound,
}) async {
  // A second live stream: one of the two would be replaced without a word.
  if (overrides.any(_overridesLive)) {
    throw StateError(
      'pumpWordHuntStep: the overrides already override the live stream '
      '(gameSessionLiveProvider). Pass the test\'s ControlledLive to the '
      'host\'s live: only, not to wordHuntOverrides(live:).',
    );
  }
  useSurface(tester, size);
  addTearDown(live.close);
  final prefs = await testPrefs(stored);

  const path = '/games/word-hunt/:relationshipId';
  final hunt = '/games/word-hunt/$wordHuntRelationship?session=$sessionId';
  final router = GoRouter(
    initialLocation: fromAPage ? '/' : hunt,
    routes: [
      GoRoute(
        path: '/',
        builder:
            (context, state) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => context.push(hunt),
                  child: const Text(wordHuntHostOpener),
                ),
              ),
            ),
      ),
      GoRoute(
        path: path,
        name: 'wordHuntGame',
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
        soundServiceProvider.overrideWithValue(sound ?? FakeSoundService()),
        hapticsProvider.overrideWithValue(FakeHaptics()),
        ...overrides,
        live.override,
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
    await tester.tap(find.text(wordHuntHostOpener));
    await tester.pump();
  }
  // The gate draws loading in its first frame and asks after it.
  await tester.pump();
  await tester.pumpAndSettle();
}

/// The scope the host's screens read through: reachable after the hunt's
/// route has gone.
ProviderContainer wordHuntHostContainer(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

/// The steps drawn so far, chosen from the reading as the router will:
/// the invitation's two faces and Start; any other step a line naming it,
/// `step:<WordHuntStepKind name>` (`step:hunt`, `step:endedUnplayed`), so a
/// test can see where the hunt went without that step's screen.
Widget wordHuntStepsSoFar(WordHuntReading reading, {String? partnerName}) {
  final kind = wordHuntStepFor(reading.session);
  return switch (kind) {
    WordHuntStepKind.invitation ||
    WordHuntStepKind.invitationSent => WordHuntInvitationScreen(
      reading: reading,
      sent: kind == WordHuntStepKind.invitationSent,
      partnerName: partnerName,
    ),
    WordHuntStepKind.start => WordHuntStartScreen(reading: reading),
    _ => Scaffold(body: Center(child: Text('step:${kind.name}'))),
  };
}

/// The gate, as the router holds it.
class _StepHost extends ConsumerWidget {
  const _StepHost({super.key, required this.sessionId, required this.step});

  final String sessionId;
  final Widget Function(WordHuntReading reading) step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final read = wordHuntReadingProvider(sessionId);
    return GameSessionGate(
      sessionId: sessionId,
      reads: [read],
      signedIn: true,
      loading:
          (_) => const Scaffold(body: Center(child: Text(wordHuntHostLoading))),
      signIn: (_) => const Scaffold(body: Center(child: Text('sign in'))),
      error:
          (_, retry, busy) => Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(wordHuntHostError),
                  TextButton(
                    onPressed: busy ? null : retry,
                    child: const Text(wordHuntHostTryAgain),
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
