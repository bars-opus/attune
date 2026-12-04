// Dictation (speech to text in place): the session state machine. Pure:
// `reduce(state, event)` gives the next state and the effects the session
// controller runs (plan docs/superpowers/plans/2026-12-03-dictation.md,
// Scoping B). idle → preparing → listening → finalising → idle, with every
// cancel path. Every platform event carries the session it belongs to, so a
// late result from an earlier session never reaches a field.
//
// Note for importers: the effect `Feedback` shares its name with Flutter's
// material `Feedback`; a file that needs both hides one of them.
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

enum DictationPhase { idle, preparing, listening, finalising }

/// Why a session is asked to stop and keep the words heard so far.
enum DictationStopReason {
  micTapped,
  focusLost,
  tappedOutside,
  tappedInside,
  submitted,
  userEdited,
  appHidden,
  routeLeft,
  otherField,
  voiceMessage,
}

/// The result of getting ready: permission, the microphone, the recogniser.
enum DictationPrepareOutcome {
  ready,
  declined,
  needsPermission,
  needsSettings,
  unavailable,
  voiceMessageBusy,
  offlineUnavailable,
}

/// What went wrong, without any platform text (no words, no messages).
enum DictationErrorKind {
  noSpeech,
  network,
  busy,
  audio,
  permission,
  languageUnavailable,
  onDeviceUnavailable,
  unknown,
}

/// The calm, fixed messages a mic can show (copy in Task 8's l10n keys).
enum DictationMessage {
  needsPermission,
  needsPermissionInSettings,
  unavailable,
  noSpeech,
  network,
  busy,
  voiceMessageRecording,
  full,
  languageUnavailable,
  offlineUnavailable,
}

/// A light haptic (and, in the mic button, an announcement).
enum DictationCue { started, stopped }

// ─── Events ────────────────────────────────────────────────────────────────

sealed class DictationEvent extends Equatable {
  const DictationEvent();
}

/// An event from a field (it names its target).
sealed class DictationTargetEvent extends DictationEvent {
  const DictationTargetEvent(this.targetId);
  final String targetId;
}

/// An event from the platform or a timer (it names its session).
sealed class DictationSessionEvent extends DictationEvent {
  const DictationSessionEvent(this.session);
  final int session;
}

final class StartTapped extends DictationTargetEvent {
  const StartTapped(super.targetId);
  @override
  List<Object?> get props => [targetId];
}

final class StopTapped extends DictationTargetEvent {
  const StopTapped(super.targetId);
  @override
  List<Object?> get props => [targetId];
}

final class KeepWords extends DictationTargetEvent {
  const KeepWords(super.targetId, this.reason);
  final DictationStopReason reason;
  @override
  List<Object?> get props => [targetId, reason];
}

final class TargetGone extends DictationTargetEvent {
  const TargetGone(super.targetId);
  @override
  List<Object?> get props => [targetId];
}

final class Prepared extends DictationSessionEvent {
  const Prepared(super.session, this.outcome);
  final DictationPrepareOutcome outcome;
  @override
  List<Object?> get props => [session, outcome];
}

final class Listening extends DictationSessionEvent {
  const Listening(super.session);
  @override
  List<Object?> get props => [session];
}

final class Partial extends DictationSessionEvent {
  const Partial(super.session, this.words);
  final String words;
  @override
  List<Object?> get props => [session, words];
}

final class Final extends DictationSessionEvent {
  const Final(super.session, this.words);
  final String words;
  @override
  List<Object?> get props => [session, words];
}

final class Done extends DictationSessionEvent {
  const Done(super.session);
  @override
  List<Object?> get props => [session];
}

final class Failed extends DictationSessionEvent {
  const Failed(super.session, this.kind);
  final DictationErrorKind kind;
  @override
  List<Object?> get props => [session, kind];
}

final class StartTimedOut extends DictationSessionEvent {
  const StartTimedOut(super.session);
  @override
  List<Object?> get props => [session];
}

final class FinaliseTimedOut extends DictationSessionEvent {
  const FinaliseTimedOut(super.session);
  @override
  List<Object?> get props => [session];
}

// ─── Effects ───────────────────────────────────────────────────────────────

sealed class DictationEffect extends Equatable {
  const DictationEffect();
}

/// The target is told a session begins (it records its value at begin).
final class Begin extends DictationEffect {
  const Begin(this.targetId);
  final String targetId;
  @override
  List<Object?> get props => [targetId];
}

/// Permission, the microphone claim and the recogniser; answers `Prepared`.
final class Prepare extends DictationEffect {
  const Prepare(this.session, this.targetId);
  final int session;
  final String targetId;
  @override
  List<Object?> get props => [session, targetId];
}

final class Listen extends DictationEffect {
  const Listen(this.session);
  final int session;
  @override
  List<Object?> get props => [session];
}

final class EnsureFocus extends DictationEffect {
  const EnsureFocus(this.targetId);
  final String targetId;
  @override
  List<Object?> get props => [targetId];
}

final class ArmStartTimer extends DictationEffect {
  const ArmStartTimer(this.session);
  final int session;
  @override
  List<Object?> get props => [session];
}

final class ArmFinaliseTimer extends DictationEffect {
  const ArmFinaliseTimer(this.session);
  final int session;
  @override
  List<Object?> get props => [session];
}

/// Asks the recogniser for its final result.
final class StopListening extends DictationEffect {
  const StopListening(this.session);
  final int session;
  @override
  List<Object?> get props => [session];
}

/// Drops the recogniser's session without a result.
final class CancelListening extends DictationEffect {
  const CancelListening(this.session);
  final int session;
  @override
  List<Object?> get props => [session];
}

final class ShowPartial extends DictationEffect {
  const ShowPartial(this.targetId, this.words);
  final String targetId;
  final String words;
  @override
  List<Object?> get props => [targetId, words];
}

final class Commit extends DictationEffect {
  const Commit(this.targetId, this.words, {required this.interrupted});
  final String targetId;
  final String words;
  final bool interrupted;
  @override
  List<Object?> get props => [targetId, words, interrupted];
}

final class Discard extends DictationEffect {
  const Discard(this.targetId);
  final String targetId;
  @override
  List<Object?> get props => [targetId];
}

final class Feedback extends DictationEffect {
  const Feedback(this.cue);
  final DictationCue cue;
  @override
  List<Object?> get props => [cue];
}

final class Message extends DictationEffect {
  const Message(this.targetId, this.message);
  final String targetId;
  final DictationMessage message;
  @override
  List<Object?> get props => [targetId, message];
}

final class ReleaseMic extends DictationEffect {
  const ReleaseMic(this.session);
  final int session;
  @override
  List<Object?> get props => [session];
}

// ─── State ─────────────────────────────────────────────────────────────────

@immutable
class DictationState extends Equatable {
  const DictationState({
    required this.phase,
    this.targetId,
    required this.session,
    this.partial = '',
  });

  static const idle = DictationState(phase: DictationPhase.idle, session: 0);

  final DictationPhase phase;

  /// The field being dictated into; null exactly when idle.
  final String? targetId;

  /// Increases by one on every start.
  final int session;

  /// The recogniser's latest words for this session.
  final String partial;

  DictationState _copy({DictationPhase? phase, String? partial}) =>
      DictationState(
        phase: phase ?? this.phase,
        targetId: targetId,
        session: session,
        partial: partial ?? this.partial,
      );

  @override
  List<Object?> get props => [phase, targetId, session, partial];
}

// ─── Machine ───────────────────────────────────────────────────────────────

typedef DictationStep = ({DictationState state, List<DictationEffect> effects});

DictationMessage _outcomeMessage(DictationPrepareOutcome o) => switch (o) {
  DictationPrepareOutcome.needsPermission => DictationMessage.needsPermission,
  DictationPrepareOutcome.needsSettings =>
    DictationMessage.needsPermissionInSettings,
  DictationPrepareOutcome.unavailable => DictationMessage.unavailable,
  DictationPrepareOutcome.voiceMessageBusy =>
    DictationMessage.voiceMessageRecording,
  DictationPrepareOutcome.offlineUnavailable =>
    DictationMessage.offlineUnavailable,
  // Not reached: ready and declined carry no message.
  DictationPrepareOutcome.ready ||
  DictationPrepareOutcome.declined => DictationMessage.busy,
};

DictationMessage _errorMessage(DictationErrorKind k) => switch (k) {
  DictationErrorKind.noSpeech => DictationMessage.noSpeech,
  DictationErrorKind.network => DictationMessage.network,
  DictationErrorKind.busy ||
  DictationErrorKind.audio ||
  DictationErrorKind.unknown => DictationMessage.busy,
  DictationErrorKind.languageUnavailable =>
    DictationMessage.languageUnavailable,
  DictationErrorKind.permission => DictationMessage.needsPermissionInSettings,
  // Only reached with the platform fallback off (Decision 4).
  DictationErrorKind.onDeviceUnavailable => DictationMessage.offlineUnavailable,
};

bool _blank(String s) => s.trim().isEmpty;

abstract final class DictationMachine {
  /// The next state and the effects to run, in order. Deterministic.
  static DictationStep reduce(DictationState state, DictationEvent event) {
    final unchanged = (state: state, effects: const <DictationEffect>[]);
    // Stale guard first: a platform event for another session (or for none),
    // or a field event for a field that isn't dictating, changes nothing.
    // A start is the one field event that may name another field.
    switch (event) {
      case DictationSessionEvent(:final session):
        if (state.phase == DictationPhase.idle || session != state.session) {
          return unchanged;
        }
      case StartTapped():
        break;
      case DictationTargetEvent(:final targetId):
        if (targetId != state.targetId) return unchanged;
    }

    final s = state.session;
    final t = state.targetId;
    final p = state.partial;
    final ended = DictationState(phase: DictationPhase.idle, session: s);
    DictationStep end(List<DictationEffect> effects) => (
      state: ended,
      effects: [...effects, ReleaseMic(s)],
    );

    // What a field gets when the words heard so far are kept.
    List<DictationEffect> keep({required bool interrupted}) => [
      if (_blank(p)) Discard(t!) else Commit(t!, p, interrupted: interrupted),
    ];
    // What a field gets at the platform's end of a session.
    List<DictationEffect> finish(String words) => [
      if (_blank(words) && _blank(p)) ...[
        Discard(t!),
        Message(t, DictationMessage.noSpeech),
      ] else
        Commit(t!, _blank(words) ? p : words, interrupted: false),
    ];
    // Starting another field: keep this one's words, then begin there.
    DictationStep switchTo(String t2, List<DictationEffect> outgoing) => (
      state: DictationState(
        phase: DictationPhase.preparing,
        targetId: t2,
        session: s + 1,
      ),
      effects: [...outgoing, ReleaseMic(s), Begin(t2), Prepare(s + 1, t2)],
    );
    List<DictationEffect> keepAndStop() => [
      CancelListening(s),
      ...keep(interrupted: true),
      const Feedback(DictationCue.stopped),
    ];

    switch (state.phase) {
      case DictationPhase.idle:
        if (event case StartTapped(:final targetId)) {
          return (
            state: DictationState(
              phase: DictationPhase.preparing,
              targetId: targetId,
              session: s + 1,
            ),
            effects: [Begin(targetId), Prepare(s + 1, targetId)],
          );
        }
        return unchanged;

      case DictationPhase.preparing:
        switch (event) {
          case Prepared(outcome: DictationPrepareOutcome.ready):
            return (
              state: state,
              effects: [EnsureFocus(t!), Listen(s), ArmStartTimer(s)],
            );
          case Prepared(outcome: DictationPrepareOutcome.declined):
            return end([Discard(t!)]);
          case Prepared(:final outcome):
            return end([Discard(t!), Message(t, _outcomeMessage(outcome))]);
          case Listening():
            return (
              state: state._copy(phase: DictationPhase.listening),
              effects: const [Feedback(DictationCue.started)],
            );
          case Failed(:final kind):
            return end([
              CancelListening(s),
              Discard(t!),
              Message(t, _errorMessage(kind)),
            ]);
          case StartTimedOut():
            return end([
              CancelListening(s),
              Discard(t!),
              Message(t, DictationMessage.busy),
            ]);
          // The first-use explanation and the system alert take focus.
          case KeepWords(
            reason: DictationStopReason.focusLost ||
                DictationStopReason.tappedOutside,
          ):
            return unchanged;
          case StopTapped() || KeepWords():
            return end([CancelListening(s), Discard(t!)]);
          case TargetGone():
            return end([CancelListening(s)]);
          case StartTapped(:final targetId):
            if (targetId == t) return unchanged; // a double tap
            return switchTo(targetId, [CancelListening(s), Discard(t!)]);
          case Partial() || Final() || Done() || FinaliseTimedOut():
            return unchanged;
        }

      case DictationPhase.listening:
        switch (event) {
          case Partial(:final words):
            return (
              state: state._copy(partial: words),
              effects: [ShowPartial(t!, words)],
            );
          case Final(:final words):
            return end([
              ...finish(words),
              const Feedback(DictationCue.stopped),
            ]);
          case Done():
            return end([...finish(''), const Feedback(DictationCue.stopped)]);
          case StopTapped():
            return (
              state: state._copy(phase: DictationPhase.finalising),
              effects: [StopListening(s), ArmFinaliseTimer(s)],
            );
          case StartTapped(:final targetId):
            if (targetId != t) return switchTo(targetId, keepAndStop());
            return (
              state: state._copy(phase: DictationPhase.finalising),
              effects: [StopListening(s), ArmFinaliseTimer(s)],
            );
          case KeepWords():
            return end(keepAndStop());
          case TargetGone():
            return end([
              CancelListening(s),
              const Feedback(DictationCue.stopped),
            ]);
          case Failed(kind: DictationErrorKind.noSpeech) when !_blank(p):
            return end([
              Commit(t!, p, interrupted: false),
              const Feedback(DictationCue.stopped),
            ]);
          case Failed(:final kind):
            return end([
              CancelListening(s),
              Discard(t!),
              Message(t, _errorMessage(kind)),
              const Feedback(DictationCue.stopped),
            ]);
          case Prepared() ||
              Listening() ||
              StartTimedOut() ||
              FinaliseTimedOut():
            return unchanged;
        }

      case DictationPhase.finalising:
        switch (event) {
          case Partial(:final words):
            return (
              state: state._copy(partial: words),
              effects: [ShowPartial(t!, words)],
            );
          case Final(:final words):
            return end([
              ...finish(words),
              const Feedback(DictationCue.stopped),
            ]);
          case Done():
            return end([...finish(''), const Feedback(DictationCue.stopped)]);
          case FinaliseTimedOut():
            return end([
              CancelListening(s),
              ...finish(''),
              const Feedback(DictationCue.stopped),
            ]);
          case KeepWords():
            return end(keepAndStop());
          case TargetGone():
            return end([
              CancelListening(s),
              const Feedback(DictationCue.stopped),
            ]);
          case Failed(kind: DictationErrorKind.noSpeech) when !_blank(p):
            return end([
              Commit(t!, p, interrupted: false),
              const Feedback(DictationCue.stopped),
            ]);
          case Failed(:final kind):
            return end([
              CancelListening(s),
              if (_blank(p)) ...[
                Discard(t!),
                Message(t, _errorMessage(kind)),
              ] else
                Commit(t!, p, interrupted: false),
              const Feedback(DictationCue.stopped),
            ]);
          case StopTapped():
            return unchanged;
          case StartTapped(:final targetId):
            if (targetId == t) return unchanged;
            return switchTo(targetId, keepAndStop());
          case Prepared() || Listening() || StartTimedOut():
            return unchanged;
        }
    }
  }
}
