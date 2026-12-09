import 'package:attune/core/widgets/buttons/pill_text_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a screen reader finds the pill as its own button by its word', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    var taps = 0;
    await t.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder:
            (_, __) => MaterialApp(
              home: Scaffold(
                body: Row(
                  children: [
                    const Expanded(child: Text('Edit row')),
                    PillTextButton(label: 'Save', onPressed: () => taps++),
                  ],
                ),
              ),
            ),
      ),
    );
    expect(
      t.getSemantics(find.byType(PillTextButton)),
      matchesSemantics(
        label: 'Save',
        isButton: true,
        hasTapAction: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    t.semantics.tap(find.semantics.byLabel('Save'));
    await t.pump();
    expect(taps, 1);
    handle.dispose();
  });
}
