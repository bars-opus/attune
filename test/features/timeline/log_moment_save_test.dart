import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/ui/readable_color.dart';
import 'package:attune/core/widgets/app_choice_card.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/timeline/data/models/timeline_event_model.dart';
import 'package:attune/features/timeline/presentation/providers/timeline_providers.dart';
import 'package:attune/features/timeline/presentation/screens/log_moment_details_screen.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/core/widgets/stepped_sheet.dart';
import 'package:flutter/cupertino.dart' show CupertinoDatePicker;
import 'package:attune/core/widgets/animated_rolling_counter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/features/timeline/presentation/widgets/calendar_day_indicators.dart';

TimelineEventModel _event(String title) => TimelineEventModel(
  id: 'e1',
  relationshipId: 'rel',
  loggedBy: 'ama',
  eventType: 'highlight',
  title: title,
  occurredAt: DateTime(2026, 10, 10),
  createdAt: DateTime(2026, 10, 10),
);

/// The details form, failing its first [fail] creates.
Future<List<String>> _pump(WidgetTester t, {int fail = 0}) async {
  final created = <String>[];
  var failures = fail;
  t.view.physicalSize = const Size(1200, 4000);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        createTimelineEventProvider.overrideWith((ref, p) async {
          if (failures > 0) {
            failures--;
            throw Exception('PostgrestException(message: offline)');
          }
          created.add(p.title);
          return _event(p.title);
        }),
      ],
      child: MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
        home: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => const LogMomentDetailsScreen(eventType: 'highlight'),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
  return created;
}


/// Next through the steps (stepped sheet, owner 2026-12-08) until Save.
Future<void> _toSave(WidgetTester t) async {
  for (var i = 0; i < 4 && find.text('Save').evaluate().isEmpty; i++) {
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
  }
}

/// Past What happened (a title in) to When.
Future<void> _toWhen(WidgetTester t, {String title = 'Date night'}) async {
  if (find.byType(TextFormField).evaluate().isNotEmpty) {
    final field = find.byType(TextFormField).first;
    if (t.widget<TextFormField>(field).controller?.text.isEmpty ?? true) {
      await t.enterText(field, title);
    }
  }
  await t.tap(find.text('Next'));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('a save that failed goes through when tried again', (t) async {
    final created = await _pump(t, fail: 1);
    await t.enterText(find.byType(TextFormField).first, 'Date night');
    await t.pump();
    await _toSave(t);
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(created, isEmpty);
    // A plain message, never the raw error.
    expect(find.textContaining("Postgrest"), findsNothing);
    expect(find.text("Couldn't save that moment. Please try again."), findsOneWidget);

    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(created, ['Date night']);
  });

  testWidgets('emptying the note on an edit clears it', (t) async {
    final updates = <({String? note, bool clearNote})>[];
    t.view.physicalSize = const Size(1200, 4000);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          updateTimelineEventProvider.overrideWith((ref, p) async {
            updates.add((note: p.note, clearNote: p.clearNote));
            return _event(p.title ?? '');
          }),
        ],
        child: MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
          home: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder:
                (_, __) => LogMomentDetailsScreen(
                  eventType: 'highlight',
                  editEventId: 'e1',
                  initialData: {
                    'title': 'Date night',
                    'note': 'Jollof place',
                    'occurred_at': DateTime(2026, 10, 10),
                  },
                ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextFormField, 'Jollof place'), '');
    await t.pump();
    await _toSave(t);
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(updates.single.note, isNull);
    expect(updates.single.clearNote, isTrue);
  });

  testWidgets('the date reads in the app format, and older moments can be picked', (t) async {
    await _pump(t);
    await _toWhen(t);
    final today = DateTime.now();
    expect(find.text(MyDateFormat.toDate(today)), findsOneWidget);
    await t.tap(find.text(MyDateFormat.toDate(today)));
    await t.pumpAndSettle();
    final picker = t.widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker));
    expect(picker.minimumDate!.year, lessThanOrEqualTo(1950));
  });

  Future<(List<String>, List<Object?>)> openSheet(WidgetTester t, {DateTime? day}) async {
    final created = <String>[];
    final results = <Object?>[];
    t.view.physicalSize = const Size(1200, 4000);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          createTimelineEventProvider.overrideWith((ref, p) async {
            created.add(p.eventType);
            return _event(p.title);
          }),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder:
              (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
                home: Scaffold(
                  body: Builder(
                    builder:
                        (context) => TextButton(
                          onPressed: () async => results.add(await showMomentSheet(context, day: day)),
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
    return (created, results);
  }

  testWidgets('steps: the kind, what happened, when, how it felt, then save', (t) async {
    final (created, results) = await openSheet(t);
    expect(find.text('What kind of moment?'), findsOneWidget);
    for (final type in ['milestone', 'highlight', 'conflict', 'first', 'anniversary']) {
      expect(find.widgetWithText(AppChoiceCard, calendarEventTypeLabel(lookupAppLocalizations(const Locale('en')), type)), findsOneWidget);
    }
    // Fresh: no Next until a kind is chosen (choosing moves on).
    expect(find.text('Next'), findsNothing);
    // Picking one moves on by itself.
    await t.tap(find.widgetWithText(AppChoiceCard, 'Highlight'));
    await t.pumpAndSettle();
    expect(find.text('What happened?'), findsOneWidget);
    // No title: it stays.
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    expect(find.text('What happened?'), findsOneWidget);
    expect(find.text('Give it a title.'), findsOneWidget);
    await t.enterText(find.byType(TextFormField).first, 'Date night');
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    expect(find.text('When was it?'), findsOneWidget);
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    expect(find.text('How did it feel?'), findsOneWidget);
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(created, ['highlight']);
    expect(results, [true]);
    expect(find.byType(LogMomentDetailsScreen), findsNothing);
  });

  testWidgets('the sheet opened from a day starts on it', (t) async {
    final day = DateTime(2026, 9, 12);
    await openSheet(t, day: day);
    await t.tap(find.widgetWithText(AppChoiceCard, 'Highlight'));
    await t.pumpAndSettle();
    await _toWhen(t);
    expect(find.text(MyDateFormat.toDate(day)), findsOneWidget);
  });

  testWidgets('a memory dated ahead (it follows its reminder) still opens its date picker', (t) async {
    final ahead = DateTime.now().add(const Duration(days: 40));
    final day = DateTime(ahead.year, ahead.month, ahead.day);
    t.view.physicalSize = const Size(1200, 4000);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
          home: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder:
                (_, __) => LogMomentDetailsScreen(
                  eventType: 'anniversary',
                  editEventId: 'e1',
                  initialData: {'title': 'Our day', 'occurred_at': day},
                ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await _toWhen(t);
    await t.tap(find.text(MyDateFormat.toDate(day)));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    final wheel = t.widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker));
    expect(wheel.maximumDate!.isBefore(day), isFalse);
  });

  group('looks like the other sheets', () {
    testWidgets('a stepped sheet; the date is a row with the app wheel', (t) async {
      await openSheet(t);
      expect(find.byType(SteppedSheet), findsOneWidget);
      expect(find.byType(BottomSheetHeader), findsNothing);
      expect(find.byType(AppBar), findsNothing);
      await t.tap(find.widgetWithText(AppChoiceCard, 'Highlight'));
      await t.pumpAndSettle();
      await _toWhen(t);
      final today = DateTime.now();
      final dateRow = t.widget<InfoRowWidget>(find.widgetWithText(InfoRowWidget, MyDateFormat.toDate(today)));
      expect(dateRow.showDivider, isTrue);
      await t.tap(find.text(MyDateFormat.toDate(today)));
      await t.pumpAndSettle();
      final wheel = t.widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker));
      expect(wheel.minimumDate!.year, lessThanOrEqualTo(1950));
    });

    testWidgets('editing leaves out the kind and starts on what happened', (t) async {
      t.view.physicalSize = const Size(1200, 4000);
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        ProviderScope(
          child: MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
            home: ScreenUtilInit(
              designSize: const Size(390, 844),
              builder:
                  (_, __) => LogMomentDetailsScreen(
                    eventType: 'highlight',
                    editEventId: 'e1',
                    initialData: {'title': 'Date night', 'occurred_at': DateTime(2026, 10, 10)},
                  ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Edit Highlight'), findsOneWidget);
      expect(find.byType(AppChoiceCard), findsNothing);
    });

    testWidgets('the kind is a plain radio list: one chosen at a time', (t) async {
      await openSheet(t);
      AppChoiceCard radio(String label) =>
          t.widget<AppChoiceCard>(find.widgetWithText(AppChoiceCard, label, skipOffstage: false));
      expect(radio('Milestone').selected, isFalse);
      await t.tap(find.text('First'));
      await t.pump();
      expect(radio('First').selected, isTrue);
      await t.pumpAndSettle();
      // It moved on; back to change it.
      await t.tap(find.byTooltip('Back'));
      await t.pumpAndSettle();
      await t.tap(find.text('Conflict'));
      await t.pump();
      expect(radio('First').selected, isFalse);
      expect(radio('Conflict').selected, isTrue);
      await t.pumpAndSettle();
    });
  });

  testWidgets('each kind has its calendar icon; the fields take its colour', (t) async {
    await openSheet(t);
    for (final type in ['milestone', 'highlight', 'conflict', 'first', 'anniversary']) {
      final icon = find.byKey(ValueKey('moment-kind-icon-$type'));
      expect(icon, findsOneWidget);
      expect(find.descendant(of: icon, matching: find.byIcon(calendarEventTypeIcon(type))), findsOneWidget);
    }
    await t.tap(find.widgetWithText(AppChoiceCard, 'First'));
    await t.pumpAndSettle();
    final field = find.byType(TextFormField).first;
    final theme = Theme.of(t.element(field));
    // The calendar's purple for First.
    expect(theme.colorScheme.primary, readableOn(const Color(0xFF7B1FA2), theme.colorScheme.neutral, minimum: 3));
    expect(theme.textSelectionTheme.cursorColor, theme.colorScheme.primary);
  });

  testWidgets('how it felt: a tap at each notch, the number rolls', (t) async {
    final haptics = <String>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments as String);
      return null;
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await _pump(t);
    await _toWhen(t);
    await _toSave(t);
    expect(find.text('Not set'), findsOneWidget);
    haptics.clear(); // the step changes tick too
    await t.drag(find.byType(Slider), const Offset(200, 0));
    await t.pumpAndSettle();
    expect(find.byType(AnimatedRollingCounter), findsOneWidget);
    expect(haptics.where((h) => h == 'HapticFeedbackType.lightImpact').length, greaterThan(1));
  });

  testWidgets('the date wheel has a Done that puts it away', (t) async {
    await _pump(t);
    await _toWhen(t);
    await t.tap(find.text(MyDateFormat.toDate(DateTime.now())));
    await t.pumpAndSettle();
    expect(find.byType(CupertinoDatePicker), findsOneWidget);
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
    expect(find.byType(CupertinoDatePicker), findsNothing);
  });

  testWidgets('back on the kinds, with one chosen: Next shows', (t) async {
    await openSheet(t);
    await t.tap(find.widgetWithText(AppChoiceCard, 'First'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Back'));
    await t.pumpAndSettle();
    expect(find.text('What kind of moment?'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('the slider thumb is the larger one', (t) async {
    await _pump(t);
    await _toWhen(t);
    await _toSave(t);
    final theme = SliderTheme.of(t.element(find.byType(Slider)));
    expect((theme.thumbShape! as RoundSliderThumbShape).enabledThumbRadius, 12);
  });
}
