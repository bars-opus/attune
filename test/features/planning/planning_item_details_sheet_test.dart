// Round 1 Task 8: the shared item details sheet
// (lib/features/planning/presentation/widgets/planning_item_details_sheet.dart).
import 'package:attune/core/ui/glass/glass.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_item_details.dart';
import 'package:attune/features/planning/presentation/widgets/planning_item_details_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _members = [
  PlanningMember(id: 'u-a', displayName: 'Ama Mensah'),
  PlanningMember(id: 'u-b', displayName: 'Kofi'),
];

PlanningItem _item({
  String text = 'Milk',
  String? assignedTo,
  String? due,
  Map<String, dynamic> extra = const {},
}) => PlanningItem.fromJson({
  ...fakeItemJson(id: 'i1', text: text, assignedTo: assignedTo),
  if (due != null) 'due_date': due,
  ...extra,
});

class _Host extends StatefulWidget {
  const _Host({required this.item, this.asks = true, required this.onResult});
  final PlanningItem item;
  final bool asks;
  final ValueChanged<PlanningItemEdit?> onResult;
  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        onPressed: () async {
          final r = await showPlanningItemDetails(
            context,
            relationshipId: 'r1',
            item: widget.item,
            members: _members,
            meId: 'u-a',
            asks: widget.asks,
          );
          widget.onResult(r);
        },
        child: const Text('open'),
      ),
    ),
  );
}

Future<List<PlanningItemEdit?>> _open(
  WidgetTester tester,
  PlanningItem item, {
  bool flag = true,
  bool asks = true,
  String? coupleName = 'The Harolds',
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
}) async {
  final results = <PlanningItemEdit?>[];
  await tester.pumpWidget(
    planningTestApp(
      FakePlanningGateway({}),
      Builder(
        builder:
            (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: Directionality(
                textDirection: direction,
                child: _Host(item: item, asks: asks, onResult: results.add),
              ),
            ),
      ),
      coupleName: coupleName,
      workspaceR1: flag,
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return results;
}

Finder _inSheet(Finder f) =>
    find.descendant(of: find.byType(BottomSheet), matching: f);

Future<void> _pick(
  WidgetTester tester,
  String selectLabel,
  String choice,
) async {
  final select = find.ancestor(
    of: find.text(selectLabel),
    matching: find.byWidgetPredicate((w) => w is GlassSelect),
  );
  await tester.ensureVisible(select.first);
  await tester.pumpAndSettle();
  await tester.tap(select.first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(choice).last);
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester) async {
  await tester.tap(_inSheet(find.text('Save')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('every field round-trips through Save', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final results = await _open(tester, _item(due: '2026-12-10'));

    await tester.enterText(
      find.widgetWithText(AppTextFormField, 'Item'),
      'Oat milk',
    );
    await tester.enterText(find.widgetWithText(AppTextFormField, 'Quantity'), '2.5');
    await _pick(tester, 'Unit', 'L');
    await tester.tap(find.byKey(const ValueKey('planning-item-important')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(AppTextFormField, 'Section (optional)'),
      'Dairy',
    );
    await tester.ensureVisible(find.text('Kofi').first);
    await tester.tap(find.text('Kofi').first);
    await tester.pumpAndSettle();
    await _pick(tester, 'Repeat', 'Every week');
    await _pick(tester, 'Reminder', 'On the day at…');
    final step = find.widgetWithText(TextField, 'Add a step');
    await tester.ensureVisible(step);
    await tester.enterText(step, 'Check the date');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    final notes = find.widgetWithText(AppTextFormField, 'Notes');
    await tester.ensureVisible(notes);
    await tester.enterText(notes, 'The blue carton');
    await _save(tester);

    final r = results.single!;
    expect(r.text, 'Oat milk');
    expect(r.section, 'Dairy');
    expect(r.assignedTo, 'u-b');
    expect(r.dueDate, DateTime(2026, 12, 10));
    expect(r.askPartner, isFalse);
    final d = r.details;
    expect(d.quantity, 2.5);
    expect(d.unit, 'L');
    expect(d.important, isTrue);
    expect(d.repeat, PlanningRepeat.weekly);
    expect(d.reminder, PlanningReminder.dayOf);
    expect(d.reminderTime, const TimeOfDay(hour: 9, minute: 0));
    expect(d.subitems.single.text, 'Check the date');
    expect(d.subitems.single.done, isFalse);
    expect(d.notes, 'The blue carton');
  });

  testWidgets('an emptied item says "Type the item" and stays open', (
    tester,
  ) async {
    final results = await _open(tester, _item());
    await tester.enterText(find.widgetWithText(AppTextFormField, 'Item'), '  ');
    await _save(tester);
    expect(find.text('Type the item'), findsOneWidget);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(results, isEmpty);
  });

  testWidgets('a repeat with no date starts today, and says so', (
    tester,
  ) async {
    final results = await _open(tester, _item());
    await _pick(tester, 'Repeat', 'Every week');
    expect(find.text('No date yet, so it starts today.'), findsOneWidget);
    await _save(tester);
    expect(results.single!.dueDate, DateUtils.dateOnly(DateTime.now()));
  });

  testWidgets(
    'Ask: shown when the partner is not on it; sets askPartner and says who will be asked',
    (tester) async {
      final results = await _open(tester, _item(assignedTo: 'u-a'));
      final ask = find.text('Ask Kofi');
      await tester.ensureVisible(ask);
      await tester.tap(ask);
      await tester.pumpAndSettle();
      expect(find.text('Kofi will be asked'), findsOneWidget);
      expect(find.text('Ask Kofi'), findsNothing);
      await _save(tester);
      expect(results.single!.askPartner, isTrue);
      expect(results.single!.assignedTo, 'u-b');
    },
  );

  testWidgets(
    'Ask is hidden when the partner is already on it, and when asks is off',
    (tester) async {
      await _open(tester, _item(assignedTo: 'u-b'));
      expect(find.text('Ask Kofi'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await _open(tester, _item(), asks: false);
      expect(find.text('Ask Kofi'), findsNothing);
    },
  );

  testWidgets("the couple's segment is the couple's chosen name", (
    tester,
  ) async {
    await _open(tester, _item());
    expect(_inSheet(find.text('The Harolds')), findsOneWidget);
    expect(_inSheet(find.text('Me')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await _open(tester, _item(), coupleName: null);
    expect(_inSheet(find.text('Couples')), findsOneWidget);
  });

  testWidgets('flag off: only the item, section, who and due date', (
    tester,
  ) async {
    final results = await _open(tester, _item(assignedTo: 'u-a'), flag: false);
    expect(find.widgetWithText(AppTextFormField, 'Item'), findsOneWidget);
    expect(
      find.widgetWithText(AppTextFormField, 'Section (optional)'),
      findsOneWidget,
    );
    expect(find.text("Who's on it"), findsOneWidget);
    expect(find.text('No due date'), findsOneWidget);
    for (final gone in [
      'Quantity',
      'Unit',
      'Important',
      'Repeat',
      'Reminder',
      'Steps',
      'Notes',
      'Ask Kofi',
    ]) {
      expect(find.text(gone), findsNothing, reason: gone);
    }
    await _save(tester);
    final d = results.single!.details;
    expect(
      d.diffJson(_item(assignedTo: 'u-a').details),
      isEmpty,
      reason: 'details untouched with the flag off',
    );
  });

  testWidgets('a tap on a blank part of the sheet puts the keyboard away', (
    tester,
  ) async {
    await _open(tester, _item());
    await tester.tap(find.widgetWithText(AppTextFormField, 'Item'));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(find.text("Who's on it"));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('200% text, all fields: no overflow, Save visible', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await _open(
      tester,
      _item(
        due: '2026-12-10',
        assignedTo: 'u-a',
        extra: {
          'repeat_rule': {
            'freq': 'weekdays',
            'days': [1, 3],
          },
          'reminder': 'day_before',
          'reminder_time': '20:15',
          'quantity': 2,
          'unit': 'pack',
          'notes': 'A long note ' * 10,
          'subitems': [
            {
              'id': '00000000-0000-4000-8000-000000000001',
              'text': 'A step with quite a few words in it',
              'done': true,
            },
          ],
          'last_done': {'by': 'u-b', 'at': '2026-12-01T10:00:00Z'},
        },
      ),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    expect(_inSheet(find.text('Save')).hitTestable(), findsOneWidget);
    final scroll = _inSheet(find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(
      find.textContaining('Last done by Kofi'),
      300,
      scrollable: scroll,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('right-to-left renders', (tester) async {
    await _open(tester, _item(due: '2026-12-10'), direction: TextDirection.rtl);
    expect(tester.takeException(), isNull);
    expect(find.widgetWithText(AppTextFormField, 'Item'), findsOneWidget);
  });

  testWidgets('controls are labelled; weekday chips say "Monday, selected"', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await _open(
      tester,
      _item(
        due: '2026-12-10',
        extra: {
          'repeat_rule': {
            'freq': 'weekdays',
            'days': [1],
          },
        },
      ),
    );
    final monday = find.bySemanticsLabel('Monday, selected');
    await tester.ensureVisible(monday);
    expect(monday, findsOneWidget);
    expect(find.bySemanticsLabel('Tuesday'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Important')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Quantity')), findsWidgets);
    handle.dispose();
  });

  testWidgets('the footer says who added it and when', (tester) async {
    await _open(tester, _item());
    final footer = find.textContaining('Added by Ama');
    await tester.scrollUntilVisible(
      footer,
      300,
      scrollable: _inSheet(find.byType(Scrollable)).first,
    );
    expect(footer, findsOneWidget);
  });
}
