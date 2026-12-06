import 'package:attune/core/widgets/app_date_range_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _open(WidgetTester t, void Function(DateTimeRange?) got) async {
  await t.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      builder:
          (_, __) => MaterialApp(
            home: Builder(
              builder:
                  (context) => Scaffold(
                    body: TextButton(
                      onPressed:
                          () async => got(
                            await showAppDateRangePicker(
                              context: context,
                              firstDate: DateTime(2026, 1, 1),
                              lastDate: DateTime(2026, 12, 31),
                              initialDateRange: DateTimeRange(
                                start: DateTime(2026, 6, 1),
                                end: DateTime(2026, 6, 4),
                              ),
                            ),
                          ),
                      child: const Text('open'),
                    ),
                  ),
            ),
          ),
    ),
  );
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
}

void main() {
  testWidgets("the range picker's Done is the round white pill", (t) async {
    await _open(t, (_) {});
    final done = find.widgetWithText(TextButton, 'Done');
    expect(done, findsOneWidget);
    final material = t.widget<Material>(
      find.descendant(of: done, matching: find.byType(Material)).first,
    );
    expect(material.shape, isA<StadiumBorder>());
    expect(t.getSize(done).height, greaterThanOrEqualTo(44));
  });

  testWidgets('Done answers the picked range', (t) async {
    DateTimeRange? range;
    await _open(t, (r) => range = r);
    await t.tap(find.widgetWithText(TextButton, 'Done'));
    await t.pumpAndSettle();
    expect(
      range,
      DateTimeRange(start: DateTime(2026, 6, 1), end: DateTime(2026, 6, 4)),
    );
  });
}
