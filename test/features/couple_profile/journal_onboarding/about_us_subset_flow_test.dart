// Journal onboarding Spec 1: AboutUsQuestionFlow asks an ordered subset of
// the questions (the ones still missing) besides the full sequence and a
// single `only:` question. The subset counts over its own length, every
// question is skippable, each answer saves on Continue, and the last one
// finishes back to the caller.
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/features/couple_profile/data/couple_profile_service.dart';
import 'package:attune/features/couple_profile/presentation/screens/about_us_question_flow.dart';
import 'package:attune/features/onboarding/presentation/providers/flow_flags.dart'
    show coupleProfileEnabledProvider;
import 'package:attune/features/timeline/presentation/providers/timeline_providers.dart'
    show togetherChangeSignalProvider;
import 'package:attune/home/home_seams.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_couple_profile.dart';
import '../../../helpers/flow_harness.dart';
import '../../../helpers/home_harness.dart';
import '../../../helpers/tap_in_reach.dart';

const _uid = 'u-subset';
const _rel = 'rel-subset';
final _today = DateTime(2026, 12, 3, 10);

const _core = [
  AboutUsQuestion.stage,
  AboutUsQuestion.living,
  AboutUsQuestion.children,
];

List<Override> _overrides(FakeCoupleProfileServer server) => [
  coupleProfileEnabledProvider.overrideWithValue(true),
  coupleProfileRpcProvider.overrideWithValue(server.rpc),
  homeAuthProvider.overrideWithValue(FakeHomeAuth(testUser(_uid))),
  togetherChangeSignalProvider.overrideWith((ref, id) => const Stream.empty()),
  coupleNameProvider.overrideWith((ref, id) async => null),
];

Widget _flow(List<AboutUsQuestion> questions, {VoidCallback? onDone}) =>
    AboutUsQuestionFlow(
      target: const AboutUsTarget.shared(_rel),
      questions: questions,
      now: () => _today,
      onDone: onDone ?? () {},
    );

Future<void> _continue(WidgetTester tester, [String label = 'Continue']) async {
  await tester.ensureVisible(find.text(label));
  await tapInReach(tester, find.text(label));
  await tester.pumpAndSettle();
}

Map<String, dynamic>? _lastPatch(FakeCoupleProfileServer server) {
  final updates = server.calls.where((c) => c.$1.startsWith('update_'));
  if (updates.isEmpty) return null;
  return Map<String, dynamic>.from(updates.last.$2!['p_patch'] as Map);
}

int _updates(FakeCoupleProfileServer server) =>
    server.calls.where((c) => c.$1.startsWith('update_')).length;

void main() {
  testWidgets('the subset in its order, counted over its own length; skip, '
      'save, then Done finishes back to the caller', (tester) async {
    final server = FakeCoupleProfileServer();
    var done = 0;
    await pumpFlowScreen(
      tester,
      () => _flow(_core, onDone: () => done++),
      overrides: _overrides(server),
    );

    // AU1, "1 of 3".
    expect(find.text('What best describes you two right now?'), findsOneWidget);
    expect(find.text('1 of 3'), findsOneWidget);
    expect(find.bySemanticsLabel('Question 1 of 3'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    // Married adds no AU3 here: the subset is what was asked for.
    await tapInReach(tester, find.text('Married'));
    await tester.pumpAndSettle();
    await _continue(tester);
    expect(_lastPatch(server), {'stage': 'married', 'stage_words': null});
    expect(server.calls.last.$1, 'update_couple_profile');

    // AU4, "2 of 3", skipped: nothing written.
    expect(find.text('How do you two live?'), findsOneWidget);
    expect(find.text('2 of 3'), findsOneWidget);
    expect(find.text('What year did you marry?'), findsNothing);
    final before = _updates(server);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(_updates(server), before, reason: 'Skip writes nothing');

    // AU5, "3 of 3", the last: Done.
    expect(
      find.text('Are there children in your life together?'),
      findsOneWidget,
    );
    expect(find.text('3 of 3'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
    await tapInReach(tester, find.text('No'));
    await tester.pumpAndSettle();
    expect(done, 0);
    await _continue(tester, 'Done');
    expect(_lastPatch(server), {
      'children': 'none',
      'child_age_bands': <String>[],
    });
    expect(done, 1);
  });

  testWidgets('one missing question is still the first-time flow: "1 of 1", '
      'Skip, Done (not the single edit\'s auto-save)', (tester) async {
    final server = FakeCoupleProfileServer();
    var done = 0;
    await pumpFlowScreen(
      tester,
      () => _flow(const [AboutUsQuestion.living], onDone: () => done++),
      overrides: _overrides(server),
    );
    expect(find.text('How do you two live?'), findsOneWidget);
    expect(find.text('1 of 1'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    await tester.tap(find.text('Together'));
    await tester.pumpAndSettle();
    expect(_updates(server), 0, reason: 'saved on Done, not as given');
    await _continue(tester, 'Done');
    expect(_lastPatch(server), {'living': 'together'});
    expect(done, 1);
  });

  testWidgets('Skip on the last question finishes too, writing nothing', (
    tester,
  ) async {
    final server = FakeCoupleProfileServer();
    var done = 0;
    await pumpFlowScreen(
      tester,
      () => _flow(const [AboutUsQuestion.children], onDone: () => done++),
      overrides: _overrides(server),
    );
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(done, 1);
    expect(_updates(server), 0);
  });

  testWidgets('Back steps back, and from the first question leaves', (
    tester,
  ) async {
    final server = FakeCoupleProfileServer();
    var done = 0;
    await pumpFlowScreen(
      tester,
      () => _flow(const [
        AboutUsQuestion.living,
        AboutUsQuestion.children,
      ], onDone: () => done++),
      overrides: _overrides(server),
    );
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 2'), findsOneWidget);
    expect(done, 0);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(done, 1);
  });

  testWidgets('fits 200% text, and meets the guidelines', (tester) async {
    final server = FakeCoupleProfileServer();
    final handle = tester.ensureSemantics();
    await pumpFlowScreen(
      tester,
      () => _flow(_core),
      overrides: _overrides(server),
      textScale: 2.0,
      rootTextScaleCap: 2.0,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('1 of 3'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
