import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart' show PlanningCategoryTitle;
import 'package:attune/core/widgets/bottom_sheet_header.dart';
// The date idea library (owner 2026-12-07): a pool of ideas under the
// couple's own, by section, filtered and searched; each explained with
// things to do. Liking or planning one adds it to their ideas by name.
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/features/planning/domain/date_idea_library.dart';
import 'package:attune/features/planning/domain/planning_idea_icon.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/pick_list_block_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

final _l = lookupAppLocalizations(const Locale('en'));

Map<String, dynamic> _idea(String id, String label, {bool liked = false}) => {
  ...fakeItemJson(id: id, text: label),
  'notes': null,
  'url': null,
  'link_preview': null,
  'liked_by_me': liked,
  'matched': false,
  'matched_at': null,
};

FakePlanningGateway _bank(List<Map<String, dynamic>> items) =>
    FakePlanningGateway({
      'get_planning_entry':
          (_) => fakeEntryDetailJson(
            title: 'Date ideas',
            seedKey: 'date_nights',
            categoryName: 'Date nights',
            purpose: 'date_ideas',
            blocks: [
              fakeBlockJson(
                id: 'pk',
                type: 'pick_list',
                payload: {'title': 'Date ideas', 'kind': 'ideas'},
                items: items,
              ),
            ],
          ),
      'list_planning_idea_last_dates': (_) => <String, dynamic>{},
      'save_planning_rich_item':
          (p) => _idea(
            p['p_id'] as String? ?? 'new',
            (p['p_fields'] as Map)['label'] as String,
          ),
      'set_planning_item_like':
          (p) => {
            'liked_by_me': p['p_on'],
            'matched': false,
            'matched_at': null,
          },
    });

Future<void> _open(WidgetTester t, FakePlanningGateway g) async {
  await t.pumpWidget(
    planningTestApp(
      g,
      const PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1'),
    ),
  );
  await t.pumpAndSettle();
}

Future<void> _search(WidgetTester t, String q) async {
  await t.tap(find.byKey(const ValueKey('date-idea-search-open')));
  await t.pumpAndSettle();
  await t.enterText(
    find.descendant(
      of: find.byKey(const ValueKey('date-idea-search')),
      matching: find.byType(TextField),
    ),
    q,
  );
  await t.pumpAndSettle();
}

Future<void> _tapShown(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

DateIdea _named(String title) => dateIdeaNamed(title)!;

/// The first outdoors idea A to Z: shown before "Show all".
final _firstOutdoors =
    ([
      for (final i in dateIdeasMatching(_l, section: DateIdeaSection.outdoors))
        i.title(_l),
    ]..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()))).first;

void main() {
  group('the library', () {
    const owner = [
      'Beach day',
      'Hiking',
      'Zoo',
      'Bowling',
      'Ice skating',
      'Video games',
      'Puzzle games',
      'Night drive',
      'Explore a new town',
      'Spa day',
      'Art class',
      'Write poems',
      'Fishing',
    ];
    // The bank's first ideas, so a couple's own become library ones.
    const seeds = [
      'Picnic in the park',
      'Cook something new together',
      'Sunset walk',
      'Movie night at home',
      'Try a new restaurant',
      'Dance class',
      'Stargazing',
      'Game night',
    ];

    test('holds the owner\'s ideas and the bank\'s first ones', () {
      for (final t in [...owner, ...seeds]) {
        expect(dateIdeaNamed(t), isNotNull, reason: t);
      }
    });

    test('a big pool: every section filled, keys and names unique', () {
      expect(dateIdeaLibrary.length, greaterThanOrEqualTo(100));
      for (final s in DateIdeaSection.values) {
        expect(
          dateIdeaLibrary.where((i) => i.section == s).length,
          greaterThanOrEqualTo(8),
          reason: s.name,
        );
      }
      expect(
        dateIdeaLibrary.map((i) => i.key).toSet().length,
        dateIdeaLibrary.length,
      );
      expect(
        dateIdeaLibrary.map((i) => dateIdeaNameKey(i.title(_l))).toSet().length,
        dateIdeaLibrary.length,
      );
    });

    test('every idea explains itself with things to do', () {
      for (final i in dateIdeaLibrary) {
        expect(i.about(_l).trim(), isNotEmpty, reason: i.title(_l));
        expect(i.activities(_l).length, inInclusiveRange(3, 5), reason: i.title(_l));
      }
    });

    test('names match whatever the case or spacing', () {
      expect(dateIdeaNamed('  beach   DAY '), _named('Beach day'));
      expect(dateIdeaNamed('Sushi with friends'), isNull);
    });

    test('search finds titles, what to do and sections; every word', () {
      expect(dateIdeasMatching(_l, query: 'fish'), contains(_named('Fishing')));
      expect(dateIdeasMatching(_l, query: 'HIKING'), contains(_named('Hiking')));
      final outdoors = dateIdeasMatching(_l, query: 'outdoors');
      expect(outdoors, isNotEmpty);
      expect(dateIdeasMatching(_l, query: 'zzqx'), isEmpty);
      expect(
        dateIdeasMatching(_l, query: 'beach zzqx'),
        isEmpty,
        reason: 'every word must match',
      );
    });

    test('a section and filters narrow the pool', () {
      final games = dateIdeasMatching(_l, section: DateIdeaSection.games);
      expect(games, contains(_named('Video games')));
      expect(games.every((i) => i.section == DateIdeaSection.games), isTrue);
      final free = dateIdeasMatching(_l, tags: {DateIdeaTag.free});
      expect(free, isNotEmpty);
      expect(free.every((i) => i.tags.contains(DateIdeaTag.free)), isTrue);
    });

    test('an idea keeps its word icon; a library one gets its section\'s', () {
      expect(planningIdeaIcon('Movie night at home'), Icons.movie_outlined);
      expect(planningIdeaIcon('Zoo'), _named('Zoo').section.icon);
      expect(planningIdeaColor('Zoo'), _named('Zoo').section.color);
      expect(
        planningIdeaIcon('Something of our own'),
        Icons.lightbulb_outline_rounded,
      );
    });
  });

  group('the Date ideas screen', () {
    testWidgets('the categories sit under the couple\'s matches', (t) async {
      await _open(t, _bank([_idea('i1', 'Sushi')]));
      expect(
        find.byKey(const ValueKey('date-idea-library'), skipOffstage: false),
        findsOneWidget,
      );
      for (final s in DateIdeaSection.values) {
        expect(
          find.byKey(
            ValueKey('date-idea-group-${s.name}'),
            skipOffstage: false,
          ),
          findsOneWidget,
        );
      }
    });

    testWidgets('an idea already theirs is not offered again', (t) async {
      await _open(t, _bank([_idea('i1', 'picnic in the PARK')]));
      final picnic = _named('Picnic in the park');
      expect(
        find.byKey(ValueKey('date-idea-${picnic.key}'), skipOffstage: false),
        findsNothing,
      );
    });

    testWidgets('search reaches the library, even under 20 ideas', (t) async {
      await _open(t, _bank([_idea('i1', 'Sushi')]));
      await _search(t, 'fishing');
      expect(
        find.byKey(
          ValueKey('date-idea-${_named('Fishing').key}'),
          skipOffstage: false,
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(
          ValueKey('date-idea-${_named('Bowling').key}'),
          skipOffstage: false,
        ),
        findsNothing,
      );
    });

    testWidgets('a section chip shows that section whole', (t) async {
      await _open(t, _bank([_idea('i1', 'Sushi')]));
      await _tapShown(t, find.byKey(const ValueKey('date-idea-section-games')));
      final games = dateIdeasMatching(_l, section: DateIdeaSection.games);
      for (final i in games) {
        expect(
          find.byKey(ValueKey('date-idea-${i.key}'), skipOffstage: false),
          findsOneWidget,
          reason: i.title(_l),
        );
      }
      expect(
        find.byKey(
          const ValueKey('date-idea-group-outdoors'),
          skipOffstage: false,
        ),
        findsNothing,
      );
    });

    testWidgets('liking a library idea adds it to their ideas and likes it', (
      t,
    ) async {
      final g = _bank([_idea('i1', 'Sushi')]);
      await _open(t, g);
      final hiking = _named('Hiking');
      await _search(t, 'hiking');
      await _tapShown(t, find.byKey(ValueKey('date-idea-heart-${hiking.key}')));
      final saved = g.callsTo('save_planning_rich_item').single;
      expect((saved['p_fields'] as Map)['label'], 'Hiking');
      expect(g.callsTo('set_planning_item_like').single['p_on'], isTrue);
    });

    testWidgets(
      'a library idea\'s sheet explains it; Add to our ideas adds, unliked',
      (t) async {
        final g = _bank([_idea('i1', 'Sushi')]);
        await _open(t, g);
        final zoo = _named('Zoo');
        await _search(t, 'zoo');
        await _tapShown(t, find.byKey(ValueKey('date-idea-${zoo.key}')));
        expect(find.text('About this idea'), findsOneWidget);
        expect(find.text('Things to do'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(ValueKey('date-idea-about-${zoo.key}')),
            matching: find.text(zoo.about(_l)),
          ),
          findsOneWidget,
        );
        for (final a in zoo.activities(_l)) {
          expect(find.text(a), findsOneWidget);
        }
        expect(
          find.byKey(const ValueKey('date-idea-sheet-plan')),
          findsOneWidget,
        );
        await _tapShown(t, find.byKey(const ValueKey('date-idea-sheet-add')));
        expect(
          (g.callsTo('save_planning_rich_item').single['p_fields']
              as Map)['label'],
          'Zoo',
        );
        expect(g.callsTo('set_planning_item_like'), isEmpty);
      },
    );

    testWidgets('their own library idea\'s sheet explains it too', (t) async {
      await _open(t, _bank([_idea('i1', _firstOutdoors)]));
      await _tapShown(t, find.text(_firstOutdoors).first);
      expect(find.text('About this idea'), findsOneWidget);
      expect(find.text(_named(_firstOutdoors).about(_l)), findsOneWidget);
    });

    testWidgets('an idea of their own has no About card', (t) async {
      await _open(t, _bank([_idea('i1', 'Sushi')]));
      await _tapShown(t, find.text('Sushi').first);
      expect(find.text('About this idea'), findsNothing);
    });

    testWidgets('Only my likes: only their liked ideas, in their categories', (
      t,
    ) async {
      await _open(
        t,
        _bank([_idea('i1', 'Stargazing', liked: true), _idea('i2', 'Sushi')]),
      );
      await _tapShown(t, find.text('Only my likes'));
      final star = _named('Stargazing');
      expect(
        find.descendant(
          of: find.byKey(
            ValueKey('date-idea-group-${star.section.name}'),
            skipOffstage: false,
          ),
          matching: find.byKey(const ValueKey('pick-i1'), skipOffstage: false),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('pick-i2'), skipOffstage: false),
        findsNothing,
      );
      expect(
        find.byKey(
          ValueKey('date-idea-${_named('Hiking').key}'),
          skipOffstage: false,
        ),
        findsNothing,
      );
    });

    testWidgets(
      'their ideas sit in their categories; their own wording first',
      (t) async {
        await _open(
          t,
          _bank([_idea('i1', _firstOutdoors), _idea('i2', 'Sushi')]),
        );
        final star = _named(_firstOutdoors);
        expect(
          find.descendant(
            of: find.byKey(
              ValueKey('date-idea-group-${star.section.name}'),
              skipOffstage: false,
            ),
            matching: find.byKey(
              const ValueKey('pick-i1'),
              skipOffstage: false,
            ),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(
              const ValueKey('date-idea-group-own'),
              skipOffstage: false,
            ),
            matching: find.byKey(
              const ValueKey('pick-i2'),
              skipOffstage: false,
            ),
          ),
          findsOneWidget,
        );
        final own = t.getTopLeft(
          find.byKey(
            const ValueKey('date-idea-group-own'),
            skipOffstage: false,
          ),
        );
        final first = t.getTopLeft(
          find.byKey(
            ValueKey('date-idea-group-${DateIdeaSection.values.first.name}'),
            skipOffstage: false,
          ),
        );
        expect(own.dy, lessThan(first.dy));
      },
    );

    testWidgets('a match is not repeated in its category', (t) async {
      await _open(
        t,
        _bank([
          {
            ..._idea('i1', 'Stargazing', liked: true),
            'matched': true,
            'matched_at': '2026-12-01T10:00:00Z',
          },
        ]),
      );
      expect(
        find.byKey(const ValueKey('pick-i1'), skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.text('You both liked this', skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('Show all sits at the end of its heading and grows the box', (
      t,
    ) async {
      await _open(t, _bank([_idea('i1', 'Sushi')]));
      const s = DateIdeaSection.games;
      final all = dateIdeasMatching(_l, section: s);
      Finder rowsIn() => find.descendant(
        of: find.byKey(
          ValueKey('date-idea-group-${s.name}'),
          skipOffstage: false,
        ),
        matching: find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              RegExp(
                r'^date-idea-[a-z_]+$',
              ).hasMatch((w.key as ValueKey<String>).value) &&
              (w.key as ValueKey<String>).value != 'date-idea-library',
          skipOffstage: false,
        ),
      );
      expect(rowsIn(), findsNWidgets(4));
      final more = find.byKey(ValueKey('date-idea-more-${s.name}'));
      await t.ensureVisible(more);
      await t.pumpAndSettle();
      final label = t.getCenter(
        find.descendant(
          of: find.byKey(ValueKey('date-idea-group-${s.name}')),
          matching: find.text(s.label(_l)),
        ),
      );
      expect(
        (t.getCenter(more).dy - label.dy).abs(),
        lessThan(4),
        reason: 'same line',
      );
      expect(t.getCenter(more).dx, greaterThan(label.dx));
      await t.tap(more);
      await t.pumpAndSettle();
      // A sheet with every idea of the category; the page keeps its four.
      final sheet = find.byKey(ValueKey('date-idea-all-${s.name}'));
      expect(sheet, findsOneWidget);
      for (final i in all) {
        expect(
          find.descendant(
            of: sheet,
            matching: find.byKey(
              ValueKey('date-idea-${i.key}'),
              skipOffstage: false,
            ),
          ),
          findsOneWidget,
          reason: i.title(_l),
        );
      }
      expect(rowsIn(), findsNWidgets(4));
      expect(find.byType(AnimatedSize), findsNothing);
    });

    testWidgets('searching hides the note, Only my likes and the filters', (
      t,
    ) async {
      await _open(t, _bank([_idea('i1', 'Sushi')]));
      expect(find.byKey(const ValueKey('pick-note')), findsOneWidget);
      expect(find.text('Only my likes'), findsOneWidget);
      expect(
        find.byKey(
          const ValueKey('date-idea-section-games'),
          skipOffstage: false,
        ),
        findsOneWidget,
      );
      final titles =
          find.text('Date ideas', skipOffstage: false).evaluate().length;
      await _search(t, 'zoo');
      expect(
        find.text('Date ideas', skipOffstage: false),
        findsNothing,
        reason: 'the plan title and the likes card step aside',
      );
      expect(
        find.byKey(const ValueKey('pick-note'), skipOffstage: false),
        findsNothing,
      );
      expect(find.text('Only my likes', skipOffstage: false), findsNothing);
      expect(
        find.byKey(
          const ValueKey('date-idea-section-games'),
          skipOffstage: false,
        ),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('date-idea-tag-free'), skipOffstage: false),
        findsNothing,
      );
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('pick-note')), findsOneWidget);
    });

    testWidgets(
      'two cards: the likes on one, the categories below on another',
      (t) async {
        await _open(
          t,
          _bank([
            {
              ..._idea('i1', 'Sushi', liked: true),
              'matched': true,
              'matched_at': '2026-12-01T10:00:00Z',
            },
            _idea('i2', 'Arcade with Ama'),
          ]),
        );
        final likes = find.byKey(const ValueKey('pick-bank-likes-card'));
        final ideas = find.byKey(
          const ValueKey('pick-bank-ideas-card'),
          skipOffstage: false,
        );
        expect(
          find.descendant(of: likes, matching: find.text('Only my likes')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: likes,
            matching: find.text('You both liked this'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: likes,
            matching: find.byKey(const ValueKey('pick-i1')),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: ideas,
            matching: find.byKey(
              const ValueKey('date-idea-section-outdoors'),
              skipOffstage: false,
            ),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: ideas,
            matching: find.byKey(
              const ValueKey('pick-i2'),
              skipOffstage: false,
            ),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: ideas,
            matching: find.byKey(
              const ValueKey('pick-add'),
              skipOffstage: false,
            ),
          ),
          findsOneWidget,
        );
        expect(t.getTopLeft(ideas).dy, greaterThan(t.getBottomLeft(likes).dy));
      },
    );

    testWidgets('searching with no match found: only the categories card', (
      t,
    ) async {
      await _open(t, _bank([_idea('i1', 'Sushi')]));
      await _search(t, 'zoo');
      expect(
        find.byKey(const ValueKey('pick-bank-likes-card'), skipOffstage: false),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('pick-bank-ideas-card'), skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('Add an idea is the last row of Your own ideas\' box', (
      t,
    ) async {
      await _open(t, _bank([_idea('i1', 'Sushi')]));
      final box = find.byKey(
        const ValueKey('date-idea-group-own'),
        skipOffstage: false,
      );
      expect(
        find.descendant(
          of: box,
          matching: find.byKey(const ValueKey('pick-add'), skipOffstage: false),
        ),
        findsOneWidget,
      );
      final sushi = t.getTopLeft(
        find.byKey(const ValueKey('pick-i1'), skipOffstage: false),
      );
      final add = t.getTopLeft(
        find.byKey(const ValueKey('pick-add'), skipOffstage: false),
      );
      expect(add.dy, greaterThan(sushi.dy));
    });

    testWidgets(
      'no ideas of their own: Your own ideas holds just Add an idea',
      (t) async {
        await _open(t, _bank([_idea('i1', 'Stargazing')]));
        final box = find.byKey(
          const ValueKey('date-idea-group-own'),
          skipOffstage: false,
        );
        expect(box, findsOneWidget);
        expect(
          find.descendant(
            of: box,
            matching: find.byKey(
              const ValueKey('pick-add'),
              skipOffstage: false,
            ),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('date-idea-more-own'), skipOffstage: false),
          findsNothing,
        );
      },
    );

    testWidgets('Add an idea steps aside while searching', (t) async {
      await _open(t, _bank([_idea('i1', 'Sushi')]));
      await _search(t, 'sushi');
      expect(
        find.byKey(const ValueKey('pick-add'), skipOffstage: false),
        findsNothing,
      );
    });

    testWidgets('room under the note and before the first category', (t) async {
      await _open(t, _bank([_idea('i1', 'Sushi')]));
      final note = t.getBottomLeft(find.byKey(const ValueKey('pick-note')));
      final mine = t.getTopLeft(
        find.descendant(
          of: find.byKey(const ValueKey('pick-only-mine')),
          matching: find.byType(ChoiceChip),
        ),
      );
      expect(mine.dy - note.dy, greaterThanOrEqualTo(Spacing.md));
      // Above the card, not in it.
      expect(
        find.descendant(
          of: find.byType(PickListBlockView),
          matching: find.byKey(const ValueKey('pick-note')),
        ),
        findsNothing,
      );
      final sections = t.getBottomLeft(
        find.byKey(
          const ValueKey('date-idea-section-games'),
          skipOffstage: false,
        ),
      );
      final tagRow = t.getTopLeft(
        find.byKey(const ValueKey('date-idea-tag-free'), skipOffstage: false),
      );
      expect(
        tagRow.dy - sections.dy,
        lessThan(Spacing.md),
        reason: 'the sorts sit close',
      );
      final games = t.getBottomLeft(
        find.byKey(
          const ValueKey('date-idea-group-games'),
          skipOffstage: false,
        ),
      );
      final next = t.getTopLeft(
        find.byKey(
          ValueKey(
            'date-idea-group-${DateIdeaSection.values[DateIdeaSection.games.index + 1].name}',
          ),
          skipOffstage: false,
        ),
      );
      expect(
        next.dy - games.dy,
        0,
        reason: 'groups abut; the lg is inside each',
      );
      final box = t.getBottomLeft(
        find
            .descendant(
              of: find.byKey(
                const ValueKey('date-idea-group-games'),
                skipOffstage: false,
              ),
              matching: find.byType(Container, skipOffstage: false),
            )
            .first,
      );
      expect(next.dy - box.dy, greaterThanOrEqualTo(Spacing.lg));
      final tags = t.getBottomLeft(
        find.byKey(const ValueKey('date-idea-tag-free'), skipOffstage: false),
      );
      final own = t.getTopLeft(
        find.byKey(const ValueKey('date-idea-group-own'), skipOffstage: false),
      );
      expect(own.dy - tags.dy, greaterThanOrEqualTo(Spacing.lg));
    });

    testWidgets(
      'each category reads A to Z, theirs and the library\'s together',
      (t) async {
        // A library idea of theirs, and the section it is in shown whole.
        final star = _named('Stargazing');
        await _open(t, _bank([_idea('i1', 'Stargazing')]));
        await _tapShown(
          t,
          find.byKey(ValueKey('date-idea-section-${star.section.name}')),
        );
        final group = find.byKey(
          ValueKey('date-idea-group-${star.section.name}'),
          skipOffstage: false,
        );
        final titles = [
          for (final i in dateIdeasMatching(_l, section: star.section)) i.title(_l),
        ]..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
        final ys = [
          for (final title in titles)
            t
                .getTopLeft(
                  find
                      .descendant(
                        of: group,
                        matching: find.text(title, skipOffstage: false),
                      )
                      .first,
                )
                .dy,
        ];
        expect(ys, orderedEquals([...ys]..sort()), reason: titles.join(', '));
      },
    );

    testWidgets('Your own ideas read A to Z', (t) async {
      await _open(
        t,
        _bank([_idea('i1', 'Zumba night'), _idea('i2', 'Arcade with Ama')]),
      );
      final a =
          t
              .getTopLeft(
                find.byKey(const ValueKey('pick-i2'), skipOffstage: false),
              )
              .dy;
      final z =
          t
              .getTopLeft(
                find.byKey(const ValueKey('pick-i1'), skipOffstage: false),
              )
              .dy;
      expect(a, lessThan(z));
    });

    testWidgets('a chosen filter does not hide search results', (t) async {
      await _open(t, _bank([_idea('i1', 'Sushi')]));
      await _tapShown(t, find.byKey(const ValueKey('date-idea-section-games')));
      await _search(t, 'zoo');
      expect(
        find.byKey(
          ValueKey('date-idea-${_named('Zoo').key}'),
          skipOffstage: false,
        ),
        findsOneWidget,
      );
    });

    testWidgets('search is in the app bar, not on the page; Cancel closes it', (
      t,
    ) async {
      await _open(t, _bank([_idea('i1', 'Sushi')]));
      expect(find.widgetWithText(TextField, 'Search ideas'), findsNothing);
      await _search(t, 'zoo');
      expect(
        find.byKey(
          ValueKey('date-idea-${_named('Zoo').key}'),
          skipOffstage: false,
        ),
        findsOneWidget,
      );
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('date-idea-search')), findsNothing);
      expect(
        find.byKey(const ValueKey('date-idea-search-open')),
        findsOneWidget,
      );
    });
  });

  testWidgets('the ideas page and its sheets carry no titles (owner 2026-12-07)', (t) async {
    await _open(t, _bank([]));
    expect(find.byType(PlanningCategoryTitle), findsNothing, reason: 'no "Date nights" in the bar');
    final row = find.byKey(ValueKey('date-idea-${_named(_firstOutdoors).key}'));
    await t.ensureVisible(row);
    await t.pumpAndSettle();
    await t.tap(row);
    await t.pumpAndSettle();
    expect(find.descendant(of: find.byType(BottomSheetHeader), matching: find.text('Idea')), findsNothing);
  });
}
