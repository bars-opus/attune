import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/planning/presentation/widgets/date_surprise_sheet.dart';
import 'dart:math';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/features/planning/domain/date_idea_library.dart';
import 'package:attune/features/planning/presentation/widgets/date_surprise_reveal.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
// Planning workspace Round 7, Task 9: Date nights — the ideas card, Surprise
// us, the past date nights log, and the ideas bank's limits.
import 'dart:async';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart';
import 'package:attune/features/planning/presentation/screens/planning_category_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

final _l = lookupAppLocalizations(const Locale('en'));

PlanningCategory _cat(String seedKey) => PlanningCategory.fromJson(
  fakeCategoryJson(
    id: 'c1',
    seedKey: seedKey,
    name: seedKey == 'date_nights' ? 'Date nights' : 'Trips',
  ),
);

Map<String, dynamic> _summary(String id, String title, {String? purpose}) => {
  'id': id,
  'title': title,
  'status': 'active',
  'last_activity_at': '2026-10-12T09:00:00Z',
  'pinned': false,
  'date_start': null,
  'date_end': null,
  'checklist_done': 0,
  'checklist_total': 0,
  'purpose': purpose,
};

Map<String, dynamic> _idea(String id, String label, {String? note}) => {
  ...fakeItemJson(id: id, text: label),
  'notes': note,
  'liked_by_me': true,
  'matched': true,
  'matched_at': '2026-12-01T10:00:00Z',
};

Map<String, dynamic> _logRow(
  String id,
  String title,
  String start, {
  String? place,
  String? loved,
}) => {
  'entry_id': id,
  'title': title,
  'status': 'done',
  'date_start': start,
  'date_end': null,
  'place_name': place,
  'loved': loved,
};

FakePlanningGateway _gateway({
  bool hasMatches = false,
  List<Map<String, dynamic>?> surprises = const [],
  List<Map<String, dynamic>> log = const [],
  Map<String, dynamic>? nextCursor,
  List<Map<String, dynamic>> moreLog = const [],
}) {
  var s = 0;
  return FakePlanningGateway({
    'mark_planning_category_seen': (_) => {'seen_at': '2026-10-12T09:00:00Z'},
    'list_planning_entries':
        (p) => {
          'entries':
              p['p_group'] == 'open'
                  ? [
                    _summary('bank', 'Date ideas', purpose: 'date_ideas'),
                    _summary('e9', 'Friday dinner'),
                  ]
                  : [
                    _summary('bank2', 'Date ideas', purpose: 'date_ideas'),
                    _summary('e8', 'Last Friday'),
                  ],
          'next_cursor': null,
        },
    'get_planning_date_nights':
        (_) => {
          'ideas_entry_id': 'bank',
          'ideas_block_id': 'pk',
          'has_matches': hasMatches,
        },
    'surprise_planning_date': (_) {
      final idea = surprises[s < surprises.length ? s : surprises.length - 1];
      s++;
      return {'idea': idea};
    },
    'list_planning_date_log':
        (p) =>
            p['p_before_id'] == null
                ? {'rows': log, 'next_cursor': nextCursor}
                : {'rows': moreLog, 'next_cursor': null},
    // Date nights v2: Plan this date makes the plan from the idea.
    'plan_planning_date_idea':
        (p) => fakeEntryDetailJson(
          id: p['p_id'] as String,
          title: 'Picnic in the park',
          seedKey: 'date_nights',
        ),
    // Surprise us (owner 2026-12-08) reads their own ideas from the bank.
    'get_planning_entry':
        (p) => p['p_id'] == 'bank'
            ? fakeEntryDetailJson(
                id: 'bank',
                seedKey: 'date_nights',
                title: 'Date ideas',
                purpose: 'date_ideas',
                blocks: [
                  fakeBlockJson(
                    id: 'pk',
                    type: 'pick_list',
                    payload: {'title': 'Date ideas', 'kind': 'ideas'},
                    items: [for (final i in surprises) if (i != null) i],
                  ),
                ],
              )
            : fakeEntryDetailJson(
                id: p['p_id'] as String,
                seedKey: 'date_nights',
                title: 'Opened plan',
              ),
    'list_planning_idea_last_dates': (_) => <String, dynamic>{},
    'save_planning_rich_item':
        (p) => _idea(p['p_id'] as String, (p['p_fields'] as Map)['label'] as String),
  });
}

/// Surprise us always takes the first idea not shown yet: their own ideas
/// in order, then the library A to Z by its own order.
class _First implements Random {
  @override
  int nextInt(int max) => 0;
  @override
  double nextDouble() => 0;
  @override
  bool nextBool() => false;
}

late FakeSoundService _sounds;
late FakeHaptics _haptics;

Future<void> _pump(
  WidgetTester tester,
  FakePlanningGateway g, {
  String seedKey = 'date_nights',
  bool r7 = true,
}) async {
  await tester.pumpWidget(
    planningTestApp(
      g,
      PlanningCategoryScreen(relationshipId: 'r1', category: _cat(seedKey)),
      workspaceR7: r7,
      overrides: [
        dateSurpriseRandomProvider.overrideWithValue(_First()),
        soundServiceProvider.overrideWithValue(_sounds),
        hapticsProvider.overrideWithValue(_haptics),
      ],
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapShown(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Finder get _card => find.byKey(const ValueKey('planning-date-ideas-card'));

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _sounds = FakeSoundService();
    _haptics = FakeHaptics();
  });

  testWidgets('the shuffle ticks with each step, slowing; the landing chimes (owner 2026-12-08)', (tester) async {
    final g = _gateway(surprises: [_idea('i1', 'Bowling')]);
    await _pump(tester, g);
    final button = find.widgetWithText(AppButton, 'Surprise us');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pump();
    // The first steps come quickly.
    await tester.pump(dateSurpriseSteps.first + const Duration(milliseconds: 1));
    await tester.pump();
    expect(_sounds.played.where((s) => s == AppSound.gameStep), hasLength(1));
    expect(_haptics.selectionCount, 1);
    await tester.pumpAndSettle();
    final ticks = _sounds.played.where((s) => s == AppSound.gameStep).length;
    expect(ticks, greaterThanOrEqualTo(dateSurpriseSteps.length - 1), reason: 'a tick a step');
    expect(_haptics.selectionCount, ticks);
    expect(_sounds.played.last, AppSound.gameReveal, reason: 'it lands with a chime');
    expect(_sounds.played.where((s) => s == AppSound.gameReveal), hasLength(1));
    expect(_haptics.lightCount, 1);
    // The steps slow down.
    for (var i = 1; i < dateSurpriseSteps.length; i++) {
      expect(dateSurpriseSteps[i], greaterThan(dateSurpriseSteps[i - 1]));
    }
    // Another: the shuffle ticks again, and one more chime.
    await _tapShown(tester, find.text('Another'));
    expect(_sounds.played.where((s) => s == AppSound.gameReveal), hasLength(2));
    expect(_sounds.played.where((s) => s == AppSound.gameStep).length, greaterThan(ticks));
  });

  testWidgets(
    'no matches: the card, Surprise us on (any idea), the privacy hint, no bank row',
    (tester) async {
      await _pump(tester, _gateway());
      expect(_card, findsOneWidget);
      expect(find.widgetWithText(InfoRowWidget, 'Ready for a date night?'), findsOneWidget);
      final card = tester.widget<CardInkWell>(_card);
      expect((card.padding! as EdgeInsets).vertical, Spacing.xl * 2, reason: 'roomy vertical padding');
      expect(find.descendant(of: _card, matching: find.byIcon(Icons.nightlife_rounded)), findsOneWidget);
      expect(find.descendant(of: _card, matching: find.byIcon(Icons.favorite_rounded)), findsNothing, reason: 'the app bar has the heart');
      final log = find.byKey(const ValueKey('planning-date-log-row'));
      await tester.ensureVisible(log);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.ancestor(of: log, matching: find.byType(CardInkWell)).first).dy - tester.getBottomLeft(_card).dy,
        Spacing.md,
        reason: 'md before Previous dates',
      );
      expect(
        find.text(
          "Browse ideas and plan one you'll both love, or tap Surprise us and we'll pick one for you.",
        ),
        findsOneWidget,
      );
      final surprise = tester.widget<AppButton>(
        find.widgetWithText(AppButton, 'Surprise us'),
      );
      expect(surprise.onPressed, isNotNull, reason: 'any idea, liked or not (owner 2026-12-08)');
      expect(
        find.text(
          'Like ideas as you browse. Your likes stay private until you both like the same one.',
        ),
        findsOneWidget,
      );
      // The bank isn't a row: the card is its way in.
      expect(find.text('Date ideas'), findsNothing);
      expect(find.text('Friday dinner'), findsOneWidget);
      expect(find.text('Previous dates'), findsOneWidget);
      // No digits on the card.
      for (final t in tester.widgetList<Text>(
        find.descendant(of: _card, matching: find.byType(Text)),
      )) {
        expect(RegExp(r'\d').hasMatch(t.data ?? ''), isFalse, reason: t.data);
      }
    },
  );

  testWidgets('Browse ideas opens the bank', (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    await _tapShown(tester, find.text('Browse ideas'));
    expect(find.byType(PlanningEntryScreen), findsOneWidget);
    expect(g.callsTo('get_planning_entry').last['p_id'], 'bank');
  });

  testWidgets('Surprise us picking: the kinds of date shuffle, not a spinner (owner 2026-12-07)', (tester) async {
    final g = _gateway(hasMatches: true, surprises: [_idea('i1', 'Picnic in the park')]);
    final pick = Completer<Map<String, dynamic>>();
    final bank = g.handlers['get_planning_entry']!;
    g.handlers['get_planning_entry'] = (p) => p['p_id'] == 'bank' ? pick.future : bank(p);
    await _pump(tester, g);
    final button = find.widgetWithText(AppButton, 'Surprise us');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(DateSurpriseShuffle), findsOneWidget);
    expect(find.text('Picking a date for you…'), findsOneWidget);
    // Centred, where the idea lands (owner 2026-12-07).
    final sheetMid = tester.getCenter(find.byType(DateSurpriseShuffle)).dx;
    expect(tester.getCenter(find.text('Picking a date for you…')).dx, moreOrLessEquals(sheetMid, epsilon: 1));
    expect(sheetMid, moreOrLessEquals(tester.getCenter(find.byType(MaterialApp)).dx, epsilon: 1));
    expect(find.bySemanticsLabel('Finding a date idea'), findsOneWidget);
    pick.complete(await bank({'p_id': 'bank'}) as Map<String, dynamic>);
    await tester.pumpAndSettle();
    expect(find.text('Picnic in the park'), findsOneWidget);
  });

  testWidgets('the idea lands with its icon, You both liked this, what it is and things to try', (tester) async {
    final g = _gateway(hasMatches: true, surprises: [_idea('i1', 'Bowling')]);
    await _pump(tester, g);
    await _tapShown(tester, find.widgetWithText(AppButton, 'Surprise us'));
    final reveal = find.byKey(const ValueKey('surprise-reveal'));
    expect(reveal, findsOneWidget);
    expect(find.descendant(of: reveal, matching: find.byKey(const ValueKey('surprise-icon'))), findsOneWidget);
    expect(find.descendant(of: reveal, matching: find.text('Bowling')), findsOneWidget);
    expect(find.descendant(of: find.byType(BottomSheetHeader), matching: find.text('Surprise us')), findsNothing, reason: 'just the close');
    expect(find.descendant(of: reveal, matching: find.text('You both liked this')), findsOneWidget);
    final bowling = dateIdeaNamed('Bowling')!;
    expect(find.text(bowling.about(_l)), findsOneWidget, reason: 'a library idea says what it is');
    expect(find.byKey(const ValueKey('surprise-tries')), findsOneWidget);
    for (final a in bowling.activities(_l).take(3)) {
      expect(find.text(a), findsOneWidget);
    }
  });

  testWidgets('their own idea: its note, no things to try', (tester) async {
    final g = _gateway(hasMatches: true, surprises: [_idea('i1', 'Dinner at Nobu', note: 'Book the window table')]);
    await _pump(tester, g);
    await _tapShown(tester, find.widgetWithText(AppButton, 'Surprise us'));
    expect(find.text('Book the window table'), findsOneWidget);
    expect(find.byKey(const ValueKey('surprise-tries')), findsNothing);
  });

  testWidgets('reduce motion: no shuffle animation, the idea shows at once', (tester) async {
    final g = _gateway(hasMatches: true, surprises: [_idea('i1', 'Bowling')]);
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _pump(tester, g);
    await _tapShown(tester, find.widgetWithText(AppButton, 'Surprise us'));
    expect(find.byKey(const ValueKey('surprise-reveal')), findsOneWidget);
    expect(find.text('Bowling'), findsOneWidget);
    expect(_sounds.played, [AppSound.gameReveal], reason: 'no turning, no ticks; one chime');
    expect(_haptics.selectionCount, 0);
  });

  testWidgets('Surprise us shows one; Another shows a different one', (tester) async {
    final g = _gateway(
      hasMatches: true,
      surprises: [
        _idea('i1', 'Picnic in the park', note: 'Bring the blue blanket'),
        _idea('i2', 'Cook something new'),
      ],
    );
    await _pump(tester, g);
    await _tapShown(tester, find.widgetWithText(AppButton, 'Surprise us'));
    expect(find.text('Picnic in the park'), findsOneWidget);
    expect(find.text('Bring the blue blanket'), findsOneWidget);
    await _tapShown(tester, find.text('Another'));
    expect(g.callsTo('get_planning_entry').where((c) => c['p_id'] == 'bank'), hasLength(1), reason: 'read once');
    expect(find.text('Cook something new'), findsOneWidget);
    expect(find.text('Picnic in the park'), findsNothing);
  });

  testWidgets('Plan this date makes a plan from the template and opens it', (
    tester,
  ) async {
    final g = _gateway(
      hasMatches: true,
      surprises: [_idea('i1', 'Picnic in the park')],
    );
    await _pump(tester, g);
    await _tapShown(tester, find.widgetWithText(AppButton, 'Surprise us'));
    await _tapShown(tester, find.text('Plan this date'));
    // Date nights v2: "When's the date?" first.
    await _tapShown(tester, find.text('Not yet'));
    final call = g.callsTo('plan_planning_date_idea').single;
    expect(call['p_idea_id'], 'i1');
    expect(call['p_date'], isNull);
    expect(find.byType(PlanningEntryScreen), findsOneWidget);
  });

  testWidgets('no ideas of their own: a library idea, its kind; Plan this date adds it, then plans it', (
    tester,
  ) async {
    final g = _gateway();
    await _pump(tester, g);
    await _tapShown(tester, find.widgetWithText(AppButton, 'Surprise us'));
    final first = dateIdeaLibrary.first;
    final reveal = find.byKey(const ValueKey('surprise-reveal'));
    expect(find.descendant(of: reveal, matching: find.text(first.title(_l))), findsOneWidget);
    expect(find.descendant(of: reveal, matching: find.text(first.section.label(_l))), findsOneWidget);
    expect(find.text('You both liked this'), findsNothing, reason: 'not one they liked');
    await _tapShown(tester, find.text('Plan this date'));
    await _tapShown(tester, find.text('Not yet'));
    final added = g.callsTo('save_planning_rich_item').single;
    expect(added['p_block_id'], 'pk');
    expect((added['p_fields'] as Map)['label'], first.title(_l));
    expect(g.callsTo('plan_planning_date_idea').single['p_idea_id'], added['p_id']);
    expect(find.byType(PlanningEntryScreen), findsOneWidget);
  });

  testWidgets('their list could not be read: the library still surprises', (
    tester,
  ) async {
    final g = _gateway(surprises: [_idea('i1', 'Picnic in the park')]);
    final read = g.handlers['get_planning_entry']!;
    g.handlers['get_planning_entry'] = (p) => p['p_id'] == 'bank' ? throw Exception('offline') : read(p);
    await _pump(tester, g);
    await _tapShown(tester, find.widgetWithText(AppButton, 'Surprise us'));
    expect(find.text(dateIdeaLibrary.first.title(_l)), findsWidgets);
    expect(find.text('Plan this date'), findsOneWidget);
    expect(find.byTooltip('Close'), findsOneWidget); // the round close (owner 2026-12-07)
  });

  testWidgets('the log: rows with date and place, the loved line, paging', (
    tester,
  ) async {
    final g = _gateway(
      log: [
        _logRow(
          'p1',
          'Night market',
          '2026-03-14',
          place: 'Osu Night Market',
          loved: 'The kelewele',
        ),
        _logRow('p2', 'Movie night', '2026-02-20'),
      ],
      nextCursor: {'date': '2026-02-20', 'id': 'p2'},
      moreLog: [_logRow('p3', 'Beach walk', '2026-01-03')],
    );
    await _pump(tester, g);
    await _tapShown(tester, find.text('Previous dates'));
    expect(find.text('Night market'), findsOneWidget);
    expect(
      find.text(
        '${formatPlanningRange(tester.element(find.byType(Scaffold).first), DateTime(2026, 3, 14), null)} - Osu Night Market',
      ),
      findsOneWidget,
    );
    expect(find.text('The kelewele'), findsOneWidget);
    expect(
      find.text(formatPlanningRange(tester.element(find.byType(Scaffold).first), DateTime(2026, 2, 20), null)),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    expect(find.text('Beach walk'), findsOneWidget);
    final more = g.callsTo('list_planning_date_log').last;
    expect(more['p_before_id'], 'p2');
    expect(more['p_before_date'], '2026-02-20');
    // No count of date nights anywhere (the title is the only mention).
    expect(
      find.textContaining(RegExp(r'\d+\s+(date|dates|nights)')),
      findsNothing,
    );
    await _tapShown(tester, find.text('Night market'));
    expect(g.callsTo('get_planning_entry').last['p_id'], 'p1');
  });

  testWidgets('the log empty state', (tester) async {
    await _pump(tester, _gateway());
    await _tapShown(tester, find.text('Previous dates'));
    expect(find.text("Date nights you've had will show here."), findsOneWidget);
  });

  testWidgets('R7 off: no card, no log row, the bank lists as a plan', (
    tester,
  ) async {
    await _pump(tester, _gateway(), r7: false);
    expect(_card, findsNothing);
    expect(find.text('Previous dates'), findsNothing);
    expect(find.text('Date ideas'), findsOneWidget);
  });

  testWidgets('Done & archived never lists the bank (final review M4)', (
    tester,
  ) async {
    await _pump(tester, _gateway());
    await tester.tap(find.byTooltip('Category options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done & archived'));
    await tester.pumpAndSettle();
    expect(find.text('Last Friday'), findsOneWidget);
    expect(find.text('Date ideas'), findsNothing);
  });

  testWidgets('Trips: no card', (tester) async {
    await _pump(tester, _gateway(), seedKey: 'trips');
    expect(_card, findsNothing);
    expect(find.text('Previous dates'), findsNothing);
  });

  group('the bank plan', () {
    FakePlanningGateway bank({String? purpose = 'date_ideas'}) =>
        FakePlanningGateway({
          'get_planning_entry':
              (_) => fakeEntryDetailJson(
                title: 'Date ideas',
                seedKey: 'date_nights',
                categoryName: 'Date nights',
                purpose: purpose,
                blocks: [
                  fakeBlockJson(
                    id: 'pk',
                    type: 'pick_list',
                    payload: {'title': 'Date ideas', 'kind': 'ideas'},
                    items: [
                      {
                        ...fakeItemJson(id: 'i1', text: 'Picnic in the park'),
                        'liked_by_me': false,
                        'matched': false,
                        'matched_at': null,
                      },
                    ],
                  ),
                ],
              ),
          'plan_planning_date_idea':
              (p) => fakeEntryDetailJson(id: p['p_id'] as String, title: 'Picnic in the park'),
        });

    Future<void> open(
      WidgetTester tester,
      FakePlanningGateway g, {
      bool r7 = true,
    }) async {
      await tester.pumpWidget(
        planningTestApp(
          g,
          const PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1'),
          workspaceR7: r7,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('no Done, Put away or Start next one', (tester) async {
      await open(tester, bank());
      await tester.tap(find.byTooltip('Plan options'));
      await tester.pumpAndSettle();
      expect(find.text('Mark done'), findsNothing);
      expect(find.text('Put away gently'), findsNothing);
      expect(find.text('Start next one'), findsNothing);
    });

    testWidgets('R7 off: the ordinary menu', (tester) async {
      await open(tester, bank(), r7: false);
      await tester.tap(find.byTooltip('Plan options'));
      await tester.pumpAndSettle();
      expect(find.text('Mark done'), findsOneWidget);
      expect(find.text('Start next one'), findsOneWidget);
    });

    testWidgets('an idea row offers Plan this date, and it makes the plan', (
      tester,
    ) async {
      final g = bank();
      await open(tester, g);
      // Each category reads A to Z (owner 2026-12-07): its section shows it
      // past the first four.
      await _tapShown(tester, find.byKey(const ValueKey('date-idea-section-outdoors')));
      await _tapShown(tester, find.text('Picnic in the park'));
      await _tapShown(tester, find.text('Plan this date'));
      await _tapShown(tester, find.text('Not yet'));
      expect(g.callsTo('plan_planning_date_idea').single['p_idea_id'], 'i1');
    });

    testWidgets('an ordinary ideas list has no Plan this date', (tester) async {
      await open(tester, bank(purpose: null));
      await _tapShown(tester, find.text('Picnic in the park'));
      expect(find.text('Plan this date'), findsNothing);
    });
  });

  testWidgets('200% text, RTL: card buttons wrap, sheet buttons, log rows', (
    tester,
  ) async {
    final g = _gateway(
      hasMatches: true,
      surprises: [_idea('i1', 'Picnic in the park')],
      log: [
        _logRow(
          'p1',
          'Night market',
          '2026-03-14',
          place: 'Osu Night Market',
          loved: 'The kelewele, and the walk home along the water',
        ),
      ],
    );
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData.fromView(
          tester.view,
        ).copyWith(textScaler: const TextScaler.linear(2)),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: planningTestApp(
            g,
            PlanningCategoryScreen(
              relationshipId: 'r1',
              category: _cat('date_nights'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _tapShown(tester, find.widgetWithText(AppButton, 'Surprise us'));
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Plan this date'));
    expect(find.text('Plan this date').hitTestable(), findsOneWidget);
    await _tapShown(tester, find.byTooltip('Close'));
    await _tapShown(tester, find.text('Previous dates'));
    expect(tester.takeException(), isNull);
    expect(find.text('Night market'), findsOneWidget);
  });
}
