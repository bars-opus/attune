// Long journal text goes on in a new block instead of being refused (audit
// I-2; plan docs/superpowers/plans/2026-12-05-journal-offline-search.md,
// Task 6). The server caps one text block at 10 000 characters and 16 384
// payload bytes; text is cut well before that, at a paragraph end if it can
// be, else between words, else anywhere.
import 'dart:convert';

import 'package:flutter_quill/quill_delta.dart';

/// Where a block is cut: below the server's caps, with room to spare.
const kJournalSoftChars = 8000;
const kJournalSoftBytes = 12000;

List<Map<String, dynamic>> _json(Delta d) => [
  for (final op in d.toJson()) Map<String, dynamic>.from(op),
];

String _text(Delta d) =>
    [
      for (final op in d.toList())
        if (op.data is String) op.data as String,
    ].join();

bool _fits(List<Map<String, dynamic>> ops) {
  final text =
      [
        for (final op in ops)
          if (op['insert'] is String) op['insert'] as String,
      ].join();
  return text.runes.length <= kJournalSoftChars &&
      utf8.encode(jsonEncode({'delta': ops})).length <= kJournalSoftBytes;
}

Delta _withNewline(Delta d) => Delta.from(d)..insert('\n');

/// [ops] as consecutive chunks, each within both soft limits and ending in a
/// newline, whose plain text joined is the original's (a cut between words
/// trades that one space for the newline). Short text: `[ops]` unchanged.
List<List<Map<String, dynamic>>> journalSplitDelta(
  List<Map<String, dynamic>> ops,
) {
  if (_fits(ops)) return [ops];
  final chunks = <List<Map<String, dynamic>>>[];
  var rest = Delta.fromJson(ops);
  while (!_fits(_json(rest))) {
    final text = _text(rest);
    // The longest prefix that still fits with a newline after it.
    var lo = 1, hi = text.length;
    while (lo < hi) {
      final mid = (lo + hi + 1) ~/ 2;
      if (_fits(_json(_withNewline(rest.slice(0, mid))))) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    var max = lo;
    // Never between the two halves of an emoji.
    if (max > 1 &&
        max < text.length &&
        (text.codeUnitAt(max - 1) & 0xFC00) == 0xD800)
      max--;
    final para = text.lastIndexOf('\n', max - 1);
    final space = text.lastIndexOf(' ', max - 1);
    Delta head;
    int skip;
    if (para >= 0 && para + 1 >= max ~/ 2) {
      head = rest.slice(0, para + 1);
      skip = para + 1;
    } else if (space > 0 && space >= max ~/ 2) {
      head = _withNewline(rest.slice(0, space));
      skip = space + 1;
    } else if (para >= 0) {
      head = rest.slice(0, para + 1);
      skip = para + 1;
    } else if (space > 0) {
      head = _withNewline(rest.slice(0, space));
      skip = space + 1;
    } else {
      head = _withNewline(rest.slice(0, max));
      skip = max;
    }
    if (!_fits(_json(head))) {
      head = _withNewline(rest.slice(0, max));
      skip = max;
    }
    chunks.add(_json(head));
    rest = rest.slice(skip);
  }
  chunks.add(_json(rest));
  return chunks;
}
