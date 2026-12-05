// Owner 2026-12-04: every dropdown in the app opens the liquid glass menu.
// GlassSelect is the one select: a field (or a compact picker inside one)
// that shows the current choice and opens the glass menu with a tick on it.
import 'dart:ui' show SemanticsFlag;

import 'package:attune/core/ui/glass/glass.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(24), child: child))),
);

const _items = [(1, 'One'), (2, 'Two'), (3, 'Three')];

void main() {
  testWidgets('shows the choice, opens the glass menu with a tick on it, and picks', (tester) async {
    int? picked;
    await tester.pumpWidget(_app(GlassSelect<int>(
      value: 2,
      items: _items,
      decoration: const InputDecoration(labelText: 'Number'),
      onChanged: (v) => picked = v,
    )));
    expect(find.text('Two'), findsOneWidget);
    expect(find.text('Number'), findsOneWidget);
    await tester.tap(find.byType(GlassSelect<int>));
    await tester.pumpAndSettle();
    expect(find.byType(GlassMenuButton<int>), findsNothing, reason: 'the field itself opens it');
    expect(find.text('One'), findsOneWidget);
    final tick = find.byIcon(Icons.check_rounded);
    expect(tick, findsOneWidget);
    expect(tester.getCenter(tick).dy, moreOrLessEquals(tester.getCenter(find.text('Two').last).dy, epsilon: 2));
    await tester.tap(find.text('Three'));
    await tester.pumpAndSettle();
    expect(picked, 3);
    expect(find.text('One'), findsNothing, reason: 'closed');
  });

  testWidgets('a null choice is a real choice (e.g. "Not sure"), not a dismissal', (tester) async {
    var calls = 0;
    int? picked = 5;
    await tester.pumpWidget(_app(GlassSelect<int?>(
      value: 1,
      items: const [(null, 'Not sure'), (1, 'One')],
      onChanged: (v) {
        calls++;
        picked = v;
      },
    )));
    await tester.tap(find.byType(GlassSelect<int?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not sure'));
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(picked, isNull);
  });

  testWidgets('a tap outside chooses nothing', (tester) async {
    var calls = 0;
    await tester.pumpWidget(_app(GlassSelect<int>(value: 1, items: _items, onChanged: (_) => calls++)));
    await tester.tap(find.byType(GlassSelect<int>));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(calls, 0);
    expect(find.text('Two'), findsNothing);
  });

  testWidgets('disabled (no onChanged): it does not open', (tester) async {
    await tester.pumpWidget(_app(const GlassSelect<int>(value: 1, items: _items, onChanged: null)));
    await tester.tap(find.byType(GlassSelect<int>));
    await tester.pumpAndSettle();
    expect(find.text('Two'), findsNothing);
  });

  testWidgets('a long list opens scrolled to the current choice', (tester) async {
    await tester.pumpWidget(_app(GlassSelect<int>(
      value: 1950,
      items: [for (var y = 2026; y >= 1900; y--) (y, '$y')],
      decoration: const InputDecoration(labelText: 'Year'),
      onChanged: (_) {},
    )));
    await tester.tap(find.byType(GlassSelect<int>));
    await tester.pumpAndSettle();
    expect(find.text('1950').last.hitTestable(), findsOneWidget, reason: 'visible without scrolling');
    expect(find.byIcon(Icons.check_rounded).hitTestable(), findsOneWidget);
  });

  testWidgets('a screen reader hears a button with its label and choice', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(GlassSelect<int>(
      value: 2,
      items: _items,
      decoration: const InputDecoration(labelText: 'Number'),
      onChanged: (_) {},
    )));
    final data = tester.getSemantics(find.byType(GlassSelect<int>)).getSemanticsData();
    expect(data.hasFlag(SemanticsFlag.isButton), isTrue);
    expect(data.label, contains('Number'));
    expect('${data.label} ${data.value}', contains('Two'));
    handle.dispose();
  });

  testWidgets('compact (no decoration): no underline, 48 tall to tap', (tester) async {
    await tester.pumpWidget(_app(GlassSelect<int>(value: 2, items: _items, onChanged: (_) {})));
    expect(tester.getSize(find.byType(GlassSelect<int>)).height, greaterThanOrEqualTo(48));
    expect(find.byType(InputDecorator), findsNothing);
  });

  testWidgets('200% text: field and menu fit', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(_app(GlassSelect<int>(
      value: 2,
      items: _items,
      decoration: const InputDecoration(labelText: 'Number'),
      onChanged: (_) {},
    )));
    await tester.tap(find.byType(GlassSelect<int>));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
