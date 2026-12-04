// Dictation test support (plan 2026-12-03, Tasks 7 and 10): a session handle
// that answers like the app-wide controller would, without Riverpod. A stop
// keeps the last words (Commit interrupted) or, before any, discards.
import 'package:attune/core/dictation/dictation_machine.dart';
import 'package:attune/core/dictation/dictation_session.dart';

class FakeDictationHandle implements DictationSessionHandle {
  FakeDictationHandle(this.target, {this.languageCode = 'en'});

  final DictationTarget target;

  @override
  final String languageCode;

  final List<DictationStopReason> reasons = [];
  int goneCalls = 0;
  String words = '';
  bool live = true;

  /// Starts a session on [target] with this handle.
  void begin() => target.dictationBegin(this);

  /// The recogniser's latest guess.
  void partial(String w) {
    words = w;
    target.dictationShowPartial(w);
  }

  /// The platform's final result.
  void finalWords(String w) {
    live = false;
    target.dictationCommit(w, interrupted: false);
  }

  @override
  void keepWords(DictationStopReason reason) {
    if (!live) return;
    reasons.add(reason);
    live = false;
    if (words.trim().isEmpty) {
      target.dictationDiscard();
    } else {
      target.dictationCommit(words, interrupted: true);
    }
  }

  @override
  void gone() {
    goneCalls++;
    live = false;
  }
}
