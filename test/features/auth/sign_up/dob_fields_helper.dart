import 'package:flutter_test/flutter_test.dart';

/// A2 opens on the date wheel; tests that type the date switch to the
/// three fields first ("Type it instead"). Does nothing once they show.
Future<void> useDobFields(WidgetTester tester) async {
  final link = find.text('Type it instead');
  if (link.evaluate().isEmpty) return;
  await tester.ensureVisible(link.first);
  await tester.tap(link.first);
  await tester.pump();
  // The fields fade and rise in (owner 2026-11-28): wait them in.
  await tester.pump(const Duration(milliseconds: 400));
}

/// One of A2's typed fields ('Day', 'Month' or 'Year'), found as a screen
/// reader names it: "Day of birth", then its hint ("DD").
Finder dobField(String part) => find.bySemanticsLabel(RegExp('^$part of birth'));

/// A3's number field, found as a screen reader names it ("Phone number",
/// then its hint).
Finder phoneField() => find.bySemanticsLabel(RegExp('^Phone number'));
