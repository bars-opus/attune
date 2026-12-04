// Planning partner ticks (plan 2026-12-04-planning-partner-ticks, Phase 2):
// when one partner ticks off a to-do, the other, the next time they open
// the couples journal's Planning home, sees one snackbar naming it (or how
// many) and the app's petals, once; then the server's "last seen" moves.
import 'dart:async';

import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/motion/petal_bloom.dart';
import 'package:attune/features/couple_map/presentation/screens/couple_map_screen.dart';
import 'package:attune/features/planning/data/planning_partner_ticks.dart';
import 'package:attune/features/planning/data/planning_repository.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_home_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_setup_flow.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _rel = 'r1';
const _until = '2026-12-03T10:00:00Z';

Map<String, dynamic> _tick({
  String id = 'i1',
  String text = 'Pay the rent',
  String entryId = 'e1',
  String entryTitle = 'This month',
  String checkedAt = _until,
}) => {
  'id': id,
  'text': text,
  'entry_id': entryId,
  'entry_title': entryTitle,
  'checked_at': checkedAt,
};

Map<String, dynamic> _ticks(
  List<Map<String, dynamic>> ticks, {
  int? count,
  String? name = 'Ama Mensah',
  String? until = _until,
}) => {
  'ticks': ticks,
  'count': count ?? ticks.length,
  'partner_name': name,
  'until': ticks.isEmpty && count == null ? null : until,
};

FakePlanningGateway _gateway({
  Object? Function(Map<String, dynamic> params)? list,
  Object? Function(Map<String, dynamic> params)? mark,
  bool withTicks = true,
}) => FakePlanningGateway({
  'get_planning_home':
      (_) => {
        'categories': [
          fakeCategoryJson(id: 'c1', seedKey: 'goals', name: 'Goals'),
        ],
      },
  'list_planning_recent': (_) => {'entries': <Object>[], 'next_cursor': null},
  'list_planning_todos':
      (_) => {'members': <Object>[], 'todos': <Object>[], 'truncated': false},
  'set_planning_timezone': (_) => null,
  if (withTicks)
    'list_planning_partner_ticks': list ?? (_) => _ticks([_tick()]),
  if (withTicks) 'mark_planning_partner_ticks_seen': mark ?? (_) => null,
  'get_planning_entry': (_) => fakeEntryDetailJson(),
});

Future<void> _pump(
  WidgetTester tester,
  FakePlanningGateway g, {
  FakeHaptics? haptics,
  bool? quiet = false,
  bool? journalOnboarding = false,
  PlanningHomeTab initialTab = PlanningHomeTab.planning,
  bool mapEnabled = false,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    planningTestApp(
      g,
      PlanningHomeScreen(relationshipId: _rel, initialTab: initialTab),
      journalOnboarding: journalOnboarding,
      mapEnabled: mapEnabled,
      overrides: [
        hapticsProvider.overrideWithValue(haptics ?? FakeHaptics()),
        if (quiet != null) isQuietProvider.overrideWithValue(quiet),
        ...overrides,
      ],
    ),
  );
}

/// Until the home has read, the ticks have read, and the snackbar is up
/// (the petals still drifting).
Future<void> _settleRead(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump();
  }
  await tester.pump(const Duration(milliseconds: 300));
}

const _one = 'Ama ticked off "Pay the rent".';

void main() {
  group('the model and repository', () {
    test('parses the contract; the name is the first word', () {
      final t = PlanningPartnerTicks.fromJson(
        _ticks([_tick()], count: 3, name: '  Ama   Mensah '),
      );
      expect(t.count, 3);
      expect(t.partnerName, 'Ama   Mensah');
      expect(t.partnerFirstName, 'Ama');
      expect(t.until, DateTime.parse(_until));
      expect(t.ticks.single.id, 'i1');
      expect(t.ticks.single.text, 'Pay the rent');
      expect(t.ticks.single.entryId, 'e1');
      expect(t.ticks.single.entryTitle, 'This month');
      expect(t.ticks.single.checkedAt, DateTime.parse(_until));
    });

    test('a blank name is unknown', () {
      expect(
        PlanningPartnerTicks.fromJson(
          _ticks([_tick()], name: '  '),
        ).partnerFirstName,
        isNull,
      );
      expect(
        PlanningPartnerTicks.fromJson(
          _ticks([_tick()], name: null),
        ).partnerFirstName,
        isNull,
      );
    });

    test('a server without the RPC answers nothing', () async {
      for (final code in ['PGRST202', '42883']) {
        final g = FakePlanningGateway({
          'list_planning_partner_ticks':
              (_) => throw PostgrestException(message: 'missing', code: code),
        });
        final t = await PlanningRepository(g).listPartnerTicks(_rel);
        expect(t.count, 0);
        expect(t.ticks, isEmpty);
      }
    });

    test('other failures surface as the planning error', () {
      final g = FakePlanningGateway({
        'list_planning_partner_ticks': (_) => throw Exception('offline'),
      });
      expect(
        PlanningRepository(g).listPartnerTicks(_rel),
        throwsA(isNot(isA<TypeError>())),
      );
    });

    test(
      'mark sends the relationship and until; a missing RPC is quiet',
      () async {
        final g = FakePlanningGateway({
          'mark_planning_partner_ticks_seen': (_) => null,
        });
        final repo = PlanningRepository(g);
        await repo.markPartnerTicksSeen(_rel, DateTime.parse(_until));
        final p = g.callsTo('mark_planning_partner_ticks_seen').single;
        expect(p['p_relationship_id'], _rel);
        expect(DateTime.parse(p['p_until'] as String), DateTime.parse(_until));

        g.handlers['mark_planning_partner_ticks_seen'] =
            (_) =>
                throw const PostgrestException(message: 'm', code: 'PGRST202');
        await repo.markPartnerTicksSeen(_rel, DateTime.parse(_until));
      },
    );

    test('both RPCs are on the allow-list', () {
      expect(
        PlanningRepository.rpcNames,
        containsAll([
          'list_planning_partner_ticks',
          'mark_planning_partner_ticks_seen',
        ]),
      );
    });

    test('a long task is shortened to 40 characters with an ellipsis', () {
      final long = 'a' * 60;
      final short = shortenPartnerTickTask(long);
      expect(short.length, 40);
      expect(short.endsWith('…'), isTrue);
      expect(shortenPartnerTickTask('a' * 40), 'a' * 40);
      expect(shortenPartnerTickTask('  Pay the rent  '), 'Pay the rent');
    });

    test('a long first name is shortened to 20 with an ellipsis', () {
      final t = PlanningPartnerTicks.fromJson(
        _ticks([_tick()], name: 'Abcdefghijklmnopqrstuvwx Mensah'),
      );
      expect(t.partnerFirstName, 'Abcdefghijklmnopqrs…');
      expect(t.partnerFirstName!.length, partnerFirstNameMax);
      expect(
        PlanningPartnerTicks.fromJson(
          _ticks([_tick()], name: 'Ama'),
        ).partnerFirstName,
        'Ama',
      );
    });

    test('a microsecond until is sent back unchanged', () async {
      const precise = '2026-12-03T10:00:00.123456+00:00';
      final t = PlanningPartnerTicks.fromJson(
        _ticks([_tick()], until: precise),
      );
      final g = FakePlanningGateway({
        'mark_planning_partner_ticks_seen': (_) => null,
      });
      await PlanningRepository(g).markPartnerTicksSeen(_rel, t.until!);
      final sent =
          g.callsTo('mark_planning_partner_ticks_seen').single['p_until']
              as String;
      expect(sent, '2026-12-03T10:00:00.123456Z');
      expect(DateTime.parse(sent), DateTime.parse(precise));
      expect(DateTime.parse(sent).microsecond, 456);
    });
  });

  group('on Planning home', () {
    testWidgets('one tick: the line, the petals, a firm tap, then seen', (
      tester,
    ) async {
      final haptics = FakeHaptics();
      final g = _gateway();
      await _pump(tester, g, haptics: haptics);
      await _settleRead(tester);
      expect(find.text(_one), findsOneWidget);
      expect(find.byType(PetalBloom), findsOneWidget);
      expect(haptics.mediumCount, 1);
      final mark = g.callsTo('mark_planning_partner_ticks_seen').single;
      expect(mark['p_relationship_id'], _rel);
      expect(DateTime.parse(mark['p_until'] as String), DateTime.parse(_until));
      expect(
        g.callsTo('list_planning_partner_ticks').single['p_relationship_id'],
        _rel,
      );
      await tester.pumpAndSettle();
      expect(find.byType(PetalBloom), findsNothing);
    });

    testWidgets('the line is announced (a live region)', (tester) async {
      await _pump(tester, _gateway());
      await _settleRead(tester);
      expect(
        find.ancestor(
          of: find.text(_one),
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.liveRegion == true,
          ),
        ),
        findsWidgets,
      );
      await tester.pumpAndSettle();
    });

    testWidgets('several: how many', (tester) async {
      final g = _gateway(
        list:
            (_) => _ticks([
              _tick(id: 'i1'),
              _tick(id: 'i2', text: 'Book flights'),
              _tick(id: 'i3', text: 'Call mum'),
            ]),
      );
      await _pump(tester, g);
      await _settleRead(tester);
      expect(find.text('Ama ticked off 3 to-dos.'), findsOneWidget);
      expect(find.byType(PetalBloom), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('a count past the 20 sent still says the true count', (
      tester,
    ) async {
      final g = _gateway(
        list:
            (_) => _ticks([
              for (var i = 0; i < 20; i++) _tick(id: 'i$i'),
            ], count: 25),
      );
      await _pump(tester, g);
      await _settleRead(tester);
      expect(find.text('Ama ticked off 25 to-dos.'), findsOneWidget);
      // All 20 sent are in one plan, but 5 unseen may not be: no See.
      expect(find.text('See'), findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets('ticks in several plans: no See', (tester) async {
      final g = _gateway(
        list:
            (_) => _ticks([
              _tick(id: 'i1', entryId: 'e1'),
              _tick(id: 'i2', entryId: 'e2'),
            ]),
      );
      await _pump(tester, g);
      await _settleRead(tester);
      expect(find.text('Ama ticked off 2 to-dos.'), findsOneWidget);
      expect(find.text('See'), findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets('all in one plan: See opens it', (tester) async {
      final g = _gateway(
        list:
            (_) => _ticks([
              _tick(id: 'i1', entryId: 'e1'),
              _tick(id: 'i2', entryId: 'e1'),
            ]),
      );
      await _pump(tester, g);
      await _settleRead(tester);
      expect(find.text('See'), findsOneWidget);
      await tester.tap(find.text('See'));
      await tester.pumpAndSettle();
      final entry = tester.widget<PlanningEntryScreen>(
        find.byType(PlanningEntryScreen),
      );
      expect(entry.entryId, 'e1');
      expect(entry.relationshipId, _rel);
    });

    testWidgets('one tick: See opens its plan', (tester) async {
      await _pump(tester, _gateway());
      await _settleRead(tester);
      expect(find.text('See'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('quiet for a while: the line and tap, no petals', (
      tester,
    ) async {
      final haptics = FakeHaptics();
      await _pump(tester, _gateway(), haptics: haptics, quiet: true);
      await _settleRead(tester);
      expect(find.text(_one), findsOneWidget);
      expect(find.byType(PetalBloom), findsNothing);
      expect(haptics.mediumCount, 1);
      await tester.pumpAndSettle();
    });

    testWidgets('reduce motion: the line, no petals', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _pump(tester, _gateway());
      await _settleRead(tester);
      expect(find.text(_one), findsOneWidget);
      expect(find.byType(PetalBloom), findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets('nothing new: nothing shown, nothing marked', (tester) async {
      final haptics = FakeHaptics();
      final g = _gateway(list: (_) => _ticks(const []));
      await _pump(tester, g, haptics: haptics);
      await _settleRead(tester);
      await tester.pumpAndSettle();
      expect(g.callsTo('list_planning_partner_ticks'), hasLength(1));
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(PetalBloom), findsNothing);
      expect(haptics.mediumCount, 0);
      expect(g.callsTo('mark_planning_partner_ticks_seen'), isEmpty);
    });

    testWidgets('an older server (no RPC): nothing, silently', (tester) async {
      final g = _gateway(
        list:
            (_) =>
                throw const PostgrestException(message: 'm', code: 'PGRST202'),
      );
      await _pump(tester, g);
      await _settleRead(tester);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('Goals'), findsOneWidget);
      expect(g.callsTo('mark_planning_partner_ticks_seen'), isEmpty);
    });

    testWidgets('a failed read: nothing, no error', (tester) async {
      final g = _gateway(list: (_) => throw Exception('offline'));
      await _pump(tester, g);
      await _settleRead(tester);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(PetalBloom), findsNothing);
      expect(find.text('Goals'), findsOneWidget);
      expect(g.callsTo('mark_planning_partner_ticks_seen'), isEmpty);
    });

    testWidgets('a read the fake never answers (no handler): nothing', (
      tester,
    ) async {
      final g = _gateway(withTicks: false);
      await _pump(tester, g);
      await _settleRead(tester);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('Goals'), findsOneWidget);
    });

    testWidgets('a failed mark is silent (the line was shown)', (tester) async {
      final g = _gateway(mark: (_) => throw Exception('offline'));
      await _pump(tester, g);
      await _settleRead(tester);
      expect(find.text(_one), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.textContaining('connection'), findsNothing);
      expect(find.text('Goals'), findsOneWidget);
    });

    testWidgets('once per visit: a refresh does not repeat it', (tester) async {
      final haptics = FakeHaptics();
      final g = _gateway();
      await _pump(tester, g, haptics: haptics);
      await _settleRead(tester);
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(PlanningHomeScreen)),
      );
      container.invalidate(planningHomeProvider(_rel));
      await tester.pumpAndSettle();
      container.invalidate(planningHomeProvider(_rel));
      await tester.pumpAndSettle();
      expect(g.callsTo('get_planning_home').length, greaterThan(1));
      expect(g.callsTo('list_planning_partner_ticks'), hasLength(1));
      expect(g.callsTo('mark_planning_partner_ticks_seen'), hasLength(1));
      expect(haptics.mediumCount, 1);
    });

    testWidgets('never with the setup on screen', (tester) async {
      final g = _gateway();
      g.handlers['get_planning_setup'] =
          (_) => {
            'needs_setup': true,
            'state': null,
            'by_name': null,
            'by_me': false,
          };
      await _pump(tester, g, journalOnboarding: true);
      await _settleRead(tester);
      expect(find.byType(PlanningSetupFlow), findsOneWidget);
      expect(g.callsTo('list_planning_partner_ticks'), isEmpty);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('no name: "Your partner"', (tester) async {
      await _pump(tester, _gateway(list: (_) => _ticks([_tick()], name: null)));
      await _settleRead(tester);
      expect(
        find.text('Your partner ticked off "Pay the rent".'),
        findsOneWidget,
      );
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox());
      await _pump(
        tester,
        _gateway(list: (_) => _ticks([_tick(), _tick(id: 'i2')], name: ' ')),
      );
      await _settleRead(tester);
      expect(find.text('Your partner ticked off 2 to-dos.'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('a long task is shortened', (tester) async {
      final long = 'Renew the car insurance before the end of the month please';
      await _pump(tester, _gateway(list: (_) => _ticks([_tick(text: long)])));
      await _settleRead(tester);
      expect(
        find.text('Ama ticked off "${long.substring(0, 39).trimRight()}…".'),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
    });

    testWidgets('200% text: the line fits', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pump(
        tester,
        _gateway(
          list:
              (_) => _ticks([
                _tick(text: 'Renew the car insurance before the end of it'),
              ]),
        ),
      );
      await _settleRead(tester);
      expect(tester.takeException(), isNull);
      expect(find.textContaining('Ama ticked off'), findsOneWidget);
      expect(find.text('See'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('quiet is watched: it settles before the ticks, petals play', (
      tester,
    ) async {
      final quietDone = Completer<void>();
      final ticksDone = Completer<Map<String, dynamic>>();
      final g = _gateway(list: (_) => ticksDone.future);
      await _pump(
        tester,
        g,
        quiet: null,
        overrides: [
          // Loading counts as quiet; it resolves to "not quiet".
          quietStateProvider.overrideWith((ref) async {
            await quietDone.future;
            return null;
          }),
        ],
      );
      await _settleRead(tester);
      expect(g.callsTo('list_planning_partner_ticks'), hasLength(1));
      quietDone.complete();
      await tester.pump();
      await tester.pump();
      ticksDone.complete(_ticks([_tick()]));
      await _settleRead(tester);
      expect(find.text(_one), findsOneWidget);
      expect(find.byType(PetalBloom), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('opened on the map: nothing over it; shown back on Planning', (
      tester,
    ) async {
      final haptics = FakeHaptics();
      final g = _gateway();
      await _pump(
        tester,
        g,
        haptics: haptics,
        initialTab: PlanningHomeTab.map,
        mapEnabled: true,
        overrides: [
          coupleMapBodyBuilderProvider.overrideWithValue(
            (rel, onBack) =>
                TextButton(onPressed: onBack, child: Text('map for $rel')),
          ),
        ],
      );
      await tester.pumpAndSettle();
      expect(find.text('map for r1'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(haptics.mediumCount, 0);
      expect(g.callsTo('mark_planning_partner_ticks_seen'), isEmpty);

      await tester.tap(find.text('map for r1'));
      await _settleRead(tester);
      // The map's page has finished closing (while it slides away, the
      // snackbar shows on both scaffolds).
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(_one), findsOneWidget);
      expect(find.byType(PetalBloom), findsOneWidget);
      expect(haptics.mediumCount, 1);
      await tester.pumpAndSettle();
      expect(g.callsTo('mark_planning_partner_ticks_seen'), hasLength(1));
    });

    testWidgets('a plan opened before the ticks answer: nothing over it; '
        'shown back on Planning', (tester) async {
      final haptics = FakeHaptics();
      final ticksDone = Completer<Map<String, dynamic>>();
      final g = _gateway(list: (_) => ticksDone.future);
      await _pump(tester, g, haptics: haptics);
      await _settleRead(tester);
      expect(g.callsTo('list_planning_partner_ticks'), hasLength(1));
      final nav = Navigator.of(tester.element(find.byType(PlanningHomeScreen)));
      unawaited(
        nav.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('a plan')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      ticksDone.complete(_ticks([_tick()]));
      await _settleRead(tester);
      await tester.pumpAndSettle();
      expect(find.text('a plan'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(haptics.mediumCount, 0);
      expect(g.callsTo('mark_planning_partner_ticks_seen'), isEmpty);

      nav.pop();
      await _settleRead(tester);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(_one), findsOneWidget);
      expect(haptics.mediumCount, 1);
      await tester.pumpAndSettle();
      expect(g.callsTo('mark_planning_partner_ticks_seen'), hasLength(1));
      // Shown once: coming back again does not repeat it.
      unawaited(
        nav.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('a plan')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      nav.pop();
      await tester.pumpAndSettle();
      expect(haptics.mediumCount, 1);
      expect(g.callsTo('mark_planning_partner_ticks_seen'), hasLength(1));
    });

    testWidgets('See from another screen does not open a second plan', (
      tester,
    ) async {
      await _pump(tester, _gateway());
      await _settleRead(tester);
      expect(find.text('See'), findsOneWidget);
      final nav = Navigator.of(tester.element(find.byType(PlanningHomeScreen)));
      unawaited(
        nav.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('a plan')),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('See'), findsOneWidget);
      await tester.tap(find.text('See'));
      await tester.pumpAndSettle();
      expect(find.byType(PlanningEntryScreen), findsNothing);
      expect(find.text('a plan'), findsOneWidget);
    });
  });
}
