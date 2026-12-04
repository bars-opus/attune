// Dictation (plan 2026-12-03, Task 2): the text merge, by example
// (Scoping A). The property test covers random interleavings.
import 'package:attune/core/dictation/dictation_merge.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

String ins(
  String text,
  int a,
  int b,
  String words, {
  String lang = 'en',
  int? max,
}) =>
    dictationInsertion(
      text,
      DictationAnchor(a, b),
      words,
      languageCode: lang,
      maxCodePoints: max,
    ).text;

TextEditingValue v(String text, int base, [int? extent]) => TextEditingValue(
  text: text,
  selection: TextSelection(baseOffset: base, extentOffset: extent ?? base),
);

void main() {
  group('dictationInsertion', () {
    test('sentence starts, joins and casing', () {
      expect(ins('', 0, 0, 'buy milk'), 'Buy milk'); // empty field
      expect(ins('Shopping.', 9, 9, 'buy milk'), ' Buy milk'); // after .
      expect(ins('Buy milk', 8, 8, 'And eggs'), ' and eggs'); // starter
      expect(ins('Ask', 3, 3, 'Paris about it'), ' Paris about it');
      expect(
        ins('Ich habe', 8, 8, 'Brot gekauft', lang: 'de'),
        ' Brot gekauft',
      ); // German noun kept
      expect(ins('Ich habe', 8, 8, 'Und dann', lang: 'de'), ' und dann');
      // Ruling (Task 2): the plan's table says 'milk ' here, but its own
      // comment and rule 6 say no trailing space before a space.
      expect(ins('Buy  eggs', 4, 4, 'milk'), 'milk'); // after/before a space
      expect(ins('Buy eggs', 4, 4, 'milk'), 'milk '); // before a letter
      expect(ins('Buy (', 5, 5, 'milk'), 'milk'); // after an opener
      expect(ins('Done', 4, 4, ', thanks'), ', thanks'); // punctuation first
      expect(ins('Buy milk and bread', 9, 12, 'or'), 'or'); // selection
      expect(ins('Line one\n', 9, 9, 'two'), 'Two'); // after a newline
      expect(ins('a\u0007b', 3, 3, 'x\ty\u0000z'), ' x y z'); // controls
      expect(ins('Hi', 2, 2, '   '), ''); // blank words
    });

    test('a starter with trailing punctuation is still lowercased', () {
      expect(ins('Buy milk', 8, 8, 'And, eggs'), ' and, eggs');
    });

    test('an app language with a region uses its base table', () {
      expect(ins('Ich habe', 8, 8, 'Und dann', lang: 'de_AT'), ' und dann');
    });

    test('budgets cut whole words, in code points', () {
      final cut = dictationInsertion(
        '12345678',
        const DictationAnchor(8, 8),
        'one two three',
        languageCode: 'en',
        maxCodePoints: 16,
      );
      expect(cut.text, ' one two');
      expect(cut.truncated, isTrue);
      final none = dictationInsertion(
        '1234567890',
        const DictationAnchor(10, 10),
        'longword',
        languageCode: 'en',
        maxCodePoints: 12,
      );
      expect(none.text, '');
      expect(none.truncated, isTrue);
      // Code points, not UTF-16: ' 👍👍' needs 3 more, only 2 are free.
      expect(
        dictationInsertion(
          '👍',
          const DictationAnchor(2, 2),
          '👍👍',
          languageCode: 'en',
          maxCodePoints: 3,
        ).text,
        '',
      );
      // Ruling (Task 2): the example above gives '' in UTF-16 units too, so
      // it can't tell the units apart. Here code points fit (3 of 3 free)
      // and UTF-16 units wouldn't (3 needed, 2 free).
      expect(
        dictationInsertion(
          '👍',
          const DictationAnchor(2, 2),
          'ok',
          languageCode: 'en',
          maxCodePoints: 4,
        ).text,
        ' ok',
      );
      // The selection being replaced frees its room.
      expect(
        dictationInsertion(
          'abcdef',
          const DictationAnchor(0, 6),
          'hello',
          languageCode: 'en',
          maxCodePoints: 6,
        ).text,
        'Hello',
      );
    });
  });

  group('dictationCleanWords', () {
    test('controls become spaces, runs collapse, ends trimmed', () {
      expect(dictationCleanWords('  a\u0085b\n\nc\t '), 'a b c');
      expect(dictationCleanWords('\u0000'), '');
    });

    test('capped at 4000 code points on a whole grapheme', () {
      final long = '👍' * 4001;
      final cleaned = dictationCleanWords(long);
      expect(cleaned.runes.length, 4000);
      final family = '👨‍👩‍👧' * 1000; // 5 code points each
      final cut = dictationCleanWords(family);
      expect(cut.runes.length, lessThanOrEqualTo(4000));
      expect(cut.runes.length % 5, 0); // never half a family
    });
  });

  group('DictationAnchor', () {
    test('normalised, clamped, invalid becomes the end', () {
      final r = DictationAnchor.fromSelection(
        const TextSelection(baseOffset: 5, extentOffset: 2),
        10,
      );
      expect((r.start, r.end), (2, 5));
      final c = DictationAnchor.fromSelection(
        const TextSelection(baseOffset: 3, extentOffset: 40),
        10,
      );
      expect((c.start, c.end), (3, 10));
      final i = DictationAnchor.fromSelection(
        const TextSelection.collapsed(offset: -1),
        7,
      );
      expect((i.start, i.end, i.isCollapsed), (7, 7, true));
    });
  });

  group('dictationDiff and rebase', () {
    test(
      'an insertion whose text equals the next char is placed at the caret',
      () {
        // 'ab' -> 'abb' with the caret at 2: the 'b' was typed at 1.
        final d = dictationDiff('ab', 'abb', caretHint: 2);
        expect((d.start, d.oldEnd, d.newEnd), (1, 1, 2));
        final e = dictationDiff('ab', 'abb', caretHint: 3);
        expect((e.start, e.oldEnd, e.newEnd), (2, 2, 3));
      },
    );

    test('a deletion with the caret at its start', () {
      final d = dictationDiff('abb', 'ab', caretHint: 1);
      expect((d.start, d.oldEnd, d.newEnd), (1, 2, 1));
    });

    test('never splits a surrogate pair', () {
      final d = dictationDiff('a👍', 'a👎');
      expect(d.start, 1);
      expect(d.oldEnd, 3);
    });

    test('typing right after a selection leaves it out of the anchor', () {
      final r = dictationRebase(
        const DictationAnchor(0, 1),
        'ab',
        'axb',
        caretHint: 2,
      );
      expect((r.start, r.end), (0, 1));
    });

    test('map position: before stays, inside goes to start, after shifts', () {
      const a = DictationAnchor(4, 8);
      expect(dictationMapPosition(2, a, 3), 2);
      expect(dictationMapPosition(4, a, 3), 4);
      expect(dictationMapPosition(6, a, 3), 4);
      expect(dictationMapPosition(10, a, 3), 9);
    });
  });

  group('DictationTextSession', () {
    test('partial never changes the model text', () {
      final s = DictationTextSession.begin(
        v('Buy eggs', 4),
        languageCode: 'en',
      );
      final m = s.partial('milk');
      expect(m.text, 'Buy eggs');
      expect(s.value.text, 'Buy eggs');
      expect(s.preview, 'milk ');
      expect(s.paintedText, 'Buy milk eggs');
    });

    test('first partial over a selection collapses the caret to its start; '
        'discard restores text and selection', () {
      final s = DictationTextSession.begin(
        v('Buy milk and bread', 9, 12),
        languageCode: 'en',
      );
      s.partial('');
      expect(
        s.value.selection,
        const TextSelection(baseOffset: 9, extentOffset: 12),
      );
      final m = s.partial('or');
      expect(m.selection, const TextSelection.collapsed(offset: 9));
      expect(s.paintedText, 'Buy milk or bread');
      final back = s.discard();
      expect(back.text, 'Buy milk and bread');
      expect(
        back.selection,
        const TextSelection(baseOffset: 9, extentOffset: 12),
      );
    });

    test(
      'commit replaces the selection and puts the caret after the words',
      () {
        final s = DictationTextSession.begin(
          v('Buy milk and bread', 9, 12),
          languageCode: 'en',
        );
        s.partial('or');
        final r = s.commit('or', interrupted: false);
        expect(r.value.text, 'Buy milk or bread');
        expect(r.value.selection, const TextSelection.collapsed(offset: 11));
        expect(r.inserted, const TextRange(start: 9, end: 11));
        expect(r.value.composing, TextRange.empty);
        expect(r.truncated, isFalse);
      },
    );

    test('typing at the anchor goes before the words', () {
      final s = DictationTextSession.begin(
        v('Buy eggs', 4),
        languageCode: 'en',
      );
      s.partial('milk');
      final old = s.value;
      final typed = v('Buy xeggs', 5);
      s.userEditedTo(old, typed);
      expect(s.userEdited, isTrue);
      expect((s.anchor.start, s.anchor.end), (5, 5));
      // Ruling (Task 2): the plan's table says 'Buy xmilk eggs'; rule 5 and
      // X5 (never glue two letters) give a space after the typed 'x'.
      expect(s.paintedText, 'Buy x milk eggs');
      final r = s.commit(
        'milk',
        interrupted: true,
        userSelection: const TextSelection.collapsed(offset: 5),
      );
      expect(r.value.text, 'Buy x milk eggs');
      expect(r.value.selection, const TextSelection.collapsed(offset: 5));
    });

    test('a selection-only tap commits what is painted and keeps the tapped '
        'offset', () {
      final s = DictationTextSession.begin(
        v('Buy eggs', 4),
        languageCode: 'en',
      );
      s.partial('milk');
      final painted = s.paintedText;
      final r = s.commit(
        'milk',
        interrupted: true,
        userSelection: const TextSelection.collapsed(offset: 13),
        selectionOnly: true,
      );
      expect(r.value.text, painted);
      expect(r.value.selection, const TextSelection.collapsed(offset: 13));
    });

    test(
      'an edit inside the selection being replaced cancels the replacement',
      () {
        final s = DictationTextSession.begin(
          v('Buy milk and bread', 9, 12),
          languageCode: 'en',
        );
        s.partial('or');
        s.userEditedTo(s.value, v('Buy milk axnd bread', 11));
        expect(s.anchor.isCollapsed, isTrue);
        final r = s.commit(
          'or',
          interrupted: true,
          userSelection: const TextSelection.collapsed(offset: 11),
        );
        expect(r.value.text, 'Buy milk or axnd bread');
        expect(r.value.text, contains('axnd'));
        expect(r.value.selection, const TextSelection.collapsed(offset: 14));
      },
    );

    test('reanchor works only before any words', () {
      final s = DictationTextSession.begin(
        v('Buy eggs', 0),
        languageCode: 'en',
      );
      expect(s.reanchor(const TextSelection.collapsed(offset: 8)), isTrue);
      expect((s.anchor.start, s.anchor.end), (8, 8));
      s.partial('now');
      expect(s.reanchor(const TextSelection.collapsed(offset: 0)), isFalse);
      expect((s.anchor.start, s.anchor.end), (8, 8));
      expect(s.paintedText, 'Buy eggs now');
    });

    test('discard after a user edit changes nothing', () {
      final s = DictationTextSession.begin(
        v('Buy eggs', 8),
        languageCode: 'en',
      );
      s.partial('now');
      final edited = v('Buy eggs!', 9);
      s.userEditedTo(s.value, edited);
      final r = s.discard();
      expect(r.text, 'Buy eggs!');
      expect(r.selection, const TextSelection.collapsed(offset: 9));
    });

    test('nothing fits: the selection is not deleted', () {
      final s = DictationTextSession.begin(
        v('abcdef', 2, 4),
        languageCode: 'en',
        maxCodePoints: 6,
      );
      final r = s.commit('a much longer phrase', interrupted: false);
      expect(r.value.text, 'abcdef');
      expect(r.truncated, isTrue);
    });

    test('begin finalises the composing range', () {
      final s = DictationTextSession.begin(
        const TextEditingValue(
          text: 'Buy',
          selection: TextSelection.collapsed(offset: 3),
          composing: TextRange(start: 0, end: 3),
        ),
        languageCode: 'en',
      );
      expect(s.value.composing, TextRange.empty);
      expect(s.discard().composing, TextRange.empty);
    });
  });
}
