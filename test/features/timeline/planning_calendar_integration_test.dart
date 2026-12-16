import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/timeline/presentation/widgets/calendar_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';


PlanningCalendarEntry _item({bool complete = false}) => PlanningCalendarEntry(
      kind: PlanningCalendarKind.item, entryId: 'e1', itemId: 'i1',
      date: DateTime(2026, 6, 15), title: 'Water the plants', isComplete: complete);

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: Scaffold(body: SingleChildScrollView(child: child))),
        child: child,
      ));

  // The small circular indicator CalendarStrip draws under a day number
  // (see the original test for why "small and circular" rather than a size).
  bool dayCellHasDot(WidgetTester tester, String dayNumber) {
    final textFinder = find.text(dayNumber);
    if (textFinder.evaluate().isEmpty) return false;
    final cellColumn = find.ancestor(of: textFinder, matching: find.byType(Column)).evaluate().first;
    return find
        .descendant(
          of: find.byWidget(cellColumn.widget),
          matching: find.byWidgetPredicate((w) {
            if (w is! Container) return false;
            final d = w.decoration;
            final width = w.constraints?.maxWidth;
            return d is BoxDecoration && d.shape == BoxShape.circle && width != null && width > 0 && width <= 20;
          }),
        )
        .evaluate()
        .isNotEmpty;
  }

  testWidgets('CalendarStrip shows a dot for a day with only a Planning entry, none for an empty day', (tester) async {
    final day = DateTime(2026, 6, 15);
    await pump(
      tester,
      CalendarStrip(
        focusedMonth: DateTime(2026, 6, 1),
        eventsByDate: const {},
        planningEntriesByDate: {day: [_item()]},
        onDaySelected: (_) {},
        onMonthChanged: (_) {},
      ),
    );
    expect(dayCellHasDot(tester, '15'), isTrue);
    expect(dayCellHasDot(tester, '16'), isFalse);
  });
}
