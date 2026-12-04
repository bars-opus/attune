// Dictation (speech to text in place): the recogniser behind an interface,
// so no test touches the platform (plan
// docs/superpowers/plans/2026-12-03-dictation.md, Task 4). The platform
// implementation is SpeechToTextDictationService; tests use a fake.
//
// Privacy: nothing here records, stores or sends audio or words. Events
// carry the words only to the session controller, which hands them to the
// field being dictated into.
import 'package:attune/core/dictation/dictation_machine.dart';

sealed class DictationServiceEvent {}

/// The recogniser is listening (the microphone is live).
final class DictationStarted extends DictationServiceEvent {}

/// The recogniser's latest guess for the whole session (cumulative).
final class DictationWords extends DictationServiceEvent {
  DictationWords(this.words, {required this.isFinal});
  final String words;
  final bool isFinal;
}

/// The sound level, 0..1, already smoothed.
final class DictationLevel extends DictationServiceEvent {
  DictationLevel(this.level);
  final double level;
}

/// The recogniser has finished this session.
final class DictationEnded extends DictationServiceEvent {}

/// The recogniser failed. The kind only: never platform text.
final class DictationFailed extends DictationServiceEvent {
  DictationFailed(this.kind);
  final DictationErrorKind kind;
}

/// A listen (or initialise) that could not start. Carries the kind only, so
/// no recognised words or platform messages can leak through a log.
class DictationStartException implements Exception {
  const DictationStartException(this.kind);
  final DictationErrorKind kind;
  @override
  String toString() => 'DictationStartException(${kind.name})';
}

abstract interface class DictationService {
  Stream<DictationServiceEvent> get events;

  /// After permission. False: there is no recogniser on this phone. Throws
  /// [DictationStartException] when the platform call itself fails (then
  /// nothing is cached, and the phone isn't marked as unable).
  Future<bool> initialize();

  /// The recogniser's locale ids, as the platform spells them.
  Future<List<String>> localeIds();

  /// The recogniser's own default locale id, if it has one.
  Future<String?> systemLocaleId();

  /// Starts listening. Throws [DictationStartException].
  Future<void> listen({required String? localeId, required bool onDevice});

  /// Asks for the final result.
  Future<void> stop();

  /// Drops the session without a result.
  Future<void> cancel();
}
