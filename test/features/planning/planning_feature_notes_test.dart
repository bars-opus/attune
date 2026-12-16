// "How this plan works" notes (owner 2026-12-06): one note per feature the
// plan has, at most four, the least discoverable first, in block order.
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_feature_notes.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';

final _en = AppLocalizationsEn();

var _n = 0;
PlanningBlock _b(String type, [Map<String, dynamic>? payload]) =>
    PlanningBlock.fromJson(
      fakeBlockJson(id: 'b${_n++}', type: type, payload: payload),
    );

List<PlanningFeature> _features(List<PlanningBlock> blocks) => [
  for (final n in planningFeatureNotes(_en, blocks)) n.feature,
];

void main() {
  test('groceries: shopping list then budget', () {
    final notes = planningFeatureNotes(_en, [
      _b('checklist', {'mode': 'groceries'}),
      _b('budget'),
    ]);
    expect(
      [for (final n in notes) n.feature],
      [PlanningFeature.shoppingList, PlanningFeature.budget],
    );
    expect(notes.first.body, contains("I'm at the shop"));
  });

  test('one note per feature', () {
    expect(
      _features([
        _b('checklist'),
        _b('checklist'),
        _b('progress', {'mode': 'checklist'}),
      ]),
      [PlanningFeature.checklist, PlanningFeature.steps],
    );
  });

  test('a habit goal reads as a habit', () {
    expect(
      _features([
        _b('progress', {'mode': 'habit'}),
      ]),
      [PlanningFeature.habit],
    );
  });

  test('at most four, highest priority, in block order', () {
    expect(
      _features([
        _b('text'),
        _b('date'),
        _b('countdown'),
        _b('date_poll'),
        _b('expenses'),
        _b('dual_clock'),
        _b('checklist'),
      ]),
      [
        PlanningFeature.countdown,
        PlanningFeature.datePoll,
        PlanningFeature.expenses,
        PlanningFeature.dualClock,
      ],
    );
  });

  test('unsupported adds nothing', () {
    expect(_features([_b('something_new')]), isEmpty);
    expect(_features([]), isEmpty);
  });

  test('text only (Notes, Everyday): one note', () {
    expect(_features([_b('text')]), [PlanningFeature.text]);
  });

  test('copy rules: short title, at most two sentences, no "both of you"', () {
    for (final f in PlanningFeature.values) {
      final n = planningFeatureNote(_en, f);
      expect(n.feature, f);
      expect(n.title.trim(), isNotEmpty, reason: '$f');
      expect(
        n.title.split(' ').length,
        lessThanOrEqualTo(5),
        reason: '$f title: ${n.title}',
      );
      final sentences = RegExp(r'[.!?](\s|$)').allMatches(n.body.trim()).length;
      expect(sentences, inInclusiveRange(1, 2), reason: '$f body: ${n.body}');
      expect(
        '${n.title} ${n.body}'.toLowerCase(),
        isNot(contains('both of you')),
        reason: '$f',
      );
    }
  });

  test(
    'a feature switched off: the shopping list reads as a list, others go',
    () {
      final notes = planningFeatureNotes(
        _en,
        [
          _b('checklist', {'mode': 'groceries'}),
          _b('wishlist'),
          _b('pick_list'),
          _b('progress', {'mode': 'habit'}),
        ],
        unavailable: {
          PlanningFeature.shoppingList,
          PlanningFeature.wishlist,
          PlanningFeature.pickList,
          PlanningFeature.habit,
        },
      );
      expect([for (final n in notes) n.feature], [PlanningFeature.checklist]);
    },
  );

  test('a steps goal has no Add: its own note (final review I1)', () {
    expect(
      _features([
        _b('progress', {'mode': 'checklist'}),
        _b('progress', {'mode': 'numeric', 'unit': 'money'}),
      ]),
      [PlanningFeature.steps, PlanningFeature.goal],
    );
    expect(
      planningFeatureNote(_en, PlanningFeature.steps).body,
      isNot(contains('Add')),
    );
  });

  test('the pick list note fits hearts and likes (final review I2)', () {
    final body = planningFeatureNote(_en, PlanningFeature.pickList).body;
    expect(body, contains('like'));
    expect(body, isNot(contains('You both love this')));
  });

  // Owner 2026-12-08: the Wishlist note says a wisher can mark their own
  // wish got, and what Ideas are for.
  test('the Wishlist note covers I got it and Ideas', () {
    final body = planningFeatureNote(_en, PlanningFeature.wishlist).body;
    expect(body, contains('I got it'));
    expect(body, contains("I'll get this"));
    expect(body, contains("gifts you're thinking of getting them"));
  });
}
