// Spec 1 W3c (§3.10 J3, §2.4): the reminder: its summary, its sheet
// (owner 2026-12-02: a switch, any days, a time wheel, Save), 08:00-21:59
// only, switching it off keeps days and time, and the contextual
// notification ask inside the sheet while notifications are off.
import 'package:attune/core/notifications/presentation/widgets/push_ask_row.dart';
import 'package:attune/core/notifications/services/onesignal_service.dart';
import 'package:attune/core/notifications/services/push_permission_policy.dart';
import 'package:attune/features/me/data/journal_reminder_service.dart';
import 'package:attune/features/me/presentation/widgets/journal_reminder_row.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/fake_reminder_rpc.dart';
import '../../helpers/fake_push_asker.dart';
import '../../helpers/flow_harness.dart';
import '../../helpers/tap_in_reach.dart';

Future<(FlowHarness, FakeReminderRpc, FakePushAsker)> _pump(
  WidgetTester tester, {
  Map<String, dynamic>? stored,
  bool pushGranted = true,
  int failReads = 0,
}) async {
  // A fresh ProviderScope each time (pumpWidget would reuse the last one).
  await tester.pumpWidget(const SizedBox());
  final rpc = FakeReminderRpc();
  if (stored != null) rpc.stored = stored;
  rpc.failReads = failReads;
  final asker = FakePushAsker(granted: pushGranted);
  final h = await pumpFlowScreen(
    tester,
    () => const Scaffold(body: JournalReminderRow()),
    overrides: [
      journalReminderRpcProvider.overrideWithValue(rpc.call),
      pushAskerProvider.overrideWithValue(asker),
    ],
  );
  return (h, rpc, asker);
}

void main() {
  test('the wire shape and the allowed times', () {
    final r = JournalReminder.fromJson({
      'enabled': true,
      'iso_weekday': 3,
      'local_time': '20:15',
    });
    expect(r.enabled, isTrue);
    expect(r.isoWeekday, 3);
    expect(r.time, const TimeOfDay(hour: 20, minute: 15));
    expect(JournalReminder.fromJson(null).enabled, isFalse);
    expect(reminderWireTime(const TimeOfDay(hour: 8, minute: 5)), '08:05');
    expect(reminderTimeAllowed(const TimeOfDay(hour: 8, minute: 0)), isTrue);
    expect(reminderTimeAllowed(const TimeOfDay(hour: 21, minute: 59)), isTrue);
    expect(reminderTimeAllowed(const TimeOfDay(hour: 22, minute: 0)), isFalse);
    expect(reminderTimeAllowed(const TimeOfDay(hour: 7, minute: 59)), isFalse);
  });

  testWidgets('the row reads "Off", then "{weekday}s at {time}"', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Remind me to write'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);
    await _pump(
      tester,
      stored: {'enabled': true, 'iso_weekday': 1, 'local_time': '20:00'},
    );
    expect(find.text('Mondays at 08:00 PM'), findsOneWidget);
  });

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text('Remind me to write'));
    await tester.pumpAndSettle();
  }

  List<Map<String, dynamic>?> sets(FakeReminderRpc rpc) => [
    for (final c in rpc.calls)
      if (c.$1 == 'set_my_journal_reminder') c.$2,
  ];

  // Owner 2026-12-02: no Save button; the switch, a day or the time saves
  // as it changes.
  // Owner 2026-12-16: the sheet's question sits in the middle.
  testWidgets('"When should we remind you?" is centred', (tester) async {
    await _pump(tester);
    await open(tester);
    final title = tester.widget<Text>(find.text('When should we remind you?'));
    expect(title.textAlign, TextAlign.center);
  });

  testWidgets('switching it on saves at once; each day saves too', (
    tester,
  ) async {
    final (_, rpc, _) = await _pump(tester);
    await open(tester);
    expect(find.text('Save'), findsNothing);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(sets(rpc).single, {
      'p_enabled': true,
      'p_iso_weekday': 1,
      'p_iso_weekdays': [1],
      'p_local_time': '20:00',
    });
    await tester.tap(find.byKey(const ValueKey('reminder-day-3')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reminder-day-5')));
    await tester.pumpAndSettle();
    expect(sets(rpc).last!['p_iso_weekdays'], [1, 3, 5]);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Mon, Wed, Fri at 08:00 PM'), findsOneWidget);
  });

  testWidgets('two quick taps: both land, in order', (tester) async {
    final (_, rpc, _) = await _pump(
      tester,
      stored: {
        'enabled': true,
        'iso_weekday': 1,
        'iso_weekdays': [1],
        'local_time': '20:00',
      },
    );
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('reminder-day-2')));
    await tester.tap(find.byKey(const ValueKey('reminder-day-4')));
    await tester.pumpAndSettle();
    expect(sets(rpc).last!['p_iso_weekdays'], [1, 2, 4]);
  });

  testWidgets('on with no day: says so, and nothing is saved', (tester) async {
    final (_, rpc, _) = await _pump(
      tester,
      stored: {
        'enabled': true,
        'iso_weekday': 1,
        'iso_weekdays': [1],
        'local_time': '20:00',
      },
    );
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('reminder-day-1')));
    await tester.pumpAndSettle();
    expect(find.text('Choose at least one day.'), findsOneWidget);
    expect(sets(rpc), isEmpty);
  });

  // Settings audit: switched off with no day picked, the server keeps the
  // saved days (p_iso_weekdays null), so the app shows those, not Monday.
  test('off with no day: the app keeps the saved days, as the server does', () async {
    final rpc = FakeReminderRpc()
      ..stored = {
        'enabled': true,
        'iso_weekdays': [3, 5],
        'iso_weekday': 3,
        'local_time': '20:00',
      };
    final container = ProviderContainer(
      overrides: [journalReminderRpcProvider.overrideWithValue(rpc.call)],
    );
    addTearDown(container.dispose);
    final sub = container.listen(journalReminderProvider, (_, __) {});
    addTearDown(sub.close);
    await container.read(journalReminderProvider.future);
    await container
        .read(journalReminderProvider.notifier)
        .save(
          const JournalReminder(
            enabled: false,
            time: TimeOfDay(hour: 20, minute: 0),
          ),
        );
    final shown = container.read(journalReminderProvider).value!;
    expect(shown.enabled, isFalse);
    expect(shown.isoWeekdays, [3, 5]);
    expect(rpc.stored['iso_weekdays'], [3, 5]);
  });

  test('the days in words', () async {
    final loc = await AppLocalizations.delegate.load(const Locale('en'));
    expect(reminderDays(loc, [1]), 'Mondays');
    expect(reminderDays(loc, [1, 2, 3, 4, 5, 6, 7]), 'Every day');
    expect(reminderDays(loc, [5, 4, 3, 2, 1]), 'Weekdays');
    expect(reminderDays(loc, [7, 6]), 'Weekends');
    expect(reminderDays(loc, [1, 3, 5]), 'Mon, Wed, Fri');
  });

  testWidgets('switching it off saves at once and keeps the days and time', (
    tester,
  ) async {
    final (_, rpc, _) = await _pump(
      tester,
      stored: {
        'enabled': true,
        'iso_weekday': 2,
        'iso_weekdays': [2, 5],
        'local_time': '09:30',
      },
    );
    await open(tester);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(sets(rpc).single, {
      'p_enabled': false,
      'p_iso_weekday': 2,
      'p_iso_weekdays': [2, 5],
      'p_local_time': '09:30',
    });
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Off'), findsOneWidget);
  });

  testWidgets('a refused quiet-hours time is explained', (tester) async {
    final (_, rpc, _) = await _pump(tester);
    rpc.failWith = const PostgrestException(
      message: 'journal_reminder:quiet_hours',
      code: 'P0001',
    );
    await open(tester);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(
      find.text('Reminders can be set from 08:00 AM to 09:59 PM.'),
      findsOneWidget,
    );
  });

  // Owner ruling P-20 (and 2026-12-02): the time opens its own sheet with a
  // wheel that only offers 08:00 to 21:59; Done takes and saves it.
  testWidgets('the time opens a wheel sheet; only 08:00 to 21:59; Done saves', (
    tester,
  ) async {
    final (_, rpc, _) = await _pump(tester);
    await open(tester);
    expect(find.text('Time - 08:00 PM'), findsOneWidget);
    expect(find.text('08:00 AM - 09:59 PM'), findsOneWidget);
    await tapInReach(tester, find.text('Time - 08:00 PM'));
    await tester.pumpAndSettle();
    final wheel = tester.widget<CupertinoDatePicker>(
      find.byType(CupertinoDatePicker),
    );
    expect(wheel.mode, CupertinoDatePickerMode.time);
    expect(wheel.minimumDate!.hour, 8);
    expect(wheel.maximumDate!.hour, 21);
    expect(wheel.maximumDate!.minute, 59);
    expect(wheel.initialDateTime!.hour, 20);
    wheel.onDateTimeChanged(DateTime(2000, 1, 1, 9, 45));
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(CupertinoDatePicker), findsNothing);
    expect(find.text('Time - 09:45 AM'), findsOneWidget);
    expect(sets(rpc).last!['p_local_time'], '09:45');
  });

  // B7 review I-1: an unreadable reminder is unknown, never "Off", and is
  // read again; the real day and time are never overwritten meanwhile.
  const friday = {'enabled': true, 'iso_weekday': 5, 'local_time': '09:30'};

  testWidgets('unreadable at first: not "Off"; opening the sheet reads again', (
    tester,
  ) async {
    await _pump(tester, stored: friday, failReads: 1);
    expect(find.text('Off'), findsNothing);
    await tester.tap(find.text('Remind me to write'));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(find.text('Fridays at 09:30 AM'), findsOneWidget);
  });

  testWidgets('still unreadable: says so, offers no Turn on, then retries', (
    tester,
  ) async {
    final (_, rpc, _) = await _pump(tester, stored: friday, failReads: 2);
    await tester.tap(find.text('Remind me to write'));
    await tester.pumpAndSettle();
    expect(
      find.text("We couldn't load your reminder. Try again."),
      findsOneWidget,
    );
    expect(find.byType(Switch), findsNothing);
    expect(find.text('Save'), findsNothing);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(rpc.calls.where((c) => c.$1 == 'set_my_journal_reminder'), isEmpty);
  });

  testWidgets('unreadable at first: read again on resume', (tester) async {
    await _pump(tester, stored: friday, failReads: 1);
    expect(find.text('Fridays at 09:30 AM'), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Fridays at 09:30 AM'), findsOneWidget);
  });

  testWidgets('unreadable at first: read again a little later (reconnect)', (
    tester,
  ) async {
    await _pump(tester, stored: friday, failReads: 1);
    expect(find.text('Fridays at 09:30 AM'), findsNothing);
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(find.text('Fridays at 09:30 AM'), findsOneWidget);
  });

  testWidgets('notifications off: the J3 ask is in the sheet', (tester) async {
    final (h, _, asker) = await _pump(tester, pushGranted: false);
    await tester.tap(find.text('Remind me to write'));
    await tester.pumpAndSettle();
    expect(find.text('Reminders need notifications.'), findsOneWidget);
    await tapInReach(tester, find.text('Turn on notifications'));
    await tester.pumpAndSettle();
    expect(asker.asked, [PushAskContext.j3]);
    expect(find.text('Reminders need notifications.'), findsNothing);
    expect(h.metrics, ['push_ask_shown:j3', 'push_ask_granted:j3']);
  });

  testWidgets('notifications on: no ask, nothing counted', (tester) async {
    final (h, _, _) = await _pump(tester);
    await tester.tap(find.text('Remind me to write'));
    await tester.pumpAndSettle();
    expect(find.byType(PushAskRow), findsOneWidget);
    expect(find.text('Reminders need notifications.'), findsNothing);
    expect(h.metrics, isEmpty);
  });

  testWidgets('the sheet meets the guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, pushGranted: false);
    await tester.tap(find.text('Remind me to write'));
    await tester.pumpAndSettle();
    await expectFlowGuidelines(tester);
    semantics.dispose();
  });

  testWidgets('J3 sheet goldens', (tester) async {
    await expectFlowGoldens(
      tester,
      'j3_sheet',
      () => const Scaffold(body: JournalReminderSheet()),
      overrides: [
        journalReminderRpcProvider.overrideWithValue(FakeReminderRpc().call),
        pushAskerProvider.overrideWithValue(FakePushAsker()),
      ],
    );
  });
}
