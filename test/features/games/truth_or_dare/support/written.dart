import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The letters of the answer inked so far on the result's paper, while it
/// is being written (the rest is there, unseen, keeping its room).
String truthOrDareWritten(WidgetTester tester) {
  final text = tester.widget<Text>(find.byKey(const Key('tod-paper-said')));
  final span = text.textSpan! as TextSpan;
  return (span.children!.first as TextSpan).text!;
}
