// Owner 2026-11-28: the country list searches with the app's search field
// (the guides' one) and its Done is a white pill, like the flow's round
// back button.

import 'package:attune/core/widgets/search_text_field.dart';
import 'package:attune/features/auth/log_in/domain/phone_country.dart';
import 'package:attune/features/auth/log_in/presentation/widgets/phone_country_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/flow_harness.dart';

void main() {
  Future<void> open(WidgetTester tester) async {
    await pumpFlowScreen(
      tester,
      () => Builder(
        builder:
            (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed:
                      () => showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        builder:
                            (_) => SizedBox(
                              height: 600,
                              child: PhoneCountryPickerSheet(
                                selectedCountry: PhoneCountries.defaultCountry,
                                onCountrySelected: (_) {},
                              ),
                            ),
                      ),
                  child: const Text('open'),
                ),
              ),
            ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('searches with the app search field', (tester) async {
    await open(tester);
    expect(find.byType(SearchFormField), findsOneWidget);
    await tester.enterText(
      find.descendant(
        of: find.byType(SearchFormField),
        matching: find.byType(EditableText),
      ),
      'zzzz',
    );
    await tester.pumpAndSettle();
    expect(find.text('No country found'), findsOneWidget);
  });

  testWidgets('a round close on the left closes the sheet (owner 2026-12-07)', (tester) async {
    await open(tester);
    // Picking a country closes it; there is nothing to finish, so no Done.
    expect(find.text('Done'), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(PhoneCountryPickerSheet), findsNothing);
  });
}
