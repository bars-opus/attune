// Conditional starters (Wedding, Baby, Family, Next visit) can be deleted
// (personalised starters final fix pass I2). The server says so per
// category (`deletable`); an older server sends nothing, and then only
// non-starters can be deleted. Every starter keeps Reset template.
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/screens/planning_category_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

FakePlanningGateway _gateway() => FakePlanningGateway({
  'mark_planning_category_seen': (_) => {'seen_at': '2026-10-12T09:00:00Z'},
  'list_planning_entries': (_) => {'entries': [], 'next_cursor': null},
  'delete_planning_category': (_) => {'deleted_entries': 0},
});

PlanningCategory _cat(
  String? seedKey, {
  bool? deletable,
  String name = 'Wedding',
}) => PlanningCategory.fromJson({
  ...fakeCategoryJson(id: 'c1', seedKey: seedKey, name: name),
  if (deletable != null) 'deletable': deletable,
});

Future<void> _openMenu(
  WidgetTester t,
  PlanningCategory c,
  FakePlanningGateway g,
) async {
  await t.pumpWidget(
    planningTestApp(
      g,
      PlanningCategoryScreen(relationshipId: 'r1', category: c),
    ),
  );
  await t.pumpAndSettle();
  await t.tap(find.byTooltip('Category options'));
  await t.pumpAndSettle();
}

void main() {
  group('model', () {
    test('deletable comes from the server', () {
      expect(_cat('wedding', deletable: true).deletable, isTrue);
      expect(_cat('goals', deletable: false).deletable, isFalse);
      expect(_cat(null, deletable: true).deletable, isTrue);
    });

    test('an older server (no field): only non-starters', () {
      expect(_cat('wedding').deletable, isFalse);
      expect(_cat(null).deletable, isTrue);
    });

    test('copyWith keeps it', () {
      expect(
        _cat('wedding', deletable: true).copyWith(name: 'Ours').deletable,
        isTrue,
      );
      expect(
        _cat('goals', deletable: false).copyWith(hidden: true).deletable,
        isFalse,
      );
    });
  });

  testWidgets('a deletable starter offers Delete and keeps Reset template', (
    t,
  ) async {
    final g = _gateway();
    await _openMenu(t, _cat('wedding', deletable: true), g);
    expect(find.text('Reset template'), findsOneWidget);
    expect(find.text('Delete category'), findsOneWidget);
    await t.tap(find.text('Delete category'));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(g.callsTo('delete_planning_category'), hasLength(1));
  });

  testWidgets('a starter the server marks not deletable: Reset only', (
    t,
  ) async {
    await _openMenu(
      t,
      _cat('goals', deletable: false, name: 'Goals'),
      _gateway(),
    );
    expect(find.text('Reset template'), findsOneWidget);
    expect(find.text('Delete category'), findsNothing);
  });

  testWidgets('an older server: a starter shows Reset only', (t) async {
    await _openMenu(t, _cat('wedding'), _gateway());
    expect(find.text('Reset template'), findsOneWidget);
    expect(find.text('Delete category'), findsNothing);
  });

  testWidgets('a custom category: Delete, no Reset', (t) async {
    await _openMenu(t, _cat(null, deletable: true, name: 'Ours'), _gateway());
    expect(find.text('Delete category'), findsOneWidget);
    expect(find.text('Reset template'), findsNothing);
  });
}
