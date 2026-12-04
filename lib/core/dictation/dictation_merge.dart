// Dictation (speech to text in place): the text merge. Pure: where the
// recogniser's words go in a field, with what spacing and capitals, and how
// the person's own typing during a session is kept (plan
// docs/superpowers/plans/2026-12-03-dictation.md, Scoping A).
//
// Provisional words never enter the model: [DictationTextSession.partial]
// only computes a preview that the field paints. Only [commit] changes text.
import 'dart:math' as math;

import 'package:attune/core/dictation/dictation_config.dart';
import 'package:flutter/widgets.dart';

/// Where the words go: `[start, end)` in the field's text (UTF-16 offsets),
/// the selection at the start of the session.
@immutable
class DictationAnchor {
  const DictationAnchor(this.start, this.end);

  /// Normalised (min/max of base and extent) and clamped to `[0, len]`. An
  /// invalid selection becomes a caret at the end of the text.
  factory DictationAnchor.fromSelection(
    TextSelection selection,
    int textLength,
  ) {
    if (!selection.isValid) return DictationAnchor(textLength, textLength);
    final lo = math.min(selection.baseOffset, selection.extentOffset);
    final hi = math.max(selection.baseOffset, selection.extentOffset);
    return DictationAnchor(lo.clamp(0, textLength), hi.clamp(0, textLength));
  }

  final int start;
  final int end;

  bool get isCollapsed => start == end;

  @override
  bool operator ==(Object other) =>
      other is DictationAnchor && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'DictationAnchor($start, $end)';
}

/// What the words become at the anchor. [truncated] is true when words were
/// dropped to fit the field's budget.
@immutable
class DictationInsertion {
  const DictationInsertion(this.text, {this.truncated = false});

  final String text;
  final bool truncated;
}

/// The field's value after a commit, and where the words landed.
@immutable
class DictationCommitResult {
  const DictationCommitResult(
    this.value,
    this.inserted, {
    this.truncated = false,
  });

  final TextEditingValue value;
  final TextRange inserted;
  final bool truncated;
}

/// Function words lowercased when dictated mid-sentence (recognisers often
/// capitalise the first word of every phrase). Everything else keeps the
/// recogniser's casing: proper nouns, German nouns, "I" (Open question 10).
const Map<String, Set<String>> kDictationLowercaseStarters = {
  'en': {
    'and', 'or', 'but', 'then', 'so', 'the', 'a', 'an', 'to', 'for', //
    'with', 'of', 'in', 'on', 'at',
  },
  'es': {
    'y', 'o', 'pero', 'el', 'la', 'los', 'las', 'un', 'una', 'de', //
    'en', 'con', 'para',
  },
  'fr': {
    'et', 'ou', 'mais', 'le', 'la', 'les', 'un', 'une', 'de', 'des', //
    'en', 'avec', 'pour',
  },
  'it': {
    'e', 'o', 'ma', 'il', 'lo', 'la', 'i', 'gli', 'le', 'un', 'una', //
    'di', 'in', 'con', 'per',
  },
  'pt': {
    'e', 'ou', 'mas', 'o', 'a', 'os', 'as', 'um', 'uma', 'de', 'em', //
    'com', 'para',
  },
  'de': {
    'und', 'oder', 'aber', 'dann', 'der', 'die', 'das', 'ein', 'eine', //
    'mit', 'für', 'zu',
  },
};

const _sentenceEnds = {'.', '!', '?', '…', '\n'};
const _openers = {'(', '[', '{', '«', '¿', '¡', '“', '‘'};
const _closers = {
  '.', ',', '!', '?', ';', ':', ')', ']', '}', '»', '”', '’', '…', '%', //
};

bool _isControl(int rune) => rune <= 0x1F || (rune >= 0x7F && rune <= 0x9F);

final _whitespaceRun = RegExp(r'\s+');

bool _isWhitespace(String ch) => _whitespaceRun.hasMatch(ch);

int _cp(String s) => s.runes.length;

/// Control characters become spaces, whitespace runs collapse to one space,
/// the ends are trimmed, and the result is capped at
/// [kDictationMaxWordsCodePoints] code points, cut between whole graphemes.
String dictationCleanWords(String raw) {
  final buffer = StringBuffer();
  for (final rune in raw.runes) {
    buffer.writeCharCode(_isControl(rune) ? 0x20 : rune);
  }
  final collapsed = buffer.toString().replaceAll(_whitespaceRun, ' ').trim();
  if (_cp(collapsed) <= kDictationMaxWordsCodePoints) return collapsed;
  final kept = StringBuffer();
  var used = 0;
  for (final g in collapsed.characters) {
    final n = _cp(g);
    if (used + n > kDictationMaxWordsCodePoints) break;
    kept.write(g);
    used += n;
  }
  return kept.toString().trimRight();
}

String? _lastRune(String s) {
  if (s.isEmpty) return null;
  final last = s.codeUnitAt(s.length - 1);
  if (s.length >= 2 && last >= 0xDC00 && last <= 0xDFFF) {
    final high = s.codeUnitAt(s.length - 2);
    if (high >= 0xD800 && high <= 0xDBFF) return s.substring(s.length - 2);
  }
  return s.substring(s.length - 1);
}

String? _firstRune(String s) {
  if (s.isEmpty) return null;
  return String.fromCharCode(s.runes.first);
}

bool _isCased(String ch) => ch.toUpperCase() != ch.toLowerCase();

String _baseLanguage(String languageCode) =>
    languageCode.split(RegExp('[-_]')).first.toLowerCase();

/// True when text placed at the end of [before] starts a sentence.
bool _isSentenceStart(String before) {
  var end = before.length;
  while (end > 0) {
    final c = before[end - 1];
    if (c == ' ' || c == '\t') {
      end--;
    } else {
      break;
    }
  }
  if (end == 0) return true;
  return _sentenceEnds.contains(before[end - 1]);
}

String _replaceFirstRune(String s, String Function(String) f) {
  final first = _firstRune(s)!;
  final changed = f(first);
  // A letter whose case change isn't one code point (ß → SS) stays as is.
  if (_cp(changed) != 1) return s;
  return changed + s.substring(first.length);
}

/// Steps 3–6 of Scoping A for the cleaned, non-empty [w].
String _shape(String w, String before, String after, String languageCode) {
  var shaped = w;
  final first = _firstRune(shaped)!;
  if (_isSentenceStart(before)) {
    if (_isCased(first)) {
      shaped = _replaceFirstRune(shaped, (c) => c.toUpperCase());
    }
  } else {
    final starters = kDictationLowercaseStarters[_baseLanguage(languageCode)];
    if (starters != null && first.toUpperCase() == first && _isCased(first)) {
      var word = shaped.split(' ').first;
      // 'And,' is still the starter 'and'.
      while (word.isNotEmpty && _closers.contains(_lastRune(word))) {
        word = word.substring(0, word.length - _lastRune(word)!.length);
      }
      if (starters.contains(word.toLowerCase())) {
        shaped = _replaceFirstRune(shaped, (c) => c.toLowerCase());
      }
    }
  }
  final prev = _lastRune(before);
  final next = _firstRune(after);
  final head = _firstRune(shaped)!;
  final tail = _lastRune(shaped)!;
  final lead =
      prev != null &&
      !_isWhitespace(prev) &&
      !_openers.contains(prev) &&
      !_closers.contains(head);
  final trail =
      next != null &&
      !_isWhitespace(next) &&
      !_closers.contains(next) &&
      !_openers.contains(tail);
  return '${lead ? ' ' : ''}$shaped${trail ? ' ' : ''}';
}

/// What [words] become at [anchor] in [text]: cleaned, capitalised at a
/// sentence start, with the joins spaced, and cut to whole words so the
/// field stays within [maxCodePoints] (null: no budget).
DictationInsertion dictationInsertion(
  String text,
  DictationAnchor anchor,
  String words, {
  required String languageCode,
  int? maxCodePoints,
}) {
  final w = dictationCleanWords(words);
  if (w.isEmpty) return const DictationInsertion('');
  final a = anchor.start.clamp(0, text.length);
  final b = anchor.end.clamp(a, text.length);
  final before = text.substring(0, a);
  final after = text.substring(b);
  var shaped = _shape(w, before, after, languageCode);
  if (maxCodePoints == null) return DictationInsertion(shaped);
  final available = maxCodePoints - _cp(text) + _cp(text.substring(a, b));
  if (_cp(shaped) <= available) return DictationInsertion(shaped);
  final list = w.split(' ');
  while (list.length > 1) {
    list.removeLast();
    shaped = _shape(list.join(' '), before, after, languageCode);
    if (_cp(shaped) <= available) {
      return DictationInsertion(shaped, truncated: true);
    }
  }
  return const DictationInsertion('', truncated: true);
}

bool _isHigh(int unit) => unit >= 0xD800 && unit <= 0xDBFF;
bool _isLow(int unit) => unit >= 0xDC00 && unit <= 0xDFFF;

/// The single contiguous edit from [oldText] to [newText]: `[start, oldEnd)`
/// in the old text became `[start, newEnd)` in the new one.
///
/// With a [caretHint] (the new caret), ambiguity between repeated
/// characters is resolved towards the caret: the edit is taken to end at the
/// caret where the texts allow it (an IME's caret sits at the end of what
/// was typed, and at the start of what was deleted). Without one, the common
/// prefix is taken first. Never splits a surrogate pair.
({int start, int oldEnd, int newEnd}) dictationDiff(
  String oldText,
  String newText, {
  int? caretHint,
}) {
  final oldLen = oldText.length;
  final newLen = newText.length;
  final common = math.min(oldLen, newLen);
  int prefix = 0;
  int suffix = 0;
  if (caretHint != null) {
    final caret = caretHint.clamp(0, newLen);
    final suffixCap = math.min(common, newLen - caret);
    while (suffix < suffixCap &&
        oldText.codeUnitAt(oldLen - 1 - suffix) ==
            newText.codeUnitAt(newLen - 1 - suffix)) {
      suffix++;
    }
    final prefixCap = math.min(oldLen - suffix, newLen - suffix);
    while (prefix < prefixCap &&
        oldText.codeUnitAt(prefix) == newText.codeUnitAt(prefix)) {
      prefix++;
    }
  } else {
    while (prefix < common &&
        oldText.codeUnitAt(prefix) == newText.codeUnitAt(prefix)) {
      prefix++;
    }
    final suffixCap = common - prefix;
    while (suffix < suffixCap &&
        oldText.codeUnitAt(oldLen - 1 - suffix) ==
            newText.codeUnitAt(newLen - 1 - suffix)) {
      suffix++;
    }
  }
  // Keep surrogate pairs whole on both sides of the edit: a prefix ending
  // on a high surrogate, or a suffix starting on a low one, has cut a pair.
  if (prefix > 0 && _isHigh(oldText.codeUnitAt(prefix - 1))) prefix--;
  if (suffix > 0 && _isLow(oldText.codeUnitAt(oldLen - suffix))) suffix--;
  return (start: prefix, oldEnd: oldLen - suffix, newEnd: newLen - suffix);
}

/// Moves [anchor] through the user's edit from [oldText] to [newText].
///
/// For each end `p` and the edit `[s, e)` → `n` chars: `p < s` stays,
/// `p ≥ e` shifts by `n − (e − s)`, `s ≤ p < e` goes to `s + n`. A pure
/// insertion exactly at the start moves both ends after it (the caret was
/// painted before the preview, so typed text appears before the words). A
/// pure insertion exactly at the end of a selection leaves the end where it
/// is (the typed text is outside what is being replaced). An edit that
/// overlaps the selection collapses the anchor to its rebased start: the
/// person's own edit wins over replacing a selection.
DictationAnchor dictationRebase(
  DictationAnchor anchor,
  String oldText,
  String newText, {
  int? caretHint,
}) {
  final d = dictationDiff(oldText, newText, caretHint: caretHint);
  final s = d.start;
  final e = d.oldEnd;
  final n = d.newEnd - d.start;
  int move(int p) {
    if (p < s) return p;
    if (p >= e) return p - (e - s) + n;
    return s + n;
  }

  final a = anchor.start;
  final b = anchor.end;
  if (a == b) {
    final p = move(a);
    return DictationAnchor(p, p);
  }
  final overlaps = s == e ? (a < s && s < b) : (s < b && e > a);
  if (overlaps) {
    final p = move(a);
    return DictationAnchor(p, p);
  }
  final pureAtEnd = s == e && s == b;
  return DictationAnchor(move(a), pureAtEnd ? b : move(b));
}

/// Maps a position from the text before a commit into the text after it:
/// positions at or before the anchor's start stay, positions at or after
/// its end shift by the size change, and positions inside it go to its start.
int dictationMapPosition(
  int position,
  DictationAnchor anchor,
  int insertedLength,
) {
  if (position <= anchor.start) return position;
  if (position >= anchor.end) {
    return position + insertedLength - (anchor.end - anchor.start);
  }
  return anchor.start;
}

/// One dictation session in a plain text field. The field's model (its
/// `TextEditingValue`) only ever holds committed text: [partial] computes
/// [preview], which the field paints over `[anchor.start, anchor.end)`.
class DictationTextSession {
  DictationTextSession.begin(
    TextEditingValue value, {
    required String languageCode,
    int? maxCodePoints,
  }) : _languageCode = languageCode,
       _maxCodePoints = maxCodePoints,
       _value0 = value.copyWith(composing: TextRange.empty),
       _model = value.copyWith(composing: TextRange.empty),
       _anchor = DictationAnchor.fromSelection(
         value.selection,
         value.text.length,
       );

  final String _languageCode;
  final int? _maxCodePoints;
  final TextEditingValue _value0;
  TextEditingValue _model;
  DictationAnchor _anchor;
  String _preview = '';
  String _lastWords = '';
  bool _userEdited = false;
  bool _collapsedForPreview = false;

  /// The model: committed text only.
  TextEditingValue get value => _model;

  DictationAnchor get anchor => _anchor;

  /// The words as they would land now (spacing and capitals applied).
  String get preview => _preview;

  /// What the field shows: the model with the preview over the anchor.
  String get paintedText =>
      _preview.isEmpty
          ? _model.text
          : _model.text.substring(0, _anchor.start) +
              _preview +
              _model.text.substring(_anchor.end);

  /// Whether the person (or the site's code) changed the text during the
  /// session.
  bool get userEdited => _userEdited;

  DictationInsertion _insertion(String words) => dictationInsertion(
    _model.text,
    _anchor,
    words,
    languageCode: _languageCode,
    maxCodePoints: _maxCodePoints,
  );

  /// The recogniser's latest guess for the whole session. Never changes the
  /// model's text; over a selection, the first words collapse the caret to
  /// the selection's start (the selection is shown replaced).
  TextEditingValue partial(String words) {
    _lastWords = words;
    _preview = _insertion(words).text;
    if (_preview.isNotEmpty && !_anchor.isCollapsed && !_collapsedForPreview) {
      _collapsedForPreview = true;
      _model = _model.copyWith(
        selection: TextSelection.collapsed(offset: _anchor.start),
      );
    }
    return _model;
  }

  /// Puts [words] into the text. Not [interrupted]: the caret goes after
  /// them. Interrupted by a text edit: [userSelection] (model space) is
  /// mapped through the insertion. Interrupted by a selection-only change
  /// ([selectionOnly]): [userSelection] was in painted space, which equals
  /// the committed text, so it is kept as given.
  ///
  /// Nothing to insert (blank words, or nothing fits the budget) leaves the
  /// text exactly as it is, including a selection that would have been
  /// replaced.
  DictationCommitResult commit(
    String words, {
    required bool interrupted,
    TextSelection? userSelection,
    bool selectionOnly = false,
  }) {
    final ins = _insertion(words);
    final a = _anchor.start;
    final b = _anchor.end;
    final TextEditingValue result;
    final TextRange inserted;
    if (ins.text.isEmpty) {
      final selection =
          interrupted && userSelection != null
              ? _clampSelection(userSelection, _model.text.length)
              : _model.selection;
      result = TextEditingValue(text: _model.text, selection: selection);
      inserted = TextRange.collapsed(a);
    } else {
      final text =
          _model.text.substring(0, a) + ins.text + _model.text.substring(b);
      final length = ins.text.length;
      TextSelection selection;
      if (!interrupted) {
        selection = TextSelection.collapsed(offset: a + length);
      } else if (selectionOnly) {
        selection = _clampSelection(
          userSelection ?? TextSelection.collapsed(offset: a + length),
          text.length,
        );
      } else {
        final user = userSelection ?? _model.selection;
        if (!user.isValid) {
          selection = TextSelection.collapsed(offset: a + length);
        } else {
          selection = _clampSelection(
            TextSelection(
              baseOffset: dictationMapPosition(
                user.baseOffset,
                _anchor,
                length,
              ),
              extentOffset: dictationMapPosition(
                user.extentOffset,
                _anchor,
                length,
              ),
            ),
            text.length,
          );
        }
      }
      result = TextEditingValue(text: text, selection: selection);
      inserted = TextRange(start: a, end: a + length);
    }
    _model = result;
    _anchor = DictationAnchor(inserted.end, inserted.end);
    _preview = '';
    _lastWords = '';
    return DictationCommitResult(result, inserted, truncated: ins.truncated);
  }

  /// The person (IME) or the site's code changed the text from [oldValue]
  /// to [newValue]: the anchor follows the edit and the preview is
  /// recomputed in the new text.
  void userEditedTo(TextEditingValue oldValue, TextEditingValue newValue) {
    if (oldValue.text == newValue.text) {
      _model = newValue;
      return;
    }
    _userEdited = true;
    _anchor = dictationRebase(
      _anchor,
      oldValue.text,
      newValue.text,
      caretHint: newValue.selection.isValid ? newValue.selection.end : null,
    );
    _model = newValue;
    if (_lastWords.isNotEmpty) _preview = _insertion(_lastWords).text;
  }

  /// Before any words, a new selection just moves where they will go.
  /// Returns false (and changes nothing) once words show.
  bool reanchor(TextSelection selection) {
    if (_preview.isNotEmpty) return false;
    _anchor = DictationAnchor.fromSelection(selection, _model.text.length);
    _model = _model.copyWith(selection: selection);
    _collapsedForPreview = false;
    return true;
  }

  /// Drops the words. With no user edit, the value at begin (text and
  /// selection); after one, the model unchanged. Never any other text.
  TextEditingValue discard() {
    _preview = '';
    _lastWords = '';
    if (!_userEdited) {
      _model = _value0;
      return _value0;
    }
    return _model;
  }

  static TextSelection _clampSelection(TextSelection s, int length) {
    if (!s.isValid) return TextSelection.collapsed(offset: length);
    return s.copyWith(
      baseOffset: s.baseOffset.clamp(0, length),
      extentOffset: s.extentOffset.clamp(0, length),
    );
  }
}
