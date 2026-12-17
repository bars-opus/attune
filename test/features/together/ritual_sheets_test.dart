import 'dart:ui' show Locale;
import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:math' as math;

import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    as quiz;
import 'package:attune/features/together/data/together_repository.dart';
import 'package:attune/features/together/domain/together_need.dart';
import 'package:attune/features/together/domain/together_ritual.dart';
import 'package:attune/features/together/presentation/together_providers.dart';
import 'package:attune/features/together/presentation/widgets/ritual_sheets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'together_repository_test.dart' show FakeTogetherGateway;

final _l = lookupAppLocalizations(const Locale('en'));

final _ritual = TogetherRitual.fromRow({
  'ritual_id': 'rit-1',
  'template': 'date_night',
  'title': 'Date night',
  'cadence': 'weekly',
  'weekday': 5,
  'local_time': '19:00',
  'duration_min': 120,
  'tz': 'UTC',
  'status': 'active',
  'created_by': 'ama',
  'proposed_to': null,
  'next_event_id': 'e9',
  'next_starts_at': '2026-11-06T19:00:00+00:00',
});

/// What the sheet asked the server to change (reads like its memories list
/// are left out).
List<(String, Map<String, dynamic>)> _writes(FakeTogetherGateway g) =>
    g.calls.where((c) => !c.$1.startsWith('list_')).toList();

Future<FakeTogetherGateway> _host(
  WidgetTester t,
  Future<void> Function(BuildContext) open, {
  List<Map<String, dynamic>> memories = const [],
  bool settle = true,
}) async {
  t.view.physicalSize = const Size(1170, 4200);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  final g = FakeTogetherGateway({
    'propose_ritual': (_) => 'rit-2',
    'update_ritual': (_) => null,
    'set_ritual_status': (_) => null,
    'skip_ritual_occurrence': (_) => null,
    'decide_ritual': (_) => null,
    'list_together_ritual_memories': (_) => memories,
  });
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        togetherRepositoryProvider.overrideWithValue(TogetherRepository(g)),
        togetherDeviceTimezoneProvider.overrideWith(
          (ref) async => 'Africa/Accra',
        ),
        quiz.partnerNameProvider.overrideWith((ref) async => 'Kofi'),
        togetherMeProvider.overrideWithValue('ama'),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        builder:
            (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
              home: Scaffold(
                body: Builder(
                  builder:
                      (c) => TextButton(
                        onPressed: () => open(c),
                        child: const Text('open'),
                      ),
                ),
              ),
            ),
      ),
    ),
  );
  await t.tap(find.text('open'));
  // The waiting sheet's hourglass never stops, so it can't settle.
  if (settle) {
    await t.pumpAndSettle();
  } else {
    await t.pump();
    await t.pump(const Duration(seconds: 1));
  }
  return g;
}

void main() {
  testWidgets(
    'Add a ritual opens the editor on Date night; Suggest sends its defaults',
    (t) async {
      final g = await _host(t, (c) => showRitualTemplatesSheet(c, 'r1'));
      // No sheet of kinds first (owner 2026-12-08).
      expect(find.text('New ritual'), findsOneWidget);
      expect(find.text('Date night'), findsWidgets);
      await t.tap(find.text('Send to Kofi'));
      await t.pumpAndSettle();
      final p = _writes(g).single.$2['p_ritual'] as Map;
      expect(
        [
          p['template'],
          p['title'],
          p['cadence'],
          p['weekday'],
          p['local_time'],
          p['duration_min'],
          p['tz'],
        ],
        ['date_night', 'Date night', 'weekly', 5, '19:00', 120, 'Africa/Accra'],
      );
      expect(find.text('Sent to Kofi.'), findsOneWidget);
    },
  );

  testWidgets('the kind is a dropdown; another kind fills in its defaults', (
    t,
  ) async {
    final g = await _host(t, (c) => showRitualTemplatesSheet(c, 'r1'));
    await t.tap(find.byKey(const ValueKey('ritual-kind')));
    await t.pumpAndSettle();
    // Every kind, in the glass menu.
    for (final k in ritualTemplates) {
      expect(find.text(k.titleOf(_l)), findsWidgets);
    }
    await t.tap(find.text('After-bedtime check-in').last);
    await t.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('ritual-kind')),
        matching: find.text('After-bedtime check-in'),
      ),
      findsOneWidget,
    );
    await t.tap(find.text('Send to Kofi'));
    await t.pumpAndSettle();
    final p = _writes(g).single.$2['p_ritual'] as Map;
    expect(
      [p['template'], p['title'], p['weekday'], p['local_time'], p['duration_min']],
      ['bedtime_check_in', 'After-bedtime check-in', 3, '21:00', 20],
    );
  });

  testWidgets('a name they typed stays when the kind changes', (t) async {
    final g = await _host(t, (c) => showRitualTemplatesSheet(c, 'r1'));
    await t.enterText(find.byType(TextFormField).first, 'Pizza Friday');
    await t.tap(find.byKey(const ValueKey('ritual-kind')));
    await t.pumpAndSettle();
    await t.tap(find.text('Something of our own').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Send to Kofi'));
    await t.pumpAndSettle();
    final p = _writes(g).single.$2['p_ritual'] as Map;
    expect([p['template'], p['title']], ['custom', 'Pizza Friday']);
  });

  testWidgets('skipping a week asks once, with no guilt', (t) async {
    final g = await _host(t, (c) => showRitualSheet(c, 'r1', _ritual));
    await t.tap(find.textContaining('Skip'));
    await t.pumpAndSettle();
    expect(_writes(g), isEmpty);
    await t.tap(find.widgetWithText(AppButton, 'Skip it'));
    await t.pumpAndSettle();
    expect(_writes(g).single.$2, {'p_event_id': 'e9'});
    expect(find.text('Skipped this week.'), findsOneWidget);
  });

  testWidgets('pausing and ending; ending asks first', (t) async {
    final g = await _host(t, (c) => showRitualSheet(c, 'r1', _ritual));
    await t.tap(find.text('Pause'));
    await t.pumpAndSettle();
    expect(_writes(g).last.$2, {'p_ritual_id': 'rit-1', 'p_status': 'paused'});
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.tap(find.text('End this ritual'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(AppButton, 'End it'));
    await t.pumpAndSettle();
    expect(_writes(g).last.$2, {'p_ritual_id': 'rit-1', 'p_status': 'ended'});
  });

  testWidgets("a partner's ritual suggestion can be accepted", (t) async {
    final need = TogetherNeed.fromRow({
      'need_kind': 'ritual_proposal',
      'item_id': 'rit-3',
      'title': 'Weekly call',
      'due_date': null,
      'created_by': 'kofi',
      'detail': {
        'template': 'weekly_call',
        'cadence': 'weekly',
        'weekday': 7,
        'local_time': '19:00',
        'duration_min': 60,
        'tz': 'Europe/London',
      },
    });
    final g = await _host(t, (c) => showRitualProposalSheet(c, need));
    expect(find.text('Kofi suggested a ritual'), findsOneWidget);
    expect(find.text('Sundays at 19:00 (London time)'), findsOneWidget);
    await t.tap(find.text("We're in"));
    await t.pumpAndSettle();
    expect(_writes(g).single.$2, {'p_ritual_id': 'rit-3', 'p_accept': true});
  });

  testWidgets('my unanswered suggestion can be withdrawn', (t) async {
    final mine = TogetherRitual.fromRow({
      'ritual_id': 'rit-4',
      'template': 'date_night',
      'title': 'Date night',
      'cadence': 'weekly',
      'weekday': 5,
      'local_time': '19:00',
      'duration_min': 120,
      'tz': 'Africa/Accra',
      'status': 'proposed',
      'created_by': 'ama',
      'proposed_to': 'kofi',
    });
    final g = await _host(
      t,
      (c) => showSentRitualSheet(c, mine),
      settle: false,
    );
    expect(find.text('Waiting for Kofi'), findsOneWidget);
    // The hourglass is still turning well after the icon's breaths stop
    // (owner 2026-12-08).
    await t.pump(const Duration(seconds: 20));
    final glass = find.byIcon(Icons.hourglass_empty_rounded);
    double angle() =>
        t
            .widget<Transform>(
              find.ancestor(of: glass, matching: find.byType(Transform)).first,
            )
            .transform
            .getRotation()
            .entry(1, 0);
    // Over one turn's time it tips over at some point.
    var most = 0.0;
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 200));
      most = math.max(most, angle().abs());
    }
    expect(most, greaterThan(0.5));
    // Its week at a glance (owner 2026-12-08).
    final card = find.byKey(const ValueKey('sent-ritual-card'));
    for (final v in ['Fri', '7:00', '2 hours', 'Every week']) {
      expect(
        find.descendant(of: card, matching: find.textContaining(v)),
        findsOneWidget,
      );
    }
    await t.tap(find.text('Withdraw'));
    await t.pumpAndSettle();
    expect(_writes(g).single.$2, {'p_ritual_id': 'rit-4', 'p_status': 'ended'});
    expect(find.text('Withdrawn.'), findsOneWidget);
  });

  testWidgets("a ritual's sheet lists its memories, with no count", (t) async {
    await _host(
      t,
      (c) => showRitualSheet(c, 'r1', _ritual),
      memories: [
        {
          'moment_id': 'm1',
          'occurred_at': '2026-10-30',
          'title': 'Date night',
          'note': 'Dancing after',
          'logged_by': 'kofi',
        },
      ],
    );
    expect(find.text('Memories'), findsOneWidget);
    expect(find.text('Dancing after'), findsOneWidget);
    expect(find.textContaining('memories ('), findsNothing);
  });

  testWidgets('with no memories yet, the sheet just says how to add one', (
    t,
  ) async {
    await _host(t, (c) => showRitualSheet(c, 'r1', _ritual));
    expect(
      find.text('After a week, add a line about it from Together.'),
      findsOneWidget,
    );
  });
}
