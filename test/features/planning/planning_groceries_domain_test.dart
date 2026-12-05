// Planning workspace Round 3, Task 4: the groceries domain (aisle key and
// word list, grouping, the Estimated total, Bought before).
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_groceries.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';

PlanningItem item(
  String text, {
  String? section,
  String? checkedAt,
  int? price,
  double? qty,
  String id = '',
}) => PlanningItem.fromJson({
  ...fakeItemJson(
    id: id.isEmpty ? text : id,
    text: text,
    section: section,
    checkedAt: checkedAt,
  ),
  'amount_minor': price,
  'quantity': qty,
});

void main() {
  test('planningAisleKey matches the SQL examples', () {
    expect(planningAisleKey('  Fresh   MILK '), 'fresh milk');
    expect(planningAisleKey('Milk'), planningAisleKey(' milk'));
    expect(planningAisleKey('x' * 300).length, 200);
  });

  test('the word list sorts the required examples', () {
    const want = {
      'Dairy': ['milk', 'cheese', 'yoghurt', 'butter', 'eggs'],
      'Produce': [
        'tomato',
        'onion',
        'plantain',
        'yam',
        'cassava',
        'okra',
        'kontomire',
        'pepper',
        'banana',
      ],
      'Bakery': ['bread', 'rolls'],
      'Meat & fish': ['chicken', 'beef', 'tilapia', 'fish', 'goat'],
      'Pantry': [
        'rice',
        'gari',
        'flour',
        'beans',
        'sugar',
        'salt',
        'oil',
        'shito',
      ],
      'Household': ['soap', 'detergent', 'bleach', 'sponge'],
      'Personal care': ['toothpaste', 'shampoo', 'deodorant'],
      'Baby': ['nappies', 'diapers', 'formula'],
      'Drinks': ['water', 'juice', 'soda', 'beer'],
    };
    for (final e in want.entries) {
      for (final w in e.value) {
        expect(planningClassifyAisle(w), e.key, reason: w);
      }
    }
  });

  test('plurals, phrases, capitals, the named thing last, unknown words', () {
    expect(planningClassifyAisle('Tomatoes'), 'Produce');
    expect(planningClassifyAisle('Ice cream'), 'Frozen');
    expect(planningClassifyAisle('Peanut butter'), 'Pantry');
    expect(planningClassifyAisle('Toilet paper'), 'Household');
    expect(planningClassifyAisle('Apple juice'), 'Drinks');
    expect(planningClassifyAisle('Goat cheese'), 'Dairy');
    expect(planningClassifyAisle('Birthday candles'), 'Household');
    expect(planningClassifyAisle('Zorblax'), kPlanningOtherAisle);
  });

  test('memory beats the word list', () {
    expect(
      planningClassifyAisle(' MILK ', memory: {'milk': 'Drinks'}),
      'Drinks',
    );
  });

  test('every aisle but Other has at least 10 words', () {
    final counts = <String, int>{};
    for (final w in [
      'tomato',
      'onion',
      'plantain',
      'yam',
      'cassava',
      'okra',
      'kontomire',
      'pepper',
      'banana',
      'apple',
      'bread',
      'roll',
      'baguette',
      'bagel',
      'croissant',
      'bun',
      'cake',
      'muffin',
      'pastry',
      'loaf',
      'milk',
      'cheese',
      'yoghurt',
      'butter',
      'egg',
      'cream',
      'margarine',
      'custard',
      'feta',
      'cheddar',
      'chicken',
      'beef',
      'tilapia',
      'fish',
      'goat',
      'lamb',
      'pork',
      'turkey',
      'sausage',
      'salmon',
      'frozen',
      'popsicle',
      'ice',
      'pizza',
      'nugget',
      'sorbet',
      'gelato',
      'peas',
      'chips',
      'fries',
      'rice',
      'gari',
      'flour',
      'bean',
      'sugar',
      'salt',
      'oil',
      'shito',
      'pasta',
      'oats',
      'biscuit',
      'cookie',
      'crisp',
      'chocolate',
      'sweet',
      'candy',
      'popcorn',
      'nut',
      'cracker',
      'chinchin',
      'water',
      'juice',
      'soda',
      'beer',
      'wine',
      'coke',
      'malt',
      'sobolo',
      'lemonade',
      'squash',
      'soap',
      'detergent',
      'bleach',
      'sponge',
      'tissue',
      'foil',
      'bulb',
      'battery',
      'candle',
      'broom',
      'toothpaste',
      'toothbrush',
      'shampoo',
      'conditioner',
      'deodorant',
      'lotion',
      'razor',
      'tampon',
      'perfume',
      'floss',
      'nappy',
      'diaper',
      'formula',
      'wipes',
      'cerelac',
      'pacifier',
      'dummy',
      'teether',
      'bottle',
      'baby',
      'kibble',
      'litter',
      'dog',
      'cat',
      'pet',
      'birdseed',
      'leash',
      'chew',
      'treats',
      'flea',
    ]) {
      final a = planningClassifyAisle(w);
      counts[a] = (counts[a] ?? 0) + 1;
    }
    for (final a in kPlanningAisles.where((a) => a != kPlanningOtherAisle)) {
      expect(counts[a] ?? 0, greaterThanOrEqualTo(10), reason: a);
    }
  });

  test(
    'groups: known aisles in walking order, then own sections, then Other',
    () {
      final groups = planningAisleGroups([
        item('Zorblax'),
        item('Milk'),
        item('Fish', section: 'Market'),
        item('Bananas'),
        item('Eggs'),
      ], const {});
      expect(groups.map((g) => g.aisle), [
        'Produce',
        'Dairy',
        'Market',
        'Other',
      ]);
      expect(groups[1].items.map((i) => i.text), ['Milk', 'Eggs']);
    },
  );

  test('planningItemEstimate rounds like SQL', () {
    expect(planningItemEstimate(item('Tomatoes', price: 399, qty: 0.5)), 200);
    expect(planningItemEstimate(item('Rice', price: 333, qty: 1.5)), 500);
    expect(planningItemEstimate(item('Bread', price: 250)), 250);
    expect(planningItemEstimate(item('Salt')), 0);
  });

  // Final review I3: exact products on .5 that doubles land just under.
  // (price, quantity, SQL round(price * quantity)) — every case where double
  // maths disagreed with attune_spec3a in a sweep of 11 prices × 0.01–9.99,
  // values from `round(p * q::numeric)` on attune_spec3a.
  const sqlCases = <(int, double, int)>[
    (45, 0.70, 32), (150, 0.41, 62), (1250, 1.13, 1413),
    (25, 0.58, 15), (25, 1.14, 29), (25, 2.26, 57), (25, 2.30, 58), (25, 4.02, 101), (25, 4.06, 102), (25, 4.10, 103), (25, 4.14, 104), (25, 5.02, 126), (25, 5.06, 127), (25, 5.10, 128), (25, 8.54, 214), (25, 8.62, 216), (25, 8.70, 218), (25, 8.78, 220), (25, 9.54, 239), (25, 9.62, 241), (25, 9.70, 243), (25, 9.78, 245), (45, 0.70, 32), (45, 2.30, 104), (45, 4.10, 185), (45, 5.10, 230), (45, 8.70, 392), (45, 9.70, 437), (150, 0.41, 62), (150, 0.57, 86), (150, 0.69, 104), (150, 1.13, 170), (150, 1.39, 209), (150, 1.63, 245), (150, 2.01, 302), (150, 2.03, 305), (150, 2.51, 377), (150, 2.53, 380), (150, 3.01, 452), (150, 3.03, 455), (150, 4.27, 641), (150, 4.31, 647), (150, 4.77, 716), (150, 4.81, 722), (150, 5.27, 791), (150, 5.31, 797), (150, 5.77, 866), (150, 5.81, 872), (150, 6.27, 941), (150, 6.31, 947), (150, 6.77, 1016), (150, 6.81, 1022), (150, 8.29, 1244), (150, 8.37, 1256), (150, 8.79, 1319), (150, 8.87, 1331), (150, 9.29, 1394), (150, 9.37, 1406), (150, 9.79, 1469), (150, 9.87, 1481), (250, 2.01, 503), (250, 2.03, 508), (250, 8.03, 2008), (250, 8.11, 2028), (250, 8.19, 2048), (450, 1.13, 509), (450, 2.01, 905), (450, 2.03, 914), (450, 2.05, 923), (450, 2.07, 932), (450, 2.09, 941), (450, 4.27, 1922), (450, 4.31, 1940), (450, 4.35, 1958), (450, 4.39, 1976), (450, 4.43, 1994), (450, 8.03, 3614), (450, 8.11, 3650), (450, 8.29, 3731), (450, 8.37, 3767), (450, 8.45, 3803), (450, 8.53, 3839), (450, 8.61, 3875), (450, 8.79, 3956), (450, 8.87, 3992), (450, 8.95, 4028), (450, 9.03, 4064), (1250, 0.57, 713), (1250, 0.69, 863), (1250, 1.13, 1413), (1250, 1.39, 1738), (1250, 1.63, 2038), (1250, 2.01, 2513), (1250, 2.03, 2538), (1250, 2.51, 3138), (1250, 2.53, 3163), (1250, 3.01, 3763), (1250, 3.03, 3788), (1250, 4.27, 5338), (1250, 4.31, 5388), (1250, 4.77, 5963), (1250, 4.81, 6013), (1250, 5.27, 6588), (1250, 5.31, 6638), (1250, 5.77, 7213), (1250, 5.81, 7263), (1250, 6.27, 7838), (1250, 6.31, 7888), (1250, 8.29, 10363), (1250, 8.37, 10463), (1250, 8.79, 10988), (1250, 8.87, 11088), (1250, 9.29, 11613), (1250, 9.37, 11713), (1250, 9.79, 12238), (1250, 9.87, 12338),
  ];
  test('planningItemEstimate matches SQL where doubles round down', () {
    for (final (price, qty, want) in sqlCases) {
      expect(planningItemEstimate(item('X', price: price, qty: qty)), want, reason: '$price × $qty');
    }
  });

  test('the estimate ignores ticked items', () {
    expect(
      planningEstimatedTotal([
        item('Bread', price: 250),
        item('Eggs', price: 100, qty: 3),
        item('Milk', price: 999, checkedAt: '2026-12-05T10:00:00Z'),
      ]),
      550,
    );
  });

  test(
    'Bought before: newest first, one per item, never one already on the list',
    () {
      final list = planningBoughtBefore([
        item('Milk', id: 'm1', checkedAt: '2026-12-01T10:00:00Z'),
        item('milk ', id: 'm2', checkedAt: '2026-12-03T10:00:00Z'),
        item('Bread', id: 'b1', checkedAt: '2026-12-02T10:00:00Z'),
        item('Eggs', id: 'e1', checkedAt: '2026-12-04T10:00:00Z'),
        item('Eggs', id: 'e2'),
      ]);
      expect(list.map((i) => i.id), ['m2', 'b1']);
    },
  );
}
