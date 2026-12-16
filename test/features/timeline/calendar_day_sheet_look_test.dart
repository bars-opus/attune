import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/together/domain/together_item.dart';
import 'package:attune/features/together/presentation/widgets/together_item_row.dart';
import 'package:attune/features/timeline/presentation/widgets/calendar_day_sheet.dart';
import 'package:attune/features/reminders/presentation/reminder_icons.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/day_sheet_kit.dart';

Future<void> _open(WidgetTester t, {List<TogetherItem> items = const [], DateTime? date}) async {
  t.view.physicalSize = const Size(1170, 2532); // a 390-wide phone
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: daySheetOverrides(items),
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder:
            (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
              home: Scaffold(
                body: Builder(
                  builder:
                      (c) => TextButton(
                        onPressed:
                            () => showCalendarDaySheet(
                              context: c,
                              relationshipId: daySheetRel,
                              date: date ?? DateTime(2026, 11, 6),
                            ),
                        child: const Text('open'),
                      ),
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
  testWidgets('the add button is the app\'s circle button', (t) async {
    await _open(t);
    final add = find.byTooltip('Add to this day');
    expect(add, findsOneWidget);
    expect(
      find.ancestor(of: add, matching: find.byType(CircleIconButton)),
      findsOneWidget,
    );
  });

  testWidgets('a Together event in the sheet is the Agenda\'s row', (t) async {
    await _open(
      t,
      items: [
        TogetherItem(
          kind: TogetherItemKind.event,
          id: 'e1',
          date: DateTime(2026, 11, 6),
          allDay: true,
          title: 'Dinner at Buka',
          participantIds: const ['ama', 'kofi'],
        ),
      ],
    );
    expect(find.ancestor(of: find.text('Dinner at Buka'), matching: find.byType(TogetherItemRow)), findsOneWidget);
    // On the Agenda's card, under "What's on" (owner 2026-12-08).
    expect(find.text("What's on"), findsOneWidget);
  });

  testWidgets('only that day\'s items, earliest first', (t) async {
    TogetherItem at(String id, int day, int hour, String title) => TogetherItem(
      kind: TogetherItemKind.event,
      id: id,
      date: DateTime(2026, 11, day),
      startsAt: DateTime(2026, 11, day, hour),
      allDay: false,
      title: title,
      participantIds: const ['ama', 'kofi'],
    );
    await _open(t, items: [at('a', 6, 19, 'Dinner'), at('b', 7, 9, 'Gym'), at('c', 6, 8, 'Breakfast')]);
    expect(find.text('Gym'), findsNothing);
    expect(t.getTopLeft(find.text('Breakfast')).dy, lessThan(t.getTopLeft(find.text('Dinner')).dy));
  });

  testWidgets('the sheet fills the width even before (or without) stories', (t) async {
    await _open(t);
    final title = find.text('Friday, November 6, 2026');
    final content = find.ancestor(of: title, matching: find.byType(Column)).first;
    // The sheet spans the phone; its contents fill it (less 16-point sides).
    expect(t.getSize(find.byType(BottomSheet)).width, 390);
    expect(t.getSize(content).width, 390 - 32);
  });

  testWidgets('a tapped birthday shows the Agenda\'s birthday row', (t) async {
    final today = DateTime.now();
    final day = DateTime(today.year, today.month, today.day).add(const Duration(days: 3));
    await _open(
      t,
      date: day,
      items: [
        TogetherItem(
          kind: TogetherItemKind.reminder,
          id: 'r1',
          date: day,
          allDay: true,
          title: "Ama's birthday",
          participantIds: const ['ama', 'kofi'],
          sourceRef: const {'reminder_type': 'birthday', 'recurrence': 'yearly'},
        ),
      ],
    );
    expect(find.text("Ama's birthday"), findsOneWidget);
    expect(find.byIcon(Icons.cake), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is ReminderOccasionIcon && w.type == 'birthday'), findsOneWidget);
  });
}
