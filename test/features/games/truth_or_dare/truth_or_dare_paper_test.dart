import 'dart:ui' show BoxHeightStyle;

import 'package:attune/features/games/platform/shell/game_answer_field.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_paper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/written.dart';

/// The paper an envelope holds (owner 2026-12-13): a ruled letter with the
/// question or the dare written on its lines.
void main() {
  setUpAll(() async => loadGameTestFonts());

  const prompt =
      'What is one small thing I do that makes an ordinary day feel a '
      'little better for you, and when did you first notice it?';

  Future<void> pump(
    WidgetTester tester, {
    String kind = 'truth',
    String? author,
    double textScale = 1,
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: TruthOrDarePaper(kind: kind, prompt: prompt, author: author),
          ),
        ),
        prefs: await testPrefs(),
        reduceMotion: true,
        textScale: textScale,
      ),
    );
    await tester.pump();
  }

  testWidgets('shows the prompt, its kind and who wrote it', (tester) async {
    await pump(tester, kind: 'dare', author: 'Ama');
    expect(find.text(prompt), findsOneWidget);
    expect(find.text('DARE'), findsOneWidget);
    expect(find.text('Written by Ama'), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('the prompt is written on the rules at text ${scale}x', (
      tester,
    ) async {
      await pump(tester, textScale: scale);
      final paragraph = tester.renderObject<RenderParagraph>(find.text(prompt));
      final boxes = paragraph.getBoxesForSelection(
        const TextSelection(baseOffset: 0, extentOffset: prompt.length),
        boxHeightStyle: BoxHeightStyle.strut,
      );
      final tops = boxes.map((box) => box.top).toSet().toList()..sort();
      expect(tops.length, greaterThan(2), reason: 'the prompt wraps');
      final lineHeight = tops[1] - tops[0];

      final rules = tester.widget<CustomPaint>(
        find.byKey(const Key('tod-paper-sheet')),
      );
      final painter = rules.painter! as TruthOrDarePaperPainter;
      // One rule a line of writing.
      expect(painter.ruleSpacing, moreOrLessEquals(lineHeight, epsilon: 0.5));

      // And each line's rule runs under its letters: in the lower part of
      // the line's box, not through the middle of the words.
      final sheet = tester.getTopLeft(find.byKey(const Key('tod-paper-sheet')));
      final text = tester.getTopLeft(find.text(prompt));
      final firstRule = sheet.dy + painter.firstRule;
      final firstLineTop = text.dy + tops.first;
      expect(
        (firstRule - firstLineTop) / lineHeight,
        inInclusiveRange(0.7, 1.0),
      );
    });
  }

  for (final kind in ['truth', 'dare']) {
    testWidgets('a $kind\'s paper is pinned at the top centre, in its '
        'envelope\'s colour, above its label (owner 2026-12-14)', (
      tester,
    ) async {
      await pump(tester, kind: kind);
      final pin = find.byKey(const Key('tod-paper-pin'));
      expect(pin, findsOneWidget);
      final sheet = tester.getRect(find.byKey(const Key('tod-paper-sheet')));
      final at = tester.getRect(pin);
      final stamp = tester.getRect(find.byKey(const Key('tod-paper-stamp')));
      expect(at.center.dx, closeTo(sheet.center.dx, 0.5));
      expect(at.top, greaterThanOrEqualTo(sheet.top));
      expect(at.bottom, lessThanOrEqualTo(stamp.top + 1));
      expect(
        tester.widget<TruthOrDarePin>(pin).color,
        truthOrDareAccent(kind),
      );
      // Decorative: nothing to read out.
      expect(find.semantics.byLabel(RegExp('pin', caseSensitive: false)),
          findsNothing);
    });
  }

  testWidgets('the label and the prompt are centred on the sheet', (
    tester,
  ) async {
    await pump(tester);
    final text = tester.getRect(find.text(prompt));
    final stamp = tester.getRect(find.byKey(const Key('tod-paper-stamp')));
    expect(stamp.center.dx, moreOrLessEquals(text.center.dx, epsilon: 1));
    expect(tester.widget<Text>(find.text(prompt)).textAlign, TextAlign.center);
  });

  group('the answer (owner 2026-12-13: written on the sheet)', () {
    late TextEditingController controller;
    setUp(() => controller = TextEditingController());
    tearDown(() => controller.dispose());

    Future<void> pumpAnswer(
      WidgetTester tester, {
      bool still = false,
      double textScale = 1,
    }) async {
      useSurface(tester, phone);
      final paper = TruthOrDarePaper(
        kind: 'truth',
        prompt: prompt,
        answer: TruthOrDarePaperAnswer(
          controller: controller,
          hint: 'Say it...',
          maxLength: 200,
          onChanged: (_) {},
        ),
      );
      await tester.pumpWidget(
        gameHost(
          Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: still ? TruthOrDarePaperStill(child: paper) : paper,
            ),
          ),
          prefs: await testPrefs(),
          reduceMotion: true,
          textScale: textScale,
        ),
      );
      await tester.pump();
    }

    testWidgets('a truth is answered on the paper itself', (tester) async {
      await pumpAnswer(tester);
      final sheet = find.byKey(const Key('tod-paper-sheet'));
      final field = find.descendant(
        of: sheet,
        matching: find.byType(TextField),
      );
      expect(field, findsOneWidget);
      expect(
        find.descendant(of: sheet, matching: find.text('Your answer')),
        findsOneWidget,
      );
      await tester.enterText(field, 'The way you laughed.');
      await tester.pump();
      expect(controller.text, 'The way you laughed.');
      expect(find.text('20/200'), findsOneWidget);
    });

    testWidgets('a paper with no answer has no field', (tester) async {
      await pump(tester, kind: 'dare');
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Your answer'), findsNothing);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('the answer is written on the rules at text ${scale}x', (
        tester,
      ) async {
        await pumpAnswer(tester, textScale: scale);
        final painter =
            tester
                    .widget<CustomPaint>(
                      find.byKey(const Key('tod-paper-sheet')),
                    )
                    .painter!
                as TruthOrDarePaperPainter;
        final sheet = tester.getTopLeft(
          find.byKey(const Key('tod-paper-sheet')),
        );
        final promptTop = tester.getTopLeft(find.text(prompt)).dy;
        // The field's first line starts a whole number of rules under the
        // prompt's first, so its writing sits on the rules as the prompt's
        // does.
        final fieldTop = tester.getTopLeft(find.byType(EditableText)).dy;
        final lines = (fieldTop - promptTop) / painter.ruleSpacing;
        expect(lines, moreOrLessEquals(lines.roundToDouble(), epsilon: 0.02));
        expect(sheet.dy, lessThan(fieldTop));
        // And each line it takes is one rule high.
        await tester.enterText(find.byType(TextField), 'a\nb\nc\nd\ne');
        await tester.pump();
        expect(
          tester.getSize(find.byType(EditableText)).height,
          moreOrLessEquals(painter.ruleSpacing * 5, epsilon: 0.5),
        );
      });
    }

    testWidgets('the folded copies hold no field and are the same size', (
      tester,
    ) async {
      controller.text = 'The way you laughed.';
      await pumpAnswer(tester);
      final open = tester.getSize(find.byKey(const Key('tod-paper-sheet')));
      await pumpAnswer(tester, still: true);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('The way you laughed.'), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const Key('tod-paper-sheet'))),
        open,
      );
      controller.text = '';
      await pumpAnswer(tester, still: true);
      expect(find.text('Say it...'), findsOneWidget);
    });

    testWidgets('what was said is written on the rules, with whose it is', (
      tester,
    ) async {
      useSurface(tester, phone);
      const said =
          'The way you hum when you cook, every single evening, without '
          'ever noticing that you are doing it.';
      await tester.pumpWidget(
        gameHost(
          const Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: TruthOrDarePaper(
                kind: 'truth',
                prompt: prompt,
                said: TruthOrDarePaperSaid(who: 'Ama', text: said),
              ),
            ),
          ),
          prefs: await testPrefs(),
          reduceMotion: true,
        ),
      );
      await tester.pump();
      expect(find.text('AMA'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      final painter =
          tester
                  .widget<CustomPaint>(find.byKey(const Key('tod-paper-sheet')))
                  .painter!
              as TruthOrDarePaperPainter;
      final lines =
          (tester.getTopLeft(find.text(said)).dy -
              tester.getTopLeft(find.text(prompt)).dy) /
          painter.ruleSpacing;
      expect(lines, moreOrLessEquals(lines.roundToDouble(), epsilon: 0.02));
      final height = tester.getSize(find.text(said)).height;
      final rows = height / painter.ruleSpacing;
      expect(rows, greaterThan(1.5));
      expect(rows, moreOrLessEquals(rows.roundToDouble(), epsilon: 0.02));
    });

    testWidgets('an answer being written shows its first letters, in the '
        'room of all of it', (tester) async {
      useSurface(tester, phone);
      const said = 'The way you hum when you cook, every single evening.';
      Future<Size> pumpSaid(Animation<double>? written) async {
        await tester.pumpWidget(
          gameHost(
            Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: TruthOrDarePaper(
                  kind: 'truth',
                  prompt: prompt,
                  said: TruthOrDarePaperSaid(
                    who: 'Ama',
                    text: said,
                    written: written,
                  ),
                ),
              ),
            ),
            prefs: await testPrefs(),
            reduceMotion: true,
          ),
        );
        await tester.pump();
        return tester.getSize(find.byKey(const Key('tod-paper-sheet')));
      }

      final whole = await pumpSaid(null);
      final half = await pumpSaid(const AlwaysStoppedAnimation(0.5));
      expect(half, whole);
      expect(truthOrDareWritten(tester), said.substring(0, said.length ~/ 2));
      // Read out whole, whatever is inked so far.
      expect(find.bySemanticsLabel(said), findsOneWidget);
      await pumpSaid(const AlwaysStoppedAnimation(0));
      expect(truthOrDareWritten(tester), '');
    });

    testWidgets('the field has no border, focused or not (owner 2026-12-13)', (
      tester,
    ) async {
      await pumpAnswer(tester);
      Iterable<BoxDecoration> boxes() => tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(GameAnswerField),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .where((box) => box.border != null || box.color != null);
      expect(boxes(), isEmpty);
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(boxes(), isEmpty);
      final decoration =
          tester.widget<TextField>(find.byType(TextField)).decoration!;
      expect(decoration.focusedBorder, InputBorder.none);
      // The cursor is what shows the focus.
      expect(tester.widget<EditableText>(find.byType(EditableText)).showCursor,
          isTrue);
    });

    testWidgets('the stamp is filled in its envelope\'s colour', (
      tester,
    ) async {
      for (final (kind, colour) in [
        ('truth', const Color(0xFF1F3A6E)),
        ('dare', const Color(0xFF7A1C2E)),
      ]) {
        await pump(tester, kind: kind);
        final stamp = tester.widget<DecoratedBox>(
          find.byKey(const Key('tod-paper-stamp')),
        );
        expect((stamp.decoration as BoxDecoration).color, colour, reason: kind);
        expect(
          tester.widget<Text>(find.text(kind.toUpperCase())).style!.color,
          const Color(0xFFFFFFFF),
          reason: kind,
        );
      }
    });
  });

  testWidgets('no margin: the writing sits evenly between the edges', (
    tester,
  ) async {
    await pump(tester);
    final sheet = tester.getRect(find.byKey(const Key('tod-paper-sheet')));
    final words = tester.getRect(find.text(prompt));
    // The prompt is centred, so the column it is laid out in is what
    // shows the inset: as wide on the left as on the right.
    final column = tester.getRect(
      find
          .ancestor(of: find.text(prompt), matching: find.byType(Column))
          .first,
    );
    expect(words.left, greaterThanOrEqualTo(column.left));
    expect(
      column.left - sheet.left,
      moreOrLessEquals(sheet.right - column.right, epsilon: 0.5),
    );
  });
}
