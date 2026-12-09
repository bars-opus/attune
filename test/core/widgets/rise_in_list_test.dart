// Items rise in one after another, as the survey's answers do.
import 'package:attune/core/widgets/rise_in_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _opacity(WidgetTester t, String text) =>
    t
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.text(text),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;

Widget _app({bool reduceMotion = false, Key? key}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Scaffold(
      body: RiseInList(
        key: key,
        children: const [Text('one'), Text('two'), Text('three')],
      ),
    ),
  ),
);

void main() {
  testWidgets('one after another, then all there', (t) async {
    await t.pumpWidget(_app());
    expect(_opacity(t, 'one'), 0);
    await t.pump(const Duration(milliseconds: 420));
    expect(_opacity(t, 'one'), greaterThan(_opacity(t, 'three')));
    await t.pumpAndSettle();
    expect(_opacity(t, 'three'), 1);
  });

  testWidgets('a new key plays it again', (t) async {
    await t.pumpWidget(_app(key: const ValueKey(0)));
    await t.pumpAndSettle();
    await t.pumpWidget(_app(key: const ValueKey(1)));
    expect(_opacity(t, 'one'), 0);
    await t.pumpAndSettle();
  });

  testWidgets('reduce motion: all there at once', (t) async {
    await t.pumpWidget(_app(reduceMotion: true));
    expect(_opacity(t, 'three'), 1);
  });
}
