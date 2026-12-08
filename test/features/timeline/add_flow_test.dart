import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/timeline/presentation/widgets/add_moment_or_reminder_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 8, 15);

  test('what can be added depends on the day', () {
    expect(addChoicesFor(null, now: now), AddChoice.values.toSet());
    // A plan isn't tied to one day (owner 2026-12-08): only from the + button.
    expect(addChoicesFor(DateTime(2026, 11, 8), now: now), {AddChoice.event, AddChoice.moment, AddChoice.reminder});
    // A day gone: remember it or set a reminder, not plan it.
    expect(addChoicesFor(DateTime(2026, 11, 1), now: now), {AddChoice.moment, AddChoice.reminder});
    // A day ahead: put it on the calendar or be reminded, not log a moment yet.
    expect(addChoicesFor(DateTime(2026, 11, 20), now: now), {AddChoice.event, AddChoice.reminder});
  });

  Future<void> open(WidgetTester t, {DateTime? day}) async {
    await t.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder:
            (_, __) => MaterialApp(
              home: Builder(
                builder:
                    (context) => TextButton(
                      onPressed: () => AddMomentOrReminderSheet.show(context, day: day),
                      child: const Text('add'),
                    ),
              ),
            ),
      ),
    );
    await t.tap(find.text('add'));
    await t.pumpAndSettle();
  }

  // Four clear ways in (owner 2026-12-08): a time on the calendar, a plan in
  // Planning, a moment, a reminder. No "Plan something" any more.
  testWidgets('from the + button: all four, each with its own icon', (t) async {
    await open(t);
    expect(find.text('Plan something together'), findsNothing);
    expect(find.text('Add to the calendar'), findsOneWidget);
    expect(find.text('Start a plan'), findsOneWidget);
    expect(find.byIcon(Icons.checklist_rounded), findsOneWidget);
    expect(find.text('Log a moment'), findsOneWidget);
    expect(find.text('Add a reminder'), findsOneWidget);
    expect(find.byIcon(Icons.event_rounded), findsOneWidget);
    expect(find.byIcon(Icons.auto_awesome_outlined), findsOneWidget);
    expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
  });

  testWidgets('for a day ahead: named by its date, no moment yet', (t) async {
    final day = DateTime.now().add(const Duration(days: 10));
    final date = DateTime(day.year, day.month, day.day);
    await open(t, day: date);
    expect(find.text('Add to ${MyDateFormat.toDate(date)}'), findsOneWidget);
    expect(find.text('Log a moment'), findsNothing);
    expect(find.text('Add to the calendar'), findsOneWidget);
    expect(find.text('Start a plan'), findsNothing);
  });
}
