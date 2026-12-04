// Dictation (speech to text in place): the target for Quill text blocks
// (plan docs/superpowers/plans/2026-12-03-dictation.md, Task 10, Scoping A
// "Quill side").
//
// Provisional words live in the document as one run coloured
// [kDictationProvisionalToken], applied silently (ChangeSource.silent, with
// history ignoring it), so they never enter undo and never mark the block
// dirty. Every save path strips the run ([stripDictationProvisional]) before
// sanitising. Committing restores the document silently, then inserts the
// words as one ordinary local change: one undo step, and the only change of
// the session a save ever sees.
import 'dart:async';

import 'package:attune/core/dictation/dictation_frame.dart';
import 'package:attune/core/dictation/dictation_machine.dart' hide Feedback;
import 'package:attune/core/dictation/dictation_merge.dart';
import 'package:attune/core/dictation/dictation_session.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill/quill_delta.dart';

/// The colour value that marks provisional words in a Quill document.
const kDictationProvisionalToken = 'dictation-provisional';

/// [ops] without provisional words: every insert whose colour is the token
/// is dropped. The rest is copied as it is.
List<Map<String, dynamic>> stripDictationProvisional(List<dynamic> ops) => [
  for (final op in ops)
    if (op is Map &&
        !(op['attributes'] is Map &&
            (op['attributes'] as Map)['color'] == kDictationProvisionalToken))
      Map<String, dynamic>.from(op),
];

class QuillDictationTarget implements DictationTarget {
  QuillDictationTarget({
    required this.controller,
    required this.focusNode,
    required this.maxPlainChars,
  }) : _id = 'quill-${_nextId++}';

  static int _nextId = 0;
  final String _id;

  final QuillController controller;
  final FocusNode focusNode;

  /// The block's budget in code points (its own limit, read when needed).
  final int Function() maxPlainChars;

  DictationSessionHandle? _handle;
  ReplaceTextCallback? _previousHook;
  StreamSubscription<DocChange>? _changes;
  bool _hooked = false;
  bool _own = false;

  // The session: where the words go, in document offsets, and the text
  // they are measured against (the document without the run).
  int _a = 0;
  int _b = 0;
  String _base = '';
  TextSelection _selection0 = const TextSelection.collapsed(offset: 0);
  TextSelection? _lastOwnSelection;
  String _lastWords = '';

  // The run: what it replaced (with formatting), its length, its style.
  Delta? _removed;
  int _runLength = 0;
  Map<String, dynamic> _runAttributes = const {};

  // A tap while words show: where the person tapped (painted space, which
  // equals the committed text).
  TextSelection? _tapped;
  bool _lastCommitAdded = false;

  @override
  String get dictationId => _id;

  bool get isDictating => _handle != null;

  /// True once the document holds the run (or the selection it replaces
  /// was taken out for it).
  bool get hasRun => _removed != null;

  /// Commits the words heard so far now. True when text was added (the
  /// block marks itself dirty). Inside a frame (a dispose) the words are
  /// committed here, quietly, and the session hears after the frame.
  bool keepWordsNow(DictationStopReason reason) {
    final h = _handle;
    if (h == null) return false;
    _lastCommitAdded = false;
    if (insideDictationFrame) {
      if (_lastWords.trim().isEmpty) {
        _discard(quiet: true);
      } else {
        _commit(_lastWords, quiet: true);
      }
      runOutsideDictationFrame(h.gone);
      return _lastCommitAdded;
    }
    _tapped = null;
    h.keepWords(reason);
    if (_handle == h) {
      // The session had already moved on: leave the text as it was.
      _discard(quiet: false);
    }
    return _lastCommitAdded;
  }

  /// The document's ops as they are without the run: what a save sends.
  /// While words show, the run is taken out and any selection it replaced
  /// is put back, so a save mid-session (a pending pause save) never loses
  /// the selected words. Callers still strip ([stripDictationProvisional]).
  List<dynamic> committedOps() {
    _resync();
    final doc = controller.document.toDelta();
    final restore = _restoreDelta();
    return (restore == null ? doc : doc.compose(restore)).toJson();
  }

  /// Removes the hooks; keeps the words first when dictating.
  void detach() {
    if (isDictating) keepWordsNow(DictationStopReason.routeLeft);
    _unhook();
  }

  // ─── DictationTarget ──────────────────────────────────────────────────

  @override
  void dictationBegin(DictationSessionHandle handle) {
    if (_handle != null) _discard(quiet: insideDictationFrame);
    _handle = handle;
    _lastWords = '';
    _tapped = null;
    _removed = null;
    _runLength = 0;
    _selection0 = controller.selection;
    _anchorAt(controller.selection);
    _hook();
  }

  @override
  void dictationShowPartial(String words) {
    final h = _handle;
    if (h == null) return;
    _lastWords = words;
    if (_removed == null) {
      // Nothing in the document yet: measure against it as it is now (the
      // person may have typed since the anchor was set).
      final now = controller.document.toPlainText();
      if (now != _base) _anchorAt(controller.selection);
    }
    _resync();
    final ins = _insertion(words, h.languageCode).text;
    final first = _removed == null;
    if (first) {
      if (ins.isEmpty) return;
      _removed = controller.document.toDelta().slice(_a, _b);
      _runAttributes = _inheritedAttributes();
    }
    // The first words take the selection's place; later ones replace the run.
    final delta =
        Delta()
          ..retain(_a)
          ..delete(first ? _b - _a : _runLength);
    if (ins.isNotEmpty) delta.insert(ins, _runAttributes);
    _composeSilently(delta);
    _runLength = ins.length;
    _selectSilently(TextSelection.collapsed(offset: _a + _runLength));
  }

  @override
  DictationInsertion dictationCommit(
    String words, {
    required bool interrupted,
  }) {
    if (_handle == null) return const DictationInsertion('');
    return _commit(words, quiet: insideDictationFrame);
  }

  @override
  void dictationDiscard() {
    if (_handle == null) return;
    _discard(quiet: insideDictationFrame);
  }

  @override
  Future<void> dictationEnsureFocus() async {
    if (_handle == null || focusNode.hasFocus || !focusNode.canRequestFocus) {
      return;
    }
    focusNode.requestFocus();
  }

  // ─── Commit, discard ──────────────────────────────────────────────────

  DictationInsertion _commit(String words, {required bool quiet}) {
    final h = _handle!;
    final tapped = _tapped;
    _restoreSilently();
    final ins = _insertion(words, h.languageCode);
    _end();
    _lastCommitAdded = ins.text.isNotEmpty;
    if (ins.text.isNotEmpty) {
      _own = true;
      try {
        controller.replaceText(
          _a,
          _b - _a,
          ins.text,
          TextSelection.collapsed(offset: _a + ins.text.length),
          shouldNotifyListeners: !quiet,
        );
      } finally {
        _own = false;
      }
      if (tapped != null && !quiet) {
        controller.updateSelection(tapped, ChangeSource.local);
      }
    } else if (!quiet) {
      controller.updateSelection(tapped ?? _selection0, ChangeSource.local);
    }
    return ins;
  }

  void _discard({required bool quiet}) {
    _restoreSilently();
    _end();
    if (!quiet) _selectSilently(_selection0);
  }

  /// Takes the run out and puts back what it replaced, silently.
  void _restoreSilently() {
    _resync();
    final delta = _restoreDelta();
    if (delta == null) return;
    _composeSilently(delta);
    _removed = null;
    _runLength = 0;
  }

  /// The change that takes the run out and puts back what it replaced.
  Delta? _restoreDelta() {
    final removed = _removed;
    if (removed == null) return null;
    final delta =
        Delta()
          ..retain(_a)
          ..delete(_runLength);
    for (final op in removed.toList()) {
      delta.insert(op.data, op.attributes);
    }
    return delta;
  }

  /// A change that bypassed the hooks (an undo or redo goes straight to
  /// history) can move the run. Finds it by its colour and measures the
  /// session against the document as it is now, so the restore and the
  /// commit land where the words are shown.
  void _resync() {
    final removed = _removed;
    if (removed == null) return;
    final found = _locateRun();
    if (found == null) return;
    final (start, length) = found;
    if (start == _a && length == _runLength) return;
    _a = start;
    _runLength = length;
    _b = start + removed.length;
    final restore =
        Delta()
          ..retain(_a)
          ..delete(_runLength);
    for (final op in removed.toList()) {
      restore.insert(op.data, op.attributes);
    }
    _base = Document.fromDelta(
      controller.document.toDelta().compose(restore),
    ).toPlainText();
  }

  /// The run's offset and length in the document (null: none shown).
  (int, int)? _locateRun() {
    var offset = 0;
    int? start;
    var length = 0;
    for (final op in controller.document.toDelta().toList()) {
      final n = op.length ?? 0;
      final isRun =
          op.attributes?[Attribute.color.key] == kDictationProvisionalToken;
      if (isRun && (start == null || start + length == offset)) {
        start ??= offset;
        length += n;
      } else if (start != null) {
        break;
      }
      offset += n;
    }
    return start == null ? null : (start, length);
  }

  /// The editor's Undo and Redo actions (the keyboard shortcuts) while
  /// words show: the words are kept first, as one ordinary change, then
  /// the editor's own action runs (so one undo removes them). Put above
  /// the editor in an [Actions] widget.
  Map<Type, Action<Intent>> get editorActions => {
    UndoTextIntent: _KeepWordsFirst<UndoTextIntent>(this),
    RedoTextIntent: _KeepWordsFirst<RedoTextIntent>(this),
  };

  // ─── The person's own changes ─────────────────────────────────────────

  /// Called by the editor before every text change. With words showing,
  /// they are committed first; the change then lands on the committed text,
  /// which has the same characters as what was painted.
  bool _onReplaceText(int index, int len, Object? data) {
    final previous = _previousHook;
    if (!_own && _handle != null && hasRun) {
      _tapped = null;
      _handle!.keepWords(DictationStopReason.userEdited);
    }
    return previous?.call(index, len, data) ?? true;
  }

  void _onController() {
    if (_own || _handle == null) return;
    final selection = controller.selection;
    if (selection == _lastOwnSelection) return;
    if (hasRun) {
      _tapped = selection;
      final h = _handle!;
      runOutsideDictationFrame(
        () => h.keepWords(DictationStopReason.tappedInside),
      );
    } else {
      _selection0 = selection;
      _anchorAt(selection);
    }
  }

  /// A change made some other way (formatting) while words show ends the
  /// session too. (Text changes come through [_onReplaceText] first.)
  void _onDocChange(DocChange change) {
    if (change.source == ChangeSource.silent || _own) return;
    final h = _handle;
    if (h != null && hasRun) h.keepWords(DictationStopReason.userEdited);
  }

  // ─── Helpers ──────────────────────────────────────────────────────────

  void _anchorAt(TextSelection selection) {
    _base = controller.document.toPlainText();
    final last = _base.isEmpty ? 0 : _base.length - 1; // before the final \n
    final anchor = DictationAnchor.fromSelection(selection, last);
    _a = anchor.start;
    _b = anchor.end;
    _lastOwnSelection = selection;
  }

  DictationInsertion _insertion(String words, String languageCode) =>
      dictationInsertion(
        _base,
        DictationAnchor(_a, _b),
        words,
        languageCode: languageCode,
        maxCodePoints: maxPlainChars(),
      );

  /// The inline style the words will take when committed (the character
  /// before them, and any style toggled at the caret), so they don't change
  /// look when they settle; their colour is the provisional token.
  Map<String, dynamic> _inheritedAttributes() {
    final out = <String, dynamic>{};
    void take(Iterable<Attribute> attributes) {
      for (final a in attributes) {
        if (a.scope != AttributeScope.inline) continue;
        if (a.key == Attribute.link.key || a.key == Attribute.color.key) {
          continue;
        }
        if (a.value == null) continue;
        out[a.key] = a.value;
      }
    }

    if (_a > 0 && _base.length > _a - 1 && _base[_a - 1] != '\n') {
      take(controller.document.collectStyle(_a - 1, 1).attributes.values);
    }
    take(controller.toggledStyle.attributes.values);
    out[Attribute.color.key] = kDictationProvisionalToken;
    return out;
  }

  void _composeSilently(Delta delta) {
    if (delta.toList().every((op) => op.isRetain)) return; // nothing to do
    final doc = controller.document;
    final before = doc.history.ignoreChange;
    doc.history.ignoreChange = true;
    _own = true;
    try {
      doc.compose(delta, ChangeSource.silent);
    } finally {
      doc.history.ignoreChange = before;
      _own = false;
    }
  }

  void _selectSilently(TextSelection selection) {
    _lastOwnSelection = selection;
    if (insideDictationFrame) return; // no listener may hear mid-frame
    _own = true;
    try {
      controller.updateSelection(selection, ChangeSource.silent);
    } finally {
      _own = false;
    }
  }

  void _hook() {
    if (_hooked) return;
    _hooked = true;
    _previousHook = controller.onReplaceText;
    controller.onReplaceText = _onReplaceText;
    controller.addListener(_onController);
    _changes = controller.document.changes.listen(_onDocChange);
  }

  void _unhook() {
    if (!_hooked) return;
    _hooked = false;
    if (controller.onReplaceText == _onReplaceText) {
      controller.onReplaceText = _previousHook;
    }
    _previousHook = null;
    controller.removeListener(_onController);
    unawaited(_changes?.cancel());
    _changes = null;
  }

  void _end() {
    _handle = null;
    _tapped = null;
    _lastWords = '';
    _unhook();
  }
}

/// Keeps the words, then hands the intent to the editor's own action.
class _KeepWordsFirst<T extends Intent> extends ContextAction<T> {
  _KeepWordsFirst(this.target);
  final QuillDictationTarget target;

  @override
  bool isEnabled(T intent, [BuildContext? context]) =>
      target.hasRun || (callingAction?.isEnabled(intent) ?? false);

  @override
  bool consumesKey(T intent) => callingAction?.consumesKey(intent) ?? true;

  @override
  Object? invoke(T intent, [BuildContext? context]) {
    if (target.hasRun) {
      target.keepWordsNow(DictationStopReason.userEdited);
    }
    final calling = callingAction;
    if (calling == null) return null;
    return calling is ContextAction<T>
        ? calling.invoke(intent, context)
        : calling.invoke(intent);
  }
}
