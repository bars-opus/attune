// Dictation (plan 2026-12-03, Task 10): property test for the Quill target.
// Random interleavings of begin / partial / final / keep / user-type /
// user-delete / user-select / error, applied through the controller the way
// the editor applies them (replaceText, updateSelection). 200 seeded runs x
// up to 40 events, Random(20261205).
//
// Text is made of identity tokens (`<101>`, typed ones from `<500>`), so X1
// is checked by identity: a token is never duplicated, and is gone only when
// the person deleted it or a session's words replaced the selection it was
// in. X2: a partial never changes what a save would send, and nothing a
// save sends carries the provisional colour. X4: discard returns exactly the
// text before it. History: undoing everything returns the begin text.
import 'dart:convert';
import 'dart:math';

import 'package:attune/core/dictation/dictation_machine.dart' hide Feedback;
import 'package:attune/core/dictation/quill_dictation_target.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_dictation_handle.dart';

const _seed = 20261205;
const _runs = 200;
const _maxEvents = 40;

// Dictated words never contain token characters (digits, < >).
const _wordPool = [
  '',
  '  ',
  'milk',
  'buy milk',
  'And eggs',
  'the plan',
  'hello world again',
  ', thanks',
  'éclair',
  '👍 ok',
  'end.',
  'a b c d e f',
];
const _langs = ['en', 'de', 'fr'];
const _reasons = [
  DictationStopReason.tappedOutside,
  DictationStopReason.focusLost,
  DictationStopReason.submitted,
  DictationStopReason.routeLeft,
];

final _token = RegExp(r'<\d+>');

String _plainOf(List<dynamic> ops) =>
    Document.fromJson(List<Map<String, dynamic>>.from(ops)).toPlainText();

List<String> _tokensIn(String s) =>
    _token.allMatches(s).map((m) => m.group(0)!).toList();

/// Tokens overlapping [start, end) of [s].
Set<String> _tokensOverlapping(String s, int start, int end) => {
  for (final m in _token.allMatches(s))
    if (m.start < end && m.end > start) m.group(0)!,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('random sessions keep X1, X2, X4 and history', () async {
    final rnd = Random(_seed);
    var typedId = 500;
    for (var run = 0; run < _runs; run++) {
      final focus = FocusNode();
      // The begin text: 0..6 original tokens, one of them bold.
      final originals = [
        for (var i = 0; i < rnd.nextInt(7); i++) '<${100 + i}>',
      ];
      final ops = <Map<String, dynamic>>[];
      for (var i = 0; i < originals.length; i++) {
        final sep = i == 0 ? '' : (rnd.nextBool() ? ' ' : '. ');
        if (sep.isNotEmpty) ops.add({'insert': sep});
        ops.add({
          'insert': originals[i],
          if (rnd.nextInt(3) == 0) 'attributes': {'bold': true},
        });
      }
      ops.add({'insert': '\n'});
      final beginPlain = Document.fromJson(ops).toPlainText();
      final c = QuillController(
        document: Document.fromJson(ops),
        selection: TextSelection.collapsed(
          offset: rnd.nextInt(beginPlain.length),
        ),
      );
      final t = QuillDictationTarget(
        controller: c,
        focusNode: focus,
        maxPlainChars: () => 60 + rnd.nextInt(40),
      );
      FakeDictationHandle? h;
      final created = <String>{...originals};
      final userDeleted = <String>{};
      final replaceable = <String>{};
      final log = <String>[];

      String committed() => _plainOf(t.committedOps());
      String reason(String what) =>
          'seed $_seed run $run event ${log.length}: $what\n${log.join('\n')}';

      final events = 1 + rnd.nextInt(_maxEvents);
      for (var e = 0; e < events; e++) {
        final plain = c.document.toPlainText();
        final last = plain.length - 1; // the final newline stays
        final before = committed();
        final undoBefore = c.document.history.stack.undo.length;
        final live = h != null && h.live;
        final kind = rnd.nextInt(8);
        var isPartial = false;
        var isDiscard = false;
        switch (kind) {
          case 0: // begin (a second tap stops the first session first)
            if (live) h.keepWords(DictationStopReason.tappedOutside);
            h = FakeDictationHandle(t, languageCode: _langs[rnd.nextInt(3)])
              ..begin();
            log.add('begin ${c.selection}');
          case 1: // partial
            if (!live) continue;
            final w = _wordPool[rnd.nextInt(_wordPool.length)];
            if (!t.hasRun) {
              final sel = c.selection;
              replaceable.addAll(_tokensOverlapping(plain, sel.start, sel.end));
            }
            h.partial(w);
            isPartial = true;
            log.add('partial "$w"');
          case 2: // final
            if (!live) continue;
            final w = rnd.nextBool()
                ? h.words
                : _wordPool[rnd.nextInt(_wordPool.length)];
            if (!t.hasRun) {
              final sel = c.selection;
              replaceable.addAll(_tokensOverlapping(plain, sel.start, sel.end));
            }
            h.finalWords(w);
            log.add('final "$w"');
          case 3: // a stop that keeps the words
            if (!live) continue;
            h.keepWords(_reasons[rnd.nextInt(_reasons.length)]);
            log.add('keep');
          case 4: // the person types at a painted offset
            final token = '<${typedId++}>';
            // Never inside an existing token (that would split its identity).
            final spots = [
              for (var i = 0; i <= last; i++)
                if (!_token.allMatches(plain).any((m) => m.start < i && i < m.end)) i,
            ];
            final at = spots[rnd.nextInt(spots.length)];
            c.replaceText(at, 0, token, TextSelection.collapsed(offset: at + token.length));
            created.add(token);
            log.add('type $token at $at');
          case 5: // the person deletes a whole token or one other character
            final tokens = _token.allMatches(plain).toList();
            int start;
            int len;
            if (tokens.isNotEmpty && rnd.nextBool()) {
              final m = tokens[rnd.nextInt(tokens.length)];
              start = m.start;
              len = m.end - m.start;
            } else {
              final free = [
                for (var i = 0; i < last; i++)
                  if (!RegExp(r'[<>\d]').hasMatch(plain[i])) i,
              ];
              if (free.isEmpty) continue;
              start = free[rnd.nextInt(free.length)];
              len = 1;
              // Never split a surrogate pair.
              if (start + 1 < last &&
                  plain.codeUnitAt(start) >= 0xD800 &&
                  plain.codeUnitAt(start) <= 0xDBFF) {
                len = 2;
              } else if (plain.codeUnitAt(start) >= 0xDC00 &&
                  plain.codeUnitAt(start) <= 0xDFFF) {
                continue;
              }
            }
            userDeleted.addAll(_tokensOverlapping(plain, start, start + len));
            c.replaceText(start, len, '', TextSelection.collapsed(offset: start));
            log.add('delete $start+$len');
          case 6: // the person taps or selects
            final a = rnd.nextInt(last + 1);
            final b = rnd.nextBool() ? a : rnd.nextInt(last + 1);
            c.updateSelection(
              TextSelection(baseOffset: a, extentOffset: b),
              ChangeSource.local,
            );
            log.add('select $a..$b');
          case 7: // an error: live words are discarded
            if (!live) continue;
            h.live = false;
            t.dictationDiscard();
            isDiscard = true;
            log.add('error');
        }
        // Let the document's change stream deliver, as between frames.
        await Future<void>.delayed(Duration.zero);

        final now = committed();
        final raw = jsonEncode(c.document.toDelta().toJson());
        if (isPartial) {
          expect(now, before, reason: reason('X2: a partial changed the saved text'));
          expect(
            c.document.history.stack.undo.length,
            undoBefore,
            reason: reason('a partial entered history'),
          );
        }
        if (isDiscard) {
          expect(now, before, reason: reason('X4: discard changed the text'));
        }
        expect(
          jsonEncode(stripDictationProvisional(t.committedOps())),
          isNot(contains(kDictationProvisionalToken)),
          reason: reason('X2: provisional colour in what a save sends'),
        );
        if (!t.hasRun) {
          expect(raw, isNot(contains(kDictationProvisionalToken)),
              reason: reason('a run left behind'));
          expect(now, c.document.toPlainText(), reason: reason('saved != shown'));
        }
        // X1 by identity.
        final present = _tokensIn(now);
        expect(present.toSet().length, present.length,
            reason: reason('X1: a token duplicated in "$now"'));
        for (final tok in created) {
          if (userDeleted.contains(tok) || replaceable.contains(tok)) continue;
          expect(present, contains(tok), reason: reason('X1: $tok lost in "$now"'));
        }
      }
      if (h != null && h.live) h.keepWords(DictationStopReason.routeLeft);
      t.detach();
      await Future<void>.delayed(Duration.zero);
      while (c.hasUndo) {
        c.undo();
      }
      expect(c.document.toPlainText(), beginPlain,
          reason: reason('undoing everything did not return the begin text'));
      c.dispose();
      focus.dispose();
    }
  });
}
