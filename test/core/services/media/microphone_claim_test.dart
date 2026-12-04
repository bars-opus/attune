// Dictation (plan 2026-12-03, Task 5 and Decision 8): one microphone at a
// time. Dictation is refused while a voice message records; a voice message
// that starts makes dictation keep its words and stop first.
import 'dart:async';

import 'package:attune/core/services/media/microphone_claim.dart';
import 'package:attune/core/services/media/voice_recorder_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:record/record.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // AudioRecorder talks to its channel; stub it as voice_recorder_service_test
  // does, so the service's own claim/release lines are what's tested.
  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.llfbandit.record/messages'),
          (call) async => null,
        );
  });
  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.llfbandit.record/messages'),
          null,
        );
  });

  test(
    'dictation is refused while a voice message holds the microphone',
    () async {
      final c = MicrophoneClaim();
      await c.claimForVoiceMessage();
      var yielded = 0;
      expect(c.tryClaimForDictation(() async => yielded++), isFalse);
      expect(c.holder, MicrophoneUse.voiceMessage);
      expect(yielded, 0);
    },
  );

  test('dictation claims a free microphone', () {
    final c = MicrophoneClaim();
    expect(c.holder, isNull);
    expect(c.tryClaimForDictation(() async {}), isTrue);
    expect(c.holder, MicrophoneUse.dictation);
  });

  test(
    'a voice message makes dictation yield first and waits for it',
    () async {
      final c = MicrophoneClaim();
      final yieldDone = Completer<void>();
      var yieldCalls = 0;
      expect(
        c.tryClaimForDictation(() {
          yieldCalls++;
          return yieldDone.future;
        }),
        isTrue,
      );
      var claimed = false;
      unawaited(c.claimForVoiceMessage().then((_) => claimed = true));
      await pumpEventQueue();
      expect(yieldCalls, 1);
      expect(claimed, isFalse, reason: 'waits for dictation to stop');
      // Dictation can't take it back while the voice message waits.
      expect(c.tryClaimForDictation(() async {}), isFalse);
      yieldDone.complete();
      await pumpEventQueue();
      expect(claimed, isTrue);
      expect(c.holder, MicrophoneUse.voiceMessage);
    },
  );

  test('a yield that fails still lets the voice message record', () async {
    final c = MicrophoneClaim();
    c.tryClaimForDictation(() async => throw StateError('gone'));
    await c.claimForVoiceMessage();
    expect(c.holder, MicrophoneUse.voiceMessage);
  });

  test('release is idempotent and only by the holder', () async {
    final c = MicrophoneClaim();
    c.tryClaimForDictation(() async {});
    c.release(MicrophoneUse.voiceMessage);
    expect(c.holder, MicrophoneUse.dictation);
    c.release(MicrophoneUse.dictation);
    expect(c.holder, isNull);
    c.release(MicrophoneUse.dictation);
    expect(c.holder, isNull);
    await c.claimForVoiceMessage();
    c.release(MicrophoneUse.dictation);
    expect(c.holder, MicrophoneUse.voiceMessage);
    c.release(MicrophoneUse.voiceMessage);
    expect(c.holder, isNull);
  });

  group('the voice recorder releases on stop, cancel and dispose', () {
    VoiceRecorderService seeded(MicrophoneClaim c) {
      final s = VoiceRecorderService(recorder: AudioRecorder(), claim: c);
      s.debugSeedActiveRecording(
        path: '/tmp/microphone_claim_test.m4a',
        startedAt: DateTime.now().subtract(const Duration(seconds: 2)),
      );
      return s;
    }

    test('stop', () async {
      final c = MicrophoneClaim();
      await c.claimForVoiceMessage();
      final s = seeded(c);
      await s.stop();
      expect(c.holder, isNull);
      s.dispose();
    });

    test('cancel', () async {
      final c = MicrophoneClaim();
      await c.claimForVoiceMessage();
      final s = seeded(c);
      await s.cancel();
      expect(c.holder, isNull);
      s.dispose();
    });

    test('dispose', () async {
      final c = MicrophoneClaim();
      await c.claimForVoiceMessage();
      final s = seeded(c);
      s.dispose();
      expect(c.holder, isNull);
      s.dispose(); // still idempotent
    });

    test(
      'a start that fails before recording releases the claim (temp directory)',
      () async {
        // getTemporaryDirectory() throws here (no path_provider channel in
        // the test host): the claim must not outlive the failed start.
        final c = MicrophoneClaim();
        final s = VoiceRecorderService(recorder: AudioRecorder(), claim: c);
        await expectLater(s.start(), throwsA(anything));
        expect(c.holder, isNull);
        expect(c.tryClaimForDictation(() async {}), isTrue);
        s.dispose();
      },
    );

    test('a recorder that never started leaves dictation alone', () async {
      final c = MicrophoneClaim();
      c.tryClaimForDictation(() async {});
      final s = VoiceRecorderService(recorder: AudioRecorder(), claim: c);
      s.dispose();
      expect(c.holder, MicrophoneUse.dictation);
    });
  });

  test('the shared claim is one instance', () {
    expect(
      identical(MicrophoneClaim.instance, MicrophoneClaim.instance),
      isTrue,
    );
  });
}
