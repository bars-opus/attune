import 'dart:async';
import 'dart:convert';

import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_home_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_todos_screen.dart';
import 'package:attune/features/planning/presentation/widgets/planning_todo_row.dart';
import 'package:attune/features/planning/presentation/widgets/planning_item_details_sheet.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:flutter/cupertino.dart' show CupertinoDatePicker;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'planning_todos_test.dart' show todoJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

final _now = DateTime.now();
final _today = DateTime(_now.year, _now.month, _now.day);
String _ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
final _soon = _today.add(const Duration(days: 2));

/// A to-dos server: the list, the plan read (where the item's section
/// lives) and the checklist's item update, applied to the list as the
/// server would (a row with no owner, no date and not in the To-dos
/// category stops being a to-do).
class _Server {
  _Server({List<Map<String, dynamic>>? rows})
    : rows =
          rows ??
          [
            todoJson(
              'mine',
              text: 'Book flights',
              assignedTo: 'u-a',
              due: _ymd(_soon),
              entryId: 'e1',
              entryTitle: 'Lisbon',
            ),
            todoJson(
              'shared',
              text: 'Buy a gift',
              due: _ymd(_soon),
              entryId: 'e2',
              entryTitle: 'Birthday',
            ),
          ];

  final List<Map<String, dynamic>> rows;

  /// While set, the plan read / the list read wait for it (a slow network).
  Completer<void>? entryGate;
  Completer<void>? listGate;

  /// Each item's section in its plan.
  final sections = <String, String?>{'mine': 'Before we go', 'shared': null};

  late final g = FakePlanningGateway({
    'get_planning_home':
        (_) => {
          'categories': [
            fakeCategoryJson(
              id: 'c1',
              seedKey: 'trips',
              name: 'Trips',
              icon: 'plane',
              color: 'teal',
            ),
          ],
        },
    'list_planning_recent': (_) => {'entries': const [], 'next_cursor': null},
    'list_planning_todos': (_) async {
      final gate = listGate;
      if (gate != null) await gate.future;
      return {
        'members': [
          {'id': 'u-a', 'display_name': 'Ama Mensah'},
          {'id': 'u-b', 'display_name': 'Kofi Mensah'},
        ],
        'todos': [...rows],
        'truncated': false,
      };
    },
    'get_planning_entry': (p) async {
      final gate = entryGate;
      if (gate != null) await gate.future;
      final id = p['p_id'] as String;
      return fakeEntryDetailJson(
        id: id,
        blocks: [
          fakeBlockJson(
            id: 'b-$id',
            items: [
              for (final r in rows)
                if (r['entry_id'] == id)
                  {
                    ...fakeItemJson(
                      id: r['id'] as String,
                      text: r['text'] as String,
                      section: sections[r['id']],
                      assignedTo: r['assigned_to'] as String?,
                      version: r['version'] as int,
                    ),
                    'due_date': r['due_date'],
                  },
            ],
          ),
        ],
      );
    },
    'update_planning_block_item': (p) {
      final r = rows.firstWhere((r) => r['id'] == p['p_id']);
      if (p['p_version'] != r['version']) {
        throw PostgrestException(
          message: 'planning:stale_version',
          code: 'P0001',
          hint: jsonEncode({
            'current': fakeItemJson(
              id: r['id'] as String,
              version: r['version'] as int,
            ),
          }),
        );
      }
      r['assigned_to'] = p['p_assigned_to'];
      r['due_date'] = p['p_due_date'];
      r['version'] = (r['version'] as int) + 1;
      if (r['assigned_to'] == null && r['due_date'] == null) rows.remove(r);
      return {
        ...fakeItemJson(
          id: r['id'] as String,
          text: p['p_text'] as String,
          section: p['p_section'] as String?,
          assignedTo: p['p_assigned_to'] as String?,
          version: r['version'] as int,
        ),
        'due_date': p['p_due_date'],
      };
    },
    'set_planning_block_item_checked': (p) {
      rows.removeWhere((r) => r['id'] == p['p_id']);
      return fakeItemJson(
        id: p['p_id'] as String,
        checkedAt: '2026-12-03T09:00:00Z',
      );
    },
  });

  /// A partner's edit the list hasn't seen yet.
  void partnerEdits(String id) {
    final r = rows.firstWhere((r) => r['id'] == id);
    r['version'] = (r['version'] as int) + 1;
  }
}

Widget _screen(_Server s, {double textScale = 1}) => MediaQuery(
  data: MediaQueryData(
    size: const Size(400, 800),
    textScaler: TextScaler.linear(textScale),
  ),
  child: planningTestApp(
    s.g,
    const PlanningTodosScreen(relationshipId: 'r1'),
    coupleName: 'The Mensahs',
  ),
);

Widget _home(_Server s) => planningTestApp(
  s.g,
  const PlanningHomeScreen(relationshipId: 'r1'),
  coupleName: 'The Mensahs',
);

/// A phone-sized test view (400 x 800), matching [_screen]'s MediaQuery,
/// so the wheel's sheet has a phone's room.
void _phone(WidgetTester t) {
  t.view.physicalSize = const Size(1200, 2400);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
}

Future<void> _menu(WidgetTester t, String text) async {
  await t.longPress(find.text(text));
  await t.pumpAndSettle();
}

/// The wheel sheet's Done (the To-dos screen has a Done tab too).
final _sheetDone = find.descendant(
  of: find.byType(BottomSheet),
  matching: find.text('Done'),
);

Map<String, dynamic> _update(_Server s) =>
    s.g.callsTo('update_planning_block_item').single;

void main() {
  testWidgets(
    'long-press a to-do: Open plan, Change due date, No due date, Assign to',
    (t) async {
      final s = _Server();
      await t.pumpWidget(_screen(s));
      await t.pumpAndSettle();
      await _menu(t, 'Book flights');
      expect(find.text('Open plan'), findsOneWidget);
      expect(find.text('Change due date'), findsOneWidget);
      expect(find.text('No due date'), findsOneWidget);
      expect(find.text('Assign to'), findsOneWidget);
      expect(
        find.text('Delete'),
        findsNothing,
        reason: 'no delete from the list',
      );
    },
  );

  testWidgets('Open plan opens it', (t) async {
    final s = _Server();
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    await _menu(t, 'Book flights');
    await t.tap(find.text('Open plan'));
    await t.pumpAndSettle();
    expect(find.byType(PlanningEntryScreen), findsOneWidget);
  });

  testWidgets(
    'Assign to: partner by first name, Me, No one; the choice saves and keeps the section',
    (t) async {
      final s = _Server();
      await t.pumpWidget(_screen(s));
      await t.pumpAndSettle();
      await _menu(t, 'Book flights');
      await t.tap(find.text('Assign to'));
      await t.pumpAndSettle();
      expect(find.text('Kofi'), findsOneWidget);
      expect(find.text('Me'), findsOneWidget);
      expect(find.text('No one'), findsOneWidget);
      await t.tap(find.text('Kofi'));
      await t.pumpAndSettle();
      expect(_update(s), {
        'p_id': 'mine',
        'p_version': 1,
        'p_text': 'Book flights',
        'p_section': 'Before we go',
        'p_assigned_to': 'u-b',
        'p_due_date': _ymd(_soon),
        'p_details': <String, dynamic>{}, // Round 1: details unchanged
      });
      expect(
        find.text('Book flights'),
        findsNothing,
        reason: "Kofi's now: it leaves Mine",
      );
    },
  );

  testWidgets('Assign to No one sends no owner and keeps the date', (t) async {
    final s = _Server();
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    await _menu(t, 'Book flights');
    await t.tap(find.text('Assign to'));
    await t.pumpAndSettle();
    await t.tap(find.text('No one'));
    await t.pumpAndSettle();
    expect(_update(s)['p_assigned_to'], isNull);
    expect(_update(s)['p_due_date'], _ymd(_soon));
    expect(
      find.text(
        MyDateFormat.join([MyDateFormat.toDateShort(_soon), 'The Mensahs']),
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('Assign to Me from the couple', (t) async {
    final s = _Server();
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    await _menu(t, 'Buy a gift');
    await t.tap(find.text('Assign to'));
    await t.pumpAndSettle();
    await t.tap(find.text('Me'));
    await t.pumpAndSettle();
    expect(_update(s)['p_assigned_to'], 'u-a');
    expect(_update(s)['p_section'], isNull, reason: 'it had no section');
  });

  testWidgets('No due date clears the date and keeps the owner and section', (
    t,
  ) async {
    final s = _Server();
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    await _menu(t, 'Book flights');
    await t.tap(find.text('No due date'));
    await t.pumpAndSettle();
    expect(_update(s)['p_due_date'], isNull);
    expect(_update(s)['p_assigned_to'], 'u-a');
    expect(_update(s)['p_section'], 'Before we go');
    expect(find.text('You'), findsOneWidget, reason: 'still mine, now undated');
  });

  testWidgets('a to-do that stops qualifying leaves the list calmly', (
    t,
  ) async {
    final s = _Server();
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    await _menu(t, 'Buy a gift');
    await t.tap(find.text('No due date'));
    await t.pumpAndSettle();
    expect(find.text('Buy a gift'), findsNothing);
    expect(
      find.byType(SnackBar),
      findsNothing,
      reason: 'no error: it simply leaves',
    );
  });

  testWidgets('Change due date uses the wheel and saves the day it shows', (
    t,
  ) async {
    _phone(t);
    final s = _Server();
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    await _menu(t, 'Book flights');
    await t.tap(find.text('Change due date'));
    await t.pumpAndSettle();
    final picked = _today.add(const Duration(days: 9));
    t
        .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
        .onDateTimeChanged(picked);
    await t.pump();
    await t.tap(_sheetDone);
    await t.pumpAndSettle();
    expect(_update(s)['p_due_date'], _ymd(picked));
    expect(_update(s)['p_assigned_to'], 'u-a');
    expect(_update(s)['p_section'], 'Before we go');
  });

  testWidgets('Change due date closed without turning saves nothing', (
    t,
  ) async {
    _phone(t);
    final s = _Server();
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    await _menu(t, 'Book flights');
    await t.tap(find.text('Change due date'));
    await t.pumpAndSettle();
    await t.tapAt(const Offset(20, 20));
    await t.pumpAndSettle();
    expect(s.g.callsTo('update_planning_block_item'), isEmpty);
  });

  testWidgets('the wheel turned, then put away: nothing saves', (t) async {
    _phone(t);
    final s = _Server();
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    await _menu(t, 'Book flights');
    await t.tap(find.text('Change due date'));
    await t.pumpAndSettle();
    t
        .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
        .onDateTimeChanged(_today.add(const Duration(days: 9)));
    await t.pump();
    await t.tapAt(const Offset(20, 20));
    await t.pumpAndSettle();
    expect(s.g.callsTo('update_planning_block_item'), isEmpty);
  });

  testWidgets(
    'an undated to-do: the wheel put away saves nothing (not today)',
    (t) async {
      _phone(t);
      final s = _Server(
        rows: [
          todoJson(
            'undated',
            text: 'Sort the visas',
            assignedTo: 'u-a',
            entryId: 'e1',
          ),
        ],
      );
      await t.pumpWidget(_screen(s));
      await t.pumpAndSettle();
      await _menu(t, 'Sort the visas');
      expect(find.text('No due date'), findsNothing, reason: 'it has none');
      await t.tap(find.text('Change due date'));
      await t.pumpAndSettle();
      await t.tapAt(const Offset(20, 20));
      await t.pumpAndSettle();
      expect(s.g.callsTo('update_planning_block_item'), isEmpty);
      // Done on the day it opens on saves that day.
      await _menu(t, 'Sort the visas');
      await t.tap(find.text('Change due date'));
      await t.pumpAndSettle();
      await t.tap(_sheetDone);
      await t.pumpAndSettle();
      expect(_update(s)['p_due_date'], _ymd(_today));
    },
  );

  testWidgets('a screen reader confirms the date with Done', (t) async {
    _phone(t);
    final semantics = t.ensureSemantics();
    final s = _Server();
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    final node = t.getSemantics(find.text('Book flights'));
    final id = node.getSemanticsData().customSemanticsActionIds!.firstWhere(
      (id) => CustomSemanticsAction.getAction(id)?.label == 'Change due date',
    );
    t.binding.pipelineOwner.semanticsOwner!.performAction(
      node.id,
      SemanticsAction.customAction,
      id,
    );
    await t.pumpAndSettle();
    t
        .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
        .onDateTimeChanged(_today.add(const Duration(days: 4)));
    await t.pump();
    final done = t.getSemantics(_sheetDone);
    t.binding.pipelineOwner.semanticsOwner!.performAction(
      done.id,
      SemanticsAction.tap,
    );
    await t.pumpAndSettle();
    expect(_update(s)['p_due_date'], _ymd(_today.add(const Duration(days: 4))));
    semantics.dispose();
  });

  testWidgets('two quick edits both save: no false conflict', (t) async {
    final s = _Server();
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    // The refetch after each save is slow; the row must already be current.
    s.listGate = Completer<void>();
    await _menu(t, 'Book flights');
    await t.tap(find.text('No due date'));
    await t.pumpAndSettle();
    await _menu(t, 'Book flights');
    await t.tap(find.text('Assign to'));
    await t.pumpAndSettle();
    await t.tap(find.text('No one'));
    await t.pumpAndSettle();
    final updates = s.g.callsTo('update_planning_block_item');
    expect(updates, hasLength(2));
    expect(updates.last['p_version'], 2);
    expect(updates.last['p_due_date'], isNull, reason: 'the first edit stands');
    expect(
      find.text('Your partner just changed this item. Showing theirs.'),
      findsNothing,
    );
    s.listGate!.complete();
    await t.pumpAndSettle();
  });

  testWidgets('a second edit while the first is in flight is ignored', (
    t,
  ) async {
    final s = _Server();
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    s.entryGate = Completer<void>();
    await _menu(t, 'Book flights');
    await t.tap(find.text('No due date'));
    await t.pumpAndSettle();
    await _menu(t, 'Book flights');
    await t.tap(find.text('Assign to'));
    await t.pumpAndSettle();
    await t.tap(find.text('Kofi'));
    await t.pumpAndSettle();
    s.entryGate!.complete();
    await t.pumpAndSettle();
    expect(s.g.callsTo('get_planning_entry'), hasLength(1));
    expect(_update(s)['p_due_date'], isNull);
    expect(_update(s)['p_assigned_to'], 'u-a');
  });

  testWidgets(
    'a partner changed it first: the calm conflict line, then the list refreshes',
    (t) async {
      final s = _Server();
      await t.pumpWidget(_screen(s));
      await t.pumpAndSettle();
      s.partnerEdits('mine');
      final reads = s.g.callsTo('list_planning_todos').length;
      await _menu(t, 'Book flights');
      await t.tap(find.text('No due date'));
      await t.pumpAndSettle();
      expect(
        find.text('Your partner just changed this item. Showing theirs.'),
        findsOneWidget,
      );
      expect(s.g.callsTo('list_planning_todos').length, greaterThan(reads));
      expect(
        s.g.callsTo('update_planning_block_item'),
        isEmpty,
        reason: 'the plan read already shows the newer version: no write',
      );
    },
  );

  testWidgets('a bill offers only Open plan', (t) async {
    final s = _Server(
      rows: [
        todoJson(
          'bill',
          text: 'Water',
          kind: 'bill',
          due: _ymd(_soon),
          entryId: 'e3',
          entryTitle: 'House',
        ),
      ],
    );
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    await _menu(t, 'Water');
    expect(find.text('Open plan'), findsOneWidget);
    expect(find.text('Change due date'), findsNothing);
    expect(find.text('Assign to'), findsNothing);
  });

  testWidgets('screen readers get the same actions on a to-do', (t) async {
    final semantics = t.ensureSemantics();
    final s = _Server();
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    final node = t.getSemantics(find.text('Book flights'));
    final labels = [
      for (final id
          in node.getSemanticsData().customSemanticsActionIds ?? const <int>[])
        CustomSemanticsAction.getAction(id)?.label,
    ];
    expect(
      labels,
      containsAll(['Open plan', 'Change due date', 'No due date', 'Assign to']),
    );
    semantics.dispose();
  });

  testWidgets('at 200% text the menu and the assign sheet fit', (t) async {
    final s = _Server();
    await t.pumpWidget(_screen(s, textScale: 2));
    await t.pumpAndSettle();
    await _menu(t, 'Book flights');
    expect(t.takeException(), isNull);
    expect(find.text('Assign to'), findsOneWidget);
    await t.tap(find.text('Assign to'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.text('No one'), findsOneWidget);
  });

  testWidgets('the tick box still ticks and a tap still opens', (t) async {
    final s = _Server();
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    await t.tap(find.text('Buy a gift'));
    await t.pumpAndSettle();
    expect(find.byType(PlanningEntryScreen), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    final row = find.ancestor(
      of: find.text('Book flights'),
      matching: find.byType(PlanningTodoRow),
    );
    await t.tap(find.descendant(of: row, matching: find.byType(Checkbox)));
    await t.pumpAndSettle();
    expect(
      s.g.callsTo('set_planning_block_item_checked').single['p_id'],
      'mine',
    );
  });

  testWidgets("the home card's rows have the same menu", (t) async {
    final s = _Server();
    await t.pumpWidget(_home(s));
    await t.pumpAndSettle();
    await _menu(t, 'Book flights');
    expect(find.text('Open plan'), findsOneWidget);
    await t.tap(find.text('Assign to'));
    await t.pumpAndSettle();
    await t.tap(find.text('Kofi'));
    await t.pumpAndSettle();
    expect(_update(s)['p_assigned_to'], 'u-b');
    expect(_update(s)['p_section'], 'Before we go');
  });

  testWidgets('Edit details opens the shared details sheet and saves its details', (t) async {
    _phone(t);
    final s = _Server();
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    await _menu(t, 'Book flights');
    await t.tap(find.text('Edit details'));
    await t.pumpAndSettle();
    expect(find.byType(PlanningItemDetailsSheet), findsOneWidget);
    // Notes are named by their card's title; the field shows its hint.
    final notes = find.widgetWithText(TextField, 'Anything worth remembering');
    await t.ensureVisible(notes);
    await t.enterText(notes, 'Window seats');
    await t.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('Save')));
    await t.pumpAndSettle();
    final u = _update(s);
    expect(u['p_id'], 'mine');
    expect(u['p_version'], 1);
    expect(u['p_section'], 'Before we go', reason: 'the section read from its plan is kept');
    expect(u['p_details'], {'notes': 'Window seats'});
  });

  testWidgets('Edit details is not offered with the round off', (t) async {
    final s = _Server();
    await t.pumpWidget(MediaQuery(
      data: const MediaQueryData(size: Size(400, 800)),
      child: planningTestApp(s.g, const PlanningTodosScreen(relationshipId: 'r1'), workspaceR1: false),
    ));
    await t.pumpAndSettle();
    await _menu(t, 'Book flights');
    expect(find.text('Edit details'), findsNothing);
    expect(find.text('Change due date'), findsOneWidget);
  });

  testWidgets('a To-dos row shows the meta line and answers an ask', (t) async {
    final row = {
      ...fakeItemJson(id: 'ask', text: 'Call the plumber', assignedTo: 'u-a', version: 3),
      ...todoJson('ask', text: 'Call the plumber', assignedTo: 'u-a', due: _ymd(_soon), entryId: 'e1', entryTitle: 'Home'),
      'version': 3,
      'asked_by': 'u-b',
      'ask_state': 'pending',
      'notes': 'after 5',
      'quantity': 2,
    };
    final s = _Server(rows: [row]);
    s.g.handlers['answer_planning_item_ask'] = (p) => {
          ...fakeItemJson(id: 'ask', text: 'Call the plumber', assignedTo: 'u-a', version: 4),
          'due_date': _ymd(_soon),
        };
    await t.pumpWidget(_screen(s));
    await t.pumpAndSettle();
    expect(find.text('2 × Call the plumber'), findsOneWidget);
    expect(find.text('Kofi asked you'), findsOneWidget);
    expect(find.byIcon(Icons.notes_rounded), findsOneWidget);
    await t.tap(find.text('Accept'));
    await t.pumpAndSettle();
    final a = s.g.callsTo('answer_planning_item_ask').single;
    expect(a['p_id'], 'ask');
    expect(a['p_version'], 3);
    expect(a['p_accept'], isTrue);
  });
}

