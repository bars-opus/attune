// Contacts phase 3: a table's Contact column (the chip, its actions, adding
// into an empty cell, the row editor, the column type chooser) and a contact
// on a to-do / checklist item (the details sheet row, the call button).
import 'package:attune/core/contacts/contact_card.dart';
import 'package:attune/core/contacts/contact_picker.dart';
import 'package:attune/core/ui/glass/glass_select.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_item_details.dart';
import 'package:attune/features/planning/domain/planning_table_counts.dart';
import 'package:attune/features/planning/presentation/planning_contact_share.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/planning_item_details_sheet.dart';
import 'package:attune/features/planning/presentation/widgets/planning_todo_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'planning_todos_test.dart' show todoJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

const _ama = {
  'name': 'Ama Boateng',
  'role': 'Florist',
  'phones': ['+233 20 765 4321'],
  'emails': ['ama@flowers.example'],
};
const _amaCard = ContactCard(
  name: 'Ama Boateng',
  role: 'Florist',
  phones: ['+233 20 765 4321'],
  emails: ['ama@flowers.example'],
);
const _esi = {
  'name': 'Esi Owusu',
  'emails': ['esi@example.com'],
};

class _FakePicker implements ContactPicker {
  _FakePicker(this.result);
  final ContactCard? result;

  @override
  Future<ContactCard?> pick() async => result;
}

class _Sent {
  final List<(String, ContactCard)> calls = [];
  Future<bool> send(
    WidgetRef ref,
    String relationshipId,
    ContactCard card,
  ) async {
    calls.add((relationshipId, card));
    return true;
  }
}

FakePlanningGateway _table(Map<String, dynamic> cells) => FakePlanningGateway({
  'get_planning_entry':
      (_) => fakeEntryDetailJson(
        blocks: [
          fakeBlockJson(
            id: 't',
            type: 'table',
            payload: {
              'title': 'Suppliers',
              'columns': [
                {'key': 'c0', 'label': 'What', 'type': 'text'},
                {'key': 'c1', 'label': 'Who', 'type': 'contact'},
              ],
            },
            items: [
              {
                ...fakeItemJson(id: 'r1'),
                'cells': {'c0': 'Flowers', ...cells},
              },
            ],
          ),
        ],
      ),
  'save_planning_rich_item':
      (p) => {
        ...fakeItemJson(id: p['p_id'] as String, version: 2),
        'cells': {'c0': 'Flowers', ...(p['p_fields']['cells'] as Map)},
      },
});

Future<void> _pump(
  WidgetTester tester,
  FakePlanningGateway g,
  Widget home, {
  ContactPicker? picker,
  _Sent? sent,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    planningTestApp(
      g,
      home,
      coupleName: 'Ama & Kofi',
      overrides: [
        if (picker != null) contactPickerProvider.overrideWithValue(picker),
        planningContactSendEnabledProvider.overrideWith((ref) async => true),
        planningContactSenderProvider.overrideWithValue((sent ?? _Sent()).send),
      ],
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Map _savedCells(FakePlanningGateway g) =>
    g.callsTo('save_planning_rich_item').single['p_fields']['cells'] as Map;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('model', () {
    test('contact is a column type, on the wire as "contact"', () {
      final c = PlanningTableColumn.fromJson({
        'key': 'c1',
        'label': 'Who',
        'type': 'contact',
      });
      expect(c.type, PlanningColumnType.contact);
      expect(c.toJson(), {'key': 'c1', 'label': 'Who', 'type': 'contact'});
    });

    test(
      'item details carry the contact; the diff sends it, and null clears it',
      () {
        final d = PlanningItemDetails.fromJson({'contact': _ama});
        expect(d.contact, _amaCard);
        expect(PlanningItemDetails.fromJson(const {}).contact, isNull);
        // Unchanged: nothing sent.
        expect(d.diffJson(d), isEmpty);
        // Added: the whole card, normalized.
        const none = PlanningItemDetails();
        expect(
          none
              .copyWith(
                contact: const ContactCard(
                  name: ' Esi ',
                  emails: ['esi@example.com'],
                ),
              )
              .diffJson(none),
          {
            'contact': {
              'name': 'Esi',
              'emails': ['esi@example.com'],
            },
          },
        );
        // Taken off: null.
        expect(d.copyWith(clearContact: true).diffJson(d), {'contact': null});
        // An offline edit shows on the row.
        expect(none.withPatch({'contact': _esi}).contact?.name, 'Esi Owusu');
        expect(d.withPatch({'contact': null}).contact, isNull);
        expect(d.withPatch({'notes': 'x'}).contact, _amaCard);
      },
    );

    test('row search finds a contact by name or role, never by number', () {
      final rows = [
        PlanningItem.fromJson({
          ...fakeItemJson(id: 'r1'),
          'cells': {'c1': _ama},
        }),
      ];
      List<PlanningItem> q(String s) =>
          planningTableFilter(rows, query: s, textKeys: const ['c1']);
      expect(q('boateng'), hasLength(1));
      expect(q('florist'), hasLength(1));
      expect(q('7654'), isEmpty);
      expect(q('flowers.example'), isEmpty);
    });
  });

  group('table', () {
    testWidgets('a contact cell is a chip with the name and never a number', (
      tester,
    ) async {
      await _pump(tester, _table({'c1': _ama}), _screen);
      expect(
        find.byKey(const ValueKey('planning-table-contact-r1-c1')),
        findsOneWidget,
      );
      expect(find.text('Ama Boateng'), findsOneWidget);
      expect(find.textContaining('765'), findsNothing);
      expect(find.textContaining('@'), findsNothing);
    });

    testWidgets(
      'tapping the chip opens its actions: Send in chat, Edit, Remove with Undo',
      (tester) async {
        final sent = _Sent();
        final g = _table({'c1': _ama});
        await _pump(tester, g, _screen, sent: sent);
        await _tap(
          tester,
          find.byKey(const ValueKey('planning-table-contact-r1-c1')),
        );
        expect(find.byKey(const ValueKey('contact-call-0')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('contact-send-in-chat')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('contact-edit')), findsOneWidget);
        // Opening the chip is not opening the row.
        expect(find.text('Row 1'), findsNothing);

        await _tap(tester, find.byKey(const ValueKey('contact-send-in-chat')));
        expect(sent.calls.single.$1, 'r1');
        expect(sent.calls.single.$2, _amaCard);
        expect(
          find.text('Ama Boateng was sent to Ama & Kofi.'),
          findsOneWidget,
        );

        await _tap(
          tester,
          find.byKey(const ValueKey('planning-table-contact-r1-c1')),
        );
        await _tap(tester, find.byKey(const ValueKey('contact-remove')));
        expect(_savedCells(g), {'c1': null});
        expect(
          find.byKey(const ValueKey('planning-table-contact-r1-c1')),
          findsNothing,
        );
        expect(find.text('Removed Ama Boateng from this row'), findsOneWidget);
      },
    );

    testWidgets('an empty contact cell adds one through the shared form', (
      tester,
    ) async {
      final g = _table(const {});
      await _pump(
        tester,
        g,
        _screen,
        picker: _FakePicker(
          const ContactCard(name: 'Yaw Mensah', phones: ['020 555 0101']),
        ),
      );
      await _tap(
        tester,
        find.byKey(const ValueKey('planning-table-add-contact-r1-c1')),
      );
      await _tap(tester, find.byKey(const ValueKey('contact-form-pick')));
      await _tap(tester, find.text('Add').last);
      expect(_savedCells(g), {
        'c1': {
          'name': 'Yaw Mensah',
          'phones': ['020 555 0101'],
        },
      });
      expect(find.text('Yaw Mensah'), findsOneWidget);
    });

    testWidgets(
      'the row editor shows the contact and Remove clears it on Save',
      (tester) async {
        final g = _table({'c1': _ama});
        await _pump(tester, g, _screen);
        await _tap(tester, find.text('Flowers'));
        final field = find.byKey(
          const ValueKey('planning-table-contact-field-c1'),
        );
        expect(field, findsOneWidget);
        expect(
          find.descendant(of: field, matching: find.text('Ama Boateng')),
          findsOneWidget,
        );
        await _tap(
          tester,
          find.byKey(const ValueKey('planning-contact-field-clear')),
        );
        expect(
          find.descendant(of: field, matching: find.text('No contact yet')),
          findsOneWidget,
        );
        await _tap(tester, find.text('Save').last);
        expect(_savedCells(g), {'c0': 'Flowers', 'c1': null});
      },
    );

    testWidgets('the column type chooser offers Contact', (tester) async {
      await _pump(tester, _table(const {}), _screen);
      await _tap(tester, find.byTooltip('Edit columns'));
      await _tap(tester, find.byType(GlassSelect<PlanningColumnType>).first);
      expect(find.text('Contact'), findsWidgets);
    });

    // Final review M-7: at most 3 Contact columns (the server refuses a
    // fourth), so a row of full cards fits the cells limit.
    testWidgets('with 3 Contact columns no other column can become one', (
      tester,
    ) async {
      final g = FakePlanningGateway({
        'get_planning_entry':
            (_) => fakeEntryDetailJson(
              blocks: [
                fakeBlockJson(
                  id: 't',
                  type: 'table',
                  payload: {
                    'title': 'Suppliers',
                    'columns': [
                      {'key': 'c0', 'label': 'What', 'type': 'text'},
                      {'key': 'c1', 'label': 'Who', 'type': 'contact'},
                      {'key': 'c2', 'label': 'Backup', 'type': 'contact'},
                      {'key': 'c3', 'label': 'Driver', 'type': 'contact'},
                    ],
                  },
                  items: const [],
                ),
              ],
            ),
      });
      await _pump(tester, g, _screen);
      await _tap(tester, find.byTooltip('Edit columns'));
      List<PlanningColumnType> offered(int i) => [
        for (final item
            in tester
                .widget<GlassSelect<PlanningColumnType>>(
                  find.byType(GlassSelect<PlanningColumnType>).at(i),
                )
                .items)
          item.$1,
      ];
      expect(offered(0), isNot(contains(PlanningColumnType.contact)));
      expect(offered(0), contains(PlanningColumnType.text));
      // A Contact column keeps its own type.
      expect(offered(1), contains(PlanningColumnType.contact));
      expect(
        find.text('A table can have up to 3 Contact columns.'),
        findsOneWidget,
      );
    });

    testWidgets('below 3 Contact columns every column can become one', (
      tester,
    ) async {
      await _pump(tester, _table(const {}), _screen);
      await _tap(tester, find.byTooltip('Edit columns'));
      final items =
          tester
              .widget<GlassSelect<PlanningColumnType>>(
                find.byType(GlassSelect<PlanningColumnType>).first,
              )
              .items;
      expect(items.map((e) => e.$1), contains(PlanningColumnType.contact));
      expect(
        find.text('A table can have up to 3 Contact columns.'),
        findsNothing,
      );
    });
  });

  group('item', () {
    Future<List<PlanningItemEdit?>> openDetails(
      WidgetTester tester,
      PlanningItem item, {
      ContactPicker? picker,
    }) async {
      final results = <PlanningItemEdit?>[];
      await _pump(
        tester,
        FakePlanningGateway({}),
        Builder(
          builder:
              (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () async {
                      results.add(
                        await showPlanningItemDetails(
                          context,
                          relationshipId: 'r1',
                          item: item,
                          members: const [
                            PlanningMember(
                              id: 'u-a',
                              displayName: 'Ama Mensah',
                            ),
                            PlanningMember(id: 'u-b', displayName: 'Kofi'),
                          ],
                          meId: 'u-a',
                          asks: true,
                        ),
                      );
                    },
                    child: const Text('open'),
                  ),
                ),
              ),
        ),
        picker: picker,
      );
      await _tap(tester, find.text('open'));
      return results;
    }

    testWidgets('the details sheet adds a contact from the phone', (
      tester,
    ) async {
      final item = PlanningItem.fromJson(
        fakeItemJson(id: 'i1', text: 'Fix the tap'),
      );
      final results = await openDetails(
        tester,
        item,
        picker: _FakePicker(
          const ContactCard(
            name: 'Kwame the plumber',
            phones: ['024 000 1111'],
          ),
        ),
      );
      await _tap(tester, find.byKey(const ValueKey('planning-contact-field')));
      await _tap(tester, find.byKey(const ValueKey('contact-form-pick')));
      await _tap(tester, find.text('Add').last);
      expect(find.text('Kwame the plumber'), findsOneWidget);
      await _tap(tester, find.text('Save').first);
      final edit = results.single!;
      expect(
        edit.details.contact,
        const ContactCard(name: 'Kwame the plumber', phones: ['024 000 1111']),
      );
      expect(edit.details.diffJson(item.details), {
        'contact': {
          'name': 'Kwame the plumber',
          'phones': ['024 000 1111'],
        },
      });
    });

    testWidgets('the details sheet removes a contact', (tester) async {
      final item = PlanningItem.fromJson({
        ...fakeItemJson(id: 'i1', text: 'Order the flowers'),
        'contact': _ama,
      });
      final results = await openDetails(tester, item);
      expect(find.text('Ama Boateng'), findsOneWidget);
      await _tap(
        tester,
        find.byKey(const ValueKey('planning-contact-field-clear')),
      );
      expect(find.text('Ama Boateng'), findsNothing);
      await _tap(tester, find.text('Save').first);
      expect(results.single!.details.contact, isNull);
      expect(results.single!.details.diffJson(item.details), {'contact': null});
    });

    PlanningTodo todoWith(Map<String, dynamic>? contact) =>
        PlanningTodo.fromJson({
          ...fakeItemJson(id: 't1', text: 'Order the flowers'),
          ...todoJson('t1', text: 'Order the flowers', due: '2026-12-20'),
          if (contact != null) 'contact': contact,
        });

    Future<void> pumpRow(WidgetTester tester, PlanningTodo t) => _pump(
      tester,
      FakePlanningGateway({}),
      Scaffold(
        body: PlanningTodoRow(
          todo: t,
          assignee: 'You',
          today: DateTime(2026, 12, 11),
          last: true,
          details: true,
          me: 'u-a',
          onTick: (_) {},
          onOpen: () {},
        ),
      ),
    );

    testWidgets(
      'a to-do whose contact has a number shows a call button and the name',
      (tester) async {
        await pumpRow(tester, todoWith(_ama));
        expect(
          find.byKey(const ValueKey('planning-todo-call-t1')),
          findsOneWidget,
        );
        expect(find.byTooltip('Call Ama Boateng'), findsOneWidget);
        expect(find.text('Ama Boateng'), findsOneWidget);
        expect(find.textContaining('765'), findsNothing);
      },
    );

    testWidgets('no call button without a number, or without a contact', (
      tester,
    ) async {
      await pumpRow(tester, todoWith(_esi));
      expect(find.byKey(const ValueKey('planning-todo-call-t1')), findsNothing);
      expect(find.text('Esi Owusu'), findsOneWidget);
      await pumpRow(tester, todoWith(null));
      expect(find.byKey(const ValueKey('planning-todo-call-t1')), findsNothing);
    });

    testWidgets('a checklist item with a contact number shows a call button', (
      tester,
    ) async {
      final g = FakePlanningGateway({
        'get_planning_entry':
            (_) => fakeEntryDetailJson(
              blocks: [
                fakeBlockJson(
                  id: 'cl',
                  payload: {'title': 'To do'},
                  items: [
                    {
                      ...fakeItemJson(id: 'i1', text: 'Order the flowers'),
                      'contact': _ama,
                    },
                    {
                      ...fakeItemJson(
                        id: 'i2',
                        text: 'Book the hall',
                        sortKey: 'n',
                      ),
                      'contact': _esi,
                    },
                  ],
                ),
              ],
            ),
      });
      await _pump(tester, g, _screen);
      expect(
        find.byKey(const ValueKey('planning-item-call-i1')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('planning-item-call-i2')), findsNothing);
    });
  });
}
