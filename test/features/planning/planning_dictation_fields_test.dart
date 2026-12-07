// Dictation (plan 2026-12-03, Task 12): the mic in Planning's sheet fields.
// A mic in New plan's title, a checklist item, a table text cell, an
// expense's "What for" and a contribution's note; none in numbers, money,
// labels chosen once, links or place search (Decision 2).
import 'dart:io';

import 'package:attune/core/dictation/widgets/dictation_mic_button.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/screens/planning_category_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/dictation/support/dictation_test_overrides.dart';
import '../../core/dictation/support/fake_dictation_service.dart';
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

Finder _field(String label) => find.widgetWithText(AppTextFormField, label);

Finder _micIn(String label) =>
    find.descendant(of: _field(label), matching: find.byType(DictationMicButton));

FakePlanningGateway _entry(List<Map<String, dynamic>> blocks) =>
    FakePlanningGateway({'get_planning_entry': (_) => fakeEntryDetailJson(blocks: blocks)});

Map<String, dynamic> get _checklist =>
    fakeBlockJson(id: 'c', payload: {'title': 'Packing'}, items: [fakeItemJson(id: 'i1', text: 'Tomatoes')]);

Map<String, dynamic> get _table => fakeBlockJson(id: 't', type: 'table', payload: {
      'title': 'Itinerary',
      'columns': [
        {'key': 'c0', 'label': 'Day', 'type': 'text'},
        {'key': 'c1', 'label': 'Cost', 'type': 'money'},
        {'key': 'c2', 'label': 'People', 'type': 'number'},
      ],
    }, items: [
      {...fakeItemJson(id: 'r1'), 'cells': {'c0': 'Mon'}},
    ]);

Map<String, dynamic> get _progress => {
      ...fakeBlockJson(id: 'p', type: 'progress', payload: {'mode': 'numeric', 'unit': 'money'}),
      'computed': {'mode': 'numeric', 'current': 0},
    };

PlanningCategory _cat() =>
    PlanningCategory.fromJson(fakeCategoryJson(id: 'c1', seedKey: 'trips', name: 'Trips', entryCount: 0));

FakePlanningGateway _categoryGateway() => FakePlanningGateway({
      'mark_planning_category_seen': (_) => {'seen_at': '2026-10-12T09:00:00Z'},
      'list_planning_entries': (p) => {'entries': [], 'next_cursor': null},
    });

Future<FakeDictationService> _openEntry(WidgetTester tester, FakePlanningGateway g, {bool flag = true}) async {
  final fake = FakeDictationService();
  await tester.pumpWidget(planningTestApp(g, _screen, overrides: dictationTestOverrides(fake, flag: flag)));
  await tester.pumpAndSettle();
  return fake;
}

void main() {
  group('a mic in', () {
    testWidgets('New plan title', (tester) async {
      final fake = FakeDictationService();
      await tester.pumpWidget(planningTestApp(_categoryGateway(),
          PlanningCategoryScreen(relationshipId: 'r1', category: _cat()),
          overrides: dictationTestOverrides(fake)));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('New plan'));
      await tester.pumpAndSettle();
      expect(_micIn('Title'), findsOneWidget);
      expect(tester.getSize(_micIn('Title')), const Size(48, 48));
    });

    testWidgets('a checklist item (and none in its Section)', (tester) async {
      await _openEntry(tester, _entry([_checklist]));
      await tester.tap(find.text('Tomatoes'));
      await tester.pumpAndSettle();
      expect(_micIn('Item'), findsOneWidget);
      expect(_micIn('Section (optional)'), findsNothing);
    });

    testWidgets('a table text cell (and none in a money or number cell, or the column names)', (tester) async {
      await _openEntry(tester, _entry([_table]));
      await tester.tap(find.text('Mon'));
      await tester.pumpAndSettle();
      expect(_micIn('Day'), findsOneWidget);
      expect(tester.getSize(_field('Day')).height, greaterThanOrEqualTo(48),
          reason: 'the compact cell grows to hold the 48dp mic');
      expect(_micIn('Cost'), findsNothing);
      expect(_micIn('People'), findsNothing);
      // Final review minor 2: the stacked cells line up with the text cell.
      expect(tester.getSize(_field('Cost')).height, tester.getSize(_field('Day')).height);
      expect(tester.getSize(_field('People')).height, tester.getSize(_field('Day')).height);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      await tester.tap(find.byTooltip('Edit columns'));
      await tester.pumpAndSettle();
      expect(find.descendant(of: find.byType(BottomSheet), matching: find.byType(DictationMicButton)), findsNothing,
          reason: 'column names are labels chosen once');
    });

    testWidgets("an expense's What for (and none in Amount)", (tester) async {
      await _openEntry(tester, _entry([fakeBlockJson(id: 'x', type: 'expenses')]));
      await tester.tap(find.text('Add expense'));
      await tester.pumpAndSettle();
      expect(_micIn('What for'), findsOneWidget);
      expect(_micIn('Amount'), findsNothing);
      expect(tester.getSize(_field('What for')).height, tester.getSize(_field('Amount')).height,
          reason: 'What for and Amount line up at 48');
    });

    testWidgets("a contribution's Note (and none in its Amount)", (tester) async {
      await _openEntry(tester, _entry([_progress]));
      await tester.tap(find.byKey(const ValueKey('goal-add')));
      await tester.pumpAndSettle();
      expect(_micIn('Note (optional)'), findsOneWidget);
      expect(_micIn('Amount'), findsNothing);
    });
  });

  test('no mic in: Budget, Link address, place search, Category name, share, Section, number/money, column names',
      () {
    // Every `dictation: true` in Planning is one of the fields chosen to
    // have a mic; the excluded fields' files have none at all.
    final counts = <String, int>{};
    for (final f in Directory('lib/features/planning').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final n = RegExp(r'dictation:\s*true').allMatches(f.readAsStringSync()).length;
      if (n > 0) counts[f.path.split('/').last] = n;
    }
    expect(counts, {
      'planning_new_plan_sheet.dart': 1, // New plan title
      'planning_item_details_sheet.dart': 2, // the item details sheet's Item and Notes
      'table_block_view.dart': 1, // text cells only
      'expenses_block_view.dart': 1, // What for
      'planning_shop_screen.dart': 1, // the shop view's Add item
      'checklist_block_view.dart': 1, // a checklist's Add item (owner 2026-12-07)
      'progress_block_view.dart': 1, // Note (optional)
      'wish_editor_sheet.dart': 2, // a wish's or idea's Name and Size, colour or notes
      'goal_checkin_sheet.dart': 1, // a goal's weekly check-in line (Round 5)
    });
    for (final file in [
      'budget_block_view.dart',
      'category_editor_sheet.dart',
      'place_block_view.dart',
      'planning_ui.dart', // askPlanningText: link addresses
    ]) {
      expect(counts.containsKey(file), isFalse, reason: file);
    }
  });

  testWidgets('dictating a checklist item, then Save, saves it', (tester) async {
    final g = _entry([_checklist]);
    g.handlers['update_planning_block_item'] =
        (p) => fakeItemJson(id: 'i1', text: p['p_text'] as String, version: 2);
    final fake = await _openEntry(tester, g);
    await tester.tap(find.text('Tomatoes'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('Item'), '');
    await tester.pump();
    await tester.tap(_micIn('Item'));
    await tester.pump();
    await tester.pump();
    fake.emitStarted();
    await tester.pump();
    fake.emitWords('oat milk');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(g.callsTo('update_planning_block_item').single['p_text'], 'Oat milk');
    expect(fake.cancelCalls, 1, reason: 'the mic stopped when Save was touched');
  });

  testWidgets('dictating a table text cell, then Save, saves it', (tester) async {
    final g = _entry([_table]);
    g.handlers['save_planning_rich_item'] =
        (p) => {...fakeItemJson(id: 'r1'), 'cells': (p['p_fields'] as Map)['cells']};
    final fake = await _openEntry(tester, g);
    await tester.tap(find.text('Mon'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('Day'), 'Mon');
    await tester.pump();
    await tester.tap(_micIn('Day'));
    await tester.pump();
    await tester.pump();
    fake.emitStarted();
    await tester.pump();
    fake.emitWords('and Tuesday');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    final cells = (g.callsTo('save_planning_rich_item').single['p_fields'] as Map)['cells'] as Map;
    expect(cells['c0'], 'Mon and Tuesday');
  });

  // Final review minor 1: a screen reader's double-tap on Save (a semantics
  // tap, no pointer, focus doesn't move) keeps the words heard first.
  group('a screen-reader Save keeps the words heard', () {
    Future<void> dictate(WidgetTester tester, FakeDictationService fake, String label, String words) async {
      await tester.tap(_micIn(label));
      await tester.pump();
      await tester.pump();
      fake.emitStarted();
      await tester.pump();
      fake.emitWords(words);
      await tester.pump();
    }

    Future<void> screenReaderTap(WidgetTester tester, String label) async {
      tester.semantics.tap(find.semantics.byLabel(label));
      await tester.pumpAndSettle();
    }

    testWidgets('New plan title', (tester) async {
      final handle = tester.ensureSemantics();
      final g = _categoryGateway();
      g.handlers['create_planning_entry'] = (p) => fakeEntryDetailJson(id: p['p_id'] as String);
      final fake = FakeDictationService();
      await tester.pumpWidget(planningTestApp(g, PlanningCategoryScreen(relationshipId: 'r1', category: _cat()),
          overrides: dictationTestOverrides(fake)));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('New plan'));
      await tester.pumpAndSettle();
      await dictate(tester, fake, 'Title', 'weekend away');
      await screenReaderTap(tester, 'Next');
      // Trips asks its dates next (2026-12-06): skipped, the title still holds.
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(g.callsTo('create_planning_entry').single['p_title'], 'Weekend away');
      handle.dispose();
    });

    testWidgets('a checklist item', (tester) async {
      final handle = tester.ensureSemantics();
      final g = _entry([_checklist]);
      g.handlers['update_planning_block_item'] =
          (p) => fakeItemJson(id: 'i1', text: p['p_text'] as String, version: 2);
      final fake = await _openEntry(tester, g);
      await tester.tap(find.text('Tomatoes'));
      await tester.pumpAndSettle();
      await dictate(tester, fake, 'Item', 'and basil');
      await screenReaderTap(tester, 'Save');
      expect(g.callsTo('update_planning_block_item').single['p_text'], 'Tomatoes and basil');
      handle.dispose();
    });

    testWidgets('a table text cell', (tester) async {
      final handle = tester.ensureSemantics();
      final g = _entry([_table]);
      g.handlers['save_planning_rich_item'] =
          (p) => {...fakeItemJson(id: 'r1'), 'cells': (p['p_fields'] as Map)['cells']};
      final fake = await _openEntry(tester, g);
      await tester.tap(find.text('Mon'));
      await tester.pumpAndSettle();
      await dictate(tester, fake, 'Day', 'and Tuesday');
      await screenReaderTap(tester, 'Save');
      final cells = (g.callsTo('save_planning_rich_item').single['p_fields'] as Map)['cells'] as Map;
      expect(cells['c0'], 'Mon and Tuesday');
      handle.dispose();
    });

    testWidgets("an expense's What for", (tester) async {
      final handle = tester.ensureSemantics();
      final g = _entry([fakeBlockJson(id: 'x', type: 'expenses')]);
      g.handlers['save_planning_rich_item'] = (p) => fakeItemJson(id: p['p_id'] as String);
      final fake = await _openEntry(tester, g);
      await tester.tap(find.text('Add expense'));
      await tester.pumpAndSettle();
      await tester.enterText(_field('Amount'), '12.50');
      await tester.pump();
      await dictate(tester, fake, 'What for', 'taxi');
      await screenReaderTap(tester, 'Save');
      expect((g.callsTo('save_planning_rich_item').single['p_fields'] as Map)['label'], 'Taxi');
      handle.dispose();
    });

    testWidgets("a contribution's Note", (tester) async {
      final handle = tester.ensureSemantics();
      final g = _entry([_progress]);
      g.handlers['save_planning_rich_item'] = (p) => {...fakeItemJson(id: p['p_id'] as String), 'amount_minor': 2550};
      final fake = await _openEntry(tester, g);
      await tester.tap(find.byKey(const ValueKey('goal-add')));
      await tester.pumpAndSettle();
      await tester.enterText(_field('Amount'), '25.50');
      await tester.pump();
      await dictate(tester, fake, 'Note (optional)', 'birthday money');
      await screenReaderTap(tester, 'Add');
      expect((g.callsTo('save_planning_rich_item').single['p_fields'] as Map)['label'], 'Birthday money');
      handle.dispose();
    });
  });

  testWidgets('flag off: the table row editor keeps its compact cells, all one height', (tester) async {
    await _openEntry(tester, _entry([_table]), flag: false);
    await tester.tap(find.text('Mon'));
    await tester.pumpAndSettle();
    final day = tester.getSize(_field('Day')).height;
    expect(tester.getSize(_field('Cost')).height, day);
    expect(tester.getSize(_field('People')).height, day);
  });

  testWidgets('flag off: no mic anywhere', (tester) async {
    await _openEntry(tester, _entry([_checklist]), flag: false);
    await tester.tap(find.text('Tomatoes'));
    await tester.pumpAndSettle();
    expect(find.byType(DictationMicButton), findsNothing, reason: 'none on the page or in the sheet');
  });
}
