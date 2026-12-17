// Date nights v2 (docs/superpowers/plans/2026-12-07-date-nights-v2.md).
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/planning/data/planning_error.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/data/planning_repository.dart';
import 'package:attune/features/planning/domain/planning_date_nights.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_category_screen.dart';
import 'package:attune/features/planning/presentation/widgets/link_block_view.dart' show PlanningPreviewImage;
import 'package:attune/features/planning/domain/planning_starter_questions.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

final _en = AppLocalizationsEn();

Map<String, dynamic> _idea(String id, String label, {String? note, String? url, Map<String, dynamic>? preview}) => {
  ...fakeItemJson(id: id, text: label),
  'notes': note,
  'url': url,
  'link_preview': preview,
  'liked_by_me': false,
  'matched': false,
  'matched_at': null,
};

FakePlanningGateway _bank({
  List<Map<String, dynamic>>? items,
  Map<String, dynamic> lastDates = const {},
  List<Map<String, dynamic>> planBlocks = const [],
}) =>
    FakePlanningGateway({
      'get_planning_entry':
          (p) => p['p_id'] == 'e1'
              ? fakeEntryDetailJson(
                title: 'Date ideas',
                seedKey: 'date_nights',
                categoryName: 'Date nights',
                purpose: 'date_ideas',
                blocks: [
                  fakeBlockJson(
                    id: 'pk',
                    type: 'pick_list',
                    payload: {'title': 'Date ideas', 'kind': 'ideas'},
                    items: items ?? [_idea('i1', 'Sushi', note: 'Try the omakase')],
                  ),
                ],
              )
              : fakeEntryDetailJson(id: p['p_id'] as String, seedKey: 'date_nights', title: 'Sushi', blocks: planBlocks),
      'list_planning_idea_last_dates': (_) => lastDates,
      'plan_planning_date_idea':
          (p) => fakeEntryDetailJson(id: p['p_id'] as String, seedKey: 'date_nights', title: 'Sushi', blocks: planBlocks),
      'save_planning_rich_item':
          (p) => _idea('i1', 'Sushi', note: 'Try the omakase', url: (p['p_fields'] as Map)['url'] as String?),
    });

Future<void> _open(WidgetTester t, FakePlanningGateway g, {FakePlanningMediaGateway? media}) async {
  await t.pumpWidget(
    planningTestApp(g, const PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1'), media: media),
  );
  await t.pumpAndSettle();
}

Future<void> _tapShown(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Task 1: starter question', () {
    test("Date nights asks When's the date?", () {
      final q = planningStarterQuestion('date_nights');
      expect(q, isA<DateQuestion>());
      expect(q!.prompt(_en), "When's the date?");
      expect((q as DateQuestion).label(_en), 'The date');
    });
  });

  group('Task 2: ideas carry over', () {
    test('planDateIdea sends the idea, the date or none, the currency', () async {
      final g = FakePlanningGateway({'plan_planning_date_idea': (p) => fakeEntryDetailJson(id: p['p_id'] as String)});
      final repo = PlanningRepository(g);
      await repo.planDateIdea(id: 'p1', ideaId: 'i1', date: DateTime(2026, 12, 20), currency: 'GHS');
      await repo.planDateIdea(id: 'p2', ideaId: 'i1', currency: 'GHS');
      final calls = g.callsTo('plan_planning_date_idea');
      expect(calls[0], {'p_id': 'p1', 'p_idea_id': 'i1', 'p_date': '2026-12-20', 'p_currency': 'GHS'});
      expect(calls[1]['p_date'], isNull);
    });

    test('ideaLastDates reads a date per idea', () async {
      final g = FakePlanningGateway({'list_planning_idea_last_dates': (_) => {'i1': '2026-11-02'}});
      expect(await PlanningRepository(g).ideaLastDates('pk'), {'i1': DateTime(2026, 11, 2)});
      expect(g.callsTo('list_planning_idea_last_dates').single, {'p_block_id': 'pk'});
    });

    testWidgets('an idea row shows its link and "Last time"', (t) async {
      await _open(
        t,
        _bank(
          items: [
            _idea('i1', 'Sushi', url: 'https://sushi.example/menu', preview: {'status': 'ok', 'host': 'sushi.example'}),
            _idea('i2', 'Picnic'),
          ],
          lastDates: {'i1': '2026-11-02'},
        ),
      );
      expect(find.text('sushi.example'), findsOneWidget);
      expect(find.text('Last time: November 2026'), findsOneWidget);
      expect(find.textContaining('Last time'), findsOneWidget, reason: 'Picnic was never planned');
    });

    testWidgets('no "Last time" when the dates fail to load', (t) async {
      final g = _bank();
      g.handlers['list_planning_idea_last_dates'] = (_) => throw Exception('offline');
      await _open(t, g);
      expect(find.text('Sushi'), findsOneWidget);
      expect(find.textContaining('Last time'), findsNothing);
    });

    testWidgets('the idea sheet saves a link and asks for its preview', (t) async {
      final g = _bank();
      final media = FakePlanningMediaGateway();
      await _open(t, g, media: media);
      await _tapShown(t, find.text('Sushi'));
      await t.enterText(find.byKey(const ValueKey('pick-sheet-link')), 'https://sushi.example/menu');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      final fields = g.callsTo('save_planning_rich_item').single['p_fields'] as Map;
      expect(fields['url'], 'https://sushi.example/menu');
      expect(media.wishPreviewRequests, ['i1']);
    });

    testWidgets('a link that is not a web address is not saved', (t) async {
      final g = _bank();
      await _open(t, g);
      await _tapShown(t, find.text('Sushi'));
      await t.enterText(find.byKey(const ValueKey('pick-sheet-link')), 'sushi place');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(g.callsTo('save_planning_rich_item'), isEmpty);
      expect(find.text('Enter a web address, like airbnb.com/rooms/1'), findsOneWidget);
    });

    testWidgets("Plan this date asks When's the date?; Not yet plans without one", (t) async {
      final g = _bank();
      await _open(t, g);
      await _tapShown(t, find.text('Sushi'));
      await _tapShown(t, find.text('Plan this date'));
      expect(find.text("When's the date?"), findsOneWidget);
      await _tapShown(t, find.text('Not yet'));
      final call = g.callsTo('plan_planning_date_idea').single;
      expect(call['p_idea_id'], 'i1');
      expect(call['p_date'], isNull);
      expect(g.callsTo('create_planning_entry'), isEmpty);
      expect(find.byType(PlanningEntryScreen, skipOffstage: false), findsNWidgets(2), reason: 'the plan opens over the bank');
    });

    testWidgets('Pick the date: the plan gets the date shown when the wheel closes', (t) async {
      final g = _bank();
      await _open(t, g);
      await _tapShown(t, find.text('Sushi'));
      await _tapShown(t, find.text('Plan this date'));
      await _tapShown(t, find.text('Pick the date'));
      t.widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker)).onDateTimeChanged(DateTime(2026, 12, 20));
      Navigator.of(t.element(find.byType(CupertinoDatePicker))).pop();
      await t.pumpAndSettle();
      expect(g.callsTo('plan_planning_date_idea').single['p_date'], '2026-12-20');
    });

    testWidgets('closing the question makes no plan', (t) async {
      final g = _bank();
      await _open(t, g);
      await _tapShown(t, find.text('Sushi'));
      await _tapShown(t, find.text('Plan this date'));
      Navigator.of(t.element(find.text("When's the date?"))).pop();
      await t.pumpAndSettle();
      expect(g.callsTo('plan_planning_date_idea'), isEmpty);
    });

    testWidgets('no answer, tried again: the same plan id, so one plan (review 2)', (t) async {
      final g = _bank();
      var calls = 0;
      final ok = g.handlers['plan_planning_date_idea']!;
      g.handlers['plan_planning_date_idea'] = (p) => ++calls == 1 ? throw const PlanningNetwork('offline') : ok(p);
      await _open(t, g);
      for (var i = 0; i < 2; i++) {
        await _tapShown(t, find.text('Sushi'));
        await _tapShown(t, find.text('Plan this date'));
        await _tapShown(t, find.text('Not yet'));
      }
      final sent = g.callsTo('plan_planning_date_idea');
      expect(sent, hasLength(2));
      expect(sent[1]['p_id'], sent[0]['p_id']);
    });

    testWidgets('a new plan refreshes "Last time" (review 7)', (t) async {
      final g = _bank();
      await _open(t, g);
      final before = g.callsTo('list_planning_idea_last_dates').length;
      await _tapShown(t, find.text('Sushi'));
      await _tapShown(t, find.text('Plan this date'));
      await _tapShown(t, find.text('Not yet'));
      Navigator.of(t.element(find.text('Sushi').last)).pop();
      await t.pumpAndSettle();
      expect(g.callsTo('list_planning_idea_last_dates').length, greaterThan(before));
    });

    testWidgets("the plan's Link block gets its preview fetched", (t) async {
      final g = _bank(planBlocks: [fakeBlockJson(id: 'lk', type: 'link', payload: {'url': 'https://sushi.example/', 'label': 'Link'})]);
      final media = FakePlanningMediaGateway();
      await _open(t, g, media: media);
      await _tapShown(t, find.text('Sushi'));
      await _tapShown(t, find.text('Plan this date'));
      await _tapShown(t, find.text('Not yet'));
      expect(media.previewRequests, ['lk']);
    });
  });

  // Owner 2026-12-07: a pick list spans its card, as a checklist does.
  testWidgets('a pick list spans its card like a checklist', (t) async {
    final g = FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [
            fakeBlockJson(id: 'cl', type: 'checklist', sortKey: 'a', payload: {'title': 'To bring'}),
            fakeBlockJson(id: 'pk', type: 'pick_list', sortKey: 'b', payload: {'title': 'Ideas here', 'kind': 'ideas'},
                items: [_idea('i1', 'Sushi')]),
          ]),
    });
    await _open(t, g);
    expect(t.getTopLeft(find.text('Ideas here')).dx, t.getTopLeft(find.text('To bring')).dx);
  });

  // Owner 2026-12-07: Memories spans its card too.
  testWidgets('a Memories photo block spans its card like a checklist', (t) async {
    final g = FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [
            fakeBlockJson(id: 'cl', type: 'checklist', sortKey: 'a', payload: {'title': 'To bring'}),
            fakeBlockJson(id: 'ph', type: 'photo', sortKey: 'b', payload: {'title': 'Memories', 'paths': <String>[]}),
          ]),
    });
    await _open(t, g);
    expect(t.getTopLeft(find.text('Memories')).dx, t.getTopLeft(find.text('To bring')).dx);
  });

  // Owner 2026-12-07: the idea sheet on flat cards, as the expense sheet.
  testWidgets('the idea sheet: fields and actions on cards, actions as rows', (t) async {
    await _open(t, _bank());
    await _tapShown(t, find.text('Sushi'));
    final sheet = find.ancestor(of: find.byKey(const ValueKey('pick-sheet-label')), matching: find.byType(SingleChildScrollView)).first;
    final cards = find.descendant(of: sheet, matching: find.byType(CardInkWell));
    expect(cards, findsNWidgets(3));
    expect(find.ancestor(of: find.byKey(const ValueKey('pick-sheet-label')), matching: find.byType(CardInkWell)), findsOneWidget);
    expect(find.ancestor(of: find.byKey(const ValueKey('pick-sheet-link')), matching: find.byType(CardInkWell)), findsOneWidget);
    // Plan this date: its own button under Delete, well apart (owner 2026-12-07).
    expect(find.widgetWithText(AppButton, 'Plan this date'), findsOneWidget);
    final delete = t.getRect(find.ancestor(of: find.widgetWithText(InfoRowWidget, 'Delete'), matching: find.byType(CardInkWell)));
    expect(t.getTopLeft(find.widgetWithText(AppButton, 'Plan this date')).dy - delete.bottom, greaterThanOrEqualTo(Spacing.xl));
    expect(find.ancestor(of: find.widgetWithText(AppButton, 'Plan this date'), matching: find.byType(CardInkWell)), findsNothing);
    expect(find.widgetWithText(InfoRowWidget, 'Delete'), findsOneWidget);
  });

  group('Task 3: the nudge and the photo', () {
    PlanningDateLogRow row(String start, {String? end, String? loved, String? photo, String status = 'active'}) =>
        PlanningDateLogRow.fromJson({
      'entry_id': 'p1',
      'title': 'Sushi',
      'status': status,
      'date_start': start,
      'date_end': end,
      'place_name': null,
      'loved': loved,
      'photo_path': photo,
    });
    final today = DateTime(2026, 12, 10, 18);

    test('1 to 3 days past, nothing loved yet', () {
      expect(planningLovedNudge(row('2026-12-09'), today), isTrue);
      expect(planningLovedNudge(row('2026-12-07'), today), isTrue);
      expect(planningLovedNudge(row('2026-12-06'), today), isFalse, reason: '4 days');
      expect(planningLovedNudge(row('2026-12-10'), today), isFalse, reason: 'today');
      expect(planningLovedNudge(row('2026-12-12'), today), isFalse, reason: 'to come');
      expect(planningLovedNudge(row('2026-12-09', loved: 'The walk'), today), isFalse);
      expect(planningLovedNudge(row('2026-12-09', loved: '  '), today), isTrue);
      expect(planningLovedNudge(row('2026-12-01', end: '2026-12-08'), today), isTrue, reason: 'by its last day');
      expect(planningLovedNudge(row('2026-12-08', end: '2026-12-10'), today), isFalse, reason: 'ends today');
      expect(planningLovedNudge(row('2026-12-09', status: 'archived'), today), isFalse, reason: 'put away (review 5)');
    });

    test('the row reads its photo', () {
      expect(row('2026-12-09', photo: 'r/e/a.jpg').photoPath, 'r/e/a.jpg');
      expect(row('2026-12-09').photoPath, isNull);
    });

    FakePlanningGateway screen(List<Map<String, dynamic>> log) => FakePlanningGateway({
      'mark_planning_category_seen': (_) => {'seen_at': '2026-10-12T09:00:00Z'},
      'list_planning_entries': (_) => {'entries': [], 'next_cursor': null},
      'get_planning_date_nights': (_) => {'ideas_entry_id': 'bank', 'ideas_block_id': 'pk', 'has_matches': false},
      'list_planning_date_log': (_) => {'rows': log, 'next_cursor': null},
      'get_planning_entry': (p) => fakeEntryDetailJson(id: p['p_id'] as String, seedKey: 'date_nights', title: 'Sushi'),
    });
    Map<String, dynamic> logJson(String id, String start, {String? loved, String? photo}) => {
      'entry_id': id,
      'title': id == 'p1' ? 'Sushi' : 'Picnic',
      'status': 'active',
      'date_start': start,
      'date_end': null,
      'place_name': null,
      'loved': loved,
      'photo_path': photo,
    };
    Future<void> pump(WidgetTester t, FakePlanningGateway g) async {
      await t.pumpWidget(planningTestApp(
        g,
        PlanningCategoryScreen(
          relationshipId: 'r1',
          category: PlanningCategory.fromJson(fakeCategoryJson(id: 'c1', seedKey: 'date_nights', name: 'Date nights')),
        ),
        overrides: [planningClockProvider.overrideWithValue(() => today)],
      ));
      await t.pumpAndSettle();
    }

    const nudge = "How was Sushi? Add what you loved.";

    testWidgets('the nudge shows for the newest such date and opens it', (t) async {
      await pump(t, screen([logJson('p1', '2026-12-08'), logJson('p2', '2026-12-07')]));
      expect(find.text(nudge), findsOneWidget);
      expect(find.text('How was Picnic? Add what you loved.'), findsNothing, reason: 'one at a time');
      await _tapShown(t, find.text(nudge));
      expect(find.byType(PlanningEntryScreen), findsOneWidget);
    });

    testWidgets('Not now hides it for that date, on this phone', (t) async {
      await pump(t, screen([logJson('p1', '2026-12-08')]));
      await _tapShown(t, find.text('Not now'));
      expect(find.text(nudge), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('planning_loved_nudge_dismissed'), ['p1']);
    });

    testWidgets('dismissed before: no nudge', (t) async {
      SharedPreferences.setMockInitialValues({'planning_loved_nudge_dismissed': ['p1']});
      await pump(t, screen([logJson('p1', '2026-12-08')]));
      expect(find.text(nudge), findsNothing);
    });

    testWidgets('loved written or too long ago: no nudge', (t) async {
      await pump(t, screen([logJson('p1', '2026-12-08', loved: 'The walk'), logJson('p2', '2026-12-01')]));
      expect(find.textContaining('Add what you loved'), findsNothing);
    });

    testWidgets('Previous dates shows the first photo beside a date', (t) async {
      await pump(t, screen([logJson('p1', '2026-11-08', photo: 'r1/p1/a.jpg'), logJson('p2', '2026-11-01')]));
      await _tapShown(t, find.text('Previous dates'));
      expect(find.byKey(const ValueKey('date-log-photo-p1')), findsOneWidget);
      expect(find.byKey(const ValueKey('date-log-photo-p2')), findsNothing);
      expect(
        find.descendant(of: find.byKey(const ValueKey('date-log-photo-p1')), matching: find.byType(PlanningPreviewImage)),
        findsOneWidget,
      );
    });

    // Memories videos (102700): a night whose first memory is a video shows its poster.
    testWidgets('Previous dates shows a video\'s poster, never the video file', (t) async {
      await pump(t, screen([logJson('p1', '2026-11-08', photo: 'r1/p1/v.mp4')]));
      await _tapShown(t, find.text('Previous dates'));
      final img = t.widget<PlanningPreviewImage>(
          find.descendant(of: find.byKey(const ValueKey('date-log-photo-p1')), matching: find.byType(PlanningPreviewImage)));
      expect(img.path, 'r1/p1/v.jpg');
    });
  });
}
