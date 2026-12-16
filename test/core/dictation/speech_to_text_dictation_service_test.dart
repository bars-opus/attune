// Dictation (plan 2026-12-03, Task 4): the speech_to_text adapter, driven
// through a fake SpeechToTextPlatform (no platform channel is touched).
import 'dart:async';
import 'dart:convert';

import 'package:attune/core/dictation/dictation_config.dart';
import 'package:attune/core/dictation/dictation_machine.dart';
import 'package:attune/core/dictation/dictation_service.dart';
import 'package:attune/core/dictation/speech_to_text_dictation_service.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text_platform_interface/speech_to_text_platform_interface.dart';

import 'support/fake_speech_platform.dart';

class _FakePlatform extends SpeechToTextPlatform
    with MockPlatformInterfaceMixin {
  bool? initializeDebugLogging;
  int initializeCalls = 0;
  int localesCalls = 0;
  final listenOptions = <SpeechListenOptions?>[];
  final listenLocaleIds = <String?>[];
  int stopCalls = 0;
  int cancelCalls = 0;
  Object? listenThrows;
  List<String> localeList = ['en_US:English (US)', 'pt_BR:Português'];

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<bool> initialize({
    debugLogging = false,
    List<SpeechConfigOption>? options,
  }) async {
    initializeCalls++;
    initializeDebugLogging = debugLogging as bool;
    return true;
  }

  @override
  Future<bool> listen({
    String? localeId,
    partialResults = true,
    onDevice = false,
    int listenMode = 0,
    sampleRate = 0,
    SpeechListenOptions? options,
  }) async {
    listenLocaleIds.add(localeId);
    listenOptions.add(options);
    final t = listenThrows;
    if (t != null) throw t;
    return true;
  }

  @override
  Future<void> stop() async => stopCalls++;

  @override
  Future<void> cancel() async => cancelCalls++;

  @override
  Future<List<dynamic>> locales() async {
    localesCalls++;
    return localeList;
  }

  void result(String words, {bool isFinal = false}) => onTextRecognition!(
    jsonEncode({
      'alternates': [
        {'recognizedWords': words, 'confidence': 0.9},
      ],
      'resultType': isFinal ? 2 : 0,
    }),
  );

  void error(String msg, {bool permanent = true}) =>
      onError!(jsonEncode({'errorMsg': msg, 'permanent': permanent}));

  void status(String s) => onStatus!(s);
}

void main() {
  late SpeechToTextPlatform real;
  late _FakePlatform platform;
  late SpeechToTextDictationService service;
  late List<DictationServiceEvent> events;
  late StreamSubscription<DictationServiceEvent> sub;

  setUp(() {
    real = SpeechToTextPlatform.instance;
    platform = _FakePlatform();
    SpeechToTextPlatform.instance = platform;
    service = SpeechToTextDictationService(
      speech: SpeechToText.withMethodChannel(),
      android: true,
    );
    events = [];
    sub = service.events.listen(events.add);
  });

  tearDown(() async {
    await sub.cancel();
    SpeechToTextPlatform.instance = real;
  });

  Future<void> start({String? localeId = 'en-US', bool onDevice = true}) async {
    expect(await service.initialize(), isTrue);
    await service.listen(localeId: localeId, onDevice: onDevice);
  }

  test('listen asks for on-device dictation with partials, punctuation and '
      'the timeouts', () async {
    await start();
    final o = platform.listenOptions.single!;
    expect(o.partialResults, isTrue);
    expect(o.onDevice, isTrue);
    expect(o.listenMode, ListenMode.dictation);
    // Review I1: the session cancels on a failure itself; the plugin's
    // own cancel would race the next listen.
    expect(o.cancelOnError, isFalse);
    expect(o.autoPunctuation, isTrue);
    expect(o.enableHapticFeedback, isTrue);
    // A long first pause: the user may take a breath before speaking.
    expect(o.pauseFor, kDictationLeadIn);
    expect(o.listenFor, kDictationListenFor);
    expect(o.localeId, 'en-US');
    expect(platform.listenLocaleIds.single, 'en-US');
    await service.listen(localeId: null, onDevice: false);
    expect(platform.listenOptions.last!.onDevice, isFalse);
    expect(platform.listenOptions.last!.localeId, isNull);
  });

  // Owner 2026-12-12: "didn't catch that" even when speaking up. The
  // plugin's quiet clock runs from the tap and only resets on recognised
  // words, so a breath before speaking (or a slow first word) ended the
  // session with nothing. It now waits kDictationLeadIn for the first
  // words, then kDictationPauseFor of quiet after them.
  test('a breath before speaking is waited out; quiet after words ends it',
      () {
    fakeAsync((async) {
      service.initialize();
      async.flushMicrotasks();
      service.listen(localeId: 'en-US', onDevice: true);
      async.flushMicrotasks();
      platform.status('listening');
      async.elapse(kDictationPauseFor + const Duration(seconds: 1));
      expect(platform.stopCalls, 0, reason: 'still waiting for words');
      platform.result('buy');
      async.flushMicrotasks();
      async.elapse(kDictationPauseFor - const Duration(milliseconds: 100));
      expect(platform.stopCalls, 0);
      async.elapse(const Duration(milliseconds: 200));
      expect(platform.stopCalls, 1, reason: 'quiet after the words');
    });
  });

  test('initialize is cached', () async {
    expect(await service.initialize(), isTrue);
    expect(await service.initialize(), isTrue);
    expect(platform.initializeCalls, 1);
  });

  test('results become words events, final flagged', () async {
    await start();
    platform.status('listening');
    platform.result('buy');
    platform.result('buy milk', isFinal: true);
    await pumpEventQueue();
    expect(events.first, isA<DictationStarted>());
    final words = events.whereType<DictationWords>().toList();
    expect(words.map((w) => (w.words, w.isFinal)), [
      ('buy', false),
      ('buy milk', true),
    ]);
  });

  test('status done ends the session; sound levels are smoothed', () async {
    await start();
    platform.status('listening');
    platform.onSoundLevel!(10);
    // With no result the platform says doneNoResult (the plugin holds a
    // plain 'done' until the final result arrives).
    platform.status('doneNoResult');
    await pumpEventQueue();
    expect(events.whereType<DictationEnded>(), isEmpty);
    // Ended waits out kDictationEndGrace: a platform error that follows
    // the end (Android, iOS) replaces it.
    await Future<void>.delayed(kDictationEndGrace);
    await pumpEventQueue();
    final level = events.whereType<DictationLevel>().single.level;
    expect(level, inExclusiveRange(0.0, 1.0));
    expect(events.last, isA<DictationEnded>());
  });

  test('notListening waits for the final result before ending', () {
    fakeAsync((async) {
      service.initialize();
      async.flushMicrotasks();
      service.listen(localeId: 'en-US', onDevice: true);
      async.flushMicrotasks();
      platform.status('listening');
      platform.result('buy');
      platform.status('notListening');
      async.flushMicrotasks();
      expect(events.whereType<DictationEnded>(), isEmpty);
      // The final arrives: no end from the backstop.
      platform.result('buy milk', isFinal: true);
      async.elapse(kDictationFinaliseWatchdog * 2);
      expect(events.whereType<DictationEnded>(), isEmpty);
      platform.status('done');
      async.flushMicrotasks();
      expect(events.whereType<DictationEnded>(), hasLength(1));
      events.clear();
      // Without a final, the backstop ends the session.
      service.listen(localeId: 'en-US', onDevice: true);
      async.flushMicrotasks();
      platform.status('listening');
      platform.status('notListening');
      async.elapse(
        kDictationFinaliseWatchdog - const Duration(milliseconds: 1),
      );
      expect(events.whereType<DictationEnded>(), isEmpty);
      async.elapse(const Duration(milliseconds: 2));
      expect(events.whereType<DictationEnded>(), hasLength(1));
    });
  });

  test('every platform error string maps to its kind', () async {
    const table = {
      'error_no_match': DictationErrorKind.noSpeech,
      'error_speech_timeout': DictationErrorKind.noSpeech,
      'error_network': DictationErrorKind.network,
      'error_network_timeout': DictationErrorKind.network,
      'error_server': DictationErrorKind.network,
      'error_server_disconnected': DictationErrorKind.network,
      'error_too_many_requests': DictationErrorKind.network,
      'error_busy': DictationErrorKind.busy,
      'error_client': DictationErrorKind.busy,
      'error_audio_error': DictationErrorKind.audio,
      'error_permission': DictationErrorKind.permission,
      'error_insufficient_permissions': DictationErrorKind.permission,
      'error_language_not_supported': DictationErrorKind.languageUnavailable,
      'error_language_unavailable': DictationErrorKind.languageUnavailable,
      'error_something_new': DictationErrorKind.unknown,
      // iOS (owner 2026-12-12: these all read as "busy").
      'error_retry': DictationErrorKind.noSpeech,
      'error_speech_recognizer_disabled': DictationErrorKind.permission,
      'error_speech_recognizer_request_not_authorized':
          DictationErrorKind.permission,
      'error_listen_failed': DictationErrorKind.busy,
      'error_speech_recognizer_connection_invalidated':
          DictationErrorKind.busy,
      'error_speech_recognizer_connection_interrupted':
          DictationErrorKind.busy,
      'error_speech_recognizer_already_active': DictationErrorKind.busy,
    };
    for (final e in table.entries) {
      expect(dictationErrorKindOf(e.key), e.value, reason: e.key);
    }
    await start();
    platform.status('listening');
    platform.error('error_network');
    await pumpEventQueue();
    expect(
      events.whereType<DictationFailed>().single.kind,
      DictationErrorKind.network,
    );
  });

  test('an on-device refusal throws onDeviceUnavailable', () async {
    expect(await service.initialize(), isTrue);
    platform.listenThrows = PlatformException(
      code: 'onDeviceError',
      message: 'on device recognition is not supported on this device',
    );
    await expectLater(
      service.listen(localeId: 'it-IT', onDevice: true),
      throwsA(
        isA<DictationStartException>().having(
          (e) => e.kind,
          'kind',
          DictationErrorKind.onDeviceUnavailable,
        ),
      ),
    );
    platform.listenThrows = PlatformException(code: 'x', message: 'busy');
    await expectLater(
      service.listen(localeId: 'it-IT', onDevice: true),
      throwsA(
        isA<DictationStartException>().having(
          (e) => e.kind,
          'kind',
          DictationErrorKind.busy,
        ),
      ),
    );
  });

  test('the start exception carries the kind only', () {
    expect(
      const DictationStartException(DictationErrorKind.busy).toString(),
      'DictationStartException(busy)',
    );
  });

  test('debug logging is off', () async {
    await service.initialize();
    expect(platform.initializeDebugLogging, isFalse);
  });

  test('locales and the system locale are read once per process', () async {
    await service.initialize();
    expect(await service.localeIds(), ['en_US', 'pt_BR']);
    expect(await service.localeIds(), ['en_US', 'pt_BR']);
    expect(await service.systemLocaleId(), 'en_US');
    expect(platform.localesCalls, 1);
  });

  test('stop and cancel reach the platform', () async {
    await start();
    platform.status('listening');
    await service.stop();
    await service.cancel();
    expect(platform.stopCalls, 1);
    expect(platform.cancelCalls, 1);
  });

  group('against the plugin\'s native behaviour (review I1–I4)', () {
    late FakeSpeechPlatform native;
    late SpeechToTextDictationService svc;
    late List<DictationServiceEvent> seen;
    late StreamSubscription<DictationServiceEvent> seenSub;

    void use(FakeSpeechPlatform p) {
      native = p;
      SpeechToTextPlatform.instance = p;
      svc = SpeechToTextDictationService(
        speech: SpeechToText.withMethodChannel(),
        android: p.android,
      );
      seen = [];
      seenSub = svc.events.listen(seen.add);
    }

    tearDown(() => seenSub.cancel());

    DictationStartException? listenNow(
      FakeAsync async,
      String? localeId, {
      required bool onDevice,
    }) {
      DictationStartException? thrown;
      svc
          .listen(localeId: localeId, onDevice: onDevice)
          .catchError((Object e) => thrown = e as DictationStartException);
      async.flushMicrotasks();
      return thrown;
    }

    test('iOS: an on-device refusal, cancel and an immediate re-listen '
        'survive the cancelled task\'s late callbacks', () {
      fakeAsync((async) {
        use(FakeSpeechPlatform.ios());
        svc.initialize();
        async.flushMicrotasks();
        DictationStartException? thrown;
        svc
            .listen(localeId: 'it-IT', onDevice: true)
            .catchError((Object e) => thrown = e as DictationStartException);
        async.flushMicrotasks();
        expect(thrown?.kind, DictationErrorKind.onDeviceUnavailable);
        svc.cancel();
        svc.listen(localeId: 'it-IT', onDevice: false);
        async.elapse(const Duration(seconds: 2));
        expect(native.killedLive, 0);
        expect(native.refusedListens, 0);
        expect(native.nativeListening, isTrue);
        expect(native.listenCalls.last.onDevice, isFalse);
        // Only the new listen's start; nothing from the cancelled one.
        expect(seen.whereType<DictationStarted>(), hasLength(1));
        expect(seen.whereType<DictationEnded>(), isEmpty);
        expect(seen.whereType<DictationFailed>(), isEmpty);
        native.speak('ciao', isFinal: true);
        async.elapse(const Duration(seconds: 1));
        expect(
          seen.whereType<DictationWords>().map((w) => (w.words, w.isFinal)),
          [('ciao', true)],
        );
        expect(seen.whereType<DictationEnded>(), hasLength(1));
      });
    });

    test('iOS: switching fields (cancel, then listen at once) keeps the new '
        'listen alive', () {
      fakeAsync((async) {
        use(FakeSpeechPlatform.ios());
        svc.initialize();
        async.flushMicrotasks();
        expect(listenNow(async, 'en-US', onDevice: true), isNull);
        async.elapse(const Duration(milliseconds: 10));
        native.speak('buy');
        async.elapse(const Duration(milliseconds: 10));
        seen.clear();
        svc.cancel();
        svc.listen(localeId: 'en-US', onDevice: true);
        async.elapse(const Duration(seconds: 2));
        expect(native.killedLive, 0);
        expect(native.nativeListening, isTrue);
        expect(seen.whereType<DictationStarted>(), hasLength(1));
        expect(seen.whereType<DictationEnded>(), isEmpty);
        expect(seen.whereType<DictationFailed>(), isEmpty);
        expect(seen.whereType<DictationWords>(), isEmpty);
      });
    });

    test('iOS: error_request_cancelled is never a failure', () {
      fakeAsync((async) {
        use(FakeSpeechPlatform.ios());
        svc.initialize();
        async.flushMicrotasks();
        listenNow(async, 'en-US', onDevice: true);
        async.elapse(const Duration(milliseconds: 10));
        native.onError!(
          jsonEncode({'errorMsg': 'error_request_cancelled', 'permanent': true}),
        );
        async.elapse(const Duration(seconds: 1));
        expect(seen.whereType<DictationFailed>(), isEmpty);
      });
    });

    test('iOS: a locale with no recogniser throws languageUnavailable', () {
      fakeAsync((async) {
        use(FakeSpeechPlatform.ios());
        svc.initialize();
        async.flushMicrotasks();
        expect(
          listenNow(async, 'en-NG', onDevice: true)?.kind,
          DictationErrorKind.languageUnavailable,
        );
      });
    });

    test('Android: no recogniser on the phone answers false (no busy)', () {
      fakeAsync((async) {
        use(FakeSpeechPlatform.android(recognizerAvailable: false));
        bool? ok;
        Object? error;
        svc.initialize().then((v) => ok = v, onError: (Object e) => error = e);
        async.flushMicrotasks();
        expect(error, isNull);
        expect(ok, isFalse);
      });
    });

    test('Android: an error after the statuses is one failure, no end', () {
      fakeAsync((async) {
        use(FakeSpeechPlatform.android());
        svc.initialize();
        async.flushMicrotasks();
        listenNow(async, 'it-IT', onDevice: true);
        async.elapse(const Duration(seconds: 3));
        expect(seen.whereType<DictationStarted>(), hasLength(1));
        expect(
          seen.whereType<DictationFailed>().single.kind,
          DictationErrorKind.languageUnavailable,
        );
        expect(seen.whereType<DictationEnded>(), isEmpty);
      });
    });

    test('Android: cancel then listen; the cancel\'s statuses don\'t end the '
        'new listen', () {
      fakeAsync((async) {
        use(FakeSpeechPlatform.android());
        svc.initialize();
        async.flushMicrotasks();
        listenNow(async, 'en-US', onDevice: true);
        async.elapse(const Duration(milliseconds: 10));
        seen.clear();
        svc.cancel();
        svc.listen(localeId: 'en-US', onDevice: true);
        async.elapse(const Duration(seconds: 3));
        expect(native.nativeListening, isTrue);
        expect(seen.whereType<DictationStarted>(), hasLength(1));
        expect(seen.whereType<DictationEnded>(), isEmpty);
      });
    });
  });
}
