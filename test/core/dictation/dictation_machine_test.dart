// Dictation (plan 2026-12-03, Task 3): the session state machine, one test
// per row of the Scoping B table (exact effects and next state).
import 'package:attune/core/dictation/dictation_machine.dart';
import 'package:flutter_test/flutter_test.dart';

const t = 't1';
const t2 = 't2';
const s = 4;

DictationState idleAt(int session) =>
    DictationState(phase: DictationPhase.idle, session: session);
DictationState prep([String target = t, int session = s]) => DictationState(
  phase: DictationPhase.preparing,
  targetId: target,
  session: session,
);
DictationState lis([String p = '']) => DictationState(
  phase: DictationPhase.listening,
  targetId: t,
  session: s,
  partial: p,
);
DictationState fin([String p = '']) => DictationState(
  phase: DictationPhase.finalising,
  targetId: t,
  session: s,
  partial: p,
);

void expectStep(
  DictationState from,
  DictationEvent event,
  DictationState to,
  List<DictationEffect> effects,
) {
  final r = DictationMachine.reduce(from, event);
  expect(r.state, to, reason: 'state');
  expect(r.effects, effects, reason: 'effects');
}

void main() {
  final end = idleAt(s);

  test('idle is the initial state', () {
    expect(DictationState.idle.phase, DictationPhase.idle);
    expect(DictationState.idle.targetId, isNull);
    expect(DictationState.idle.session, 0);
    expect(DictationState.idle.partial, '');
  });

  group('idle', () {
    test('idle + StartTapped begins and prepares a new session', () {
      expectStep(idleAt(3), const StartTapped(t), prep(t, 4), const [
        Begin(t),
        Prepare(4, t),
      ]);
    });
  });

  group('preparing', () {
    test('preparing + Prepared(ready) focuses, listens and arms the timer', () {
      expectStep(
        prep(),
        const Prepared(s, DictationPrepareOutcome.ready),
        prep(),
        const [EnsureFocus(t), Listen(s), ArmStartTimer(s)],
      );
    });

    test('preparing + Prepared(declined) discards quietly', () {
      expectStep(
        prep(),
        const Prepared(s, DictationPrepareOutcome.declined),
        end,
        const [Discard(t), ReleaseMic(s)],
      );
    });

    final outcomes = {
      DictationPrepareOutcome.needsPermission: DictationMessage.needsPermission,
      DictationPrepareOutcome.needsSettings:
          DictationMessage.needsPermissionInSettings,
      DictationPrepareOutcome.unavailable: DictationMessage.unavailable,
      DictationPrepareOutcome.voiceMessageBusy:
          DictationMessage.voiceMessageRecording,
      DictationPrepareOutcome.offlineUnavailable:
          DictationMessage.offlineUnavailable,
    };
    for (final e in outcomes.entries) {
      test(
        'preparing + Prepared(${e.key.name}) discards with ${e.value.name}',
        () {
          expectStep(prep(), Prepared(s, e.key), end, [
            const Discard(t),
            Message(t, e.value),
            const ReleaseMic(s),
          ]);
        },
      );
    }

    test('preparing + Listening starts with a haptic', () {
      expectStep(prep(), const Listening(s), lis(), const [
        Feedback(DictationCue.started),
      ]);
    });

    test('preparing + Failed cancels, discards and says why', () {
      expectStep(
        prep(),
        const Failed(s, DictationErrorKind.network),
        end,
        const [
          CancelListening(s),
          Discard(t),
          Message(t, DictationMessage.network),
          ReleaseMic(s),
        ],
      );
    });

    test('preparing + StartTimedOut cancels with busy', () {
      expectStep(prep(), const StartTimedOut(s), end, const [
        CancelListening(s),
        Discard(t),
        Message(t, DictationMessage.busy),
        ReleaseMic(s),
      ]);
    });

    test(
      'preparing ignores focus loss (the permission dialog takes focus)',
      () {
        expectStep(
          prep(),
          const KeepWords(t, DictationStopReason.focusLost),
          prep(),
          const [],
        );
        expectStep(
          prep(),
          const KeepWords(t, DictationStopReason.tappedOutside),
          prep(),
          const [],
        );
      },
    );

    test('preparing + StopTapped cancels and discards', () {
      expectStep(prep(), const StopTapped(t), end, const [
        CancelListening(s),
        Discard(t),
        ReleaseMic(s),
      ]);
    });

    test('preparing + KeepWords for another reason cancels and discards', () {
      expectStep(
        prep(),
        const KeepWords(t, DictationStopReason.appHidden),
        end,
        const [CancelListening(s), Discard(t), ReleaseMic(s)],
      );
    });

    test('preparing + TargetGone cancels without touching the field', () {
      expectStep(prep(), const TargetGone(t), end, const [
        CancelListening(s),
        ReleaseMic(s),
      ]);
    });

    test('preparing + StartTapped on the same field is a double tap', () {
      expectStep(prep(), const StartTapped(t), prep(), const []);
    });

    test('preparing + StartTapped on another field switches', () {
      expectStep(prep(), const StartTapped(t2), prep(t2, s + 1), const [
        CancelListening(s),
        Discard(t),
        ReleaseMic(s),
        Begin(t2),
        Prepare(s + 1, t2),
      ]);
    });
  });

  group('listening', () {
    test('listening + Partial shows the words', () {
      expectStep(lis('a'), const Partial(s, 'a b'), lis('a b'), const [
        ShowPartial(t, 'a b'),
      ]);
    });

    test('listening + Final commits the final words', () {
      expectStep(lis('buy'), const Final(s, 'buy milk'), end, const [
        Commit(t, 'buy milk', interrupted: false),
        Feedback(DictationCue.stopped),
        ReleaseMic(s),
      ]);
    });

    test('listening + a blank Final commits the last partial', () {
      expectStep(lis('buy milk'), const Final(s, '  '), end, const [
        Commit(t, 'buy milk', interrupted: false),
        Feedback(DictationCue.stopped),
        ReleaseMic(s),
      ]);
    });

    test('listening + a blank Final with no words is no speech', () {
      expectStep(lis(), const Final(s, ''), end, const [
        Discard(t),
        Message(t, DictationMessage.noSpeech),
        Feedback(DictationCue.stopped),
        ReleaseMic(s),
      ]);
    });

    test('listening + Done commits the partial', () {
      expectStep(lis('buy'), const Done(s), end, const [
        Commit(t, 'buy', interrupted: false),
        Feedback(DictationCue.stopped),
        ReleaseMic(s),
      ]);
    });

    test('listening + Done with no words is no speech', () {
      expectStep(lis(' '), const Done(s), end, const [
        Discard(t),
        Message(t, DictationMessage.noSpeech),
        Feedback(DictationCue.stopped),
        ReleaseMic(s),
      ]);
    });

    test('listening + StopTapped asks for the final and arms the watchdog', () {
      expectStep(lis('a'), const StopTapped(t), fin('a'), const [
        StopListening(s),
        ArmFinaliseTimer(s),
      ]);
      expectStep(lis('a'), const StartTapped(t), fin('a'), const [
        StopListening(s),
        ArmFinaliseTimer(s),
      ]);
    });

    test('listening + KeepWords commits the partial and cancels', () {
      expectStep(
        lis('buy'),
        const KeepWords(t, DictationStopReason.focusLost),
        end,
        const [
          CancelListening(s),
          Commit(t, 'buy', interrupted: true),
          Feedback(DictationCue.stopped),
          ReleaseMic(s),
        ],
      );
    });

    test('listening + KeepWords with no words discards', () {
      expectStep(
        lis(),
        const KeepWords(t, DictationStopReason.userEdited),
        end,
        const [
          CancelListening(s),
          Discard(t),
          Feedback(DictationCue.stopped),
          ReleaseMic(s),
        ],
      );
    });

    test('listening + TargetGone cancels without touching the field', () {
      expectStep(lis('buy'), const TargetGone(t), end, const [
        CancelListening(s),
        Feedback(DictationCue.stopped),
        ReleaseMic(s),
      ]);
    });

    test('listening + Failed(noSpeech) after words keeps them', () {
      expectStep(
        lis('buy'),
        const Failed(s, DictationErrorKind.noSpeech),
        end,
        const [
          Commit(t, 'buy', interrupted: false),
          Feedback(DictationCue.stopped),
          ReleaseMic(s),
        ],
      );
    });

    final errors = {
      DictationErrorKind.noSpeech: DictationMessage.noSpeech,
      DictationErrorKind.network: DictationMessage.network,
      DictationErrorKind.busy: DictationMessage.busy,
      DictationErrorKind.audio: DictationMessage.busy,
      DictationErrorKind.unknown: DictationMessage.busy,
      DictationErrorKind.languageUnavailable:
          DictationMessage.languageUnavailable,
      DictationErrorKind.permission: DictationMessage.needsPermissionInSettings,
      DictationErrorKind.onDeviceUnavailable:
          DictationMessage.offlineUnavailable,
    };
    for (final e in errors.entries) {
      test(
        'listening + Failed(${e.key.name}) discards with ${e.value.name}',
        () {
          // Mid-session errors discard the live words (Open question 5),
          // except no-match after words (above).
          final from =
              e.key == DictationErrorKind.noSpeech ? lis() : lis('buy');
          expectStep(from, Failed(s, e.key), end, [
            const CancelListening(s),
            const Discard(t),
            Message(t, e.value),
            const Feedback(DictationCue.stopped),
            const ReleaseMic(s),
          ]);
        },
      );
    }

    test('switching fields keeps the first field\'s words, then starts the '
        'second', () {
      expectStep(lis('buy'), const StartTapped(t2), prep(t2, s + 1), const [
        CancelListening(s),
        Commit(t, 'buy', interrupted: true),
        Feedback(DictationCue.stopped),
        ReleaseMic(s),
        Begin(t2),
        Prepare(s + 1, t2),
      ]);
    });
  });

  group('finalising', () {
    test('finalising + Partial still shows the words', () {
      expectStep(fin('a'), const Partial(s, 'a b'), fin('a b'), const [
        ShowPartial(t, 'a b'),
      ]);
    });

    test('finalising + Final commits', () {
      expectStep(fin('a'), const Final(s, 'a b'), end, const [
        Commit(t, 'a b', interrupted: false),
        Feedback(DictationCue.stopped),
        ReleaseMic(s),
      ]);
      expectStep(fin('a'), const Final(s, ''), end, const [
        Commit(t, 'a', interrupted: false),
        Feedback(DictationCue.stopped),
        ReleaseMic(s),
      ]);
      expectStep(fin(), const Final(s, ''), end, const [
        Discard(t),
        Message(t, DictationMessage.noSpeech),
        Feedback(DictationCue.stopped),
        ReleaseMic(s),
      ]);
    });

    test('finalising + Done commits the partial', () {
      expectStep(fin('a'), const Done(s), end, const [
        Commit(t, 'a', interrupted: false),
        Feedback(DictationCue.stopped),
        ReleaseMic(s),
      ]);
    });

    test('finalising + FinaliseTimedOut cancels and commits the partial', () {
      expectStep(fin('a'), const FinaliseTimedOut(s), end, const [
        CancelListening(s),
        Commit(t, 'a', interrupted: false),
        Feedback(DictationCue.stopped),
        ReleaseMic(s),
      ]);
      expectStep(fin(), const FinaliseTimedOut(s), end, const [
        CancelListening(s),
        Discard(t),
        Message(t, DictationMessage.noSpeech),
        Feedback(DictationCue.stopped),
        ReleaseMic(s),
      ]);
    });

    test('finalising + KeepWords commits as in listening', () {
      expectStep(
        fin('a'),
        const KeepWords(t, DictationStopReason.routeLeft),
        end,
        const [
          CancelListening(s),
          Commit(t, 'a', interrupted: true),
          Feedback(DictationCue.stopped),
          ReleaseMic(s),
        ],
      );
    });

    test('finalising + TargetGone cancels', () {
      expectStep(fin('a'), const TargetGone(t), end, const [
        CancelListening(s),
        Feedback(DictationCue.stopped),
        ReleaseMic(s),
      ]);
    });

    test('finalising + Failed with words commits them', () {
      expectStep(
        fin('a'),
        const Failed(s, DictationErrorKind.network),
        end,
        const [
          CancelListening(s),
          Commit(t, 'a', interrupted: false),
          Feedback(DictationCue.stopped),
          ReleaseMic(s),
        ],
      );
    });

    test('finalising + Failed without words discards with a message', () {
      expectStep(fin(), const Failed(s, DictationErrorKind.busy), end, const [
        CancelListening(s),
        Discard(t),
        Message(t, DictationMessage.busy),
        Feedback(DictationCue.stopped),
        ReleaseMic(s),
      ]);
    });

    test('finalising + StopTapped or StartTapped on the same field waits', () {
      expectStep(fin('a'), const StopTapped(t), fin('a'), const []);
      expectStep(fin('a'), const StartTapped(t), fin('a'), const []);
    });

    test('finalising + StartTapped on another field switches', () {
      expectStep(fin('a'), const StartTapped(t2), prep(t2, s + 1), const [
        CancelListening(s),
        Commit(t, 'a', interrupted: true),
        Feedback(DictationCue.stopped),
        ReleaseMic(s),
        Begin(t2),
        Prepare(s + 1, t2),
      ]);
    });
  });

  group('stale events', () {
    test('a stale Final is ignored', () {
      expectStep(lis('a'), const Final(s - 1, 'old words'), lis('a'), const []);
      expectStep(end, const Final(s, 'late words'), end, const []);
    });

    test('an event for another field is ignored', () {
      expectStep(lis('a'), const StopTapped(t2), lis('a'), const []);
      expectStep(
        lis('a'),
        const KeepWords(t2, DictationStopReason.focusLost),
        lis('a'),
        const [],
      );
      expectStep(lis('a'), const TargetGone(t2), lis('a'), const []);
    });

    test('idle ignores everything but a start', () {
      for (final e in const <DictationEvent>[
        StopTapped(t),
        KeepWords(t, DictationStopReason.focusLost),
        TargetGone(t),
        Prepared(s, DictationPrepareOutcome.ready),
        Listening(s),
        Partial(s, 'a'),
        Done(s),
        Failed(s, DictationErrorKind.busy),
        StartTimedOut(s),
        FinaliseTimedOut(s),
      ]) {
        expectStep(end, e, end, const []);
      }
    });
  });
}
