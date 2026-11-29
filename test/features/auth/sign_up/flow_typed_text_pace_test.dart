// Owner 2026-11-28: a long title types as visibly as a short one: paced
// per character (50 ms), between 0.8 s and 2.6 s.

import 'package:attune/features/auth/sign_up/presentation/widgets/flow_typed_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// How much of [text] shows after [elapsed].
  Future<String> shownAfter(
    WidgetTester tester,
    String text,
    Duration elapsed,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: FlowTypedText(text))),
    );
    await tester.pump(elapsed);
    final rich = tester.widget<RichText>(
      find.descendant(
        of: find.byType(FlowTypedText),
        matching: find.byType(RichText),
      ),
    );
    final line = (rich.text as TextSpan).children!.first as TextSpan;
    return (line.children!.first as TextSpan).text!;
  }

  const long = "Glad you'll use Attune with your partner.";

  testWidgets('a long title is still typing well after the old 600 ms', (
    tester,
  ) async {
    final shown = await shownAfter(
      tester,
      long,
      const Duration(milliseconds: 1000),
    );
    // 41 characters at 50 ms: about half by 1 s.
    expect(shown.length, inInclusiveRange(15, 25));
    await tester.pumpAndSettle();
  });

  testWidgets('and finishes in about 2 s', (tester) async {
    final shown = await shownAfter(
      tester,
      long,
      const Duration(milliseconds: 2100),
    );
    expect(shown, long);
  });

  testWidgets('a short one still takes at least 0.8 s', (tester) async {
    final shown = await shownAfter(
      tester,
      'Hi.',
      const Duration(milliseconds: 400),
    );
    expect(shown.length, lessThan(3));
    await tester.pumpAndSettle();
  });
}
