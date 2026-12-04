// Dictation (speech to text in place): the controller for plain text fields
// (plan docs/superpowers/plans/2026-12-03-dictation.md, Task 7).
//
// Provisional words are painted only (buildTextSpan): `.text` and `.value`
// hold committed text, so whatever a field saves never contains them. A
// tap, typing, Done, leaving the field or the platform's final result
// commits them once; afterwards they fade from the provisional alpha to
// full over the settle the mic button drives.
import 'dart:math' show min;
import 'dart:ui' show lerpDouble;

import 'package:attune/core/dictation/dictation_config.dart';
import 'package:attune/core/dictation/dictation_frame.dart';
import 'package:attune/core/dictation/dictation_machine.dart';
import 'package:attune/core/dictation/dictation_merge.dart';
import 'package:attune/core/dictation/dictation_session.dart';
import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:flutter/widgets.dart';

class DictationTextEditingController extends TextEditingController
    implements DictationTarget {
  DictationTextEditingController({super.text, this.maxCodePoints})
    : _id = 'text-${_nextId++}';

  static int _nextId = 0;
  final String _id;

  /// The field's budget in code points (null: none); words that don't fit
  /// are cut at a whole word.
  final int? maxCodePoints;

  /// The field's own limit (its maxLength; set by the field), in addition
  /// to [maxCodePoints]: the tighter one cuts the words at a whole word.
  int? fieldMaxLength;

  /// The field's input formatters (set by the field): a commit goes
  /// through them, as typing would.
  List<TextInputFormatter>? inputFormatters;

  int? get _budget {
    final own = maxCodePoints;
    final field = fieldMaxLength != null && fieldMaxLength! > 0 ? fieldMaxLength : null;
    if (own == null) return field;
    if (field == null) return own;
    return min(own, field);
  }

  /// Told the text after words are committed by the platform or a stop
  /// (AppTextFormField forwards it as onChanged). Not called when the
  /// commit happens inside the person's own edit: the field reports that.
  ValueChanged<String>? onDictationCommitted;

  /// Set by the host; focused when listening starts.
  FocusNode? dictationFocusNode;

  DictationSessionHandle? _handle;
  DictationTextSession? _session;
  bool _own = false;
  bool _inUserChange = false;
  bool _disposed = false;

  // How the person interrupted (read by the commit that follows).
  TextSelection? _userSelection;
  bool _selectionOnly = false;

  TextRange? _settling;
  double _settle = 1;
  int _settleSerial = 0;

  @override
  String get dictationId => _id;

  bool get isDictating => _session != null;

  /// The words as they would land now; empty before any are heard.
  String get dictationPreview => _session?.preview ?? '';

  /// True while words show at the end of the text (the host keeps them in
  /// view: the caret, before them, wouldn't scroll there).
  bool get dictationPreviewAtEnd {
    final s = _session;
    return s != null &&
        s.preview.isNotEmpty &&
        s.anchor.end >= s.value.text.length;
  }

  /// The words just committed, still fading in (null once settled).
  TextRange? get settlingRange => _settling;
  double get settleProgress => _settle;

  /// Bumped on every new settle, so a driver can tell one from the next.
  int get settleSerial => _settleSerial;

  /// Drives the settle (0..1); 1 ends it.
  void setSettleProgress(double t) {
    if (_disposed || _settling == null) return;
    _settle = t.clamp(0.0, 1.0);
    if (_settle >= 1) _settling = null;
    notifyListeners();
  }

  /// Stop and keep the words heard so far (no-op when not dictating).
  void keepDictatedWords([
    DictationStopReason reason = DictationStopReason.focusLost,
  ]) {
    final h = _handle;
    if (h == null) return;
    _userSelection = null;
    _selectionOnly = false;
    runOutsideDictationFrame(() => h.keepWords(reason));
  }

  /// For `onTapOutside`: a touch anywhere else keeps the words.
  void onTapOutsideWhileDictating(PointerDownEvent event) =>
      keepDictatedWords(DictationStopReason.tappedOutside);

  /// For the field's `onTap`: a tap inside while words show keeps them. A
  /// tap past the painted words doesn't change the selection (the field
  /// clamps it to the committed text), so this catches it; the caret then
  /// goes after the words. Before any words, a tap only moves where they go.
  void onTapInsideWhileDictating() {
    if (dictationPreview.isEmpty) return;
    keepDictatedWords(DictationStopReason.tappedInside);
  }

  /// The hint would overlap words painted into an empty field.
  String? hintWhileDictating(String? hint) =>
      dictationPreview.isNotEmpty ? null : hint;

  // ─── DictationTarget ──────────────────────────────────────────────────

  @override
  void dictationBegin(DictationSessionHandle handle) {
    if (_disposed) return;
    _handle = handle;
    _settling = null;
    _settle = 1;
    _userSelection = null;
    _selectionOnly = false;
    _session = DictationTextSession.begin(
      value,
      languageCode: handle.languageCode,
      maxCodePoints: _budget,
    );
    notifyListeners();
  }

  @override
  void dictationShowPartial(String words) {
    final s = _session;
    if (s == null || _disposed) return;
    final model = s.partial(words);
    if (model.selection != value.selection) {
      _setOwn(value.copyWith(selection: model.selection));
    } else {
      notifyListeners();
    }
  }

  @override
  DictationInsertion dictationCommit(
    String words, {
    required bool interrupted,
  }) {
    final s = _session;
    if (s == null || _disposed) return const DictationInsertion('');
    final userSelection = _userSelection;
    final r = s.commit(
      words,
      interrupted: interrupted && userSelection != null,
      userSelection: userSelection,
      selectionOnly: _selectionOnly,
    );
    _end();
    var next = r.value;
    var range = r.inserted;
    final inserted = next.text.substring(range.start, range.end);
    final formatters = inputFormatters;
    if (formatters != null && formatters.isNotEmpty) {
      final before = super.value;
      final formatted = formatters.fold(next, (v, f) => f.formatEditUpdate(before, v));
      if (formatted.text != next.text) {
        // The formatters changed the words: what is left of them settles.
        final grown = formatted.text.length - before.text.length;
        range = TextRange(start: range.start, end: (range.start + grown).clamp(range.start, formatted.text.length));
      }
      next = formatted;
    }
    final changed = next.text != text;
    if (inserted.isNotEmpty && !range.isCollapsed) {
      _settling = range;
      _settle = 0;
      _settleSerial++;
    }
    _setOwn(next);
    if (changed && !_inUserChange) onDictationCommitted?.call(text);
    return DictationInsertion(inserted, truncated: r.truncated);
  }

  @override
  void dictationDiscard() {
    final s = _session;
    if (s == null) return;
    final v = s.discard();
    _end();
    if (!_disposed) _setOwn(v);
  }

  @override
  Future<void> dictationEnsureFocus() async {
    final f = dictationFocusNode;
    if (f == null || _disposed || f.hasFocus || !f.canRequestFocus) return;
    f.requestFocus();
  }

  // ─── The person's own changes ─────────────────────────────────────────

  @override
  set value(TextEditingValue newValue) {
    final s = _session;
    final h = _handle;
    if (_own || s == null || h == null) {
      if (!_own && _settling != null && newValue.text != super.value.text) {
        _settling = null;
        _settle = 1;
      }
      super.value = newValue;
      return;
    }
    final old = super.value;
    if (newValue.text != old.text) {
      s.userEditedTo(old, newValue);
      _userSelection = newValue.selection;
      _selectionOnly = false;
      _interrupt(DictationStopReason.userEdited, newValue);
      return;
    }
    if (newValue.selection != old.selection) {
      if (s.preview.isEmpty) {
        s.reanchor(newValue.selection);
        super.value = newValue;
        return;
      }
      _userSelection = _tapped(newValue.selection, s);
      _selectionOnly = true;
      _interrupt(DictationStopReason.tappedInside, newValue);
      return;
    }
    super.value = newValue; // composing only
  }

  /// The session ends with this change; the commit sets the value once.
  void _interrupt(DictationStopReason reason, TextEditingValue newValue) {
    final h = _handle!;
    if (insideDictationFrame) {
      // A site set the value while building: apply it now, keep the words
      // right after the frame.
      _setOwn(newValue);
      runOutsideDictationFrame(() => h.keepWords(reason));
      return;
    }
    _inUserChange = true;
    try {
      h.keepWords(reason);
    } finally {
      _inUserChange = false;
    }
    // The session had already ended elsewhere: just apply the change.
    if (_session != null && _handle == h) {
      _end();
      _setOwn(newValue);
    }
  }

  /// A tapped selection is in painted space, which equals the committed
  /// text. The field clamps a tap on the last painted words (or past them)
  /// to the end of the committed text: read that as the end of the painted
  /// text.
  TextSelection _tapped(TextSelection selection, DictationTextSession s) {
    final len = super.value.text.length;
    if (selection.isCollapsed && selection.baseOffset == len) {
      return TextSelection.collapsed(offset: s.paintedText.length);
    }
    return selection;
  }

  void _setOwn(TextEditingValue v) {
    if (v == super.value) {
      notifyListeners();
      return;
    }
    _own = true;
    try {
      super.value = v;
    } finally {
      _own = false;
    }
  }

  void _end() {
    _session = null;
    _handle = null;
    _userSelection = null;
    _selectionOnly = false;
  }

  // ─── Painting ─────────────────────────────────────────────────────────

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final s = _session;
    if (s != null && s.preview.isNotEmpty) {
      final model = s.value.text;
      final a = s.anchor.start.clamp(0, model.length);
      final b = s.anchor.end.clamp(a, model.length);
      return TextSpan(
        style: style,
        children: [
          TextSpan(text: model.substring(0, a)),
          TextSpan(
            text: s.preview,
            style: _faded(context, style, kDictationProvisionalAlpha),
          ),
          TextSpan(text: model.substring(b)),
        ],
      );
    }
    final r = _settling;
    final t = text;
    if (r != null &&
        r.isValid &&
        r.end <= t.length &&
        !(withComposing && value.isComposingRangeValid)) {
      final alpha = lerpDouble(kDictationProvisionalAlpha, 1, _settle)!;
      return TextSpan(
        style: style,
        children: [
          TextSpan(text: t.substring(0, r.start)),
          TextSpan(
            text: t.substring(r.start, r.end),
            style: _faded(context, style, alpha),
          ),
          TextSpan(text: t.substring(r.end)),
        ],
      );
    }
    return super.buildTextSpan(
      context: context,
      style: style,
      withComposing: withComposing,
    );
  }

  static TextStyle _faded(BuildContext context, TextStyle? style, double f) {
    final base =
        style?.color ??
        DefaultTextStyle.of(context).style.color ??
        const Color(0xFF000000);
    return (style ?? const TextStyle()).copyWith(
      color: base.withValues(alpha: base.a * f),
    );
  }

  @override
  void dispose() {
    final h = _handle;
    _disposed = true;
    _end();
    _settling = null;
    if (h != null) runOutsideDictationFrame(h.gone);
    super.dispose();
  }
}
