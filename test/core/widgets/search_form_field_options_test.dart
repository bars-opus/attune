// Owner 2026-11-28: SearchFormField is the app's one search, so it carries
// what the fields it replaced needed: Dating's keyboard that never learns
// (W3 M-12) and Planning's length limit.

import 'package:attune/core/widgets/search_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/flow_harness.dart';

void main() {
  Future<TextField> pump(WidgetTester tester, Widget field) async {
    await pumpFlowScreen(tester, () => Scaffold(body: field));
    return tester.widget<TextField>(find.byType(TextField));
  }

  testWidgets('by default the keyboard suggests and learns, as before', (
    tester,
  ) async {
    final field = await pump(tester, SearchFormField());
    expect(field.enableSuggestions, isTrue);
    expect(field.autocorrect, isTrue);
    expect(field.enableIMEPersonalizedLearning, isTrue);
  });

  testWidgets('privateKeyboard: no suggestions, no correction, no learning', (
    tester,
  ) async {
    final field = await pump(tester, SearchFormField(privateKeyboard: true));
    expect(field.enableSuggestions, isFalse);
    expect(field.autocorrect, isFalse);
    expect(field.enableIMEPersonalizedLearning, isFalse);
  });

  testWidgets('inputFormatters apply to what is typed', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await pump(
      tester,
      SearchFormField(
        controller: controller,
        inputFormatters: [LengthLimitingTextInputFormatter(3)],
      ),
    );
    await tester.enterText(find.byType(TextField), 'abcdef');
    expect(controller.text, 'abc');
  });
}
