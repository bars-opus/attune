// Owner 2026-11-28: one Continue through the flow. Between two steps of the
// one route a Hero can't fly, so the arriving Continue (same tag) shows
// exactly over the leaving one, then glides to its own place; "Not now"
// stays under Continue on the notifications step.

import 'package:attune/core/ui/motion/shared_axis_step.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/notifications_step.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/flow_harness.dart';

void main() {
  testWidgets('Continue comes before Not now on the notifications step', (
    tester,
  ) async {
    await pumpFlowScreen(
      tester,
      () => NotificationsStep(onAsk: () {}, onNotNow: () {}),
    );
    expect(
      tester.getTopLeft(find.text('Continue')).dy,
      lessThan(tester.getTopLeft(find.text('Not now')).dy),
    );
  });

  testWidgets('the arriving Continue starts where the leaving one was and '
      'glides home', (tester) async {
    late StateSetter set;
    var second = false;
    Widget step(bool b) => FlowFrame(
      title: b ? 'B' : 'A',
      onBack: () {},
      body: const SizedBox(height: 40),
      actions: [
        FlowPrimaryButton(
          label: 'Continue',
          heroTag: flowStartHeroTag,
          onPressed: () {},
        ),
        if (b) FlowTextLink(label: 'Not now', onPressed: () {}),
      ],
    );
    await pumpFlowScreen(
      tester,
      () => StatefulBuilder(
        builder: (context, setState) {
          set = setState;
          return SharedAxisStep(
            stepKey: second,
            forward: true,
            choreographed: true,
            child: step(second),
          );
        },
      ),
    );
    final before = tester.getTopLeft(find.text('Continue')).dy;

    set(() => second = true);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    // Mid-change: the new Continue sits where the old one was.
    final arriving = find.text('Continue').last;
    expect(
      tester.getTopLeft(arriving).dy,
      moreOrLessEquals(before, epsilon: 1),
    );

    await tester.pumpAndSettle();
    final after = tester.getTopLeft(find.text('Continue')).dy;
    expect(after, lessThan(before), reason: 'its own place, above Not now');
  });
}
