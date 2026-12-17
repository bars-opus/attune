// Spec 1 W3b (§3.10 J4, §3.12): the Me home beyond the brief's cases. J4 on
// the Dating path, J4 waiting for a live path, the lifecycle card inside an
// ending's window (More ways opens How you use Attune).
import 'package:attune/features/me/presentation/me_providers.dart';
import 'package:attune/features/me/presentation/screens/me_home_screen.dart';
import 'package:attune/features/onboarding/data/home_state_service.dart';
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:attune/features/onboarding/presentation/providers/home_state_providers.dart';
import 'package:attune/features/relationships/presentation/relationship_lifecycle_providers.dart';
import 'package:attune/features/relationships/presentation/widgets/relationship_lifecycle_card.dart';
import 'package:attune/home/home_seams.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_home_state.dart';
import '../../helpers/flow_harness.dart';
import '../../helpers/home_harness.dart';
import '../../helpers/tap_in_reach.dart';

Future<FakeHomeStateGateway> _pump(
  WidgetTester tester,
  HomeSnapshot home, {
  ({bool? hasNote, bool? hasQuiz}) first = (hasNote: true, hasQuiz: true),
}) async {
  await tester.pumpWidget(const SizedBox());
  final gateway = FakeHomeStateGateway(state: homeJson(path: 'dating'));
  await pumpFlowScreen(
    tester,
    () => MeHomeScreen(home: home),
    size: const Size(390, 1600),
    overrides: [
      homeAuthProvider.overrideWithValue(FakeHomeAuth(testUser('u-me2'))),
      homeStateServiceProvider.overrideWithValue(HomeStateService(gateway)),
      relationshipLifecycleProvider.overrideWith((ref) async => null),
      firstActionInputsProvider.overrideWithValue(first),
    ],
  );
  return gateway;
}

Future<void> _openMoreWays(WidgetTester tester) async {
  await tapInReach(tester, find.text('More ways to use Attune'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('J4 on Dating opens How you use Attune (owner 2026-12-16)', (
    tester,
  ) async {
    final gateway = await _pump(tester, snapshotOf(homeJson(path: 'dating')));
    await _openMoreWays(tester);
    expect(find.text('at /settings/how-you-use-attune'), findsOneWidget);
    expect(gateway.count('set_my_path'), 0);
  });

  testWidgets('J4 waits for the live path (none from the cache)', (
    tester,
  ) async {
    await _pump(tester, const HomeSnapshot(tab: AppTab.me));
    // The skeleton first while the path is unknown (owner 2026-12-16);
    // with no answer, the page after its 4 s cap.
    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    // The Personal journal card always shows (owner 2026-12-17).
    expect(find.text('Personal journal'), findsOneWidget);
    expect(find.text('More ways to use Attune'), findsNothing);
  });

  testWidgets('the lifecycle card only inside an ending window', (
    tester,
  ) async {
    await _pump(
      tester,
      snapshotOf(
        homeJson(
          path: 'just_me',
          link: 'ended_window',
          windowEndsAt: '2026-11-20T10:00:00Z',
        ),
      ),
    );
    // The faked card is empty (no lifecycle): zero tall and first in the
    // list since the header moved into the app bar (owner 2026-12-15), so
    // the default finder reads it as off screen.
    final card = find.byType(RelationshipLifecycleCard, skipOffstage: false);
    expect(card, findsOneWidget);
    await _pump(tester, snapshotOf(homeJson(path: 'just_me')));
    expect(card, findsNothing);
  });

  // Ruling M-4 (09 P15): inside an ending window, More ways offers no
  // Dating, as R3 offers none.
  testWidgets('inside an ending window, More ways offers no Dating', (
    tester,
  ) async {
    await _pump(
      tester,
      snapshotOf(
        homeJson(
          path: 'just_me',
          link: 'ended_window',
          windowEndsAt: '2026-11-20T10:00:00Z',
        ),
      ),
    );
    await _openMoreWays(tester);
    expect(
      find.text('at /settings/how-you-use-attune?dating=0'),
      findsOneWidget,
    );
  });

  testWidgets('J1 shows while its inputs are unknown; no celebration yet '
      '(owner 2026-12-17: the card always shows)', (tester) async {
    await _pump(
      tester,
      snapshotOf(homeJson(path: 'just_me')),
      first: (hasNote: null, hasQuiz: false),
    );
    expect(find.text('Personal journal'), findsOneWidget);
    expect(find.text('Saved, just for you.'), findsNothing);
  });
}
