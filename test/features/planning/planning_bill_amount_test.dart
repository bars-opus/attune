// Home & bills v2, Task 3 (docs/superpowers/plans/2026-12-08-home-bills.md):
// paying a repeating bill asks "How much this time?", pre-filled with the
// last amount; Save pays with it, dismissing doesn't pay; Undo unpays.
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'planning_bills_v2_test.dart' show billJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

FakePlanningGateway _gateway({bool repeat = true}) {
  var paid = false;
  return FakePlanningGateway({
    'get_planning_entry':
        (_) => fakeEntryDetailJson(
          seedKey: 'home_bills',
          categoryName: 'Home & bills',
          blocks: [
            fakeBlockJson(
              id: 'x',
              type: 'expenses',
              payload: {'title': 'Utilities'},
              items: [
                billJson(
                  'p',
                  'Power',
                  due: '2026-12-15',
                  minor: 30000,
                  repeat: repeat,
                ),
              ],
            ),
          ],
        ),
    'set_planning_block_item_checked': (p) {
      paid = p['p_checked'] == true;
      return paid
          ? billJson(
            'p',
            'Power',
            due: '2027-01-15',
            minor: (p['p_amount_minor'] as int?) ?? 30000,
            paidFor: '2026-12-15',
            repeat: repeat,
          )
          : billJson(
            'p',
            'Power',
            due: '2026-12-15',
            minor: 34500,
            repeat: repeat,
          );
    },
  });
}

Widget _app(FakePlanningGateway g, {bool on = true}) => planningTestApp(
  g,
  _screen,
  billsV2: on,
  overrides: [
    planningClockProvider.overrideWithValue(() => DateTime(2026, 12, 10, 10)),
  ],
);

Future<void> _swipePay(WidgetTester t) async {
  final row = find.byKey(const ValueKey('expense-p'));
  await t.ensureVisible(row);
  await t.pumpAndSettle();
  await t.drag(row, const Offset(-500, 0));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('paying asks how much, pre-filled; Save sends it', (t) async {
    final g = _gateway();
    await t.pumpWidget(_app(g));
    await t.pumpAndSettle();
    await _swipePay(t);
    expect(find.text('How much this time?'), findsOneWidget);
    final field = find.widgetWithText(AppTextFormField, 'Amount');
    expect(
      (t.widget<AppTextFormField>(field).controller!).text,
      '300.00',
      reason: 'last amount',
    );
    await t.enterText(field, '345');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    final call = g.callsTo('set_planning_block_item_checked').single;
    expect(call['p_checked'], true);
    expect(call['p_amount_minor'], 34500);
  });

  testWidgets('dismissing the sheet does not pay', (t) async {
    final g = _gateway();
    await t.pumpWidget(_app(g));
    await t.pumpAndSettle();
    await _swipePay(t);
    await t.tapAt(const Offset(20, 20));
    await t.pumpAndSettle();
    expect(g.callsTo('set_planning_block_item_checked'), isEmpty);
  });

  testWidgets('Undo unpays', (t) async {
    final g = _gateway();
    await t.pumpWidget(_app(g));
    await t.pumpAndSettle();
    await _swipePay(t);
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    final calls = g.callsTo('set_planning_block_item_checked');
    expect(calls.length, 2);
    expect(calls.last['p_checked'], false);
  });

  testWidgets('flag off: pays at once, no sheet', (t) async {
    final g = _gateway();
    await t.pumpWidget(_app(g, on: false));
    await t.pumpAndSettle();
    await _swipePay(t);
    expect(find.text('How much this time?'), findsNothing);
    expect(
      g
          .callsTo('set_planning_block_item_checked')
          .single
          .containsKey('p_amount_minor'),
      isFalse,
    );
  });

  testWidgets('a one-off line pays at once', (t) async {
    final g = _gateway(repeat: false);
    await t.pumpWidget(_app(g));
    await t.pumpAndSettle();
    await _swipePay(t);
    expect(find.text('How much this time?'), findsNothing);
    expect(g.callsTo('set_planning_block_item_checked'), hasLength(1));
  });

  // Review minor 8: a bill paid for this period can be paid early for the
  // next once Undo has passed; within it, the swipe takes the payment back.
  group('paid bill swipe', () {
    FakePlanningGateway paidGateway() => FakePlanningGateway({
      'get_planning_entry':
          (_) => fakeEntryDetailJson(
            seedKey: 'home_bills',
            categoryName: 'Home & bills',
            blocks: [
              fakeBlockJson(
                id: 'x',
                type: 'expenses',
                payload: {'title': 'Utilities'},
                items: [
                  billJson(
                    'p',
                    'Power',
                    due: '2027-03-15',
                    freq: 'quarterly',
                    paidFor: '2026-12-15',
                    minor: 30000,
                  ),
                ],
              ),
            ],
          ),
      'set_planning_block_item_checked':
          (p) => billJson(
            'p',
            'Power',
            due: '2027-06-15',
            freq: 'quarterly',
            paidFor: '2027-03-15',
            minor: 30000,
          ),
    });

    Widget at(FakePlanningGateway g, DateTime now) => planningTestApp(
      g,
      _screen,
      billsV2: true,
      overrides: [planningClockProvider.overrideWithValue(() => now)],
    );

    testWidgets('after Undo: Mark as paid pays the next one', (t) async {
      final g = paidGateway();
      await t.pumpWidget(at(g, DateTime(2027, 2, 1, 10)));
      await t.pumpAndSettle();
      await _swipePay(t);
      expect(find.text('How much this time?'), findsOneWidget);
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(
        g.callsTo('set_planning_block_item_checked').single['p_checked'],
        true,
      );
    });

    testWidgets('within Undo: the swipe takes it back', (t) async {
      final g = paidGateway();
      await t.pumpWidget(at(g, DateTime.utc(2026, 12, 1, 9, 5).toLocal()));
      await t.pumpAndSettle();
      await _swipePay(t);
      expect(find.text('How much this time?'), findsNothing);
      expect(
        g.callsTo('set_planning_block_item_checked').single['p_checked'],
        false,
      );
    });
  });
}
