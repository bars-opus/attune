// Cutting long journal text into blocks (plan
// docs/superpowers/plans/2026-12-05-journal-offline-search.md, Task 6).
import 'dart:convert';

import 'package:attune/features/reflection_journal/domain/journal_text_split.dart';
import 'package:flutter_test/flutter_test.dart';

List<Map<String, dynamic>> plain(String text) => [
  {'insert': '$text\n'},
];

/// Every insert joined (deltaPlainText drops the final newline).
String raw(List<Map<String, dynamic>> ops) => ops.map((o) => o['insert'] as String).join();

String joined(List<List<Map<String, dynamic>>> chunks) => chunks.map(raw).join();

void expectWithinLimits(List<List<Map<String, dynamic>>> chunks) {
  for (final c in chunks) {
    expect(raw(c).runes.length, lessThanOrEqualTo(kJournalSoftChars));
    expect(utf8.encode(jsonEncode({'delta': c})).length, lessThanOrEqualTo(kJournalSoftBytes));
    expect(raw(c).endsWith('\n'), isTrue);
  }
}

void main() {
  test('short text is one chunk, as it was', () {
    final ops = plain('A quiet morning.');
    expect(journalSplitDelta(ops), [ops]);
  });

  test('paragraphs cut at a paragraph end', () {
    final para = 'x' * 2999;
    final ops = plain([para, para, para].join('\n'));
    final chunks = journalSplitDelta(ops);
    expect(chunks.length, 2);
    expect(raw(chunks.first), '$para\n$para\n');
    expect(joined(chunks), raw(ops));
    expectWithinLimits(chunks);
  });

  test('one long paragraph cuts at a space', () {
    final words = List.generate(2500, (i) => 'word$i').join(' '); // ~19k chars
    final ops = plain(words);
    final chunks = journalSplitDelta(ops);
    expect(chunks.length, greaterThanOrEqualTo(2));
    expect(joined(chunks).replaceAll('\n', ' ').replaceAll('  ', ' ').trim(), words);
    for (final c in chunks.take(chunks.length - 1)) {
      final t = raw(c);
      // the cut falls between words: the text before the newline ends a word
      expect(RegExp(r'word\d+\n$').hasMatch(t), isTrue, reason: t.substring(t.length - 20));
    }
    expectWithinLimits(chunks);
  });

  test('no spaces at all: a hard cut, every character kept', () {
    final ops = plain('y' * 17000);
    final chunks = journalSplitDelta(ops);
    expect(chunks.length, 3);
    expect(joined(chunks).replaceAll('\n', ''), 'y' * 17000);
    expectWithinLimits(chunks);
  });

  test('emoji and accents reach the byte limit first', () {
    final text = List.generate(1100, (i) => 'çã😀 ü').join(' '); // under 8000 chars, over 12000 bytes
    expect(text.runes.length, lessThan(kJournalSoftChars));
    final chunks = journalSplitDelta(plain(text));
    expect(chunks.length, greaterThanOrEqualTo(2));
    expectWithinLimits(chunks);
  });

  test('formatting is kept on both sides of a cut', () {
    final para = 'b' * 3000;
    final ops = [
      {'insert': '$para\n$para\n$para', 'attributes': {'bold': true}},
      {'insert': '\n'},
    ];
    final chunks = journalSplitDelta(ops);
    expect(chunks.length, 2);
    for (final c in chunks) {
      expect(c.any((op) => (op['attributes'] as Map?)?['bold'] == true), isTrue);
    }
    expectWithinLimits(chunks);
  });

  test('a heading line keeps its line attributes', () {
    final para = 'h' * 3000;
    final ops = [
      {'insert': para},
      {'insert': '\n', 'attributes': {'header': 2}},
      {'insert': '$para\n$para\n'},
    ];
    final chunks = journalSplitDelta(ops);
    expect(chunks.first.any((op) => op['insert'] == '\n' && (op['attributes'] as Map?)?['header'] == 2), isTrue);
    expect(joined(chunks), raw(ops));
  });
}
