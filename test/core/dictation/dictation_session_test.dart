// Dictation (plan 2026-12-03, Task 6): the app-wide session controller runs
// the machine's effects against a fake recogniser, fake permissions and a
// fake field. Timers run under fakeAsync.
import 'dart:async';
import 'dart:ui';

import 'package:attune/core/dictation/dictation_config.dart';
import 'package:attune/core/dictation/dictation_device_store.dart';
import 'package:attune/core/dictation/dictation_machine.dart';
import 'package:attune/core/dictation/dictation_merge.dart';
import 'package:attune/core/dictation/dictation_permissions.dart';
import 'package:attune/core/dictation/dictation_providers.dart';
import 'package:attune/core/dictation/dictation_service.dart';
import 'package:attune/core/dictation/dictation_session.dart';
import 'package:attune/core/dictation/speech_to_text_dictation_service.dart';
import 'package:attune/core/services/media/microphone_claim.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text_platform_interface/speech_to_text_platform_interface.dart';

import 'support/dictation_test_overrides.dart';
import 'support/fake_dictation_permissions.dart';
import 'support/fake_dictation_service.dart';
import 'support/fake_speech_platform.dart';

class _Target implements DictationTarget {
  _Target(this.dictationId);

  @override
  final String dictationId;
  final calls = <String>[];
  DictationSessionHandle? handle;
  bool truncateNext = false;
  int focusCalls = 0;

  @override
  void dictationBegin(DictationSessionHandle handle) {
    this.handle = handle;
    calls.add('begin');
  }

  @override
  void dictationShowPartial(String words) => calls.add('partial:$words');

  @override
  DictationInsertion dictationCommit(
    String words, {
    required bool interrupted,
  }) {
    calls.add('commit:$words:${interrupted ? 'interrupted' : 'final'}');
    final r = DictationInsertion(words, truncated: truncateNext);
    truncateNext = false;
    return r;
  }

  @override
  void dictationDiscard() => calls.add('discard');

  @override
  Future<void> dictationEnsureFocus() async => focusCalls++;

  int count(String prefix) => calls.where((c) => c.startsWith(prefix)).length;
}

class _Harness {
  _Harness({
    DictationPermission permission = DictationPermission.granted,
    DictationPermission? requestResult,
    String language = 'en',
    bool? allowPlatformFallback,
    DictationService? service,
    MemoryDictationDeviceStore? store,
  }) : fake = FakeDictationService(),
       haptics = FakeHaptics(),
       claim = MicrophoneClaim(),
       store = store ?? MemoryDictationDeviceStore(),
       permissions = FakeDictationPermissions(
         permission,
         requestResult: requestResult,
       ) {
    container = ProviderContainer(
      overrides: [
        ...dictationTestOverrides(
          service ?? fake,
          permissions: permissions,
          language: language,
          haptics: haptics,
          claim: claim,
          deviceStore: this.store,
        ),
        if (allowPlatformFallback != null)
          dictationSessionProvider.overrideWith(
            () => DictationSessionController(
              allowPlatformFallback: allowPlatformFallback,
            ),
          ),
      ],
    );
    // Keep the controller alive for the whole test.
    container.listen(dictationSessionProvider, (_, __) {});
  }

  final FakeDictationService fake;
  final FakeHaptics haptics;
  final MicrophoneClaim claim;
  final MemoryDictationDeviceStore store;
  final FakeDictationPermissions permissions;
  late final ProviderContainer container;
  int explained = 0;

  DictationSessionController get controller =>
      container.read(dictationSessionProvider.notifier);
  DictationUiState get ui => container.read(dictationSessionProvider);
  DictationPhase get phase => ui.machine.phase;

  Future<void> tap(_Target t, {bool explainAnswer = true}) => controller.toggle(
    t,
    explain: () async {
      explained++;
      return explainAnswer;
    },
  );

  void dispose() {
    container.dispose();
    fake.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Harness h;
  late _Target t1;
  late _Target t2;

  setUp(() {
    t1 = _Target('t1');
    t2 = _Target('t2');
  });
  tearDown(() => h.dispose());

  Future<void> listening(_Target t) async {
    await h.tap(t);
    await pumpEventQueue();
    h.fake.emitStarted();
    expect(h.phase, DictationPhase.listening);
  }

  test(
    'first tap: explains, asks, then listens in the app\'s language',
    () async {
      h = _Harness(permission: DictationPermission.askable);
      await h.tap(t1);
      await pumpEventQueue();
      expect(h.explained, 1);
      expect(h.permissions.requests, 1);
      expect(h.fake.listenCalls.single, (localeId: 'en-US', onDevice: true));
      expect(t1.calls.first, 'begin');
      expect(t1.focusCalls, 1);
      expect(t1.handle!.languageCode, 'en');
      expect(h.claim.holder, MicrophoneUse.dictation);
      h.fake.emitStarted();
      expect(h.phase, DictationPhase.listening);
    },
  );

  test('the app\'s language picks the recogniser locale', () async {
    h = _Harness(language: 'pt');
    await h.tap(t1);
    await pumpEventQueue();
    final id = h.fake.listenCalls.single.localeId;
    expect(id, anyOf('pt-BR', 'pt-PT'));
    expect(t1.handle!.languageCode, 'pt');
  });

  test('not now: nothing is asked and the field is unchanged', () async {
    h = _Harness(permission: DictationPermission.askable);
    await h.tap(t1, explainAnswer: false);
    await pumpEventQueue();
    expect(h.permissions.requests, 0);
    expect(t1.calls, ['begin', 'discard']);
    expect(h.ui.message, isNull);
    expect(h.fake.listenCalls, isEmpty);
    expect(h.phase, DictationPhase.idle);
    expect(h.claim.holder, isNull);
  });

  test('denied once: a calm message, asked again next time', () async {
    h = _Harness(
      permission: DictationPermission.askable,
      requestResult: DictationPermission.askable,
    );
    await h.tap(t1);
    await pumpEventQueue();
    expect(h.ui.message, DictationMessage.needsPermission);
    expect(h.ui.messageTargetId, 't1');
    expect(h.fake.listenCalls, isEmpty);
  });

  test('blocked: a calm message with settings', () async {
    h = _Harness(permission: DictationPermission.blocked);
    await h.tap(t1);
    await pumpEventQueue();
    expect(h.ui.message, DictationMessage.needsPermissionInSettings);
    expect(h.ui.messageSerial, 1);
    expect(h.explained, 0);
    expect(h.fake.listenCalls, isEmpty);
    expect(t1.calls, ['begin', 'discard']);
  });

  test('restricted: the mic goes away for good', () async {
    h = _Harness(permission: DictationPermission.restricted);
    await h.container.read(dictationEnabledProvider.future);
    expect(h.container.read(dictationMicShownProvider), isTrue);
    await h.tap(t1);
    await pumpEventQueue();
    expect(h.store.unavailable, isTrue);
    expect(h.ui.message, DictationMessage.unavailable);
    expect(h.container.read(dictationMicShownProvider), isFalse);
  });

  test('no recogniser: the mic goes away for good', () async {
    h = _Harness();
    h.fake.initializeResult = false;
    await h.container.read(dictationEnabledProvider.future);
    await h.tap(t1);
    await pumpEventQueue();
    expect(h.store.unavailable, isTrue);
    expect(h.ui.message, DictationMessage.unavailable);
    expect(h.container.read(dictationMicShownProvider), isFalse);
    expect(h.claim.holder, isNull);
  });

  test('flag off: no mic', () async {
    final fake = FakeDictationService();
    final container = ProviderContainer(
      overrides: dictationTestOverrides(fake, flag: false),
    );
    addTearDown(container.dispose);
    await container.read(dictationEnabledProvider.future);
    expect(container.read(dictationMicShownProvider), isFalse);
    h = _Harness(); // for tearDown
  });

  test(
    'partials show, the final commits once, haptics on start and stop',
    () async {
      h = _Harness();
      await listening(t1);
      expect(h.haptics.lightCount, 1);
      h.fake.emitWords('buy');
      h.fake.emitWords('buy milk');
      h.fake.emitWords('buy milk', isFinal: true);
      expect(t1.calls, [
        'begin',
        'partial:buy',
        'partial:buy milk',
        'commit:buy milk:final',
      ]);
      expect(h.haptics.lightCount, 2);
      expect(h.phase, DictationPhase.idle);
      expect(h.claim.holder, isNull);
      h.fake.emitEnded();
      expect(t1.count('commit'), 1);
    },
  );

  test('silence: the platform ends with a final', () async {
    h = _Harness();
    await listening(t1);
    h.fake.emitWords('call mum');
    h.fake.emitEnded();
    expect(t1.calls.last, 'commit:call mum:final');
    expect(h.phase, DictationPhase.idle);
  });

  test('the level follows the recogniser and rests at 0 after', () async {
    h = _Harness();
    await listening(t1);
    h.fake.emitLevel(0.7);
    expect(h.controller.level.value, 0.7);
    h.fake.emitEnded();
    expect(h.controller.level.value, 0);
  });

  test('tap again: waits for the final, then commits', () async {
    h = _Harness();
    await listening(t1);
    h.fake.emitWords('buy');
    await h.tap(t1);
    expect(h.phase, DictationPhase.finalising);
    expect(h.fake.stopCalls, 1);
    expect(t1.count('commit'), 0);
    h.fake.emitWords('buy milk', isFinal: true);
    expect(t1.calls.last, 'commit:buy milk:final');
    expect(h.fake.cancelCalls, 0);
  });

  test('finalise watchdog commits the last words after 2 s', () {
    fakeAsync((async) {
      h = _Harness();
      h.tap(t1);
      async.flushMicrotasks();
      h.fake.emitStarted();
      h.fake.emitWords('buy');
      h.tap(t1);
      async.elapse(
        kDictationFinaliseWatchdog - const Duration(milliseconds: 1),
      );
      expect(t1.count('commit'), 0);
      async.elapse(const Duration(milliseconds: 2));
      expect(t1.calls.last, 'commit:buy:final');
      expect(h.fake.cancelCalls, 1);
      expect(h.phase, DictationPhase.idle);
    });
  });

  test('start watchdog: busy after 5 s with no listening', () {
    fakeAsync((async) {
      h = _Harness();
      h.tap(t1);
      async.flushMicrotasks();
      expect(h.fake.listenCalls, hasLength(1));
      async.elapse(kDictationStartTimeout - const Duration(milliseconds: 1));
      expect(h.phase, DictationPhase.preparing);
      async.elapse(const Duration(milliseconds: 2));
      expect(h.phase, DictationPhase.idle);
      expect(h.ui.message, DictationMessage.busy);
      expect(t1.calls, ['begin', 'discard']);
      expect(h.fake.cancelCalls, 1);
    });
  });

  test('the start watchdog is disarmed once listening', () {
    fakeAsync((async) {
      h = _Harness();
      h.tap(t1);
      async.flushMicrotasks();
      h.fake.emitStarted();
      async.elapse(kDictationStartTimeout * 2);
      expect(h.phase, DictationPhase.listening);
    });
  });

  test('no speech: a calm message, field unchanged', () async {
    h = _Harness();
    await listening(t1);
    h.fake.emitFailed(DictationErrorKind.noSpeech);
    expect(t1.calls, ['begin', 'discard']);
    expect(h.ui.message, DictationMessage.noSpeech);
    expect(h.phase, DictationPhase.idle);
  });

  test('no match after words keeps them, and the recogniser is off', () async {
    h = _Harness();
    await listening(t1);
    h.fake.emitWords('buy');
    h.fake.emitFailed(DictationErrorKind.noSpeech);
    expect(t1.calls.last, 'commit:buy:final');
    expect(h.ui.message, isNull);
    expect(h.fake.cancelCalls, 1);
  });

  test('network error mid-way: field unchanged, calm message', () async {
    h = _Harness();
    await listening(t1);
    h.fake.emitWords('buy');
    h.fake.emitFailed(DictationErrorKind.network);
    expect(t1.calls, ['begin', 'partial:buy', 'discard']);
    expect(h.ui.message, DictationMessage.network);
    expect(h.fake.cancelCalls, 1);
  });

  test('on-device unavailable: one platform retry when allowed', () async {
    h = _Harness(language: 'it');
    h.fake.locales = ['it-IT'];
    h.fake.listenThrows.add(
      const DictationStartException(DictationErrorKind.onDeviceUnavailable),
    );
    await h.tap(t1);
    await pumpEventQueue();
    expect(h.fake.listenCalls, [
      (localeId: 'it-IT', onDevice: true),
      (localeId: 'it-IT', onDevice: false),
    ]);
    expect(h.fake.cancelCalls, 1);
    h.fake.emitStarted();
    expect(h.phase, DictationPhase.listening);
    h.fake.emitWords('ciao', isFinal: true);
    // Remembered for the process: the next session goes straight there.
    await h.tap(t1);
    await pumpEventQueue();
    expect(h.fake.listenCalls, hasLength(3));
    expect(h.fake.listenCalls.last, (localeId: 'it-IT', onDevice: false));
  });

  test('on-device unavailable: no retry when not allowed', () async {
    h = _Harness(allowPlatformFallback: false);
    h.fake.listenThrows.add(
      const DictationStartException(DictationErrorKind.onDeviceUnavailable),
    );
    await h.tap(t1);
    await pumpEventQueue();
    expect(h.fake.listenCalls, hasLength(1));
    expect(h.ui.message, DictationMessage.offlineUnavailable);
    expect(t1.calls, ['begin', 'discard']);
    expect(h.phase, DictationPhase.idle);
    expect(h.claim.holder, isNull);
  });

  test('a listen that fails to start twice says busy', () async {
    h = _Harness();
    h.fake.listenThrows.addAll(const [
      DictationStartException(DictationErrorKind.busy),
      DictationStartException(DictationErrorKind.busy),
    ]);
    await h.tap(t1);
    await pumpEventQueue();
    expect(h.fake.listenCalls, hasLength(2));
    expect(h.ui.message, DictationMessage.busy);
    expect(h.phase, DictationPhase.idle);
  });

  // Owner 2026-12-12: "it always says busy". A passing hiccup (the audio
  // engine not starting, iOS dropping the recogniser's connection) gets one
  // quiet retry before any words. After words, Open question 5 stands: the
  // field is left as it was.
  test('a listen that fails to start once is retried quietly', () async {
    h = _Harness();
    h.fake.listenThrows.add(
      const DictationStartException(DictationErrorKind.busy),
    );
    await h.tap(t1);
    await pumpEventQueue();
    expect(h.fake.listenCalls, hasLength(2));
    expect(h.ui.message, isNull);
    h.fake.emitStarted();
    expect(h.phase, DictationPhase.listening);
  });

  test('a hiccup before any words is retried quietly, once', () async {
    h = _Harness();
    await listening(t1);
    h.fake.emitFailed(DictationErrorKind.busy);
    await pumpEventQueue();
    expect(h.fake.listenCalls, hasLength(2));
    expect(h.ui.message, isNull);
    expect(h.phase, DictationPhase.listening);
    // A second hiccup is real: the calm message.
    h.fake.emitFailed(DictationErrorKind.busy);
    await pumpEventQueue();
    expect(h.fake.listenCalls, hasLength(2));
    expect(h.ui.message, DictationMessage.busy);
    expect(h.phase, DictationPhase.idle);
  });

  test('a second field stops the first and keeps its words', () async {
    h = _Harness();
    await listening(t1);
    h.fake.emitWords('buy milk');
    await h.tap(t2);
    expect(t1.calls.last, 'commit:buy milk:interrupted');
    expect(h.fake.cancelCalls, 1);
    expect(h.ui.machine.targetId, 't2');
    await pumpEventQueue();
    expect(h.fake.listenCalls, hasLength(2));
    h.fake.emitStarted();
    h.fake.emitWords('eggs', isFinal: true);
    expect(t2.calls.last, 'commit:eggs:final');
    expect(t1.count('commit'), 1);
  });

  test('a voice message in progress refuses dictation', () async {
    h = _Harness();
    await h.claim.claimForVoiceMessage();
    await h.tap(t1);
    await pumpEventQueue();
    expect(h.ui.message, DictationMessage.voiceMessageRecording);
    expect(h.fake.listenCalls, isEmpty);
    expect(t1.calls, ['begin', 'discard']);
    expect(h.claim.holder, MicrophoneUse.voiceMessage);
  });

  test('a voice message starting makes dictation keep its words and stop '
      'first', () async {
    h = _Harness();
    await listening(t1);
    h.fake.emitWords('buy milk');
    await h.claim.claimForVoiceMessage();
    expect(t1.calls.last, 'commit:buy milk:interrupted');
    expect(h.fake.cancelCalls, 1);
    expect(h.phase, DictationPhase.idle);
    expect(h.claim.holder, MicrophoneUse.voiceMessage);
  });

  test('the app going to the background keeps the words; inactive alone '
      'does not', () async {
    h = _Harness();
    await listening(t1);
    h.fake.emitWords('buy');
    final binding = TestWidgetsFlutterBinding.instance;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect(h.phase, DictationPhase.listening);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    expect(t1.calls.last, 'commit:buy:interrupted');
    expect(h.phase, DictationPhase.idle);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  test('preparing ignores focus loss while the explanation is up', () async {
    h = _Harness(permission: DictationPermission.askable);
    final answer = Completer<bool>();
    unawaited(h.controller.toggle(t1, explain: () => answer.future));
    await pumpEventQueue();
    h.controller.keepWords(t1, DictationStopReason.focusLost);
    expect(h.phase, DictationPhase.preparing);
    answer.complete(true);
    await pumpEventQueue();
    expect(h.fake.listenCalls, hasLength(1));
  });

  test('a gone target cancels without committing into it', () async {
    h = _Harness();
    await listening(t1);
    h.fake.emitWords('buy');
    t1.handle!.gone();
    expect(t1.count('commit'), 0);
    expect(t1.count('discard'), 0);
    expect(h.fake.cancelCalls, 1);
    expect(h.phase, DictationPhase.idle);
    expect(h.claim.holder, isNull);
  });

  test('stale results after a stop never reach a field', () async {
    h = _Harness();
    await listening(t1);
    h.fake.emitWords('buy');
    t1.handle!.keepWords(DictationStopReason.focusLost);
    expect(t1.calls.last, 'commit:buy:interrupted');
    final before = List.of(t1.calls);
    h.fake.emitWords('buy milk');
    h.fake.emitWords('buy milk', isFinal: true);
    h.fake.emitFailed(DictationErrorKind.network);
    h.fake.emitEnded();
    expect(t1.calls, before);
    expect(h.ui.message, isNull);
    // A stale handle can't stop the next session either.
    final oldHandle = t1.handle!;
    await listening(t1);
    oldHandle.keepWords(DictationStopReason.focusLost);
    expect(h.phase, DictationPhase.listening);
  });

  test('a commit that didn\'t fit says so', () async {
    h = _Harness();
    await listening(t1);
    t1.truncateNext = true;
    h.fake.emitWords('a very long phrase', isFinal: true);
    expect(h.ui.message, DictationMessage.full);
    expect(h.ui.messageTargetId, 't1');
  });

  test('teardown is quiet: no stop haptic when a field goes away or the app '
      'is hidden (review minor 8, Quick Exit)', () async {
    h = _Harness();
    await listening(t1);
    expect(h.haptics.lightCount, 1);
    t1.handle!.gone();
    expect(h.phase, DictationPhase.idle);
    expect(h.haptics.lightCount, 1);
    await listening(t2);
    expect(h.haptics.lightCount, 2);
    h.controller.keepWords(t2, DictationStopReason.routeLeft);
    expect(h.haptics.lightCount, 2);
  });

  group('the real adapter against the plugin\'s native behaviour (review '
      'I1–I4)', () {
    late SpeechToTextPlatform real;
    late FakeSpeechPlatform native;

    setUp(() => real = SpeechToTextPlatform.instance);
    tearDown(() => SpeechToTextPlatform.instance = real);

    _Harness nativeHarness(
      FakeSpeechPlatform p, {
      String language = 'en',
      MemoryDictationDeviceStore? store,
    }) {
      native = p;
      SpeechToTextPlatform.instance = p;
      return _Harness(
        language: language,
        store: store,
        service: SpeechToTextDictationService(
          speech: SpeechToText.withMethodChannel(),
          android: p.android,
        ),
      );
    }

    test('iOS on-device refusal: one quiet platform retry that keeps '
        'listening, remembered across launches', () {
      fakeAsync((async) {
        h = nativeHarness(FakeSpeechPlatform.ios(), language: 'it');
        h.tap(t1);
        async.elapse(const Duration(seconds: 2));
        expect(
          native.listenCalls.map((c) => (c.localeId, c.onDevice)),
          [('it-IT', true), ('it-IT', false)],
        );
        expect(native.killedLive, 0);
        expect(h.phase, DictationPhase.listening);
        expect(h.ui.message, isNull);
        expect(h.haptics.lightCount, 1);
        native.speak('ciao', isFinal: true);
        async.elapse(const Duration(seconds: 1));
        expect(t1.calls, contains('commit:ciao:final'));
        expect(h.phase, DictationPhase.idle);
        expect(h.store.lacking(DictationLocaleGap.onDevice), {'it-IT'});
        // The next launch (a new container, the same store) goes straight
        // to the platform recogniser.
        // Let the first plugin's own pause timer run out before the
        // platform instance is swapped for the next launch.
        async.elapse(const Duration(seconds: 5));
        final store = h.store;
        h.dispose();
        h = nativeHarness(
          FakeSpeechPlatform.ios(),
          language: 'it',
          store: store,
        );
        h.tap(t2);
        async.elapse(const Duration(seconds: 2));
        expect(
          native.listenCalls.map((c) => (c.localeId, c.onDevice)),
          [('it-IT', false)],
        );
        expect(h.ui.message, isNull);
        expect(t2.calls, ['begin']);
        expect(h.phase, DictationPhase.listening);
      });
    });

    test('iOS: switching fields keeps the second field listening', () {
      fakeAsync((async) {
        h = nativeHarness(FakeSpeechPlatform.ios());
        h.tap(t1);
        async.elapse(const Duration(milliseconds: 50));
        expect(h.phase, DictationPhase.listening);
        native.speak('buy');
        async.elapse(const Duration(milliseconds: 10));
        h.tap(t2);
        async.elapse(const Duration(seconds: 2));
        expect(native.killedLive, 0);
        expect(h.ui.machine.targetId, 't2');
        expect(h.phase, DictationPhase.listening);
        expect(h.ui.message, isNull);
        native.speak('milk', isFinal: true);
        async.elapse(const Duration(seconds: 1));
        expect(t2.calls, contains('commit:milk:final'));
        expect(t1.calls, contains('commit:buy:interrupted'));
      });
    });

    test('Android: no recogniser on the phone hides the mic', () {
      fakeAsync((async) {
        h = nativeHarness(FakeSpeechPlatform.android(recognizerAvailable: false));
        h.container.read(dictationEnabledProvider.future);
        async.flushMicrotasks();
        expect(h.container.read(dictationMicShownProvider), isTrue);
        h.tap(t1);
        async.elapse(const Duration(seconds: 1));
        expect(h.ui.message, DictationMessage.unavailable);
        expect(h.store.unavailable, isTrue);
        expect(h.container.read(dictationMicShownProvider), isFalse);
      });
    });

    test('iOS: a listed locale with no recogniser is skipped for the next '
        'candidate, and remembered', () {
      fakeAsync((async) {
        // Italian app on a phone whose preferred language is it-US, which
        // the plugin lists first though Apple has no recogniser for it.
        final store = MemoryDictationDeviceStore();
        h = nativeHarness(
          FakeSpeechPlatform.ios(
            preferredLanguage: 'it-US',
            supported: {'en-US', 'it-IT'},
            onDeviceSupported: {'en-US', 'it-IT'},
          ),
          language: 'it',
          store: store,
        );
        h.tap(t1);
        async.elapse(const Duration(seconds: 2));
        expect(
          native.listenCalls.map((c) => (c.localeId, c.onDevice)),
          [('it-US', true), ('it-IT', true)],
        );
        expect(h.phase, DictationPhase.listening);
        expect(h.ui.message, isNull);
        expect(t1.handle!.languageCode, 'it');
        expect(store.lacking(DictationLocaleGap.recogniser), {'it-US'});
        h.controller.keepWords(t1, DictationStopReason.micTapped);
        async.elapse(const Duration(seconds: 3));
        expect(h.phase, DictationPhase.idle);
        h.tap(t1);
        async.elapse(const Duration(seconds: 2));
        expect(native.listenCalls.last.localeId, 'it-IT');
        expect(native.listenCalls, hasLength(3));
      });
    });

    test('Android 12+: the on-device recogniser lacking the language gets '
        'one platform retry, remembered', () {
      fakeAsync((async) {
        h = nativeHarness(FakeSpeechPlatform.android(), language: 'it');
        h.tap(t1);
        async.elapse(const Duration(seconds: 2));
        expect(
          native.listenCalls.map((c) => (c.localeId, c.onDevice)),
          [('it-IT', true), ('it-IT', false)],
        );
        expect(h.phase, DictationPhase.listening);
        expect(h.ui.message, isNull);
        expect(h.haptics.lightCount, 1);
        expect(h.store.lacking(DictationLocaleGap.onDevice), {'it-IT'});
        native.speak('ciao', isFinal: true);
        async.elapse(const Duration(seconds: 1));
        expect(t1.calls, contains('commit:ciao:final'));
      });
    });

    test('Android: a language gap after words is reported, not retried', () {
      fakeAsync((async) {
        h = nativeHarness(FakeSpeechPlatform.android(), language: 'it');
        h.tap(t1);
        async.elapse(const Duration(milliseconds: 20));
        native.speak('ciao');
        async.elapse(const Duration(seconds: 2));
        expect(native.listenCalls, hasLength(1));
        expect(h.phase, DictationPhase.idle);
      });
    });
  });
}
