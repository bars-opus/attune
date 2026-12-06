// A small fact as a soft, fully rounded pill (owner 2026-12-06, after the
// "Coffee catch up" reference): no hard border, a quiet icon, plain words.
import 'package:attune/core/widgets/info_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {ThemeMode mode = ThemeMode.light}) => MaterialApp(
  theme: ThemeData(useMaterial3: true),
  darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
  themeMode: mode,
  home: Scaffold(body: Center(child: child)),
);

BoxDecoration _deco(WidgetTester t) =>
    t.widget<Container>(find.byKey(const ValueKey('info-pill-box'))).decoration!
        as BoxDecoration;

void main() {
  testWidgets('a stadium with a soft fill and no hard border; icon and words', (
    t,
  ) async {
    await t.pumpWidget(
      _app(const InfoPill(icon: Icons.event_rounded, label: 'Mar 20')),
    );
    expect(find.text('Mar 20'), findsOneWidget);
    expect(find.byIcon(Icons.event_rounded), findsOneWidget);
    final d = _deco(t);
    final size = t.getSize(find.byKey(const ValueKey('info-pill-box')));
    expect(
      (d.borderRadius! as BorderRadius).topLeft.x,
      greaterThanOrEqualTo(size.height / 2),
      reason: 'fully rounded',
    );
    expect(d.color, isNotNull);
    expect(d.border, isNull, reason: 'no hard border');
  });

  testWidgets('a leading widget instead of the icon (a progress ring)', (
    t,
  ) async {
    await t.pumpWidget(
      _app(
        const InfoPill(
          leading: SizedBox(key: ValueKey('ring'), width: 16, height: 16),
          label: '1 of 2 done',
        ),
      ),
    );
    expect(find.byKey(const ValueKey('ring')), findsOneWidget);
  });

  testWidgets('error tone: the words in the error colour', (t) async {
    await t.pumpWidget(
      _app(
        const InfoPill(
          icon: Icons.error_outline_rounded,
          label: "1 change couldn't be saved",
          error: true,
        ),
      ),
    );
    final text = t.widget<Text>(find.text("1 change couldn't be saved"));
    expect(
      text.style?.color,
      Theme.of(
        t.element(find.text("1 change couldn't be saved")),
      ).colorScheme.error,
    );
  });

  testWidgets('dismissible: a close button with its tooltip', (t) async {
    var gone = false;
    await t.pumpWidget(
      _app(
        InfoPill(
          label: 'x',
          onDismiss: () => gone = true,
          dismissTooltip: 'Dismiss',
        ),
      ),
    );
    await t.tap(find.byTooltip('Dismiss'));
    expect(gone, isTrue);
  });

  testWidgets('one screen-reader node with its words', (t) async {
    final s = t.ensureSemantics();
    await t.pumpWidget(
      _app(const InfoPill(icon: Icons.event_rounded, label: 'Mar 20')),
    );
    expect(find.bySemanticsLabel('Mar 20'), findsOneWidget);
    s.dispose();
  });

  testWidgets('dark mode: still a soft fill, words readable', (t) async {
    await t.pumpWidget(
      _app(const InfoPill(label: 'Mar 20'), mode: ThemeMode.dark),
    );
    expect(_deco(t).color, isNotNull);
  });

  testWidgets('with onTap: a button that runs it; without, not a button', (t) async {
    final handle = t.ensureSemantics();
    var taps = 0;
    await t.pumpWidget(_app(InfoPill(icon: Icons.event_rounded, label: 'Mar 20', onTap: () => taps++, tapHint: 'Show the date')));
    await t.tap(find.text('Mar 20'));
    expect(taps, 1);
    expect(
      t.getSemantics(find.byKey(const ValueKey('info-pill-box'))),
      containsSemantics(label: 'Mar 20', hint: 'Show the date', isButton: true, hasTapAction: true),
    );
    await t.pumpWidget(_app(const InfoPill(icon: Icons.event_rounded, label: 'Mar 20')));
    expect(find.byType(InkWell), findsNothing);
    handle.dispose();
  });

  testWidgets('a tappable pill meets the 48 tap target; the pill itself stays small', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(_app(InfoPill(icon: Icons.event_rounded, label: 'Mar 20', onTap: () {})));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    expect(t.getSize(find.byKey(const ValueKey('info-pill-box'))).height, lessThan(40));
    var taps = 0;
    await t.pumpWidget(_app(InfoPill(icon: Icons.event_rounded, label: 'Mar 20', onTap: () => taps++)));
    // Just above the pill, inside the 48: still a tap.
    final box = t.getRect(find.byKey(const ValueKey('info-pill-box')));
    await t.tapAt(Offset(box.center.dx, box.top - 4));
    expect(taps, 1);
    handle.dispose();
  });
}
