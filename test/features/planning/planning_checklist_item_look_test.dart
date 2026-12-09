// Checklist items (owner 2026-12-06): each on its own soft grey rounded
// box; the checkbox a small rounded square, not a circle.
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/planning_item_meta.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

FakePlanningGateway _gateway() => FakePlanningGateway({
  'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [
    fakeBlockJson(id: 'b1', payload: {'title': 'Packing'}, items: [
      fakeItemJson(id: 'i1', text: 'Passport'),
      fakeItemJson(id: 'i2', text: 'Charger'),
      {...fakeItemJson(id: 'i3', text: 'Lose 5 kg', assignedTo: 'u-b'), 'important': true, 'due_date': '2026-12-06', 'notes': 'Slowly'},
      {...fakeItemJson(id: 'i4', text: 'Stretch', assignedTo: 'u-b'), 'important': true},
    ]),
  ]),
});

Finder _box(String id) => find.byKey(ValueKey('checklist-item-box-$id'));

void main() {
  testWidgets('each item sits on its own grey rounded box, a gap between', (t) async {
    await t.pumpWidget(planningTestApp(_gateway(), _screen));
    await t.pumpAndSettle();
    for (final id in ['i1', 'i2']) {
      final box = t.widget<Container>(_box(id));
      final d = box.decoration! as BoxDecoration;
      expect(d.color, isNotNull, reason: 'filled');
      expect(d.color!.a, lessThan(0.2), reason: 'a soft grey, not a solid block');
      expect(d.borderRadius, isNotNull);
    }
    expect(find.descendant(of: _box('i1'), matching: find.text('Passport')), findsOneWidget);
    expect(t.getRect(_box('i2')).top - t.getRect(_box('i1')).bottom, greaterThan(0), reason: 'a gap');
  });

  testWidgets('the list draws items with the shared box and checkbox', (t) async {
    await t.pumpWidget(planningTestApp(_gateway(), _screen));
    await t.pumpAndSettle();
    expect(find.ancestor(of: _box('i1'), matching: find.byType(PlanningItemBox)), findsOneWidget);
    expect(find.descendant(of: _box('i1'), matching: find.byType(PlanningItemCheckbox)), findsOneWidget);
  });

  testWidgets('the checkbox: rounded corners, not a circle, a little smaller', (t) async {
    await t.pumpWidget(planningTestApp(_gateway(), _screen));
    await t.pumpAndSettle();
    final cb = t.widget<Checkbox>(find.descendant(of: _box('i1'), matching: find.byType(Checkbox)));
    final shape = cb.shape! as RoundedRectangleBorder;
    final r = (shape.borderRadius as BorderRadius).topLeft.x;
    expect(r, inInclusiveRange(4, 7));
    final scales = [
      for (final w in t.widgetList<Transform>(find.ancestor(of: find.byWidget(cb), matching: find.byType(Transform))))
        w.transform.storage[0], // its x scale
    ];
    expect(scales.any((s) => s < 1), isTrue, reason: 'smaller: $scales');
  });

  // Owner 2026-12-06: the star leaves the front of the text; it sits at the
  // far right of the line with the due date, the turn, notes and steps.
  testWidgets('Important: the star at the far right of the due-date line, not before the text', (t) async {
    // Wide enough that the test font's wide letters keep "Due …" on one
    // line, as on a phone.
    t.view.physicalSize = const Size(1800, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(planningTestApp(_gateway(), _screen));
    await t.pumpAndSettle();
    final box = t.getRect(_box('i3'));
    final star = t.getRect(find.descendant(of: _box('i3'), matching: find.byIcon(Icons.star_rounded)));
    final text = t.getRect(find.descendant(of: _box('i3'), matching: find.text('Lose 5 kg')));
    final due = t.getRect(find.descendant(of: _box('i3'), matching: find.textContaining('Due ')));
    expect(star.left, greaterThan(text.left), reason: 'not before the text');
    expect(star.top, greaterThanOrEqualTo(text.bottom - 1), reason: 'below the text, not on its line');
    expect((star.center.dy - due.center.dy).abs(), lessThan(8), reason: 'on the due-date line');
    expect(star.left - due.right, greaterThan(40), reason: 'space between: opposite ends');
    // The star and the initial after it sit at the far right.
    final initial = t.getRect(find.descendant(of: _box('i3'), matching: find.byType(CircleAvatar)));
    expect(box.right - initial.right, lessThan(80), reason: 'at the far right');
    // Plain text still lines up with the other items.
    final plain = t.getRect(find.descendant(of: _box('i1'), matching: find.text('Passport')));
    expect(text.left, plain.left);
  });

  testWidgets('Important with nothing else: the star at the right of its text line', (t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(planningTestApp(_gateway(), _screen));
    await t.pumpAndSettle();
    final star = t.getRect(find.descendant(of: _box('i4'), matching: find.byIcon(Icons.star_rounded)));
    final text = t.getRect(find.descendant(of: _box('i4'), matching: find.text('Stretch')));
    expect(star.left, greaterThan(text.right));
    expect((star.center.dy - text.center.dy).abs(), lessThan(8));
    expect(find.bySemanticsLabel(RegExp('Important')), findsWidgets);
  });

  // Owner 2026-12-06: the initial on the same line, right of the star.
  Rect avatar(WidgetTester t, String id) =>
      t.getRect(find.descendant(of: _box(id), matching: find.byType(CircleAvatar)));

  testWidgets('the initial on the due-date line, right of the star', (t) async {
    t.view.physicalSize = const Size(1800, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(planningTestApp(_gateway(), _screen));
    await t.pumpAndSettle();
    final star = t.getRect(find.descendant(of: _box('i3'), matching: find.byIcon(Icons.star_rounded)));
    final due = t.getRect(find.descendant(of: _box('i3'), matching: find.textContaining('Due ')));
    final a = avatar(t, 'i3');
    expect(a.left, greaterThanOrEqualTo(star.right));
    expect((a.center.dy - due.center.dy).abs(), lessThan(4));
    expect((star.center.dy - due.center.dy).abs(), lessThan(4));
    expect(find.bySemanticsLabel('Assigned to Kofi'), findsWidgets);
  });

  testWidgets('no details: the initial on the text line, right of the star', (t) async {
    t.view.physicalSize = const Size(1800, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(planningTestApp(_gateway(), _screen));
    await t.pumpAndSettle();
    final star = t.getRect(find.descendant(of: _box('i4'), matching: find.byIcon(Icons.star_rounded)));
    final text = t.getRect(find.descendant(of: _box('i4'), matching: find.text('Stretch')));
    final a = avatar(t, 'i4');
    expect(a.left, greaterThanOrEqualTo(star.right));
    expect((a.center.dy - text.center.dy).abs(), lessThan(4));
  });
}
