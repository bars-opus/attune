import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:ui' show Locale;
// Surprise us picks from every idea (owner 2026-12-08): the library and
// the couple's own, without repeating until all were shown.
import 'dart:math';

import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/date_idea_library.dart';
import 'package:attune/features/planning/domain/date_surprise.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';

final _l = lookupAppLocalizations(const Locale('en'));

PlanningItem _item(
  String id,
  String text, {
  bool matched = false,
  String? note,
}) => PlanningItem.fromJson({
  ...fakeItemJson(id: id, text: text),
  'notes': note,
  'liked_by_me': matched,
  'matched': matched,
});

void main() {
  test(
    'the pool: their own ideas, then every library idea not on their list',
    () {
      final pool = dateSurprisePool([
        _item('a', 'Bowling', matched: true),
        _item('b', 'Dinner at Nobu'),
      ], l: _l);
      expect(pool.take(2).map((p) => p.title), ['Bowling', 'Dinner at Nobu']);
      expect(
        pool.length,
        dateIdeaLibrary.length + 1,
        reason: 'Bowling once, as theirs',
      );
      expect(pool.first.matched, isTrue);
      expect(
        pool.first.library?.title(_l),
        'Bowling',
        reason: 'their Bowling is still the library idea',
      );
      expect(pool[1].library, isNull);
      expect(
        pool.skip(2).map((p) => p.library!.section).toSet(),
        DateIdeaSection.values.toSet(),
        reason: 'every kind of date',
      );
    },
  );

  test('their note says what it is; else the library does', () {
    final pool = dateSurprisePool([
      _item('a', 'Bowling', note: 'The lanes on Oxford St'),
    ], l: _l);
    expect(pool.first.about(_l), 'The lanes on Oxford St');
    expect(pool[1].about(_l), pool[1].library!.about(_l));
  });

  test('planned in the last 30 days: left out', () {
    final since = DateTime(2026, 11, 8);
    final pool = dateSurprisePool(
      [_item('a', 'Dinner at Nobu'), _item('b', 'Cinema club')],
      l: _l,
      lastPlanned: {'a': DateTime(2026, 11, 20), 'b': DateTime(2026, 10, 1)},
      since: since,
    );
    expect(pool.map((p) => p.title), isNot(contains('Dinner at Nobu')));
    expect(pool.map((p) => p.title), contains('Cinema club'));
  });

  test(
    'Another never repeats until every idea was shown, then not the last',
    () {
      final pool = dateSurprisePool(
        const [],
        l: _l,
        library: dateIdeaLibrary.take(3).toList(),
      );
      final shown = <String>{};
      final rng = Random(7);
      final seen = [
        for (var i = 0; i < 3; i++)
          dateSurpriseNext(pool, shown: shown, random: rng)!.key,
      ];
      expect(seen.toSet(), hasLength(3));
      final next =
          dateSurpriseNext(pool, shown: shown, last: seen.last, random: rng)!;
      expect(next.key, isNot(seen.last));
    },
  );

  test('an empty pool: nothing', () {
    expect(dateSurpriseNext(const [], shown: {}), isNull);
  });
}
