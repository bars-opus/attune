// The days count groups its thousands as the days together screen does
// ("1,234"), still or rolling (owner 2026-12-12).
import 'package:attune/core/widgets/app_days_count.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester t, {required bool roll}) => t.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: AppDaysCount(count: 1234, top: 'days', bottom: 'together', roll: roll),
    ),
  ),
);

void main() {
  testWidgets('still: 1,234 with its comma', (t) async {
    await _pump(t, roll: false);
    expect(find.text('1,234'), findsOneWidget);
    expect(find.bySemanticsLabel('1,234 days together'), findsOneWidget);
  });

  testWidgets('rolling: it settles on 1,234', (t) async {
    await _pump(t, roll: true);
    await t.pumpAndSettle();
    expect(find.text('1,234'), findsOneWidget);
  });
}
