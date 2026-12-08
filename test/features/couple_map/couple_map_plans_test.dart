// Memories Round 2 (owner 2026-12-07): each date night with a Where, and
// each trip with a Destination, shows on the couple map as a pin (the Date
// nights heart, the Trips plane); a tap opens the plan.
import 'dart:convert';

import 'package:attune/features/couple_map/domain/couple_map_scene.dart';
import 'package:attune/features/couple_map/domain/map_geometry.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/data/planning_repository.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../planning/support/fake_planning_gateway.dart';
import 'support/tab_harness.dart';

const _sushi = PlanScenePin(
  entryId: 'e1',
  at: MapPoint(5.6, -0.18),
  kind: 'date_nights',
);
const _park = PlanScenePin(
  entryId: 'e2',
  at: MapPoint(5.5, -0.2),
  kind: 'date_nights',
);
const _bali = PlanScenePin(
  entryId: 'e3',
  at: MapPoint(-8.5, 115.2),
  kind: 'trips',
);

void main() {
  test('plan pins are points carrying their plan and kind', () {
    final fc = jsonDecode(plansGeoJson([_sushi, _bali])) as Map;
    final f = (fc['features'] as List).cast<Map>();
    expect(f, hasLength(2));
    expect(f.first['properties'], {'entry': 'e1', 'kind': 'date_nights'});
    expect(f.last['properties'], {'entry': 'e3', 'kind': 'trips'});
    expect((f.first['geometry'] as Map)['coordinates'], [-0.18, 5.6]);
  });

  test('a date night is a violet heart, a trip a teal plane', () {
    expect(planningPlanMark('date_nights'), (icon: 'heart', color: 'violet'));
    expect(planningPlanMark('trips'), (icon: 'plane', color: 'teal'));
    expect(planningPlanMark('goals'), isNull);
    expect(planningPlanMark(null), isNull);
  });

  test('the repository reads placed date nights and trips', () async {
    final g = FakePlanningGateway({
      'list_planning_map_places':
          (_) => [
            {
              'entry_id': 'e1',
              'title': 'Sushi',
              'date_start': '2026-12-20',
              'lat': 5.6,
              'lng': -0.18,
              'place_name': 'Sushi Bar',
              'category_key': 'date_nights',
            },
            {
              'entry_id': 'e3',
              'title': 'Bali',
              'date_start': null,
              'lat': -8.5,
              'lng': 115.2,
              'place_name': 'Ubud',
              'category_key': 'trips',
            },
          ],
    });
    final rows = await PlanningRepository(g).listMapPlaces('r1');
    expect(g.callsTo('list_planning_map_places').single, {
      'p_relationship_id': 'r1',
    });
    expect(rows, hasLength(2));
    expect(rows.first, isA<PlanningMapPlace>());
    expect(rows.first.entryId, 'e1');
    expect(rows.first.lat, 5.6);
    expect(rows.first.dateStart, DateTime(2026, 12, 20));
    expect(rows.first.categoryKey, 'date_nights');
    expect(rows.last.categoryKey, 'trips');
    expect(rows.last.dateStart, isNull);
  });

  testWidgets('the map draws hearts for date nights and planes for trips', (
    t,
  ) async {
    final h = TabHarness([selfRow])..plans = [_sushi, _park, _bali];
    await h.pump(t);
    final drawn = h.view.controller.plans.last;
    expect(drawn.$1.map((p) => p.entryId), ['e1', 'e2', 'e3']);
    expect(drawn.$2.keys, unorderedEquals(['date_nights', 'trips']));
    expect(
      h.pins.iconRendered.map((s) => s.icon),
      containsAll([Icons.favorite_rounded, Icons.flight_rounded]),
    );
  });

  testWidgets('no placed plans: no plan pins', (t) async {
    final h = TabHarness([selfRow]);
    await h.pump(t);
    expect(h.view.controller.plans.every((d) => d.$1.isEmpty), isTrue);
  });

  testWidgets('a tapped pin opens its plan', (t) async {
    final h = TabHarness([selfRow])..plans = [_bali];
    await h.pump(t);
    h.view.tapPlan('e3');
    await t.pumpAndSettle();
    expect(h.openedPlans, [('r1', 'e3')]);
  });
}
