// Dictation (plan 2026-12-03, Task 10): the Quill target. Provisional words
// sit in the document as a silent run outside history; every save strips
// them; a commit is one undo step that keeps the surrounding formatting.
import 'dart:convert';

import 'package:attune/core/dictation/dictation_machine.dart' hide Feedback;
import 'package:attune/core/dictation/quill_dictation_target.dart';
import 'package:attune/features/planning/domain/delta_sanitizer.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_dictation_handle.dart';

QuillController _controller({int caret = 8}) => QuillController(
  document: Document.fromJson([
    {'insert': 'Buy '},
    {
      'insert': 'eggs',
      'attributes': {'bold': true},
    },
    {'insert': '\n'},
  ]),
  selection: TextSelection.collapsed(offset: caret),
);

bool _hasRun(QuillController c) =>
    jsonEncode(c.document.toDelta().toJson()).contains(kDictationProvisionalToken);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FocusNode focus;
  setUp(() => focus = FocusNode());
  tearDown(() => focus.dispose());

  QuillDictationTarget target(QuillController c, {int max = 10000}) =>
      QuillDictationTarget(
        controller: c,
        focusNode: focus,
        maxPlainChars: () => max,
      );

  test('partials sit in the document as a provisional run, outside history', () {
    final c = _controller();
    final undoBefore = c.document.history.stack.undo.length;
    final t = target(c);
    final h = FakeDictationHandle(t)..begin();
    h.partial('and');
    h.partial('and milk');
    expect(c.document.toPlainText(), 'Buy eggs and milk\n');
    expect(_hasRun(c), isTrue);
    expect(t.hasRun, isTrue);
    expect(c.document.history.stack.undo.length, undoBefore);
    expect(c.hasUndo, isFalse);
    expect(c.selection, const TextSelection.collapsed(offset: 17));
  });

  test('strip removes the run: what a save sends has no provisional words', () {
    final c = _controller();
    final t = target(c);
    FakeDictationHandle(t)
      ..begin()
      ..partial('and milk');
    final ops = sanitizeDelta(
      stripDictationProvisional(c.document.toDelta().toJson()),
    ).ops;
    expect(deltaPlainText(ops), 'Buy eggs');
    expect(jsonEncode(ops), isNot(contains(kDictationProvisionalToken)));
    expect(jsonEncode(ops), contains('"bold":true'));
  });

  test('commit is one undo step and keeps surrounding formatting', () {
    final c = _controller();
    final undoBefore = c.document.history.stack.undo.length;
    final t = target(c);
    final h = FakeDictationHandle(t)..begin();
    h.partial('and milk');
    h.finalWords('and milk');
    expect(c.document.toPlainText(), 'Buy eggs and milk\n');
    expect(_hasRun(c), isFalse);
    expect(t.isDictating, isFalse);
    expect(c.document.history.stack.undo.length, undoBefore + 1);
    expect(c.selection, const TextSelection.collapsed(offset: 17));
    c.undo();
    expect(c.document.toPlainText(), 'Buy eggs\n');
    expect(c.document.toDelta().toJson(), [
      {'insert': 'Buy '},
      {
        'insert': 'eggs',
        'attributes': {'bold': true},
      },
      {'insert': '\n'},
    ]);
  });

  test(
    'replacing a selection: discard brings the selected words and their formatting back',
    () {
      final c = _controller();
      c.updateSelection(
        const TextSelection(baseOffset: 4, extentOffset: 8),
        ChangeSource.local,
      );
      final t = target(c);
      final h = FakeDictationHandle(t)..begin();
      h.partial('milk');
      expect(c.document.toPlainText(), 'Buy milk\n');
      t.dictationDiscard();
      expect(c.document.toPlainText(), 'Buy eggs\n');
      expect(jsonEncode(c.document.toDelta().toJson()), contains('"bold":true'));
      expect(c.selection, const TextSelection(baseOffset: 4, extentOffset: 8));
      expect(c.hasUndo, isFalse);
      expect(t.isDictating, isFalse);
    },
  );

  test(
    'replacing a selection: the commit replaces it in one undo step',
    () {
      final c = _controller();
      c.updateSelection(
        const TextSelection(baseOffset: 4, extentOffset: 8),
        ChangeSource.local,
      );
      final t = target(c);
      final h = FakeDictationHandle(t)..begin();
      h.partial('milk');
      h.finalWords('milk');
      expect(c.document.toPlainText(), 'Buy milk\n');
      c.undo();
      expect(c.document.toPlainText(), 'Buy eggs\n');
    },
  );

  test(
    'typing while words show commits them first, then the typed text lands after them',
    () {
      final c = _controller();
      final t = target(c);
      final h = FakeDictationHandle(t)..begin();
      h.partial('and milk');
      // The editor sends the typed character at the caret, after the words.
      c.replaceText(17, 0, '!', const TextSelection.collapsed(offset: 18));
      expect(h.reasons, [DictationStopReason.userEdited]);
      expect(c.document.toPlainText(), 'Buy eggs and milk!\n');
      expect(_hasRun(c), isFalse);
      expect(t.isDictating, isFalse);
    },
  );

  test('a tap while words show commits them; before any words it only moves the anchor', () {
    final c = _controller();
    final t = target(c);
    final h = FakeDictationHandle(t)..begin();
    c.updateSelection(const TextSelection.collapsed(offset: 0), ChangeSource.local);
    expect(h.reasons, isEmpty);
    expect(t.isDictating, isTrue);
    h.partial('please');
    expect(c.document.toPlainText(), 'Please Buy eggs\n');
    c.updateSelection(const TextSelection.collapsed(offset: 2), ChangeSource.local);
    expect(h.reasons, [DictationStopReason.tappedInside]);
    expect(c.document.toPlainText(), 'Please Buy eggs\n');
    expect(_hasRun(c), isFalse);
    expect(c.selection, const TextSelection.collapsed(offset: 2));
  });

  test('typing before any words moves where they go', () {
    final c = _controller();
    final t = target(c);
    final h = FakeDictationHandle(t)..begin();
    c.replaceText(8, 0, '.', const TextSelection.collapsed(offset: 9));
    expect(h.reasons, isEmpty);
    h.partial('and milk');
    h.finalWords('and milk');
    expect(c.document.toPlainText(), 'Buy eggs. And milk\n');
  });

  test('detach with words showing keeps them', () {
    final c = _controller();
    final hookCalls = <int>[];
    c.onReplaceText = (i, l, d) {
      hookCalls.add(i);
      return true;
    };
    final t = target(c);
    final h = FakeDictationHandle(t)..begin();
    h.partial('and milk');
    t.detach();
    expect(h.reasons, [DictationStopReason.routeLeft]);
    expect(c.document.toPlainText(), 'Buy eggs and milk\n');
    expect(_hasRun(c), isFalse);
    // The previous hook is back, and still called.
    c.replaceText(0, 0, 'x', null);
    expect(hookCalls, isNotEmpty);
  });

  test('keepWordsNow says whether text was added', () {
    final c = _controller();
    final t = target(c);
    final h = FakeDictationHandle(t)..begin();
    expect(t.keepWordsNow(DictationStopReason.routeLeft), isFalse);
    expect(t.isDictating, isFalse);
    expect(c.document.toPlainText(), 'Buy eggs\n');
    final h2 = FakeDictationHandle(t)..begin();
    h2.partial('and milk');
    expect(t.keepWordsNow(DictationStopReason.routeLeft), isTrue);
    expect(c.document.toPlainText(), 'Buy eggs and milk\n');
    expect(h.reasons, [DictationStopReason.routeLeft]);
  });

  test('the budget cuts whole words and never the existing text', () {
    final c = _controller();
    // 'Buy eggs\n' is 9; room for ' and' (4) but not ' and milk'.
    final t = target(c, max: 14);
    final h = FakeDictationHandle(t)..begin();
    h.partial('and milk');
    expect(c.document.toPlainText(), 'Buy eggs and\n');
    final r = t.dictationCommit('and milk', interrupted: false);
    expect(r.truncated, isTrue);
    expect(c.document.toPlainText(), 'Buy eggs and\n');
  });

  test(
    'a save mid-session sends the text without the run, selection put back',
    () {
      final c = _controller();
      c.updateSelection(
        const TextSelection(baseOffset: 4, extentOffset: 8),
        ChangeSource.local,
      );
      final t = target(c);
      FakeDictationHandle(t)
        ..begin()
        ..partial('milk');
      final ops = sanitizeDelta(stripDictationProvisional(t.committedOps())).ops;
      expect(deltaPlainText(ops), 'Buy eggs');
      expect(jsonEncode(ops), contains('"bold":true'));
      expect(jsonEncode(ops), isNot(contains(kDictationProvisionalToken)));
      // The document itself is untouched by the read.
      expect(c.document.toPlainText(), 'Buy milk\n');
      t.dictationDiscard();
      expect(t.committedOps(), c.document.toDelta().toJson());
    },
  );

  test(
    'an undo that bypasses the hooks while words show never corrupts the text',
    () async {
      final c = _controller(caret: 0);
      c.replaceText(0, 0, 'X', const TextSelection.collapsed(offset: 1));
      c.updateSelection(
        const TextSelection.collapsed(offset: 9),
        ChangeSource.local,
      );
      final t = target(c);
      final h = FakeDictationHandle(t)..begin();
      h.partial('and milk');
      expect(c.document.toPlainText(), 'XBuy eggs and milk\n');
      c.undo(); // the hardware shortcut's path: straight to history
      await Future<void>.delayed(Duration.zero);
      expect(h.reasons, isNotEmpty);
      expect(t.isDictating, isFalse);
      expect(_hasRun(c), isFalse);
      expect(c.document.toPlainText(), 'Buy eggs and milk\n');
      expect(
        jsonEncode(c.document.toDelta().toJson()),
        // The words take the bold of the word before them (as typing would).
        '[{"insert":"Buy "},{"insert":"eggs and milk","attributes":{"bold":true}},{"insert":"\\n"}]',
      );
    },
  );

  test('stripDictationProvisional drops only provisional inserts', () {
    final out = stripDictationProvisional([
      {'insert': 'Hi '},
      {
        'insert': 'there',
        'attributes': {'color': kDictationProvisionalToken, 'bold': true},
      },
      {
        'insert': 'red',
        'attributes': {'color': 'pink'},
      },
      {'insert': '\n'},
    ]);
    expect(out, [
      {'insert': 'Hi '},
      {
        'insert': 'red',
        'attributes': {'color': 'pink'},
      },
      {'insert': '\n'},
    ]);
  });
}
