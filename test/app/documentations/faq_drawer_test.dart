// Owner 2026-11-28: each FAQ opens and closes like the manual's sections,
// the answer unrolling under the question and the chevron turning.
import 'package:attune/app/documentations/user_manual/widgets/drawer_section.dart';
import 'package:attune/app/documentations/user_manual/widgets/faq_widget.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester) async {
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      builder:
          (_, __) => const MaterialApp(
            home: Scaffold(
              body: FAQWidget(
                groupByCategory: false,
                faqs: [
                  FAQModel(
                    id: 'q1',
                    question: 'Can my partner read my journal?',
                    answer: 'No. Your journal is yours alone.',
                  ),
                ],
              ),
            ),
          ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a question opens its answer as a drawer, and closes again', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.byType(DrawerSection), findsOneWidget);
    expect(find.text('No. Your journal is yours alone.'), findsNothing);

    await tester.tap(find.text('Can my partner read my journal?'));
    await tester.pump(const Duration(milliseconds: 100));
    // Mid-way: the drawer is unrolling.
    expect(find.text('No. Your journal is yours alone.'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('No. Your journal is yours alone.'), findsOneWidget);

    await tester.tap(find.text('Can my partner read my journal?'));
    await tester.pumpAndSettle();
    expect(find.text('No. Your journal is yours alone.'), findsNothing);
  });

  testWidgets('it says whether it is open, to a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);
    final question = find.text('Can my partner read my journal?');
    expect(
      tester.getSemantics(question),
      matchesSemantics(
        isButton: true,
        hasExpandedState: true,
        isExpanded: false,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
        label: 'Can my partner read my journal?',
      ),
    );
    await tester.tap(question);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(question),
      matchesSemantics(
        isButton: true,
        hasExpandedState: true,
        isExpanded: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
        label: 'Can my partner read my journal?',
      ),
    );
    semantics.dispose();
  });
}
