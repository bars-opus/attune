// Owner 2026-11-28: on every flow step a tap outside a field puts the
// keyboard away; a tap on the field keeps it.

import 'package:attune/features/auth/sign_up/presentation/steps/name_step.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/flow_harness.dart';

void main() {
  bool fieldFocused(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus;

  testWidgets('a tap on empty space unfocuses; a tap on the field keeps it', (
    tester,
  ) async {
    await pumpFlowScreen(
      tester,
      () => NameStep(onSubmit: (_) {}, onBack: () {}),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(fieldFocused(tester), isTrue);

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(fieldFocused(tester), isTrue);

    // Empty space between the field and the Continue button.
    final field = tester.getBottomLeft(find.byType(TextField));
    await tester.tapAt(Offset(field.dx + 4, field.dy + 120));
    await tester.pump();
    expect(fieldFocused(tester), isFalse);
  });

  testWidgets('Continue puts the keyboard away as it is tapped', (
    tester,
  ) async {
    String? sent;
    await pumpFlowScreen(
      tester,
      () => NameStep(onSubmit: (n) => sent = n, onBack: () {}),
    );
    await tester.enterText(find.byType(TextField), 'Ama');
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(fieldFocused(tester), isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
    expect(sent, 'Ama');
  });
}
