// Planning workspace Round 6, Task 10: the pick list — private hearts, the
// match section, add, the row sheet, Insert and the flag-off list.
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/search_text_field.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

Map<String, dynamic> _pick(String id, String label,
        {bool mine = false, bool matched = false, String? matchedAt, String? note, String sort = 'm', String? by}) =>
    {
      ...fakeItemJson(id: id, text: label, sortKey: '$sort$id'),
      'created_by': by,
      'notes': note,
      'liked_by_me': mine || matched,
      'matched': matched,
      'matched_at': matched ? (matchedAt ?? DateTime.now().toUtc().toIso8601String()) : null,
    };

List<Map<String, dynamic>> _three() => [
      _pick('n1', 'Esi', matched: true),
      _pick('n2', 'Kwame', mine: true),
      _pick('n3', 'Ama'),
    ];

FakePlanningGateway _gateway({List<Map<String, dynamic>>? items, String kind = 'names', Set<String> partner = const {}}) {
  final rows = items ?? _three();
  return FakePlanningGateway({
    'get_planning_entry': (_) => fakeEntryDetailJson(seedKey: 'baby', categoryName: 'Baby', blocks: [
          fakeBlockJson(
              id: 'pk',
              type: 'pick_list',
              payload: {'title': kind == 'names' ? 'Names we like' : 'Ideas', 'kind': kind},
              items: rows),
        ]),
    'set_planning_item_like': fakeLikeHandler(matchedBy: partner),
    'save_planning_rich_item': (p) => _pick(p['p_id'] as String, (p['p_fields'] as Map)['label'] as String,
        note: (p['p_fields'] as Map)['note'] as String?),
    'delete_planning_block_item': (_) => <String, dynamic>{},
    'restore_planning_block_item': (p) => rows.firstWhere((r) => r['id'] == p['p_id']),
    'add_planning_block': (p) => fakeBlockJson(
        id: p['p_id'] as String, type: 'pick_list', payload: p['p_payload'] as Map<String, dynamic>),
  });
}

Future<FakeHaptics> _pump(WidgetTester tester, FakePlanningGateway g,
    {bool r6 = true, bool quiet = false, bool reduceMotion = false}) async {
  final haptics = FakeHaptics();
  Widget app = planningTestApp(g, _screen, workspaceR6: r6, overrides: [
    hapticsProvider.overrideWithValue(haptics),
    isQuietProvider.overrideWith((ref) => quiet),
  ]);
  if (reduceMotion) {
    app = MediaQuery(data: MediaQueryData.fromView(tester.view).copyWith(disableAnimations: true), child: app);
  }
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
  return haptics;
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pump();
}

double _dy(WidgetTester tester, String text) => tester.getTopLeft(find.text(text)).dy;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('the match section holds Esi (New); the list has Kwame (filled) and Ama (outline); no digits',
      (tester) async {
    await _pump(tester, _gateway());
    expect(find.text('You both love this'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(_dy(tester, 'Esi'), lessThan(_dy(tester, 'Kwame')));
    expect(tester.widget<IconButton>(find.byKey(const ValueKey('pick-heart-n2'))).isSelected, isTrue);
    expect(tester.widget<IconButton>(find.byKey(const ValueKey('pick-heart-n3'))).isSelected, isFalse);
    expect(find.byTooltip('Loved, only you can see this'), findsWidgets);
    expect(find.byTooltip('Love Ama'), findsOneWidget);
    final digits = find.byWidgetPredicate((w) => w is Text && RegExp(r'\d').hasMatch(w.data ?? ''));
    expect(digits, findsNothing, reason: 'no counts anywhere');
  });

  testWidgets('a heart with no match fills and nothing moves', (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    final before = _dy(tester, 'Ama') - _dy(tester, 'Kwame');
    await _tap(tester, find.byKey(const ValueKey('pick-heart-n3')));
    await tester.pumpAndSettle();
    expect(g.callsTo('set_planning_item_like').single, {'p_id': 'n3', 'p_on': true});
    expect(tester.widget<IconButton>(find.byKey(const ValueKey('pick-heart-n3'))).isSelected, isTrue);
    expect(_dy(tester, 'Ama') - _dy(tester, 'Kwame'), before, reason: 'still in the list, in place');
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a match moves the row up, says so, petals and a light tap', (tester) async {
    final g = _gateway(partner: {'n3'});
    final haptics = await _pump(tester, g);
    await _tap(tester, find.byKey(const ValueKey('pick-heart-n3')));
    expect(find.byKey(const ValueKey('petal-bloom')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('You both love Ama'), findsOneWidget);
    expect(_dy(tester, 'Ama'), lessThan(_dy(tester, 'Kwame')));
    expect(haptics.lightCount, 1);
  });

  testWidgets('no petals while quiet', (tester) async {
    await _pump(tester, _gateway(partner: {'n3'}), quiet: true);
    await _tap(tester, find.byKey(const ValueKey('pick-heart-n3')));
    expect(find.byKey(const ValueKey('petal-bloom')), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('no petals with reduce motion', (tester) async {
    await _pump(tester, _gateway(partner: {'n3'}), reduceMotion: true);
    await _tap(tester, find.byKey(const ValueKey('pick-heart-n3')));
    expect(find.byKey(const ValueKey('petal-bloom')), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('un-hearting a match moves it back with no message', (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    await _tap(tester, find.byKey(const ValueKey('pick-heart-n1')));
    await tester.pumpAndSettle();
    expect(find.text('You both love this'), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('an error reverts the heart and says so', (tester) async {
    final g = _gateway();
    g.handlers['set_planning_item_like'] =
        (_) => throw const PostgrestException(message: 'planning:not_found', code: 'P0001');
    await _pump(tester, g);
    await _tap(tester, find.byKey(const ValueKey('pick-heart-n3')));
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(find.byKey(const ValueKey('pick-heart-n3'))).isSelected, isFalse);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('add: a duplicate keeps the text; a new name is sent and the field clears', (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    final field = find.descendant(of: find.byKey(const ValueKey('pick-add')), matching: find.byType(EditableText));
    g.handlers['save_planning_rich_item'] = (_) => throw const PostgrestException(
        message: 'planning:invalid_input', code: 'P0001', hint: '{"field":"label","reason":"duplicate"}');
    await tester.ensureVisible(field);
    await tester.enterText(field, 'Esi');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text("That's already on the list."), findsOneWidget);
    expect(tester.widget<EditableText>(field).controller.text, 'Esi');

    g.handlers['save_planning_rich_item'] = (p) => _pick(p['p_id'] as String, 'Yaa');
    await tester.enterText(field, 'Yaa');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(g.callsTo('save_planning_rich_item').last['p_fields'], {'label': 'Yaa'});
    expect(tester.widget<EditableText>(field).controller.text, isEmpty);
    expect(find.text('Yaa'), findsOneWidget);
  });

  testWidgets('Only my hearts and search past 20 rows', (tester) async {
    final rows = [
      _pick('n1', 'Esi', matched: true),
      _pick('n2', 'Kwame', mine: true),
      for (var i = 3; i <= 21; i++) _pick('n$i', 'Name $i'),
    ];
    await _pump(tester, _gateway(items: rows));
    expect(find.byType(SearchFormField), findsOneWidget);
    await _tap(tester, find.text('Only my hearts'));
    await tester.pumpAndSettle();
    expect(find.text('Name 3'), findsNothing);
    expect(find.text('Kwame'), findsOneWidget);
    await _tap(tester, find.text('Only my hearts'));
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: find.byType(SearchFormField), matching: find.byType(EditableText)), 'kwa');
    await tester.pumpAndSettle();
    expect(find.text('Esi'), findsNothing);
    expect(find.text('Kwame'), findsOneWidget);
  });

  testWidgets('ideas: its own heading, field and privacy note', (tester) async {
    await _pump(tester, _gateway(kind: 'ideas'));
    expect(find.text('You both liked this'), findsOneWidget);
    expect(find.text('Add an idea'), findsOneWidget);
    expect(find.text('Your likes are private. An idea shows as liked only when you both like it.'), findsOneWidget);
  });

  testWidgets('row sheet: names show no adder; Save sends label and note; Delete has Undo', (tester) async {
    final g = _gateway(items: [_pick('n3', 'Ama', by: 'u-b')]);
    await _pump(tester, g);
    await _tap(tester, find.text('Ama'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Added by'), findsNothing, reason: 'owner ruling: names hide the adder');
    await tester.enterText(
        find.descendant(of: find.byKey(const ValueKey('pick-sheet-note')), matching: find.byType(EditableText)),
        'Born on Saturday');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(g.callsTo('save_planning_rich_item').single['p_fields'], {'label': 'Ama', 'note': 'Born on Saturday'});

    await _tap(tester, find.text('Ama'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Delete'));
    await tester.pumpAndSettle();
    expect(g.callsTo('delete_planning_block_item').single['p_id'], 'n3');
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(g.callsTo('restore_planning_block_item').single['p_id'], 'n3');
  });

  testWidgets('row sheet: ideas say who added them', (tester) async {
    await _pump(tester, _gateway(kind: 'ideas', items: [_pick('i1', 'Picnic', by: 'u-b')]));
    await _tap(tester, find.text('Picnic'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Added by Kofi'), findsOneWidget);
  });

  testWidgets('Insert: "Heart privately" → Names adds a names list', (tester) async {
    final g = _gateway(items: const []);
    await _pump(tester, g);
    await tester.tap(find.text('Insert'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Heart privately'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Names'));
    await tester.pumpAndSettle();
    expect(g.callsTo('add_planning_block').single['p_payload'], {'title': 'Names we like', 'kind': 'names'});
  });

  testWidgets('Insert with R6 off: no "Heart privately"', (tester) async {
    await _pump(tester, _gateway(items: const []), r6: false);
    await tester.tap(find.text('Insert'));
    await tester.pumpAndSettle();
    expect(find.text('Heart privately'), findsNothing);
  });

  testWidgets('R6 off: plain labels, no hearts, no add field', (tester) async {
    await _pump(tester, _gateway(), r6: false);
    expect(find.text('Esi'), findsOneWidget);
    expect(find.text('Ama'), findsOneWidget);
    expect(find.byKey(const ValueKey('pick-heart-n3')), findsNothing);
    expect(find.byKey(const ValueKey('pick-add')), findsNothing);
    expect(find.text('You both love this'), findsNothing);
  });

  testWidgets('200% text, RTL: hearts visible, sheet Save visible', (tester) async {
    final g = _gateway();
    await tester.pumpWidget(MediaQuery(
      data: MediaQueryData.fromView(tester.view).copyWith(textScaler: const TextScaler.linear(2)),
      child: Directionality(textDirection: TextDirection.rtl, child: planningTestApp(g, _screen)),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(const ValueKey('pick-heart-n3')));
    expect(find.byKey(const ValueKey('pick-heart-n3')), findsOneWidget);
    await _tap(tester, find.text('Ama'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save'));
    expect(find.text('Save'), findsOneWidget);
    expect(find.byType(AppTextFormField), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
