// Owner 2026-11-28: a correct code: the six boxes gather in the middle,
// become one green circle, a check draws in it; only then does the flow
// move on. With reduce motion the check simply fades in under the boxes.

import 'package:attune/core/ui/motion/motion_tokens.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/one_time_code_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/flow_harness.dart';

class _Host extends StatefulWidget {
  const _Host({required this.onShown});
  final VoidCallback onShown;
  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  final code = TextEditingController(text: '123456');
  bool accepted = false;

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        OneTimeCodeField(
          controller: code,
          semanticsLabel: 'Code',
          onCompleted: (_) {},
          accepted: accepted,
          onAcceptedShown: widget.onShown,
        ),
        TextButton(
          onPressed: () => setState(() => accepted = true),
          child: const Text('accept'),
        ),
      ],
    ),
  );
}

void main() {
  testWidgets('the boxes gather, become the check, then say so once', (
    tester,
  ) async {
    var shown = 0;
    await pumpFlowScreen(tester, () => _Host(onShown: () => shown++));
    final first = tester.getCenter(find.text('1'));
    final last = tester.getCenter(find.text('6'));
    final middle = (first.dx + last.dx) / 2;

    await tester.tap(find.text('accept'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    // Gathered: the first and last digits have closed in on the middle.
    expect(
      (tester.getCenter(find.text('1')).dx - middle).abs(),
      lessThan((first.dx - middle).abs() / 2),
    );
    expect(shown, 0);

    await tester.pump(kCodeAcceptedAnimation);
    await tester.pump();
    expect(shown, 1, reason: 'the flow moves on once the check has drawn');
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).shape == BoxShape.circle,
      ),
      findsOneWidget,
    );
  });

  testWidgets('reduce motion: the boxes stay, the check fades in under them', (
    tester,
  ) async {
    var shown = 0;
    await pumpFlowScreen(
      tester,
      () => _Host(onShown: () => shown++),
      reduceMotion: true,
    );
    final before = tester.getCenter(find.text('1'));
    await tester.tap(find.text('accept'));
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.text('1')), before);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(shown, 1);
  });
}
