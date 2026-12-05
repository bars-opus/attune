// AppBarChart: weekly bars, a zero is a quiet stub (never red), a dashed
// target, LTR plot, one semantics label, at once with reduce motion.
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/charts/app_bar_chart.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _bars = [
  for (var i = 0; i < 12; i++)
    (label: 'W${i + 1}', value: i.isEven ? 0.0 : i.toDouble() % 6),
];

Widget _app(
  Widget child, {
  bool reduce = false,
  double scale = 1,
  TextDirection dir = TextDirection.ltr,
}) => MaterialApp(
  home: Builder(
    builder:
        (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: reduce,
            textScaler: TextScaler.linear(scale),
          ),
          child: Directionality(
            textDirection: dir,
            child: Scaffold(
              body: Center(child: SizedBox(width: 320, child: child)),
            ),
          ),
        ),
  ),
);

const _label = 'This week 3 of 5; 12 weeks shown';

void main() {
  testWidgets('zero weeks are a quiet stub, never the error colour', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const AppBarChart(bars: [], semanticLabel: _label)),
    );
    await tester.pumpWidget(
      _app(AppBarChart(bars: _bars, semanticLabel: _label, target: 5)),
    );
    await tester.pumpAndSettle();
    final scheme =
        Theme.of(tester.element(find.byType(AppBarChart))).colorScheme;
    final data = tester.widget<BarChart>(find.byType(BarChart)).data;
    expect(data.barGroups.length, 12);
    final rods = [for (final g in data.barGroups) g.barRods.single];
    expect(rods[0].toY, greaterThan(0), reason: 'a visible stub');
    expect(rods[0].color, scheme.surfaceContainerHighest);
    expect(rods[1].color, scheme.primary);
    expect(rods.any((r) => r.color == scheme.error), isFalse);
    expect(data.extraLinesData.horizontalLines.single.y, 5);
    expect(data.extraLinesData.horizontalLines.single.dashArray, isNotNull);
  });

  testWidgets('one label for screen readers', (tester) async {
    final h = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(AppBarChart(bars: _bars, semanticLabel: _label)),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(_label), findsOneWidget);
    h.dispose();
  });

  testWidgets('reduce motion: drawn at once', (tester) async {
    await tester.pumpWidget(
      _app(AppBarChart(bars: _bars, semanticLabel: _label), reduce: true),
    );
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('RTL ambient keeps the plot LTR; 200% text does not overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        AppBarChart(bars: _bars, semanticLabel: _label, target: 5),
        dir: TextDirection.rtl,
        scale: 2,
      ),
    );
    await tester.pumpAndSettle();
    final dir = tester.widget<Directionality>(
      find
          .ancestor(
            of: find.byType(BarChart),
            matching: find.byType(Directionality),
          )
          .first,
    );
    expect(dir.textDirection, TextDirection.ltr);
    expect(tester.takeException(), isNull);
  });

  // Final review I2: real week labels never overprint, even at 200%.
  for (final scale in [1.0, 2.0]) {
    testWidgets('date labels at ${scale}x do not overlap', (tester) async {
      final start = DateTime(2026, 9, 14);
      final bars = [
        for (var i = 0; i < 12; i++)
          (label: MyDateFormat.toDayMonth(start.add(Duration(days: 7 * i))), value: (i % 4).toDouble()),
      ];
      await tester.pumpWidget(_app(AppBarChart(bars: bars, semanticLabel: _label, target: 5), scale: scale));
      await tester.pumpAndSettle();
      final labels = find.descendant(of: find.byType(BarChart), matching: find.byType(Text));
      final rects = [for (final e in labels.evaluate()) tester.getRect(find.byWidget(e.widget))];
      expect(rects.length, greaterThanOrEqualTo(2), reason: 'the newest and at least one more');
      for (var i = 0; i < rects.length; i++) {
        for (var j = i + 1; j < rects.length; j++) {
          expect(rects[i].overlaps(rects[j]), isFalse, reason: 'label $i overlaps label $j at ${scale}x');
        }
      }
      // The newest week is always named.
      expect(find.text(bars.last.label), findsOneWidget);
    });
  }
}
