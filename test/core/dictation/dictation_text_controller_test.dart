// Dictation (plan 2026-12-03, Task 7): the plain-field controller. Provisional
// words are painted lighter and never enter `.text`; a tap, typing, Done or
// leaving keeps them; one undo takes them back out; they settle to full.
import 'package:attune/core/dictation/dictation_config.dart';
import 'package:attune/core/dictation/dictation_machine.dart';
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_dictation_handle.dart';

Widget _app(Widget field) => MaterialApp(
  home: Scaffold(
    body: Padding(padding: const EdgeInsets.all(16), child: field),
  ),
);

TextSpan _painted(WidgetTester tester) =>
    tester.allRenderObjects.whereType<RenderEditable>().single.text!
        as TextSpan;

double _alphaOf(InlineSpan span) => (span as TextSpan).style!.color!.a;

void main() {
  testWidgets('partial words are painted lighter and are not in text', (
    tester,
  ) async {
    final c = DictationTextEditingController(text: 'Buy eggs');
    addTearDown(c.dispose);
    c.selection = const TextSelection.collapsed(offset: 8);
    await tester.pumpWidget(_app(TextField(controller: c)));
    final h = FakeDictationHandle(c)..begin();
    h.partial('and milk');
    await tester.pump();

    final span = _painted(tester);
    expect(span.children, hasLength(3));
    expect((span.children![0] as TextSpan).text, 'Buy eggs');
    expect((span.children![1] as TextSpan).text, ' and milk');
    expect(_alphaOf(span.children![1]), closeTo(kDictationProvisionalAlpha, 0.01));
    expect(c.text, 'Buy eggs');
    expect(c.dictationPreview, ' and milk');
    expect(c.isDictating, isTrue);
  });

  testWidgets(
    'tap after the provisional words commits them and places the caret where tapped',
    (tester) async {
      final c = DictationTextEditingController(text: 'Buy eggs');
      addTearDown(c.dispose);
      final f = FocusNode();
      addTearDown(f.dispose);
      await tester.pumpWidget(
        _app(
          TextField(
            controller: c,
            focusNode: f,
            onTap: c.onTapInsideWhileDictating,
          ),
        ),
      );
      f.requestFocus();
      await tester.pump();
      c.selection = const TextSelection.collapsed(offset: 8);
      final h = FakeDictationHandle(c)..begin();
      h.partial('milk');
      await tester.pump();
      // Past the painted words, at the end of the line.
      final box = tester.getRect(find.byType(EditableText));
      await tester.tapAt(Offset(box.right - 4, box.center.dy));
      await tester.pump(const Duration(milliseconds: 400));
      expect(c.text, 'Buy eggs milk');
      expect(c.selection, const TextSelection.collapsed(offset: 13));
      expect(h.reasons, [DictationStopReason.tappedInside]);
      expect(c.isDictating, isFalse);
    },
  );

  testWidgets(
    'a tap before the words commits them and keeps the tapped caret',
    (tester) async {
      final c = DictationTextEditingController(text: 'Buy eggs');
      addTearDown(c.dispose);
      final f = FocusNode();
      addTearDown(f.dispose);
      await tester.pumpWidget(
        _app(
          TextField(
            controller: c,
            focusNode: f,
            onTap: c.onTapInsideWhileDictating,
          ),
        ),
      );
      f.requestFocus();
      await tester.pump();
      c.selection = const TextSelection.collapsed(offset: 3);
      final h = FakeDictationHandle(c)..begin();
      h.partial('fresh');
      await tester.pump();
      final box = tester.getRect(find.byType(EditableText));
      await tester.tapAt(Offset(box.left + 1, box.center.dy));
      await tester.pump(const Duration(milliseconds: 400));
      expect(c.text, 'Buy fresh eggs');
      expect(c.selection, const TextSelection.collapsed(offset: 0));
      expect(h.reasons, [DictationStopReason.tappedInside]);
    },
  );

  testWidgets(
    'typing while words show puts the typed text before them and ends the session',
    (tester) async {
      final c = DictationTextEditingController(text: 'Buy eggs');
      addTearDown(c.dispose);
      await tester.pumpWidget(_app(TextField(controller: c)));
      c.selection = const TextSelection.collapsed(offset: 8);
      final h = FakeDictationHandle(c)..begin();
      h.partial('milk');
      // What the IME sends for one typed character at the caret.
      c.value = const TextEditingValue(
        text: 'Buy eggs,',
        selection: TextSelection.collapsed(offset: 9),
      );
      await tester.pump();
      expect(c.text, 'Buy eggs, milk');
      expect(c.selection, const TextSelection.collapsed(offset: 9));
      expect(h.reasons, [DictationStopReason.userEdited]);
      expect(c.isDictating, isFalse);
    },
  );

  testWidgets('one undo removes the dictated words', (tester) async {
    final c = DictationTextEditingController(text: 'Buy eggs');
    addTearDown(c.dispose);
    final u = UndoHistoryController();
    addTearDown(u.dispose);
    final f = FocusNode();
    addTearDown(f.dispose);
    await tester.pumpWidget(
      _app(TextField(controller: c, focusNode: f, undoController: u)),
    );
    f.requestFocus();
    await tester.pump();
    c.selection = const TextSelection.collapsed(offset: 8);
    await tester.pump(const Duration(milliseconds: 600));
    final h = FakeDictationHandle(c)..begin();
    h.partial('and');
    h.partial('and milk');
    h.finalWords('and milk');
    await tester.pump();
    expect(c.text, 'Buy eggs and milk');
    await tester.pump(const Duration(milliseconds: 600)); // undo's throttle
    u.undo();
    await tester.pump();
    expect(c.text, 'Buy eggs');
  });

  testWidgets('a platform commit tells the host once, with the words', (
    tester,
  ) async {
    final c = DictationTextEditingController(text: '');
    addTearDown(c.dispose);
    final told = <String>[];
    c.onDictationCommitted = told.add;
    await tester.pumpWidget(_app(TextField(controller: c)));
    final h = FakeDictationHandle(c)..begin();
    h.partial('buy milk');
    expect(told, isEmpty);
    h.finalWords('buy milk');
    expect(told, ['Buy milk']);
  });

  testWidgets('settle: the words fade from 0.5 to full', (tester) async {
    final c = DictationTextEditingController(text: 'Buy eggs');
    addTearDown(c.dispose);
    c.selection = const TextSelection.collapsed(offset: 8);
    await tester.pumpWidget(_app(TextField(controller: c)));
    final h = FakeDictationHandle(c)..begin();
    h.partial('milk');
    h.finalWords('milk');
    await tester.pump();
    expect(c.settlingRange, const TextRange(start: 8, end: 13));
    expect(c.settleProgress, 0);
    var span = _painted(tester);
    expect((span.children![1] as TextSpan).text, ' milk');
    expect(_alphaOf(span.children![1]), closeTo(0.5, 0.01));

    c.setSettleProgress(0.5);
    await tester.pump();
    span = _painted(tester);
    expect(_alphaOf(span.children![1]), closeTo(0.75, 0.01));

    c.setSettleProgress(1);
    await tester.pump();
    expect(c.settlingRange, isNull);
    expect(_painted(tester).text ?? '', anyOf('Buy eggs milk', ''));
    expect(_painted(tester).toPlainText(), 'Buy eggs milk');
  });

  testWidgets('typing during a settle ends it at once', (tester) async {
    final c = DictationTextEditingController(text: '');
    addTearDown(c.dispose);
    await tester.pumpWidget(_app(TextField(controller: c)));
    final h = FakeDictationHandle(c)..begin();
    h.finalWords('milk');
    expect(c.settlingRange, isNotNull);
    c.value = const TextEditingValue(
      text: 'Milk!',
      selection: TextSelection.collapsed(offset: 5),
    );
    expect(c.settlingRange, isNull);
  });

  testWidgets(
    'discard after an error leaves text and selection exactly as before',
    (tester) async {
      final c = DictationTextEditingController(text: 'Buy eggs');
      addTearDown(c.dispose);
      await tester.pumpWidget(_app(TextField(controller: c)));
      const before = TextSelection(baseOffset: 4, extentOffset: 8);
      c.selection = before;
      final h = FakeDictationHandle(c)..begin();
      h.partial('milk');
      expect(c.selection, const TextSelection.collapsed(offset: 4));
      c.dictationDiscard();
      await tester.pump();
      expect(c.text, 'Buy eggs');
      expect(c.selection, before);
      expect(c.isDictating, isFalse);
      expect(c.settlingRange, isNull);
    },
  );

  testWidgets('the hint hides while words show', (tester) async {
    final c = DictationTextEditingController();
    addTearDown(c.dispose);
    await tester.pumpWidget(_app(TextField(controller: c)));
    expect(c.hintWhileDictating('Title'), 'Title');
    final h = FakeDictationHandle(c)..begin();
    expect(c.hintWhileDictating('Title'), 'Title');
    h.partial('weekend away');
    expect(c.hintWhileDictating('Title'), isNull);
    h.finalWords('weekend away');
    expect(c.hintWhileDictating('Title'), 'Title');
  });

  testWidgets('a selection change before any words only moves where they go', (
    tester,
  ) async {
    final c = DictationTextEditingController(text: 'Buy eggs');
    addTearDown(c.dispose);
    await tester.pumpWidget(_app(TextField(controller: c)));
    c.selection = const TextSelection.collapsed(offset: 8);
    final h = FakeDictationHandle(c)..begin();
    c.selection = const TextSelection.collapsed(offset: 0);
    expect(h.reasons, isEmpty);
    expect(c.isDictating, isTrue);
    h.partial('please');
    h.finalWords('please');
    expect(c.text, 'Please Buy eggs');
  });

  testWidgets(
    'no exceptions with a preview at the start, middle and end of a 3-line field',
    (tester) async {
      const text = 'one two three four\nfive six seven\neight nine ten';
      final c = DictationTextEditingController(text: text);
      addTearDown(c.dispose);
      final f = FocusNode();
      addTearDown(f.dispose);
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 220,
            child: TextField(
              controller: c,
              focusNode: f,
              maxLines: 3,
              onTap: c.onTapInsideWhileDictating,
            ),
          ),
        ),
      );
      f.requestFocus();
      await tester.pump();
      final box = tester.getRect(find.byType(EditableText));
      final points = [
        for (final fy in [0.1, 0.5, 0.9])
          for (final fx in [0.02, 0.35, 0.7, 0.98])
            Offset(box.left + box.width * fx, box.top + box.height * fy),
      ];
      expect(points, hasLength(12));
      for (final at in [0, 24, text.length]) {
        for (final p in points) {
          c.value = TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: at),
          );
          final h = FakeDictationHandle(c)..begin();
          h.partial('a few more words heard just now');
          await tester.pump();
          await tester.tapAt(p);
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.takeException(), isNull, reason: 'anchor $at tap $p');
          if (c.isDictating) h.keepWords(DictationStopReason.focusLost);
          expect(c.text.contains('A few more words heard just now') ||
              c.text.contains('a few more words heard just now'), isTrue,
              reason: 'anchor $at tap $p: ${c.text}');
        }
      }
    },
  );

  testWidgets('disposed while dictating: the session is told the field is gone', (
    tester,
  ) async {
    final c = DictationTextEditingController(text: 'x');
    final h = FakeDictationHandle(c)..begin();
    h.partial('words');
    c.dispose();
    await tester.pump();
    expect(h.goneCalls, 1);
    // Late platform results reach nothing.
    c.dictationShowPartial('more');
    expect(c.dictationCommit('more', interrupted: false).text, isEmpty);
  });

  testWidgets(
    'disposed during a frame: the session hears after the frame, without errors',
    (tester) async {
      final c = DictationTextEditingController(text: 'x');
      final h = FakeDictationHandle(c)..begin();
      await tester.pumpWidget(_app(_Owner(controller: c)));
      await tester.pumpWidget(_app(const SizedBox()));
      expect(tester.takeException(), isNull);
      expect(h.goneCalls, 1);
    },
  );

  group('the field\'s own limits (review fix pass)', () {
    test('the field\'s maxLength cuts the words at a whole word', () {
      final c = DictationTextEditingController(text: 'Buy eggs')
        ..fieldMaxLength = 12
        ..selection = const TextSelection.collapsed(offset: 8);
      addTearDown(c.dispose);
      final h = FakeDictationHandle(c)..begin();
      h.partial('and milk');
      final r = c.dictationCommit('and milk', interrupted: false);
      expect(c.text, 'Buy eggs and');
      expect(r.truncated, isTrue);
    });

    test('the tighter of the two limits wins', () {
      final c = DictationTextEditingController(text: 'Buy eggs', maxCodePoints: 30)
        ..fieldMaxLength = 12
        ..selection = const TextSelection.collapsed(offset: 8);
      addTearDown(c.dispose);
      FakeDictationHandle(c).begin();
      c.dictationCommit('and milk', interrupted: false);
      expect(c.text, 'Buy eggs and');
    });

    test('a commit goes through the field\'s input formatters, as typing would', () {
      final c = DictationTextEditingController(text: '12')
        ..inputFormatters = [FilteringTextInputFormatter.digitsOnly]
        ..selection = const TextSelection.collapsed(offset: 2);
      addTearDown(c.dispose);
      final h = FakeDictationHandle(c)..begin();
      h.partial('34');
      final r = c.dictationCommit('34', interrupted: false);
      expect(c.text, '1234');
      expect(r.truncated, isFalse);
      expect(c.selection, const TextSelection.collapsed(offset: 4));
      final settling = c.settlingRange;
      expect(settling == null || settling.end <= c.text.length, isTrue);
    });
  });
}

/// Disposes the controller in its own dispose, as a screen does.
class _Owner extends StatefulWidget {
  const _Owner({required this.controller});
  final DictationTextEditingController controller;
  @override
  State<_Owner> createState() => _OwnerState();
}

class _OwnerState extends State<_Owner> {
  @override
  void dispose() {
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      TextField(controller: widget.controller);
}
