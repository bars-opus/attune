// Dictation (plan 2026-12-03, Task 3): property test for the session state
// machine. 2 000 seeded runs x up to 60 events over targets t1–t3, with
// stale session numbers mixed in, Random(20261203). Invariants M1–M8 of
// Scoping B.
import 'dart:math';

import 'package:attune/core/dictation/dictation_machine.dart';
import 'package:flutter_test/flutter_test.dart';

const _seed = 20261203;
const _runs = 2000;
const _maxEvents = 60;
const _targets = ['t1', 't2', 't3'];
const _words = ['', '  ', 'buy', 'buy milk', 'and eggs'];

DictationEvent _randomEvent(Random rnd, DictationState state) {
  final t =
      rnd.nextInt(4) == 0
          ? _targets[rnd.nextInt(_targets.length)]
          : (state.targetId ?? _targets[rnd.nextInt(_targets.length)]);
  final s = switch (rnd.nextInt(6)) {
    0 => state.session - 1,
    1 => state.session + 1,
    _ => state.session,
  };
  T pick<T>(List<T> values) => values[rnd.nextInt(values.length)];
  return switch (rnd.nextInt(12)) {
    0 => StartTapped(t),
    1 => StopTapped(t),
    2 => KeepWords(t, pick(DictationStopReason.values)),
    3 => TargetGone(t),
    4 => Prepared(
      s,
      rnd.nextBool()
          ? DictationPrepareOutcome.ready
          : pick(DictationPrepareOutcome.values),
    ),
    5 => Listening(s),
    6 => Partial(s, pick(_words)),
    7 => Final(s, pick(_words)),
    8 => Done(s),
    9 => Failed(s, pick(DictationErrorKind.values)),
    10 => StartTimedOut(s),
    _ => FinaliseTimedOut(s),
  };
}

bool _isStale(DictationState state, DictationEvent e) => switch (e) {
  DictationSessionEvent(:final session) =>
    state.phase == DictationPhase.idle || session != state.session,
  StartTapped() => false,
  DictationTargetEvent(:final targetId) => targetId != state.targetId,
};

String? _targetOf(DictationEffect e) => switch (e) {
  Begin(:final targetId) ||
  EnsureFocus(:final targetId) ||
  ShowPartial(:final targetId) ||
  Commit(:final targetId) ||
  Discard(:final targetId) ||
  Message(:final targetId) ||
  Prepare(:final targetId) => targetId,
  _ => null,
};

int? _sessionOf(DictationEffect e) => switch (e) {
  Prepare(:final session) ||
  Listen(:final session) ||
  ArmStartTimer(:final session) ||
  ArmFinaliseTimer(:final session) ||
  StopListening(:final session) ||
  CancelListening(:final session) ||
  ReleaseMic(:final session) => session,
  _ => null,
};

class _Session {
  _Session(this.target);
  final String target;
  int prepares = 0;
  int releases = 0;
  bool listened = false;
  bool stoppedOrCancelled = false;
  bool platformTerminal = false;
  int fieldOutcomes = 0; // Commit + Discard
  bool partialAfterOutcome = false;
  int started = 0;
  bool stoppedBeforeStarted = false;
  bool ended = false;
}

/// Runs every seeded run, asserting M1–M7 as it goes. Returns the effect log
/// (for M8) and path counters.
({List<String> log, Map<String, int> counts}) _runAll() {
  final rnd = Random(_seed);
  final log = <String>[];
  final counts = <String, int>{};
  void count(String k) => counts[k] = (counts[k] ?? 0) + 1;

  for (var run = 0; run < _runs; run++) {
    var state = DictationState.idle;
    final sessions = <int, _Session>{};
    final answered = <int>{};
    final steps = 1 + rnd.nextInt(_maxEvents);
    for (var step = 0; step < steps; step++) {
      final reason = 'seed $_seed run $run step $step';
      // Bias towards a start when idle so runs get deep.
      var event =
          state.phase == DictationPhase.idle && rnd.nextInt(3) > 0
              ? StartTapped(_targets[rnd.nextInt(_targets.length)])
              : _randomEvent(rnd, state);
      // The controller's contract: each Prepare is answered by exactly one
      // Prepared (one prepare routine per session). Platform events, field
      // events and timers stay fully random, duplicates included.
      if (event is Prepared && answered.contains(event.session)) {
        event = Listening(event.session);
      }
      if (event is Prepared && !_isStale(state, event)) {
        answered.add(event.session);
      }
      final before = state;
      final r = DictationMachine.reduce(before, event);
      state = r.state;
      log.add('$run/$step $event -> ${r.state} ${r.effects}');

      // M4: a stale event changes nothing.
      if (_isStale(before, event)) {
        expect(r.effects, isEmpty, reason: '$reason M4 effects $event');
        expect(r.state, before, reason: '$reason M4 state $event');
        count('stale');
        continue;
      }

      // M1.
      expect(
        state.phase == DictationPhase.idle,
        state.targetId == null,
        reason: '$reason M1 $state',
      );
      // Session numbers only grow, one per start.
      expect(state.session - before.session, anyOf(0, 1), reason: reason);

      // Attribute each effect to its session: the one current before the
      // event, until a Begin hands over to the new one.
      var current = before.phase == DictationPhase.idle ? null : before.session;
      for (final e in r.effects) {
        if (e is Begin) {
          current = state.session;
          expect(sessions.containsKey(current), isFalse, reason: reason);
          sessions[current] = _Session(e.targetId);
          count('begin');
        }
        expect(current, isNotNull, reason: '$reason effect outside $e');
        final sess = sessions[current]!;
        expect(sess.ended, isFalse, reason: '$reason effect after end $e');
        // M3: targeted effects name the session's own target.
        final target = _targetOf(e);
        if (target != null) {
          expect(target, sess.target, reason: '$reason M3 $e');
        }
        final es = _sessionOf(e);
        if (es != null) {
          expect(es, current, reason: '$reason M3 session $e');
        }
        switch (e) {
          case Prepare():
            sess.prepares++;
          case Listen():
            sess.listened = true;
          case StopListening() || CancelListening():
            sess.stoppedOrCancelled = true;
          case Commit() || Discard():
            sess.fieldOutcomes++;
            count(e is Commit ? 'commit' : 'discard');
          case ShowPartial():
            if (sess.fieldOutcomes > 0) sess.partialAfterOutcome = true;
          case Feedback(cue: DictationCue.started):
            sess.started++;
          case Feedback(cue: DictationCue.stopped):
            if (sess.started == 0) sess.stoppedBeforeStarted = true;
          case ReleaseMic():
            sess.releases++;
            sess.ended = true;
            // The session's end: check M2, M5, M6, M7 for it.
            expect(
              sess.fieldOutcomes,
              lessThanOrEqualTo(1),
              reason: '$reason M2 outcomes',
            );
            expect(
              sess.partialAfterOutcome,
              isFalse,
              reason: '$reason M2 partial after outcome',
            );
            if (sess.listened) {
              final terminal =
                  event is Final || event is Done || event is Failed;
              expect(
                sess.stoppedOrCancelled || terminal,
                isTrue,
                reason: '$reason M5 $event',
              );
              count('listened-end');
            }
            expect(sess.prepares, 1, reason: '$reason M6 prepares');
            expect(sess.releases, 1, reason: '$reason M6 releases');
            expect(sess.started, lessThanOrEqualTo(1), reason: '$reason M7');
            expect(
              sess.stoppedBeforeStarted,
              isFalse,
              reason: '$reason M7 stopped before started',
            );
            count('end');
          default:
            break;
        }
      }
      // An ended session is idle or replaced; a live one has one target.
      if (state.phase != DictationPhase.idle) {
        final live = sessions[state.session];
        expect(live, isNotNull, reason: reason);
        expect(live!.ended, isFalse, reason: '$reason live after release');
        expect(live.target, state.targetId, reason: '$reason M3 live');
        expect(live.prepares, 1, reason: '$reason M6 live');
        expect(live.started, lessThanOrEqualTo(1), reason: '$reason M7 live');
      }
      if (state.phase == DictationPhase.idle &&
          before.phase != DictationPhase.idle) {
        expect(
          sessions[before.session]!.ended,
          isTrue,
          reason: '$reason M6 end without release',
        );
      }
      count(state.phase.name);
    }
  }
  return (log: log, counts: counts);
}

void main() {
  test('M1–M7 hold over $_runs random runs (seed $_seed), and M8 replay', () {
    final first = _runAll();
    // The runs reached every phase and path.
    for (final k in [
      'preparing',
      'listening',
      'finalising',
      'commit',
      'discard',
      'stale',
      'listened-end',
    ]) {
      expect(first.counts[k] ?? 0, greaterThan(200), reason: 'coverage $k');
    }
    // M8: the same seed gives the same effect log.
    final second = _runAll();
    expect(second.log, first.log, reason: 'M8 determinism');
  });
}
