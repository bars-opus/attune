// Spec 5 (R5-13, plan review I5): the sheet header's action is a 44 x 44 dp
// target (WCAG 2.5.8 / platform guidance) without making the header taller.
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/buttons/pill_text_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a 44 dp action, same header height', (t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => const MaterialApp(
        home: Scaffold(body: Column(children: [
          BottomSheetHeader(title: 'Plan'),
          BottomSheetHeader(title: 'Plan', actionLabel: 'Save'),
        ])),
      ),
    ));
    // An action is the round pill (owner 2026-12-06); a plain header's
    // button is the round close (owner 2026-12-07), at 44 dp too.
    expect(find.byType(PillTextButton), findsOneWidget);
    final close = t.getSize(find.byTooltip('Close'));
    expect(close.height, greaterThanOrEqualTo(44));
    expect(close.width, greaterThanOrEqualTo(44));
    for (final button in t.widgetList(find.byType(PillTextButton)).map((w) => t.getSize(find.byWidget(w)))) {
      expect(button.height, greaterThanOrEqualTo(44));
      expect(button.width, greaterThanOrEqualTo(44));
    }
    for (final header in t.widgetList(find.byType(BottomSheetHeader))) {
      expect(t.getSize(find.byWidget(header)).height, lessThanOrEqualTo(kHeaderHeight));
    }
  });

  testWidgets('a wider phone: no taller than before (final review M-7)', (t) async {
    t.view.physicalSize = const Size(1290, 2796); // 430 x 932
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => const MaterialApp(
        home: Scaffold(body: Column(children: [BottomSheetHeader(title: 'Plan')])),
      ),
    ));
    final before = 2 * 16 * 430 / 390 + 24; // the old Padding(all: md.w) + label
    expect(t.getSize(find.byType(BottomSheetHeader)).height, closeTo(before, 0.5));
  });
}

// Measured at 390 dp. On any width the header stays 2 x 16.w + 24: the label
// and the 44 dp target do not scale, so the fixed 10 dp give-back is exact
// (final review M-7).
// Measured before the change (Spec 5): the header's height must not grow.
const double kHeaderHeight = 56;
