import 'package:attune/core/widgets/form_section_card.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => ScreenUtilInit(
  designSize: const Size(390, 844),
  builder: (_, __) => MaterialApp(home: Scaffold(body: child)),
);

void main() {
  testWidgets(
    'a flat card: title as a heading, how it works, then its fields',
    (t) async {
      final semantics = t.ensureSemantics();
      await t.pumpWidget(
        _app(
          const FormSectionCard(
            icon: Icons.event_rounded,
            title: 'When',
            hint: 'A due date puts it on your calendar.',
            children: [Text('No due date')],
          ),
        ),
      );
      expect(find.text('When'), findsOneWidget);
      expect(find.text('A due date puts it on your calendar.'), findsOneWidget);
      expect(find.text('No due date'), findsOneWidget);
      // No elevation: grouped, not floating.
      expect(t.widget<Card>(find.byType(Card)).elevation, 0);
      // The title is a heading screen readers can jump to.
      expect(
        t.getSemantics(find.text('When')),
        matchesSemantics(label: 'When', isHeader: true),
      );
      // The title comes before the hint, the hint before the fields.
      expect(
        t.getTopLeft(find.text('When')).dy,
        lessThan(
          t.getTopLeft(find.text('A due date puts it on your calendar.')).dy,
        ),
      );
      expect(
        t.getTopLeft(find.text('A due date puts it on your calendar.')).dy,
        lessThan(t.getTopLeft(find.text('No due date')).dy),
      );
      semantics.dispose();
    },
  );

  testWidgets('no hint: just the title and the fields', (t) async {
    await t.pumpWidget(
      _app(const FormSectionCard(title: 'Notes', children: [Text('x')])),
    );
    expect(find.text('Notes'), findsOneWidget);
    expect(find.byIcon(Icons.info_outline_rounded), findsNothing);
  });

  testWidgets('each field keeps its own screen-reader node, not one blob', (t) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(_app(const FormSectionCard(
      title: 'The item',
      hint: 'What it is.',
      children: [Text('Quantity'), Text('Unit')],
    )));
    expect(find.bySemanticsLabel('What it is.'), findsOneWidget);
    expect(find.bySemanticsLabel('Quantity'), findsOneWidget);
    expect(find.bySemanticsLabel('Unit'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the icon, title and how-it-works line are the app\'s InfoRowWidget', (t) async {
    await t.pumpWidget(_app(const FormSectionCard(
      icon: Icons.event_rounded,
      title: 'When',
      hint: 'A due date puts it on your calendar.',
      children: [Text('No due date')],
    )));
    final row = t.widget<InfoRowWidget>(find.byType(InfoRowWidget));
    expect(row.icon, Icons.event_rounded);
    expect(row.title, 'When');
    expect(row.subtitle, 'A due date puts it on your calendar.');
    expect(row.showDivider, isFalse);
  });

  testWidgets('headingBelow: only the hint, as plain text after the fields', (t) async {
    await t.pumpWidget(_app(const FormSectionCard(
      icon: Icons.event_rounded,
      title: 'When',
      hint: 'Pick the day.',
      headingBelow: true,
      children: [Text('Friday')],
    )));
    expect(t.getTopLeft(find.text('Pick the day.')).dy, greaterThan(t.getTopLeft(find.text('Friday')).dy));
    expect(find.text('When'), findsNothing);
    expect(find.byType(InfoRowWidget), findsNothing);
    expect(find.byIcon(Icons.event_rounded), findsNothing);
  });

  testWidgets('by default the heading sits above the fields', (t) async {
    await t.pumpWidget(_app(const FormSectionCard(
      title: 'When',
      children: [Text('Friday')],
    )));
    expect(t.getTopLeft(find.text('When')).dy, lessThan(t.getTopLeft(find.text('Friday')).dy));
  });
}
