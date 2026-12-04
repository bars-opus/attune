// Dictation (plan 2026-12-03, Task 2): property test for the text merge.
// Random interleavings of begin / partial / final / user-type / user-delete
// / user-select / error over random texts. Every char carries an identity
// so X1 (typed text never lost or duplicated) is checked by id, not text.
// 500 seeded runs x up to 40 events, Random(20261204). Invariants X1–X7 of
// Scoping A; X8 (one undo step) is widget-level (Tasks 7 and 10).
import 'dart:math';

import 'package:attune/core/dictation/dictation_merge.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _seed = 20261204;
const _runs = 500;
const _maxEvents = 40;

const _alphabet = ['a', 'b', ' ', 'c', 'd', '.', '\n', ',', 'é', '👍'];
const _wordPool = [
  '',
  '  ',
  'milk',
  'buy milk',
  'And eggs',
  'the plan',
  'Und dann',
  'hello world again',
  ', thanks',
  'éclair',
  '👍 ok',
  'x\ty',
  '(note',
  'end.',
  'a b c d e f',
];
const _typePool = ['x', 'ab', ' ', '.', 'é', '👍', 'Q'];
const _langs = ['en', 'de', 'fr'];

class _C {
  _C(this.id, this.ch, {this.user = false});
  final int id;
  final String ch; // one code point
  final bool user;
}

final _alnum = RegExp(r'[\p{L}\p{N}]', unicode: true);

bool _isAlnum(String? ch) => ch != null && _alnum.hasMatch(ch);

List<String> _runesOf(String s) =>
    s.runes.map((r) => String.fromCharCode(r)).toList();

/// UTF-16 offsets of every rune boundary in [s] (0 and s.length included).
List<int> _boundaries(String s) {
  final out = [0];
  var o = 0;
  for (final r in _runesOf(s)) {
    o += r.length;
    out.add(o);
  }
  return out;
}

bool _sentenceStart(String before) {
  var t = before;
  while (t.endsWith(' ') || t.endsWith('\t')) {
    t = t.substring(0, t.length - 1);
  }
  if (t.isEmpty) return true;
  return const {'.', '!', '?', '…', '\n'}.contains(t[t.length - 1]);
}

String? _runeBefore(String s, int offset) {
  if (offset <= 0) return null;
  final runes = _runesOf(s.substring(0, offset));
  return runes.last;
}

String? _runeAt(String s, int offset) {
  if (offset >= s.length) return null;
  return _runesOf(s.substring(offset)).first;
}

void main() {
  test('X1–X7 hold over $_runs random sessions (seed $_seed)', () {
    final rnd = Random(_seed);
    var nextId = 0;
    var commits = 0, discards = 0, partials = 0, edits = 0, reanchors = 0;

    for (var run = 0; run < _runs; run++) {
      // The harness's own copy of the field: one entry per code point.
      final h = <_C>[];
      final deletedUserIds = <int>{};
      final initialLength = rnd.nextInt(61);
      for (var i = 0; i < initialLength; i++) {
        h.add(_C(nextId++, _alphabet[rnd.nextInt(_alphabet.length)]));
      }
      String hText() => h.map((c) => c.ch).join();
      int runeIndexOf(int offset, String why) {
        var o = 0;
        for (var i = 0; i < h.length; i++) {
          if (o == offset) return i;
          o += h[i].ch.length;
        }
        if (o == offset) return h.length;
        fail('seed $_seed run $run: offset $offset is not a boundary ($why)');
      }

      DictationTextSession? session;
      final log = <void Function(DictationTextSession)>[];
      late TextEditingValue beginValue;
      late String lang;
      int? maxCp;
      var beginSel = <int>{};
      var touched = false;
      var lastWords = '';

      DictationTextSession replay() {
        final copy = DictationTextSession.begin(
          beginValue,
          languageCode: lang,
          maxCodePoints: maxCp,
        );
        for (final op in log) {
          op(copy);
        }
        return copy;
      }

      void checkCommit(
        DictationCommitResult r,
        String modelBefore,
        String where,
      ) {
        final reason = 'seed $_seed run $run $where';
        final text = r.value.text;
        final a = r.inserted.start;
        final insLen = r.inserted.end - a;
        final ht = hText();
        final removedLen = ht.length - (text.length - insLen);
        expect(removedLen, greaterThanOrEqualTo(0), reason: '$reason X1 size');
        expect(
          text.substring(0, a),
          ht.substring(0, a),
          reason: '$reason X1 prefix',
        );
        expect(
          text.substring(a + insLen),
          ht.substring(a + removedLen),
          reason: '$reason X1 suffix',
        );
        // X1: only untouched ids from the begin selection are removed.
        final ri = runeIndexOf(a, 'removed start');
        final rj = runeIndexOf(a + removedLen, 'removed end');
        for (final c in h.sublist(ri, rj)) {
          expect(
            beginSel.contains(c.id) && !touched,
            isTrue,
            reason:
                '$reason X1 removed id ${c.id} (${c.ch}) '
                'touched=$touched',
          );
        }
        final inserted = text.substring(a, a + insLen);
        h.replaceRange(
          ri,
          rj,
          _runesOf(inserted).map((ch) => _C(nextId++, ch)),
        );
        expect(hText(), text, reason: '$reason harness');
        final ids = h.map((c) => c.id).toList();
        expect(ids.toSet().length, ids.length, reason: '$reason X1 dup');

        if (insLen > 0) {
          // X5 joins: no double space, no two letters glued.
          final l = _runeBefore(text, a);
          final first = _runesOf(inserted).first;
          final last = _runesOf(inserted).last;
          final rr = _runeAt(text, a + insLen);
          expect(l == ' ' && first == ' ', isFalse, reason: '$reason X5 L');
          expect(
            _isAlnum(l) && _isAlnum(first),
            isFalse,
            reason: '$reason X5 glue L "$l$first"',
          );
          expect(last == ' ' && rr == ' ', isFalse, reason: '$reason X5 R');
          expect(
            _isAlnum(last) && _isAlnum(rr),
            isFalse,
            reason: '$reason X5 glue R "$last$rr"',
          );
          // X6 capitals at a sentence start.
          if (_sentenceStart(text.substring(0, a))) {
            final firstWordRune = _runesOf(inserted.trimLeft()).first;
            final upper = firstWordRune.toUpperCase();
            if (upper != firstWordRune.toLowerCase() &&
                upper.runes.length == 1) {
              expect(firstWordRune, upper, reason: '$reason X6 "$inserted"');
            }
          }
        }
        // X7 budget.
        if (maxCp != null && modelBefore.runes.length <= maxCp) {
          expect(
            text.runes.length,
            lessThanOrEqualTo(maxCp),
            reason: '$reason X7',
          );
        }
        // X1: every user-typed char still there exactly once unless deleted.
        final alive = {
          for (final c in h)
            if (c.user) c.id,
        };
        for (final c in h.where((c) => c.user)) {
          expect(deletedUserIds.contains(c.id), isFalse, reason: reason);
        }
        expect(alive.length, h.where((c) => c.user).length, reason: reason);
        commits++;
      }

      for (var step = 0; step < _maxEvents; step++) {
        final where = 'step $step';
        final reason = 'seed $_seed run $run $where';
        if (session == null) {
          // begin: a random selection and budget.
          final ht = hText();
          final bounds = _boundaries(ht);
          final i = rnd.nextInt(bounds.length);
          final j = rnd.nextBool() ? i : i + rnd.nextInt(bounds.length - i);
          final base = rnd.nextBool();
          beginValue = TextEditingValue(
            text: ht,
            selection: TextSelection(
              baseOffset: base ? bounds[i] : bounds[j],
              extentOffset: base ? bounds[j] : bounds[i],
            ),
          );
          lang = _langs[rnd.nextInt(_langs.length)];
          final cp = ht.runes.length;
          maxCp = switch (rnd.nextInt(4)) {
            0 => null,
            1 => cp + rnd.nextInt(8),
            2 => cp + rnd.nextInt(40),
            _ => max(0, cp - rnd.nextInt(3)),
          };
          session = DictationTextSession.begin(
            beginValue,
            languageCode: lang,
            maxCodePoints: maxCp,
          );
          log.clear();
          beginSel = {for (final c in h.sublist(i, j)) c.id};
          touched = false;
          lastWords = '';
          continue;
        }
        final s = session;
        final roll = rnd.nextInt(100);
        if (roll < 32) {
          // partial
          final w = _wordPool[rnd.nextInt(_wordPool.length)];
          final before = s.value.text;
          s.partial(w);
          log.add((c) => c.partial(w));
          lastWords = w;
          partials++;
          // X2: provisional text never reaches the model.
          expect(s.value.text, before, reason: '$reason X2');
          // X3: painted equals what an interrupt commit would make now.
          final copy = replay();
          final r = copy.commit(
            lastWords,
            interrupted: true,
            userSelection: const TextSelection.collapsed(offset: 0),
            selectionOnly: true,
          );
          expect(s.paintedText, r.value.text, reason: '$reason X3');
        } else if (roll < 42) {
          // final
          final w =
              rnd.nextBool()
                  ? lastWords
                  : _wordPool[rnd.nextInt(_wordPool.length)];
          if (w.trim().isEmpty) {
            // The machine never commits blank words: it discards.
            final r = s.discard();
            expect(
              r,
              beginValue.copyWith(composing: TextRange.empty),
              reason: '$reason X4',
            );
            discards++;
          } else {
            final before = s.value;
            final r = s.commit(w, interrupted: false);
            checkCommit(r, before.text, '$where final');
            expect(
              r.value.selection,
              r.inserted.isCollapsed
                  // Nothing fitted: the field is exactly as it was.
                  ? before.selection
                  : TextSelection.collapsed(offset: r.inserted.end),
              reason: '$reason caret after words',
            );
          }
          session = null;
        } else if (roll < 66) {
          // type or delete, then the session ends (Decision 6).
          final old = s.value;
          final ht = hText();
          final bounds = _boundaries(ht);
          late TextEditingValue edited;
          late int userCaret;
          String? typed;
          if (roll < 54 || h.isEmpty) {
            final k = rnd.nextInt(bounds.length);
            typed = _typePool[rnd.nextInt(_typePool.length)];
            final at = bounds[k];
            // Touching the begin selection: typing between two of its chars.
            final ids = h.map((c) => c.id).toList();
            if (k > 0 &&
                k < h.length &&
                beginSel.contains(ids[k - 1]) &&
                beginSel.contains(ids[k])) {
              touched = true;
            }
            h.insertAll(
              k,
              _runesOf(typed).map((ch) => _C(nextId++, ch, user: true)),
            );
            userCaret = at + typed.length;
            edited = TextEditingValue(
              text: ht.substring(0, at) + typed + ht.substring(at),
              selection: TextSelection.collapsed(offset: userCaret),
            );
          } else {
            final i = rnd.nextInt(h.length);
            final j = i + 1 + rnd.nextInt(min(4, h.length - i));
            for (final c in h.sublist(i, j)) {
              if (beginSel.contains(c.id)) touched = true;
              if (c.user) deletedUserIds.add(c.id);
            }
            h.removeRange(i, j);
            userCaret = bounds[i];
            edited = TextEditingValue(
              text: ht.substring(0, bounds[i]) + ht.substring(bounds[j]),
              selection: TextSelection.collapsed(offset: userCaret),
            );
          }
          edits++;
          s.userEditedTo(old, edited);
          expect(s.value.text, edited.text, reason: '$reason model follows');
          if (lastWords.trim().isEmpty) {
            final r = s.discard();
            expect(r.text, hText(), reason: '$reason X4 after edit');
            discards++;
          } else {
            final before = s.value.text;
            final hAfterEdit = hText();
            final r = s.commit(
              lastWords,
              interrupted: true,
              userSelection: edited.selection,
            );
            checkCommit(r, before, '$where edit');
            // X3 (caret): the caret stays where the person left it.
            final c = r.value.selection.extentOffset;
            expect(r.value.selection.isCollapsed, isTrue, reason: reason);
            if (userCaret <= r.inserted.start) {
              expect(c, userCaret, reason: '$reason caret before words');
              expect(
                r.value.text.substring(0, c),
                hAfterEdit.substring(0, userCaret),
                reason: '$reason caret context',
              );
            } else {
              expect(
                r.value.text.substring(c),
                hAfterEdit.substring(userCaret),
                reason: '$reason caret after words',
              );
            }
            if (typed != null) {
              expect(
                r.value.text.substring(c - typed.length, c),
                typed,
                reason: '$reason caret right after the typed text',
              );
            }
          }
          session = null;
        } else if (roll < 90) {
          // tapSelect
          if (s.preview.isNotEmpty) {
            final painted = s.paintedText;
            final bounds = _boundaries(painted);
            final off = bounds[rnd.nextInt(bounds.length)];
            final before = s.value.text;
            final r = s.commit(
              lastWords,
              interrupted: true,
              userSelection: TextSelection.collapsed(offset: off),
              selectionOnly: true,
            );
            // X3: the tap was in painted space, which is the committed text.
            expect(r.value.text, painted, reason: '$reason X3 tap');
            expect(
              r.value.selection,
              TextSelection.collapsed(offset: off),
              reason: '$reason X3 tapped offset',
            );
            checkCommit(r, before, '$where tap');
            session = null;
          } else {
            final ht = hText();
            final bounds = _boundaries(ht);
            final i = rnd.nextInt(bounds.length);
            final j =
                rnd.nextInt(3) == 0 ? i + rnd.nextInt(bounds.length - i) : i;
            final sel = TextSelection(
              baseOffset: bounds[i],
              extentOffset: bounds[j],
            );
            expect(s.reanchor(sel), isTrue, reason: '$reason reanchor');
            log.add((c) => c.reanchor(sel));
            expect(s.value.text, ht, reason: reason);
            beginSel = {for (final c in h.sublist(i, j)) c.id};
            touched = false;
            reanchors++;
          }
        } else {
          // error → discard (X4)
          final r = s.discard();
          expect(s.userEdited, isFalse, reason: reason);
          expect(
            r,
            beginValue.copyWith(composing: TextRange.empty),
            reason: '$reason X4',
          );
          expect(r.text, hText(), reason: '$reason X4 text');
          discards++;
          session = null;
        }
      }
    }
    // The run exercised every path.
    expect(commits, greaterThan(500));
    expect(discards, greaterThan(200));
    expect(partials, greaterThan(1000));
    expect(edits, greaterThan(500));
    expect(reanchors, greaterThan(100));
  });
}
