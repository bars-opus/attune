import 'dart:async';

import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/features/chat/presentation/screens/share_plan_screen.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/chat_test_harness.dart' show withScreenUtil;
import 'package:attune/i10n/generated/app_localizations.dart';

/// The plan list, held until the test lets it load.
late Completer<void> _gate;

class _FakeRecent extends PlanningRecentController {
  @override
  Future<PlanningRecentState> build(String arg) async {
    await _gate.future;
    return PlanningRecentState(
      entries: [
        PlanningRecentEntry(
          entry: PlanningEntrySummary(
            id: 'plan-1',
            title: 'Trip to Accra',
            status: 'active',
            lastActivityAt: DateTime(2026, 12, 10),
            dateStart: null,
            dateEnd: null,
            checklistDone: 0,
            checklistTotal: 0,
          ),
          categoryId: 'cat-1',
          categoryName: 'Trips',
          categoryIcon: 'flight',
          categoryColor: '#3B82F6',
        ),
      ],
      cursorAt: null,
      cursorId: null,
    );
  }
}

class _Harness {
  _Harness(this.tester);
  final WidgetTester tester;
  Object? result = 'not closed';

  Future<void> open() async {
    _gate = Completer<void>();
    tester.view.physicalSize = const Size(1170, 2532);
    // An iPhone's home-indicator space, which the keyboard takes over.
    tester.view.padding = const FakeViewPadding(bottom: 34 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [planningRecentListProvider.overrideWith(_FakeRecent.new)],
        child: withScreenUtil(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Builder(
                builder:
                    (context) => Column(
                      children: [
                        const Text('The chat behind'),
                        TextButton(
                          onPressed: () async {
                            result = await showSharePlanSheet(
                              context,
                              relationshipId: 'rel-1',
                              preview:
                                  (plan, close) => Row(
                                    children: [
                                      Text('Card: ${plan.entry.title}'),
                                      IconButton(
                                        key: const ValueKey('card-close'),
                                        onPressed: close,
                                        icon: const Icon(Icons.close),
                                      ),
                                    ],
                                  ),
                            );
                          },
                          child: const Text('open'),
                        ),
                      ],
                    ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> loadAndPick() async {
    _gate.complete();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trip to Accra'));
    await tester.pumpAndSettle();
  }

  double get sheetHeight => tester.getSize(find.byType(BottomSheet)).height;
}

void main() {
  testWidgets('a sheet over the chat, about 750: skeleton rows while '
      'loading, then the plans', (tester) async {
    final h = _Harness(tester);
    await h.open();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('The chat behind'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(SchimmerSkeleton), findsWidgets);
    expect(find.byTooltip('Close'), findsOneWidget);
    expect(h.sheetHeight, lessThanOrEqualTo(770)); // 750 + the home indicator
    expect(h.sheetHeight, greaterThan(700));
    // No step dots, and the search waits for a tap: no keyboard.
    expect(find.bySemanticsLabel(RegExp('Step 1 of')), findsNothing);
    final search = tester.widget<TextField>(find.byType(TextField).first);
    expect(search.focusNode?.hasFocus ?? false, isFalse);

    _gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(SchimmerSkeleton), findsNothing);
    expect(find.text('Trip to Accra'), findsOneWidget);
  });

  testWidgets('picking a plan slides on to the caption in the same sheet, '
      'which shrinks to fit; send returns the plan and the caption', (
    tester,
  ) async {
    final h = _Harness(tester);
    await h.open();
    final listHeight = h.sheetHeight;
    await h.loadAndPick();

    // The same sheet, now the caption step: the card and the composer,
    // keyboard up, and a back arrow in place of the close.
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Card: Trip to Accra'), findsOneWidget);
    expect(find.text('Add a caption'), findsOneWidget);
    expect(find.byTooltip('Back'), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField).last);
    expect(field.focusNode?.hasFocus, isTrue);
    expect(h.sheetHeight, lessThan(listHeight));

    // One height, keyboard up or down (owner 2026-12-12).
    final captionHeight = h.sheetHeight;
    // The keyboard of the owner's screenshot, suggestions bar and all.
    tester.view.viewInsets = const FakeViewPadding(bottom: 336 * 3);
    await tester.pumpAndSettle();
    expect(h.sheetHeight, closeTo(captionHeight, 1));
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    expect(h.sheetHeight, closeTo(captionHeight, 1));

    await tester.enterText(find.byType(TextField).last, '  This weekend?  ');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    final sent = h.result as SharedPlan;
    expect(sent.plan.entry.id, 'plan-1');
    expect(sent.caption, 'This weekend?');
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('no caption sends the plan on its own', (tester) async {
    final h = _Harness(tester);
    await h.open();
    await h.loadAndPick();
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect((h.result as SharedPlan).caption, '');
  });

  testWidgets('back returns to the plans; the card close sends nothing', (
    tester,
  ) async {
    final h = _Harness(tester);
    await h.open();
    await h.loadAndPick();

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Trip to Accra'), findsOneWidget);
    expect(find.byTooltip('Close'), findsOneWidget);

    await tester.tap(find.text('Trip to Accra'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('card-close')));
    await tester.pumpAndSettle();
    expect(h.result, isNull);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('the second time, after the keyboard has been seen, the '
      'caption step still keeps one height (no bounce)', (tester) async {
    final h = _Harness(tester);
    await h.open();
    await h.loadAndPick();
    tester.view.viewInsets = const FakeViewPadding(bottom: 336 * 3);
    await tester.pumpAndSettle();
    final withKeyboard = h.sheetHeight;
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();

    // Back to the plans and on to the caption again: it lands at the
    // height it keeps with the keyboard up.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trip to Accra'));
    await tester.pumpAndSettle();
    expect(h.sheetHeight, closeTo(withKeyboard, 1));
    tester.view.viewInsets = const FakeViewPadding(bottom: 336 * 3);
    await tester.pumpAndSettle();
    expect(h.sheetHeight, closeTo(withKeyboard, 1));
  });
}
