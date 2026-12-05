// AppLineChart: a stepped line over time with an optional target, drawn in
// once (at once with reduce motion), LTR plot, one semantics label.
import 'package:attune/core/widgets/charts/app_line_chart.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _points = [
  (at: DateTime(2026, 12, 1), y: 0.0),
  (at: DateTime(2026, 12, 3), y: 30.0),
  (at: DateTime(2026, 12, 5), y: 35.0),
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

AppLineChart _chart({
  List<({DateTime at, double y})>? points,
  double? target,
}) => AppLineChart(
  points: points ?? _points,
  semanticLabel: 'From 0 on 1 Dec to 35 on 5 Dec, target 100',
  target: target,
  yLabel: (v) => v.round().toString(),
  xLabel: (d) => '${d.day}/${d.month}',
);

void main() {
  testWidgets('three points draw a stepped line', (tester) async {
    await tester.pumpWidget(_app(_chart()));
    await tester.pumpAndSettle();
    final data = tester.widget<LineChart>(find.byType(LineChart)).data;
    expect(data.lineBarsData.single.isStepLineChart, isTrue);
    expect(data.lineBarsData.single.spots.length, 3);
    expect(data.extraLinesData.horizontalLines, isEmpty);
  });

  testWidgets('a target draws a dashed line', (tester) async {
    await tester.pumpWidget(_app(_chart(target: 100)));
    await tester.pumpAndSettle();
    final lines =
        tester
            .widget<LineChart>(find.byType(LineChart))
            .data
            .extraLinesData
            .horizontalLines;
    expect(lines.single.y, 100);
    expect(lines.single.dashArray, isNotNull);
  });

  testWidgets('one point draws nothing', (tester) async {
    await tester.pumpWidget(_app(_chart(points: _points.take(1).toList())));
    expect(find.byType(LineChart), findsNothing);
  });

  testWidgets('one label for screen readers; the plot is excluded', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    await tester.pumpWidget(_app(_chart(target: 100)));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('From 0 on 1 Dec to 35 on 5 Dec, target 100'),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(AppLineChart),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
    h.dispose();
  });

  testWidgets('reduce motion: drawn at once', (tester) async {
    await tester.pumpWidget(_app(_chart(), reduce: true));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.byType(LineChart), findsOneWidget);
  });

  testWidgets('RTL ambient keeps the plot LTR; 200% text does not overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(_chart(target: 100), dir: TextDirection.rtl, scale: 2),
    );
    await tester.pumpAndSettle();
    final dir = tester.widget<Directionality>(
      find
          .ancestor(
            of: find.byType(LineChart),
            matching: find.byType(Directionality),
          )
          .first,
    );
    expect(dir.textDirection, TextDirection.ltr);
    expect(tester.takeException(), isNull);
  });
}
