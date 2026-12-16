import 'package:attune/core/widgets/rolling_duration.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// AnimatedRollingCounter renders each digit as its own Text so it can roll
/// them independently, so the timer is read off the tree in order rather
/// than matched as one string.
String _read(WidgetTester tester) {
  final texts = tester.widgetList<Text>(
    find.descendant(
      of: find.byType(RollingDuration),
      matching: find.byType(Text),
    ),
  );
  return texts.map((t) => t.data ?? '').join();
}

Widget _wrap(Duration d) =>
    MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: Scaffold(body: Center(child: RollingDuration(value: d))));

void main() {
  testWidgets('under a minute reads as plain seconds', (tester) async {
    await tester.pumpWidget(_wrap(const Duration(seconds: 43)));
    expect(_read(tester), '43');
  });

  testWidgets('past a minute reads as m:ss', (tester) async {
    await tester.pumpWidget(_wrap(const Duration(seconds: 700)));
    expect(_read(tester), '11:40');
  });

  testWidgets('seconds are zero-padded against the colon', (tester) async {
    await tester.pumpWidget(_wrap(const Duration(seconds: 65)));
    expect(_read(tester), '1:05');
  });

  testWidgets('a changed value rolls rather than cutting', (tester) async {
    await tester.pumpWidget(_wrap(const Duration(seconds: 8)));
    expect(_read(tester), '8');

    await tester.pumpWidget(_wrap(const Duration(seconds: 9)));
    await tester.pump(const Duration(milliseconds: 40));

    // Both the outgoing and incoming digits are mounted while the roll
    // runs; a plain Text swap would only ever show one of them.
    final mid = _read(tester);
    expect(
      mid.contains('8') && mid.contains('9'),
      isTrue,
      reason: 'saw "$mid" — the digit cut instead of rolling',
    );
  });

  // Owner 2026-12-12: a playing voice note's "0:06" sat crooked — the colon
  // and the padding 0 are plain text, the digits sit in fixed slots, and the
  // row centred their boxes instead of lining up their letters.
  for (final reduceMotion in [false, true]) {
  testWidgets('every character of 0:06 sits on one baseline'
      '${reduceMotion ? ' (reduce motion)' : ''}', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder:
            (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(disableAnimations: reduceMotion),
              child: child!,
            ),
        home: Scaffold(
          body: Center(
            child: RollingDuration(
              value: const Duration(seconds: 6),
              alwaysShowMinutes: true,
              // The voice bubble's style: bodySmall, whose line height is
              // taller than a digit slot.
              style: const TextStyle(fontSize: 12, height: 1.33),
            ),
          ),
        ),
      ),
    );

    // One style throughout, so the glyph line's top stands for its
    // baseline.
    double baselineOf(Element e) {
      final paragraph = e.findRenderObject()! as RenderParagraph;
      final glyph =
          paragraph
              .getBoxesForSelection(
                const TextSelection(baseOffset: 0, extentOffset: 1),
              )
              .first;
      return paragraph.localToGlobal(Offset.zero).dy + glyph.top;
    }

    final texts =
        find
            .descendant(
              of: find.byType(RollingDuration),
              matching: find.byType(Text),
            )
            .evaluate()
            .toList();
    expect(texts, hasLength(4));
    final first = baselineOf(texts.first);
    for (final t in texts.skip(1)) {
      expect(baselineOf(t), moreOrLessEquals(first, epsilon: 0.01));
    }
  });
  }
}
