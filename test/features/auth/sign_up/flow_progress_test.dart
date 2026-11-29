// Owner 2026-11-28: beside the back button, "2/6" for a new account's
// sign-up; the number rolls (the app's AnimatedRollingCounter) as the step
// changes, and only one number is ever on screen.

import 'package:attune/core/ui/motion/shared_axis_step.dart';
import 'package:attune/core/widgets/animated_rolling_counter.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_frame.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_progress.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/flow_harness.dart';

Widget _frame(String title) =>
    FlowFrame(title: title, onBack: () {}, body: const SizedBox(height: 40));

/// The counts on screen and visible.
List<int> _visibleCounts(WidgetTester tester) => [
  for (final element in find.byType(AnimatedRollingCounter).evaluate())
    if (element.findAncestorWidgetOfExactType<Visibility>()?.visible ?? true)
      (element.widget as AnimatedRollingCounter).count,
];

void main() {
  testWidgets('a step in the flow says where it is; one outside says nothing', (
    tester,
  ) async {
    await pumpFlowScreen(
      tester,
      () => FlowProgress(step: 3, total: 6, child: _frame('A2')),
    );
    expect(_visibleCounts(tester), [3]);
    expect(
      find.byWidgetPredicate(
        (w) => w is AnimatedRollingCounter && w.suffix == '/6',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Step 3 of 6'), findsOneWidget);

    await pumpFlowScreen(tester, () => _frame('Settings'));
    expect(find.byType(FlowProgressCount), findsNothing);
  });

  for (final (forward, from, to) in [(true, 2, 3), (false, 3, 2)]) {
    testWidgets('${forward ? 'forward' : 'back'}: one number, rolling from '
        '$from to $to', (tester) async {
      late StateSetter set;
      var step = from;
      var isForward = forward;
      await pumpFlowScreen(
        tester,
        () => StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return SharedAxisStep(
              stepKey: step,
              forward: isForward,
              choreographed: true,
              child: FlowProgress(step: step, total: 6, child: _frame('$step')),
            );
          },
        ),
      );
      expect(_visibleCounts(tester), [from]);

      set(() {
        step = to;
        isForward = forward;
      });
      await tester.pump();
      // The leaving step's number is hidden at once; the arriving one
      // starts on the number just left...
      expect(_visibleCounts(tester), [from]);
      await tester.pump();
      // ...then rolls to its own.
      expect(_visibleCounts(tester), [to]);
      await tester.pumpAndSettle();
      expect(_visibleCounts(tester), [to]);
    });
  }
}
