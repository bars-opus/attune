import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/timeline/presentation/widgets/add_moment_or_reminder_sheet.dart';
import 'package:attune/core/ui/glass/liquid_glass.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/features/appreciation/data/appreciation_service.dart'
    show appreciationEnabledProvider;
import 'package:attune/features/wins/presentation/win_providers.dart'
    show winsEnabledProvider;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 8, 15);

  test('what can be added depends on the day', () {
    // The note and the win only while they're on (Spec 7).
    expect(addChoicesFor(null, now: now), {AddChoice.event, AddChoice.plan, AddChoice.moment, AddChoice.reminder});
    expect(
      addChoicesFor(null, now: now, appreciation: true, wins: true),
      AddChoice.values.toSet(),
    );
    // Never from a day: they aren't tied to one.
    expect(
      addChoicesFor(DateTime(2026, 11, 8), now: now, appreciation: true, wins: true),
      {AddChoice.event, AddChoice.moment, AddChoice.reminder},
    );
    // A plan isn't tied to one day (owner 2026-12-08): only from the + button.
    expect(addChoicesFor(DateTime(2026, 11, 8), now: now), {AddChoice.event, AddChoice.moment, AddChoice.reminder});
    // A day gone: remember it or set a reminder, not plan it.
    expect(addChoicesFor(DateTime(2026, 11, 1), now: now), {AddChoice.moment, AddChoice.reminder});
    // A day ahead: put it on the calendar or be reminded, not log a moment yet.
    expect(addChoicesFor(DateTime(2026, 11, 20), now: now), {AddChoice.event, AddChoice.reminder});
  });

  Future<void> open(
    WidgetTester t, {
    DateTime? day,
    bool appreciation = false,
    bool wins = false,
  }) async {
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          appreciationEnabledProvider.overrideWith((ref) async => appreciation),
          winsEnabledProvider.overrideWith((ref) async => wins),
        ],
        child: ScreenUtilInit(
        designSize: const Size(375, 812),
        builder:
            (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
              home: Builder(
                builder:
                    (context) => TextButton(
                      onPressed: () => AddMomentOrReminderSheet.show(context, day: day),
                      child: const Text('add'),
                    ),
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

  // Moved from the Agenda's Good things (owner 2026-12-08).
  testWidgets('with Good things on: I noticed… and Share a win, after the four', (t) async {
    await open(t, appreciation: true, wins: true);
    expect(find.text('I noticed…'), findsOneWidget);
    expect(find.text('Share a win'), findsOneWidget);
    expect(
      t.getTopLeft(find.text('Add a reminder')).dy,
      lessThan(t.getTopLeft(find.text('I noticed…')).dy),
    );
  });

  testWidgets('with Good things off: neither is offered', (t) async {
    await open(t);
    expect(find.text('I noticed…'), findsNothing);
    expect(find.text('Share a win'), findsNothing);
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

  testWidgets('a liquid glass menu (owner 2026-12-08), each row with its line', (t) async {
    await open(t);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(LiquidGlass), findsWidgets);
    // A little more solid and blurred than other menus (owner 2026-12-08).
    expect(t.widget<LiquidGlass>(find.byType(LiquidGlass).last).variant, GlassVariant.dense);
    expect(find.text('Lists, a budget and a countdown, in Planning'), findsOneWidget);
    expect(find.text('Anniversary, birthday, or any date'), findsOneWidget);
  });

  testWidgets('choosing a row answers it', (t) async {
    AddChoice? got;
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          appreciationEnabledProvider.overrideWith((ref) async => false),
          winsEnabledProvider.overrideWith((ref) async => false),
        ],
        child: ScreenUtilInit(
        designSize: const Size(375, 812),
        builder:
            (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
              home: Builder(
                builder:
                    (context) => TextButton(
                      onPressed: () async => got = await AddMomentOrReminderSheet.show(context),
                      child: const Text('add'),
                    ),
              ),
            ),
      ),
      ),
    );
    await t.tap(find.text('add'));
    await t.pumpAndSettle();
    await t.tap(find.text('Log a moment'));
    await t.pumpAndSettle();
    expect(got, AddChoice.moment);
  });

  testWidgets('the app divider between rows, none under the last', (t) async {
    await open(t);
    // Four rows, three lines.
    expect(find.byType(AppDivider), findsNWidgets(3));
    final last = t.getRect(find.text('Add a reminder')).bottom;
    for (var i = 0; i < 3; i++) {
      expect(t.getRect(find.byType(AppDivider).at(i)).top, lessThan(last));
    }
  });
}
